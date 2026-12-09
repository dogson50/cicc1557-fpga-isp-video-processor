#include <stdint.h>

#define SD_OK 0
#define RES_ERROR 1
#define STA_NOINIT		0x01	/* Drive not initialized */

#define READY_readsectors 0
#define NOTREADY_readsectors 1

#define  CMD0 0
#define  CMD8 1
#define  CMD55_41 2                 
#define  ACMD41 3                  
#define  CMD2 4            
#define  CMD3 5                
#define  CMD7 6                 
#define  CMD55_6 7                 
#define  ACMD6 8 
#define  CMD6 9 
#define  CMD16 10                
#define  WAIT 11                       
#define  CMD17 12                 
#define  CMD18 13                
#define  READING 14                      //sending data state 
#define  CMD12 15                

#define     RWAIT 0               
#define     RDURING  1              
#define     RTAIL    2               
#define     RTIMEOUT 3 

#define UNKNOWN 0     // SD card type
#define  SDv1    1
#define  SDv2    2
#define  SDHCv2  3

#define SD_READ_ERROR 1

#define FIFO_READY 0
#define FIFO_NOT_READY 1

typedef struct{
    volatile uint32_t rstart;                        //0x4000_0000
    volatile uint32_t rsector;                       //0x4000_0004
    volatile uint32_t rsector_count;                 //0x4000_0008
    volatile uint32_t card_stat;                     //0x4000_000c
    volatile uint32_t data_stat;                     //0x4000_0010
    volatile uint32_t card_type;                     //0x4000_0014
    volatile uint32_t FIFO_rdusedw;    	         //0x4000_0018	
    volatile uint32_t FIFO_data;                     //0x4000_001c	
    volatile uint32_t START_addr;                     //0x4000_0020
    volatile uint32_t END_addr;                       //0x4000_0024	
    volatile uint32_t FILE_ENABLE;                     //0x4000_0028   	
}SDIO_type;

#define SDIO_BASE 0x40000000
#define SDIO ((SDIO_type *)SDIO_BASE)

void Setsd_startread(uint32_t sector,uint32_t sector_count);
uint8_t sd_init();
uint8_t sd_readerror();
uint8_t sd_card_type();
uint8_t read_fifo_en();
uint8_t sd_read_disk(uint8_t *pbuf, uint32_t saddr, uint32_t cnt);
uint8_t sd_read_ready();
void SETSTART_addr(uint32_t start_addr);
void SETEND_addr(uint32_t end_addr);
void SETFILE_ENABLE(uint8_t en);

