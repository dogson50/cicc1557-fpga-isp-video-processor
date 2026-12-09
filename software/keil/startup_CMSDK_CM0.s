Stack_Size      EQU     0x00000800

                AREA    STACK, NOINIT, READWRITE, ALIGN=4
Stack_Mem       SPACE   Stack_Size
__initial_sp
	
Heap_Size       EQU     0x00000800

                AREA    HEAP, NOINIT, READWRITE, ALIGN=4
__heap_base
Heap_Mem        SPACE   Heap_Size
__heap_limit


                PRESERVE8
                THUMB


; Vector Table Mapped to Address 0 at Reset

                AREA    RESET, DATA, READONLY
                EXPORT  __Vectors

__Vectors     DCD     __initial_sp              ; Top of Stack
                DCD     Reset_Handler             ; Reset Handler
                DCD     0			              ; NMI Handler
                DCD     0				          ; Hard Fault Handler
				DCD     0                         ; Reserved
                DCD     0                         ; Reserved
                DCD     0                         ; Reserved
                DCD     0                         ; Reserved
                DCD     0                         ; Reserved
                DCD     0                         ; Reserved
                DCD     0                         ; Reserved
                DCD     0			              ; SVCall Handler
                DCD     0                         ; Reserved
                DCD     0                         ; Reserved
                DCD     0            			  ; PendSV Handler
                DCD     0          				  ; SysTick Handler	
                DCD     KEY_Handler              ; IRQ0 Handler
				DCD     NEC_Handler                ;IRQ2 NEC   Handler
                DCD     TOUCH_Handler              ;IRQ1 TOUCH Handler

                AREA    |.text|, CODE, READONLY

; Reset Handler

Reset_Handler   PROC
                GLOBAL  Reset_Handler
			  ENTRY
                IMPORT  __main
                  LDR     R0, =__main
			  MOV     R8, R0
                MOV     R9, R8
                BX      R0
                ENDP
 
 ; complete IRQ_Handler function here

KEY_Handler PROC
             EXPORT KEY_Handler            [WEAK]
             IMPORT KEY
             PUSH {R0,R1,R2,LR}
             BL KEY
             POP {R0,R1,R2,PC}
             ENDP
				 


NEC_Handler PROC
             EXPORT NEC_Handler            [WEAK]
             IMPORT Nec
             PUSH {R0,R1,R2,LR}
             BL Nec
             POP {R0,R1,R2,PC}
             ENDP	

TOUCH_Handler PROC
             EXPORT TOUCH_Handler            [WEAK]
             IMPORT TOUCH
             PUSH {R0,R1,R2,LR}
             BL TOUCH
             POP {R0,R1,R2,PC}
             ENDP
				 
			 
				 
 ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;


                ALIGN 4

				IF      :DEF:__MICROLIB

                EXPORT  __initial_sp
                EXPORT  __heap_base
                EXPORT  __heap_limit

                ELSE

                IMPORT  __use_two_region_memory
                EXPORT  __user_initial_stackheap

__user_initial_stackheap 

                LDR     R0, =  Heap_Mem
                LDR     R1, =(Stack_Mem + Stack_Size)
                LDR     R2, = (Heap_Mem +  Heap_Size)
                LDR     R3, = Stack_Mem
                BX      LR
     
                ALIGN 

				ENDIF
					
                END