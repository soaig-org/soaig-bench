#!/bin/sh
# Checks that the scripts still work: every measure is there, and no request fails.
# The rounds are too short for the numbers to mean anything.
#
#   ./test.sh [run|compare|tls|waf]...
set -eu
cd "$(dirname "$0")"

output=$(mktemp)
trap 'rm -f "$output"' EXIT

# A script prints each measure as "name: requests/s p50 p99 errors ...", on its standard error.
check() { # SCRIPT MEASURES RESULTS: how many of them it must print, RESULTS for the calculator
  echo "== $1.sh"
  MINIMUM=0 "./$1.sh" 1 1 > "$output" 2>&1 || { cat "$output" >&2; exit 1; }
  awk -v measures="$2" -v results="$3" '
    /: [0-9.]+ [0-9.]+ [0-9.]+ [0-9]+( |$)/ { count++; sub(/.*: /, ""); failed += $1 == 0 || $4 > 0 }
    /^MEASURE \{.*\}$/ { calculator++ }
    END { exit count != measures || calculator + 0 != results || failed }' "$output" ||
    { cat "$output" >&2; echo "FAILED: $1.sh misses a measure, or some requests failed" >&2; exit 1; }
}

[ $# -gt 0 ] || set -- run compare tls waf
for script in "$@"; do
  case $script in
    run) check run 8 3 ;;
    compare)
      gateways=${GATEWAYS:-soaig kong apisix traefik tyk higress}
      measures=$((3 * $(echo "$gateways" | wc -w)))
      # It has no result in the last scenario.
      case $gateways in *traefik*) measures=$((measures - 1)) ;; esac
      check compare "$measures" 0
      ;;
    tls) check tls 8 8 ;;
    waf) check waf 12 3 ;;
    *) echo "Unknown script: $script" >&2; exit 2 ;;
  esac
done
