#!/bin/bash
# The monthly paper update, run on the Redwood server by a systemd timer (server/README.md): fetch everyone's papers,
# embed new ones, rebuild the papers data, check the site still builds, then commit and push to main, which
# redeploys the site. By hand, on the server:
#   ~/redwood-website/scripts/papers/update.sh             # the real thing
#   ~/redwood-website/scripts/papers/update.sh --dry-run   # everything but the commit and push
# It refuses to push if the number of papers on the Papers page drops by more than 10%.
set -euo pipefail
cd "$(dirname "$0")/../.."
DRY_RUN=$([ "${1:-}" = "--dry-run" ] && echo 1 || true)
PY=${PAPERS_PYTHON:-$HOME/papers-venv/bin/python}   # made by server/setup.sh: numpy, requests, bs4, torch, ...
export SPECTER2_PYTHON=$PY
log() { echo "$(date -u +%FT%TZ) $*"; }
count() { "$PY" -c "import json; print(len(json.load(open('site/src/data/papers.json'))['papers']))"; }

# Pushing uses the bot's GitHub token, from bot/.env.
TOKEN=$(sed -n 's/^GITHUB_TOKEN=//p' bot/.env)
AUTH=(-c "http.extraheader=Authorization: Basic $(printf 'x-access-token:%s' "$TOKEN" | base64 -w0)")
BOT=(-c "user.name=Redwood Website Bot" -c "user.email=redwood-website-bot@users.noreply.github.com")

log "updating the code"
git "${AUTH[@]}" pull -q --ff-only
before=$(count)

cd scripts/papers
for step in fetch enrich build embed layout build auto_review; do   # build twice: it reads layout's flags.json
  log "step: $step.py"
  "$PY" "$step.py"
done
cd ../..
after=$(count)
log "papers on the page: $before before, $after now"
if (( after * 10 < before * 9 )); then
  log "FAILED: the paper count dropped by more than 10%; not pushing. Look at what fetch.py got."
  exit 1
fi

log "checking the site builds"
(cd site && npm ci --no-audit --no-fund --silent && npm run build --silent > /dev/null)

PATHS=(papers-db site/src/data/papers.json site/src/data/papers-map.json)
if [ -z "$(git status --porcelain -- "${PATHS[@]}")" ]; then
  log "done: no changes"
  exit 0
fi
git --no-pager diff --stat -- "${PATHS[@]}"
if [ -n "$DRY_RUN" ]; then
  log "done (dry run): not committed. Undo with: git checkout -- ${PATHS[*]}"
  exit 0
fi
git add -- "${PATHS[@]}"
git "${BOT[@]}" commit -q -m "Monthly paper update: $after papers on the page (was $before)"
git "${AUTH[@]}" push -q
log "done: pushed $(git rev-parse --short HEAD)"
