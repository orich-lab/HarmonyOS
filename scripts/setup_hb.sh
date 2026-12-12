#!/bin/bash
SRC=/opt/openharmony/KaihongOS_4.1.2_Lite_KHP-Hi3863-EB500_Release
cd "$SRC" || exit 1
export PATH=/home/vboxuser/gn:/home/vboxuser/ninja:/home/vboxuser/gcc_riscv32/bin:$PATH

echo "=== 1. 运行环境准备脚本 prebuilts_download.sh ==="
bash build/prebuilts_download.sh 2>&1 | tail -30
echo "prebuilts EXIT=${PIPESTATUS[0]}"

echo "=== 2. 安装 hb ==="
python3 -m pip install --user build/hb 2>&1 | tail -30
echo "hb install EXIT=${PIPESTATUS[0]}"

echo "=== 3. 配置 hb 到 PATH ==="
grep -Fq "/home/vboxuser/.local/bin" /home/vboxuser/.bashrc || echo 'export PATH=/home/vboxuser/.local/bin:$PATH' >> /home/vboxuser/.bashrc
export PATH=/home/vboxuser/.local/bin:$PATH

echo "=== 4. 验证 hb ==="
hb help 2>&1 | head -20
echo "hb help EXIT=${PIPESTATUS[0]}"
