#!/usr/bin/env bash
set -euo pipefail

BASE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

exec podman run --rm --userns=keep-id \
  -v "$BASE/los16:/los16:Z" \
  -v "$BASE/device/lenovo/p70:/los16/device/lenovo/p70:Z" \
  -v "$BASE/vendor/lenovo/p70:/los16/vendor/lenovo/p70:Z" \
  -v "$BASE/hardware/lenovo/p70:/los16/hardware/lenovo/p70:Z" \
  -v "$BASE/kernel:/los16/kernel/lenovo/p70:Z" \
  -v "$BASE/ccache:/ccache:Z" \
  los16-builder bash -lc "$*"
