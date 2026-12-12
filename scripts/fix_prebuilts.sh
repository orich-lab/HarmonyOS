#!/bin/bash
SRC=/opt/openharmony/KaihongOS_4.1.2_Lite_KHP-Hi3863-EB500_Release
cd "$SRC" || exit 1
echo "=== 用 sudo 运行 prebuilts_download.sh ==="
echo 123456 | sudo -S env PATH=/home/vboxuser/gn:/home/vboxuser/ninja:/home/vboxuser/gcc_riscv32/bin:/home/vboxuser/.local/bin:$PATH python3 build/prebuilts_download.py 2>&1 | tail -40
echo "EXIT=${PIPESTATUS[0]}"
