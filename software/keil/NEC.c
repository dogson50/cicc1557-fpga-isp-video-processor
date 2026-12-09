#include "stdint.h"
#include "NEC.h"
uint16_t GET_NEC_DATA(void)
{
uint16_t data;
data=NEC->data;
	return data;
}
uint16_t GET_NEC_ADDR(void)
{
uint16_t addr;
addr=NEC->addr;
	return addr;
}

