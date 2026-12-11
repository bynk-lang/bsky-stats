#!/usr/bin/env bash
# End-to-end scenarios, run by bynk-lang/bynk-dev against the app served with
# `bynk dev`. BYNK_DEV_URL is the app's base URL. A failing command fails the
# run (the script runs under `bash -eo pipefail`).
#
# The collector is not fired here, so the run never depends on Bluesky being up.
# The unit tests cover it with a stubbed feed.
set -euo pipefail

url="${BYNK_DEV_URL:?run this through bynk-lang/bynk-dev}"

# Fetch a path, print the body, and fail unless the status is the expected one.
expect_status() {
  local want="$1" path="$2" body got
  body=$(mktemp)
  got=$(curl -sS -o "$body" -w '%{http_code}' "$url$path")
  if [ "$got" != "$want" ]; then
    echo "::error::GET $path: expected $want, got $got: $(cat "$body")"
    exit 1
  fi
  cat "$body"
}

echo "the dashboard reads the migrated database and starts empty"
home=$(expect_status 200 /)
grep -q 'Nothing collected yet' <<<"$home"

echo "an unknown post is not found"
expect_status 404 /post/missing >/dev/null

echo "the dashboard is served as a page with a content security policy"
headers=$(curl -sS -D - -o /dev/null "$url/")
grep -qi '^content-type: text/html' <<<"$headers"
grep -qi '^content-security-policy: ' <<<"$headers"
