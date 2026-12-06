#!/bin/bash
# Verify a built Samsung recovery.img and package it for Odin.
# Usage: samsung_finalize.sh <path/to/recovery.img> <outdir>
set -euo pipefail
IMG="$1"; OUT="$2"
mkdir -p "$OUT"
[ -f "$IMG" ] || { echo "ERROR: $IMG not found"; exit 1; }

size=$(stat -c %s "$IMG")
echo "recovery.img size: $size bytes"

# 1) Boot image magic + header version (expect ANDROID! and header v2 for Tab S9 recovery)
magic=$(head -c 8 "$IMG")
[ "$magic" = "ANDROID!" ] || { echo "ERROR: not an Android boot image (magic=$magic)"; exit 1; }
hdr=$(od -An -t u4 -j 40 -N 4 "$IMG" | tr -d ' ')
echo "boot header version: $hdr"
[ "$hdr" = "2" ] || echo "WARNING: header version is $hdr, expected 2 - compare with the stock recovery.img"

# 2) SEANDROIDENFORCE must be present exactly once (Samsung bootloader marker)
n=$(grep -c -a -o "SEANDROIDENFORCE" "$IMG" || true)
echo "SEANDROIDENFORCE occurrences: $n"
[ "$n" -ge 1 ] || { echo "ERROR: SEANDROIDENFORCE marker missing"; exit 1; }
[ "$n" -eq 1 ] || echo "WARNING: SEANDROIDENFORCE appears $n times (FOX_USE_SAMSUNG_SPECIAL double-append?)"

# 3) AVB footer: the last 64 bytes must start with 'AVBf'
foot=$(tail -c 64 "$IMG" | head -c 4)
echo "AVB footer magic: '$foot'"
[ "$foot" = "AVBf" ] || { echo "ERROR: AVB footer missing at end of image"; exit 1; }

# 4) Odin package: plain ustar tar + md5 suffix
cp -f "$IMG" "$OUT/recovery.img"
( cd "$OUT" && tar -H ustar -c recovery.img > recovery.tar && md5sum -t recovery.tar >> recovery.tar && mv recovery.tar recovery.tar.md5 )
( cd "$OUT" && sha256sum recovery.img recovery.tar.md5 > SHA256SUMS )
echo "Odin package: $OUT/recovery.tar.md5 (flash in the AP slot)"
