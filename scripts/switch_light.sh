#!/bin/bash
F=/opt/openharmony/KaihongOS_4.1.2_Lite_KHP-Hi3863-EB500_Release/vendor/kaihong/khp_hi3863_eb500/app/enable_function.gni
sed -i -E 's/(En_LightSpark[[:space:]]*=[[:space:]]*)false/\1true/' "$F"
sed -i -E 's/(enable_hello[[:space:]]*=[[:space:]]*)true/\1false/' "$F"
echo "=== 改后关键开关 ==="
grep -nE 'En_LightSpark|enable_hello' "$F"
