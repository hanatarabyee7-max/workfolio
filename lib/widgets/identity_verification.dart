import 'dart:typed_data';
import 'package:flutter/material.dart';

import '../data/account_store.dart';
import '../data/feature_integrations.dart';
import '../navigation/history_routes.dart';
import 'common.dart';
import 'photo_picker.dart';

Future<void> openIdentityVerification(BuildContext context) async {
    await showHistoryDialog<void>(
      historyName: 'identity-verification',
      context: context,
      barrierDismissible: false,
      builder: (_) => const IdentityVerificationDialog(),
    );
}

class IdentityVerificationDialog extends StatefulWidget {
  const IdentityVerificationDialog({super.key});
  @override
  State<IdentityVerificationDialog> createState() => _IdentityVerificationDialogState();
}

class _IdentityVerificationDialogState extends State<IdentityVerificationDialog> {
  final account = AccountStore.instance;
  int step = 0;
  bool busy = false;
  String? error;
  Uint8List? get photo => switch (step) {
    0 => account.identityPhotoBytes,
    1 => account.identityBackPhotoBytes,
    _ => account.selfiePhotoBytes,
  };
  String get kind => ['front', 'back', 'selfie'][step];

  Future<void> capture() async {
    if (busy) return;
    setState(() { busy = true; error = null; });
    try {
      final bytes = await captureWorkfolioCamera(context, kind);
      if (bytes == null || !mounted) return;
      if (bytes.isEmpty || bytes.length > 5 * 1024 * 1024) {
        setState(() => error = 'Retake a clear photo under 5 MB.');
        return;
      }
      if (step == 0) {
        await account.saveIdentityPhoto(bytes);
      } else if (step == 1) {
        await account.saveIdentityBackPhoto(bytes);
      } else {
        await account.saveSelfiePhoto(bytes);
      }
    } catch (_) {
      if (mounted) setState(() => error = 'Could not take a photo. Check browser camera permissions and retry.');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> submit() async {
    if (busy) return;
    setState(() { busy = true; error = null; });
    try {
      await account.submitVerification();
      if (!mounted) return;
      if (!account.verificationSubmitted) {
        setState(() => error = 'All three photos are required.');
        return;
      }
      setState(() {});
    } on StateError catch (e) {
      if (mounted) setState(() => error = e.message.toString());
    } catch (_) {
      if (mounted) setState(() => error = 'Submission failed. Your photos are still here; retry when connected.');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final pending = account.verificationSubmitted;
    return Dialog(
      key: const ValueKey('identity-verification-popup'),
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560, maxHeight: 690),
        child: Container(
          key: const ValueKey('identity-verification-surface'),
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            gradient: LinearGradient(colors: dark
              ? const [Color(0xff29394d), Color(0xff182536)]
              : const [Color(0xfffcfdff), Color(0xffeaf3fc)]),
            border: Border.all(color: Colors.white.withValues(alpha: .92)),
          ),
          child: Material(
            color: Colors.transparent,
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Icon(pending ? Icons.schedule_rounded : Icons.verified_user_outlined, color: pending ? orange : sky, size: 30),
                  const SizedBox(width: 10),
                  Expanded(child: AppText(pending ? 'Verification pending' : 'Identity verification', style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w800))),
                ]),
                const SizedBox(height: 16),
                if (pending) ...[
                  AppText(FeatureIntegrations.instance.verificationConnected
                    ? 'Your documents have been submitted for review. You can use your account while we verify your identity. Posting unlocks after approval.'
                    : 'You can continue exploring Workfolio. Posting remains locked until your account is verified.\n\nFrontend preview: your photos were not uploaded.'),
                  const SizedBox(height: 20),
                  SizedBox(width: double.infinity, child: FilledButton(onPressed: () => Navigator.pop(context), child: const AppText('Continue to Workfolio'))),
                ] else ...[
                  if (!FeatureIntegrations.instance.verificationConnected) const AppText('Preview mode — use sample images only. No identity documents are uploaded.', style: TextStyle(fontSize: 12, color: orange)),
                  const SizedBox(height: 12),
                  Row(children: [
                    AppText('Step ${step + 1} of 3'),
                    const SizedBox(width: 12),
                    Expanded(child: LinearProgressIndicator(value: (step + 1) / 3, borderRadius: BorderRadius.circular(8), color: sky)),
                  ]),
                  const SizedBox(height: 15),
                  AppText(['Capture the front of your ID', 'Capture the back of your ID', 'Capture your selfie'][step], style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  AppText(step == 2 ? 'Face the camera with even lighting. Your identity will be reviewed before you can post.' : 'Keep the entire card inside the outline, with no glare or blur. Capture the requested side.'),
                  const SizedBox(height: 15),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: SizedBox(height: 170, width: double.infinity, child: photo == null
                      ? DecoratedBox(decoration: BoxDecoration(color: navy.withValues(alpha: .12)), child: Center(child: Icon(step == 2 ? Icons.face_outlined : Icons.badge_outlined, color: sky, size: 74)))
                      : Image.memory(photo!, fit: BoxFit.contain, gaplessPlayback: false)),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(width: double.infinity, child: OutlinedButton.icon(onPressed: busy ? null : capture, icon: Icon(photo == null ? Icons.camera_alt_outlined : Icons.refresh), label: AppText(photo == null ? 'Open camera' : 'Retake photo'))),
                  if (error != null) Padding(padding: const EdgeInsets.only(top: 8), child: AppText(error!, style: TextStyle(color: Theme.of(context).colorScheme.error))),
                  if (busy) const LinearProgressIndicator(),
                  const SizedBox(height: 12),
                  Wrap(alignment: WrapAlignment.end, spacing: 8, runSpacing: 8, children: [
                    TextButton(onPressed: busy ? null : () { account.clearVerificationPhotos(); Navigator.pop(context); }, child: const AppText('Skip for now')),
                    if (step > 0) TextButton(onPressed: busy ? null : () => setState(() {step--; error = null;}), child: const AppText('Back')),
                    FilledButton(
                      onPressed: busy || photo == null ? null : step == 2 ? submit : () => setState(() {step++; error = null;}),
                      child: AppText(step == 2 ? 'Submit for review' : 'Continue'),
                    ),
                  ]),
                ],
              ]),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    account.clearVerificationPhotos();
    super.dispose();
  }
}
