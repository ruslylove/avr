# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

Bare-metal AVR assembly project targeting the ATmega328P (Arduino Uno's MCU), assembled with `avra`. The entire program lives in `main.asm`.

## Commands

```
make               # assemble main.asm -> main.hex (flash) and main.eep.hex (EEPROM)
make flash         # write flash only via avrdude
make flash-eeprom  # write EEPROM only via avrdude
make flash-all     # write flash + EEPROM in one avrdude call
make clean         # remove build artifacts (*.hex, *.obj, *.cof, *.eep.hex)
```

There is no test suite — verification is by assembling cleanly and flashing to real hardware.

Before flashing, adjust `PROGRAMMER` and `PORT` in the `Makefile` for the target hardware; the defaults assume an Arduino Uno acting as the programmer over USB serial (`PORT = /dev/tty.usbmodem*`).

`AVRA_INCLUDE` in the `Makefile` points at the `avra` device-definition include dir (`m328Pdef.inc` etc.), currently `/opt/homebrew/opt/avra/include/avr` (Homebrew path) — update if `avra` is installed elsewhere.

## Architecture

`main.asm` blinks the onboard LED (PB5) only after validating a checksum over a fixed vector table, otherwise it halts with the LED off:

- `.cseg` program memory: reset vector at `0x0000` jumps to `reset`, which initializes the stack and sets PB5 as an output.
- `main_loop` walks an 8-byte "vector table" placed at `VECTOR_TABLE_ADDR` (`0x500`) via `LPM`, summing the bytes with the `CHECKSUM_STEP` macro.
- `EEPROM_READ` (a macro, not a subroutine — hardcoded to read `EEPROM_ADDR = 0x100`) fetches a stored checksum byte from EEPROM.
- The running sum plus the EEPROM byte must equal zero (mod 256): match -> LED on, loop; mismatch -> jump to `checksum_error`, LED off, spin forever.
- `.eseg` at `EEPROM_ADDR` holds the expected checksum byte (`0xDC`), precomputed to make the running sum zero for the current 8-byte vector table.

Because the checksum is a fixed constant in `.eseg`, **any change to the 8-byte table at `VECTOR_TABLE_ADDR` (`.db 8,4,7,5,6,1,2,3`) requires recomputing and updating the `0xDC` checksum byte in `.eseg`**, or the board will boot with the LED permanently off.
