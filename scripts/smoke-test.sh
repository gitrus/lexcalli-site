#!/usr/bin/env bash
# Smoke-test a served copy of the site: deployed, or local via `wrangler dev`.
#
#   scripts/smoke-test.sh [BASE_URL]    # default https://lexcalli.gitrus.dev
#
# ATTEMPTS=N rerun the whole suite up to N times (default 1), RETRY_DELAY=S
# seconds apart (default 10), while a deploy propagates.
set -uo pipefail

base="${1:-https://lexcalli.gitrus.dev}"
base="${base%/}"
attempts="${ATTEMPTS:-1}"
delay="${RETRY_DELAY:-10}"

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
failures=0

fail() {
  echo "FAIL $1: $2"
  failures=$((failures + 1))
}

# check PATH STATUS NEEDLE: GET without following redirects; expect STATUS, a
# body containing NEEDLE, and the security headers from public/_headers.
check() {
  local path="$1" want="$2" needle="$3" got
  if ! got="$(curl -sS --max-time 15 -o "$tmp/body" -D "$tmp/headers" \
    -w '%{http_code}' "$base$path")"; then
    fail "$path" "request failed"
    return
  fi
  if [[ "$got" != "$want" ]]; then
    fail "$path" "status $got, want $want"
  elif ! grep -qF -- "$needle" "$tmp/body"; then
    fail "$path" "body lacks '$needle'"
  elif ! grep -qi "^content-security-policy: default-src 'none'" "$tmp/headers"; then
    fail "$path" "no Content-Security-Policy header"
  else
    echo "ok   $path"
  fi
}

run_checks() {
  check / 200 "<title>Lexcalli: learn words in context</title>"
  check /style.css 200 "--accent"
  check /demo.js 200 "showAnswer"
  check /mountains.svg 200 "<svg"
  check /icon.png 200 "PNG"
  check /this-page-does-not-exist 404 "Page not found"
  # _headers configures Cloudflare and must not be served itself.
  check /_headers 404 "Page not found"
}

for ((i = 1; i <= attempts; i++)); do
  failures=0
  run_checks
  if ((failures == 0)); then
    echo "All checks passed for $base"
    exit 0
  fi
  if ((i < attempts)); then
    echo "$failures check(s) failed, retrying in ${delay}s ($i/$attempts)"
    sleep "$delay"
  fi
done
echo "$failures check(s) failed for $base"
exit 1
