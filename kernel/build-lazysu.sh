#!/usr/bin/env bash
# Build LazySU kernelsu.ko for GKI 5.10 - 6.18 (arm64 only).
#
# Requirements:
#   - Linux x86_64 host with Docker
#   - network access to ghcr.io
#
# Usage:
#   ./build-lazysu.sh                 # all KMIs
#   ./build-lazysu.sh android14-6.1   # one KMI
#
# Output: ../out/<kmi>_kernelsu.ko
set -euo pipefail

KMIS="${*:-android12-5.10 android13-5.10 android13-5.15 android14-5.15 android14-6.1 android15-6.6 android16-6.12 android17-6.18}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$ROOT/out"
DDK_RELEASE="${DDK_RELEASE:-20260828}"

PACKAGE_NAME="com.lazysu.yydsnb"
EXPECTED_SIZE="0x371"
EXPECTED_HASH="ad24095bdf74baa4de5eae93f782a9d32c9eda4edc751694af433ec1fefac5cf"
KSU_VERSION_CODE="91078"

mkdir -p "$OUT"

for kmi in $KMIS; do
    echo "========== $kmi =========="
    docker run --rm --privileged \
        -v "$ROOT:/work" \
        -w /work/kernel \
        -e KMI="$kmi" \
        -e PACKAGE_NAME="$PACKAGE_NAME" \
        -e EXPECTED_SIZE="$EXPECTED_SIZE" \
        -e EXPECTED_HASH="$EXPECTED_HASH" \
        -e KSU_VERSION_CODE="$KSU_VERSION_CODE" \
        "ghcr.io/ylarod/ddk-min:${kmi}-${DDK_RELEASE}" \
        bash -lc '
            set -euo pipefail
            CONFIG_KSU=m CONFIG_KPM=y CC=clang make \
                KSU_PACKAGE_NAME="$PACKAGE_NAME" \
                KSU_EXPECTED_SIZE="$EXPECTED_SIZE" \
                KSU_EXPECTED_HASH="$EXPECTED_HASH" \
                KSU_VERSION="$KSU_VERSION_CODE" \
                KSU_BUILD_REF=release
            cp kernelsu.ko "/work/out/${KMI}_kernelsu.ko"
            llvm-strip -d "/work/out/${KMI}_kernelsu.ko"
        '
    echo "✓ $OUT/${kmi}_kernelsu.ko"
done

echo
echo "Done. Flash/load the .ko that matches the device KMI."
ls -l "$OUT"/*_kernelsu.ko
