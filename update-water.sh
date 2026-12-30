#!/bin/bash
# update-water.sh VERSION: points the formula `water` at a release of Water, and adds a
# formula `water@VERSION` that stays at it. Formulae of other versions are never changed or
# removed. The checksums come from the file SHA256SUMS of that release.
set -euo pipefail
cd "$(dirname "$0")"
version=${1:?usage: update-water.sh VERSION, such as 0.2.0}
[[ $version =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "not a version: $version" >&2; exit 1; }
own=Formula/water@$version.rb
[[ ! -e $own ]] || { echo "$own is already there" >&2; exit 1; }
base=https://github.com/gloomweaver/water/releases/download/v$version
sums=$(curl -fsSL "$base/SHA256SUMS")
new=$(SUMS=$sums awk -v version="$version" -v base="$base" '
  BEGIN { n = split(ENVIRON["SUMS"], l, "\n"); for (i = 1; i <= n; i++) { split(l[i], f, " "); sum[f[2]] = f[1] } }
  /^ *url "https:.*\/water-[^\/]*\.tar\.gz"/ {
    match($0, /(linux|macos)-[a-z0-9-]+\.tar\.gz/)
    file = "water-" version "-" substr($0, RSTART, RLENGTH)
    if (!(file in sum)) { print "the release has no " file > "/dev/stderr"; exit 1 }
    match($0, /^ */); print substr($0, 1, RLENGTH) "url \"" base "/" file "\""; next
  }
  /^ *sha256 "/ { match($0, /^ */); print substr($0, 1, RLENGTH) "sha256 \"" sum[file] "\""; next }
  { print }' Formula/water.rb)
# The same with a name of its own. It is not linked into Homebrew's bin, so that it can be
# installed together with `water`.
kept=$(printf '%s\n' "$new" | awk -v class="WaterAT${version//./}" '
  /^class Water < Formula$/ { print "class " class " < Formula"; next }
  /^  # `update-water.sh` changes/ { print "  # Written by `update-water.sh`; stays at this version."; next }
  /^  livecheck do$/ { print "  keg_only :versioned_formula"; skip = 1; next }
  skip { if (/^  end$/) skip = 0; next }
  { print }')
grep -q "^class WaterAT" <<< "$kept" && grep -q "^  keg_only :versioned_formula$" <<< "$kept"
printf '%s\n' "$new" > Formula/water.rb
printf '%s\n' "$kept" > "$own"
grep -E '^ *(url "|sha256)' Formula/water.rb
echo "$own"
