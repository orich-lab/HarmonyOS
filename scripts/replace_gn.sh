#!/bin/bash
SRC=/opt/openharmony/KaihongOS_4.1.2_Lite_KHP-Hi3863-EB500_Release
BIN=$SRC/prebuilts/build-tools/linux-x86/bin
echo "=== 替换 hb 用的 gn/ninja 为源码指定版本 ==="
tar -xzf /opt/share/gn-linux-x86-20240115.tar.gz -C "$BIN" && chmod 755 "$BIN/gn"
tar -xzf /opt/share/ninja-linux-x86-1.11.0.tar.gz -C "$BIN" && chmod 755 "$BIN/ninja"
ls -lh "$BIN"
echo "=== 版本 ==="
"$BIN/gn" --version
"$BIN/ninja" --version
