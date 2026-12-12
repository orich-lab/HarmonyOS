#!/bin/bash
SRC=/opt/openharmony/KaihongOS_4.1.2_Lite_KHP-Hi3863-EB500_Release
BIN=$SRC/prebuilts/build-tools/linux-x86/bin
mkdir -p "$BIN"
echo "=== 复制 gn / ninja 到 hb 期望目录 ==="
cp /home/vboxuser/gn/gn "$BIN/gn"
cp /home/vboxuser/ninja/ninja "$BIN/ninja"
chmod 755 "$BIN/gn" "$BIN/ninja"
ls -lh "$BIN"
echo "=== 验证 ==="
"$BIN/gn" --version
"$BIN/ninja" --version
