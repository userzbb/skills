---
name: ax7z020
description: 为 ALINX 黑金 AX7Z020 非 B 版开发和调试 Zynq-7000 工程。用户提到 AX7Z020、AC7Z020 或明确在此板上编写 Vivado XDC、Verilog、PS7、SDK 裸机、lwIP、DMA、HLS、PetaLinux，查引脚、选例程或查教程时使用。包含板上接线、无扩展模块实验、代码和厂商资料索引。其他型号须另核对接线。
metadata:
  version: "1.0.0"
---

# ALINX AX7Z020 开发与调试

## 接到任务时

1. 确认板型、工程 part、工具版本和现有硬件。这里使用 AX7Z020 + AC7Z020、XC7Z020-2CLG400I，Vivado part `xc7z020clg400-2`。AX7Z020B、AX7020 和 AX7Z010 的接线不能直接套用。没有扩展模块时优先用板载 LED、片内数据、DDR 回环和串口。
2. 按下面的信号表判断 PS MIO、EMIO、PL 或专用引脚。对照设计顶层、已启用的 XDC、PS7 配置和当前 BSP。答复中给出信号、球位或 MIO、Bank、电平和占用情况。未确定的脚保留未知。
3. 需要例程时按末尾 S1–S4 的章节和目录名精确定位。若用户给了资料包路径，或设置了 `AX7Z020_ROOT`，从那里读对应文件。没有资料包时直接用这里的表和代码，缺失参数查厂商公开资料，注明来源。不要假称读过用户本地工程。
4. 修改工程先保留原件。检查端口、时钟、复位、地址和驱动模式，用仿真、编译或上板结果验证。交付时说明已做的检查、未验证部分和判定通过的可观察现象。烧写 Flash、覆盖 SD 卡或替换全局库须另有明确授权。

## 接线与启动

依据《AX7Z020开发板用户手册》REV1.0 和 [AMD CLG400 封装表](https://download.amd.com/adaptive-socs-and-fpgas/developer/adaptive-socs-and-fpgas/package-pinout-files/z7packages/xc7z020clg400pkg.txt)。球位与排针号分开查，`J21-22` 接名为 `J20` 的芯片球位。

- 整板 DC 5 V，I/O 禁止接 5 V。Bank 13、34 默认 3.3 V。Bank 35 默认 3.3 V，底板 J28/J29 都断开。手册 p.49 写 J28 对应 2.5 V、J29 对应 1.8 V，S1 p.19 照片反标。改档前断电核对实板，改后测 VCCIO35 并核对整个 Bank，勿同时短接。核心板同名 J29 是板间连接器。
- SW1 按 1/2 顺序，JTAG 为 ON/ON，QSPI 为 OFF/ON，SD 为 OFF/OFF。断电设置，重新上电。MicroSD 常用 FAT32 根目录 `BOOT.bin`。调试串口走 Mini USB CP2102GM、UART1、115200 波特。J3 下载口 1/3/5/9 为 TCK/TDO/TMS/TDI，对应 F9/F6/J6/G6，2/10 接地，4/6 接 3.3 V，7/8 悬空。
- PS_CLK E7 为 33.333333 MHz。PS Bank 502 接 1 GiB DDR3，2×16 位 MT41K256M16TW-107，约 533 MHz。PS7 时序看实际工程。W4 对应 DQS3_N，手册 p.13 的 DQS4_N 与同一行芯片名矛盾。QSPI W25Q256FVEI 为 32 MiB。PS_POR_B 在 C7，DONE 在 R11。

### PL 与 XADC（手册 p.18、27–28、34–38、43–48）

| 用途 | 球位（差分按 P/N） | 注意 |
|---|---|---|
| PL_GCLK1 | U18 | Bank 34，50 MHz，20 ns。PS FCLK 另查 BD |
| LED1–4 | J14 K14 J18 H18 | Bank 35，低亮 |
| KEY1–4 | M15 M14 L17 L16 | Bank 35，按下低。同步后消抖，KEY1 可在设计中用作复位 |
| RS485 第二路 TX/RX/DE | W13 V12 U19 | Bank 34，半双工 |
| HDMI CLK、D0、D1、D2 | U13/V13 W14/Y14 Y18/Y19 Y16/Y17 | Bank 34，输出用 TMDS_33。DDC SCL/SDA 在 V18/V17。S1 HDMI 例程另占 V16 即 J20-21 |
| MIPI CLK、LAN0、LAN1 | Y7/Y6 W11/Y11 U9/U8 | Bank 13。低功耗对 V8/W8 T9/U10 Y12/Y13，CAM_GPIO/CLK/SCL/SDA 为 U7 V7 T5 U5 |
| SMA AD1、AD2 | E17/D18 E18/E19 | VAUX1、VAUX9，先核实模拟前端量程 |
| 板上电压、电流 | F19/F20 K9/L10 | VAUX12、VP/VN，不能按外部 5 V 直连 |

J20 为 Bank 34，J21 为 Bank 35。均为 2×20，1/37/38 接地，2 为 +5 V，39/40 为 +3.3 V。以下每行从 3 到 36 脚依次排列，每组两脚，按丝印定位。

- J20 `R14/P14 U12/T12 T15/T14 T11/T10 U15/U14 P19/N18 R17/R16 P15/P16 N17/P18 V16/W16 R18/T17 W19/W18 W20/V20 P20/N20 U17/T16 U20/T20 V15/W15`
- J21 `M18/M17 K19/J19 B19/A20 B20/C20 G19/G20 M19/M20 D20/D19 L20/L19 F16/F17 H20/J20 G18/G17 H17/H16 G15/H15 K18/K17 J16/K16 N16/N15 L15/L14`

图中 15/16 虽标 clk，AMD 未标专用时钟。查 J20 的 11/12、13/14、29/30 或 J21 的 25/26、29/30。排针图网名与芯片极性有差异，如 J20-9 是 IO1_4N，T11 却是 L1P。差分设计按封装和板上实际接线核实。

### PS MIO（顺序对应，PS7 内配置）

MIO0–15 为 Bank 500 / 3.3 V，16–53 为 Bank 501 / 1.8 V。不要给这些专用 MIO 写 PL XDC。EMIO 路由至 PL 顶层后需要 XDC。

| MIO | 信号 | 球位 |
|---|---|---|
| 0 | J30-88，底板用途未列 | E6 |
| 1–6 | QSPI CS、D0–3、SCK | A7 B8 D6 B7 A6 A5 |
| 7–9 | RTC SQW、QSPI FBCLK（08 工程）、RS485-1 DE | D8 D5 B5 |
| 10–13 | CAN0 RX/TX、CAN1 TX/RX | E9 C6 D9 E8 |
| 14–15 | RS485-1 UART0 RX/TX | C5 C8 |
| 16–21 | GEM0 TXCK、TXD0–3、TXCTL | A19 E14 B18 D10 A17 F14 |
| 22–27 | GEM0 RXCK、RXD0–3、RXCTL | B17 D11 A16 F15 A15 D13 |
| 28–31 | USB0 D4、DIR、STP、NXT | C16 C13 C15 E16 |
| 32–39 | USB0 D0–3、CLK、D5–7 | A14 D15 A12 F12 A11 A10 E13 C18 |
| 40–45 | SD0 CLK、CMD、D0–3 | D14 C17 E12 A9 F13 B15 |
| 46–47 | USB RESETN、SD CD | D16 B14 |
| 48–49 | UART1 TX/RX | B12 C12 |
| 50–51 | I2C0 SCL/SDA，24LC04、DS1338 (0x68)、LM75 (0x48) 共用，地址为 7 位 | B13 B9 |
| 52–53 | GEM0 MDC、MDIO | C10 C11 |

## 可独立复用的示例

### 只用板载时钟和 LED1

工程顶层用 `blink`。计数器由 FPGA 配置初始化。综合实现后检查 `report_io` 和 `report_timing_summary`，下载后 LED1 每半秒翻转。仿真可把 `HALF` 改为 3，观察每三个上升沿翻转一次。

```verilog
module blink #(parameter integer HALF = 25000000) (
    input wire sys_clk, output reg led_n = 1'b1
);
    reg [31:0] count = 0;
    always @(posedge sys_clk) begin
        if (count == HALF - 1) begin
            count <= 0;
            led_n <= ~led_n;
        end else count <= count + 1'b1;
    end
endmodule
```

```tcl
set_property -dict {PACKAGE_PIN U18 IOSTANDARD LVCMOS33} [get_ports sys_clk]
create_clock -period 20.000 -name sys_clk [get_ports sys_clk]
set_property -dict {PACKAGE_PIN J14 IOSTANDARD LVCMOS33} [get_ports led_n]
```

### 复现 S1 的 08_net_test

板载 KSZ9031RNX 通过 RGMII 接 GEM0，PHY 地址默认 3。先核对 PS7 ENET0、MDIO、UART1 和复位，再查 BSP 的 `lwipopts.h` 与 `xemacpsif_physpeed.c`。2017.4 使用 lwIP 1.4.1。旧 BSP 可能缺 KSZ9031 支持，参照 `更新lwip库问题(1).pdf` 和 `2017_4` 同版本文件对比。`xaxiemacif_physpeed.c` 用于 PL AXI Ethernet。

原工程 `net_test.sdk/lwip/src/main.c` 调用 `init_platform`、`lwip_init`、`xemac_add`，启用中断和网卡，再启动 DHCP。DHCP 超时回退 192.168.1.10/24，以串口实际 IP 为准。`echo.c` 的启动横幅写 6001，但 `start_application` 实际绑定 **TCP 7**。原回调使用单段 `p->len`，长包要考虑整个 pbuf 链及发送背压。

下面是独立编写的裸机 IPv4 小包回显示例。沿用 Xilinx SDK lwIP Echo Server 模板的网络初始化、定时器和 `xemacif_input` 轮询，替换应用层 `echo.c`。每次回调最多接收 2048 字节，与这个 BSP 的 TCP_WND 相同。仅在单线程 RAW 回调中复用缓冲区。发送暂时受阻时保留 pbuf 让协议栈重试。超过上限则断开，勿将其用作任意长度的流转发器。

```c
#include "lwip/tcp.h"
#include "xil_printf.h"

static err_t reflect(void *arg, struct tcp_pcb *c, struct pbuf *p, err_t status)
{
    static unsigned char data[2048];
    (void)arg;
    if (!p) {
        if (tcp_close(c) == ERR_OK) return ERR_OK;
        tcp_abort(c);
        return ERR_ABRT;
    }
    u16_t n = p->tot_len;
    if (status == ERR_OK && n <= sizeof data &&
        pbuf_copy_partial(p, data, n, 0) == n) {
        err_t rc = tcp_write(c, data, n, TCP_WRITE_FLAG_COPY);
        if (rc == ERR_MEM) return ERR_MEM;
        if (rc == ERR_OK) {
            tcp_recved(c, n);
            pbuf_free(p);
            return ERR_OK;
        }
    }
    pbuf_free(p);
    tcp_abort(c);
    return ERR_ABRT;
}

static err_t connected(void *listener, struct tcp_pcb *c, err_t status)
{
    if (status != ERR_OK || !c) return ERR_VAL;
    tcp_accepted((struct tcp_pcb *)listener);
    tcp_recv(c, reflect);
    return ERR_OK;
}

int start_application(void)
{
    struct tcp_pcb *p = tcp_new();
    if (!p) return -1;
    struct tcp_pcb *listener = NULL;
    if (tcp_bind(p, IP_ADDR_ANY, 7) == ERR_OK) listener = tcp_listen(p);
    if (!listener) {
        tcp_close(p);
        return -1;
    }
    tcp_arg(listener, listener);
    tcp_accept(listener, connected);
    xil_printf("TCP echo listening on 7\r\n");
    return 0;
}

void print_app_header(void) { xil_printf("GEM0 TCP echo\r\n"); }
```

在 `main.c` 移除旧 `transfer_data` 声明与循环调用，检查 `start_application()` 的返回值，失败即报告并停止启动。保留快慢定时器服务。主机用 `python echo_check.py 板卡IP` 发送二进制数据，分段接收后逐字节核对。仅测试已获授权的板卡。

```python
import socket, sys

payload = bytes(range(256))
with socket.create_connection((sys.argv[1], 7), timeout=3) as s:
    s.sendall(payload)
    received = bytearray()
    while len(received) < len(payload):
        part = s.recv(len(payload) - len(received))
        if not part:
            raise EOFError(f"only {len(received)} bytes received")
        received.extend(part)
    if received != payload:
        raise ValueError("echo mismatch")
    print("PASS: 256 bytes")
```

### 只用板内数据验证 DMA

先看 S2 第 10 章 `dma_intr.c`。确认 `XAxiDma_HasSg` 为假，核对地址范围、通道方向、长度和中断。写入可预测序列，独立对齐收发缓冲区。非一致性缓存路径先清理发送和接收区，启动 S2MM 接收再发 MM2S，完成后失效接收缓存并逐字节比较。等待应有超时并报告两通道状态。AXI Stream 同时满足 TVALID 和 TREADY 时计数，按包产生 TLAST。SG 模式改查第 15 章描述符环。没有 ADC 时用 PL 计数器代替采集端，保持流宽和帧边界，不能用原始采集镜像证明修改有效。

## 按任务查原始资料

教程页码按对应版本目录，文件夹以本节标明的目录为基准。资料包和厂商完整工程需另备。优先读 `*.xpr` 里的实际源文件引用、`*.srcs/sources_1/bd`、`*.srcs/constrs_1`、`repo`、`*.sdk/<应用>/src`，避开 `.cache`、`.runs`。旧工程先在短英文路径的副本里使用匹配版本 Vivado / SDK 2017.4。切换到新版先检查 IP 和 BSP 差异，改硬件后重新生成 bitstream、硬件导出、BSP 与启动镜像。教程用于理解步骤，避免直接复制 PDF 排版代码。

### S1 基础 V1.04 · `course_s1`

文件名开头拼作 `cource_s1_`。第 1–3 章 p.12/23/33 讲检测、架构与环境。建议先跑 01、03，再按需求选 EMIO、AXI GPIO 或网络。

| 章 / 页 | 目录 | 先看什么 |
|---|---|---|
| 4 / 41 | `01_led` | led.v、led.xdc，板载时钟与低有效输出 |
| 5 / 74 | `02_hdmi_out_test` | top.v、color_bar.v、hdmi_out_test.xdc，需 HDMI 显示器 |
| 6 / 83 | `03_ps_hello` | hello/src/helloworld.c，串口确认 PS 启动 |
| 7 / 124 | `04_ps_timer` | 私有定时器中断。所查包 ps_timer_test/src 缺 C 源码，按章节重建 |
| 8 / 135 | MIO 概念 | p.137 引用 AX7020/AX7010 的 MIO0/13 点灯。此板用户灯在 PL，转第 9 或 10 章 |
| 9 / 152 | `06_ps_emio` | emio_led_test、emio_key_test。该例 GPIO 54–57 控灯，58 读 KEY1 |
| 10 / 165 | `07_ps_axi_gpio` | axi_led、key_test，查 AXI 地址及中断 |
| 11 / 190 | `08_net_test` | lwip/src/main.c、echo.c，需网线和主机 |
| 12 / 200 | `09_custom_pwm_ip` | repo/ax_pwm_1.0、pwm_test，AXI 寄存器与 PWM |
| 13 / 221 | `10_vdma_hdmi_out` | vdma_hdmi，DDR 帧缓存和显示时序 |
| 14–23 | `11_linux_base`、`资源文件` | 虚拟机 239、Vivado 252、PetaLinux 262、NFS 266、定制系统 270、SDK 284、GPIO 293、HDMI 298、Debian 309、QSPI 322 |

另有 `led_qspi_sd` 启动示例。`SD卡恢复出厂状态.pdf` 涉及整卡覆盖，仅在恢复任务查阅。

### S2 SDK V1.05 · `course_s2_sdk`

`01_ps_mio` 和 `06_lcd7_display` 在所查包只有缓存。编号与章节有偏移，按完整名称查。

| 章 / 页 | 目录 | 入口与限制 |
|---|---|---|
| 1 / 14 | `01_ps_uart` | ps_uart_test/main.c，串口收发 |
| 2 / 21 | `02_ps_xadc` | ps_xadc_test、ps_axi_xadc_test，先测片内温度电压 |
| 3 / 33 | `03_i2c_test` | rtc_test/rtc.c、temp_test/temp.c。所查 eeprom_test 的 helloworld.c 只是模板 |
| 4 / 41、5 / 45 | `04_ps_can`、`05_rs485_test` | can_test、rs485_test，检查总线对端、终端与方向控制 |
| 6 / 57 | `06_pl_read_write_ps_ddr` | 看 system.bd 和 PL 主机逻辑，hello 应用只打印问候 |
| 7 / 68 | `07_bram_test` | bram_intr_test/main.c，共享 BRAM 与中断 |
| 8 / 78、9 / 88 | `08_dualcore_amp`、`09_freeos_test` | cpu0_app、cpu1_app 分区与启动，freeos_led 的 FreeRTOS 调度 |
| 10 / 92 | `10_dma_loopback` | top.bd、dma_intr/dma_intr.c，板内简单 DMA 回环 |
| 11 / 109 | `11_ad9708_dma` | dma_da.c、wave.c，外接 DAC |
| 12–14 / 125、140、150 | `12_ad9280_dma_hdmi`、`13_ad9238_dma_hdmi`、`14_ad7606_dma_hdmi` | adc_dma_ctrl.c，外接 ADC 和显示设备 |
| 15 / 161 | `15_ad9280_sg_dma_hdmi`、`15_ad9238_sg_dma_hdmi`、`15_ad7606_sg_dma_hdmi`、`15_ad9708_sg_dma` | 参照 SG 原理，对照实际 ADC 或 DAC 变体 |
| 16 / 169 | `16_ad9767_sg_dma` | SG 波形输出，需 DAC |
| 17–19 / 181、192、201 | `17_ov5640_single`、`18_ov5640_dual`、`19_an5642_lwip_double` | 摄像头、VDMA、双路网络，查 display_demo.c |
| 20 / 220 | `20_sd_hdmi_out` | bmp_read，需 SD 和显示器 |
| 21–23 / 227、234、250 | `21_ov5640_sd`、`22_an5641_mipi_hdmi`、`23_audio_i2s_stream` | 摄像存图、MIPI 或 I²S 模块，可单独研究 BMP 和 DMA |
| 24–25 / 267、274 | `24_lcd7_touch` | LCD、触摸、GUI 需要屏幕模块 |
| 26–28 / 284、295、300 | `25_ad9280_lwip`、`26_ad9238_lwip`、`27_ad7606_lwip` | repo 采样 IP、ad_lwip/src/main.c、lwip_app.c。原工程需 ADC，可分开复用 DMA 与网络 |
| 29 / 307 | `28_remote_update` | lwip_tcp_update、lwip_udp_update，涉及 QSPI 擦写 |

### S3 HLS V1.03 · `course_s3_hls`

系统集成看 `vivado`，算法看 `hls/<核名>`。目录序号对应章节。无摄像头时先做 C 仿真，检查测试输入是否依赖外部文件。集成工程 05–11 依赖摄像头路径。

| 页 | Vivado 示例 | HLS 入口或用途 |
|---|---|---|
| 13、31、34 | `01_led_control`、`02_led_register`、`03_average_float` | led_control、led_register、average_float，优先用 average_float/test.cpp |
| 38、43 | `04_colorbar`、`05_video_show` | colorbar、stream2mem、mem2stream，先用内部彩条 |
| 46、49、51 | `06_video_on_video`、`07_video_osd`、`08_contrast_adj` | overlaystream、overlayosd、contrastadj |
| 54、57、62 | `09_auto_focus`、`10_edge_detector`、`11_dual_corner` | sobel_focus、edge_detector、detectCorner |
| 65 | `12_fft_demo` | getfft/getfft.cpp、test.cpp，SDK 用合成信号，显示需 HDMI |

### S4 Linux V1.06 · `course_s4_linux`

配合 PetaLinux 2017.4。硬件工程在 `vivado.zip`，按任务查看 `app`、`petalinux`、`sd_boot` 下对应板型。不要混用不同设计的 BOOT.BIN 与 image.ub。

- 第 1–4 章 p.8/37/49/58 对应 `01_use_qt`、`02_opencv_usb_camera`、`03_opencv_an5642`、`04_lcd_touch`，分别涉及显示、USB 摄像头、双目、触摸屏。
- 第 5 章 p.65 用 `05_sg_dma_test` 做板内 DMA 回环。参考 `sd_boot/ax7z020` 和 `petalinux/ax7z020`，检查内核日志中五次传输的错误计数。
- 第 6–7 章 p.68/75 的 `06_an9238_wave`、`07_an706_wave` 需 ADC 模块。第 8 章 p.80 查 `08_startup/startup/startup.bb` 的开机启动配方。第 9 章 p.84 为命令速查。
