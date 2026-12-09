#ifndef __LCD_H
#define __LCD_H

#include <stdint.h>




#define DFT_SCAN_DIR  U2D_L2R
//扫描方向定义
#define L2R_U2D  0x00 //从左到右,从上到下（正向）
#define L2R_D2U  0x80 //从左到右,从下到上
#define R2L_U2D  0x40 //从右到左,从上到下
#define R2L_D2U  0xc0 //从右到左,从下到上（旋转180度）

#define U2D_L2R  0x20 //从上到下,从左到右
#define U2D_R2L  0x60 //从上到下,从右到左（旋转90度）
#define D2U_L2R  0xa0 //从下到上,从左到右（旋转270度）
#define D2U_R2L  0xe0 //从下到上,从右到左


//画笔颜色
#define WHITE         	 0xFFFF
#define BLACK         	 0x0000	  
#define BLUE         	 0x001F  
#define BRED             0XF81F
#define GRED 			 0XFFE0
#define GBLUE			 0X07FF
#define RED           	 0xF800
#define MAGENTA       	 0xF81F
#define GREEN         	 0x07E0
#define CYAN          	 0x7FFF
#define YELLOW        	 0xFFE0
#define BROWN 			 0XBC40 //棕色
#define BRRED 			 0XFC07 //棕红色
#define GRAY  			 0X8430 //灰色
//GUI颜色

#define DARKBLUE      	 0X01CF	//深蓝色
#define LIGHTBLUE      	 0X7D7C	//浅蓝色  
#define GRAYBLUE       	 0X5458 //灰蓝色
//以上三色为PANEL的颜色 
 
#define LIGHTGREEN     	 0X841F //浅绿色
//#define LIGHTGRAY        0XEF5B //浅灰色(PANNEL)
#define LGRAY 			 0XC618 //浅灰色(PANNEL),窗体背景色

#define LGRAYBLUE        0XA651 //浅灰蓝色(中间层颜色)
#define LBBLUE           0X2B12 //浅棕蓝色(选择条目的反色)

typedef struct  
{										    
	uint16_t width;			//LCD 宽度
	uint16_t height;			//LCD 高度
	uint16_t id;				  //LCD ID
}_lcd_dev; 	  
extern _lcd_dev lcddev;	//管理LCD重要参数

//////////////////////////////////////////////////////////////////////////////////	 


typedef struct{
    volatile uint32_t wr;                      //00
    volatile uint32_t rd;                      //04
    volatile uint32_t rs;                      //08
    volatile uint32_t D;                       //12
    volatile uint32_t scl;                     //16
    volatile uint32_t osda;                    //20
    volatile uint32_t osda_en;                //24
    volatile uint32_t initial_done;            //28
    volatile uint32_t	counter_reset;             //32       
    volatile uint32_t counter_s;               //36
    volatile uint32_t oint;                    //40
    volatile uint32_t oint_en;	              //44
    volatile uint32_t res;                     //48
    volatile uint32_t isda;                  //52
    volatile uint32_t counter;               //56
 }LCD_type;

#define LCD_BASE 0x40000300
#define LCD ((LCD_type *)LCD_BASE)

void delay_ms(uint32_t time_ms);
void delay_us(int time_us);  // /* X1us */
void LCD_WR_REG(uint16_t cmd);
void LCD_WR_DATA(uint16_t data);
uint16_t LCD_RD_DATA(void);

void lcd_init(void);
void lcd_set_color(uint16_t x1,uint16_t x2,uint16_t y1,uint16_t y2,uint16_t color);
void dis_ascii_12(uint16_t x,uint16_t y,uint16_t fc,uint16_t bc,uint16_t index);
void dis_ascii_16(uint16_t x,uint16_t y,uint16_t fc,uint16_t bc,uint16_t index);
void dis_ascii_24(uint16_t x,uint16_t y,uint16_t fc,uint16_t bc,uint16_t index);
void dis_ascii_32(uint16_t x,uint16_t y,uint16_t fc,uint16_t bc,uint16_t index);

void dis_list16(uint16_t x,uint16_t y,uint16_t fc,uint16_t bc,uint16_t index);
void dis_list24(uint16_t x,uint16_t y,uint16_t fc,uint16_t bc,uint16_t index);
void dis_list32(uint16_t x,uint16_t y,uint16_t fc,uint16_t bc,uint16_t index);
void dis_list48(uint16_t x,uint16_t y,uint16_t fc,uint16_t bc,uint16_t index);	
void LCD_Address_Set(uint16_t x1,uint16_t y1,uint16_t x2,uint16_t y2);
void LCD_SetCursor(uint16_t x,uint16_t y);
void LCD_DisplayOn(void);
void LCD_DisplayOff(void);
uint16_t LCD_ReadPoint(uint16_t x,uint16_t y);
void LCD_Clear(uint16_t color);
void LCD_Fill(uint16_t xsta,uint16_t ysta,uint16_t xend,uint16_t yend,uint16_t color);	
void LCD_DrawPoint(uint16_t x,uint16_t y,uint16_t color);
void LCD_DrawLine(uint16_t x1,uint16_t y1,uint16_t x2,uint16_t y2,uint16_t color);
void LCD_DrawRectangle(uint16_t x1, uint16_t y1, uint16_t x2, uint16_t y2,uint16_t color);
void Draw_Circle(uint16_t x0,uint16_t y0,uint8_t r,uint16_t color);
void LCD_ShowChinese12x12(uint16_t x,uint16_t y,uint8_t *s,uint16_t fc,uint16_t bc,uint8_t sizey,uint8_t mode);
void LCD_ShowChinese16x16(uint16_t x,uint16_t y,uint8_t *s,uint16_t fc,uint16_t bc,uint8_t sizey,uint8_t mode);
void LCD_ShowChinese24x24(uint16_t x,uint16_t y,uint8_t *s,uint16_t fc,uint16_t bc,uint8_t sizey,uint8_t mode);
void LCD_ShowChinese32x32(uint16_t x,uint16_t y,uint8_t *s,uint16_t fc,uint16_t bc,uint8_t sizey,uint8_t mode);
void LCD_ShowChar(uint16_t x,uint16_t y,uint16_t num,uint16_t fc,uint16_t bc,uint8_t sizey,uint8_t mode);
void LCD_ShowString(uint16_t x,uint16_t y,const uint8_t *p,uint16_t fc,uint16_t bc,uint8_t sizey,uint8_t mode);
uint32_t mypow(uint8_t m,uint8_t n);
void LCD_ShowIntNum(uint16_t x,uint16_t y,uint16_t num,uint8_t len,uint16_t fc,uint16_t bc,uint8_t sizey);
void LCD_ShowFloatNum1(uint16_t x,uint16_t y,float num,uint8_t len,uint16_t fc,uint16_t bc,uint8_t sizey);
void LCD_ShowPicture(uint16_t x,uint16_t y,uint16_t length,uint16_t width,const uint8_t pic[]);
void Set_Dir(uint8_t dir);
#endif
	
