# 鸿蒙南向设备开发与北向应用开发综合实训

![OpenHarmony](https://img.shields.io/badge/OpenHarmony-4.1.2%20Lite-blue)
![KaihongOS](https://img.shields.io/badge/KaihongOS-EB500%20%2F%20Hi3863-green)
![ArkTS](https://img.shields.io/badge/ArkTS-DevEco%20Studio-purple)
![构建](https://img.shields.io/badge/编译-358%2F358%20通过-brightgreen)

> OpenHarmony / KaihongOS 全栈实践：从底层设备驱动到上层应用开发，完整覆盖环境搭建、交叉编译、外设驱动、软总线组网与 ArkTS 应用开发链路。

## 项目架构总览

![项目架构总览](assets/overview.svg)

## 一、项目简介

本项目汇总了鸿蒙生态两条技术路线的综合实训成果：

- **南向（设备开发）**：基于 KHP-EB500 开发板（Hi3863，RISC-V）与 KaihongOS 4.1.2 Lite，从零搭建 hb / GN / Ninja + gcc_riscv32 交叉编译环境，完成 HelloWorld、GPIO 点灯、ADC 电压采样、UART 通信四个外设实验及智慧农业综合实践。
- **北向（应用开发）**：基于 DevEco Studio 与 ArkTS / ArkUI，完成可交互计算器、贪吃蛇小游戏、记账本应用、ChatKit 即时通讯与 OHPM 三方库集成等工程，覆盖 UI 交互、数据库、系统 Kit 调用与真机安装验证打通完整链路。

## 二、技术栈

| 方向 | 技术 |
| --- | --- |
| 南向平台 | KHP-EB500（Hi3863，RISC-V）、OpenHarmony / KaihongOS 4.1.2 Lite、CMSIS-RTOS2 |
| 南向工具链 | hb / GN / Ninja、gcc_riscv32 交叉编译、VirtualBox + Ubuntu 20.04、VSCode Remote-SSH |
| 外设与接口 | IoT GPIO / ADC / UART、DHT11、土壤湿度传感器、OLED（I2C）、PWM 执行器 |
| 前沿能力 | 物模型 phyModel、Distributed Softbus、多线程采集、License 授权机制 |
| 北向开发 | DevEco Studio 4.1/4.2、ArkTS、ArkUI、Stage 模型 |
| 数据与 Kit | RDB 关系型数据库、Map Kit、Media Library Kit、OHPM 三方库 |
| 烧录调试 | BurnTool（750000）、UartAssist / SSCOM（115200-8-N-1）、pyserial 串口脚本 |

## 三、南向设备开发

### 3.1 开发环境搭建

- VirtualBox + Ubuntu 20.04 虚拟机，host-only 网卡，共享文件夹 `D:\share → /opt/share` 用于传固件
- 源码目录：`/opt/openharmony/KaihongOS_4.1.2_Lite_KHP-Hi3863-EB500_Release`
- 工具链 PATH：`gn`（源码指定 20240115 版）、`ninja` 1.11.0、`gcc_riscv32`
- 构建命令：`hb set -p khp_hi3863_eb500 && hb build -f`，产物 `ws63-liteos-app_all.fwpkg`

### 3.2 四个外设实验

通过 `enable_function.gni` 编译开关一次只启用一个实验，避免外设资源冲突：

| 实验 | 编译开关 | 核心实现 | 验证现象 |
| --- | --- | --- | --- |
| HelloWorld | `enable_hello` | `APP_FEATURE_INIT` 注册入口 + CMSIS-RTOS2 线程 | 串口输出 `Hello world.` |
| GPIO 点灯 | `En_LightSpark` | `IoTGpioSetOutputVal` 翻转 GPIO11 | 串口 `LightOn` / `LightOff`，LED 闪烁 |
| ADC 电压采样 | `En_Adc` | GPIO10 复用 ADC 通道 3 + 回调读取 | 串口与 OLED 同步显示电压，随变阻器变化 |
| UART 通信 | `En_UartDemo` | UART0 阻塞式收发（115200-8-N-1） | 字符逐字节回显 |

### 南向开发流程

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

### 3.3 智慧农业综合实践

- 多模块联动：DHT11 温湿度、土壤湿度 ADC 采样、风扇 / 水泵 / 蜂鸣器 GPIO 执行器
- 阈值联动逻辑：`fanSwitch==1 && 温度>阈值` 触发风扇，`pumpSwitch==1 && 湿度<阈值` 触发水泵，阈值由智慧屏经软总线下发
- 问题定位：`erase all` 烧录会擦除 Flash 中的 License 授权信息，而软总线启动强制校验 License，导致设备无法被智慧屏发现。通过启动日志与源码交叉验证定位根因，完成 License 重新激活。

**阈值联动逻辑：**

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

## 四、北向应用开发

| 工程 | 主要内容 |
| --- | --- |
| 可交互计算器 | 表达式解析（`ExprParser`）、按钮事件绑定、退格 / 百分号 / 连续运算修正 |
| 贪吃蛇小游戏 | `setInterval` 游戏循环、方向按键映射、碰撞判定与重新开始 |
| 记账本 acountBook | 修复 ArkTS 严格模式错误 44 处，配置 RDB 建表与数据操作，重签构建成功 |
| ChatKit 即时通讯 | 集成 Map Kit / Media Library Kit，实现头像更换、图片发送、位置展示；API12 → API11 适配 |
| OhpmLibDemo | 集成 `@pura/harmony-dialog`、`@ohos/crypto-js`、`@ohos/axios`，弹窗 / 加密 / 网络请求 |
| basic_api11 / FileOperation | 梳理 58 个 UI 页面、串联主页交互；修复 Node / SDK 路径与签名配置 |

## 五、问题与解决方案（排障亮点）

1. **gn 版本不匹配**：编译报 `ohos_components_support`，替换为源码指定的 20240115 版本后解决。
2. **GN 配置拼写错误**：`En_UartDemo = flase`，修正为 `false` 后构建成功。
3. **COM5 被独占**：烧录工具、串口工具、激活工具三者互斥，关闭占用进程后恢复正常。
4. **软总线无法组网**：License 被 `erase all` 擦除且 SN 绑定不一致，通过云端历史记录重新激活解决。

## 六、项目收获

- 打通南向"环境搭建 → 交叉编译 → 固件烧录 → 串口验证"完整开发链路，全量编译 358/358 模块通过。
- 建立"多传感器 + 执行器 + 软总线上报"的综合项目认知，形成可复用的日志分析与故障定位路径。
- 掌握 ArkTS 严格模式规范与 DevEco 工程配置，具备从编码、构建到真机安装验证的全流程能力。
- 具备北向 + 南向双向开发实践经验，理解从应用层 UI 到底层硬件驱动的完整链路。

---

> 本项目为个人实训成果整理，用于技术学习与交流。
