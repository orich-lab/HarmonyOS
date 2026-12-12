#!/bin/bash
SRC=/opt/openharmony/KaihongOS_4.1.2_Lite_KHP-Hi3863-EB500_Release
export PATH=/home/vboxuser/gn:/home/vboxuser/ninja:/home/vboxuser/gcc_riscv32/bin:/home/vboxuser/.local/bin:$PATH
cd "$SRC" || exit 1

echo "=== 1. 打开 enable_hello 开关 ==="
sed -i 's/enable_hello = false/enable_hello = true/' vendor/kaihong/khp_hi3863_eb500/app/enable_function.gni
grep "enable_hello" vendor/kaihong/khp_hi3863_eb500/app/enable_function.gni

echo "=== 2. hb set 选择产品（非交互）==="
hb set -p khp_hi3863_eb500 2>&1 | tail -20
echo "hb set EXIT=${PIPESTATUS[0]}"

echo "=== 3. hb build -f 编译 ==="
hb build -f 2>&1 | tail -60
echo "hb build EXIT=${PIPESTATUS[0]}"
