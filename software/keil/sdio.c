#include "string.h"
#include "sdio.h"
#include "stdint.h"



void Setsd_startread(uint32_t sector,uint32_t sector_count)	
{ 
	
	SDIO -> rsector=sector;
	SDIO -> rsector_count=sector_count;
	SDIO -> rstart = 0x01;
	
}

uint8_t sd_init()
{ uint32_t card_stat=0;
	while(card_stat<WAIT){card_stat=SDIO -> card_stat;}
	return 0;			
}

uint8_t sd_readerror(){
 uint32_t data_stat=SDIO -> data_stat;
	if(data_stat==RTIMEOUT)
		return SD_READ_ERROR;
	else return 0;
}

uint8_t sd_card_type(){
uint8_t card_type=SDIO -> card_type;
	return card_type; 
}

uint8_t read_fifo_en(){
uint32_t FIFO_rdusedw=0;
while(FIFO_rdusedw<32){FIFO_rdusedw=SDIO ->FIFO_rdusedw;}
return FIFO_READY;
}

uint8_t sd_read_ready(){
uint32_t card_stat=SDIO -> card_stat;
	if(card_stat==WAIT)
		return READY_readsectors;
	else return NOTREADY_readsectors;
}

void SETSTART_addr(uint32_t start_addr){
SDIO -> START_addr=start_addr;
}


void SETEND_addr(uint32_t end_addr){
SDIO -> END_addr=end_addr;
}
void SETFILE_ENABLE(uint8_t en){
SDIO -> FILE_ENABLE=en;
}






uint8_t sd_read_disk(uint8_t *pbuf, uint32_t saddr, uint32_t cnt)
{
uint32_t *tembuff=(uint32_t *)pbuf;	
uint8_t result=NOTREADY_readsectors;
	
while(result!=READY_readsectors){result=sd_read_ready();}

Setsd_startread(saddr,cnt);
uint16_t count = 0;
uint32_t i=0;
while (i<128*cnt)    
    {      uint8_t res=read_fifo_en();
                
            for (count = 0; count < 32; count++) 
            {
                *(tembuff + count) = SDIO->FIFO_data;i++;
	     
            }

            tembuff+= 32;
            
        }
    
return SD_OK;			
}

void norflash_read(uint8_t *pbuf, uint32_t addr, uint16_t datalen)
{
    uint16_t i;
    uint8_t buff[512];
    int saddr;	
    sd_read_disk(buff,saddr, 1);
    
    
    
}

