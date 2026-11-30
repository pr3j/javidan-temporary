# Contributing to Javidan

Javidan is a curated archive rather than an open write target: every
claim it displays carries a source and an honest confidence level, and
that standard applies to how content enters the project as much as to
what is already in it. This document covers two kinds of contribution:
code changes to the application, and community research submissions to
the archive's content.

## Code contributions

Standard fork-and-pull-request workflow. Before opening a pull request:

- Run `flutter analyze` and `flutter test` locally; both should pass.
- If your change touches the sync engine, the manifest, or content
  parsing, test it against [`dev/local-content/`](dev/local-content/)
  rather than only unit tests — it's a working local content host that
  takes seconds to start and exercises the real HTTP path.
- Match the existing architecture: the UI never calls `AppDatabase` or
  `ContentApi` directly, only through a repository; new screens follow
  the design system in `lib/core/design_system/` rather than introducing
  ad hoc styling.
- Add or update tests for any behavioral change. See
  [Testing](README.md#testing) in the README for the current test layout
  and conventions.
- Keep pull requests scoped to one change. A refactor and a feature in the
  same pull request are harder to review and harder to revert
  independently if something is wrong.

Architectural questions or larger changes are worth raising as an issue
before significant implementation work, so the direction can be discussed
first.

## Community research

Community research is how content — people, festivals, calendar systems,
Shahnameh associations, historical claims — enters the archive. There is
deliberately no single authoritative research document behind this
project's calendar and historical content; see
[Community research](README.md#community-research) in the README for the
reasoning. This section covers the mechanics.

### How a submission is reviewed

1. **Submission.** Either through the app ("Contribute research", or
   "Suggest a correction" and "Something to add?" on a person or event
   page) or directly by opening a
   [community research issue](../../issues/new?template=community_research.yml)
   on GitHub. Both paths produce the same structure; see
   `.github/ISSUE_TEMPLATE/community_research.yml`.
2. **Discussion.** The issue is public. Anyone, not only maintainers, can
   add sources, raise concerns, or support the claim. The discussion is
   the review; it is not a formality preceding an automatic merge.
3. **Classification.** A reviewer confirms or revises the contributor's
   own assessment of evidence status: `attested`, `probable`,
   `traditional`, `reconstructed`, `disputed`, or `unknown`. See
   `lib/shared/models/evidence.dart` for what each classification means;
   it is the same classification the application displays to readers.
4. **Incorporation.** Once a submission is settled, a maintainer converts
   it into an actual content record, in the JSON shape documented in
   [Content architecture](README.md#content-architecture), and it ships
   with the next content release. This does not require a change to the
   Flutter application itself; content and application are deliberately
   separate.

### Writing a good submission

- Cite a source where possible. A claim without one is still welcome —
  mark it `unknown` or `traditional` and say so plainly — but a claim with
  a real citation moves through review faster.
- State what you are uncertain about. "The date is well attested, but I
  am not sure about the regional variation" is more useful than leaving
  the uncertain part unmentioned.
- Keep one topic per issue. Several unrelated corrections in a single
  submission are harder to review and harder to discuss individually.

### Reviewer notes

- Reviewing does not require maintainer status. Sourcing and evidence
  discussion from anyone with relevant knowledge is valuable, and is
  often more valuable than a maintainer's own familiarity with a specific
  regional or historical topic.
- When uncertain between two evidence levels, prefer the more
  conservative one. A `traditional` claim is easy to upgrade to
  `attested` later, once a primary source is found; walking back an
  `attested` claim that turns out to be weaker than it looked is costlier.
- If a submission is spam or not a good-faith contribution, close it and
  remove the `community-research` label rather than deleting the issue.
  A visible record of what was rejected, and why, is part of keeping the
  archive's provenance honest.

### Required repository setup

The in-app contribution form and the issue template both attach labels
that GitHub applies automatically only if they already exist in the
repository. For submissions from users without write access, labels
referenced in a pre-filled URL that do not already exist are silently
dropped rather than created. Before either submission path will label
issues correctly, create these labels once:

- `community-research`
- `topic: people`
- `topic: shahnameh`
- `topic: calendar`
- `topic: history`
- `topic: other`
