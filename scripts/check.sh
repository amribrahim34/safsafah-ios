#!/usr/bin/env bash
# Core tests + syntax check of App files. Prints errors only, or CHECK OK.
cd "$(dirname "$0")/.."
command -v swift >/dev/null || source ~/.local/share/swiftly/env.sh
ok=1
if ! log=$(swift test --package-path Core 2>&1); then
    ok=0
    grep -E 'error:|: error|Fatal|crash' <<<"$log" | sort -u || tail -n 20 <<<"$log"
fi
mapfile -d '' files < <(find App -name '*.swift' -print0)
if ! log=$(swiftc -frontend -parse "${files[@]}" 2>&1); then
    ok=0
    grep 'error:' <<<"$log"
fi
[ $ok = 1 ] && echo "CHECK OK" || exit 1
