; ATmega328P - blink LED on PB5 (Arduino Uno onboard LED)
.include "m328Pdef.inc"

.equ LED_PIN = 5
.equ EEPROM_ADDR = 0x100
.equ VECTOR_TABLE_ADDR = 0x500

.MACRO INIT_STACK
    LDI R16, HIGH(RAMEND)
    OUT SPH, R16
    LDI R16, LOW(RAMEND)
    OUT SPL, R16
.ENDM

.MACRO CHECKSUM_STEP
LPM R16, Z+ ;read next table byte, advance Z
ADD R17, R16 ;add it into the running sum
.ENDM

.MACRO EEPROM_READ ;always reads EEPROM address 0x0000

WAIT_EE:
    SBIC EECR, EEPE ;wait for any earlier write to finish
    RJMP WAIT_EE
    LDI R16, HIGH(EEPROM_ADDR)
    OUT EEARH, R16
    LDI R16, LOW(EEPROM_ADDR)
    OUT EEARL, R16
    SBI EECR, EERE ;trigger the read
    IN @0, EEDR ;@0 = the macro’s parameter (destination register)
.ENDM

.cseg
.org 0x0000
    rjmp reset

reset:
    INIT_STACK
    ldi r16, (1 << LED_PIN)
    out DDRB, r16           ; set PB5 as output
    cbi PORTB, LED_PIN        ; led off

main_loop:

    ldi ZL, LOW(VECTOR_TABLE_ADDR*2) ; point Z to the vector table
    ldi ZH, HIGH(VECTOR_TABLE_ADDR*2)
    clr R17                          ; running sum must start at 0 (GPRs are undefined at reset)

    CHECKSUM_STEP
    CHECKSUM_STEP 
    CHECKSUM_STEP 
    CHECKSUM_STEP 
    CHECKSUM_STEP 
    CHECKSUM_STEP 
    CHECKSUM_STEP 
    CHECKSUM_STEP

    EEPROM_READ R18;

    ADD R17, R18 ; add the checksum from EEPROM
    BRNE checksum_error ; if not zero, checksum error
    SBI PORTB, LED_PIN ; led on
    rjmp main_loop


checksum_error:
    CBI PORTB, LED_PIN ; led off
    rjmp checksum_error ; stay here forever

.org VECTOR_TABLE_ADDR
    .db 8,4,7,5,6,1,2,3 ; vector

.eseg
.org EEPROM_ADDR
    .db 0xDC ; checksum of the vector table
