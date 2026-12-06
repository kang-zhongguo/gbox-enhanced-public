#!/usr/bin/env bash
# GBox Enhanced 一键构建脚本
# 用法: ./build.sh /path/to/原版gbox.apk
# 依赖: java, apktool 2.9.3, uber-apk-signer 1.3.0 (与本脚本同目录或 PATH)
set -euo pipefail

SRC_APK="${1:?用法: ./build.sh /path/to/gbox.apk}"
WORK="$(mktemp -d /tmp/gbox-enh-XXXXXX)"
APKTOOL="${APKTOOL:-apktool_2.9.3.jar}"
SIGNER="${SIGNER:-uber-apk-signer-1.3.0.jar}"

echo "[1/4] 反编译 $SRC_APK -> $WORK/gbox-dec"
java -jar "$APKTOOL" d -f -o "$WORK/gbox-dec" "$SRC_APK"

echo "[2/4] 应用补丁"
cd "$WORK/gbox-dec"
for p in "$OLDPWD"/patches/*.patch; do
  patch -p1 < "$p"
done

echo "[3/4] 重建"
cd "$OLDPWD"
java -jar "$APKTOOL" b --use-aapt2 -o "$WORK/gbox-enhanced-unsigned.apk" "$WORK/gbox-dec"

echo "[4/4] 签名 + zipalign"
java -jar "$SIGNER" -a "$WORK/gbox-enhanced-unsigned.apk" --allowResign --overwrite

echo "完成: $WORK/gbox-enhanced-unsigned-aligned-debugSigned.apk"
