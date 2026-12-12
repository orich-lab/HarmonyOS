#!/bin/bash
SRC=/opt/openharmony/KaihongOS_4.1.2_Lite_KHP-Hi3863-EB500_Release
export PATH=/home/vboxuser/gn:/home/vboxuser/ninja:/home/vboxuser/gcc_riscv32/bin:/home/vboxuser/.local/bin:$PATH
cd "$SRC" || exit 1
echo "=== hb set -p khp_hi3863_eb500 ==="
hb set -p khp_hi3863_eb500 2>&1 | tail -5
echo "=== 开始 hb build -f (GPIO点灯) ==="
hb build -f > /opt/share/build_light.log 2>&1
RC=$?
echo "hb build EXIT=$RC"
echo "=== 编译日志尾部 ==="
tail -25 /opt/share/build_light.log
