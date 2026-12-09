#include <stdint.h>
//INTERRUPT DEF
#define NVIC_CTRL_ADDR (*(volatile unsigned *)0xe000e100)
//WATERLIGHT DEF


typedef struct{
    volatile uint32_t WaterLight_MODE;
    volatile uint32_t WaterLight_SPEED; 
}WaterLightType;
#define WaterLight_BASE 0x40000190
#define WaterLight ((WaterLightType *)WaterLight_BASE)

void SetWaterLightMode(int mode);
void SetWaterLightSpeed(int speed);


typedef struct{
    volatile uint32_t SEG_DATA;
    volatile uint32_t IRQ_RESET;
}SEG_MODE_Type;
#define SEG_BASE 0x40000150
#define SEG ((SEG_MODE_Type *)SEG_BASE)



#define lcd_main1 0
#define lcd_main2 1
#define lcd_demosaic 2
#define lcd_wb 3
#define lcd_wb_classic 4
#define lcd_wb_soft 5
#define lcd_wb_netural 6
#define lcd_wb_colorful 7
#define lcd_wb_user 8
#define lcd_filter 9
#define lcd_gauss 10
#define lcd_median 11
#define lcd_gamma 12
#define lcd_sharp 13
#define lcd_sobel 14
#define lcd_laplace 15
#define lcd_sa 16
#define lcd_mirror 17
#define lcd_night 18
#define lcd_blackgold 19
#define lcd_vintage 20
#define lcd_chinese_red 21
#define lcd_compare 22
#define lcd_wb_vs_demosaic 23
#define lcd_wb_vs_gamma 24
#define lcd_wb_vs_laplace 25
#define lcd_wb_vs_sa 26


#define key_one 0
#define key_two 1
#define key_three 2
#define key_four 3
#define key_five 4
#define key_left 5
#define key_right 6
#define key_up 7
#define key_down 8
#define key_ok 9

extern int counter;
extern char* filename;




void SetSEG7(int data);
void SetIRQ_RESET();

typedef struct{
    volatile uint32_t ISP_MODE;  //00	
    volatile uint32_t ISP_RESETN; //04                
    volatile uint32_t Y_max; //08                      
    volatile uint32_t Y_min;//12                  
    volatile uint32_t Cb_threshold_max;//16	       
    volatile uint32_t Cr_threshold_max;//20	       
    volatile uint32_t CrplusCb_max;//24	       	
    volatile uint32_t Y_Cb_Cr_min;//28 
   	
    volatile uint32_t lcdplay_status;//36
    volatile uint32_t stop;	//40
    volatile uint32_t reflash;	//44
    volatile uint32_t fifo_resetn; //48
    volatile uint32_t read_ISP_MODE; //52     
    volatile uint32_t read_ISP_RESETN;	//56     
    volatile uint32_t read_key;	//60
    volatile uint32_t read_lcdplay_status;//64
    volatile uint32_t read_stop;	//68
    volatile uint32_t read_reflash;//72
}isp_MODE_Type;

#define mode_BASE 0x40000200
#define ISP_SET ((isp_MODE_Type *)mode_BASE)

typedef struct{
   volatile uint32_t mode_mirror;
   volatile uint32_t mode_filter;
   volatile uint32_t mode_compare;
   volatile uint32_t sobel_threshold;
   volatile uint32_t Sa;
   volatile uint32_t radio;
   volatile uint32_t Ex; //32	
}isp_MODE1_Type;

#define mode1_BASE 0x40000400
#define ISP_SET1 ((isp_MODE1_Type *)mode1_BASE)




void SetISP_mode(int mode);
int READISP_mode();

void SET_RESETN(int resetn);
int READ_RESETN();

void Set_Y_max(int Y_max);
void Set_Y_min(int Y_max);
void Set_Cb_threshold_max(int Cb_threshold_max);
void Set_Cr_threshold_max(int Cr_threshold_max);
void Set_CrplusCb_max(int CrplusCb_max);
void Set_Y_Cb_Cr_min(int Y_Cb_Cr_min);
uint8_t GET_key();


