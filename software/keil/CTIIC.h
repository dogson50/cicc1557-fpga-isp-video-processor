#ifndef __CTIIC_H
#define __CTIIC_H 	


#include "lcd.h"
#include "stdint.h"


#define IIC_SDA LCD->osda
#define IIC_SCL LCD->scl
#define READ_SDA LCD->isda
uint8_t GT_ReadData (uint16_t addr, uint8_t cnt, uint8_t *value);
uint8_t GT_WriteData (uint16_t addr,uint8_t value);


uint8_t find_sum(void);





#endif