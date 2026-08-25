# AVR ASM Project

Bare-metal AVR assembly project targeting the ATmega328P, assembled with `avra`.

## Build

```
make
```

Produces `main.hex` (flash) and `main.eep.hex` (EEPROM, from the `.eseg` in `main.asm`).

## Flash

Adjust `PROGRAMMER` and `PORT` in the `Makefile` for your hardware (default assumes an
Arduino Uno acting as the programmer over USB serial), then:

```
make flash          # write program memory (flash) only
make flash-eeprom    # write EEPROM only
make flash-all       # write both flash and EEPROM in one avrdude call
```

## Clean

```
make clean
```
