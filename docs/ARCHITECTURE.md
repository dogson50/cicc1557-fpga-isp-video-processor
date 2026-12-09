# 系统架构

## 1. SoC 控制平面

系统以 ARM Cortex-M0 为软件控制核心，使用 AHB-Lite 互连连接片上 RAM 和外设寄存器。固件负责启动初始化、FatFs 文件系统操作、视频文件选择、ISP 参数更新和用户交互。

主要外设/控制模块包括：

- SD 卡控制器及 FIFO 数据通路
- ISP 控制寄存器与 ISP 子系统
- LCD 接口及 GT911 触摸 I²C
- 矩阵键盘和 NEC 红外接收
- LED、数码管及 UART 调试接口

## 2. 视频数据平面

~~~mermaid
flowchart TD
    A["SD Card / RAW Bayer File"] --> B["SDIO Sector Reader"]
    C["Cortex-M0 + FatFs"] -->|"file/sector control"| B
    B --> D["FIFO Buffer"]
    D --> E["Bayer Window / Matrix Generator"]
    E --> F["Demosaic"]
    F --> G["Improved Perfect-Reflector White Balance"]
    G --> H["Gamma / Brightness"]
    H --> I["Saturation / Filter / LUT"]
    I --> J["RGB565 Conversion"]
    J --> K["SDRAM + FIFO Frame Buffer"]
    K --> L["HDMI Timing / Output"]
~~~

CPU 主要负责控制与元数据处理；图像像素流由 FPGA 硬件模块流水处理。SDIO 读取通路使用 FIFO 和状态/有效信号组织数据，目标是避免每个像素字节都经 Cortex-M0 软件循环搬运。

## 3. ISP 处理链

- **输入：** SD 卡中的 Bayer RAW 图像/视频数据。
- **窗口生成：** 移位寄存器与矩阵化模块构造邻域窗口。
- **解马赛克：** 根据 Bayer CFA 排列恢复 RGB 通道。
- **白平衡：** 使用基于 YCbCr 约束的改进完美反射方法估计增益。
- **增强：** Gamma 亮度、饱和度、滤波、边缘检测/增强及 LUT 滤镜。
- **显示：** 通过 SDRAM/FIFO 缓存与 HDMI 输出；分屏模式用于比较不同处理效果。

## 4. 帧缓存

SDRAM 控制器外围使用异步 FIFO 连接不同数据时钟域。视频数据通过 SDRAM 与 FIFO 缓存，跨时钟域读写由相应控制逻辑协调。详细时序和参数应以原始 RTL 与目标板配置为准。
