# 编译与复现

## FPGA 工程

- FPGA 器件：Anlogic EG4S20BG256
- 原工程工具版本：Anlogic TD 5.6.71036
- 整理后的工程清单：hardware/rtl/CICC1557_FPGA_ISP.al
- 顶层模块：test_new_read

### 重要依赖

此仓库没有再分发以下受限/第三方 IP，因此不能直接完成综合：

1. **ARM Cortex-M0 DesignStart**：顶层实例化 cortexm0ds_logic。原文件带 ARM confidential/proprietary 声明；请从你有权使用的 ARM/SoC 交付包获取。
2. **安路 FPGA IP**：BRAM、FIFO、PLL、DSP、SDRAM PHY 等由 Anlogic IP Generator 生成。请在合法安装的 TD 环境中按原参数重新生成，并将生成文件加入工程。
3. **正点原子 SDRAM 命令模块**：原工程的 SDRAM 控制器文件组中，sdram_cmd.v 带有正点原子版权及保留权利声明；由于相关文件相互依赖且其他文件的来源/授权尚未完全核实，本仓库整体不包含。请从有权使用的原始资料获取，或自行实现替代模块并验证时序。
4. **HDMI TMDS 发送 IP**：原工程使用安路加密的 DVI/TMDS 发送模块，本仓库不包含。请使用目标器件对应的合法 IP/官方示例替代。

完成依赖恢复后，检查 .al 工程源文件列表和约束，确认目标器件、时钟、IO 电平与实际开发板一致，再进行综合、布局布线和上板验证。

## Cortex-M0 固件

- IDE：Keil MDK / µVision
- 工程：software/keil/code.uvprojx
- 目标：CMSDK Cortex-M0
- FatFs：software/keil/fatfs/

打开 Keil 工程后，确认已安装工程要求的 CMSDK/Keil Device Pack。工程内 FatFs 路径已改为相对路径；若本机 Pack 版本不同，请检查启动文件、设备配置和链接脚本。Keil 构建生成 code.hex 后，将该文件复制到 hardware/rtl/ 目录；Block_RAM.v 使用相对路径 code.hex 初始化片上程序 RAM。

## 复现注意事项

- 仓库中的工程清单已移除受限 IP 文件引用；顶层仍会实例化这些外部模块，需按上文恢复依赖。
- 本次整理没有运行 Anlogic 综合、布局布线或 Keil 编译。
- 原项目文档中的 SD 卡速度、显示效果及板级表现属于 2024 年项目记录，不代表本仓库当前已重新验证。
