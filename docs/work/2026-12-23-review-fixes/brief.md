# Brief: Totals count every visible character, and Track Session Gold works
Asked by Krowi. Source: a review of the addons on 2026-12-23, asked for together with its fixes.
Status: done, signed (agent, 2026-12-23)

## What you want and why
The money tooltip's totals left out the characters past the maximum shown, and turning Track Session Gold on or off gave an error.

## Done when
1. The totals add up every character the player did not hide, whatever the maximum is. Evidence: `repro.lua`; in game at 5, 10, 30 and 100.
2. The "more characters" line counts the visible characters left out, not the hidden ones. Evidence: `repro.lua` for the hidden ones; in game for the number (11 and 6).
3. Track Session Gold switches without an error. Evidence: `repro.lua`; in game, off and on.

## Root cause
`Tooltip.lua` left the loop at the maximum, before it had added the rest to the totals, and counted hidden characters as left out. `Menu.lua` called `addon.LDB.Update()` without its object.

## Decisions
None for Krowi: each fix makes the addon do what its own text already says. Decided by the session, because each keeps the change small or does what the game already does:
- A fix merges when it ran in game; a part of it that could not be reached there is proven by its test alone, and *Done when* says so.
- A character the player hid counts in no total, in no "more characters" number and in no shown place.
- Nobody left out: no "more characters" line.

Brief check: 2026-12-23, Sonnet, 13 cases, 1 conflicts, 3 gaps: each fixed in the text or answered under *Decisions*. Run again on the revised text: 18 cases, 0 conflicts, 0 gaps

## Rollout
1. A pull request into `main`, merged by the session once the review is clean.
2. The release, later and on Krowi's go.

## Undo
Revert the PR's merge commit on `main`. Nothing is live for players until a release; a local client gets the old code back with `Deploy.ps1`.

## Areas of concern
- Data leaving the machine, money, live devices, anything irreversible: none in the rollout.
- None beyond the kit's list: no hook, no protected call, no saved variable changes shape.
- Every client the TOC claims, other addons on the same frames, saved variables, locales, data snapshots: checked, no change beyond what is named above; no text shown in game changes.

### Rules nothing enforces
The review before the merge.

## Needs you
None now. The release is asked for when it is next.

## Out of scope
- The release.