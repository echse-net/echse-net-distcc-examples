#!/usr/bin/env bash
# Distributed Cross-Compilation with LLVM Clang on Echse-Net distcc
#
# Supported production Clang versions on Echse-Net: 21.1, 22.1, 23.1
# Live API: https://distcc.echse-net.eu/api/api.php/chains

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Replace with your assigned hosts from https://distcc.echse-net.eu
export DISTCC_HOSTS="${DISTCC_HOSTS:-10.x.x.x/16,lzo}"

# Set DISTCC_FALLBACK=0 and DISTCC_VERBOSE=1 while verifying your setup
export DISTCC_FALLBACK="${DISTCC_FALLBACK:-1}"

# Match a cluster-supported Clang version installed locally (e.g., clang-21, clang-22, or clang)
CLANG_BIN="${CLANG_BIN:-clang-21}"
CLANGXX_BIN="${CLANGXX_BIN:-clang++-21}"
CLANG_API_VER="${CLANG_API_VER:-21.1}"

# Optional pre-flight API check (set VERIFY_CHAIN=1 to enforce before building)
if [[ "${VERIFY_CHAIN:-0}" == "1" ]]; then
  "${SCRIPT_DIR}/../scripts/check-chains.sh" --clang "${CLANG_API_VER}"
fi

# Target triple (e.g., aarch64-linux-gnu, arm-linux-gnueabihf, x86_64-w64-mingw32)
TARGET_TRIPLE="${TARGET_TRIPLE:-aarch64-linux-gnu}"

# Optional: path to target sysroot if required by your embedded SDK
SYSROOT_FLAG=""
if [[ -n "${SYSROOT:-}" ]]; then
  SYSROOT_FLAG="--sysroot=${SYSROOT}"
fi

export CC="distcc ${CLANG_BIN} --target=${TARGET_TRIPLE} ${SYSROOT_FLAG}"
export CXX="distcc ${CLANGXX_BIN} --target=${TARGET_TRIPLE} ${SYSROOT_FLAG}"

echo "Using DISTCC_HOSTS: ${DISTCC_HOSTS}"
echo "Using CC:  ${CC}"
echo "Using CXX: ${CXX}"

distcc --show-hosts

exec make -j "${JOBS:-16}" "$@"
