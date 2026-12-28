#!/usr/bin/env bash
set -euo pipefail

die() {
  echo "update-cask: $*" >&2
  exit 1
}

[[ $# -eq 3 ]] || die "usage: $0 <cask> <version> <sha256>"
cask=$1 version=$2 sha256=$3

[[ $cask =~ ^[a-z0-9][a-z0-9-]*$ ]] || die "invalid cask name: $cask"
[[ $version =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || die "invalid version: $version"
[[ $sha256 =~ ^[0-9a-f]{64}$ ]] || die "invalid sha256: $sha256"

file=$(cd "$(dirname "$0")/../.." && pwd)/Casks/$cask.rb
[[ -f $file ]] || die "no such cask: $file"

updated=$(sed -E \
  -e "s|^(  version \")[^\"]+(\")\$|\1$version\2|" \
  -e "s|^(  sha256 \")[0-9a-f]{64}(\")\$|\1$sha256\2|" \
  "$file")

[[ $(grep -cE "^  version \"$version\"\$" <<< "$updated") == 1 ]] ||
  die "couldn't set the version in $file"
[[ $(grep -cE "^  sha256 \"$sha256\"\$" <<< "$updated") == 1 ]] ||
  die "couldn't set the sha256 in $file"

printf '%s\n' "$updated" > "$file"
