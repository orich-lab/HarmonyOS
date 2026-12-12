#!/bin/bash
SRC=/opt/openharmony/KaihongOS_4.1.2_Lite_KHP-Hi3863-EB500_Release
echo "=== gn 工具 ==="
ls -l "$SRC/prebuilts/build-tools/linux-x86/bin/gn" 2>&1
echo "=== hb ==="
export PATH=/home/vboxuser/.local/bin:$PATH
hb --version 2>&1 | head -2
