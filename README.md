# 鸿蒙南向设备开发与北向应用开发综合实训

> 从底层设备驱动到上层应用开发的全栈实践。南向基于 KHP-EB500（Hi3863 / RISC-V）与 KaihongOS 4.1.2 Lite，打通「环境搭建 → 交叉编译 → 固件烧录 → 串口验证」完整链路；北向基于 DevEco Studio 与 ArkTS / ArkUI，覆盖 UI 交互、数据库、系统 Kit 与三方库集成。

**项目角色：个人实践（设备开发 + 应用开发）**

**项目状态：全部实验完成并通过验证**

---

![OpenHarmony](https://img.shields.io/badge/OpenHarmony-4.1.2%20Lite-blue)
![KaihongOS](https://img.shields.io/badge/KaihongOS-EB500%20%2F%20Hi3863-green)
![ArkTS](https://img.shields.io/badge/ArkTS-DevEco%20Studio-purple)
![构建](https://img.shields.io/badge/编译-358%2F358%20通过-brightgreen)

---

## 1. 项目介绍

鸿蒙生态的开发分为两条路线：

- **南向（设备开发）**：面向硬件，为开发板编写固件，驱动 GPIO / ADC / UART 等外设，编译出可烧录的镜像。
- **北向（应用开发）**：面向用户，使用 ArkTS / ArkUI 在 DevEco Studio 中开发运行在鸿蒙设备上的应用。

本项目把两条路线完整走了一遍。南向从零搭建 Ubuntu 交叉编译环境，完成四个外设实验和一个智慧农业综合实践；北向完成六个可编译运行的应用工程，覆盖计算器、小游戏、数据库、系统 Kit 与 OHPM 三方库。

项目要解决的真实问题：

- 交叉编译环境依赖多、版本敏感（gn / ninja / gcc_riscv32 必须匹配）
- 多个实验共用外设，编译开关配置错误会导致资源冲突
- 烧录与串口验证的波特率不同，混用会导致验证失败
- 软总线组网依赖 License 授权，问题现象与根因相距较远
- ArkTS 严格模式与 API 版本差异会导致大量编译错误

## 2. 项目架构总览

![项目架构总览](assets/overview.svg)

核心数据流：

```text
【南向】
改编译开关 → hb build 交叉编译 → 生成 .fwpkg
    → BurnTool 烧录（750000） → RST 重启 → 串口验证（115200）

【北向】
DevEco 工程 → ArkTS / ArkUI 编码 → 构建 HAP → 签名 → 真机安装验证
```

## 3. 核心功能

### 3.1 南向 · 环境搭建

- VirtualBox + Ubuntu 20.04 虚拟机，host-only 网卡，共享文件夹 `D:\share → /opt/share` 传固件
- 源码目录：`/opt/openharmony/KaihongOS_4.1.2_Lite_KHP-Hi3863-EB500_Release`
- 工具链：gn（源码指定 20240115 版）、ninja 1.11.0、gcc_riscv32，靠 PATH 引入
- VSCode Remote-SSH 远程开发
- 构建命令：`hb set -p khp_hi3863_eb500 && hb build -f`

### 3.2 南向 · 四个外设实验

通过 `enable_function.gni` 编译开关一次只启用一个实验，避免外设资源冲突：

| 实验 | 编译开关 | 核心实现 | 验证现象 |
| --- | --- | --- | --- |
| HelloWorld | `enable_hello` | `APP_FEATURE_INIT` 注册入口 + CMSIS-RTOS2 线程 | 串口输出 `Hello world.` |
| GPIO 点灯 | `En_LightSpark` | `IoTGpioSetOutputVal` 翻转 GPIO11 | 串口 `LightOn` / `LightOff`，LED 闪烁 |
| ADC 电压采样 | `En_Adc` | GPIO10 复用 ADC 通道 3 + 回调读取 | 串口与 OLED 同步显示电压 |
| UART 通信 | `En_UartDemo` | UART0 阻塞式收发（115200-8-N-1） | 字符逐字节回显 |

**南向开发流程：**

```mermaid
flowchart LR
    A[改编译开关<br/>enable_function.gni] --> B[hb build -f<br/>交叉编译 RISC-V]
    B --> C[生成 .fwpkg<br/>固件包]
    C --> D[BurnTool 烧录<br/>COM5 @ 750000]
    D --> E[RST 重启]
    E --> F[串口验证<br/>115200-8-N-1]
    F -->|现象不符| A
    F -->|验证通过| G[完成]
```

### 3.3 南向 · 智慧农业综合实践

- 多模块联动：DHT11 温湿度、土壤湿度 ADC 采样、风扇 / 水泵 / 蜂鸣器执行器
- 阈值与开关由智慧屏经软总线下发
- License 授权机制与软总线组网排障

**智慧农业阈值联动逻辑：**

```mermaid
flowchart TD
    S1[DHT11 温湿度传感器] --> L{温度 > 阈值?}
    S2[土壤湿度 ADC] --> M{湿度 < 阈值?}
    SW1[风扇开关 fanSwitch] --> L
    SW2[水泵开关 pumpSwitch] --> M
    L -->|是 且开关开| FAN[启动风扇 GPIO6 + temp_alarm 上报]
    M -->|是 且开关开| PUMP[启动水泵 GPIO12 + soil_alarm 上报]
    FAN --> SB[软总线 Distributed Softbus]
    PUMP --> SB
    SB --> SCREEN[智慧屏显示 + 阈值下发]
```

### 3.4 北向 · 六个应用工程

| 工程 | 主要内容 |
| --- | --- |
| 可交互计算器 | 表达式解析（`ExprParser`）、按钮事件绑定、退格 / 百分号 / 连续运算修正 |
| 贪吃蛇小游戏 | `setInterval` 游戏循环、方向按键映射、碰撞判定与重新开始 |
| 记账本 acountBook | 修复 ArkTS 严格模式错误 44 处，配置 RDB 建表与数据操作，重签构建成功 |
| ChatKit 即时通讯 | 集成 Map Kit / Media Library Kit，实现头像更换、图片发送、位置展示；API12 → API11 适配 |
| OhpmLibDemo | 集成 `@pura/harmony-dialog`、`@ohos/crypto-js`、`@ohos/axios`，弹窗 / 加密 / 网络请求 |
| basic_api11 / FileOperation | 梳理 58 个 UI 页面、串联主页交互；修复 Node / SDK 路径与签名配置 |

## 4. 技术栈

### 设备端（南向）

- **硬件平台**：KHP-EB500（Hi3863，RISC-V）、OpenHarmony / KaihongOS 4.1.2 Lite、CMSIS-RTOS2
- **构建系统**：hb / GN / Ninja、gcc_riscv32 交叉编译
- **外设接口**：IoT GPIO / ADC / UART、OLED（I2C）、DHT11、土壤湿度传感器
- **系统能力**：物模型 phyModel、Distributed Softbus、多线程采集、License 授权
- **烧录调试**：BurnTool（750000）、UartAssist / SSCOM（115200-8-N-1）、pyserial 串口脚本

### 应用端（北向）

- **开发套件**：DevEco Studio 4.1 / 4.2、ArkTS、ArkUI、Stage 模型
- **数据与 Kit**：RDB 关系型数据库、Map Kit、Media Library Kit
- **三方库**：OHPM（harmony-dialog / crypto-js / axios）
- **工程配置**：HAP 签名、Node / SDK 路径、API 版本适配

### 环境与工具

- VirtualBox、Ubuntu 20.04、VSCode Remote-SSH、共享文件夹
- Git、GitHub

## 5. 项目目录

```text
harmonyos-practice/
│
├── assets/
│   └── overview.svg              项目架构总览图
│
├── scripts/                      真实编译与环境配置脚本
│   ├── setup_toolchain.sh        配置 gn / ninja / gcc_riscv32 的 PATH
│   ├── setup_hb.sh               安装 hb 构建工具
│   ├── build_hello.sh            HelloWorld 编译（切开关 + hb build）
│   ├── build_hello_quiet.sh      静默版 HelloWorld 编译
│   ├── build_light.sh            GPIO 点灯编译
│   ├── switch_light.sh           切换到点灯实验开关
│   ├── check_env.sh              环境检查
│   ├── check_hb.sh               检查 hb 安装
│   ├── check_build.sh            编译产物检查
│   ├── do_build.sh               通用编译入口
│   ├── fix_gn.sh                 gn 版本修复
│   ├── replace_gn.sh             替换 gn 二进制
│   └── fix_prebuilts*.sh         预编译工具链修复
│
├── config/
│   └── enable_function_agri.gni  智慧农业编译开关配置样本
│
├── docs/
│   ├── labs/                     各实验操作步骤
│   │   ├── 04-ADC电压采样.md
│   │   ├── 05-UART通信.md
│   │   └── 10-智慧农业综合实践.md
│   ├── guides/
│   │   └── 知识点总览.md         全部实训的知识点梳理
│   └── assets/
│
├── 环境搭建与问题排查.md         开发环境搭建与典型问题
├── 开发流程说明.md               南向 / 北向完整工作流
├── .gitignore
└── README.md
```

## 6. 环境搭建

详见 [`环境搭建与问题排查.md`](环境搭建与问题排查.md) 与 [`docs/guides/知识点总览.md`](docs/guides/知识点总览.md)。

简要步骤：

```bash
# 1. 安装工具链后，写入 PATH（见 scripts/setup_toolchain.sh）
export PATH=/home/vboxuser/gn:/home/vboxuser/ninja:/home/vboxuser/gcc_riscv32/bin:$PATH

# 2. 指定产品
hb set -p khp_hi3863_eb500

# 3. 切换编译开关后全量编译（一次只开一个实验）
hb build -f

# 4. 产物
# out/khp_hi3863_eb500/khp_hi3863_eb500/ws63-liteos-app_all.fwpkg
```

烧录与验证参数：

- 烧录（BurnTool）：COM5，波特率 **750000**，格式 erase all
- 验证（UartAssist）：COM5，波特率 **115200**，8-N-1
- 注意：烧录工具与串口工具互斥，不能同时占用 COM5

## 7. 问题与解决方案（排障亮点）

1. **gn 版本不匹配**：编译报 `ohos_components_support`，替换为源码指定的 20240115 版本后解决。
2. **GN 配置拼写错误**：`En_UartDemo = flase`，修正为 `false` 后构建成功。
3. **COM5 被独占**：烧录工具、串口工具、激活工具三者互斥，关闭占用进程后恢复正常。
4. **License 被擦除导致软总线无法组网**：`erase all` 烧录会擦除 Flash 中的 License 授权信息，而软总线启动强制校验 License，导致设备无法被智慧屏发现。通过启动日志与源码交叉验证定位根因，完成 License 重新激活。
5. **ArkTS 严格模式错误**：修复 44 处 `any` / 下标访问 / 接口类型缺失问题，构建成功。
6. **API 版本不兼容**：API12 的 HAP 无法安装到 API11 设备，新建 API11 工程适配后安装成功。

## 8. 项目收获

- 打通南向「环境搭建 → 交叉编译 → 固件烧录 → 串口验证」完整开发链路，全量编译 358/358 模块通过。
- 建立「多传感器 + 执行器 + 软总线上报」的综合项目认知，形成可复用的日志分析与故障定位路径。
- 掌握 ArkTS 严格模式规范与 DevEco 工程配置，具备从编码、构建到真机安装验证的全流程能力。
- 具备北向 + 南向双向开发实践经验，理解从应用层 UI 到底层硬件驱动的完整链路。

## 9. 我的角色

个人项目，独立完成：

- 开发环境搭建与工具链版本问题排查
- 四个外设实验的编译、烧录与串口验证
- 智慧农业综合实践的模块联动分析与软总线故障定位
- 六个北向应用工程的开发、错误修复与真机验证
- 操作步骤文档与知识点整理

## 10. License / Usage

本项目为个人实训成果整理，主要用于：

- 鸿蒙设备开发与应用开发学习
- 技术实践记录与复盘
- Portfolio / 求职项目展示

代码与文档按「现状可用」原则提供，脚本中的路径需按本机环境调整。如需交流开发或排障思路，可通过 GitHub 联系。
