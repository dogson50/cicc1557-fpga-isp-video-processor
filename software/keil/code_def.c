#include "code_def.h"
#include <string.h>

void SetWaterLightMode(int mode)
{
	WaterLight -> WaterLight_MODE = mode;
}

void SetWaterLightSpeed(int speed)
{
	WaterLight -> WaterLight_SPEED = speed;
}

void SetSEG7(int data){
	SEG -> SEG_DATA = data;
}

void SetIRQ_RESET(){
           SEG -> IRQ_RESET = 1;
}

void SetISP_mode(int mode)
{	ISP_SET -> ISP_MODE = mode;
}

int READISP_mode(){
int mode;
mode=ISP_SET -> read_ISP_MODE;
return mode;	
}

void SET_RESETN(int resetn){
   ISP_SET -> ISP_RESETN =resetn;
}
int READ_RESETN(){
int resetn;
resetn=ISP_SET -> read_ISP_RESETN;
return resetn;
}


void Set_Y_max(int Y_max)
{	ISP_SET -> Y_max = Y_max;
}

void Set_Y_min(int Y_min)
{ISP_SET -> Y_min = Y_min;
}

void Set_Cb_threshold_max(int Cb_threshold_max)
{ISP_SET -> Cb_threshold_max = Cb_threshold_max;
}
void Set_Cr_threshold_max(int Cr_threshold_max)
{ISP_SET -> Cr_threshold_max = Cr_threshold_max;
}
void Set_CrplusCb_max(int CrplusCb_max)
{ISP_SET ->CrplusCb_max=CrplusCb_max;
}
void Set_Y_Cb_Cr_min(int Y_Cb_Cr_min)
{
ISP_SET ->Y_Cb_Cr_min=Y_Cb_Cr_min;
}




uint8_t GET_key()
{
	uint8_t key;
key=ISP_SET ->read_key;
	return key;
}
