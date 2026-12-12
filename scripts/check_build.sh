#!/bin/bash
SRC=/opt/openharmony/KaihongOS_4.1.2_Lite_KHP-Hi3863-EB500_Release
export PATH=/home/vboxuser/gn:/home/vboxuser/ninja:/home/vboxuser/gcc_riscv32/bin:/home/vboxuser/.local/bin:$PATH
echo "=== enable_function.gni ==="
cat "$SRC/vendor/kaihong/khp_hi3863_eb500/app/enable_function.gni" 2>/dev/null || echo "文件不存在，查找中..."
echo ""
echo "=== 产品列表 (hb set --all) ==="
cd "$SRC" && hb set --all 2>&1 | head -50
