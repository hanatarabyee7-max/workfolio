import 'dart:convert';
import 'dart:js_interop';
import 'dart:typed_data';

@JS('WorkfolioBridge.camera')
external JSPromise<JSString> _camera(JSString kind, JSString language, JSBoolean dark);
@JS('WorkfolioBridge.notificationPermission')
external JSString _notificationPermission();
@JS('WorkfolioBridge.enableNotifications')
external JSPromise<JSString> _enable();
@JS('WorkfolioBridge.galleryPreference')
external JSBoolean _galleryPreference();
@JS('WorkfolioBridge.rememberGallery')
external void _rememberGallery();
@JS('WorkfolioBridge.resetCamera')
external void _resetCamera();

Future<Uint8List?> captureBrowserPhoto(
  String kind,
  String language, {
  bool dark = false,
}) async {
  final result = (await _camera(kind.toJS, language.toJS, dark.toJS).toDart).toDart;
  return result.isEmpty ? null : base64Decode(result);
}

String get browserNotificationPermission => _notificationPermission().toDart;
Future<String> enableBrowserNotifications() async => (await _enable().toDart).toDart;
bool get galleryPermissionForSession => _galleryPreference().toDart;
void rememberGalleryPermission() => _rememberGallery();
// Clear both media consent scopes on sign-out.
void resetCameraPermission() => _resetCamera();
