# LSC Smart Connect - Flash custom ESPHome
* Thanks to Wjtje: https://github.com/wjtje/lsc-smart-connect-esphome/
* https://docs.libretiny.eu/docs/flashing/tools/ltchiptool/
* esphome

## Prepare ESP8266 (as UART Bridge for flashing)
* set pin D0 to GND
* RX -> RX
* TX -> TX

Important: Push reset button on esp8266 before flashing!

## Prepare BK7231N for flashing
* hold pin CEN to GND


<div class="grid" markdown>

![example](images/BK7231N_front.jpg)
![example](images/BK7231N_back.jpg)

</div>


### Read firmware
```sh
ltchiptool flash read bk72xx firmware.bin
```

### Read info of local fw
```sh
ltchiptool uf2 info .esphome/build/lsc-power-plug-1/.pioenvs/lsc-power-plug-1/firmware.uf2
```
Output:
```sh
I: Family: BK7231N / Beken 7231N
I: Tags:
I:  - BOARD: cb2s
I:  - DEVICE_ID: 37c5bbf6
I:  - LT_VERSION: 1.7.0
I:  - FIRMWARE: esphome
I:  - VERSION: 2025.5.2
I:  - BUILD_DATE: 9f544468
I:  - FAL_PTABLE:
I:  - OTA_FORMAT_2: 02
I:  - DEVICE: LibreTiny
I:  - LT_LEGACY_HAS_OTA1: 00
I:  - LT_LEGACY_HAS_OTA2: 01
I:  - OTA_FORMAT_1: 01
I:  - OTA_PART_LIST: 100100
I:  - LT_LEGACY_PART_1: 
I:  - LT_LEGACY_PART_2: download
I:  - OTA_PART_INFO: 100000646f776e6c6f616400
I: Block count: 6075
I: Total binary size: 1554518
I: Partition table:
I:  - app: 0x011000+0x119000 (1.1 MiB)
I:  - download: 0x12A000+0xA6000 (664 KiB)
```


### Write firmware
```
ltchiptool flash write firmware.uf2
```

# ESPHome
* default wifi pass: 12345678

# Compile own firmware
* adjust config yaml and compile
```
esphome compile power-plug-js-1.yaml
```
* copy fw to local folder
```
cp .esphome/build/lsc-power-plug-1/.pioenvs/lsc-power-plug-1/firmware.bin firmware-lsc-1.bin
```
* flash OTA
