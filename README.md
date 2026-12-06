# LSC Smart Connect - Flash custom ESPHome
* Thanks to Wjtje: https://github.com/wjtje/lsc-smart-connect-esphome/
* https://docs.libretiny.eu/docs/flashing/tools/ltchiptool/
* esphome

# Flashing via UART (ESP8266 as USB-serial bridge)
Only needed for the first flash or to recover a plug that no longer boots. Regular updates are done via OTA (see below).

> ⚠️ Disconnect the plug from mains! Power the CB2S only from the 3.3 V of the ESP8266 board, never connected to 230 V at the same time.

## Prepare ESP8266
The ESP8266 chip itself must stay silent, only its USB-serial chip is used.
* connect **RST to GND** on the ESP8266 board (keeps the chip in reset, most reliable)
* alternative (worked before): set pin D0 to GND and push the reset button on the ESP8266 before flashing

## Wiring

| ESP8266 board | CB2S | Note |
|---|---|---|
| 3V3 | **3V3** (back) | not 5 V! |
| GND | **GND** (back) | |
| RX | **RX1** (back) | straight, not crossed |
| TX | **TX1** (back) | straight, not crossed |
| GND (loose wire) | **CEN** (front) | tap briefly = reset |

RX goes to RX and TX to TX because the board labels are from the ESP8266's point of view: its RX pin is wired to the TX of the USB-serial chip.

<div class="grid" markdown>

![CB2S front](images/BK7231N_front.jpg)
![CB2S back](images/BK7231N_back.jpg)

</div>

## ltchiptool
ltchiptool is installed by PlatformIO with the LibreTiny platform on the first `esphome compile`:
```sh
LT=~/.platformio/penv/.libretiny/bin/ltchiptool
```
The user needs to be in the `dialout` group to access `/dev/ttyUSB0`.

**Reset:** as soon as ltchiptool prints `Connecting...`, tap CEN to GND for ~0.5 s (or briefly disconnect 3V3).

### Backup firmware
```sh
$LT flash read -d /dev/ttyUSB0 bk72xx backup-plug-1.bin
```

### Write firmware
Use the full `firmware.uf2` (not `firmware.ota.uf2`, that one is only for OTA):
```sh
$LT flash write -d /dev/ttyUSB0 .esphome/build/lsc-power-plug-1/.pioenvs/lsc-power-plug-1/firmware.uf2
```

### Troubleshooting
* aborts or checksum errors: retry with a lower baud rate `-b 115200`, use short wires
* no connection at all: RX/TX swapped, ESP8266 not held in reset, or weak 3.3 V supply

### Read boot log
ESPHome logs on UART2 (`logger: hardware_uart: UART2`). Connect ESP8266 **RX to the TX2 test pad** (back) instead of RX1, then:
```sh
picocom -b 115200 /dev/ttyUSB0     # or: $LT -- monitor
```
Power cycle the CB2S to see the full boot log.

### Info of local firmware
```sh
$LT uf2 info .esphome/build/lsc-power-plug-1/.pioenvs/lsc-power-plug-1/firmware.uf2
```
Output (relevant lines):
```sh
I: Family: BK7231N / Beken 7231N
I:  - BOARD: cb2s
I:  - LT_VERSION: 1.14.0
I:  - VERSION: 2026.11.0
I: Partition table:
I:  - app: 0x011000+0x119000 (1.1 MiB)
I:  - download: 0x12A000+0xA6000 (664 KiB)
```
The partition layout is the same as with ESPHome 2025.5.2 / LibreTiny 1.7.0, so OTA updates from the old firmware are fine.

# ESPHome
* default wifi pass: 12345678

# Compile own firmware
Config is split into `common.yaml` (shared) and `power-plug-<n>.yaml` (name + IP).
Requires ESPHome >= 2026.11.0 (contains the LibreTiny pulse_counter fix, the external wjtje component is no longer needed).

* enter dev shell (ESPHome from nixpkgs, pinned in `flake.lock`)
```sh
nix develop
```
* compile
```sh
esphome compile power-plug-1.yaml
```
* copy fw to local folder (`firmware.bin` is the UF2 OTA package)
```sh
cp .esphome/build/lsc-power-plug-1/.pioenvs/lsc-power-plug-1/firmware.bin firmware-lsc-1.bin
```
* flash OTA: upload `firmware-lsc-1.bin` in the device web UI (`http://<ip>/`, OTA Update), or
```sh
esphome upload power-plug-1.yaml --device <ip>
```
* update ESPHome: `nix flake update`
* build and upload directly:
```sh
esphome run power-plug-1.yaml --device <ip>
```