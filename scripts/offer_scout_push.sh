#!/usr/bin/env bash
#
# Offer Scout — daily git push helper.
# Usage:
#   offer_scout_push.sh [YYYY-MM-DD]     # date defaults to today (Asia/Colombo)
#
# Commits everything under md/ with the standard message, then syncs with
# origin/main (pull --rebase) and pushes. Safe to re-run: exits 0 with
# "nothing to commit" when there are no new changes.
#
set -euo pipefail

REPO_DIR="/home/z/my-project/post-idea-finder"
COMMIT_NAME="Offer Scout"
COMMIT_EMAIL="offerscout@users.noreply.github.com"

DATE="${1:-$(TZ=Asia/Colombo date +%F)}"

cd "$REPO_DIR"

if ! git remote get-url origin >/dev/null 2>&1; then
  echo "ERROR: git remote 'origin' is not configured in ${REPO_DIR}." >&2
  exit 1
fi

# Locate today's offers file (md/YYYY-MM-DD-offers.md, or the latest -N variant)
MD_FILE="$(ls md/${DATE}-offers*.md 2>/dev/null | sort -V | tail -n 1 || true)"
if [[ -z "$MD_FILE" ]]; then
  echo "ERROR: no offers file for ${DATE} (expected md/${DATE}-offers.md). Write it before pushing." >&2
  exit 1
fi

# New-offer count comes from the file's own Summary line.
COUNT="$(grep -m1 -oP '^\*\*Summary:\*\* \K[0-9]+' "$MD_FILE" || echo 0)"

git add md/

if git diff --cached --quiet; then
  echo "Nothing new to commit for ${DATE} (${MD_FILE} already pushed)."
else
  git -c user.name="$COMMIT_NAME" -c user.email="$COMMIT_EMAIL" \
    commit -m "offers: ${DATE} (${COUNT} new)"
  echo "Committed ${MD_FILE} (${COUNT} new offers)."
fi

git pull --rebase origin main
git push origin main

echo "PUSH OK: origin/main is up to date for ${DATE}."
