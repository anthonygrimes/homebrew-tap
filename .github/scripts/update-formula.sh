#!/usr/bin/env bash
set -euo pipefail

die() {
  echo "update-formula: $*" >&2
  exit 1
}

[[ $# -eq 3 ]] || die "usage: $0 <formula> <version> <sha256>"
formula=$1 version=$2 sha256=$3

[[ $formula =~ ^[a-z0-9][a-z0-9-]*$ ]] || die "invalid formula name: $formula"
[[ $version =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || die "invalid version: $version"
[[ $sha256 =~ ^[0-9a-f]{64}$ ]] || die "invalid sha256: $sha256"

file=$(cd "$(dirname "$0")/../.." && pwd)/Formula/$formula.rb
[[ -f $file ]] || die "no such formula: $file"

url=$(sed -nE 's|^  url "([^"]+)"$|\1|p' "$file")
[[ $url =~ ^(https://github\.com/[A-Za-z0-9._-]+/[A-Za-z0-9._-]+/releases/download)/([0-9]+\.[0-9]+\.[0-9]+)/([A-Za-z0-9._-]+)$ ]] ||
  die "the url in $file isn't a GitHub release asset"
base=${BASH_REMATCH[1]} current=${BASH_REMATCH[2]} asset=${BASH_REMATCH[3]}
[[ $asset == *"$current"* ]] || die "the asset name in $file doesn't include its version, $current"
url=$base/$version/${asset/"$current"/$version}

updated=$(sed -E \
  -e "s|^(  url \")[^\"]+(\")\$|\1$url\2|" \
  -e "s|^(  sha256 \")[0-9a-f]{64}(\")\$|\1$sha256\2|" \
  "$file")

[[ $(grep -cxF "  url \"$url\"" <<< "$updated") == 1 ]] ||
  die "couldn't set the url in $file"
[[ $(grep -cE "^  sha256 \"$sha256\"\$" <<< "$updated") == 1 ]] ||
  die "couldn't set the sha256 in $file"

printf '%s\n' "$updated" > "$file"
