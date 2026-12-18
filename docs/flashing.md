# Flashing via UART

Only needed for the first flash or to recover a plug. An ESP8266 board serves as USB-serial adapter.

> **Warning:** Disconnect the plug from mains. Never connect the UART adapter while the plug is connected to 230 V.

## Wiring

The table and photos show the CB2S. For the T1-2S-NL see [below](#t1-2s-nl-bk7238).

| From | To | Note |
| --- | --- | --- |
| Supply +3.3 V | CB2S **3V3** (back) | not 5 V |
| Supply GND | CB2S **GND** (back) | |
| ESP8266 board GND | CB2S **GND** (back) | common ground |
| ESP8266 board RX | CB2S **RX1** (back) | straight, not crossed |
| ESP8266 board TX | CB2S **TX1** (back) | straight, not crossed |
| ESP8266 board RST | ESP8266 board GND | keeps the ESP8266 silent |
| GND (loose wire) | CB2S **CEN** (front) | tap briefly to reset |

- Use a separate 3.3 V supply (at least 500 mA). The regulator on the ESP8266 board is too weak, so leave its 3V3 pin unconnected.
- RX and TX are not crossed because the board labels are from the ESP8266's point of view.

| CB2S front | CB2S back |
| --- | --- |
| ![CB2S front](../images/BK7231N_front.jpg) | ![CB2S back](../images/BK7231N_back.jpg) |

### T1-2S-NL (BK7238)

The same signals are needed (3V3, GND, RX1 = P10, TX1 = P11, CEN), but the pads are in different places than on the
CB2S. Use the [LibreTiny pinout](https://docs.libretiny.eu/boards/t1-2s/), not the photos above.
Not tested with this project yet.

## Flash

PlatformIO installs ltchiptool on the first `esphome compile`. Your user must be in the `dialout` group.

```sh
LT=~/.platformio/penv/.libretiny/bin/ltchiptool
PORT=/dev/serial/by-id/usb-1a86_USB_Serial-if00-port0
BUILD=.esphome/build/lsc-power-plug-1/.pioenvs/lsc-power-plug-1

$LT flash read -d $PORT bk72xx backup-plug-1.bin    # back up the original firmware
$LT flash write -d $PORT $BUILD/firmware.uf2        # not firmware.ota.uf2
```

For another plug, adjust `lsc-power-plug-1` in `BUILD` and the backup file name. Never flash a CB2S build on a
T1-2S-NL or the other way round.

When ltchiptool prints `Connecting...`, tap CEN to GND for about 0.5 s.

## Troubleshooting

- **`device reports readiness to read but returned no data`:** another program uses the port, or the supply is too weak.
- **Aborts or checksum errors:** use a lower baud rate (`-b 115200`) and short wires.
- **No connection:** check RX/TX, the RST-GND wire on the ESP8266 and the 3.3 V supply.

## Reading the boot log

Only for the CB2S. The T1-2S-NL build has no UART log, because its pins are used by the status LED and the BL0937.

The normal firmware logs on UART2, whose test pad (TX2) tears off easily. `power-plug-1-debug.yaml` logs on UART1
instead, using the same wiring as for flashing. It has no status LED or sensors and is for the bench only.

```sh
esphome compile power-plug-1-debug.yaml
$LT flash write -d $PORT $BUILD/firmware.uf2
picocom -b 115200 $PORT
```

Reset via CEN to see the full log. A normal boot starts with `bk_misc_init_start_type` and connects to WiFi after about 5 s.
Compile and flash `power-plug-1.yaml` again afterwards, as both use the same build folder.
