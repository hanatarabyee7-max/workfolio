# Workfolio Frontend — permissions, identity, and file replacement

## Scope

This archive contains only the Flutter frontend from the supplied Workfolio project. No backend code, API URLs, database schema, credentials, migration, or deployment configuration was added or changed. The existing authentication and registration mechanics are retained. The backend developer can integrate the new frontend flows using the interfaces below.

The source is ready for frontend review and local preview, not a compiled or deployed production release. Existing preview data is browser-local, not a secure multi-user service. Use **sample** identity images only until the backend has been connected.

## Run the frontend

```bash
flutter pub get
flutter analyze
flutter test
flutter run -d chrome --release
```

The release-mode localhost command avoids debug-mode overhead. Use normal debug mode for development. For a web release build (after SDK and real device validation):

```bash
flutter build web --release
```

Camera and browser notification permission require a supported secure origin (HTTPS or localhost). iOS web push additionally requires a supported installed Home Screen web app. Browser and OS permission decisions take precedence over app choices.

## Stable AppBar colors while scrolling — latest

- Both app themes now explicitly set the AppBar background to the existing surface color (`#F5F9FD` in Light Mode and `#182536` in Dark Mode), with matching readable foreground colors. Normal and scrolled-under elevations are zero, and the Material 3 surface tint and shadow are transparent.
- All standard AppBars (Complete Profile including entry retry, individual/company terms, and Payments) inherit these settings; the separate glass navigation bar is unchanged. This removes the automatic grey/purple header color switch while scrolling without adding blur, animation, dependencies, or altering navigation or backend logic.
- Added a widget regression test that obtains the app's real light/dark themes and checks the rendered AppBar before and after a scroll. Flutter SDK is unavailable here, so run `flutter test test/appbar_scroll_theme_test.dart` and validate the actual page in Chrome.

## Navigation and permission visual consistency

- Desktop navigation labels now use 15 logical px instead of 10.5; compact labels use 13.5 instead of 11. Icons and search hint are also larger. Existing horizontal scrolling, compact breakpoints, page destinations, and text size settings are retained.
- Media consent and the photo-source chooser use a single Flutter panel and the same visual specifications as the browser camera panel: up to 540 logical px wide, 24 px corners, 20 px padding, a bold 22.5 px heading, 15 px text, and full-width 44 px minimum-height action buttons. They shrink to the available screen width and scroll on short screens. The photo-source chooser uses the same button style, and the camera and gallery have matching light and dark palettes. The camera's actual browser permission remains browser-controlled.
- Notification consent stays anchored to the bell (up to 400 logical px to fit the header), with matching colors, typography, and button styling. Permission timing, session memory, file/camera access, camera quality checks, review status, and signup handoff are unchanged. There are no new dependencies, animation loops, or backend changes.
- All 14 Node tests pass, including two new tests for permission layout tokens and dark/RTL consent. Widget tests for the matching desktop/mobile permissions and larger navigation are provided; the Flutter SDK and usable Chromium executable are not available in this workspace, so run the Flutter tests and inspect the actual app in Chrome before deployment.

## Signup completion handoff

- After the user accepts the terms and their profile is saved, Complete Profile stays open with an “Opening Workfolio…” state until the existing account initialization/review-status request finishes. The authenticated shell is committed before removing the registration route. The signup route avoids cached login snapshots on desktop; opening transitions and the existing mobile instant routes are retained.
- Existing identity verification and notification prompts run after the registration route finishes closing, and existing company access and pending-post restrictions are unchanged. If entry initialization fails, the user can retry opening the saved account without registering again. The same callback guards against entering an account after the registration route has been cancelled.
- No backend or storage changes, artificial delays, extra network requests, or new dependencies. A Flutter regression test covers desktop and mobile signup with a deliberately pending review-status response. Flutter SDK is not available in this workspace; run `flutter test test/signup_handoff_test.dart` and confirm the flow in Chrome before shipping.

## Implemented user experience

- Camera: Workfolio consent popup with Allow once, Allow while using the website (current browser session), Don't allow; actual native browser request follows. A single camera capture helper is shared by verification, signup photo, profile photo, cover photo, and portfolio images. All actual camera streams stop on capture/cancel/navigation. Normal gallery selection is available separately.
- Individual identity verification: front ID → back ID → selfie → submit → Pending screen → Continue to Workfolio. Required sequential photos, retake, skip, and re-open from Profile. Exact duplicated image bytes are rejected. If submitted in preview, Pending is a simulation, not a claim of server submission. Raw identity images live only in memory and are released after submission or cancellation.
- Capture quality: live guide, client-side brightness/exposure and focus/detail checks, approximate card-edge contrast, browser FaceDetector for one positioned face when supported; manual framing/review fallback where detection is unavailable or uncertain. These checks are advisory capture assistance. They do not authenticate an ID, reliably identify the card side, compare biometric faces, or prove liveness. The backend developer must integrate real matching and presentation-attack/liveness verification.
- Pending personal accounts can browse/edit their profile and manage media. Frontend social post creation and new reposts are locked. Existing company legal review/subscription flow is unchanged. The server must independently enforce all posting and public portfolio visibility rules.
- Notification: first-login bell-anchored request after the individual verification dialog is completed or skipped, user can enable or decline. Settings and Notifications also allow retry. Native Browser Notification permission is genuinely requested; actual Web Push/FCM delivery is not bundled. Disabling in app changes the preference; it cannot revoke OS/browser permission.
- Media: Replace photo, Replace file and Remove attachment on profile portfolio and pinned portfolio cards; replace/remove profile image and cover photo. Replacing keeps entry ID, title, description and pin state. Cancel or invalid replacement leaves previous file intact. Local preview has a 2 MB per attachment limit and browser storage quota, as the original project uses SharedPreferences.
- Existing branding, colors, routes, login/signup and business flows are preserved.

## Form readability adjustment — latest revision

- Larger typography across the shared design system: 16 logical-pixel external labels and hints, 21 logical-pixel pre-scale floating labels (Flutter renders these at approximately 16), 17 logical-pixel input/selected values, 14 logical-pixel feedback text and 16 logical-pixel primary action labels.
- Removed the grey hover/focus fill overlay from shared input decorators, grey pointer overlays from form dropdowns and custom profile choices, and grey hover on the portfolio attachment tile. Focused text fields retain the existing brand-colored underline; the custom selectable profile choices retain a subtle accent keyboard-focus indicator.
- Country code and phone number now have adequate width on larger screens and stack on narrow screens or larger accessibility text settings. The picker, phone formatters and validation are unchanged.
- All media/identity/notification permissions, data stores, navigation, backend contract and dependencies remain unchanged. Existing 12 Node tests pass; Flutter compile, widget tests and hover/visual/physical mobile checks still require the SDK.

## Form design system — previous revision

- Based byte-for-byte on the previous delivered Photo Permission ZIP. All account data, permission bridge, browser routes, dependency files and backend/integration code remain unchanged.
- `lib/widgets/form_design.dart` defines the shared soft-filled inputs, subtle bottom borders, focused/error/disabled states, theme-aware colors, external field labels and primary form button. It keeps caller-supplied label/hint/icon/prefix/helper/error and existing validators/controllers.
- Edit Profile uses the approved two-column concept on sufficiently wide screens: profile/cover preview with add/change/remove controls on the left, personal details on the right, with the job title and location paired when space allows. On narrow screens or increased text scaling the editor stacks vertically and remains scrollable. Only preview labels/initials listen to text edits; cover and parent form do not rebuild per keystroke. Photo storage continues to save immediately, text changes are saved through the existing Save changes action. RTL uses directional positioning.
- Apply the same form controls to registration/login, profile completion, portfolio upload, post composer, opportunity creation, official offer drafts, company requests/contracts, consultations, settings personal information/password/feedback, and option-picker/search forms. Existing layout and actions outside the profile editor are retained. Compact navigation search, chat composer and comment controls deliberately retain their existing layout/density.
- No new dependencies, animated effects or backend edits. Existing mobile keyboard/scroll and camera/photo/notification consent implementations are preserved.
- Regression tests added for shared input decoration, desktop/mobile profile layout, live preview and text save. All 12 existing Node browser-permission/quality tests still pass. Flutter SDK is unavailable here: run the added Flutter tests, analyze and release-mode preview before deployment.

## Earlier UI refinement and media consent

- Choose from photos: independent app-level consent before the gallery picker, with Allow once, Allow while using the website, and Don’t allow. Session consent is cleared at sign-out; denial returns to the source chooser without opening the picker. A web file picker exposes only the chosen image; this consent does not grant access to the photo library or fabricate an OS/browser permission.

- Payments: the viewport-sized Stack fills the available screen below the app bar, including when there are few or no payment entries. Content remains scrollable on short screens.
- Portfolio upload: one full-width attachment action with the correct photo/file size hint, aligned in a single card; preview and replace actions preserved, local storage limit unchanged. Duplicate picker requests are prevented while choosing.
- Edit profile: a cover banner preview with Add cover / Change cover and removal controls, plus a distinct profile photo row. Existing persistence functions and Save changes workflow are retained (photo selections continue to save immediately, as before).
- Notification prompt: a compact, theme-aware popup anchored to the bell, with Allow / Not now and a close control. New prompt version allows users who previously dismissed it to see the redesigned prompt once; already-enabled users are not prompted again. Browser-controlled native notification permission UI remains unchanged.
- Take photo: general profile/portfolio camera consent is separate from identity capture consent. Allow once does not persist; session consent persists only after successful browser camera access. Ordinary photo capture skips identity quality analysis and uses asynchronous image encoding, stopping the camera before encoding. No additional dependencies, background loops, or backend edits.

## Integration contract for the backend developer

Do not use browser preferences or image-quality heuristics to authorize users. Require an authenticated session, check ownership, and ensure server-side verification status controls actual publishing.

### Identity

`lib/data/feature_integrations.dart` defines neutral, typed adapters with no specific server dependency:

- `FeatureIntegrations.instance.submitIdentity`: accepts an `IdentityCapture` with `front`, `back`, `selfie` as Uint8List. Upload all three to authorized private storage and submit a review request. Return `IdentityReview(IdentityReviewState.pending)` only after durable acceptance by the server.
- `FeatureIntegrations.instance.fetchIdentityStatus`: reads the authenticated user's review status. Maps server values to `notVerified`, `pending`, `verified`, `rejected`, with optional `note`.
- Install both identity callbacks together before authenticating the user. `AccountStore.refreshIdentityReview()` fetches the status during authenticated entry and from Profile > Refresh status. Only a trusted authenticated server response should map to verified. Pending/rejected must not unlock social posting. Reject/approve on the server, never from a user-controlled client flag.
- Use dedicated private storage, separate front/back/selfie object keys, upload validation, explicit consent/retention/deletion safeguards, and an authorized reviewer and/or real biometric/liveness service. Never store raw ID or selfie photos in browser local storage or public URLs. A rejected request can be submitted again with three new photos. Individual verification is separate from company legal verification.

Suggested request/response shape, **not** implemented or tied to a URL:
- submit: authenticated user/session + front ID image + back ID image + selfie image; return request ID + status = pending.
- status: authenticated user/session; return current review status and optional reviewer note.
- post/repost: authenticated user/session; reject pending/unverified personal users at the server.

### Notifications

`FeatureIntegrations.instance.setPushDeliveryEnabled(bool enabled)` is an optional frontend hook. When the browser grants permission, call the team's push subscription/device registration implementation. On false, remove or disable the device subscription. Register the existing web push service worker/token with the backend; support per-device preference and safe logout cleanup. Do not put secret keys in frontend code. A grant alone is not proof of push delivery.

### Media

Implement the server persistence behind the existing UI-facing store functions:

- `ProfileContentStore.addPortfolio`: title, description, image bytes or file name + file bytes.
- `ProfileContentStore.replacePortfolio(id, ...)`: upload new attachment, confirm its storage success, atomically replace corresponding image/file reference for that owned entry. Preserve ID/title/description/pin state; report errors without replacing old metadata.
- `ProfileContentStore.removePortfolio(id)`, `togglePin(id)`, `initialize()`: owner-scoped delete, pin and fetch respectively.
- `AccountStore.setProfilePhoto(bytes)` and `setCoverPhoto(bytes)`: upload/replace or remove when null. Validate size/type; resolve account by session.
- Upload validation, user isolation, reference-aware cleanup, and access control belong to the server. When real persistence is connected, replace preview SharedPreferences storage of file/image bytes with authorized server asset references.

### Acceptance cases

1. Register personal account; capture front ID, back ID and selfie; decline camera, grant once, grant current session, retake; verify that every explicit camera button uses the common helper.
2. Low-light, overexposed, blurred, missing and exact duplicated photos cannot complete the preview submission. Card-edge/face heuristics have a manual fallback — verify actual document-side and liveness in the backend.
3. Pending screen continues to account. Attempt post and repost while pending, then approved, then rejected. Confirm both UI and API enforcement once connected.
4. Test replacing CV and images, including pinned entries and profile/cover photos. Interrupt replacement and verify the previous file remains. Confirm a fresh account cannot access another user's files once real API is integrated.
5. Test notification grant, denial, Maybe later, Settings re-enable, unsupported Safari, and actual push delivery once connected.
6. Test on real iPhone/Android, Chrome/Safari, dark mode, Arabic, browser back/forward, and mobile network latency.

## Validation performed

- Node JS syntax check passed for the web permission/camera script.
- Twelve Node tests passed: exposure/lighting, focus/detail, card guide edges, browser notification grant/denial/unsupported cases, four mocked camera permission cases (separate identity/media access, allow once/cancel, session access/reset, browser denial), plus two gallery session-storage tests.
- Flutter unit/widget tests cover three-photo requirement, preview Pending lock, trusted review adapter, transactional media replacement, full-height payment background, attachment copy in both modes, and gallery permission prompt/denial. Flutter SDK is unavailable in the execution environment, so Flutter analyze, Flutter test, Flutter build, real-camera/browser-device and end-to-end tests have not been run.

No changes to backend or hosting; no Git push or deploy.
