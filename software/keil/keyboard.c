#include <stdint.h>
#include "code_def.h"
#include "string.h"
#include "keyboard.h"
#include "myi2c.h"
#include "NEC.h"
#include "lcd.h"
#include "sdio.h"
#include "display.h"


uint8_t indexf=0;int counter;char *filename;
void KEY(void)
{
	uint8_t key;
	key=GET_key();
switch(ISP_SET->read_lcdplay_status)
{
	case lcd_main1:
		{if(key==key_one) ISP_SET->lcdplay_status=lcd_demosaic;                 //解码
	        else if(key==key_two)  ISP_SET->lcdplay_status=lcd_wb;                    //白平衡分界面
                   else if(key==key_three)      ISP_SET->lcdplay_status=lcd_filter;          //滤波分界面
                   else if(key==key_four)      ISP_SET->lcdplay_status=lcd_gamma;            //夜景
                   else if(key==key_five)      ISP_SET->lcdplay_status=lcd_sharp;            //锐化
	       	else if(key==key_right)    ISP_SET->lcdplay_status=lcd_main2;            //跳到右界面lcd_main2	
                     break;
                    }
		
	case lcd_main2:        
	        {if(key==key_one) ISP_SET->lcdplay_status=lcd_sa;                          //饱和度
	        else if(key==key_two)  ISP_SET->lcdplay_status=lcd_mirror;                    //滤镜
                   else if(key==key_three)      ISP_SET->lcdplay_status=lcd_compare;          //分屏
                   else if(key==key_four)       { if(indexf==1){indexf=0;filename="0:day.bin";}else {indexf=1;filename="0:night.bin";}SET_RESETN(0);} //文件切换
	         else if(key==key_five)      {ISP_SET->lcdplay_status=lcd_main1; SetISP_mode(7);SET_RESETN(0);    }                                                                                                                              
	       	else if(key==key_left)    ISP_SET->lcdplay_status=lcd_main1;            //lcd_main1	
                     break;
                    }  
	
	case lcd_demosaic:    {if(key==key_ok) {SetISP_mode(0);SET_RESETN(0);         }                                       //启动中值滤波
	        else if(key==key_left)  {ISP_SET->lcdplay_status=lcd_main1; ISP_SET->stop=0;}          //返回上一个界面，滤波分界面
                   else if(key==key_right)      ISP_SET->stop=!(ISP_SET->read_stop);      //暂停启动
			     break; }      
	        
	case lcd_wb:
		{if(key==key_one) ISP_SET->lcdplay_status=lcd_wb_classic;                                               
	                else if(key==key_two) ISP_SET->lcdplay_status=lcd_wb_user;
	                else if(key==key_left) ISP_SET->lcdplay_status=lcd_main1;
			     break; } 
           case lcd_wb_classic:
		{if(key==key_one) ISP_SET->lcdplay_status=lcd_wb_soft;                                                //启动中值滤波
	        else if(key==key_two)  ISP_SET->lcdplay_status=lcd_wb_netural;           //返回上一个界面，滤波分界面
                   else if(key==key_three)     ISP_SET->lcdplay_status=lcd_wb_colorful;     //暂停启动
	        else if(key==key_left)	ISP_SET->lcdplay_status=lcd_wb;        
		       break; }	
		
      case lcd_wb_soft:{if(key==key_ok) {SetISP_mode(1);SET_wb_soft();SET_RESETN(0);         }                                                  //启动gamma夜景
	        else if(key==key_left)  {ISP_SET->lcdplay_status=lcd_wb_classic; ISP_SET->stop=0;}          //返回上一个界面，主界面
                   else if(key==key_right)      ISP_SET->stop=!(ISP_SET->read_stop);      //暂停启动
	 break;
	}     		        
	case lcd_wb_netural:{if(key==key_ok) {SetISP_mode(1);SET_wb_netural();SET_RESETN(0);         }                                                 //启动gamma夜景
	        else if(key==key_left)  {ISP_SET->lcdplay_status=lcd_wb_classic;ISP_SET->stop=0;}           //返回上一个界面，主界面
                   else if(key==key_right)      ISP_SET->stop=!(ISP_SET->read_stop);   //暂停启动
	break;
	}  
           case lcd_wb_colorful:{if(key==key_ok) {SetISP_mode(1);SET_wb_colorful();SET_RESETN(0);         }                                                 //启动gamma夜景
	        else if(key==key_left)  {ISP_SET->lcdplay_status=lcd_wb_classic;ISP_SET->stop=0;}           //返回上一个界面，主界面
                   else if(key==key_right)      ISP_SET->stop=!(ISP_SET->read_stop);   //暂停启动
	break;
	}  	
	case lcd_wb_user:            {
                    if(key==key_ok) {SetISP_mode(1);SetSEG7(counter);SET_wb_user(counter);SET_RESETN(0);         }                                                  
	        else if(key==key_left)  {ISP_SET->lcdplay_status=lcd_wb; counter=0;ISP_SET->stop=0;}          //返回上一个界面，主界面
                   else if(key==key_right)      ISP_SET->stop=!(ISP_SET->read_stop);      //暂停启动
                   else if(key==key_up)
{if(counter<9) counter++;
}        
                   else if(key==key_down)
		        {if(counter>-9) counter--;       	        	        
	        }

	 break;
	}

  case  lcd_filter:
		{if(key==key_one) ISP_SET->lcdplay_status=lcd_gauss;                              //滤波界面选择高斯滤波
	        else if(key==key_two)  ISP_SET->lcdplay_status=lcd_median;           //中值滤波
		else if(key==key_left)  ISP_SET->lcdplay_status=lcd_main1;           //中值滤波	
	                  break; }

case lcd_gauss:{if(key==key_ok) {SetISP_mode(3);ISP_SET1->mode_filter=0;SET_RESETN(0);         }                                                //启动高斯滤波
	        else if(key==key_left)  {ISP_SET->lcdplay_status=lcd_filter;ISP_SET->stop=0;}           //返回上一个界面，滤波分界面
                   else if(key==key_right)     ISP_SET->stop=!(ISP_SET->read_stop);  //暂停启动
	         break;}

	
	case  lcd_median:{if(key==key_ok) {SetISP_mode(3);ISP_SET1->mode_filter=1;SET_RESETN(0);         }                                                  //启动中值滤波
	        else if(key==key_left)  {ISP_SET->lcdplay_status=lcd_filter;ISP_SET->stop=0;}           //返回上一个界面，滤波分界面
                   else if(key==key_right)     ISP_SET->stop=!(ISP_SET->read_stop) ;    //暂停启动
	
	        break;}
			       
 case  lcd_gamma: {
                    if(key==key_ok) {SetISP_mode(2);SetSEG7(counter);SET_Ex(counter);SET_RESETN(0);         }                                                  
	        else if(key==key_left)  {ISP_SET->lcdplay_status=lcd_main1; counter=0;ISP_SET->stop=0;}          //返回上一个界面，主界面
                   else if(key==key_right)      ISP_SET->stop=!(ISP_SET->read_stop);      //暂停启动
                   else if(key==key_up)
{if(counter<9) counter++;
}        
                   else if(key==key_down)
		        {if(counter>-9) counter--;       	        	        
	        }

	 break;
	}
 case lcd_sharp:{if(key==key_one) ISP_SET->lcdplay_status=lcd_sobel;                                               
	                else if(key==key_two) ISP_SET->lcdplay_status=lcd_laplace;
	                else if(key==key_left) ISP_SET->lcdplay_status=lcd_main1;
			     break; } 
 case lcd_sobel:{if(key==key_ok) {SetISP_mode(3);ISP_SET1->mode_filter=2;ISP_SET1->sobel_threshold=765;SET_RESETN(0);        }                                                  //启动中值滤波
	        else if(key==key_left)  {ISP_SET->lcdplay_status=lcd_sharp;ISP_SET->stop=0;}           //返回上一个界面，滤波分界面
                   else if(key==key_right)     ISP_SET->stop=!(ISP_SET->read_stop) ;    //暂停启动
	
	        break;}			       

case lcd_laplace:{if(key==key_ok) {SetISP_mode(3);ISP_SET1->mode_filter=3;ISP_SET1->radio=40;SET_RESETN(0);        }                                                  //启动中值滤波
	        else if(key==key_left)  {ISP_SET->lcdplay_status=lcd_sharp;ISP_SET->stop=0;}           //返回上一个界面，滤波分界面
                   else if(key==key_right)     ISP_SET->stop=!(ISP_SET->read_stop) ;    //暂停启动
	
	        break;}
			     
	
 case lcd_sa: {
                    if(key==key_ok) {SetISP_mode(4);SET_SA(counter);SetSEG7(counter);SET_RESETN(0);         }                                                  
	        else if(key==key_left)  {ISP_SET->lcdplay_status=lcd_main2; counter=0;ISP_SET->stop=0;}          //返回上一个界面，主界面
                   else if(key==key_right)      ISP_SET->stop=!(ISP_SET->read_stop);      //暂停启动
                   else if(key==key_up)
{if(counter<9) counter++;
}        
                   else if(key==key_down)
		        {if(counter>-9) counter--;       	        	        
	        }

	 break;
	}                 
	
case lcd_mirror:{if(key==key_one) ISP_SET->lcdplay_status=lcd_night;                 //青夜
	        else if(key==key_two)  ISP_SET->lcdplay_status=lcd_blackgold;                    //黑金
                   else if(key==key_three)      ISP_SET->lcdplay_status=lcd_vintage;          //复古
                   else if(key==key_four)      ISP_SET->lcdplay_status=lcd_chinese_red;            //中国红
                  	else if(key==key_left)  {ISP_SET->lcdplay_status=lcd_main2;ISP_SET->stop=0;}           //返回上一个界面
                     break;}

 case lcd_night:{if(key==key_ok) {SetISP_mode(5);ISP_SET1->mode_mirror=0;SET_RESETN(0);        }                                                  //启动中值滤波
	        else if(key==key_left)  {ISP_SET->lcdplay_status=lcd_mirror;ISP_SET->stop=0;}           //返回上一个界面，滤波分界面
                   else if(key==key_right)     ISP_SET->stop=!(ISP_SET->read_stop) ;    //暂停启动
	
	        break;}   

case lcd_blackgold:{if(key==key_ok) {SetISP_mode(5);ISP_SET1->mode_mirror=1;SET_RESETN(0);        }                                                  //启动中值滤波
	        else if(key==key_left)  {ISP_SET->lcdplay_status=lcd_mirror;ISP_SET->stop=0;}           //返回上一个界面，滤波分界面
                   else if(key==key_right)     ISP_SET->stop=!(ISP_SET->read_stop) ;    //暂停启动
	
	        break;}  
case lcd_vintage:{if(key==key_ok) {SetISP_mode(5);ISP_SET1->mode_mirror=2;SET_RESETN(0);        }                                                  //启动中值滤波
	        else if(key==key_left)  {ISP_SET->lcdplay_status=lcd_mirror;ISP_SET->stop=0;}           //返回上一个界面，滤波分界面
                   else if(key==key_right)     ISP_SET->stop=!(ISP_SET->read_stop) ;    //暂停启动
	
	        break;}  
	        
case lcd_chinese_red:{if(key==key_ok) {SetISP_mode(5);ISP_SET1->mode_mirror=3;SET_RESETN(0);        }                                                  //启动中值滤波
	        else if(key==key_left)  {ISP_SET->lcdplay_status=lcd_mirror;ISP_SET->stop=0;}           //返回上一个界面，滤波分界面
                   else if(key==key_right)     ISP_SET->stop=!(ISP_SET->read_stop) ;    //暂停启动
	
	        break;}  

 case lcd_compare:{if(key==key_one) ISP_SET->lcdplay_status=lcd_wb_vs_demosaic;                
	        else if(key==key_two)  ISP_SET->lcdplay_status=lcd_wb_vs_gamma;                   
                   else if(key==key_three)      ISP_SET->lcdplay_status=lcd_wb_vs_laplace;          
                   else if(key==key_four)      ISP_SET->lcdplay_status=lcd_wb_vs_sa;           
                  	else if(key==key_left)  {ISP_SET->lcdplay_status=lcd_main2;ISP_SET->stop=0;}          
                     break;}  
 case lcd_wb_vs_demosaic:{if(key==key_ok) {SetISP_mode(6);ISP_SET1->mode_compare=0;SET_RESETN(0);        }                                                  //启动中值滤波
	        else if(key==key_left)  {ISP_SET->lcdplay_status=lcd_compare;ISP_SET->stop=0;}           //返回上一个界面，滤波分界面
                   else if(key==key_right)     ISP_SET->stop=!(ISP_SET->read_stop) ;    //暂停启动
	
	        break;} 

 case lcd_wb_vs_gamma:{if(key==key_ok) {SetISP_mode(6);ISP_SET1->mode_compare=1;SET_RESETN(0);        }                                                  //启动中值滤波
	        else if(key==key_left)  {ISP_SET->lcdplay_status=lcd_compare;ISP_SET->stop=0;}           //返回上一个界面，滤波分界面
                   else if(key==key_right)     ISP_SET->stop=!(ISP_SET->read_stop) ;    //暂停启动
	
	        break;} 

case lcd_wb_vs_laplace:{if(key==key_ok) {SetISP_mode(6);ISP_SET1->mode_compare=2;SET_RESETN(0);        }                                                  //启动中值滤波
	        else if(key==key_left)  {ISP_SET->lcdplay_status=lcd_compare;ISP_SET->stop=0;}           //返回上一个界面，滤波分界面
                   else if(key==key_right)     ISP_SET->stop=!(ISP_SET->read_stop) ;    //暂停启动
	
	        break;} 
case lcd_wb_vs_sa:{if(key==key_ok) {SetISP_mode(6);ISP_SET1->mode_compare=3;SET_RESETN(0);        }                                                  //启动中值滤波
	        else if(key==key_left)  {ISP_SET->lcdplay_status=lcd_compare;ISP_SET->stop=0;}           //返回上一个界面，滤波分界面
                   else if(key==key_right)     ISP_SET->stop=!(ISP_SET->read_stop) ;    //暂停启动
	
	        break;} 
	        
	default:break;	
}
ISP_SET->reflash=1;	

SetIRQ_RESET();	 
	 
	
}

	
void TOUCH(void)
{         
         uint16_t data[2];
	uint8_t res,res1;uint16_t x_lcd,y_lcd;
           uint8_t state=0;
	switch(state){
	      case	0:{	res1=find_x_y(data); x_lcd=data[0];y_lcd=data[1];  state=1;           }
	      case 1:{        counter_delay_ms(150);res=find_x_y(data); if(res==0)  state=2;else state=0;                    }
	      case 2:{   
if(res1==1){	SetSEG7(x_lcd);

switch(ISP_SET->read_lcdplay_status){

case lcd_main1:
		{if(x_lcd>=0xb0&&x_lcd<=0x123&&y_lcd>=0x2b&&y_lcd<=0x90) ISP_SET->lcdplay_status=lcd_demosaic;                 //解码
	        else if(x_lcd>=0xb0&&x_lcd<=0x123&&y_lcd>=0xcb&&y_lcd<=0x112)  ISP_SET->lcdplay_status=lcd_wb;           //白平衡分界面
                   else if(x_lcd>=0xb0&&x_lcd<=0x123&&y_lcd>=0x161&&y_lcd<=0x1c1)      ISP_SET->lcdplay_status=lcd_filter;     //滤波分界面
                   else if(x_lcd>=0x29&&x_lcd<=0x90&&y_lcd>=0x2b&&y_lcd<=0x81)      ISP_SET->lcdplay_status=lcd_gamma;     //夜景
                   else if(x_lcd>=0x29&&x_lcd<=0x90&&y_lcd>=0xcb&&y_lcd<=0x112)      ISP_SET->lcdplay_status=lcd_sharp;     //锐化
	        else if(x_lcd>=0x29&&x_lcd<=0x90&&y_lcd>=0x161&&y_lcd<=0x1c1)      ISP_SET->lcdplay_status=lcd_main2;	//ISP_SET->lcdplay_status=lcd_main2;    
                     break;
		}       

	
case lcd_main2:
		{if(x_lcd>=0xb0&&x_lcd<=0x123&&y_lcd>=0x2b&&y_lcd<=0x90) ISP_SET->lcdplay_status=lcd_sa;                 //解码
	        else if(x_lcd>=0xb0&&x_lcd<=0x123&&y_lcd>=0xcb&&y_lcd<=0x112)  ISP_SET->lcdplay_status=lcd_mirror;           //白平衡分界面
                   else if(x_lcd>=0xb0&&x_lcd<=0x123&&y_lcd>=0x161&&y_lcd<=0x1c1)      ISP_SET->lcdplay_status=lcd_compare;     //滤波分界面
                   else if(x_lcd>=0x29&&x_lcd<=0x90&&y_lcd>=0x2b&&y_lcd<=0x81)      { if(indexf==1){indexf=0;filename="0:day.bin";}else {indexf=1;filename="0:night.bin";}SET_RESETN(0);} //文件切换
                      else if(x_lcd>=0x29&&x_lcd<=0x90&&y_lcd>=0xcb&&y_lcd<=0x112)   {ISP_SET->lcdplay_status=lcd_main1; SetISP_mode(7);SET_RESETN(0);    } 
	        else if(x_lcd>=0x29&&x_lcd<=0x90&&y_lcd>=0x161&&y_lcd<=0x1c1)      ISP_SET->lcdplay_status=lcd_main1;	//ISP_SET->lcdplay_status=lcd_main1;    
                     break;
		}   	
	
	
case lcd_demosaic: {if(x_lcd>=0x8&&x_lcd<=0x68&&y_lcd>=10&&y_lcd<=0x90) {SetISP_mode(0);SET_RESETN(0);         }                                       //启动中
	        else if(x_lcd>=0x8&&x_lcd<=0x68&&y_lcd>=0x147&&y_lcd<=0x1d7)  {ISP_SET->lcdplay_status=lcd_main1;ISP_SET->stop=0;}           //返回上一个界面，滤波分界面
                   else if(x_lcd>=0x8&&x_lcd<=0x68&&y_lcd>=0xa0&&y_lcd<=0x120)      {ISP_SET->stop=!(ISP_SET->read_stop); }     //暂停启动
			     break; }  


case lcd_wb: {if(x_lcd>0x66&&x_lcd<=0x130&&y_lcd>=0x09&&y_lcd<=0xba) ISP_SET->lcdplay_status=lcd_wb_classic;                                                //经典白平衡
	                else if(x_lcd>=0xc1&&x_lcd<=0x136&&y_lcd>=0x114&&y_lcd<=0x1d0)  ISP_SET->lcdplay_status=lcd_wb_user; 
	                else if(x_lcd>0x06&&x_lcd<=0x57&&y_lcd>=0x143&&y_lcd<=0x1db) ISP_SET->lcdplay_status=lcd_main1;  //返回主界面
			     break; } 

			     
case lcd_wb_classic:{if(x_lcd>=0xc6&&x_lcd<=0x127&&y_lcd>=0x29&&y_lcd<=0x6f) ISP_SET->lcdplay_status=lcd_wb_soft;                                                //柔和
	        else if(x_lcd>=0xc6&&x_lcd<=0x12c&&y_lcd>=0xcd&&y_lcd<=0x118)  ISP_SET->lcdplay_status=lcd_wb_netural;           //中性
                   else if(x_lcd>=0xc6&&x_lcd<=0x12c&&y_lcd>=0x160&&y_lcd<=0x1b7)     ISP_SET->lcdplay_status=lcd_wb_colorful;     //鲜艳
	        else if(x_lcd>0x06&&x_lcd<=0x57&&y_lcd>=0x143&&y_lcd<=0x1db)	ISP_SET->lcdplay_status=lcd_wb;      //返回主界面  
		       break; }				     
			     
case lcd_wb_soft:{if(x_lcd>=0x8&&x_lcd<=0x68&&y_lcd>=10&&y_lcd<=0x90) {SetISP_mode(1);SET_wb_soft();SET_RESETN(0);         }                                                  
	        else if(x_lcd>=0x8&&x_lcd<=0x68&&y_lcd>=0x147&&y_lcd<=0x1d7)  {ISP_SET->lcdplay_status=lcd_wb_classic;ISP_SET->stop=0;}           //返回上一个界面，主界面
                   else if(x_lcd>=0x8&&x_lcd<=0x68&&y_lcd>=0xa0&&y_lcd<=0x120)      ISP_SET->stop=!(ISP_SET->read_stop);      //暂停启动
	 break;
	}    	


case lcd_wb_netural:{if(x_lcd>=0x8&&x_lcd<=0x68&&y_lcd>=10&&y_lcd<=0x90) {SetISP_mode(1);SET_wb_netural();SET_RESETN(0);         }                                                
	        else if(x_lcd>=0x8&&x_lcd<=0x68&&y_lcd>=0x147&&y_lcd<=0x1d7) {ISP_SET->lcdplay_status=lcd_wb_classic;ISP_SET->stop=0;}           //返回上一个界面，主界面
                   else if(x_lcd>=0x8&&x_lcd<=0x68&&y_lcd>=0xa0&&y_lcd<=0x120)      ISP_SET->stop=!(ISP_SET->read_stop);   //暂停启动
	break;
	}  	

case lcd_wb_colorful:{if(x_lcd>=0x8&&x_lcd<=0x68&&y_lcd>=10&&y_lcd<=0x90) {SetISP_mode(1);SET_wb_colorful();SET_RESETN(0);         }                                                 
	        else if(x_lcd>=0x8&&x_lcd<=0x68&&y_lcd>=0x147&&y_lcd<=0x1d7)  {ISP_SET->lcdplay_status=lcd_wb_classic;ISP_SET->stop=0;}           //返回上一个界面，主界面
                   else if(x_lcd>=0x8&&x_lcd<=0x68&&y_lcd>=0xa0&&y_lcd<=0x120)     ISP_SET->stop=!(ISP_SET->read_stop);   //暂停启动
	break;
	}  		
case lcd_wb_user:            {
                    if(x_lcd>=0x8&&x_lcd<=0x68&&y_lcd>=10&&y_lcd<=0x90) {SetISP_mode(1);SET_wb_user(counter);SET_RESETN(0);         }                                                  
	        else if(x_lcd>=0x8&&x_lcd<=0x68&&y_lcd>=0x147&&y_lcd<=0x1d7)  {ISP_SET->lcdplay_status=lcd_wb; counter=0;ISP_SET->stop=0;}          //返回上一个界面，主界面
                   else if(x_lcd>=0x8&&x_lcd<=0x68&&y_lcd>=0xa0&&y_lcd<=0x120)      ISP_SET->stop=!(ISP_SET->read_stop);      //暂停启动
                   else if(x_lcd>=0xa0&&x_lcd<=0x110&&y_lcd>=0x50&&y_lcd<=0xc0)
{if(counter<9) counter++;
}
	        
	        
	        
                   else if(x_lcd>=0xa0&&x_lcd<=0x110&&y_lcd>=0x10a&&y_lcd<=0x185)
		        {if(counter>-9) counter--;       	        	        
	        }

	 break;
	}  		

case  lcd_filter:
		{if(x_lcd>=0xc1&&x_lcd<=0x136&&y_lcd>=0x20&&y_lcd<=0xd0) ISP_SET->lcdplay_status=lcd_gauss;                              //滤波界面选择高斯滤波
	        else if(x_lcd>=0xc1&&x_lcd<=0x136&&y_lcd>=0x114&&y_lcd<=0x1d0)  ISP_SET->lcdplay_status=lcd_median;           //中值滤波
		else if(x_lcd>0x06&&x_lcd<=0x57&&y_lcd>=0x143&&y_lcd<=0x1db)  ISP_SET->lcdplay_status=lcd_main1;           //返回	
		break; }	




case lcd_gauss:{if(x_lcd>=0x8&&x_lcd<=0x68&&y_lcd>=10&&y_lcd<=0x90) {SetISP_mode(3);ISP_SET1->mode_filter=0;SET_RESETN(0);         }                                               //启动高斯滤波
	        else if(x_lcd>=0x8&&x_lcd<=0x68&&y_lcd>=0x147&&y_lcd<=0x1d7)  {ISP_SET->lcdplay_status=lcd_filter;ISP_SET->stop=0;}           //返回上一个界面，滤波分界面
                   else if(x_lcd>=0x8&&x_lcd<=0x68&&y_lcd>=0xa0&&y_lcd<=0x120)    ISP_SET->stop=!(ISP_SET->read_stop);  //暂停启动
	         break;}		
		
case  lcd_median:{if(x_lcd>=0x8&&x_lcd<=0x68&&y_lcd>=10&&y_lcd<=0x90) {SetISP_mode(3);ISP_SET1->mode_filter=1;SET_RESETN(0);         }                                            //启动中值滤波
	        else if(x_lcd>=0x8&&x_lcd<=0x68&&y_lcd>=0x147&&y_lcd<=0x1d7)  {ISP_SET->lcdplay_status=lcd_filter; ISP_SET->stop=0;}          //返回上一个界面，滤波分界面
                   else if(x_lcd>=0x8&&x_lcd<=0x68&&y_lcd>=0xa0&&y_lcd<=0x120)     ISP_SET->stop=!(ISP_SET->read_stop) ;    //暂停启动
	
	        break;}

case lcd_gamma:{
                    if(x_lcd>=0x8&&x_lcd<=0x68&&y_lcd>=10&&y_lcd<=0x90) {SetISP_mode(2);SetSEG7(counter);SET_Ex(counter);SET_RESETN(0);         }                                                    
	        else if(x_lcd>=0x8&&x_lcd<=0x68&&y_lcd>=0x147&&y_lcd<=0x1d7)  {ISP_SET->lcdplay_status=lcd_main1; counter=0;ISP_SET->stop=0;}          //返回上一个界面，主界面
                   else if(x_lcd>=0x8&&x_lcd<=0x68&&y_lcd>=0xa0&&y_lcd<=0x120)      ISP_SET->stop=!(ISP_SET->read_stop);      //暂停启动
                   else if(x_lcd>=0xa0&&x_lcd<=0x110&&y_lcd>=0x50&&y_lcd<=0xc0)
{if(counter<9) counter++;
}
	        
	        
	        
                   else if(x_lcd>=0xa0&&x_lcd<=0x110&&y_lcd>=0x10a&&y_lcd<=0x185)
		        {if(counter>-9) counter--;       	        	        
	        }

	 break;
	} 


case lcd_sharp:{if(x_lcd>=0xc1&&x_lcd<=0x136&&y_lcd>=0x20&&y_lcd<=0xd0) ISP_SET->lcdplay_status=lcd_sobel;                              //滤波界面选择高斯滤波
	        else if(x_lcd>=0xc1&&x_lcd<=0x136&&y_lcd>=0x114&&y_lcd<=0x1d0)  ISP_SET->lcdplay_status=lcd_laplace;           //中值滤波
		else if(x_lcd>0x06&&x_lcd<=0x57&&y_lcd>=0x143&&y_lcd<=0x1db)  ISP_SET->lcdplay_status=lcd_main1;           //返回	
		break; }	

case lcd_sobel:{if(x_lcd>=0x8&&x_lcd<=0x68&&y_lcd>=10&&y_lcd<=0x90) {SetISP_mode(3);ISP_SET1->mode_filter=2;SET_RESETN(0);         }                                            //启动中值滤波
	        else if(x_lcd>=0x8&&x_lcd<=0x68&&y_lcd>=0x147&&y_lcd<=0x1d7)  {ISP_SET->lcdplay_status=lcd_sharp; ISP_SET->stop=0;}          //返回上一个界面，滤波分界面
                   else if(x_lcd>=0x8&&x_lcd<=0x68&&y_lcd>=0xa0&&y_lcd<=0x120)     ISP_SET->stop=!(ISP_SET->read_stop) ;    //暂停启动
	
	        break;}


case lcd_laplace:{if(x_lcd>=0x8&&x_lcd<=0x68&&y_lcd>=10&&y_lcd<=0x90) {SetISP_mode(3);ISP_SET1->mode_filter=3;SET_RESETN(0);         }                                            //启动中值滤波
	        else if(x_lcd>=0x8&&x_lcd<=0x68&&y_lcd>=0x147&&y_lcd<=0x1d7)  {ISP_SET->lcdplay_status=lcd_sharp; ISP_SET->stop=0;}          //返回上一个界面，滤波分界面
                   else if(x_lcd>=0x8&&x_lcd<=0x68&&y_lcd>=0xa0&&y_lcd<=0x120)     ISP_SET->stop=!(ISP_SET->read_stop) ;    //暂停启动
	
	        break;}

case lcd_sa:{
                    if(x_lcd>=0x8&&x_lcd<=0x68&&y_lcd>=10&&y_lcd<=0x90) {SetISP_mode(4);SET_SA(counter);SetSEG7(counter);SET_RESETN(0);         }                                                     
	        else if(x_lcd>=0x8&&x_lcd<=0x68&&y_lcd>=0x147&&y_lcd<=0x1d7)  {ISP_SET->lcdplay_status=lcd_main2; counter=0;ISP_SET->stop=0;}          //返回上一个界面，主界面
                   else if(x_lcd>=0x8&&x_lcd<=0x68&&y_lcd>=0xa0&&y_lcd<=0x120)      ISP_SET->stop=!(ISP_SET->read_stop);      //暂停启动
                   else if(x_lcd>=0xa0&&x_lcd<=0x110&&y_lcd>=0x50&&y_lcd<=0xc0)
{if(counter<9) counter++;
}
	        
	        
	        
                   else if(x_lcd>=0xa0&&x_lcd<=0x110&&y_lcd>=0x10a&&y_lcd<=0x185)
		        {if(counter>-9) counter--;       	        	        
	        }

	 break;
	} 	        
default:break;	
	
case lcd_mirror:
		{if(x_lcd>=0xb0&&x_lcd<=0x123&&y_lcd>=0x2b&&y_lcd<=0x90) ISP_SET->lcdplay_status=lcd_night;                 //解码
	        else if(x_lcd>=0xb0&&x_lcd<=0x123&&y_lcd>=0xcb&&y_lcd<=0x112)  ISP_SET->lcdplay_status=lcd_blackgold;           //白平衡分界面
                   else if(x_lcd>=0xb0&&x_lcd<=0x123&&y_lcd>=0x161&&y_lcd<=0x1c1)      ISP_SET->lcdplay_status=lcd_vintage;     //滤波分界面
                   else if(x_lcd>=0x29&&x_lcd<=0x90&&y_lcd>=0x2b&&y_lcd<=0x81)      ISP_SET->lcdplay_status=lcd_chinese_red;     //夜景
                       else if(x_lcd>0x06&&x_lcd<=0x57&&y_lcd>=0x143&&y_lcd<=0x1db) ISP_SET->lcdplay_status=lcd_main2;  //返回主界面
                     break;
		} 	
	
case lcd_night:{if(x_lcd>=0x8&&x_lcd<=0x68&&y_lcd>=10&&y_lcd<=0x90) {SetISP_mode(5);ISP_SET1->mode_mirror=0;SET_RESETN(0);        }                                           //启动中值滤波
	        else if(x_lcd>=0x8&&x_lcd<=0x68&&y_lcd>=0x147&&y_lcd<=0x1d7)  {ISP_SET->lcdplay_status=lcd_mirror; ISP_SET->stop=0;}          //返回上一个界面，滤波分界面
                   else if(x_lcd>=0x8&&x_lcd<=0x68&&y_lcd>=0xa0&&y_lcd<=0x120)     ISP_SET->stop=!(ISP_SET->read_stop) ;    //暂停启动
	
	        break;}	




case lcd_blackgold:{if(x_lcd>=0x8&&x_lcd<=0x68&&y_lcd>=10&&y_lcd<=0x90) {SetISP_mode(5);ISP_SET1->mode_mirror=1;SET_RESETN(0);        }                                           //启动中值滤波
	        else if(x_lcd>=0x8&&x_lcd<=0x68&&y_lcd>=0x147&&y_lcd<=0x1d7)  {ISP_SET->lcdplay_status=lcd_mirror; ISP_SET->stop=0;}          //返回上一个界面，滤波分界面
                   else if(x_lcd>=0x8&&x_lcd<=0x68&&y_lcd>=0xa0&&y_lcd<=0x120)     ISP_SET->stop=!(ISP_SET->read_stop) ;    //暂停启动
	
	        break;}       
case lcd_vintage:{if(x_lcd>=0x8&&x_lcd<=0x68&&y_lcd>=10&&y_lcd<=0x90) {SetISP_mode(5);ISP_SET1->mode_mirror=2;SET_RESETN(0);        }                                           //启动中值滤波
	        else if(x_lcd>=0x8&&x_lcd<=0x68&&y_lcd>=0x147&&y_lcd<=0x1d7)  {ISP_SET->lcdplay_status=lcd_mirror; ISP_SET->stop=0;}          //返回上一个界面，滤波分界面
                   else if(x_lcd>=0x8&&x_lcd<=0x68&&y_lcd>=0xa0&&y_lcd<=0x120)     ISP_SET->stop=!(ISP_SET->read_stop) ;    //暂停启动
	
	        break;} 

case lcd_chinese_red:{if(x_lcd>=0x8&&x_lcd<=0x68&&y_lcd>=10&&y_lcd<=0x90) {SetISP_mode(5);ISP_SET1->mode_mirror=3;SET_RESETN(0);        }                                           //启动中值滤波
	        else if(x_lcd>=0x8&&x_lcd<=0x68&&y_lcd>=0x147&&y_lcd<=0x1d7)  {ISP_SET->lcdplay_status=lcd_mirror; ISP_SET->stop=0;}          //返回上一个界面，滤波分界面
                   else if(x_lcd>=0x8&&x_lcd<=0x68&&y_lcd>=0xa0&&y_lcd<=0x120)     ISP_SET->stop=!(ISP_SET->read_stop) ;    //暂停启动
	
	        break;} 	
case lcd_compare:{if(x_lcd>=0xb0&&x_lcd<=0x123&&y_lcd>=0x2b&&y_lcd<=0x90) ISP_SET->lcdplay_status=lcd_wb_vs_demosaic;                 //解码
	        else if(x_lcd>=0xb0&&x_lcd<=0x123&&y_lcd>=0xcb&&y_lcd<=0x112)  ISP_SET->lcdplay_status=lcd_wb_vs_gamma;           //白平衡分界面
                   else if(x_lcd>=0xb0&&x_lcd<=0x123&&y_lcd>=0x161&&y_lcd<=0x1c1)      ISP_SET->lcdplay_status=lcd_wb_vs_laplace;     //滤波分界面
                   else if(x_lcd>=0x29&&x_lcd<=0x90&&y_lcd>=0x2b&&y_lcd<=0x81)      ISP_SET->lcdplay_status=lcd_wb_vs_sa;     //夜景
                       else if(x_lcd>0x06&&x_lcd<=0x57&&y_lcd>=0x143&&y_lcd<=0x1db) ISP_SET->lcdplay_status=lcd_main2;  //返回主界面
                     break;
		} 

		
case lcd_wb_vs_demosaic:{if(x_lcd>=0x8&&x_lcd<=0x68&&y_lcd>=10&&y_lcd<=0x90) {SetISP_mode(6);ISP_SET1->mode_compare=0;SET_RESETN(0);        }                                           //启动中值滤波
	        else if(x_lcd>=0x8&&x_lcd<=0x68&&y_lcd>=0x147&&y_lcd<=0x1d7)  {ISP_SET->lcdplay_status=lcd_compare; ISP_SET->stop=0;}          //返回上一个界面，滤波分界面
                   else if(x_lcd>=0x8&&x_lcd<=0x68&&y_lcd>=0xa0&&y_lcd<=0x120)     ISP_SET->stop=!(ISP_SET->read_stop) ;    //暂停启动
	
	        break;} 

case lcd_wb_vs_gamma:{if(x_lcd>=0x8&&x_lcd<=0x68&&y_lcd>=10&&y_lcd<=0x90) {SetISP_mode(6);ISP_SET1->mode_compare=1;SET_RESETN(0);        }                                           //启动中值滤波
	        else if(x_lcd>=0x8&&x_lcd<=0x68&&y_lcd>=0x147&&y_lcd<=0x1d7)  {ISP_SET->lcdplay_status=lcd_compare; ISP_SET->stop=0;}          //返回上一个界面，滤波分界面
                   else if(x_lcd>=0x8&&x_lcd<=0x68&&y_lcd>=0xa0&&y_lcd<=0x120)     ISP_SET->stop=!(ISP_SET->read_stop) ;    //暂停启动
	
	        break;} 	        






case lcd_wb_vs_laplace:{if(x_lcd>=0x8&&x_lcd<=0x68&&y_lcd>=10&&y_lcd<=0x90) {SetISP_mode(6);ISP_SET1->mode_compare=2;SET_RESETN(0);        }                                           //启动中值滤波
	        else if(x_lcd>=0x8&&x_lcd<=0x68&&y_lcd>=0x147&&y_lcd<=0x1d7)  {ISP_SET->lcdplay_status=lcd_compare; ISP_SET->stop=0;}          //返回上一个界面，滤波分界面
                   else if(x_lcd>=0x8&&x_lcd<=0x68&&y_lcd>=0xa0&&y_lcd<=0x120)     ISP_SET->stop=!(ISP_SET->read_stop) ;    //暂停启动
	
	        break;}

case lcd_wb_vs_sa:{if(x_lcd>=0x8&&x_lcd<=0x68&&y_lcd>=10&&y_lcd<=0x90) {SetISP_mode(6);ISP_SET1->Sa=0;ISP_SET1->mode_compare=3;SET_RESETN(0);        }                                           //启动中值滤波
	        else if(x_lcd>=0x8&&x_lcd<=0x68&&y_lcd>=0x147&&y_lcd<=0x1d7)  {ISP_SET->lcdplay_status=lcd_compare; ISP_SET->stop=0;}          //返回上一个界面，滤波分界面
                   else if(x_lcd>=0x8&&x_lcd<=0x68&&y_lcd>=0xa0&&y_lcd<=0x120)     ISP_SET->stop=!(ISP_SET->read_stop) ;    //暂停启动
	
	        break;}	        
}	
ISP_SET->reflash=1;
LCD ->initial_done=0;
}                         
	      
	      
	      
	      
	      
	    break;  }
default:break;	      
	}
           		
	

SetIRQ_RESET();
	

}
uint16_t dtaa=0;

void Nec(void)
{dtaa++;
uint16_t data;
data=GET_NEC_DATA();
SetSEG7(data);	
switch(ISP_SET->read_lcdplay_status)
{
	case lcd_main1:
		{if(data==ONE) ISP_SET->lcdplay_status=lcd_demosaic;                 //解码
	        else if(data==TWO)  ISP_SET->lcdplay_status=lcd_wb;                    //白平衡分界面
                   else if(data==THREE)      ISP_SET->lcdplay_status=lcd_filter;          //滤波分界面
                   else if(data==FOUR)      ISP_SET->lcdplay_status=lcd_gamma;            //夜景
                   else if(data==FIVE)      ISP_SET->lcdplay_status=lcd_sharp;            //锐化
	       	else if(data==RIGHT)    ISP_SET->lcdplay_status=lcd_main2;            //跳到右界面lcd_main2	
                     break;
                    }
		
	case lcd_main2:        
	        {if(data==ONE) ISP_SET->lcdplay_status=lcd_sa;                          //饱和度
	        else if(data==TWO)  ISP_SET->lcdplay_status=lcd_mirror;                    //滤镜
                   else if(data==THREE)      ISP_SET->lcdplay_status=lcd_compare;          //分屏
                   else if(data==FOUR)       { if(indexf==1){indexf=0;filename="0:day.bin";}else {indexf=1;filename="0:night.bin";}SET_RESETN(0);} //文件切换
	          else if(data==FIVE)      {ISP_SET->lcdplay_status=lcd_main1; SetISP_mode(7);SET_RESETN(0);    }                                                                                              
	       	else if(data==LEFT)    ISP_SET->lcdplay_status=lcd_main1;            //lcd_main1	
                     break;
                    }  
	
	case lcd_demosaic:    {if(data==OK) {SetISP_mode(0);SET_RESETN(0);         }                                       //启动中值滤波
	        else if(data==LEFT)  {ISP_SET->lcdplay_status=lcd_main1; ISP_SET->stop=0;}          //返回上一个界面，滤波分界面
                   else if(data==RIGHT)      ISP_SET->stop=!(ISP_SET->read_stop);      //暂停启动
			     break; }      
	        
	case lcd_wb:
		{if(data==ONE) ISP_SET->lcdplay_status=lcd_wb_classic;                                               
	                else if(data==TWO) ISP_SET->lcdplay_status=lcd_wb_user;
	                else if(data==LEFT) ISP_SET->lcdplay_status=lcd_main1;
			     break; } 
           case lcd_wb_classic:
		{if(data==ONE) ISP_SET->lcdplay_status=lcd_wb_soft;                                                //启动中值滤波
	        else if(data==TWO)  ISP_SET->lcdplay_status=lcd_wb_netural;           //返回上一个界面，滤波分界面
                   else if(data==THREE)     ISP_SET->lcdplay_status=lcd_wb_colorful;     //暂停启动
	        else if(data==LEFT)	ISP_SET->lcdplay_status=lcd_wb;        
		       break; }	
		
      case lcd_wb_soft:{if(data==OK) {SetISP_mode(1);SET_wb_soft();SET_RESETN(0);         }                                                  //启动gamma夜景
	        else if(data==LEFT)  {ISP_SET->lcdplay_status=lcd_wb_classic; ISP_SET->stop=0;}          //返回上一个界面，主界面
                   else if(data==RIGHT)      ISP_SET->stop=!(ISP_SET->read_stop);      //暂停启动
	 break;
	}     		        
	case lcd_wb_netural:{if(data==OK) {SetISP_mode(1);SET_wb_netural();SET_RESETN(0);         }                                                 //启动gamma夜景
	        else if(data==LEFT)  {ISP_SET->lcdplay_status=lcd_wb_classic;ISP_SET->stop=0;}           //返回上一个界面，主界面
                   else if(data==RIGHT)      ISP_SET->stop=!(ISP_SET->read_stop);   //暂停启动
	break;
	}  
           case lcd_wb_colorful:{if(data==OK) {SetISP_mode(1);SET_wb_colorful();SET_RESETN(0);         }                                                 //启动gamma夜景
	        else if(data==LEFT)  {ISP_SET->lcdplay_status=lcd_wb_classic;ISP_SET->stop=0;}           //返回上一个界面，主界面
                   else if(data==RIGHT)      ISP_SET->stop=!(ISP_SET->read_stop);   //暂停启动
	break;
	}  	
	case lcd_wb_user:            {
                    if(data==OK) {SetISP_mode(1);SetSEG7(counter);SET_wb_user(counter);SET_RESETN(0);         }                                                  
	        else if(data==LEFT)  {ISP_SET->lcdplay_status=lcd_wb; counter=0;ISP_SET->stop=0;}          //返回上一个界面，主界面
                   else if(data==RIGHT)      ISP_SET->stop=!(ISP_SET->read_stop);      //暂停启动
                   else if(data==UP)
{if(counter<9) counter++;
}        
                   else if(data==DOWN)
		        {if(counter>-9) counter--;       	        	        
	        }

	 break;
	}

  case  lcd_filter:
		{if(data==ONE) ISP_SET->lcdplay_status=lcd_gauss;                              //滤波界面选择高斯滤波
	        else if(data==TWO)  ISP_SET->lcdplay_status=lcd_median;           //中值滤波
		else if(data==LEFT)  ISP_SET->lcdplay_status=lcd_main1;           //中值滤波	
	                  break; }

case lcd_gauss:{if(data==OK) {SetISP_mode(3);ISP_SET1->mode_filter=0;SET_RESETN(0);         }                                                //启动高斯滤波
	        else if(data==LEFT)  {ISP_SET->lcdplay_status=lcd_filter;ISP_SET->stop=0;}           //返回上一个界面，滤波分界面
                   else if(data==RIGHT)     ISP_SET->stop=!(ISP_SET->read_stop);  //暂停启动
	         break;}

	
	case  lcd_median:{if(data==OK) {SetISP_mode(3);ISP_SET1->mode_filter=1;SET_RESETN(0);         }                                                  //启动中值滤波
	        else if(data==LEFT)  {ISP_SET->lcdplay_status=lcd_filter;ISP_SET->stop=0;}           //返回上一个界面，滤波分界面
                   else if(data==RIGHT)     ISP_SET->stop=!(ISP_SET->read_stop) ;    //暂停启动
	
	        break;}
			       
 case  lcd_gamma: {
                    if(data==OK) {SetISP_mode(2);SetSEG7(counter);SET_Ex(counter);SET_RESETN(0);         }                                                  
	        else if(data==LEFT)  {ISP_SET->lcdplay_status=lcd_main1; counter=0;ISP_SET->stop=0;}          //返回上一个界面，主界面
                   else if(data==RIGHT)      ISP_SET->stop=!(ISP_SET->read_stop);      //暂停启动
                   else if(data==UP)
{if(counter<9) counter++;
}        
                   else if(data==DOWN)
		        {if(counter>-9) counter--;       	        	        
	        }

	 break;
	}
 case lcd_sharp:{if(data==ONE) ISP_SET->lcdplay_status=lcd_sobel;                                               
	                else if(data==TWO) ISP_SET->lcdplay_status=lcd_laplace;
	                else if(data==LEFT) ISP_SET->lcdplay_status=lcd_main1;
			     break; } 
 case lcd_sobel:{if(data==OK) {SetISP_mode(3);ISP_SET1->mode_filter=2;ISP_SET1->sobel_threshold=765;SET_RESETN(0);        }                                                  //启动中值滤波
	        else if(data==LEFT)  {ISP_SET->lcdplay_status=lcd_sharp;ISP_SET->stop=0;}           //返回上一个界面，滤波分界面
                   else if(data==RIGHT)     ISP_SET->stop=!(ISP_SET->read_stop) ;    //暂停启动
	
	        break;}			       

case lcd_laplace:{if(data==OK) {SetISP_mode(3);ISP_SET1->mode_filter=3;ISP_SET1->radio=40;SET_RESETN(0);        }                                                  //启动中值滤波
	        else if(data==LEFT)  {ISP_SET->lcdplay_status=lcd_sharp;ISP_SET->stop=0;}           //返回上一个界面，滤波分界面
                   else if(data==RIGHT)     ISP_SET->stop=!(ISP_SET->read_stop) ;    //暂停启动
	
	        break;}
			     
	
 case lcd_sa: {
                    if(data==OK) {SetISP_mode(4);SET_SA(counter);ISP_SET1->Ex=50;  SetSEG7(counter);SET_RESETN(0);         }                                                  
	        else if(data==LEFT)  {ISP_SET->lcdplay_status=lcd_main2; counter=0;ISP_SET->stop=0;}          //返回上一个界面，主界面
                   else if(data==RIGHT)      ISP_SET->stop=!(ISP_SET->read_stop);      //暂停启动
                   else if(data==UP)
{if(counter<9) counter++;
}        
                   else if(data==DOWN)
		        {if(counter>-9) counter--;       	        	        
	        }

	 break;
	}                 
	
case lcd_mirror:{if(data==ONE) ISP_SET->lcdplay_status=lcd_night;                 //青夜
	        else if(data==TWO)  ISP_SET->lcdplay_status=lcd_blackgold;                    //黑金
                   else if(data==THREE)      ISP_SET->lcdplay_status=lcd_vintage;          //复古
                   else if(data==FOUR)      ISP_SET->lcdplay_status=lcd_chinese_red;            //中国红
                  	else if(data==LEFT)  {ISP_SET->lcdplay_status=lcd_main2;ISP_SET->stop=0;}           //返回上一个界面
                     break;}

 case lcd_night:{if(data==OK) {SetISP_mode(5);ISP_SET1->mode_mirror=0;SET_RESETN(0);        }                                                  //启动中值滤波
	        else if(data==LEFT)  {ISP_SET->lcdplay_status=lcd_mirror;ISP_SET->stop=0;}           //返回上一个界面，滤波分界面
                   else if(data==RIGHT)     ISP_SET->stop=!(ISP_SET->read_stop) ;    //暂停启动
	
	        break;}   

case lcd_blackgold:{if(data==OK) {SetISP_mode(5);ISP_SET1->mode_mirror=1;SET_RESETN(0);        }                                                  //启动中值滤波
	        else if(data==LEFT)  {ISP_SET->lcdplay_status=lcd_mirror;ISP_SET->stop=0;}           //返回上一个界面，滤波分界面
                   else if(data==RIGHT)     ISP_SET->stop=!(ISP_SET->read_stop) ;    //暂停启动
	
	        break;}  
case lcd_vintage:{if(data==OK) {SetISP_mode(5);ISP_SET1->mode_mirror=2;SET_RESETN(0);        }                                                  //启动中值滤波
	        else if(data==LEFT)  {ISP_SET->lcdplay_status=lcd_mirror;ISP_SET->stop=0;}           //返回上一个界面，滤波分界面
                   else if(data==RIGHT)     ISP_SET->stop=!(ISP_SET->read_stop) ;    //暂停启动
	
	        break;}  
	        
case lcd_chinese_red:{if(data==OK) {SetISP_mode(5);ISP_SET1->mode_mirror=3;SET_RESETN(0);        }                                                  //启动中值滤波
	        else if(data==LEFT)  {ISP_SET->lcdplay_status=lcd_mirror;ISP_SET->stop=0;}           //返回上一个界面，滤波分界面
                   else if(data==RIGHT)     ISP_SET->stop=!(ISP_SET->read_stop) ;    //暂停启动
	
	        break;}  

 case lcd_compare:{if(data==ONE) ISP_SET->lcdplay_status=lcd_wb_vs_demosaic;                
	        else if(data==TWO)  ISP_SET->lcdplay_status=lcd_wb_vs_gamma;                   
                   else if(data==THREE)      ISP_SET->lcdplay_status=lcd_wb_vs_laplace;          
                   else if(data==FOUR)      ISP_SET->lcdplay_status=lcd_wb_vs_sa;           
                  	else if(data==LEFT)  {ISP_SET->lcdplay_status=lcd_main2;ISP_SET->stop=0;}          
                     break;}  
 case lcd_wb_vs_demosaic:{if(data==OK) {SetISP_mode(6);ISP_SET1->mode_compare=0;SET_RESETN(0);        }                                                  //启动中值滤波
	        else if(data==LEFT)  {ISP_SET->lcdplay_status=lcd_compare;ISP_SET->stop=0;}           //返回上一个界面，滤波分界面
                   else if(data==RIGHT)     ISP_SET->stop=!(ISP_SET->read_stop) ;    //暂停启动
	
	        break;} 

 case lcd_wb_vs_gamma:{if(data==OK) {SetISP_mode(6);ISP_SET1->mode_compare=1;SET_RESETN(0);        }                                                  //启动中值滤波
	        else if(data==LEFT)  {ISP_SET->lcdplay_status=lcd_compare;ISP_SET->stop=0;}           //返回上一个界面，滤波分界面
                   else if(data==RIGHT)     ISP_SET->stop=!(ISP_SET->read_stop) ;    //暂停启动
	
	        break;} 

case lcd_wb_vs_laplace:{if(data==OK) {SetISP_mode(6);ISP_SET1->mode_compare=2;SET_RESETN(0);        }                                                  //启动中值滤波
	        else if(data==LEFT)  {ISP_SET->lcdplay_status=lcd_compare;ISP_SET->stop=0;}           //返回上一个界面，滤波分界面
                   else if(data==RIGHT)     ISP_SET->stop=!(ISP_SET->read_stop) ;    //暂停启动
	
	        break;} 
case lcd_wb_vs_sa:{if(data==OK) {SetISP_mode(6);ISP_SET1->mode_compare=3;ISP_SET1->Sa=0;SET_RESETN(0);        }                                                  //启动中值滤波
	        else if(data==LEFT)  {ISP_SET->lcdplay_status=lcd_compare;ISP_SET->stop=0;}           //返回上一个界面，滤波分界面
                   else if(data==RIGHT)     ISP_SET->stop=!(ISP_SET->read_stop) ;    //暂停启动
	
	        break;} 
	        
	default:break;	
}
ISP_SET->reflash=1;
	
	
	
	
SetIRQ_RESET();	
}