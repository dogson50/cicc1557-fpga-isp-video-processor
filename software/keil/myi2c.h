#ifndef _MYI2C_H_
#define _MYI2C_H_


#define TOUCH_MAX 5

#include "lcd.h"
#include "stdint.h"







#define CT_IIC_SDA LCD->osda
#define CT_IIC_SCL LCD->scl
#define CT_READ_SDA LCD->isda

#define GT911_IIC_RADDR 0x29	//IIC read address, should be 0x29
#define GT911_IIC_WADDR 0x28	//IIC write address, should be 0x28

#define GT911_READ_ADDR 0x814E	//touch point information
#define GT911_ID_ADDR 0x8140		//ID of touch IC

typedef enum {ERROR = 0, SUCCESS = !ERROR} ErrorStatus;
void counter_delay_us(uint32_t time_us);
void counter_delay_ms(uint32_t time_ms);
void CT_IIC_Init(void);                	//初始化IIC的IO口				 
void CT_IIC_Start(void);				//发送IIC开始信号
void CT_IIC_Stop(void);	  				//发送IIC停止信号
void CT_IIC_Send_Byte(uint8_t txd);			//IIC发送一个字节
uint8_t CT_IIC_Read_Byte(unsigned char ack);	//IIC读取一个字节
uint8_t CT_IIC_Wait_Ack(void); 				//IIC等待ACK信号
void CT_IIC_Ack(void);					//IIC发送ACK信号
void CT_IIC_NAck(void);					//IIC不发送ACK信号

void GT911_int_sync(uint16_t ms);
void GT911_reset_guitar(uint8_t addr);
void GT911_gpio_init(void);
uint8_t GT911_WriteHandle (uint16_t addr);
uint8_t GT911_WriteData (uint16_t addr,uint8_t value);
uint8_t GT911_ReadData (uint16_t addr, uint8_t cnt, uint8_t *value);
uint8_t GT911_Init(void);
uint8_t Touch_Get_Count(void);
uint8_t GT911_Scan(uint8_t mode);
void GT911_send_config(void);
void GT911_Eint_Init(void);
void GT911_RD_Reg(uint16_t reg,uint8_t *buf,uint8_t len);
uint8_t GT911_WR_Reg(uint16_t reg,uint8_t *buf,uint8_t len);
uint8_t touch_point();
void SET_initial_done(void);
void CT_SDA_OUT();
void CT_Delay(void);
void CT_SDA_IN();
uint8_t find_x_y(uint16_t *data);
void touch_init(void);
#endif