#include "lcd.h"
#include "stdint.h"
#include "myi2c.h"

#include "stdint.h"
#include "lcd.h"
#include "myi2c.h"

//控制I2C速度的延时
void CT_Delay(void)
{
	delay_us(2);
} 
//电容触摸芯片IIC接口初始化

void CT_SDA_OUT()
{
LCD->osda_en=1;
}

void CT_SDA_IN()
{
LCD->osda_en=0;
}
//产生IIC起始信号
void CT_IIC_Start(void)
{          
	CT_Delay();
	CT_SDA_OUT();     //sda线输出
	CT_IIC_SDA=1;	  	  
	CT_IIC_SCL=1;
	CT_Delay();
 	CT_IIC_SDA=0;//START:when CLK is high,DATA change form high to low 
	CT_Delay();
	CT_IIC_SCL=0;//钳住I2C总线，准备发送或接收数据 
	CT_Delay();
}	  
//产生IIC停止信号
void CT_IIC_Stop(void)
{ 
	CT_Delay();
	CT_SDA_OUT();//sda线输出
	CT_IIC_SDA=0;
	CT_Delay();
	CT_IIC_SCL=1;
	CT_Delay();
	CT_IIC_SDA=1;//STOP:when CLK is high DATA change form low to high 
	CT_Delay();
}
//等待应答信号到来
//返回值：1，接收应答失败
//        0，接收应答成功
uint8_t CT_IIC_Wait_Ack(void)
{
	uint8_t ucErrTime=0;
	 
	CT_IIC_SDA=1;CT_Delay();	   
	CT_IIC_SCL=1;CT_Delay();
           CT_SDA_IN();      //SDA设置为输入 
           CT_Delay();	
	while(CT_READ_SDA)
	{
		ucErrTime++;
		if(ucErrTime>250)
		{
			CT_IIC_Stop();
			return 1;
		} 
	}
	CT_Delay();
	CT_IIC_SCL=0;//时钟输出0 
           CT_Delay();	
	return 0;  
} 
//产生ACK应答
void CT_IIC_Ack(void)
{
	
	CT_SDA_OUT();
	CT_Delay();
	CT_IIC_SDA=0;
	CT_Delay();
	CT_IIC_SCL=1;
	CT_Delay();
	CT_IIC_SCL=0;
	CT_Delay();
	CT_IIC_SDA=1;
	CT_Delay();
}
//不产生ACK应答		    
void CT_IIC_NAck(void)
{
	
	CT_SDA_OUT();
	CT_Delay();
	CT_IIC_SDA=1;
	CT_Delay();
	CT_IIC_SCL=1;
	CT_Delay();
	CT_IIC_SCL=0;
	CT_Delay();
}					 				     
//IIC发送一个字节
//返回从机有无应答
//1，有应答
//0，无应答			  
void CT_IIC_Send_Byte(uint8_t txd)
{                        
    uint8_t t;   
     CT_SDA_OUT(); 
     CT_Delay();	
    for(t=0;t<8;t++)
    {              
        CT_IIC_SDA=(txd&0x80)>>7;
                      CT_Delay();	    
		CT_IIC_SCL=1;
		CT_Delay();
		CT_IIC_SCL=0;	
	           txd<<=1; 
    }	 
} 	    
//读1个字节，ack=1时，发送ACK，ack=0，发送nACK   
uint8_t CT_IIC_Read_Byte(unsigned char ack)
{
	uint8_t i,receive=0;
 	CT_SDA_IN();//SDA设置为输入
    for(i=0;i<8;i++ )
	{          receive<<=1;
                      CT_IIC_SCL=1; 	    	   
		CT_Delay();
		if(CT_READ_SDA)receive++; 
		CT_IIC_SCL=0;  
	           CT_Delay();
		  
	}	  				 
	if (!ack)CT_IIC_NAck();//发送nACK
	else CT_IIC_Ack(); //发送ACK   
 	return receive;
}



void CT_IIC_Init(void)
{	

          	CT_SDA_OUT();
 	CT_IIC_SDA=1;	  	  
	CT_IIC_SCL=1;	 
}

//=============================================================
//Name:						GT9XX_WriteHandle
//Author:					
//Date:						2017-07-06
//Function:				Handle GT911 write function
//Input:					unsigned int addr
//Output:					void
//option:
//==================================================================
uint8_t GT911_WriteHandle (uint16_t addr)
{
	uint8_t status;

	CT_IIC_Start();
	CT_IIC_Send_Byte(GT911_IIC_WADDR); //写数据指令
	CT_IIC_Wait_Ack();
	CT_IIC_Send_Byte((uint8_t)(addr >> 8)); //写入16位地址
	CT_IIC_Wait_Ack();
	CT_IIC_Send_Byte((uint8_t)addr);
	CT_IIC_Wait_Ack();
	status = SUCCESS;
	return status;	
}

//==================================================================
//Name:						GT9XX_WriteData
//Author:					
//Date:						2017-07-06
//Function:				Write data to GT911
//Input:					unsigned int addr				//address of register
//								unsigned char value			//value should be writed
//Output:					void
//option:
//==================================================================
uint8_t GT911_WriteData (uint16_t addr,uint8_t value)
{
	uint8_t status;
	CT_IIC_Start();

	GT911_WriteHandle(addr);
	CT_IIC_Send_Byte(value);
	CT_IIC_Wait_Ack();
	CT_IIC_Stop();	
	status = SUCCESS;
	return status;
}

//==================================================================
//Name:						GT9XX_ReadData
//Author:					
//Date:						2017-07-06
//Function:				Read data from GT911
//Input:					unsigned int addr				//address of register
//								unsigned char *value		//pointer of data output
//Output:					void
//option:
//==================================================================
uint8_t GT911_ReadData (uint16_t addr, uint8_t cnt, uint8_t *value)
{
	uint8_t status;
	uint8_t i;

	status = ERROR;
	CT_IIC_Start();
	GT911_WriteHandle(addr);
	CT_IIC_Start();
	delay_us(20);
	CT_IIC_Send_Byte(GT911_IIC_RADDR);
	CT_IIC_Wait_Ack();
	for(i = 0 ; i < cnt; i++)
	{
		if (i == (cnt - 1))
		{
			value[i] = CT_IIC_Read_Byte(0);
		}
		else
		{
			value[i] = CT_IIC_Read_Byte(1);
		}
	}					
	CT_IIC_Stop();
	status = SUCCESS;
	return (status);	
}




uint8_t GT911_WR_Reg(uint16_t reg,uint8_t *buf,uint8_t len)
{uint8_t i;
	uint8_t ret=0;
	CT_IIC_Start();
	CT_IIC_Send_Byte(GT911_IIC_WADDR);
           CT_IIC_Wait_Ack();
	CT_IIC_Send_Byte(reg>>8);
	CT_IIC_Wait_Ack();
	CT_IIC_Send_Byte(reg&0xff);
	CT_IIC_Wait_Ack();
	for(i=0;i<len;i++){
	CT_IIC_Send_Byte(buf[i]);
	ret=CT_IIC_Wait_Ack();
          if(ret) break;
	}
           CT_IIC_Stop();	
           return ret;
}


void GT911_RD_Reg(uint16_t reg,uint8_t *buf,uint8_t len)
{
uint8_t i;
CT_IIC_Start();
CT_IIC_Send_Byte(GT911_IIC_WADDR);
CT_IIC_Wait_Ack();
CT_IIC_Send_Byte(reg>>8);
CT_IIC_Wait_Ack();	
CT_IIC_Send_Byte(reg&0xff);
CT_IIC_Wait_Ack();	
CT_IIC_Start();
CT_IIC_Send_Byte(GT911_IIC_RADDR);
CT_IIC_Wait_Ack();
for(i=0;i<len;i++)
{
	buf[i]=CT_IIC_Read_Byte(i==(len-1)?0:1);
	

}	
CT_IIC_Stop();
}



//==================================================================
//Name:						Touch_Init
//Author:					
//Date:						2017-07-06
//Function:				GT911 init, including GPIO init, sync, and version check
//Input:					unsigned int addr				//address of register
//								unsigned char *value		//pointer of data output
//Output:					void
//option:
//==================================================================
uint8_t GT911_Init(void)
{
	uint8_t temp[5]={0,0,0,0,0};		
	CT_IIC_Init();
	GT911_RD_Reg(GT911_ID_ADDR,temp,4);
	if( temp[0] == '9' )
	{
		//printf("Touch ID: %s \r\n",touchIC_ID);
		//GT9xx_send_config();
		return 1;
	}
	else
	{
		//printf("Touch Error\r\n");
		return 0;
	}
}



const uint16_t TPX[] = {0x8150,0x8158,0x8160,0x8168,0x8170}; //电容屏触摸点数据地址（1~5）


void SET_initial_done(void)
{LCD->initial_done=1;
}
uint8_t touch_point()
{
uint8_t point[1]={0};
GT911_RD_Reg(0x814e,point,1);
uint8_t x=point[0]&0xf;
point[0]=0;
GT911_WR_Reg(0x814e,point,1);		
return x;
}
void counter_delay_us(uint32_t time_us)
{
LCD->counter_reset=1;	
LCD->counter_reset=0;
LCD->counter_s=1;
while(1){if(LCD->counter>=time_us*50)break;}
LCD->counter_reset=1;
LCD->counter_s=0;
}

void counter_delay_ms(uint32_t time_ms)
{
LCD->counter_reset=1;	
LCD->counter_reset=0;
LCD->counter_s=1;
while(1){if(LCD->counter>=time_ms*50000)break;}
LCD->counter_reset=1;
LCD->counter_s=0;
}
void touch_init(void)
{
	
counter_delay_ms(110);
CT_SDA_OUT();
LCD->scl=1;
LCD->osda=1;	
LCD->oint_en=0;
LCD->res=0;
counter_delay_us(100);	
LCD->oint_en=1;
counter_delay_us(100);		
LCD->oint=1;	
counter_delay_ms(10);		
LCD->res=1;		
counter_delay_ms(100);
LCD->oint=0;
counter_delay_us(100);
LCD->oint_en=0;	
LCD->initial_done=1;	


}


uint8_t find_x_y(uint16_t *data)
{
uint8_t point[4]={0,0,0,0};
GT911_RD_Reg(0x814e,point,1);
uint8_t x=point[0]&0xf;
if(x==1){
GT911_RD_Reg(0x8150,point,4);	
data[0]=point[0]+(point[1]<<8);
data[1]=point[2]+(point[3]<<8);
uint8_t reset=0;
GT911_WR_Reg(0x814e,&reset,1);	
return 1;
}
else { 
uint8_t reset=0;
GT911_WR_Reg(0x814e,&reset,1);
return 0;
}

}
	


