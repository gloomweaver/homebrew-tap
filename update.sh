#!/bin/bash
# update.sh VERSION: points the formula `shsc` at a release of shsc, and adds a formula
# `shsc@VERSION` that stays at it. Formulae of other versions are never changed or removed.
# The checksums come from the file SHA256SUMS of that release.
set -euo pipefail
cd "$(dirname "$0")"
version=${1:?usage: update.sh VERSION, such as 0.2.0}
base=https://github.com/gloomweaver/shsc/releases/download/v${version}
sums=$(curl -fsSL "${base}/SHA256SUMS")
new=$(SUMS=${sums} awk -v version="${version}" -v base="${base}" '
  BEGIN { n = split(ENVIRON["SUMS"], l, "\n"); for (i = 1; i <= n; i++) { split(l[i], f, " "); sum[f[2]] = f[1] } }
  /^ *url "https:.*\/shsc-[^\/]*\.tar\.gz"/ {
    match($0, /(linux|macos)-[a-z0-9_]+\.tar\.gz/)
    file = "shsc-" version "-" substr($0, RSTART, RLENGTH)
    if (!(file in sum)) { print "the release has no " file > "/dev/stderr"; exit 1 }
    match($0, /^ */); print substr($0, 1, RLENGTH) "url \"" base "/" file "\""; next
  }
  /^ *sha256 "/ { match($0, /^ */); print substr($0, 1, RLENGTH) "sha256 \"" sum[file] "\""; next }
  { print }' Formula/shsc.rb)
printf '%s\n' "${new}" >Formula/shsc.rb
# The same with a name of its own. It is not linked into Homebrew's bin, so that it can be
# installed together with `shsc`.
own=Formula/shsc@${version}.rb
awk -v class="ShscAT${version//./}" '
  /^class Shsc < Formula$/ { print "class " class " < Formula"; next }
  /^  # `update.sh` changes/ { print "  # Written by `update.sh`; stays at this version."; next }
  /^  livecheck do$/ { print "  keg_only :versioned_formula"; skip = 1; next }
  skip { if (/^  end$/) skip = 0; next }
  { print }' Formula/shsc.rb >"${own}"
grep -q "^class ShscAT" "${own}" && grep -q "^  keg_only :versioned_formula$" "${own}"
grep -E '^ *(url "|sha256)' Formula/shsc.rb
echo "${own}"
