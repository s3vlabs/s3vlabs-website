#!/usr/bin/env bash
# Build the static site for Cloudflare Pages into ./dist.
#
# Why a build step at all (the site is plain HTML):
#   1. Keep internal files off the public site. Everything in the repo is
#      published unless excluded here: repo files,
#      explorations/ (design drafts), READMEs, repo config.
#   2. Keep clean URLs without a trailing slash (/terms, not /terms/), which
#      is what every canonical tag and sitemap entry uses. Cloudflare Pages
#      redirects a directory index (terms/index.html) to /terms/, so each
#      dir/index.html is flattened to dir.html, which Pages serves at /dir.
#
# Pages settings: build command `bash scripts/build-pages.sh`, output `dist`.
set -euo pipefail

cd "$(dirname "$0")/.."
OUT=dist

rm -rf "$OUT"
mkdir -p "$OUT"

# Denylist rather than allowlist, so new public pages (e.g. download/ from
# the launch-flip branch) ship without touching this script.
# tar rather than rsync: it is present on every build image.
tar -cf - \
  --exclude='./.git' \
  --exclude='./.github' \
  --exclude='./.vercel' \
  --exclude='./.wrangler' \
  --exclude='./.screenshots' \
  --exclude='.DS_Store' \
  --exclude='./.env*' \
  --exclude='./.gitignore' \
  --exclude="./$OUT" \
  --exclude='./docs' \
  --exclude='./scripts' \
  --exclude='./node_modules' \
  --exclude='./explorations' \
  --exclude='*.md' \
  --exclude='./vercel.json' \
  --exclude='./package.json' \
  --exclude='./package-lock.json' \
  --exclude='./wrangler.toml' \
  . | tar -xf - -C "$OUT"

# Flatten dir/index.html -> dir.html (deepest first; the root index.html stays).
find "$OUT" -mindepth 2 -name index.html -print0 \
  | sort -rz \
  | while IFS= read -r -d '' f; do
      dir=$(dirname "$f")
      mv "$f" "$dir.html"
      rmdir "$dir" 2>/dev/null || true   # keep the dir if it still holds assets or sub-pages
    done

echo "Built $(find "$OUT" -type f | wc -l | tr -d ' ') files into $OUT/"
