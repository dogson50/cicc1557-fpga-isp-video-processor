


#include "stdint.h"
#define NEC_BASE 0x4000033C
typedef struct{
    volatile uint32_t data;                    //红外数据
    volatile uint32_t addr;                    //红外地址
}NEC_type;

#define NEC ((NEC_type *)NEC_BASE)

uint16_t GET_NEC_DATA(void);
uint16_t GET_NEC_ADDR(void);

#define ONE 0x6d92
#define TWO 0x6c93
#define THREE 0x33cc
#define FOUR 0x718e
#define FIVE 0x708f
#define SIX 0x37c8
#define SEVEN 0x758a
#define EIGHT 0x748b
#define NINE 0x3bc4
#define ZERO 0x7887
#define UP 0x35ca
#define DOWN 0x2dd2
#define LEFT 0x6699
#define RIGHT 0x3ec1
#define OK 0x31ce