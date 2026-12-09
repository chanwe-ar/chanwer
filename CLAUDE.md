# chanwer

The agent guide for this package is `AGENTS.md`, including how it is versioned and released.

@AGENTS.md

## Where it lives

The original is on Forgejo, `https://git.chanwe.ar/chanwe-ar/chanwer` (`origin`), since 2026-12-09 (Ale: «move it, chanwe-brand and the chanwer package, radar r and radar py helpers»). GitHub keeps a read-only copy that Forgejo pushes on every change: never push there (the next mirror push overwrites it); `remotes::install_github("chanwe-ar/chanwer")` and the GitHub releases keep working. `scripts/release.sh` makes each release on Forgejo first (`tea release create`, block B, Ale 2026-12-09: the desktop app downloads every component from Forgejo; the zips and their `.sha256`, and a missing file stops it), then waits for the tag to reach GitHub and makes the copy there with `gh`. Pull requests into `dev` with `tea`: `tea pr create --repo chanwe-ar/chanwer --base dev --head <branch>`, then `tea pr merge --repo chanwe-ar/chanwer --style merge <n>` and `git push origin --delete <branch>`. Each pull request runs `.forgejo/workflows/gate.yml` (`R CMD check`).
