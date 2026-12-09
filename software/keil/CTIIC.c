#include "CTIIC.h"
#include "lcd.h"
#include "myi2c.h"
//控制I2C速度的延时
#include <stdio.h>
#include "gt911_tbl.h"

void Delay(void)
{
	delay_us(10);
} 

void SDA_IN(void)
{
   LCD->osda_en=0;
}

void SDA_OUT(void)
{
   LCD->osda_en=1;
}
//电容触摸芯片IIC接口初始化
void IIC_Init(void)
{					     
 		 
}
//产生IIC起始信号
void IIC_Start(void)
{
	SDA_OUT();     //sda线输出
	IIC_SDA=1;	  	  
	IIC_SCL=1;
	Delay();
 	IIC_SDA=0;//START:when CLK is high,DATA change form high to low 
	Delay();
	IIC_SCL=0;//钳住I2C总线，准备发送或接收数据 
}	  
//产生IIC停止信号
void IIC_Stop(void)
{ 
	SDA_OUT();//sda线输出
	IIC_SCL=0;
	IIC_SDA=0;
	Delay();
	IIC_SCL=1;
	Delay();
	IIC_SDA=1;//STOP:when CLK is high DATA change form low to high 
}
//等待应答信号到来
//返回值：1，接收应答失败
//        0，接收应答成功
uint8_t IIC_Wait_Ack(void)
{
	uint8_t ucErrTime=0;
	SDA_IN();      //SDA设置为输入  
	IIC_SDA=1;delay_us(1);	   
	IIC_SCL=1;delay_us(1);	 
	while(READ_SDA)
	{
		ucErrTime++;
		if(ucErrTime>250)
		{
			IIC_Stop();
			return 1;
		} 
	}
	IIC_SCL=0;//时钟输出0 	   
	return 0;  
} 
//产生ACK应答
void IIC_Ack(void)
{
	IIC_SCL=0;
	SDA_OUT();
	IIC_SDA=0;
	Delay();
	IIC_SCL=1;
	Delay();
	IIC_SCL=0;
}
//不产生ACK应答		    
void IIC_NAck(void)
{
	IIC_SCL=0;
	SDA_OUT();
	IIC_SDA=1;
	Delay();
	IIC_SCL=1;
	Delay();
	IIC_SCL=0;
}					 				     
//IIC发送一个字节
//返回从机有无应答
//1，有应答
//0，无应答			  
void IIC_Send_Byte(uint8_t txd)
{                        
    uint8_t t;   
	SDA_OUT(); 	    
    IIC_SCL=0;//拉低时钟开始数据传输
    for(t=0;t<8;t++)
    {              
       IIC_SDA=(txd&0x80)>>7;
        txd<<=1; 	      
		IIC_SCL=1;
		Delay();
		IIC_SCL=0;	
		Delay();
    }	 
} 	    
//读1个字节，ack=1时，发送ACK，ack=0，发送nACK   
uint8_t IIC_Read_Byte(unsigned char ack)
{
	uint8_t i,receive=0;
 	SDA_IN();//SDA设置为输入
    for(i=0;i<8;i++ )
	{
        IIC_SCL=0; 	    	   
		delay_us(30);
		IIC_SCL=1;  
		receive<<=1;
		if(READ_SDA)receive++;   
	}	  				 
	if (!ack)IIC_NAck();//发送nACK
	else IIC_Ack(); //发送ACK   
 	return receive;
}



//==================================================================
//Name:						GT9XX_WriteHandle
//Author:					
//Date:						2017-07-06
//Function:				Handle GT911 write function
//Input:					unsigned int addr
//Output:					void
//option:
//==================================================================
uint8_t GT_WriteHandle (uint16_t addr)
{
	uint8_t status;

	IIC_Start();
	IIC_Send_Byte(0XBA); //写数据指令
	IIC_Wait_Ack();
	IIC_Send_Byte((uint8_t)(addr >> 8)); //写入16位地址
	IIC_Wait_Ack();
	IIC_Send_Byte((uint8_t)addr);
	IIC_Wait_Ack();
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
uint8_t GT_WriteData (uint16_t addr,uint8_t value)
{
	uint8_t status;
	IIC_Start();

	GT_WriteHandle(addr);
	IIC_Send_Byte(value);
	IIC_Wait_Ack();
	IIC_Stop();	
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
uint8_t GT_ReadData (uint16_t addr, uint8_t cnt, uint8_t *value)
{
	uint8_t status;
	uint8_t i;

	status = ERROR;
	IIC_Start();
	GT_WriteHandle(addr);
	CT_IIC_Start();
	delay_us(20);
	CT_IIC_Send_Byte(0XBB);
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
uint8_t GT_Init(void)
{
	uint8_t touchIC_ID[4];	
	GT911_ReadData (GT911_ID_ADDR,4,touchIC_ID);
	if( touchIC_ID[0] == '9' )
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

uint8_t find_sum(void){
uint8_t sum=0;uint8_t i;
for(i=0;i<184;i++){
sum=sum+GT911_CFG_TBL[i];
}

return sum;
}

