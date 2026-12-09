#include "lcd.h"
#include "lcdfont.h"
_lcd_dev lcddev;



void delay_ms(uint32_t time_ms){
     uint32_t i,j;
        for(i=0;i<time_ms;i++)
                for(j=0;j<50000;j++);
}

void delay_us(int time_us)  // /* X1us */
{
        uint16_t i,j;
        for(i=0;i<time_us;i++)
                for(j=0;j<50;j++);
}

void LCD_WR_REG(uint16_t cmd)
{ 
  LCD ->rs= 0;	
  LCD ->wr= 0;
  LCD ->D=  cmd;
  LCD ->wr= 1;
}

void LCD_WR_data(uint16_t data)
{
  LCD ->rs= 1;	
  LCD ->wr= 0;
  LCD ->D=  data;
  LCD ->wr= 1;
}

void LCD_WR_DATA(uint16_t data)
{
  LCD ->rs= 1;
  LCD ->wr= 0;
  LCD ->D=  (data>>8);
  LCD ->wr= 1;	
  LCD ->wr= 0;
  LCD ->D=  data;
  LCD ->wr= 1;		
}

uint16_t LCD_RD_DATA(void)
{
	volatile uint16_t data,data0;
	LCD ->rs= 1;
   	LCD ->rd= 0;
	data=LCD-> D;
           LCD ->rd= 1;
           LCD ->rd= 0;
	data0=LCD-> D;
           LCD ->rd= 1;
           data&=0xff;
	data=data0|data<<8;
	return data;
		 
}
void lcd_init(void)	
{           
	

	delay_ms(100); 
  //************* Start Initial Sequence **********//
	LCD_WR_REG(0x11); //Sleep out 
	delay_ms(120);    //Delay 120ms 
	//************* Start Initial Sequence **********// 
	LCD_WR_REG(0Xf0);
	LCD_WR_data(0xc3);
	LCD_WR_REG(0Xf0);
	LCD_WR_data(0x96);
	LCD_WR_REG(0x36);    // Memory Access Control 
	LCD_WR_data(0x08|DFT_SCAN_DIR); 
	
	LCD_WR_REG(0x3A);
	LCD_WR_data(0x05);
	
	LCD_WR_REG(0Xe8);
	LCD_WR_data(0x40);
	LCD_WR_data(0x82);
	LCD_WR_data(0x07);
	LCD_WR_data(0x18);
	LCD_WR_data(0x27);
	LCD_WR_data(0x0a);
	LCD_WR_data(0xb6);
	LCD_WR_data(0x33);
	
	LCD_WR_REG(0Xc5);
	LCD_WR_data(0x27);
	
	LCD_WR_REG(0Xc2);
	LCD_WR_data(0xa7);
	
	LCD_WR_REG(0Xe0);
	LCD_WR_data(0xf0);
	LCD_WR_data(0x01);
	LCD_WR_data(0x06);
	LCD_WR_data(0x0f);
	LCD_WR_data(0x12);
	LCD_WR_data(0x1d);
	LCD_WR_data(0x36);
	LCD_WR_data(0x54);
	LCD_WR_data(0x44);
	LCD_WR_data(0x0c);
	LCD_WR_data(0x18);
	LCD_WR_data(0x16);
	LCD_WR_data(0x13);
	LCD_WR_data(0x15);
	
	LCD_WR_REG(0Xe1);
	LCD_WR_data(0xf0);
	LCD_WR_data(0x01);
	LCD_WR_data(0x05);
	LCD_WR_data(0x0a);
	LCD_WR_data(0x0b);
	LCD_WR_data(0x07);
	LCD_WR_data(0x32);
	LCD_WR_data(0x44);
	LCD_WR_data(0x44);
	LCD_WR_data(0x0c);
	LCD_WR_data(0x18);
	LCD_WR_data(0x17);
	LCD_WR_data(0x13);
	LCD_WR_data(0x16);
	
	LCD_WR_REG(0Xf0);
	LCD_WR_data(0x3c);
	
	LCD_WR_REG(0Xf0);
	LCD_WR_data(0x69);
	
	LCD_WR_REG(0X29);	 
		

}

void lcd_set_color(uint16_t x1,uint16_t x2,uint16_t y1,uint16_t y2,uint16_t color)
{
LCD_WR_REG(0x2a);//列地址设置
LCD_WR_data(x1>>8);
LCD_WR_data(x1&0xff);
LCD_WR_data(x2>>8);
LCD_WR_data(x2&0xff);
LCD_WR_REG(0x2b);//行地址设置
LCD_WR_data(y1>>8);
LCD_WR_data(y1&0xff);
LCD_WR_data(y2>>8);
LCD_WR_data(y2&0xff);
LCD_WR_REG(0x2c); //y	
int i_x,i_y;
	for(i_x=0;i_x<x2-x1;i_x++){
	for(i_y=0;i_y<y2-y1;i_y++){
	LCD_WR_DATA(color);
	}
	}	
}

void dis_ascii_12(uint16_t x,uint16_t y,uint16_t fc,uint16_t bc,uint16_t index)
{

uint8_t temp,sizex,t,m=0;
	uint16_t i,TypefaceNum;//一个字符所占字节大小
	uint16_t x0=x;
	
	TypefaceNum=12;
	LCD_Address_Set(x,y,x+6-1,y+12-1);  //设置光标位置 
	for(i=0;i<TypefaceNum;i++)
	{ 
		temp=ascii_1206[index][i];		       //调用6x12字体
		
		for(t=0;t<8;t++)
		{
	if(temp&(0x01<<t))LCD_WR_DATA(fc);
				else LCD_WR_DATA(bc);
				m++;
				if(m%6==0)
				{
					m=0;
					break;
				}
			}
				

}
	}

void dis_ascii_16(uint16_t x,uint16_t y,uint16_t fc,uint16_t bc,uint16_t index)
{

uint8_t temp,sizex,t,m=0;
	uint16_t i,TypefaceNum;//一个字符所占字节大小
	uint16_t x0=x;
	
	TypefaceNum=16;
	LCD_Address_Set(x,y,x+8-1,y+16-1);  //设置光标位置 
	for(i=0;i<TypefaceNum;i++)
	{ 
		temp=ascii_1608[index][i];		       //调用6x12字体
		
		for(t=0;t<8;t++)
		{
	if(temp&(0x01<<t))LCD_WR_DATA(fc);
				else LCD_WR_DATA(bc);
				m++;
				if(m%8==0)
				{
					m=0;
					break;
				}
			}
				

}
	}
void dis_ascii_24(uint16_t x,uint16_t y,uint16_t fc,uint16_t bc,uint16_t index)
{

uint8_t temp,sizex,t,m=0;
	uint16_t i,TypefaceNum;//一个字符所占字节大小
	uint16_t x0=x;
	
	TypefaceNum=48;
	LCD_Address_Set(x,y,x+12-1,y+24-1);  //设置光标位置 
	for(i=0;i<TypefaceNum;i++)
	{ 
		temp=ascii_2412[index][i];		       //调用6x12字体
		
		for(t=0;t<8;t++)
		{
	if(temp&(0x01<<t))LCD_WR_DATA(fc);
				else LCD_WR_DATA(bc);
				m++;
				if(m%12==0)
				{
					m=0;
					break;
				}
			}
				

}
	}	
	
void dis_ascii_32(uint16_t x,uint16_t y,uint16_t fc,uint16_t bc,uint16_t index)
{

uint8_t temp,sizex,t,m=0;
	uint16_t i,TypefaceNum;//一个字符所占字节大小
	uint16_t x0=x;
	
	TypefaceNum=64;
	LCD_Address_Set(x,y,x+16-1,y+32-1);  //设置光标位置 
	for(i=0;i<TypefaceNum;i++)
	{ 
		temp=ascii_3216[index][i];		       //调用6x12字体
		
		for(t=0;t<8;t++)
		{
	if(temp&(0x01<<t))LCD_WR_DATA(fc);
				else LCD_WR_DATA(bc);
				m++;
				if(m%16==0)
				{
					m=0;
					break;
				}
			}
				

}
	}
	
	
void dis_list16(uint16_t x,uint16_t y,uint16_t fc,uint16_t bc,uint16_t index)
{
           uint8_t temp,sizex,t,m=0;
	uint16_t i,TypefaceNum;//一个字符所占字节大小
	uint16_t x0=x;
	TypefaceNum=32;
	LCD_Address_Set(x,y,x+16-1,y+16-1);  //设置光标位置 
	for(i=0;i<TypefaceNum;i++)
	{       
		temp=LIST16[index][i];		       //调用16x16字体
	
		for(t=0;t<8;t++)
		{
	if(temp&(0x01<<t))LCD_WR_DATA(fc);
				else LCD_WR_DATA(bc);
				m++;
				if(m%16==0)
				{
					m=0;
					break;
				}
			}
				

}

}


void dis_list24(uint16_t x,uint16_t y,uint16_t fc,uint16_t bc,uint16_t index)
{
           uint8_t temp,sizex,t,m=0;
	uint16_t i,TypefaceNum;//一个字符所占字节大小
	uint16_t x0=x;
	TypefaceNum=72;
	LCD_Address_Set(x,y,x+24-1,y+24-1);  //设置光标位置 
	for(i=0;i<TypefaceNum;i++)
	{          
		int nn=i/24;
		temp=LIST24[index+nn][i-nn*24];
		for(t=0;t<8;t++)
		{
	if(temp&(0x01<<t))LCD_WR_DATA(fc);
				else LCD_WR_DATA(bc);
				m++;
				if(m%24==0)
				{
					m=0;
					break;
				}
			}
				

}

}

void dis_list32(uint16_t x,uint16_t y,uint16_t fc,uint16_t bc,uint16_t index)
{
           uint8_t temp,sizex,t,m=0;
	uint16_t i,TypefaceNum;//一个字符所占字节大小
	uint16_t x0=x;
	TypefaceNum=128;
	LCD_Address_Set(x,y,x+32-1,y+32-1);  //设置光标位置 
	for(i=0;i<TypefaceNum;i++)
	{          
		int nn=i/32;
		temp=LIST32[index+nn][i-nn*32];
		for(t=0;t<8;t++)
		{
	if(temp&(0x01<<t))LCD_WR_DATA(fc);
				else LCD_WR_DATA(bc);
				m++;
				if(m%32==0)
				{
					m=0;
					break;
				}
			}
				

}

}


void dis_ShowChar(uint16_t x,uint16_t y,uint16_t num,uint16_t fc,uint16_t bc,uint8_t sizey,uint8_t mode)
{
	uint8_t temp,sizex,t,m=0;
	uint16_t i,TypefaceNum;//一个字符所占字节大小
	uint16_t x0=x;
	sizex=sizey/2;
	TypefaceNum=(sizex/8+((sizex%8)?1:0))*sizey;
	num=num-' ';    //得到偏移后的值
	LCD_Address_Set(x,y,x+sizex-1,y+sizey-1);  //设置光标位置 
	for(i=0;i<TypefaceNum;i++)
	{ 
		if(sizey==12)temp=ascii_1206[num][i];		       //调用6x12字体
		else if(sizey==16)temp=ascii_1608[num][i];		 //调用8x16字体
		else if(sizey==24)temp=ascii_2412[num][i];		 //调用12x24字体
		else if(sizey==32)temp=ascii_3216[num][i];		 //调用16x32字体
		else return;
		for(t=0;t<8;t++)
		{
			if(!mode)//非叠加模式
			{
				if(temp&(0x01<<t))LCD_WR_DATA(fc);
				else LCD_WR_DATA(bc);
				m++;
				if(m%sizex==0)
				{
					m=0;
					break;
				}
			}
			else//叠加模式
			{
				if(temp&(0x01<<t))LCD_DrawPoint(x,y,fc);//画一个点
				x++;
				if((x-x0)==sizex)
				{
					x=x0;
					y++;
					break;
				}
			}
		}
	}   	 	  
}
	
	
/******************************************************************************
      函数说明：设置起始和结束地址
      入口数据：x1,x2 设置列的起始和结束地址
                y1,y2 设置行的起始和结束地址
      返回值：  无
******************************************************************************/
void LCD_Address_Set(uint16_t x1,uint16_t y1,uint16_t x2,uint16_t y2)
{
		LCD_WR_REG(0x2a);//列地址设置
		LCD_WR_data(x1>>8);
		LCD_WR_data(x1&0xff);
		LCD_WR_data(x2>>8);
		LCD_WR_data(x2&0xff);
		LCD_WR_REG(0x2b);//行地址设置
		LCD_WR_data(y1>>8);
		LCD_WR_data(y1&0xff);
		LCD_WR_data(y2>>8);
		LCD_WR_data(y2&0xff);
		LCD_WR_REG(0x2c);//储存器写
}

/******************************************************************************
      函数说明：设置光标位置
      入口数据：x,y 光标位置
      返回值：  无
******************************************************************************/
void LCD_SetCursor(uint16_t x,uint16_t y)
{
	LCD_WR_REG(0x2a);//列地址设置
	LCD_WR_data(x>>8);
	LCD_WR_data(x&0xff);
	LCD_WR_REG(0x2b);//行地址设置
	LCD_WR_data(y>>8);
	LCD_WR_data(y&0xff);
}

void LCD_DisplayOn(void)
{
	LCD_WR_REG(0X29);	//开启显示
}	

void LCD_DisplayOff(void)
{
	LCD_WR_REG(0X28);	//关闭显示
}  

//读取个某点的颜色值	 
//x,y:坐标
//返回值:此点的颜色

uint16_t LCD_ReadPoint(uint16_t x,uint16_t y)
{
 	uint16_t r=0,g=0,b=0;
	LCD_SetCursor(x,y);
	LCD_WR_REG(0X2E);
	r=LCD_RD_DATA();								//dummy Read
	r=LCD_RD_DATA();  		  				//实际坐标颜色
	b=LCD_RD_DATA(); 
	g=r&0XFF;
	g<<=8;
	return (((r>>11)<<11)|((g>>10)<<5)|(b>>11));
}


void LCD_Clear(uint16_t color)
{          
	uint16_t i,j; 
	LCD_Address_Set(0,0,lcddev.width-1,lcddev.height-1);//设置显示范围
	for(i=0;i<lcddev.width;i++)
	{													   	 	
		for(j=0;j<lcddev.height;j++)
		{
			LCD_WR_DATA(color);
		}
	} 					  	    
}

/******************************************************************************
      函数说明：在指定区域填充颜色
      入口数据：xsta,ysta   起始坐标
                xend,yend   终止坐标
								color       要填充的颜色
      返回值：  无
******************************************************************************/
void LCD_Fill(uint16_t xsta,uint16_t ysta,uint16_t xend,uint16_t yend,uint16_t color)
{          
	uint16_t i,j; 
	LCD_Address_Set(xsta,ysta,xend-1,yend-1);
	for(i=ysta;i<yend;i++)
	{													   	 	
		for(j=xsta;j<xend;j++)
		{
			LCD_WR_DATA(color);
		}
	} 					  	    
}
/******************************************************************************
      函数说明：在指定位置画点
      入口数据：x,y 画点坐标
                color 点的颜色
      返回值：  无
******************************************************************************/
void LCD_DrawPoint(uint16_t x,uint16_t y,uint16_t color)
{
	LCD_Address_Set(x,y,x,y);//设置光标位置 
	LCD_WR_DATA(color);
} 
/******************************************************************************
      函数说明：画线
      入口数据：x1,y1   起始坐标
                x2,y2   终止坐标
                color   线的颜色
      返回值：  无
******************************************************************************/
void LCD_DrawLine(uint16_t x1,uint16_t y1,uint16_t x2,uint16_t y2,uint16_t color)
{
	uint16_t t; 
	int xerr=0,yerr=0,delta_x,delta_y,distance;
	int incx,incy,uRow,uCol;
	delta_x=x2-x1; //计算坐标增量 
	delta_y=y2-y1;
	uRow=x1;//画线起点坐标
	uCol=y1;
	if(delta_x>0)incx=1; //设置单步方向 
	else if (delta_x==0)incx=0;//垂直线 
	else {incx=-1;delta_x=-delta_x;}
	if(delta_y>0)incy=1;
	else if (delta_y==0)incy=0;//水平线 
	else {incy=-1;delta_y=-delta_y;}
	if(delta_x>delta_y)distance=delta_x; //选取基本增量坐标轴 
	else distance=delta_y;
	for(t=0;t<distance+1;t++)
	{
		LCD_DrawPoint(uRow,uCol,color);//画点
		xerr+=delta_x;
		yerr+=delta_y;
		if(xerr>distance)
		{
			xerr-=distance;
			uRow+=incx;
		}
		if(yerr>distance)
		{
			yerr-=distance;
			uCol+=incy;
		}
	}
}

/******************************************************************************
      函数说明：画矩形
      入口数据：x1,y1   起始坐标
                x2,y2   终止坐标
                color   矩形的颜色
      返回值：  无
******************************************************************************/

void LCD_DrawRectangle(uint16_t x1, uint16_t y1, uint16_t x2, uint16_t y2,uint16_t color)
{
	LCD_DrawLine(x1,y1,x2,y1,color);
	LCD_DrawLine(x1,y1,x1,y2,color);
	LCD_DrawLine(x1,y2,x2,y2,color);
	LCD_DrawLine(x2,y1,x2,y2,color);
}

/******************************************************************************
      函数说明：画圆
      入口数据：x0,y0   圆心坐标
                r       半径
                color   圆的颜色
      返回值：  无
******************************************************************************/

void Draw_Circle(uint16_t x0,uint16_t y0,uint8_t r,uint16_t color)
{
	int a,b;
	a=0;b=r;	  
	while(a<=b)
	{
		LCD_DrawPoint(x0-b,y0-a,color);             //3           
		LCD_DrawPoint(x0+b,y0-a,color);             //0           
		LCD_DrawPoint(x0-a,y0+b,color);             //1                
		LCD_DrawPoint(x0-a,y0-b,color);             //2             
		LCD_DrawPoint(x0+b,y0+a,color);             //4               
		LCD_DrawPoint(x0+a,y0-b,color);             //5
		LCD_DrawPoint(x0+a,y0+b,color);             //6 
		LCD_DrawPoint(x0-b,y0+a,color);             //7
		a++;
		if((a*a+b*b)>(r*r))//判断要画的点是否过远
		{
			b--;
		}
	}
}








/******************************************************************************
      函数说明：显示数字
      入口数据：m底数，n指数
      返回值：  无
******************************************************************************/
uint32_t mypow(uint8_t m,uint8_t n)
{
	uint32_t result=1;	 
	while(n--)result*=m;
	return result;
}


 



/******************************************************************************
      函数说明：显示图片
      入口数据：x,y起点坐标
                length 图片长度
                width  图片宽度
                pic[]  图片数组    
      返回值：  无
******************************************************************************/
void LCD_ShowPicture(uint16_t x,uint16_t y,uint16_t length,uint16_t width,const uint8_t pic[])
{
	uint8_t picH,picL;
	uint16_t i,j;
	uint32_t k=0;
	LCD_Address_Set(x,y,x+length-1,y+width-1);
	for(i=0;i<length;i++)
	{
		for(j=0;j<width;j++)
		{
			picH=pic[k*2];
			picL=pic[k*2+1];
			LCD_WR_DATA(picH<<8|picL);
			k++;
		}
	}			
}


void Set_Dir(uint8_t dir)
{
	if((dir>>4)%4)
	{
		lcddev.width=320;
		lcddev.height=240;
	}else
	{
		lcddev.width=240;
		lcddev.height=320;
	}
}







