# ISP 算法说明

以下总结依据项目技术文档及公开保留的 RTL 模块。算法参数、边界处理和流水延迟请以对应 RTL 为准。

| 模块 | 作用 | 实现要点 |
|---|---|---|
| Demosaic | Bayer RAW 转 RGB | 依据 GBRG 排列和邻域像素恢复缺失颜色分量；使用矩阵/移位寄存器构造窗口 |
| Improved perfect-reflector WB | 自动白平衡 | 在 YCbCr 空间按亮度与色度阈值筛选类白点，累计 RGB 均值并计算通道增益 |
| Gaussian filter | 平滑降噪 | 3×3 核 [1 2 1; 2 4 2; 1 2 1]，加权累加后归一化 |
| Median filter | 去除脉冲噪声 | 对 3×3 邻域进行中值选择 |
| Sobel | 边缘检测 | 计算水平/垂直梯度并按阈值输出边缘 |
| Laplace | 边缘增强 | 对 RGB 通道进行 3×3 Laplace 卷积以突出边缘 |
| Gamma | 亮度调节 | 根据帧亮度统计和用户期望亮度求取 Gamma 参数，再对 RGB 通道校正 |
| Saturation | 饱和度调节 | 根据 RGB 最大通道及用户参数调整另外两个通道 |
| LUT filters | 风格滤镜 | 通过查找表提供中国红、黑金、复古、青夜等效果 |
| Split-screen | 算法效果对比 | 将两路处理结果缩放/缓存后在 HDMI 画面左右分屏显示 |

## 关键 RTL

- demosaic.v, matrix_rgb.v, matrix.v
- wb_reflector.v, RGB2YCbCr.v, YCbCr2RGB.v
- gauss_fliter.v, median_fliter.v, sobel.v, laplace.v
- auto_gamma.v、SA.v 等位于 import/LCD_ST7196/ 的算法模块
- ISP_subsystem.v 负责组织主要 ISP 处理通路
