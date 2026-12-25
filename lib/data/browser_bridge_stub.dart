import 'dart:typed_data';

Future<Uint8List?> captureBrowserPhoto(
  String kind,
  String language, {
  bool dark = false,
}) async => null;
String get browserNotificationPermission => 'unsupported';
Future<String> enableBrowserNotifications() async => 'unsupported';
bool _galleryPermission = false;
bool get galleryPermissionForSession => _galleryPermission;
void rememberGalleryPermission() => _galleryPermission = true;
void resetCameraPermission() => _galleryPermission = false;
