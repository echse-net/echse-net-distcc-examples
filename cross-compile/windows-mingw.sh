#!/usr/bin/env bash
# Distributed Windows 32-bit / 64-bit Cross-Compilation (MinGW-w64) on Echse-Net distcc
#
# Supported production Windows MinGW-w64 toolchains (GCC 16, MinGW-w64 14, binutils 2.47):
#   - Win 64: x86_64-w64-mingw32
#   - Win 32: i686-w64-mingw32
#
# Live API: https://distcc.echse-net.eu/api/api.php/chains

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Replace with your assigned hosts from https://distcc.echse-net.eu
export DISTCC_HOSTS="${DISTCC_HOSTS:-10.x.x.x/16,lzo}"

# Set DISTCC_FALLBACK=0 and DISTCC_VERBOSE=1 while verifying your setup
export DISTCC_FALLBACK="${DISTCC_FALLBACK:-1}"

# Choose x86_64-w64-mingw32 (Win 64) or i686-w64-mingw32 (Win 32)
TARGET_TRIPLET="${TARGET_TRIPLET:-x86_64-w64-mingw32}"

# Optional pre-flight API check (set VERIFY_CHAIN=1 to enforce before building)
if [[ "${VERIFY_CHAIN:-0}" == "1" ]]; then
  "${SCRIPT_DIR}/../scripts/check-chains.sh" --chain "${TARGET_TRIPLET}" --gcc 16
fi

export CC="distcc ${TARGET_TRIPLET}-gcc"
export CXX="distcc ${TARGET_TRIPLET}-g++"

echo "Using DISTCC_HOSTS: ${DISTCC_HOSTS}"
echo "Using CC:  ${CC}"
echo "Using CXX: ${CXX}"

distcc --show-hosts

exec make -j "${JOBS:-16}" "$@"
