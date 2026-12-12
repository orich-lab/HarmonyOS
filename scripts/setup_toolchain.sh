#!/bin/bash
# 配置 vboxuser 的编译工具链环境变量
LINE='export PATH=/home/vboxuser/gn:/home/vboxuser/ninja:/home/vboxuser/gcc_riscv32/bin:$PATH'
if ! grep -Fq "/home/vboxuser/gn:/home/vboxuser/ninja" /home/vboxuser/.bashrc; then
  echo "" >> /home/vboxuser/.bashrc
  echo "$LINE" >> /home/vboxuser/.bashrc
fi
export PATH=/home/vboxuser/gn:/home/vboxuser/ninja:/home/vboxuser/gcc_riscv32/bin:$PATH
echo "=== 工具链版本验证 ==="
gn --version
ninja --version
riscv32-unknown-elf-gcc --version | head -1
echo "=== PATH 配置行 ==="
grep "/home/vboxuser/gn" /home/vboxuser/.bashrc
