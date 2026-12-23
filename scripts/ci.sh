#!/usr/bin/env bash
# Usage: scripts/ci.sh "message". Check, commit, push, wait for CI, report.
cd "$(dirname "$0")/.."
[ -n "$1" ] || { echo 'usage: scripts/ci.sh "message"'; exit 2; }
scripts/check.sh >/dev/null || { scripts/check.sh; exit 1; }
git add -A
git diff --cached --quiet || git commit -qm "$1" || exit 1
git push -q origin main || exit 1
sha=$(git rev-parse HEAD)
for _ in $(seq 30); do
    id=$(gh run list --commit "$sha" --limit 1 --json databaseId -q '.[0].databaseId')
    [ -n "$id" ] && break
    sleep 4
done
[ -n "$id" ] || { echo "error: no CI run for $sha"; exit 1; }
gh run watch "$id" --exit-status --interval 20 >/dev/null 2>&1
status=$(gh run view "$id" --json conclusion -q .conclusion)
rm -rf out
gh run download "$id" -n out -D out >/dev/null 2>&1 || echo "error: no artifact (run $id)"
if [ "$status" = success ] && [ ! -s out/errors.txt ]; then
    ls "$PWD"/out/*.png
    echo "CI OK"
else
    cat out/errors.txt 2>/dev/null
    echo "CI FAILED ($status, run $id)"
    exit 1
fi
