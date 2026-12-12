# 实训四 ADC 电压采样 —— 操作步骤

> 环境已就绪：虚拟机 kaihong 正在运行，源码在 `/opt/openharmony/KaihongOS_4.1.2_Lite_KHP-Hi3863-EB500_Release`，Adc 工程和 OLED 依赖都在位。  
> 前提：一次只开一个实验开关。上一实训的 `En_LightSpark` 要关掉，改开 `En_Adc`。

---

## 连进 Ubuntu

用 VSCode 远程连 `kaihong`（或虚拟机窗口/SSH），打开终端。以下是终端里执行的操作。

---

## 第 1 步：切换编译开关（关掉上一个，打开 Adc）

编辑开关文件：

```bash
cd /opt/openharmony/KaihongOS_4.1.2_Lite_KHP-Hi3863-EB500_Release
nano vendor/kaihong/khp_hi3863_eb500/app/enable_function.gni
```

用 `Ctrl+W` 搜索（nano 里搜索键），或直接找到这两行改成：

```
En_Adc = true          ← 原来是 false，改成 true
En_LightSpark = false  ← 原来是 true，改成 false（关掉实训三的开关）
```

> 关键：指导书要求"仅开启 En_Adc"。实训三的 `En_LightSpark` 必须关掉，否则两个实验抢资源。  
> 其他默认 true 的系统级开关（如 enable_at、enable_dsoftbus、En_Softbus_Logs 等）保持不动即可，不用管。

保存：`Ctrl+O` → 回车 → `Ctrl+X`。

验证改对了：

```bash
grep -nE 'En_Adc|En_LightSpark' vendor/kaihong/khp_hi3863_eb500/app/enable_function.gni
```

应看到 `En_Adc = true`、`En_LightSpark = false`。

---

## 第 2 步：编译固件

```bash
export PATH=/home/vboxuser/gn:/home/vboxuser/ninja:/home/vboxuser/gcc_riscv32/bin:/home/vboxuser/.local/bin:$PATH
hb set -p khp_hi3863_eb500
hb build -f
```

- 编译约 **15～22 分钟**（改开关会触发全量重编）。中途日志停几分钟是正常的（在跑 objdump/HSO 生成），不要中断。
- 看到 `khp_hi3863_eb500 build success` 就是成功。
- 若报 `gn` 相关错误：本环境 gn 已修好（源码 prebuilts 里是 20240115 版本），正常情况下不会再遇到。

成功后复制固件到共享文件夹：

```bash
cp ./out/khp_hi3863_eb500/khp_hi3863_eb500/ws63-liteos-app_all.fwpkg /opt/share/
cp ./out/khp_hi3863_eb500/khp_hi3863_eb500/ws63-liteos-app_all.fwpkg /opt/share/
```

---

## 第 3 步：接线（⚠️ 必须断电操作）

本实验需要外接模块，接线时**先断电**：

- **OLED 屏（I2C）**：注意 SDA / SCL 线序，**不要反接**（反接可能烧屏）。
- **滑动变阻器 / 土壤湿度传感器**：输出接到 **GPIO10**（ADC 输入引脚，代码里 `ADC_PIN 10`）。
- 片选引脚 GPIO8、GPIO7 由实验箱板载电路处理，代码里已初始化为输出高电平，一般不用你额外接。

接好后检查一遍再上电。

---

## 第 4 步：烧录固件（Windows 端）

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

> 注意：烧录前先关掉串口调试工具，否则占用 COM5 会烧录失败。

---

## 第 5 步：验证实验结果

1. 打开串口调试工具（UartAssist），**COM5、115200**
2. **旋转实验箱下方的滑动变阻器**，观察串口日志，应看到电压值随旋转变化：

```
The voltage of the sliding rheostat is: 1250 mv
The voltage of the sliding rheostat is: 890 mv
```

1. 同时 **OLED 屏同步显示**当前电压值
2. 两者都对 → 实验成功，**截图保存**（串口日志 + OLED 显示）

> 提示：串口日志里仍会有 `[KHCRERROR][LNN]...` 联网报错刷屏，那是无网环境的正常提示，不影响 ADC。如果刷太快看不清电压行，可以用文件方式抓日志再搜 `The voltage`（我这边有现成脚本可帮你抓，需要时叫我）。

---

## 提交前（指导书 4.2 / 4.3）

- **截图**：串口电压变化日志 + OLED 显示效果
- **口头准备**：老师会问 `AdcCallbackFunc` 的数据流转过程  
  （答：ADC 扫描完成 → 硬件自动回调 `AdcCallbackFunc(ch, buffer, length, next)` → 取 `buffer[1]` 存入全局 `gbuf` → `GetVal()` 延时后读回 gbuf → 串口打印 + OLED 显示）
- **6S**：断电后拔下 ADC 模块和 OLED 模块分类收纳，整理数据线，关串口工具和烧录软件，清理台面

---

## 关键坑点速查

| 坑       | 说明                                                      |
| ------- | ------------------------------------------------------- |
| 开关冲突    | 必须关 `En_LightSpark` 开 `En_Adc`，一次只开一个                   |
| OLED 依赖 | BUILD.gn 里 `deps += oled`，缺了会报 `OledShow` 未定义；源码里已有，不用改 |
| 接线      | 断电操作；OLED 的 SDA/SCL 别反接                                 |
| 引脚复用    | GPIO10 必须 `uapi_pin_set_mode(10, 5)` 复用为 ADC，代码里已有      |
| 串口占用    | 烧录前关串口工具                                                |
| 日志刷屏    | KHCRERROR 是正常无网报错，忽略即可                                  |

有任何一步卡住，把报错或界面截图发我。
