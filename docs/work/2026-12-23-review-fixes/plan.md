# Plan: Totals count every visible character, and Track Session Gold works
Brief: [brief.md](brief.md). Status: done

## Files that change
`Tooltip.lua`, `Menu.lua`, `_Packaging/Changelog.md`

## Order of work
The fixes were built and tested in game first; the test and this folder were added before the merge. A departure from test first, made good by running the test against `main` without the fixes.

## Risks
A guard that stops too early would sell, buy or show less than asked: the uninterrupted cases in the proof cover that.

## Proof
- `& "E:\World of Warcraft Addon Development\Krowi_ClaudeKit\tools\lua51\lua.exe" docs\work\2026-12-23-review-fixes\repro.lua`: every line PASS. On `main` before the fixes: 3 of 5 fail.
- In game: Retail 12.1.7, 2026-12-23: both cases, no error from the addon.

## Follow-ups
None

## Review findings
| Finding | Fixed in | Lesson |
|---|---|---|
| None | - | none: correctness and taint were both clean |