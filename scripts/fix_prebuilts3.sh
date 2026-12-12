#!/bin/bash
SRC=/opt/openharmony/KaihongOS_4.1.2_Lite_KHP-Hi3863-EB500_Release
echo "=== 把整个 /opt/openharmony 改给 vboxuser ==="
echo 123456 | sudo -S chown -R vboxuser:vboxuser /opt/openharmony 2>/dev/null
echo "chown EXIT=$?"
ls -ld /opt/openharmony /opt/openharmony/openharmony_prebuilts 2>/dev/null
cd "$SRC" || exit 1
export PATH=/home/vboxuser/gn:/home/vboxuser/ninja:/home/vboxuser/gcc_riscv32/bin:/home/vboxuser/.local/bin:$PATH
echo "=== 运行 prebuilts_download.sh ==="
bash build/prebuilts_download.sh 2>&1 | tail -60
echo "prebuilts EXIT=${PIPESTATUS[0]}"
