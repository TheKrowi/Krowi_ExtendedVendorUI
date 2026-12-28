# Brief: Every text in every language
Asked by Krowi, 2026-12-27: "As we did with achievement filter, add every text in every language and manage them on CurseForge." Source: the audit of 2026-12-27.
Status: draft

## What you want and why
Players in five languages see a mix of their language and English, and players in five other languages see only English. After this, every text of the addon shows in each of the ten languages World of Warcraft has besides English, as in [Krowi_AchievementFilter](https://github.com/TheKrowi/Krowi_AchievementFilter). The texts are on CurseForge, where translators can improve them.

Missing on the branch this starts from, of 153 texts: German 45, French 65, Italian 71, Russian 21, Chinese (Simplified) 10. Spanish (Spain and Mexico), Korean, Portuguese (Brazil) and Chinese (Traditional) had no file.

## Done when
1. Every language has every English text, once, with the same `{names}`, `%d` and `%s`, and is loaded by `Localization/Files.xml`. Evidence: `check-locales.lua` prints 0 failed.
2. The new and changed texts say what the English says. Evidence: a blind translation back into English, its doubts listed in `plan.md` with what became of them.
3. Texts that were wrong are corrected: a wrong meaning, a typing error, a text about another window. Evidence: the list in `plan.md`.
4. After the merge, CurseForge has every text in every language. Evidence: the export prints "CurseForge now has every enUS phrase" and "CurseForge has them all". *(After the merge.)*

## Decisions
All decided by the session, following what Krowi chose for Krowi_AchievementFilter on 2026-12-06 (its `docs/work/2026-12-06-translation-sweep`).
- **One pull request for all languages.** There are 153 texts, against 1,299 there.
- **The session writes the texts,** and a blind translation back into English checks them. A translator's taste stays; only errors are changed.
- **ElvUI's own option names stay English** where the text tells the player what to look for in ElvUI, in the languages that had no text yet.
- **The branch builds on `feature/2026-12-27-krowi-options`,** which adds 33 of the texts, and merges after it.

## Rollout
1. Merge after the options window.
2. Export to CurseForge from the updated `main` (standing permission).
3. It ships with the next release, which waits for Krowi's go.

## Undo
Revert the merge commit. No saved setting is involved.

## Areas of concern
- Data leaving the machine: the texts go to the addon's public CurseForge project.
- Money, live devices, anything irreversible: none.
- Taint: no code changes.

### Rules nothing enforces
That a new text goes into every language: `CLAUDE.md` says so, `check-locales.lua` shows it when run.

## Needs you
None.

## Out of scope
The texts of the libraries. Krowi_Util has no Spanish, Korean, Portuguese or Chinese (Traditional) and gaps in Italian and Russian ("Show minimap icon", "Loaded", "Special thanks"); it is changed and released in its own repo. The other libraries have all languages.
