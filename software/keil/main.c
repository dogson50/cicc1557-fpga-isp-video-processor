#include "code_def.h"
#include <string.h>
#include <stdint.h>
#include "sdio.h"
#include "ff.h"
#include "keyboard.h"
#include "CTIIC.h"
#include "lcd.h"
#include "gui.h"
#include "myi2c.h"
#include "display.h"
#define WaterLight_SPEED_VALUE 0x00c9d2ff
#define SECTOR_SIZE 512





int main()
{ NVIC_CTRL_ADDR=0xffffffff;
	
LCD->initial_done=0;	
LCD->counter_s=0;
LCD->counter=0;
ISP_SET->ISP_RESETN=1;	
touch_init();		
lcd_init();
SETFILE_ENABLE(0);	
filename="0:day.bin";
char *file_name0 = "0:start.bmp";

uint32_t i,j;uint32_t bmp_shift;
uint8_t k=0;	
uint16_t x1,y1=0;	

//GT911_RD_Reg(0x8047,&k,1);
	//SetSEG7(k);
counter=0;		
		
Set_Y_max(240);
Set_Y_min(5);
Set_Cb_threshold_max(120);
Set_Cr_threshold_max(65);
Set_CrplusCb_max(240);
Set_Y_Cb_Cr_min(5);
ISP_SET->fifo_resetn=1;
FATFS_Init();
ISP_SET->reflash=0;
uint8_t high=10;uint8_t assic=1;uint8_t abs=0;
SETFILE_ENABLE(0);
display_bmp_lcd(0,0,480,320,"0:lcd1.bmp");

SETFILE_ENABLE(0);
counter_delay_ms(1000);
ISP_SET->lcdplay_status=0;
ISP_SET->stop=0; 


ISP_SET1->Ex=100;


SetISP_mode(7);
ISP_SET1->mode_compare=0;
//ISP_SET1->mode_mirror=3;
ISP_SET1->mode_filter=2;
ISP_SET1->sobel_threshold=765;
ISP_SET1->Sa=0;
ISP_SET1->radio=80;


while(1){	
if(READISP_mode()!=7)	
play_video_raw(filename);
else bmp_play(file_name0);
	
}
	
	
	
}