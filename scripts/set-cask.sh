#!/usr/bin/env bash
# Sets the version and the hash of Casks/cctrack.rb and nothing else in it:
#   set-cask.sh X.Y.Z <SHA-256 of cctrack-X.Y.Z-macos.zip>
set -euo pipefail

version="${1:?usage: $0 X.Y.Z <sha256>}"
sha256="${2:?usage: $0 X.Y.Z <sha256>}"
fail() {
  echo "$*" >&2
  exit 1
}
[[ "$version" =~ ^(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$ ]] || fail "The version must be X.Y.Z, got '$version'."
[[ "$sha256" =~ ^[0-9a-f]{64}$ ]] || fail "The hash must be 64 lowercase hexadecimal digits, got '$sha256'."

cask="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/Casks/cctrack.rb"
versionLine='^  version "[0-9]+\.[0-9]+\.[0-9]+"$'
hashLine='^  sha256 "[0-9a-f]{64}"$'
[[ "$(grep -c -E "$versionLine" "$cask")" == 1 ]] || fail "$cask does not have one version line."
[[ "$(grep -c -E "$hashLine" "$cask")" == 1 ]] || fail "$cask does not have one sha256 line."
# Through a second file: the sed of macOS and the sed of Linux disagree on -i.
sed -E -e "s/$versionLine/  version \"$version\"/" -e "s/$hashLine/  sha256 \"$sha256\"/" "$cask" > "$cask.new"
mv "$cask.new" "$cask"
