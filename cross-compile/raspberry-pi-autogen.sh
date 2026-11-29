#!/usr/bin/env bash
# Real-world Autotools / ./autogen.sh configuration examples used in
# Echse-Net distcc benchmarks on Raspberry Pi 3B (Raspbian 13 ARM & AArch64, GCC 14).
# Full benchmark results: https://echse-net.eu/en/distcc-tests
# Live API: https://distcc.echse-net.eu/api/api.php/chains

set -euo pipefail

ARCH="${1:-aarch64}"

case "$ARCH" in
  arm)
    ./autogen.sh \
      --host=arm-linux-gnueabihf \
      --build=arm-linux-gnueabihf \
      --disable-gui --without-java --disable-pch --with-system-libs \
      --without-system-orcus --without-system-zxing --without-system-coinmp \
      --without-system-lpsolve --without-system-abseil --without-system-poppler \
      CC="distcc arm-linux-gnueabihf-gcc" \
      CXX="distcc arm-linux-gnueabihf-g++" \
      CFLAGS="-mfloat-abi=hard -mfpu=vfpv3-d16" \
      CXXFLAGS="-mfloat-abi=hard -mfpu=vfpv3-d16"
    ;;
  aarch64)
    ./autogen.sh \
      --host=aarch64-linux-gnu \
      --build=aarch64-linux-gnu \
      --disable-gui --without-java --disable-pch --with-system-libs \
      --without-system-orcus --without-system-zxing --without-system-coinmp \
      --without-system-lpsolve --without-system-abseil --without-system-poppler \
      CC="distcc aarch64-linux-gnu-gcc" \
      CXX="distcc aarch64-linux-gnu-g++"
    ;;
  *)
    echo "Usage: $0 [arm|aarch64]" >&2
    exit 1
    ;;
esac
