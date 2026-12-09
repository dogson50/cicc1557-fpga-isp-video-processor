

#include "lcd.h"
#include "ff.h"
void FATFS_Init();
void display_picture();  //480*320;
void read_file(FIL* fp,FATFS *fs,uint32_t cnt);
void read_file_bmp(FIL* fp,FATFS *fs,uint32_t cnt);
uint32_t find_sector(FIL* fp,FATFS *fs);
void play_video_raw(const char* filename);
void bmp_play(const char* filename);
void display_bmp_lcd(uint16_t x,uint16_t y,uint16_t length,uint16_t width,const char* filename);
void SET_wb_colorful();
void SET_wb_netural();
void SET_wb_soft();
void SET_wb_user(int counter);
void SET_Ex(int counter);
void SET_SA(int counter);