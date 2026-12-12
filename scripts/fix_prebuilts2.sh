#!/bin/bash
SRC=/opt/openharmony/KaihongOS_4.1.2_Lite_KHP-Hi3863-EB500_Release
echo "=== 改源码目录所有权给 vboxuser ==="
echo 123456 | sudo -S chown -R vboxuser:vboxuser /opt/openharmony/KaihongOS_4.1.2_Lite_KHP-Hi3863-EB500_Release 2>/dev/null
echo "chown EXIT=$?"
cd "$SRC" || exit 1
export PATH=/home/vboxuser/gn:/home/vboxuser/ninja:/home/vboxuser/gcc_riscv32/bin:/home/vboxuser/.local/bin:$PATH
echo "=== 运行 prebuilts_download.sh（下载预编译工具，耗时较长）==="
bash build/prebuilts_download.sh 2>&1 | tail -50
echo "prebuilts EXIT=${PIPESTATUS[0]}"
