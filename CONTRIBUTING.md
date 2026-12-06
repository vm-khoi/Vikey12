# Contributing to Vikey12

Thanks for helping improve the macOS app. Bug fixes, typing-engine improvements and documentation updates are welcome.

## AI-written code is welcome

Use Claude, Copilot, Cursor or anything else. You do not need to identify which parts an AI wrote. You do need to understand the change and test it yourself.

## What a pull request needs

1. **Show it.** A UI or behaviour change should include a screenshot or short demo video.
2. **Before and after.** Explain what happened before and what happens after.
3. **Tests.** Add cases for changed typing behaviour (see below).
4. **One change per pull request.** Keep changes focused and reviewable.

## Where tests go

| Area | Add cases to | Run |
|---|---|---|
| Typing rules (Telex, auto switch, spelling) | `Tools/autoswitch/rules/rules.tsv`, with a decision in `DECISIONS.md` for new rules | `Tools/autoswitch/check.sh` |
| macOS app | Relevant app code and manual macOS verification | Generate with XcodeGen and build `Vikey12.xcodeproj` |

The engine test script runs shared typing regression cases and golden snapshots. Review any changed output and explain why it changed.

## Before you open the pull request

- Run relevant tests and build the macOS app where possible.
- No secrets, keys or personal data in code or screenshots.
- Vikey12 is GPL-3.0. By contributing, you agree your code is released under the same license.
