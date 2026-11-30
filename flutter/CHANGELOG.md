# Changelog

All notable changes to this project are documented in this file. The
format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project intends to follow
[Semantic Versioning](https://semver.org/) once a first tagged release
exists.

## [Unreleased]

### Added

- A local mock content server (`dev/local-content/`) shaped exactly like
  the real content archive, so the sync engine, community-contribution
  flow, and Supporters screen can be exercised against real HTTP
  requests before any real content host exists.- Initial application architecture: feature-first project structure,
  Riverpod state management, GoRouter navigation with a six-destination
  shell, and a design system (color, typography, spacing, and motion
  tokens; light and dark Material 3 themes).
- Local-first data layer: an sqflite-backed local database, a
  synchronization engine that fetches a remote manifest and downloads only
  changed datasets, and repositories mediating between the two and the
  UI.
- Official brand assets integrated throughout the application, including
  a generated app icon configuration, a themed splash screen, and a dark
  mode built from the same navy used in the app icon.
- Twenty screens covering the home experience, the Shahnameh reader,
  the calendar, the memory archive, search, source and provenance
  display, settings, and the creator, donation, and open-source sections.
- Localization scaffolding for Persian, English, and German with
  right-to-left layout support.
- An evidence classification system (`attested`, `probable`,
  `traditional`, `reconstructed`, `disputed`, `unknown`) used consistently
  across people, festivals, and Shahnameh associations.
- Cache management, Wi-Fi-aware content pack download attempts, and a
  first accessibility and responsive-layout pass.
- Opt-in local notifications for daily reminders.
- A community research contribution system: an in-app submission form and
  a matching GitHub issue template, both documented in
  [CONTRIBUTING.md](CONTRIBUTING.md).
- A test suite covering the local database, the sync engine, repositories,
  cache management, local preferences, and the contribution service,
  runnable under plain `flutter test` with no device required.

### Known limitations

See [README.md](README.md#intentionally-not-implemented) for the current,
maintained list of what is intentionally not yet implemented.
