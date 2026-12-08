#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
d="$(mktemp -d)"
trap 'rm -rf "$d"' EXIT
url=https://example.com/convoy-3.7.14.tgz
cat > "$d/current.yaml" <<'DATA'
entries:
  convoy:
    - version: 3.7.13
      digest: existing
      urls: ["https://example.com/convoy-3.7.13.tgz"]
  redis:
    - version: 17.11.3
DATA
cat > "$d/updated.yaml" <<'DATA'
entries:
  convoy:
    - version: 3.7.14
      digest: expected
      urls: ["https://example.com/convoy-3.7.14.tgz"]
    - version: 3.7.13
      digest: existing
      urls: ["https://example.com/convoy-3.7.13.tgz"]
  redis:
    - version: 17.11.3
DATA

check() { ruby "$root/scripts/check-chart-index.rb" "$@"; }
reject() {
  if check "$@" >/dev/null 2>&1; then
    echo "unexpected acceptance: $*" >&2
    exit 1
  fi
}

check addition "$d/updated.yaml" 3.7.14 expected "$url" "$d/current.yaml"
check entry "$d/updated.yaml" 3.7.14 expected "$url"
reject entry "$d/updated.yaml" 3.7.14 wrong "$url"
reject entry "$d/updated.yaml" 3.7.14 expected https://example.com/wrong.tgz
reject addition "$d/updated.yaml" 3.7.14 expected "$url" "$d/updated.yaml"
sed 's/digest: existing/digest: changed/' "$d/updated.yaml" > "$d/changed.yaml"
reject addition "$d/changed.yaml" 3.7.14 expected "$url" "$d/current.yaml"
echo "Helm index verification tests passed"
