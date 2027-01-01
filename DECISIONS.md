# Decisions

The decisions that shape `chanwer`. Earlier ones are dated in `ELEPHANT.md` and described in `NEWS.md`.

| Id | Date | Decision | Who |
|---|---|---|---|
| D-0001 | 2026-10-30 | Charts and tables follow CHANWE v2 and read every colour, width and radius from the brand's generated tokens, never typed by hand (3.0.0). | Ale |
| D-0002 | 2026-12-09 | The original lives on Forgejo; GitHub is a read-only copy; releases are made on Forgejo first. | Ale |
| D-0003 | 2026-12-10 | The social-post templates (`chanwe_social()`: portrait, story, square, desktop, print, print landscape; styles A, C, D, obsidian, orange) are what Radar's R service draws for Claude (Radar D145–D152, 3.7.0). | Ale |
| D-0004 | 2026-12-10 | The orange style is the brand orange «a sangre» full bleed, everything in white, with a very light white gloss from the top-right corner; never a darker or «subtle» orange (Radar D152, brandbook D-0155). | Ale |
| D-0005 | 2027-01-01 | A table marks at most one column, the one that matters: `focus`, by name, in `chanwe_kbl()`, `chanwe_gt()` and `chanwe_reactable()`; an ink tab and bold values on white. In a report's exhibit the other columns keep their black lines. chanwer writes the call and chanwe-brand draws the exhibit's table, so that look lives in one place. | Ale |
