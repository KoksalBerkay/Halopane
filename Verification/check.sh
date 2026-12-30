#!/bin/bash
# Everything that can be checked without glasses or an iPhone. GitHub runs the same script.
#   Verification/check.sh          all parts
#   Verification/check.sh format   only one: format, app-tests, adapter-tests, logic
set -uo pipefail
cd "$(dirname "$0")/.."
# The small command line tools have no XCTest. Use Xcode for this script if it is installed.
if [ -z "${DEVELOPER_DIR:-}" ] && [ "$(xcode-select -p)" = /Library/Developer/CommandLineTools ] \
  && [ -d /Applications/Xcode.app ]; then
  export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
fi

part_format() {
  local bad=0 raw
  xcrun swift-format lint --strict --configuration .swift-format -r \
    Sources Tests Verification AdapterTracking/Sources AdapterTracking/Tests || bad=1
  xcrun clang-format --dry-run --Werror Sources/PrivateWebPortal/*.[mh] || bad=1
  for file in Resources/*.js; do node --check "$file" || bad=1; done
  raw="$(grep -rn 'asyncAfter' Sources --include='*.swift' | grep -v '^Sources/App/Delay.swift:')"
  if [ -n "$raw" ]; then
    echo "$raw"
    echo "Name the delay in Sources/App/Delay.swift and say what it waits for."
    bad=1
  fi
  return $bad
}
part_app-tests() { swift test -j 4; }
part_adapter-tests() { swift test -j 4 --package-path AdapterTracking; }
part_logic() {
  Verification/logic-tests.sh && node Verification/catalog-scroll.cjs && node Verification/shorts-scroll.cjs
}

if [ $# -gt 0 ]; then "part_$1"; exit; fi

out="$(mktemp -d)"; trap 'rm -rf "$out"' EXIT
parts=(format app-tests adapter-tests logic); pids=()
for part in "${parts[@]}"; do "part_$part" > "$out/$part" 2>&1 & pids+=($!); done
failed=0
for i in "${!parts[@]}"; do
  if wait "${pids[$i]}"; then echo "ok      ${parts[$i]}"
  else failed=1; echo "FAILED  ${parts[$i]}"; tail -40 "$out/${parts[$i]}"; fi
done
exit $failed
