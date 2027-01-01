#!/usr/bin/env bash
# Publishes a release of chanwer: tag vX.Y.Z-r2 on main, and the same release on Forgejo (git.chanwe.ar, where CHANWE
# Espacios' desktop app downloads it from) and on GitHub (its read-only copy), with the NEWS.md notes for X.Y.Z,
# chanwer-vX.Y.Z.zip, the package source as `R CMD build` sees it (.Rbuildignore
# applied; install with remotes::install_local("chanwer-vX.Y.Z.zip")), and
# chanwer-catalogue-vX.Y.Z.zip, the chart catalogue for the brand library
# (chanwer-catalogue.json and images/, from scripts/export-catalogue.R). Each zip goes with its .sha256.
#
#   scripts/release.sh 2.7.0
set -euo pipefail
version=${1:?usage: scripts/release.sh X.Y.Z}
[[ $version =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "not a X.Y.Z version: $version" >&2; exit 1; }
# Tags carry the release line since 2026-12-13 (every CHANWE version restarted at 0.9.0): vX.Y.Z-r2. File names stay vX.Y.Z.
tag="v$version-r2"; ftag="v$version"; name=chanwer
cd "$(git rev-parse --show-toplevel)"
[ "$(git branch --show-current)" = main ] || { echo "release from main" >&2; exit 1; }
[ -z "$(git status --porcelain)" ] || { echo "the working tree has uncommitted changes" >&2; exit 1; }
git fetch -q origin main
[ "$(git rev-parse HEAD)" = "$(git rev-parse origin/main)" ] || { echo "main is not the same as origin/main" >&2; exit 1; }
! git rev-parse -q --verify "refs/tags/$tag" >/dev/null || { echo "$tag already exists; never move a published tag" >&2; exit 1; }
fj_repo=chanwe-ar/chanwer
command -v tea >/dev/null || { echo "tea is not installed: the release is made on Forgejo with it" >&2; exit 1; }
command -v jq >/dev/null || { echo "jq is not installed: it checks the Forgejo release" >&2; exit 1; }
grep -qx "Version: $version" DESCRIPTION || { echo "DESCRIPTION is not at Version: $version" >&2; exit 1; }
notes=$(mktemp)
awk -v h="# chanwer $version" '$0==h{f=1;next} f&&/^# /{exit} f' NEWS.md > "$notes"
grep -q '[^[:space:]]' "$notes" || { echo "NEWS.md has no section # chanwer $version" >&2; exit 1; }
zip="$(mktemp -d)/$name-$ftag.zip"
# Tracked files that .Rbuildignore keeps out of the package are left out of the zip too.
python3 - > "$zip.files" <<'PY'
import re, subprocess
patterns = [re.compile(line.strip()) for line in open('.Rbuildignore') if line.strip() and not line.startswith('#')]
for path in subprocess.run(['git', 'ls-files'], capture_output=True, text=True, check=True).stdout.splitlines():
    parts = path.split('/')
    if any(p.search('/'.join(parts[:i])) for p in patterns for i in range(1, len(parts) + 1)) or path.endswith('.DS_Store'):
        continue
    print(path)
PY
git archive --format=zip --prefix="$name/" -o "$zip" HEAD -- $(cat "$zip.files")
# The catalogue the brand library reads: rendered before tagging, so a failed render stops the release.
cat_dir="$(dirname "$zip")/catalogue"; cat_zip="$(dirname "$zip")/$name-catalogue-$ftag.zip"
Rscript scripts/export-catalogue.R "$cat_dir" >/dev/null
(cd "$cat_dir" && zip -qr "$cat_zip" chanwer-catalogue.json images)
# The checksums name the file alone, so `shasum -c` works where they are downloaded.
for f in "$zip" "$cat_zip"; do (cd "$(dirname "$f")" && shasum -a 256 "$(basename "$f")") > "$f.sha256"; done
assets=("$zip" "$zip.sha256" "$cat_zip" "$cat_zip.sha256")
git tag -a "$tag" -m "$name $tag"
git push -q origin "$tag"
# Forgejo first (block B, Ale 2026-12-09): the desktop app downloads every component from a Forgejo release. The same
# notes and files; a release Forgejo refuses, or one missing a file, stops the script here.
fj_assets=(); for f in "${assets[@]}"; do fj_assets+=(--asset "$f"); done
tea release create --repo "$fj_repo" --tag "$tag" --title "$name $tag" --note-file "$notes" "${fj_assets[@]}" \
  || { echo "the Forgejo release $tag could not be made (tea release create)" >&2; exit 1; }
have=$(tea api "/repos/$fj_repo/releases/tags/$tag" | jq -r '.assets[]?.name') || true
for f in "${assets[@]}"; do
  grep -qxF "$(basename "$f")" <<<"$have" || { echo "the Forgejo release $tag lacks $(basename "$f")" >&2; exit 1; }
done
# origin is Forgejo (since 2026-12-09); its push mirror copies the tag to GitHub, which keeps a copy of the release.
for _ in $(seq 60); do gh api "repos/chanwe-ar/chanwer/git/ref/tags/$tag" >/dev/null 2>&1 && break; sleep 10; done
gh api "repos/chanwe-ar/chanwer/git/ref/tags/$tag" >/dev/null || { echo "$tag did not reach GitHub in 10 minutes" >&2; exit 1; }
gh release create "$tag" "${assets[@]}" -R chanwe-ar/chanwer --title "$name $tag" --notes-file "$notes"
echo "released $tag · $(basename "$zip") · sha256 $(cut -d' ' -f1 "$zip.sha256")"
echo "catalogue · $(basename "$cat_zip") · sha256 $(cut -d' ' -f1 "$cat_zip.sha256")"
