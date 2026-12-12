# 实训五 UART 通信实验 —— 操作步骤

> 环境已就绪：虚拟机 kaihong 正在运行，源码在 `/opt/openharmony/KaihongOS_4.1.2_Lite_KHP-Hi3863-EB500_Release`，`uart_demo` 工程和依赖都在位。
> 前提：一次只开一个实验开关。上一实训的 `En_Adc` 要关掉，改开 `En_UartDemo`。
> 本实验**不需要外接接线**：开发板板载 CH340K 已把 TX/RX 交叉接好，调试串口就是 UART0。

---

## 连进 Ubuntu

用 VSCode 远程连 `kaihong`（或虚拟机窗口/SSH），打开终端。以下是终端里执行的操作。

---

## 第 1 步：切换编译开关（关掉上一个，打开 UART）

编辑开关文件：

```bash
cd /opt/openharmony/KaihongOS_4.1.2_Lite_KHP-Hi3863-EB500_Release
nano vendor/kaihong/khp_hi3863_eb500/app/enable_function.gni
```

用 `Ctrl+W` 搜索，或直接找到这两行改成：

```
En_UartDemo = true   ← 原来是 false，改成 true
En_Adc = false       ← 原来是 true，改成 false（关掉实训四的开关）
```

> 关键：指导书要求"仅开启 En_UartDemo"。实训四的 `En_Adc` 必须关掉，否则两个实验抢资源。
> 其他默认 true 的系统级开关（如 enable_at、enable_dsoftbus 等）保持不动即可，不用管。

保存：`Ctrl+O` → 回车 → `Ctrl+X`。

验证改对了：

```bash
grep -nE 'En_UartDemo|En_Adc' vendor/kaihong/khp_hi3863_eb500/app/enable_function.gni
```

应看到 `En_UartDemo = true`、`En_Adc = false`。

---

## 第 2 步：编译固件

```bash
export PATH=/home/vboxuser/gn:/home/vboxuser/ninja:/home/vboxuser/gcc_riscv32/bin:/home/vboxuser/.local/bin:$PATH
hb set -p khp_hi3863_eb500
hb build -f
```

- 编译约 **15～22 分钟**（改开关会触发全量重编）。中途日志停几分钟是正常的，不要中断。
- 看到 `khp_hi3863_eb500 build success` 就是成功。
- 成功后复制固件到共享文件夹：

```bash
cp ./out/khp_hi3863_eb500/khp_hi3863_eb500/ws63-liteos-app_all.fwpkg /opt/share/
ls -lh /opt/share/ws63-liteos-app_all.fwpkg
```

---

## 第 3 步：接线 —— 本实验无需接线

UART 回显是板载电路：

- 开发板通过 **Type-C 数据线**连电脑即可，CH340K 把 USB 转成串口信号，TX/RX 交叉走线已在 PCB 内部完成。
- **不用外接任何模块**，也没有 SDA/SCL 或滑动变阻器要接。
- 只需确认 Type-C 插牢、电脑能识别到 COM 口。

> 相比实训四（要接 OLED + 变阻器），这一步可以忽略，直接进第 4 步。

---

## 第 4 步：烧录固件（Windows 端）

⚠️ **烧录前先关掉串口调试工具（UartAssist / SSCOM）**，否则占用 COM5 会报 `Com5 open fail`（这个坑刚才踩过）。

1. 打开 BurnTool：
   ```
   D:\workbudy\2026-11-23-10-14-43\烧录工具\BurnTool\BurnTool.exe
   ```
2. 弹 **"Load existing config?"** → 点 **否(No)**
3. 确认 **COM5**、波特率 **750000**（Setting → Settings；上次设过一般不变）
4. 勾选 **Auto burn** 和 **Auto disconnect**
5. 点 **Select file**，选固件：
   ```
   D:\share\ws63-liteos-app_all.fwpkg
   ```
   下拉框选 **erase all**
6. 点 **Connect** → 提示等待时**按一下开发板 RST 键** → 自动烧录
7. 看到 `All images burn successfully` / `Execution Successful` 后，**再按一次 RST** 重启

---

## 第 5 步：验证 UART 回显

1. 烧录完成、RST 重启后，**再打开串口调试工具**（UartAssist，路径见下方）
2. 设置 **COM5、115200、8 位数据位、无校验、1 位停止位（115200-8-N-1）**，点打开串口
   - 参数必须和程序一致，否则回显乱码
3. 在**发送区输入单个字符 `A`**，点发送 → 接收区应**立即回显 `A`**
4. 再试发字符串 `nihao` → 每个字符都应被原样回传
5. 回显稳定 → 实验成功，**截图保存**（截图要清晰显示发送内容和回显内容）

> 说明：本实验把 UART0 初始化成了回显口，常规启动日志可能看不到，直接以"发什么回什么"为验证依据即可。
> 若打开串口时提示占用，检查是不是 BurnTool 还没退出。

**串口工具路径**（UartAssist / SSCOM 都在）：
```
D:\微信文件管理\WeChat Files\wxid_3wa9ixdk995x22\FileStorage\File\2026-11\KHP-EB500_实训资源_系统源码_BurnTool_CH341_SSCOM\04_SSCOM与UartAssist_串口调试工具\已解压\02_串口工具\
```

---

## 提交前（指导书 4.2 / 4.3）

- **截图**：串口收发界面（显示发送 `A` / `nihao` 与回显结果）
- **口头准备**：老师会问 `IoTUartInit` 各参数含义，以及 `rxBlock` 设为阻塞模式的作用
  - 参数：波特率 115200、8 位数据位、无校验、1 位停止位
  - `rxBlock = IOT_UART_BLOCK_STATE_BLOCK`（阻塞接收）：接收缓冲区无数据时任务挂起等待，直到数据到达才唤醒，避免空转轮询浪费 CPU
- **6S**：关串口工具和烧录软件，收好 Type-C 数据线，保持工位整洁

---

## 关键坑点速查

| 坑 | 说明 |
|---|---|
| 开关冲突 | 必须关 `En_Adc`、开 `En_UartDemo`，一次只开一个 |
| 串口占用 | 烧录前关串口工具，否则 `Com5 open fail`（上次就是 UartAssist 占着） |
| 无需接线 | 板载 CH340K，TX/RX 板内交叉，只要插 Type-C |
| 波特率区分 | 烧录用 750000，串口回显验证用 115200，别搞混 |
| 串口参数 | 必须 115200-8-N-1，不一致会乱码 |
| 回显验证 | 发单字符 immediate 回显；看不到启动日志属正常，以回显为准 |

有任何一步卡住，把报错或界面截图发我。
