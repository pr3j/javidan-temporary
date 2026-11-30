# Javidan (جاویدان)

Javidan is a free, open-source, ad-free Flutter application for Iranian
cultural memory: people, the Shahnameh, calendars and festivals, and
history. It requires no account, performs no tracking, and is designed
to work fully offline once content has been synced.

This repository contains the **application**: architecture, UI, design
system, local database, and synchronization engine. It does not contain
the cultural archive itself. Content — biographies, Shahnameh text,
calendar and festival research — is delivered from a separate content
host and cached locally on the device. See
[Content architecture](#content-architecture).

---

## Project status

This codebase is a complete architectural foundation, not a finished
product. It has not yet been compiled or run against a real Flutter
toolchain (see [Before you run it](#before-you-run-it) for why, and what
to check first).

### Implemented

- Project structure following a feature-first architecture.
- A design system: color, typography, spacing, and motion tokens; light
  and dark Material 3 themes; reusable ornament components; an evidence
  classification badge; and designed loading, empty, offline, and error
  states used consistently across the app.
- A local SQLite database (people, Shahnameh sections, calendar systems,
  calendar events, sources, content versions, cached media, reading
  progress) with a migration hook for future schema changes.
- A networking layer (Dio) that translates failures into human-readable
  states. No raw HTTP error ever reaches the UI.
- A synchronization engine: it fetches a small manifest, compares dataset
  versions against what is stored locally, downloads only what changed,
  validates it, and persists it, with retry and backoff and offline
  detection.
- Repositories that mediate between the local database, the sync engine,
  and the UI. The app is local-first: cached content renders immediately,
  and sync updates it in the background.
- Riverpod for state management and GoRouter for navigation, including a
  `StatefulShellRoute` for the six primary destinations (Today, Shahnameh,
  Calendar, Memory, Iran, More).
- Localization scaffolding for Persian, English, and German, with full
  right-to-left layout support. A deliberate audit removed every hardcoded
  UI string found in the codebase (source citation labels, archive
  category names, offline pack names and descriptions, the settings
  version line) in favor of the ARB files, with one documented exception:
  the reader's "A-/A/A+/A++" text-size control, left as language-agnostic
  symbolic shorthand rather than translated. This covers what exists
  today; new screens and strings will need the same discipline going
  forward.
- The official logo and brand assets, wired into the design system rather
  than left as static images: the app icon, wordmark, and mark are used
  directly from `assets/branding/`, the brand's navy and cream values are
  the canonical color tokens in `app_colors.dart`, and the dark theme's
  entire surface scale is derived from the same navy used in the app icon.
  `flutter_launcher_icons` is configured to generate the real app icon
  once the platform folders exist.
- A test suite that runs under plain `flutter test`, with no device or
  mocking framework required: `sqflite_common_ffi` lets database and
  sync-engine tests run against a real in-memory SQLite database, and
  `shared_preferences`'s own testing utility does the same for local
  settings. Coverage includes database CRUD and versioning, the sync
  engine end to end (offline detection, partial updates, schema
  incompatibility, malformed records), repository logic, cache
  management, local preferences, evidence classification, manifest
  parsing, and one widget test.
- Cache management: a service that reports how many media files are
  tracked and the local database's size, and can clear downloaded images
  or forget tracked media records, exposed from the offline packs screen.
- Content pack downloads that are genuinely wired to the network layer:
  they respect the "Wi-Fi only" preference and fail with a human-readable
  message rather than a raw error, since no real content host exists yet.
- Responsive layouts across the whole application, not just grids. The
  Iran/Archive grid and Shahnameh chapter list switch to a multi-column
  layout on tablets and unfolded foldables. Memory and Calendar go
  further: on a wide screen they become a genuine master-detail split —
  the list stays on the left and selecting a person or event shows their
  detail inline on the right, reusing the exact same detail screen
  embedded directly rather than a separate implementation. Search gets a
  responsive results grid. Settings and other single-column screens are
  constrained to a readable column width and centered rather than
  stretching edge to edge on a tablet
  (`core/design_system/widgets/responsive_constrained_width.dart`). The
  master-detail views are a deliberate simplification, not a full
  navigation rearchitecture: selecting an item in split mode doesn't
  change the URL or add a back-stack entry, so switching between two
  people on a tablet doesn't need "back" to make sense of. Deep links to
  a specific person or event (`/memory/person/:id`,
  `/calendar/event/:id`) still work exactly as before on any screen size.
- Image cache sizing: every avatar and thumbnail decodes at a size
  matched to how large it's actually displayed
  (`memCacheWidth`/`memCacheHeight`, scaled to the device's pixel ratio)
  rather than decoding a full-resolution image into memory for a 44px
  list row. `Person` also supports an optional `thumbnailUrl` distinct
  from the full-resolution `portraitUrl`, so a real content host can
  serve an appropriately-sized image for list contexts once one exists;
  see [Content architecture](#content-architecture).
- A first accessibility pass: decorative ornaments are excluded from the
  screen-reader tree, portraits carry semantic labels, and the splash
  screen respects the reduced-motion setting.
- Opt-in local notifications: a service that schedules a daily reminder
  for today's remembrance or today's Shahnameh reading, off by default
  and only ever scheduled after the user enables it in Settings. See the
  caveats documented in `lib/features/notifications/notification_service.dart`
  before relying on this in production; it has not been exercised against
  a real Android or iOS build.
- A community research contribution system. Rather than a single
  authoritative research document, the app includes a structured
  submission form (topic, claim, sources, and the contributor's own
  evidence-status assessment) that becomes a pre-filled GitHub issue,
  reusing the same evidence classification the archive itself uses.
  It is reachable from the Open Source screen, the More menu, and directly
  from person and event detail pages. See
  [Community research](#community-research) for the full design and the
  reasoning behind it.
- Twenty-one screens: splash, home, person list and detail, Shahnameh
  landing and reader (with parchment and night reading modes, adjustable
  text size, and no-pressure completion), calendar, calendar day, event
  detail, archive, search, source and provenance, creator, donation,
  supporters, open source, settings, language, theme, offline packs and
  cache management, notifications, and contribution.
- A small, clearly marked demo dataset so the application is never a
  blank shell on first launch, even offline.

### Intentionally not implemented

- **A real content archive.** `Env.contentBaseUrl` currently points at a
  placeholder. Nothing will synchronize until a real archive host exists
  and is configured.
- **A single calendar research document.** There is deliberately no
  authoritative source file for this. See
  [Community research](#community-research) for why the calendar and
  historical data are designed to arrive through reviewed community
  submissions instead. `CalendarSystem` and `CalendarEvent` are flexible
  containers waiting for that reviewed content; nothing in this codebase
  invents calendar rules, festival dates, or historical claims.
- **Bundled fonts.** No font files are included; see
  [Typography](#typography). The application currently falls back to the
  `google_fonts` package, which fetches over the network at runtime and
  is not acceptable for a genuinely offline-first release.
- **The full test suite.** No screen-by-screen widget test coverage for
  every screen exists yet, and there is no true database migration test
  (see the note at the top of `test/database/schema_test.dart` for why —
  it requires an actual second schema version to migrate toward, which
  doesn't exist yet).
- **Release-signing CI.** Deliberate, not an oversight: this needs
  signing keys and certificates only the project owner can provide.
- **License.** Still a placeholder; see [License](#license). Creator
  profile, donation link, and repository URL are filled in — see
  [Creator, donation, and open source](#creator-donation-and-open-source).

Where information could not be determined, it is isolated behind a
configurable interface (`Env`, `DonationService`, `CreatorProfile`,
`OpenSourceConfig`) rather than invented.

---

## Before you run it

This project was built in an environment without a Flutter SDK and
without network access to pub.dev, so it has not been through
`flutter pub get`, `flutter analyze`, or a real build. It was reviewed by
hand: every import resolves, every route target's constructor matches how
it is called, braces and parentheses balance, and the demo dataset's JSON
validates. That review is not a substitute for the real toolchain. Before
anything else:

```bash
flutter --version        # confirm Flutter 3.33 or later; see pubspec.yaml
flutter pub get
flutter gen-l10n         # generates lib/core/localization/generated/app_localizations.dart
flutter analyze
flutter test
flutter run
```

Any issues from `flutter analyze` are likely to be small and mechanical:
an API renamed between Flutter versions, or a missing platform folder.
This repository does not yet include `android/` or `ios/`; run
`flutter create .` in the project root first to generate them.

If something does come up, check [TROUBLESHOOTING.md](TROUBLESHOOTING.md)
first — it consolidates every specific point of uncertainty flagged
during development (version-dependent APIs, an unverified third-party
plugin method name, and so on) into one place, rather than leaving them
scattered across source comments.

A GitHub Actions workflow (`.github/workflows/ci.yml`) runs formatting
checks, `flutter analyze`, and `flutter test` on every push and pull
request. It does not require `android/` or `ios/` to exist, since those
steps operate on the Dart and Flutter package layer rather than building
a platform binary.

---

## Architecture

```
lib/
  app/             bootstrap, root widget, Riverpod providers
  core/
    config/        Env: content base URL, schema version, no hardcoded URLs
    design_system/ color, type, spacing, and motion tokens; theme; shared widgets
    networking/    Dio client and ContentApi, the only code that calls the archive
    database/      AppDatabase (sqflite), local-first persistence
    storage/       LocalPrefs: locale, theme, text size, reduced motion; no account
    localization/  ARB source files and generated AppLocalizations
    routing/       GoRouter configuration and the six-destination shell
    utils/         localized-text resolution, date helpers
  features/        one directory per feature area: screens and feature-local widgets
  shared/
    models/        Person, Source, ShahnamehSection, CalendarSystem, CalendarEvent,
                    EvidenceStatus, ContentManifest; all tolerant of partial data
    repositories/  local-first data access; the UI never touches AppDatabase or
                    ContentApi directly
```

Data flows in one direction: remote content moves through the sync engine
into the local database, then through a repository into a Riverpod
provider, then into a screen. The UI never makes a network call directly.
Cached content is always shown immediately; synchronization happens in
the background and providers refresh once it completes.

### Local database

The application uses sqflite with hand-written SQL rather than a
code-generated ORM, so the project has no `build_runner` dependency and
requires no codegen step beyond Flutter's own `flutter gen-l10n`. Each
entity is stored as a small number of indexed, queryable columns plus a
full JSON blob, so the local schema can absorb changes to the remote
content archive's schema without a database migration for every new
optional field. See the comment at the top of
`lib/core/database/app_database.dart` for the full reasoning.

### Sync engine

`lib/features/sync/sync_service.dart` fetches `manifest.json`, compares
dataset versions against what is stored locally, and downloads only what
changed. It assumes the archive exposes one index file per dataset, for
example `content/people/index.json`, returning a JSON array of complete
records. That assumption lives in a single place (`_indexPathFor`), so it
is a one-line change if the eventual content host uses a different
layout.

---

## Content architecture

At minimum, the application expects:

```
{content_base_url}/manifest.json
{content_base_url}/content/people/index.json
{content_base_url}/content/shahnameh/index.json
{content_base_url}/content/calendar/index.json   (systems and events; see below)
{content_base_url}/content/sources/index.json
{content_base_url}/content/supporters/index.json  (see Supporters below)
```

`manifest.json`:

```json
{
  "schema_version": 1,
  "content_version": 12,
  "datasets": { "people": 8, "shahnameh": 3, "calendar": 4, "sources": 2, "supporters": 1 },
  "languages": ["fa", "en", "de"]
}
```

Every record requires a stable `id`. Localized text fields are objects
keyed by language code, for example
`"name": { "fa": "...", "en": "...", "de": "..." }`; see
`lib/core/utils/localized_text.dart`. Calendar records in the `calendar`
dataset require a `recordType` of `system` or `event` so the sync engine
can route them correctly.

Person records may optionally include `thumbnailUrl` alongside
`portraitUrl` — a smaller, pre-sized image for list and grid contexts,
separate from the full-resolution image used on the detail page. This is
optional: when absent, list contexts fall back to `portraitUrl` decoded
at a constrained size on-device (`memCacheWidth`/`memCacheHeight`) rather
than requiring every record to provide a second image before it renders
correctly. A real content host should still provide `thumbnailUrl` where
practical — decoding a full-resolution image at a small display size
wastes bandwidth on the initial download even if the in-memory decode is
constrained afterward.

Supporter records in the `supporters` dataset are plain, not localized
(`{ "id": "...", "name": "...", "note": "...", "joinedAt": "2026-01-01T00:00:00Z" }`,
with `note` optional) and deliberately carry no donation amount; see
[Supporters](#supporters).

Configure the real content host at build time:

```bash
flutter run --dart-define=CONTENT_BASE_URL=https://your-archive-host.example
```

Until a real content host exists, [`dev/local-content/`](dev/local-content/)
is a working local stand-in — a static file tree in exactly this shape,
with instructions for serving it and pointing the app at it. It's how the
sync engine, the community-contribution flow, and the Supporters screen
can be exercised against real HTTP requests today, not just tested in
isolation.

## Evidence and provenance

Every person, festival, and Shahnameh association carries an
`evidenceStatus`: `attested`, `probable`, `traditional`, `reconstructed`,
`disputed`, or `unknown`. The `EvidenceBadge` widget renders this
honestly and, on tap, explains what the classification means. This is a
core part of the design system rather than a feature limited to a single
screen.

## Typography

No font files are bundled. `AppTypography` currently falls back to the
`google_fonts` package, which fetches fonts over the network at runtime.
This is acceptable during development but not for a genuinely
offline-first, privacy-respecting release. Before shipping:

1. Choose a properly licensed Persian typeface — Vazirmatn (SIL Open Font
   License) is a reasonable starting point, but confirm licensing
   independently — and a literary typeface for the Shahnameh reader.
2. Bundle the font files under `assets/fonts/` and declare them in
   `pubspec.yaml` (the relevant block is present but commented out).
3. Replace the `GoogleFonts.*` calls in
   `lib/core/design_system/tokens/app_typography.dart` with
   `TextStyle(fontFamily: '...')`.

## Community research

Reachable from the Open Source screen, the More menu, and directly from
person and event detail pages ("Suggest a correction" and "Something to
add?"), at the route `/more/contribute`.

The rationale: a single static research document is not the right
foundation for a living, honest cultural archive. One person, or one AI
system, authoring "the" calendar or historical content and presenting it
as settled is exactly the manufactured certainty this project is designed
to avoid. Instead, a contribution is a structured draft — category,
topic, claim, proposed sources, and the contributor's own assessment of
evidence status, using the same classification the archive itself
displays — that becomes a pre-filled GitHub issue for the community to
discuss, source properly, and eventually incorporate into the archive
through the normal content pipeline. The archive remains curated; nothing
is written directly into the app from an unmoderated source.

On spam and bot protection: there is no backend here that accepts a
submission directly. The only path in is GitHub's own authenticated
issue-creation flow, which requires a real account and is subject to
GitHub's own abuse detection; there is no exposed API for a bot to call
directly. The two-minute local cooldown in `ContributionService` is not
bot protection — it is a courtesy throttle against a single device
submitting repeatedly in quick succession. If this project later adds a
backend that accepts submissions directly, bypassing GitHub, that is the
point at which real bot defense (for example Turnstile or hCaptcha, plus
server-side rate limiting) becomes necessary. It is not necessary yet,
because there is nothing directly reachable to spam.

`lib/features/contribute/contribution_service.dart` is pure,
dependency-injectable logic — issue title, body, and URL construction,
and cooldown checking — with its own test file and no dependency on
Flutter widgets.

The GitHub side of this lives in
[`.github/ISSUE_TEMPLATE/community_research.yml`](.github/ISSUE_TEMPLATE/community_research.yml),
so a submission can also be filed directly on GitHub, and in
[`CONTRIBUTING.md`](CONTRIBUTING.md), which documents the review pipeline
and the one-time repository label setup both submission paths depend on.

## Creator, donation, and open source

- `lib/features/creator/creator_screen.dart` — `CreatorProfile`: name and
  links are filled in (Mohsen Jafari; GitHub, personal site, and two
  studio sites). No portrait yet, and the public bio is deliberately
  brief by design, not by omission — see the note in
  `CreatorProfile`'s doc comment.
- `lib/features/donation/donation_service.dart` — `JavidanDonationService`
  points at the project's real donation page,
  `https://mh3n.com/donate`, where the visitor chooses their own payment
  method at their own discretion. That page does not exist yet; the link
  is wired in now so it works the moment it goes live, with no app
  update required.
- `lib/features/opensource/open_source_screen.dart` — `OpenSourceConfig`:
  the repository URL is set to
  `https://github.com/mh3nj/javidan-mobile`. The license is still a
  placeholder; see [License](#license).

## Supporters

`/more/supporters`, reachable from the Donation screen and the More menu.
A list of everyone who has supported the project, in whatever way they
chose. It deliberately does not record or display a donation amount
anywhere — the `Supporter` model has no such field — because the project
treats a large contribution and a small one identically: both helped.

This list is manually curated, not driven by a payment webhook: entries
arrive through the same content-sync pipeline as everything else, as a
`supporters` dataset (see [Content architecture](#content-architecture)),
added by the project's maintainer as people choose to be listed. The
screen itself supports search and loads results a page at a time as the
list is scrolled, rather than fetching the whole list up front, since it
is expected to grow. There is no seed or demo data for this feature — a
placeholder supporter, even clearly marked as a demo, would risk reading
as fabricated social proof on a donation-adjacent screen. It shows a
genuine empty state until real supporters exist.

## Testing

```bash
flutter test
```

- `test/models/evidence_test.dart`, `test/sync/manifest_parsing_test.dart` —
  pure Dart logic tests.
- `test/widget/` — widget tests for the home screen's central component,
  the other small presentational widgets it composes (`EvidenceBadge`,
  `SectionHeader`, `ShahnamehPreviewCard`, `CalendarPreviewCard`),
  `AppBreakpoints` (the responsive-layout logic used across the app), and
  `SupportersScreen` end to end against a real in-memory database
  (empty state, ordering, search narrowing results, and an explicit
  assertion that no currency symbol ever renders anywhere on the screen).
  `test/support/pump_app.dart` holds the shared localization scaffolding
  these tests need, so adding another one does not mean repeating that
  setup.
- `test/database/app_database_test.dart` — CRUD and dataset-version tests
  against an in-memory SQLite database, using `sqflite_common_ffi` (see
  `AppDatabase(inMemoryForTests: true)`).
- `test/database/schema_test.dart` — verifies `onCreate` produces the
  complete expected table and index set. This is the honest current-state
  analog of a migration test; a true migration test needs an actual
  second schema version to migrate toward, which doesn't exist yet, and
  manufacturing one purely to have something to test would add
  unjustified schema churn.
- `test/sync/sync_service_test.dart` — the sync engine end to end: offline
  detection, up-to-date status, partial dataset updates, schema
  incompatibility, and malformed records, against a fake `ContentApiBase`
  and a real database.
- `test/repositories/`, `test/storage/`, `test/contribute/` — repository
  logic (including `SupporterRepository`'s pagination: page boundaries,
  offset math, search filtering, upsert-replaces-not-duplicates), local
  preferences, cache management, and the contribution service's
  issue-building and cooldown logic.
- `test/localization/rtl_test.dart` — verifies `Directionality.of(context)`
  actually resolves to right-to-left for Persian and left-to-right for
  English and German, and that the app name renders in each locale's own
  script rather than silently falling back to one language.
- `test/navigation/app_navigation_test.dart` — boots the real app
  end to end (real router, real `StatefulShellRoute`, a fake offline
  `SyncService` so it never touches the network) and verifies the bottom
  navigation switches screens correctly, and that a deep link into
  Contribute with `?category=calendar&topic=Mehregan` actually pre-fills
  the form.

This is not yet the full test suite described in the original
specification. Database migration tests (relevant once a second schema
version exists), localization and right-to-left layout tests, and
navigation tests are the natural next additions.

## Branding

`assets/branding/` contains the official logo assets: the app icon, the
mark on its own, and both wordmarks (English and Persian), each in a navy
variant for light surfaces and a derived cream variant for dark surfaces.
`JavidanMark` and `JavidanWordmark`
(`lib/core/design_system/widgets/javidan_brand_mark.dart`) select the
correct variant automatically based on theme brightness and locale; use
these widgets rather than referencing asset paths directly.
`app_icon.png` and `app_icon_full_bleed.png` are the sources for
`flutter_launcher_icons`, configured in `pubspec.yaml`. Run
`dart run flutter_launcher_icons` after `flutter create .` has generated
the platform folders.

## License

Not yet finalized; see [LICENSE](LICENSE) and `OpenSourceConfig.licenseName`
in `lib/features/opensource/open_source_screen.dart`. Application source
code and archive content — text, photographs, translations, portraits —
are expected to carry separate licenses; one should not be assumed to
cover the other.

---

With respect, for an archive worth making permanent.
با احترام، برای آرشیوی که سزاوار جاودانگی است.
