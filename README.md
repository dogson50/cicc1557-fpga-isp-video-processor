# 光影织梦者：基于 Cortex-M0 的 FPGA 视频处理器

**English:** *Light & Shadow Weaver — A Cortex-M0-based FPGA Video Processor*

![Project poster](docs/assets/poster.webp)

| 项目 | 信息 |
|---|---|
| 赛事 | 第八届全国大学生集成电路创新创业大赛 · ARM 安谋科技杯 |
| 作品 | 光影织梦者——基于 Cortex-M0 的 FPGA 视频处理器 |
| 队伍编号 | CICC1557 |
| 团队名称 | 微店鼠鼠勇闯天涯 |
| 获奖 | 全国三等奖 |
| 项目年份 | 2024 |
| FPGA 器件 | Anlogic EG4S20BG256 |

## 项目简介

本项目实现了一套以 **ARM Cortex-M0** 为控制核心、以 FPGA ISP 流水线为图像处理核心的视频处理系统。系统将处理器软件控制、SD 卡文件系统、定制 SDIO 读卡逻辑、图像信号处理、SDRAM 帧缓存和 HDMI 显示结合起来，并提供触摸屏、矩阵键盘及红外遥控交互。

项目重点不是单一图像算法，而是把文件管理、数据搬运、实时像素流处理、帧缓存和人机交互整合成一个可演示的异构软硬件系统。

## 核心功能

- **Cortex-M0 + AHB-Lite SoC：** 负责系统控制、文件管理、外设访问和 ISP 参数配置。
- **SD 卡与 FatFs：** 通过 FatFs 管理 SD 卡文件；定制 SD 控制器负责扇区读取。
- **类 DMA 数据通路：** CPU 负责发起和配置读取，数据通过 FIFO/控制逻辑送往 ISP 数据通路，减少逐字节经 CPU 搬运。
- **实时 ISP：** 1936×1088 Bayer RAW 输入，经解马赛克与图像增强后裁切为 1920×1080 显示；支持改进完美反射白平衡、高斯/中值滤波、Sobel、Laplace、Gamma 亮度调节、饱和度调节和 LUT 滤镜。
- **SDRAM 帧缓存：** 采用 FIFO 与读写缓冲机制组织视频数据。
- **HDMI 显示：** 输出图像并支持分屏对比。
- **人机交互：** ST7796S LCD、GT911 电容触摸、矩阵键盘和 NEC 红外遥控。

## 历史性能记录

2024 年技术报告记录：在项目板卡上以 SDIO 3.0 / SDR104 模式测试时，SDIO 时钟最高约 80 MHz，实测数据传输速率约 40 MB/s。该数值是原项目报告中的历史测试记录，本次公开整理没有重新上板复测，也不应视为所有 SD 卡/板卡条件下的保证值。

## 系统架构

~~~mermaid
flowchart LR
    SD["SD Card"] --> SDIO["Custom SDIO Controller"]
    CPU["ARM Cortex-M0"] <--> AHB["AHB-Lite Interconnect"]
    CPU --> FAT["FatFs / File Control"]
    FAT --> SDIO
    SDIO --> FIFO["FIFO / DMA-like Data Path"]
    FIFO --> ISP["FPGA ISP Pipeline"]
    ISP --> FB["SDRAM Frame Buffer"]
    FB --> HDMI["HDMI Video Output"]
    AHB --> PERI["Memory-mapped Peripherals"]
    PERI --> UI["LCD / Touch / Keypad / IR"]
    PERI --> ISPCTRL["ISP Control Registers"]
    ISPCTRL --> ISP
~~~

更详细的模块关系和数据流见 [系统架构说明](docs/ARCHITECTURE.md)。

## 仓库结构

~~~text
hardware/
  rtl/                  # 团队 RTL、约束文件及整理后的 TD 工程清单
software/
  keil/                 # Cortex-M0 固件和 Keil 工程
    fatfs/              # FatFs 第三方组件及磁盘接口
docs/
  assets/poster.webp    # 项目海报
  technical-report.docx # 技术文档（已清理 Office 作者元数据）
  defense-slides.pdf    # 答辩材料（已清理 PDF 作者元数据）
  ARCHITECTURE.md
  ALGORITHMS.md
  BUILD.md
  RELEASE_SCOPE.md
THIRD_PARTY_NOTICES.md
LICENSE
~~~

## 编译与复现

当前公开快照是**经过版权筛选的源码归档**，不是开箱即用的完整 bitstream 工程。原工程依赖若干不能直接公开再分发的 ARM/安路/第三方 IP。请先阅读：

- [编译环境和复现步骤](docs/BUILD.md)
- [公开范围与未包含依赖](docs/RELEASE_SCOPE.md)
- [第三方版权说明](THIRD_PARTY_NOTICES.md)

本仓库不包含 .bit、Keil .axf/.hex、综合数据库、布局布线数据库或工具日志。原技术文档和答辩材料记录了当时的设计与板级演示；本次整理没有重新上板复测。

## 设计文档

- [技术文档（DOCX）](docs/technical-report.docx)
- [答辩 PPT（PDF）](docs/defense-slides.pdf)
- [ISP 算法说明](docs/ALGORITHMS.md)
- [系统架构说明](docs/ARCHITECTURE.md)

## License

本仓库根目录的 MIT License **仅适用于 CICC1557 团队拥有版权且有权授权的原创 RTL 与固件代码**。software/keil/fatfs/ 中的 FatFs 组件保留其原始版权和许可条件；技术报告、答辩材料和海报仅作为项目资料归档，其中的第三方商标、标识或素材仍归各自权利人所有。ARM Cortex-M0、安路生成 IP 及其他第三方组件不在本仓库的 MIT 授权范围内。团队成员已确认同意公开项目资料；根目录 MIT License 仅覆盖团队有权授权的原创 RTL 与固件代码。
