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
