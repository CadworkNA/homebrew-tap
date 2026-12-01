#!/usr/bin/env bash
# Checks the cctrack cask of this checkout, on macOS with Homebrew: style and audit, then a real install from the
# published download, the checks that it is the app of the cask's version, signed by the expected Developer ID and
# notarised, and the uninstall. It installs and removes cctrack on the machine it runs on: for CI.
set -euo pipefail

# The Team ID of the Developer ID that signs the macOS releases of cctrack.
team=N46JCNRCC3

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cask="$repo/Casks/cctrack.rb"
fail() {
  echo "$*" >&2
  exit 1
}

# This checkout is the tap: brew reads the cask as it is here, not as it is on main.
brew update
taps="$(brew --repository)/Library/Taps/cadworkna"
mkdir -p "$taps"
ln -sfn "$repo" "$taps/homebrew-tap"
brew --version
brew trust --cask cadworkna/tap/cctrack

ruby -c "$cask"
brew style "$cask"
brew audit --cask --strict --online cadworkna/tap/cctrack
brew install --cask cadworkna/tap/cctrack

version="$(sed -n -E 's/^  version "(.*)"$/\1/p' "$cask")"
app=/Applications/cctrack.app
[[ -d "$app" ]] || fail "$app is missing."
found="$(cctrack-line --version)"
[[ "$found" == "cctrack-line $version" || "$found" == "cctrack-line $version "* ]] || fail "cctrack-line says '$found'; the cask says $version."
for code in "$app" "$app/Contents/MacOS/cctrack-line"; do
  details="$(codesign --display --verbose=2 "$code" 2>&1)"
  grep -qx "TeamIdentifier=$team" <<< "$details" || fail "$code is not signed by $team: $details"
done
codesign --verify --deep --strict --verbose=2 "$app"
xcrun stapler validate "$app"
assessment="$(spctl --assess --type execute --verbose=2 "$app" 2>&1)"
echo "$assessment"
grep -q 'source=Notarized Developer ID' <<< "$assessment" || fail "Gatekeeper does not accept $app as notarised."

brew uninstall --cask cadworkna/tap/cctrack
[[ ! -e "$app" ]] || fail "$app is still there after the uninstall."
if command -v cctrack-line > /dev/null; then fail "cctrack-line is still on the PATH after the uninstall."; fi
