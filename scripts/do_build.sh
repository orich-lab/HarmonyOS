#!/bin/bash
SRC=/opt/openharmony/KaihongOS_4.1.2_Lite_KHP-Hi3863-EB500_Release
export PATH=/home/vboxuser/gn:/home/vboxuser/ninja:/home/vboxuser/gcc_riscv32/bin:/home/vboxuser/.local/bin:$PATH
cd "$SRC" || exit 1
echo "=== 开始 hb build -f ==="
hb build -f 2>&1 | tail -70
echo "hb build EXIT=${PIPESTATUS[0]}"
