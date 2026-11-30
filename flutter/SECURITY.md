# Security Policy

## Reporting a vulnerability

If you believe you have found a security vulnerability in Javidan, report
it privately rather than opening a public issue. Send a description of
the issue, the steps to reproduce it, and its potential impact to
INSERT-CONTACT-EMAIL, or use GitHub's private vulnerability reporting for
this repository if it has been enabled.

Please allow a reasonable amount of time for a response and a fix before
any public disclosure. A specific response timeframe will be documented
here once the project has a maintainer team large enough to commit to
one.

## Scope

This policy covers the Javidan application source code in this
repository: the Flutter application, its local data handling, and its
network layer.

The following are explicitly out of scope, or handled elsewhere:

- **Content accuracy and provenance disputes.** These are not security
  issues. Use the community research process described in
  [CONTRIBUTING.md](CONTRIBUTING.md) instead.
- **Spam or abuse of the community research submission flow.** See the
  "Community research" section of [README.md](README.md#community-research)
  for the current design and its limitations. This is a known,
  documented tradeoff rather than an undisclosed vulnerability.
- **The content archive itself**, once one exists, if it is hosted in a
  separate repository or service. Report issues with that archive through
  its own reporting channel.
- **Third-party dependencies.** Report vulnerabilities in a dependency
  (for example, a package under `pub.dev`) to that package's own
  maintainers. If a dependency vulnerability affects this application
  directly, a report here is still useful so the dependency can be
  updated or replaced.

## Design notes relevant to security review

- The application requires no account and performs no tracking. Local
  preferences are stored via `shared_preferences`; there is no
  authentication token or session state to protect.
- All network requests go through a single client
  (`lib/core/networking/content_api.dart`) over HTTPS. Remote content is
  treated as data, never as code: no remotely delivered content is
  evaluated or executed.
- Remote content is validated before being persisted (see
  `SyncService._isValidRecord` and the individual model `fromJson`
  constructors, which tolerate missing fields rather than trusting
  arbitrary structure).
- The community research submission flow does not accept data directly;
  submissions are handed off to GitHub's own issue-creation flow. There is
  no submission endpoint in this application to attack.
