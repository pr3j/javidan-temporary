# Troubleshooting the first real build

This project was built without access to a Flutter SDK or a compiler —
see "Before you run it" in README.md. Every file was reviewed by hand
(imports resolve, braces balance, class signatures match how they're
called, JSON validates), and the highest-risk new code (the master-detail
split views) got an additional hand-trace of Flutter's routing internals
plus dedicated tests. That is still not the same as a compiler agreeing.

This document exists so that when you run `flutter analyze` and
`flutter test` for the first time, you have one place to check instead of
hunting through source comments. Everything below is a genuine, specific
point of uncertainty — not a generic disclaimer.

## Most likely to need a small fix

**1. Flutter version-dependent APIs.** The project targets Flutter 3.33+
because of three specific APIs:
   - `Color.withValues(alpha: ...)` and `WidgetStateProperty` (3.27+) —
     used throughout `lib/core/design_system/`.
   - `DropdownButtonFormField`'s `initialValue` parameter, which replaced
     the now-deprecated `value` parameter after 3.33 — used in
     `lib/features/contribute/contribute_screen.dart`'s two dropdowns.

   If `flutter --version` is older than 3.33, either run `flutter upgrade`
   first, or downgrade these three call sites (`withOpacity(...)`,
   `MaterialStateProperty`, `value:` instead of `initialValue:`).

**2. `flutter_local_notifications` permission API.**
   `lib/features/notifications/notification_service.dart` calls
   `AndroidFlutterLocalNotificationsPlugin.requestNotificationsPermission()`.
   This method's name has changed across versions of that plugin. If
   `flutter analyze` reports it as undefined, check the actual API surface
   of the version pub resolved (`flutter pub deps` or the package's
   CHANGELOG) and update that one call site.

**3. `google_fonts` method names.** `lib/core/design_system/tokens/app_typography.dart`
   calls `GoogleFonts.vazirmatn`, `GoogleFonts.inter`, `GoogleFonts.literata`,
   and `GoogleFonts.notoNaskhArabic`. These are auto-generated from the
   Google Fonts catalog at package-publish time; if any single one has
   been renamed or removed upstream, that's a one-line fix, not a sign
   anything else is wrong. This code path is temporary regardless — see
   "Typography" in README.md.

## Expected to need real setup, not a fix

**4. No `android/` or `ios/` folders exist yet.** Run `flutter create .`
   in the project root first. `flutter analyze` and `flutter test` don't
   need these (they operate at the Dart/package level), but `flutter run`
   and `flutter build` do.

**5. `dart run flutter_launcher_icons` hasn't been run.** Do this after
   step 4. It reads `pubspec.yaml`'s `flutter_launcher_icons:` block and
   `assets/branding/app_icon.png` / `app_icon_adaptive_fg.png`.

**6. `flutter gen-l10n` hasn't been run.** `lib/core/localization/generated/app_localizations.dart`
   doesn't exist in this repository — it's generated from the three ARB
   files. `flutter pub get` triggers this automatically because
   `pubspec.yaml` has `generate: true`, but if you see "file not found"
   errors referencing that path, run `flutter gen-l10n` explicitly.

## Deliberately untested, by design — not overlooked

- **Content pack downloads** (`lib/features/settings/offline_manager_screen.dart`)
  attempt a real network fetch and will fail (gracefully, with a
  human-readable message) until a real content host exists. That failure
  is expected, not a bug to chase.
- **Notifications** have not been exercised on a real device — permission
  prompts and actual scheduled delivery can only be verified there.
- **The community research submission flow** opens a real browser to
  GitHub; it can't be meaningfully tested until the repository (and its
  required labels — see CONTRIBUTING.md) actually exist.

## What was specifically re-verified, not just reviewed

The wide-screen master-detail views in `PersonListScreen` and
`CalendarScreen` (added without any test coverage in the same session
that built them) got a second pass: a manual trace of how Flutter's
`ModalRoute`/`canPop` resolution behaves for a screen embedded inline
rather than pushed — to rule out a stray back button that could pop the
wrong thing — followed by `test/widget/person_master_detail_test.dart`
and `test/widget/calendar_master_detail_test.dart`, which assert that
trace holds (`expect(find.byType(BackButton), findsNothing)`) rather than
leaving it as an unverified comment. If `flutter test` disagrees with
those two files specifically, that finding is worth paying attention to
before anything else in this list — it would mean the hand-trace was
wrong, not just an environment quirk.
