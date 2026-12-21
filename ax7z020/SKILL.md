---
name: ax7z020
description: 为 ALINX 黑金 AX7Z020 非 B 版开发和调试 Zynq-7000 工程。用户提到 AX7Z020、AC7Z020，或在此板上查引脚、写 Vivado XDC、RTL、PS7、SDK 裸机、lwIP、DMA、HLS、查 PetaLinux 教程时使用。按任务读取随包源码、板级接线和例程索引。
metadata:
  version: "1.1.0"
---

# AX7Z020 开发与调试

确认型号为 AX7Z020 + AC7Z020，器件 `xc7z020clg400-2`。AX7Z020B、AX7020、AX7Z010 的接线须各自确认。所有链接相对本文件。**先打开与任务相关的源文件**，只读该任务需要的依赖。无需先下载原工程或遍历资料包。

## 查板卡

- [接线、SW1 启动、供电、MIO、JTAG 和 PL](references/board.md)。默认没有配套模块，优先使用板载资源。Bank 35 默认 3.3 V，手册与教程的改档丝印冲突，核实实板后再改。I/O 禁接 5 V。
- [球位表](references/pins.csv) 按 `signal`、`mio`（如 MIO48）或 `ball` 查询。[连接器表](references/connectors.csv) 用 `connector` 加 `pin` 查，再按 `ball` 关联。`J21-22` 的球位叫 J20。J29-119/120 未知，`PACKAGE_ONLY`、`UNSPECIFIED` 不表示空闲。
- MIO 在 PS7 配置，EMIO 引到顶层才写 XDC。按工程端口、实测 Bank 电压和已有约束检查引脚冲突。答复给出端口、球位、Bank、有效电平及查证来源。

## 按任务打开源码

本包保留 Vivado / SDK 2017.4 的关键源文件。每个带 `main` 的文件是独立应用。先用对应硬件导出生成 standalone BSP；设备 ID、IRQ、地址和 IP 驱动以当前 `xparameters.h` 为准。不要同时编译多个应用，不要把整个 Skill 目录加入工程。下文“原例”沿用资料包代码，“精简实现”是独立编写的同用途源码。

### 千兆以太网、lwIP、08_net_test

1. 读原例 [main.c](assets/course_s1/08_net_test/src/main.c) 的 `main`，再读 [echo.c](assets/course_s1/08_net_test/src/echo.c) 的 `start_application`、`accept_callback`、`recv_callback`。启动横幅写 6001，实际 `tcp_bind` 端口为 **7**。DHCP 超时回退 192.168.1.10/24，按串口打印的地址测试。同网段多板须分配唯一 MAC。
2. ARM 工程还需 [platform_zynq.c](assets/course_s1/08_net_test/src/platform_zynq.c)、[platform.h](assets/course_s1/08_net_test/src/platform.h)、[platform_config.h](assets/course_s1/08_net_test/src/platform_config.h)。检查 `init_platform`、私有定时器中断、`TcpFastTmrFlag`、`TcpSlowTmrFlag` 和循环里的 `xemacif_input`。不要混入其他应用的 `sdk_platform`。原 BSP 为 lwIP 1.4.1 RAW，`NO_SYS=1`、`LWIP_DHCP=1`、`TCP_WND=2048`、`TCP_SND_BUF=8192`。
3. 原例 PS GEM0 基地址 `0xE000B000`，RGMII 走 MIO16–27，MDC/MDIO 走 52/53，KSZ9031RNX 默认 PHY 地址 3。网卡不协商时查 [xemacpsif_physpeed.c](assets/course_s1/08_net_test/bsp/xemacpsif_physpeed.c) 的 `get_phy_speed_ksz9031` 和 PHY ID 分支。随包驱动基于 `2017_4` 补丁，修正了 KSZ9031 和 JL2121 协商超时分支的空返回，按 `phy_setup` 约定返回 `XST_FAILURE`。仅用于同版 BSP，不能作为应用源重复链接。原工程 `net_test.xdc` 的 Y9 与 PL RGMII 约束不适用本板 PS 网口，已排除。
4. PC 连接板卡后从 Skill 目录运行 `python scripts/echo_check.py 板卡IP`，见 [校验脚本](scripts/echo_check.py)。预期 `PASS: 256 bytes`。原回调仅处理 `p->len`，发送空间不足仍释放缓冲，关闭后还访问 PCB。移植时处理整条 pbuf 链、发送背压和关闭返回值，别把小包成功当作持续吞吐验证。

### PL、GPIO 和串口

- **独立 PL 点灯**　精简实现 [led.v](assets/course_s1/01_led/led.v) + [led.xdc](assets/course_s1/01_led/led.xdc)，顶层 `led`。U18 输入 50 MHz，KEY1 低有效复位。默认四灯每秒翻转一次，仿真可将 `PERIOD` 设为 3。
- **PS 经 EMIO**　原例 [控灯](assets/course_s1/06_ps_emio/led/helloworld.c) 或 [按键中断](assets/course_s1/06_ps_emio/key/helloworld.c) 配合 [emio.xdc](assets/course_s1/06_ps_emio/emio.xdc)。EMIO 宽 5，GPIO 54–57 驱动 LED1–4，58 对应 KEY1。原例上升沿表示松开，移植时让中断共享标志具备可见性并消抖。
- **AXI GPIO**　原例 [寄存器写灯](assets/course_s1/07_ps_axi_gpio/helloworld.c) 和 [led.xdc](assets/course_s1/07_ps_axi_gpio/led.xdc)。原地址 `0x41200000`，DATA/TRI 偏移 0/4。移植优先用 `Xil_Out32` 并核对当前地址表。
- **RS485**　原例 [双路互发](assets/course_s2_sdk/05_rs485_test/main.c) 和 [rs485.xdc](assets/course_s2_sdk/05_rs485_test/rs485.xdc)。PS UART0 + MIO9 控制第一路，PL UART16550 + AXI GPIO 控制第二路。需要正确连接两路差分总线。PC 调试串口另走 UART1，115200 波特。

### 数据传输、传感器和 HLS

- **AXI DMA**　精简实现 [dma_intr.c](assets/course_s2_sdk/10_dma_loopback/dma_intr.c)。关闭 SG，两个 32 位内存通道经 HP 访问 DDR，MM2S → AXI Stream FIFO → S2MM，传递 TLAST。S2MM 中断接 PS GIC，原 BSP 为 IRQ 62。先接收后发送，完成后失效接收缓存，比较两组不同数据。预期 `PASS: 2 x 320 bytes`。失败查两通道状态、IRQ 和 TLAST。SG 的 BD 环不能直接套用此代码。
- **片内与板温**　精简实现 [PS XADC](assets/course_s2_sdk/02_ps_xadc/main.c) 读取芯片温度和两路电压，[LM75](assets/course_s2_sdk/03_i2c_test/lm75.c) 经 I2C0 读板上温度。LM75 地址 0x48，结果是有符号半度值。两者温度均以毫摄氏度打印。
- **HLS**　精简核心 [average_float.cpp](assets/course_s3_hls/average_float/average_float.cpp) 配原例 [SDK 主机](assets/course_s3_hls/average_float/helloworld.c)。顶层 `average_float`，1–1024 个浮点数，m_axi 访问 DDR，AXI-Lite 控制，完成中断接 PS。重新生成 `xaverage_float.h`。主机用 1024 点，预期均值约 1.7。先用 C 仿真校验再集成。
- EMIO 控灯与 HLS 主机共用一份原例 [platform.c](assets/sdk_platform/platform.c)、[platform.h](assets/sdk_platform/platform.h)、[platform_config.h](assets/sdk_platform/platform_config.h)。只在这些应用中加入该目录的源文件及头文件搜索路径。

## 补查资料和交付

[四册教程与工程目录](references/courses.md) 只用于补查完整工程、未附模块、BD 和 Linux 步骤。使用用户提供的资料根目录或 `AX7Z020_ROOT` 定位原件。不要把教程目录里的每一项都当成已打包源码。Xilinx 文件保留原授权，限用于 Xilinx 设备或与之交互的应用。包内没有厂商整套工程、自动生成 BSP、启动镜像或外设模块。

改工程前保留原件。报告具体文件与符号、版本差异、可观察的通过条件和已完成的检查。区分语法检查、仿真、综合、上板四种证据。烧写 Flash、覆盖 SD 或替换全局库前确认用户授权。
