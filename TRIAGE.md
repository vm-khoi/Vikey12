# Triage

How pull requests and issues on Vikey12 are labelled, checked and closed.

## Labels

| Label | Covers |
|---|---|
| `area:macos` | `App/`, `project.yml`, the macOS app and login helper |
| `area:engine` | `Engine/`, shared typing behaviour and regression tests |
| `area:tooling` | `Tools/`, `.github/`, CI and documentation |

**Kind:** `correctness` means something works incorrectly, including security or privacy issues; `taste` means a behaviour or design choice that needs maintainer judgement.

## Issues

1. Check whether a merged change or release already fixed the issue.
2. Close duplicates, spam, unrelated reports or issues already fixed, explaining why.
3. Apply relevant area and kind labels.
4. Attempt reproduction on the released macOS build when practical. Only mark an issue reproducible after an actual attempt or code confirmation.
5. Ask for missing version or reproduction details in the reporter's language.

## Pull requests

1. Review the diff for correctness, edge cases, consistency with [DECISIONS.md](DECISIONS.md), and security-sensitive changes.
2. UI or behaviour changes should include a screenshot or short demo.
3. Run relevant tests and inspect CI results. Do not execute untrusted contributor code on maintainer machines.
4. Only the maintainer merges.
