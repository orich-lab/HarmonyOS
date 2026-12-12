#!/bin/bash
export PATH=/home/vboxuser/.local/bin:$PATH
echo "=== hb help 测试 ==="
hb help 2>&1 | head -15
