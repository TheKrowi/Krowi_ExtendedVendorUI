# Spike: KEVU's locale files picked by the .toc, without AceLocale

Spike only, never merged. The same spike as Krowi_AchievementFilter's (TheKrowi/Krowi_AchievementFilter, branch `spike/2026-12-09-locale-toc`, `docs/work/2026-12-09-locale-toc/plan.md`), run on every client KEVU supports (Krowi, 2026-12-09: "Also spike the kevu clients"). Krowi_Util is unchanged.

## What the spike changes

- `Localization/Locale.lua`: KEVU's own text table (`addon.L`; a key no file has reads as itself) and the writer the locale files fill it through (`true` stored as the key, as CurseForge exports it).
- Each locale file's head, above `AUTOGENTOKEN`: `local L = addon.NewLocaleWriter("<lang>")` instead of `addon.Localization.NewLocale(...)`, without `if not L then return end`. The phrases are untouched.
- The `.toc` lists the locale files itself (`Localization/Files.xml` deleted): enUS unconditionally, every other language with `[AllowLoadTextLocale <lang>]`.
- `Localization/Shared.lua`: "Appearance Sets" reads Ensembles and Arsenals from `addon.L`; the swap of `addon.L` at its end is gone.
- Spike-only: `Spike.lua` and `SpikeEnd.lua` time the locale files and record which ran into `KrowiEVU_LocaleSpike`; `ProbeSuffix` (`file [AllowLoadTextLocale enUS]`) and `ProbeColon` (`[AllowLoadTextLocale: enUS] file`) test the two syntaxes.

## Results (2026-12-09, Krowi's normal addon list, every client English)

| Client | Build | Variant | Login | Reloads | Lua memory during the files | Files that ran |
|---|---|---|---|---|---|---|
| Retail | 120107 | A: `main` (AceLocale, all 6 files) | 6.4 ms | 1.0, 1.0 ms | 166 KB | all |
| Retail | 120107 | B: the spike | 19.5 ms | 0.5, 0.6 ms | 65 KB | enUS |
| Mists | 50504 | B | 3.1 ms | 0.5, 0.5 ms | 64 KB | enUS |
| Anniversary | 20506 | B | 7.0 ms | 0.5, 0.6 ms | 65 KB | enUS |
| Era | 11509 | B | 9.5 ms | 0.5, 0.5 ms | 65 KB | enUS |
| Forever | 16001 | B | 10.8 ms | 0.6, 0.6 ms | 65 KB | enUS |

- `[AllowLoadTextLocale]` works on all five clients, in both syntaxes: the five other languages never ran, and both probes loaded.
- 127 texts on every client, as on `main`; the sampled texts ("Appearance Sets", "Direction", "Icon Left click", a missing key) read the same. No KEVU Lua error on any client (BugGrabber, after the runs).
- The login figure is one load, read from disk right after the client starts; the reloads are the comparable ones. KEVU's locale files are small (38 KB), so the time saved is about half a millisecond per load.

## German Era and Retail (2026-12-09, Krowi switched both clients to deDE)

From here on `SpikeEnd.lua` also saves every text, so a run before and after the change can be compared in full. Variant A ran as the A commit's `.toc` and locale files with that recorder.

| Client | Variant | Login | Reloads | Lua memory during the files | Files that ran |
|---|---|---|---|---|---|
| Era deDE | A: `main` | 1.6 ms | 1.05, 1.06 ms | 167 KB | all |
| Era deDE | B: the spike | 2.4 ms | 0.56, 0.59 ms | 87 KB | enUS, deDE |
| Retail deDE | B: the spike | 2.7 ms | 0.55, 0.62 ms | 86 KB | enUS, deDE |

- On Era all 127 texts are the same before and after: none only before, none only after, none different.
- The English probes did not load on the German clients, and the German file did.
- No KEVU Lua error from the spike. Variant A on Era logged six AceLocale "Missing entry" errors: the recorder's deliberate missing key (and BugGrabber reading the table's `ToDebugString`). On Era the AceLocale copy in use was Krowi_Brokers_Currency's, and KEVU's table there is not silent; on Retail the same read gave no error. The spike's own table returns a missing key without an error.

## Not checked

- `Sync-Localization.ps1`'s report on these files (refused by auto mode in the KAF spike; it reads only below `AUTOGENTOKEN`).
- Variant A on the clients other than Retail.