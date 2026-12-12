#!/bin/bash
set -e
SRC=/opt/openharmony/KaihongOS_4.1.2_Lite_KHP-Hi3863-EB500_Release
GNI=$SRC/vendor/kaihong/khp_hi3863_eb500/app/enable_function.gni
BACKUP=/opt/share/enable_function_agri_backup.gni

echo "=== 备份当前智慧农业开关配置 ==="
cp "$GNI" "$BACKUP"

echo "=== 切换到纯HelloWorld配置(关软总线/关phyModel) ==="
sed -i 's/En_PhyModel_scenes = true/En_PhyModel_scenes = false/' "$GNI"
sed -i 's/En_Softbus_Logs = true/En_Softbus_Logs = false/' "$GNI"
sed -i 's/En_Button_Light = true/En_Button_Light = false/' "$GNI"
sed -i 's/En_Button = true/En_Button = false/' "$GNI"
sed -i 's/enable_hello = false/enable_hello = true/' "$GNI"
grep -nE 'enable_hello|En_PhyModel_scenes|En_Softbus_Logs|En_Button' "$GNI"

echo "=== 编译HelloWorld固件 ==="
export PATH=/home/vboxuser/gn:/home/vboxuser/ninja:/home/vboxuser/gcc_riscv32/bin:/home/vboxuser/.local/bin:$PATH
cd "$SRC"
hb set -p khp_hi3863_eb500
hb build -f

echo "=== 复制固件到共享目录 ==="
cp ./out/khp_hi3863_eb500/ws63-liteos-app/ws63-liteos-app_all.fwpkg /opt/share/hello_quiet.fwpkg
ls -lh /opt/share/hello_quiet.fwpkg

echo "=== 恢复智慧农业开关配置 ==="
cp "$BACKUP" "$GNI"
grep -nE 'enable_hello|En_PhyModel_scenes|En_Softbus_Logs|En_Button' "$GNI"

echo "BUILD_DONE"
