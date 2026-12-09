#include "lcd.h"
#include "ff.h"
#include "string.h"
#include "code_def.h"
#include "sdio.h"
#include "display.h"
#include "myi2c.h"
FATFS fs;
FIL fil,fil1;
UINT br;
FRESULT fr;
uint8_t buff[512*4];
uint32_t saddr;
uint8_t result;
uint32_t start_cluster;
uint8_t sectors_per_cluster;
uint32_t database;
FSIZE_t remain;
uint32_t now_sectors;
uint32_t bmp_shift;
uint32_t i;
void FATFS_Init(){
fr=f_mount(&fs,"0:",1);
}

void open_file(const char* filename)
{
fr=f_open(&fil,filename,FA_READ);

}



void read_file(
	FIL* fp,
           FATFS *fs,
           uint32_t cnt
)
{          	
	start_cluster = fp->obj.sclust;
           sectors_per_cluster = fs->csize;
	database=fs->database;
	saddr=(start_cluster-2)*sectors_per_cluster+database;
	remain=fp->obj.objsize;
while(1){
SETFILE_ENABLE(1);	
if(ISP_SET->read_reflash==1){
switch(ISP_SET->read_lcdplay_status)
{
	

	
   case lcd_main1:{display_bmp_lcd(0,0,480,320,"0:lcd1.bmp");break;}              //主界面1
   case lcd_main2:{display_bmp_lcd(0,0,480,320,"0:lcd2.bmp");break;}              //主界面2
   case lcd_demosaic:{display_bmp_lcd(0,0,480,320,"0:lcd3.bmp");break;}             //解码
   case lcd_wb:{display_bmp_lcd(0,0,480,320,"0:lcd4.bmp");break;}             //白平衡界面
   case lcd_wb_classic:{display_bmp_lcd(0,0,480,320,"0:lcd5.bmp");break;}             //白平衡经典界面      
   case lcd_wb_soft:{display_bmp_lcd(0,0,480,320,"0:lcd6.bmp");break;}             //白平衡柔和模式
   case lcd_wb_netural:{display_bmp_lcd(0,0,480,320,"0:lcd7.bmp");break;}             //白平衡中性模式
   case lcd_wb_colorful:{display_bmp_lcd(0,0,480,320,"0:lcd8.bmp");break;}            //白平衡鲜艳界面
   
   case lcd_wb_user:{
   
   if(counter==0)
   {display_bmp_lcd(0,0,480,320,"0:lcd9.bmp");}
   else if(counter<0){lcd_set_color(390,460,0,220,WHITE);lcd_set_color(390,460,200+18*counter,220,0xb7ff);
	   dis_ascii_24(400+16,200+18*counter-24,BLACK,WHITE,0x30-counter-' ');dis_ascii_24(400+32,200+18*counter-24,BLACK,WHITE,0x30-' ');
   dis_ascii_24(400+48,200+18*counter-24,BLACK,WHITE,'%'-' ');}
   else if(counter>0){lcd_set_color(20,90,0,220,WHITE);lcd_set_color(20,90,200-18*counter,220,0xfe40);
   dis_ascii_24(20+16,200-18*counter-24,BLACK,WHITE,0x30+counter-' ');dis_ascii_24(20+32,200-18*counter-24,BLACK,WHITE,0x30-' ');dis_ascii_24(20+48,200-18*counter-24,BLACK,WHITE,'%'-' ');}
   
   break;
   }            //白平衡自定义界面
   
   case lcd_filter:{display_bmp_lcd(0,0,480,320,"0:lcd10.bmp");break;}             //滤波界面
   case lcd_gauss:{display_bmp_lcd(0,0,480,320,"0:lcd11.bmp");break;}             //高斯滤波界面
   case lcd_median:{display_bmp_lcd(0,0,480,320,"0:lcd12.bmp");break;}             //中值滤波分界面
   case lcd_gamma:{
   
   if(counter==0)
   {display_bmp_lcd(0,0,480,320,"0:lcd13.bmp");}
   else if(counter<0){lcd_set_color(390,460,0,220,WHITE);lcd_set_color(390,460,200+18*counter,220,0x8583);
	   dis_ascii_24(400+16,200+18*counter-24,BLACK,WHITE,0x30-counter-' ');dis_ascii_24(400+32,200+18*counter-24,BLACK,WHITE,0x30-' ');
   dis_ascii_24(400+48,200+18*counter-24,BLACK,WHITE,'%'-' ');}
   else if(counter>0){lcd_set_color(20,90,0,220,WHITE);lcd_set_color(20,90,200-18*counter,220,0xffc3);
   dis_ascii_24(20+16,200-18*counter-24,BLACK,WHITE,0x30+counter-' ');dis_ascii_24(20+32,200-18*counter-24,BLACK,WHITE,0x30-' ');dis_ascii_24(20+48,200-18*counter-24,BLACK,WHITE,'%'-' ');}
   
   break;
   }             
   
   
   //亮度调节界面
   case lcd_sharp:{display_bmp_lcd(0,0,480,320,"0:lcd14.bmp");break;}            //锐化界面
   case lcd_sobel:{display_bmp_lcd(0,0,480,320,"0:lcd15.bmp");break;}           //sobel算子锐化界面
   case lcd_laplace:{display_bmp_lcd(0,0,480,320,"0:lcd16.bmp");break;}         //laplace算子锐化界面
   case lcd_sa:{
   
   if(counter==0)
   {display_bmp_lcd(0,0,480,320,"0:lcd17.bmp");}
   else if(counter<0){lcd_set_color(390,460,0,220,WHITE);lcd_set_color(390,460,200+18*counter,220,0xa769);
	   dis_ascii_24(400+16,200+18*counter-24,BLACK,WHITE,0x30-counter-' ');dis_ascii_24(400+32,200+18*counter-24,BLACK,WHITE,0x30-' ');
   dis_ascii_24(400+48,200+18*counter-24,BLACK,WHITE,'%'-' ');}
   else if(counter>0){lcd_set_color(20,90,0,220,WHITE);lcd_set_color(20,90,200-18*counter,220,0xdc31);
   dis_ascii_24(20+16,200-18*counter-24,BLACK,WHITE,0x30+counter-' ');dis_ascii_24(20+32,200-18*counter-24,BLACK,WHITE,0x30-' ');dis_ascii_24(20+48,200-18*counter-24,BLACK,WHITE,'%'-' ');}
   
   break;
   }                //饱和度调整界面
   
   
   case lcd_mirror:{display_bmp_lcd(0,0,480,320,"0:lcd18.bmp");break;}          //滤镜界面
   case lcd_night:{display_bmp_lcd(0,0,480,320,"0:lcd19.bmp");break;}           //青夜界面
   case lcd_blackgold:{display_bmp_lcd(0,0,480,320,"0:lcd20.bmp");break;}       //黑金界面
   case lcd_vintage:{display_bmp_lcd(0,0,480,320,"0:lcd21.bmp");break;}         //复古界面
   case lcd_chinese_red:{display_bmp_lcd(0,0,480,320,"0:lcd22.bmp");break;}      //中国红界面
   case lcd_compare:{display_bmp_lcd(0,0,480,320,"0:lcd23.bmp");break;}          //分屏界面
   case lcd_wb_vs_demosaic:{display_bmp_lcd(0,0,480,320,"0:lcd24.bmp");break;}   //白平衡VS解码
   case lcd_wb_vs_gamma:{display_bmp_lcd(0,0,480,320,"0:lcd25.bmp");break;}     //白平衡VS亮度调节
   case lcd_wb_vs_laplace:{display_bmp_lcd(0,0,480,320,"0:lcd26.bmp");break;}   //白平衡VS Laplace算子锐化
   case lcd_wb_vs_sa:{display_bmp_lcd(0,0,480,320,"0:lcd27.bmp");break;}        //白平衡VS饱和度调整
   
   
   
  /* case 12:{
   
   if(counter==0)
   {display_bmp_lcd(0,0,480,320,"0:neutral0.bmp");}
   else if(counter<0){lcd_set_color(390,460,0,220,WHITE);lcd_set_color(390,460,200+18*counter,220,0xb7ff);
	   dis_ascii_24(400+16,200+18*counter-24,BLACK,WHITE,0x30-counter-' ');dis_ascii_24(400+32,200+18*counter-24,BLACK,WHITE,0x30-' ');
   dis_ascii_24(400+48,200+18*counter-24,BLACK,WHITE,'%'-' ');}
   else if(counter>0){lcd_set_color(20,90,0,220,WHITE);lcd_set_color(20,90,200-18*counter,220,0xfe40);
   dis_ascii_24(20+16,200-18*counter-24,BLACK,WHITE,0x30+counter-' ');dis_ascii_24(20+32,200-18*counter-24,BLACK,WHITE,0x30-' ');dis_ascii_24(20+48,200-18*counter-24,BLACK,WHITE,'%'-' ');}
   
   break;
   }*/
}
LCD ->initial_done=1;
ISP_SET->reflash=0;

}
while(1){if(ISP_SET->read_stop==0)break; }	
result=NOTREADY_readsectors;	
while(result!=READY_readsectors){result=sd_read_ready();}
if(remain>=512*cnt)
{SETSTART_addr(0);SETEND_addr(512*cnt-1);}
else {SETSTART_addr(0);SETEND_addr(remain-1);}
if(READ_RESETN()==0){break;}
Setsd_startread(saddr,cnt);
if(remain<512*cnt) {break;}
saddr=saddr+cnt;
remain=remain-512*cnt;
	}
result=NOTREADY_readsectors;	
while(result!=READY_readsectors){result=sd_read_ready();}
SETFILE_ENABLE(0);
}

void play_video_raw(const char* filename)
{
SET_RESETN(0);
SET_RESETN(1);	
result=f_open(&fil,filename,FA_READ);
read_file(&fil,&fs,127);
f_close(&fil);	
}




void read_file_bmp(
	FIL* fp,
           FATFS *fs,
           uint32_t cnt
)
{          


           start_cluster = fp->obj.sclust;
           sectors_per_cluster = fs->csize;
	database=fs->database;
	saddr=(start_cluster-2)*sectors_per_cluster+database;
	remain=fp->obj.objsize;
SETFILE_ENABLE(0);	
result= sd_read_disk(buff,saddr, 1);
bmp_shift=((uint32_t)buff[13] << 24) | ((uint32_t)buff[12] << 16) | ((uint32_t)buff[11]<< 8) | (uint32_t)buff[10];
	


SETFILE_ENABLE(1);

result=NOTREADY_readsectors;	
while(result!=READY_readsectors){result=sd_read_ready();}
if(remain>=512*cnt)
{SETSTART_addr(bmp_shift);SETEND_addr(512*cnt-1);}
else {SETSTART_addr(bmp_shift);SETEND_addr(remain-1);}

Setsd_startread(saddr,cnt);
saddr=saddr+cnt;
remain=remain-512*cnt;	
while(1){		
SETFILE_ENABLE(1);	
if(ISP_SET->read_reflash==1){
switch(ISP_SET->read_lcdplay_status)
{
	

	
   case lcd_main1:{display_bmp_lcd(0,0,480,320,"0:lcd1.bmp");break;}              //主界面1
   case lcd_main2:{display_bmp_lcd(0,0,480,320,"0:lcd2.bmp");break;}              //主界面2
   case lcd_demosaic:{display_bmp_lcd(0,0,480,320,"0:lcd3.bmp");break;}             //解码
   case lcd_wb:{display_bmp_lcd(0,0,480,320,"0:lcd4.bmp");break;}             //白平衡界面
   case lcd_wb_classic:{display_bmp_lcd(0,0,480,320,"0:lcd5.bmp");break;}             //白平衡经典界面      
   case lcd_wb_soft:{display_bmp_lcd(0,0,480,320,"0:lcd6.bmp");break;}             //白平衡柔和模式
   case lcd_wb_netural:{display_bmp_lcd(0,0,480,320,"0:lcd7.bmp");break;}             //白平衡中性模式
   case lcd_wb_colorful:{display_bmp_lcd(0,0,480,320,"0:lcd8.bmp");break;}            //白平衡鲜艳界面
   
   case lcd_wb_user:{
   
   if(counter==0)
   {display_bmp_lcd(0,0,480,320,"0:lcd9.bmp");}
   else if(counter<0){lcd_set_color(390,460,0,220,WHITE);lcd_set_color(390,460,200+18*counter,220,0xb7ff);
	   dis_ascii_24(400+16,200+18*counter-24,BLACK,WHITE,0x30-counter-' ');dis_ascii_24(400+32,200+18*counter-24,BLACK,WHITE,0x30-' ');
   dis_ascii_24(400+48,200+18*counter-24,BLACK,WHITE,'%'-' ');}
   else if(counter>0){lcd_set_color(20,90,0,220,WHITE);lcd_set_color(20,90,200-18*counter,220,0xfe40);
   dis_ascii_24(20+16,200-18*counter-24,BLACK,WHITE,0x30+counter-' ');dis_ascii_24(20+32,200-18*counter-24,BLACK,WHITE,0x30-' ');dis_ascii_24(20+48,200-18*counter-24,BLACK,WHITE,'%'-' ');}
   
   break;
   }            //白平衡自定义界面
   
   case lcd_filter:{display_bmp_lcd(0,0,480,320,"0:lcd10.bmp");break;}             //滤波界面
   case lcd_gauss:{display_bmp_lcd(0,0,480,320,"0:lcd11.bmp");break;}             //高斯滤波界面
   case lcd_median:{display_bmp_lcd(0,0,480,320,"0:lcd12.bmp");break;}             //中值滤波分界面
   case lcd_gamma:{
   
   if(counter==0)
   {display_bmp_lcd(0,0,480,320,"0:lcd13.bmp");}
   else if(counter<0){lcd_set_color(390,460,0,220,WHITE);lcd_set_color(390,460,200+18*counter,220,0x8583);
	   dis_ascii_24(400+16,200+18*counter-24,BLACK,WHITE,0x30-counter-' ');dis_ascii_24(400+32,200+18*counter-24,BLACK,WHITE,0x30-' ');
   dis_ascii_24(400+48,200+18*counter-24,BLACK,WHITE,'%'-' ');}
   else if(counter>0){lcd_set_color(20,90,0,220,WHITE);lcd_set_color(20,90,200-18*counter,220,0xffc3);
   dis_ascii_24(20+16,200-18*counter-24,BLACK,WHITE,0x30+counter-' ');dis_ascii_24(20+32,200-18*counter-24,BLACK,WHITE,0x30-' ');dis_ascii_24(20+48,200-18*counter-24,BLACK,WHITE,'%'-' ');}
   
   break;
   }             
   
   
   //亮度调节界面
   case lcd_sharp:{display_bmp_lcd(0,0,480,320,"0:lcd14.bmp");break;}            //锐化界面
   case lcd_sobel:{display_bmp_lcd(0,0,480,320,"0:lcd15.bmp");break;}           //sobel算子锐化界面
   case lcd_laplace:{display_bmp_lcd(0,0,480,320,"0:lcd16.bmp");break;}         //laplace算子锐化界面
   case lcd_sa:{
   
   if(counter==0)
   {display_bmp_lcd(0,0,480,320,"0:lcd17.bmp");}
   else if(counter<0){lcd_set_color(390,460,0,220,WHITE);lcd_set_color(390,460,200+18*counter,220,0xa769);
	   dis_ascii_24(400+16,200+18*counter-24,BLACK,WHITE,0x30-counter-' ');dis_ascii_24(400+32,200+18*counter-24,BLACK,WHITE,0x30-' ');
   dis_ascii_24(400+48,200+18*counter-24,BLACK,WHITE,'%'-' ');}
   else if(counter>0){lcd_set_color(20,90,0,220,WHITE);lcd_set_color(20,90,200-18*counter,220,0xdc31);
   dis_ascii_24(20+16,200-18*counter-24,BLACK,WHITE,0x30+counter-' ');dis_ascii_24(20+32,200-18*counter-24,BLACK,WHITE,0x30-' ');dis_ascii_24(20+48,200-18*counter-24,BLACK,WHITE,'%'-' ');}
   
   break;
   }                //饱和度调整界面
   
   
   case lcd_mirror:{display_bmp_lcd(0,0,480,320,"0:lcd18.bmp");break;}          //滤镜界面
   case lcd_night:{display_bmp_lcd(0,0,480,320,"0:lcd19.bmp");break;}           //青夜界面
   case lcd_blackgold:{display_bmp_lcd(0,0,480,320,"0:lcd20.bmp");break;}       //黑金界面
   case lcd_vintage:{display_bmp_lcd(0,0,480,320,"0:lcd21.bmp");break;}         //复古界面
   case lcd_chinese_red:{display_bmp_lcd(0,0,480,320,"0:lcd22.bmp");break;}      //中国红界面
   case lcd_compare:{display_bmp_lcd(0,0,480,320,"0:lcd23.bmp");break;}          //分屏界面
   case lcd_wb_vs_demosaic:{display_bmp_lcd(0,0,480,320,"0:lcd24.bmp");break;}   //白平衡VS解码
   case lcd_wb_vs_gamma:{display_bmp_lcd(0,0,480,320,"0:lcd25.bmp");break;}     //白平衡VS亮度调节
   case lcd_wb_vs_laplace:{display_bmp_lcd(0,0,480,320,"0:lcd26.bmp");break;}   //白平衡VS Laplace算子锐化
   case lcd_wb_vs_sa:{display_bmp_lcd(0,0,480,320,"0:lcd27.bmp");break;}        //白平衡VS饱和度调整
   
   
   
  /* case 12:{
   
   if(counter==0)
   {display_bmp_lcd(0,0,480,320,"0:neutral0.bmp");}
   else if(counter<0){lcd_set_color(390,460,0,220,WHITE);lcd_set_color(390,460,200+18*counter,220,0xb7ff);
	   dis_ascii_24(400+16,200+18*counter-24,BLACK,WHITE,0x30-counter-' ');dis_ascii_24(400+32,200+18*counter-24,BLACK,WHITE,0x30-' ');
   dis_ascii_24(400+48,200+18*counter-24,BLACK,WHITE,'%'-' ');}
   else if(counter>0){lcd_set_color(20,90,0,220,WHITE);lcd_set_color(20,90,200-18*counter,220,0xfe40);
   dis_ascii_24(20+16,200-18*counter-24,BLACK,WHITE,0x30+counter-' ');dis_ascii_24(20+32,200-18*counter-24,BLACK,WHITE,0x30-' ');dis_ascii_24(20+48,200-18*counter-24,BLACK,WHITE,'%'-' ');}
   
   break;
   }*/
}
LCD ->initial_done=1;
ISP_SET->reflash=0;
SET_RESETN(0);
}
result=NOTREADY_readsectors;	
while(result!=READY_readsectors){result=sd_read_ready();}
if(remain>=512*cnt)
{SETSTART_addr(0);SETEND_addr(512*cnt-1);}
else {SETSTART_addr(0);SETEND_addr(remain-1);}
SETFILE_ENABLE(1);
Setsd_startread(saddr,cnt);
if(remain<512*cnt) {break;}
saddr=saddr+cnt;
remain=remain-512*cnt;
if(READ_RESETN()==0){break;}
	}
result=NOTREADY_readsectors;	
while(result!=READY_readsectors){result=sd_read_ready();}
	
SETFILE_ENABLE(0);
}

uint32_t find_sector(FIL* fp,FATFS *fs){
           start_cluster = fp->obj.sclust;
           sectors_per_cluster = fs->csize;
	database=fs->database;
	uint32_t sectors=(start_cluster-2)*sectors_per_cluster+database;
	return sectors;
}


void bmp_play(const char* filename)
{
SET_RESETN(1);
result=f_open(&fil,filename,FA_READ);		
read_file_bmp(&fil,&fs,127);	
f_close(&fil);	
}

/******************************************************************************
      函数说明：显示BMP图片
      入口数据：x,y起点坐标
                length 图片长度
                width  图片宽度
                filename  图片名字   
      返回值：  无
******************************************************************************/
void display_bmp_lcd(uint16_t x,uint16_t y,uint16_t length,uint16_t width,const char* filename) //
{
	
result=NOTREADY_readsectors;	
while(result!=READY_readsectors){result=sd_read_ready();}	
	SETFILE_ENABLE(0);
ISP_SET->fifo_resetn=0;
ISP_SET->fifo_resetn=1;
LCD_Address_Set(x,y,x+length-1,y+width-1);
fr=f_open(&fil1,filename,FA_READ);
fr=f_read(&fil1,buff,sizeof(buff),&br);
uint8_t k=0;
uint16_t data;
bmp_shift=((uint32_t)buff[13] << 24) | ((uint32_t)buff[12] << 16) | ((uint32_t)buff[11]<< 8) | (uint32_t)buff[10];
for(i=bmp_shift;i<sizeof(buff);i++){
if(k==0){data=((buff[i]>>3));k++;}
else if(k==1){data+=((buff[i]>>2)<<5);k++;}	
else if(k==2){data+=((buff[i]>>3)<<11);
LCD_WR_DATA(data);
k=0;
}		
}	
while(1)
{
fr=f_read(&fil1,buff,sizeof(buff),&br);
if(br>=sizeof(buff))	{
for(i=0;i<sizeof(buff);i++){
if(k==0){data=((buff[i]>>3));k++;}
else if(k==1){data+=((buff[i]>>2)<<5);k++;}	
else if(k==2){data+=((buff[i]>>3)<<11);
LCD_WR_DATA(data);
k=0;}		}}
else if(br<=0){break;}
else {
for(i=0;i<br;i++){
if(k==0){data=((buff[i]>>3));k++;}
else if(k==1){data+=((buff[i]>>2)<<5);k++;}	
else if(k==2){data+=((buff[i]>>3)<<11);
LCD_WR_DATA(data);
k=0;}		}}

}	
f_close(&fil1);

	
}








void SET_wb_netural()
{

Set_Y_max(240);
Set_Y_min(5);
Set_Cb_threshold_max(120);
Set_Cr_threshold_max(120);
Set_CrplusCb_max(240);
Set_Y_Cb_Cr_min(5);
}


void SET_wb_soft()
{Set_Y_max(240);
Set_Y_min(5);
Set_Cb_threshold_max(120);
Set_Cr_threshold_max(65);
Set_CrplusCb_max(240);
Set_Y_Cb_Cr_min(5);
}









void SET_wb_colorful()
{
Set_Y_max(240);
Set_Y_min(5);
Set_Cb_threshold_max(75);
Set_Cr_threshold_max(120);
Set_CrplusCb_max(240);
Set_Y_Cb_Cr_min(5);
}



void SET_wb_user(int counter)
{
if(counter==0){SET_wb_netural();
}
else if(counter<0)
{Set_Y_max(240);
Set_Y_min(5);
Set_Cb_threshold_max(120+6*counter);
Set_Cr_threshold_max(120);
Set_CrplusCb_max(240);
Set_Y_Cb_Cr_min(5);
}
else if(counter>0)
{
Set_Y_max(240);
Set_Y_min(5);	
Set_Cb_threshold_max(120);
Set_Cr_threshold_max(110-7*counter);
Set_CrplusCb_max(240);
Set_Y_Cb_Cr_min(5);	
}



}

void SET_Ex(int counter)
{
ISP_SET1->Ex=128+8*counter;

}

void SET_SA(int counter)
{if(counter==0)
	ISP_SET1->Sa=255;
 else if(counter>0)
	ISP_SET1->Sa=30*counter+241;
 else   ISP_SET1->Sa=30*counter+270;

}




