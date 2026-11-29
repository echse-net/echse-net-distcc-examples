#!/usr/bin/env bash
# Query and verify live toolchains on the Echse-Net distcc cluster
# API endpoint: https://distcc.echse-net.eu/api/api.php/chains
#
# Examples:
#   ./scripts/check-chains.sh
#   ./scripts/check-chains.sh --chain x86_64-linux-gnu --gcc 14
#   ./scripts/check-chains.sh --chain x86_64-w64-mingw32 --gcc 16
#   ./scripts/check-chains.sh --clang 22.1

set -euo pipefail

API_URL="${ECHSE_CHAINS_API:-https://distcc.echse-net.eu/api/api.php/chains}"
REQ_CHAIN=""
REQ_GCC=""
REQ_CLANG=""

usage() {
  cat <<'EOF'
Usage: check-chains.sh [options]

Options:
  --chain <triplet>   Verify that a GCC compiler triplet is available (e.g. x86_64-linux-gnu)
  --gcc <major>       Optional GCC major version to match with --chain (e.g. 14 or 16)
  --clang <version>   Verify that a Clang version is listed (e.g. 21.1, 22.1, or 23.1)
  --url <api_url>     Override API URL (default: https://distcc.echse-net.eu/api/api.php/chains)
  -h, --help          Show this help message

Without filter options, prints all active GCC chains and Clang versions.
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --chain)
      REQ_CHAIN="${2:-}"
      shift 2
      ;;
    --gcc)
      REQ_GCC="${2:-}"
      shift 2
      ;;
    --clang)
      REQ_CLANG="${2:-}"
      shift 2
      ;;
    --url)
      API_URL="${2:-}"
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown argument: $1" >&2
      usage >&2
      exit 2
      ;;
  esac
done

for cmd in curl jq; do
  if ! command -v "$cmd" >/dev/null 2>&1; then
    echo "Error: required dependency '$cmd' is not installed." >&2
    exit 1
  fi
done

RESPONSE="$(curl -fsSL --max-time 15 -H 'Accept: application/json' "$API_URL")"

if ! echo "$RESPONSE" | jq -e '.success == true and (.chains | type == "array")' >/dev/null 2>&1; then
  echo "Error: unexpected response from $API_URL" >&2
  echo "$RESPONSE" >&2
  exit 1
fi

# If no verification flags were passed, display all live toolchains
if [[ -z "$REQ_CHAIN" && -z "$REQ_GCC" && -z "$REQ_CLANG" ]]; then
  echo "Echse-Net live toolchains ($API_URL):"
  echo ""
  echo "$RESPONSE" | jq -r '
    .chains[] |
    "  - \(.chain)  [\(.os) | \(.arch) | GCC \(.gcc) | \(.glibc) | binutils \(.binutils)]"
  '
  echo ""
  echo "LLVM Clang versions: $(echo "$RESPONSE" | jq -r '.clang_version // "n/a"')"
  exit 0
fi

# Verify GCC chain (and optional GCC major version)
if [[ -n "$REQ_CHAIN" ]]; then
  MATCH="$(echo "$RESPONSE" | jq -r --arg chain "$REQ_CHAIN" --arg gcc "$REQ_GCC" '
    .chains[]
    | select(.chain == $chain and ($gcc == "" or (.gcc | tostring) == $gcc))
    | "\(.chain) [\(.os) | GCC \(.gcc) | \(.glibc) | binutils \(.binutils)]"
  ' | head -n 1)"

  if [[ -z "$MATCH" ]]; then
    echo "ERROR: Requested GCC toolchain not found on cluster (chain='${REQ_CHAIN}', gcc='${REQ_GCC:-any}')." >&2
    echo "Available chains:" >&2
    echo "$RESPONSE" | jq -r '.chains[] | "  - \(.chain) (GCC \(.gcc), \(.os))"' >&2
    exit 1
  fi

  echo "OK: Found GCC toolchain -> $MATCH"
fi

# Verify Clang version
if [[ -n "$REQ_CLANG" ]]; then
  CLANG_LIST="$(echo "$RESPONSE" | jq -r '.clang_version // ""')"
  if echo "$CLANG_LIST" | tr ',' '
' | sed 's/^[[:space:]]*//;s/[[:space:]]*$//' | grep -Fxq "$REQ_CLANG"; then
    echo "OK: Found LLVM Clang version -> $REQ_CLANG (available: $CLANG_LIST)"
  else
    echo "ERROR: Requested Clang version '$REQ_CLANG' not found on cluster (available: $CLANG_LIST)." >&2
    exit 1
  fi
fi
