#!/usr/bin/env bash
# Install or update the CLIs github-ops bulk skills use, from prebuilt GitHub release binaries.
# Never compiles. Verifies SHA-256 checksums. Prints one JSON line per tool.
#
# Usage: install-cli-deps.sh [--check] [--dir DIR] [tool ...]
#   tools: multi-gitter git-xargs (default: both). gh, git, jq are checked, not installed.
#   --check   report installed/latest versions only, change nothing
#   --dir     install directory (default: ~/.local/bin)
set -euo pipefail

DIR="${HOME}/.local/bin"; CHECK=0; TOOLS=()
while [ $# -gt 0 ]; do
  case "$1" in
    --check) CHECK=1 ;;
    --dir) DIR="$2"; shift ;;
    -h|--help) sed -n 2,8p "$0"; exit 0 ;;
    *) TOOLS+=("$1") ;;
  esac; shift
done
[ ${#TOOLS[@]} -eq 0 ] && TOOLS=(multi-gitter git-xargs)

for t in gh git jq curl sha256sum tar; do
  if command -v "$t" >/dev/null; then printf '{"tool":"%s","status":"present"}\n' "$t"
  else printf '{"tool":"%s","status":"missing","hint":"install with the system package manager"}\n' "$t"; fi
done
command -v gh >/dev/null && command -v jq >/dev/null || { echo '{"error":"gh and jq are required"}'; exit 1; }

case "$(uname -s)-$(uname -m)" in
  Linux-x86_64)  MG_ARCH=Linux_x86_64;  GX_ARCH=linux_amd64 ;;
  Linux-aarch64|Linux-arm64) MG_ARCH=Linux_ARM64; GX_ARCH=linux_arm64 ;;
  Darwin-x86_64) MG_ARCH=Darwin_x86_64; GX_ARCH=darwin_amd64 ;;
  Darwin-arm64)  MG_ARCH=Darwin_ARM64;  GX_ARCH=darwin_arm64 ;;
  *) echo "{\"error\":\"unsupported platform $(uname -s)-$(uname -m)\"}"; exit 1 ;;
esac
mkdir -p "$DIR"
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT

# Newest release of $1 that has an asset matching regex $2 (some releases ship with no assets).
release_with() {
  gh api "repos/$1/releases?per_page=10" \
    --jq "[.[] | select(.draft==false and .prerelease==false) | select(any(.assets[]; .name|test(\"$2\")))][0].tag_name"
}
installed_ver() {
  command -v "$1" >/dev/null || return 0
  case "$1" in multi-gitter) "$1" version ;; *) "$1" --version ;; esac 2>/dev/null \
    | grep -Eo '[0-9]+\.[0-9]+\.[0-9]+' | head -1 || true
}

for t in "${TOOLS[@]}"; do
  case "$t" in
    multi-gitter) REPO=lindell/multi-gitter; PAT="_${MG_ARCH}\\\\.tar\\\\.gz$" ;;
    git-xargs)    REPO=gruntwork-io/git-xargs; PAT="^git-xargs_${GX_ARCH}$" ;;
    *) printf '{"tool":"%s","status":"unknown tool"}\n' "$t"; continue ;;
  esac
  TAG=$(release_with "$REPO" "$PAT"); LATEST=${TAG#v}; HAVE=$(installed_ver "$t")
  if [ "$CHECK" = 1 ] || [ "$HAVE" = "$LATEST" ]; then
    printf '{"tool":"%s","installed":"%s","latest":"%s","status":"%s"}\n' "$t" "$HAVE" "$LATEST" \
      "$([ "$HAVE" = "$LATEST" ] && echo up-to-date || echo needs-install)"
    continue
  fi
  cd "$TMP"
  if [ "$t" = multi-gitter ]; then
    A="multi-gitter_${LATEST}_${MG_ARCH}.tar.gz"
    gh release download "$TAG" -R "$REPO" -p "$A" -p checksums.txt --clobber
    grep " ${A}\$" checksums.txt | sha256sum -c --quiet -
    tar -xzf "$A" multi-gitter && install -m 755 multi-gitter "$DIR/multi-gitter"
  else
    A="git-xargs_${GX_ARCH}"
    gh release download "$TAG" -R "$REPO" -p "$A" -p SHA256SUMS --clobber
    grep " ${A}\$" SHA256SUMS | sha256sum -c --quiet -
    install -m 755 "$A" "$DIR/git-xargs"
  fi
  cd - >/dev/null
  printf '{"tool":"%s","previous":"%s","installed":"%s","path":"%s","status":"installed"}\n' "$t" "$HAVE" "$LATEST" "$DIR/$t"
done
