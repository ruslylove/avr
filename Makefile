MCU      = atmega328p
F_CPU    = 16000000
SRC      = main.asm
HEX      = main.hex
EEP      = main.eep.hex

# avrdude settings — adjust PROGRAMMER/PORT for your hardware
PROGRAMMER = arduino
PORT       = /dev/tty.usbmodem*
BAUD       = 115200

AVRA_INCLUDE = /opt/homebrew/opt/avra/include/avr

.PHONY: all flash flash-eeprom flash-all clean

all: $(HEX)

$(HEX) $(EEP): $(SRC)
	avra -I $(AVRA_INCLUDE) -o $(HEX) -e $(EEP) $(SRC)

flash: $(HEX)
	avrdude -c $(PROGRAMMER) -p $(MCU) -P $(PORT) -b $(BAUD) -U flash:w:$(HEX):i

flash-eeprom: $(EEP)
	avrdude -c $(PROGRAMMER) -p $(MCU) -P $(PORT) -b $(BAUD) -U eeprom:w:$(EEP):i

flash-all: $(HEX) $(EEP)
	avrdude -c $(PROGRAMMER) -p $(MCU) -P $(PORT) -b $(BAUD) -U flash:w:$(HEX):i -U eeprom:w:$(EEP):i

clean:
	rm -f *.hex *.obj *.cof *.eep.hex
