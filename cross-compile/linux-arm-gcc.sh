#!/usr/bin/env bash
# Distributed ARM / AArch64 Cross-Compilation with GCC on Echse-Net distcc
#
# Supported production ARM/AArch64 GCC triplets:
#   Raspbian 13 (GCC 14, glibc 2.41, binutils 2.44):
#     - arm-linux-gnueabihf
#     - aarch64-linux-gnu
#   Gentoo (GCC 16, glibc 2.43, binutils 2.47):
#     - armv6j-unknown-linux-gnueabihf
#     - armv7a-unknown-linux-gnueabihf
#     - aarch64-unknown-linux-gnu
#
# Live API: https://distcc.echse-net.eu/api/api.php/chains

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Replace with your assigned hosts from https://distcc.echse-net.eu
export DISTCC_HOSTS="${DISTCC_HOSTS:-10.x.x.x/16,lzo}"

# Set DISTCC_FALLBACK=0 and DISTCC_VERBOSE=1 while verifying your setup
export DISTCC_FALLBACK="${DISTCC_FALLBACK:-1}"

# Override TARGET_TRIPLET to match your local GCC version and target architecture
TARGET_TRIPLET="${TARGET_TRIPLET:-aarch64-linux-gnu}"

# Optional pre-flight API check (set VERIFY_CHAIN=1 to enforce before building)
if [[ "${VERIFY_CHAIN:-0}" == "1" ]]; then
  "${SCRIPT_DIR}/../scripts/check-chains.sh" --chain "${TARGET_TRIPLET}"
fi

export CC="distcc ${TARGET_TRIPLET}-gcc"
export CXX="distcc ${TARGET_TRIPLET}-g++"

echo "Using DISTCC_HOSTS: ${DISTCC_HOSTS}"
echo "Using CC:  ${CC}"
echo "Using CXX: ${CXX}"

distcc --show-hosts

exec make -j "${JOBS:-16}" "$@"
