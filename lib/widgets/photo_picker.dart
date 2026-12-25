import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../data/browser_bridge.dart';
import '../navigation/history_routes.dart';
import 'media_permission_dialog.dart';

/// Every explicit camera action goes through this helper. On the web the
/// in-app prompt precedes getUserMedia; the browser retains final authority.
Future<Uint8List?> captureWorkfolioCamera(BuildContext context, String kind) async {
  if (kIsWeb) {
    return captureBrowserPhoto(
      kind,
      Localizations.localeOf(context).languageCode,
      dark: Theme.of(context).brightness == Brightness.dark,
    );
  }
  final allow = await showHistoryDialog<bool>(
    historyName: 'camera-permission',
    context: context,
    barrierColor: MediaPermissionStyle.barrierColor,
    builder: (dialogContext) => MediaPermissionDialog(
      title: 'Allow camera access',
      description: 'Workfolio needs access to your camera to take a photo.',
      actions: [
        MediaPermissionAction(
          label: 'Allow while using the website',
          primary: true,
          onPressed: () => Navigator.pop(dialogContext, true),
        ),
        MediaPermissionAction(
          label: 'Allow once',
          onPressed: () => Navigator.pop(dialogContext, true),
        ),
        MediaPermissionAction(
          label: "Don't allow",
          onPressed: () => Navigator.pop(dialogContext, false),
        ),
      ],
    ),
  );
  if (allow != true || !context.mounted) return null;
  final photo = await ImagePicker().pickImage(
    source: ImageSource.camera,
    preferredCameraDevice: kind == 'selfie' ? CameraDevice.front : CameraDevice.rear,
    maxWidth: 1400,
    imageQuality: 82,
  );
  if (photo == null) return null;
  return await photo.readAsBytes();
}

/// Choose a gallery image or explicitly use a camera, without bypassing the
/// common camera permission flow or independent gallery consent.
/// The picker opens directly from the user gesture granting access.
Future<Uint8List?> pickWorkfolioPhoto(
  BuildContext context, {
  double maxWidth = 1400,
  int quality = 82,
}) =>
    showHistoryDialog<Uint8List>(
      historyName: 'photo-source',
      context: context,
      barrierColor: MediaPermissionStyle.barrierColor,
      builder: (_) => _PhotoSourceDialog(maxWidth: maxWidth, quality: quality),
    );

class _PhotoSourceDialog extends StatefulWidget {
  const _PhotoSourceDialog({required this.maxWidth, required this.quality});
  final double maxWidth;
  final int quality;
  @override
  State<_PhotoSourceDialog> createState() => _PhotoSourceDialogState();
}

class _PhotoSourceDialogState extends State<_PhotoSourceDialog> {
  bool _busy = false;
  bool _askingGallery = false;
  String? _error;

  void _selectGallery() {
    if (_busy) return;
    if (galleryPermissionForSession) {
      _choose(false);
    } else {
      setState(() {
        _askingGallery = true;
        _error = null;
      });
    }
  }

  void _allowGallery({required bool forSession}) {
    // This is only app-level consent. The file picker still requires a
    // deliberate choice of a specific image and cannot read the library.
    // Keep the picker invocation on this button tap for web user activation.
    if (forSession) rememberGalleryPermission();
    _choose(false);
  }

  void _denyGallery() {
    setState(() {
      _askingGallery = false;
      _error = null;
    });
  }

  Future<void> _choose(bool camera) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _askingGallery = false;
      _error = null;
    });
    try {
      Uint8List? bytes;
      if (camera) {
        bytes = await captureWorkfolioCamera(context, 'photo');
      } else {
        final image = await ImagePicker().pickImage(
          source: ImageSource.gallery,
          maxWidth: widget.maxWidth,
          imageQuality: widget.quality,
        );
        if (image != null) bytes = await image.readAsBytes();
      }
      if (!mounted) return;
      if (bytes != null) Navigator.pop(context, bytes);
    } catch (_) {
      if (mounted) setState(() => _error = 'Could not open the camera or photo library. Check access and retry.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => MediaPermissionDialog(
    title: _askingGallery ? 'Allow photo access' : 'Choose photo source',
    description: _askingGallery
        ? 'Workfolio can access only the photo you choose, not your entire photo library.'
        : null,
    error: _error,
    actions: _askingGallery
        ? [
            MediaPermissionAction(
              label: 'Allow while using the website',
              primary: true,
              onPressed: () => _allowGallery(forSession: true),
            ),
            MediaPermissionAction(
              label: 'Allow once',
              onPressed: () => _allowGallery(forSession: false),
            ),
            MediaPermissionAction(label: "Don't allow", onPressed: _denyGallery),
          ]
        : [
            MediaPermissionAction(
              label: 'Choose from photos',
              icon: Icons.photo_library_outlined,
              primary: true,
              onPressed: _busy ? null : _selectGallery,
            ),
            MediaPermissionAction(
              label: 'Take photo',
              icon: Icons.camera_alt_outlined,
              onPressed: _busy ? null : () => _choose(true),
            ),
            MediaPermissionAction(
              label: 'Cancel',
              onPressed: _busy ? null : () => Navigator.pop(context),
            ),
          ],
  );
}
