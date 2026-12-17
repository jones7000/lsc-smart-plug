# LSC Smart Plug

ESPHome firmware for the LSC Smart Connect power plug (Action), based on the BK7231N chip.
Replaces the Tuya cloud firmware with local control through Home Assistant or the built-in web UI.

Based on [wjtje/lsc-smart-connect-esphome](https://github.com/wjtje/lsc-smart-connect-esphome) (MIT).
Changes compared to the original:

- Shared `common.yaml` with one small file per plug
- Works with upstream ESPHome 2026.11+, no external component needed
- Relay state is restored with a delay after boot to reduce the load on the power supply
- Temperature and uptime sensors, debug build for UART logs
- Nix flake with ESPHome

![Opened plug with UART wires](images/lsc-teardown.jpg)

## Features

- Relay control via Home Assistant, web UI or the button on the plug
- Current, voltage, power and energy metering
- Status LED and button can be disabled
- OTA updates and fallback access point

## Hardware

PCB label **WP02GE-F**

| Part | Type | Pins |
| --- | --- | --- |
| WiFi module | Tuya CB2S (BK7231N) | |
| Power metering | BL0937 | SEL P11, CF P26, CF1 P24 |
| Relay | JY32FHN-SH-DC3V-A | P8 |
| LEDs | blue (status), red (relay) | P10, P6 |
| Button | | P7 |

> **Warning:** The power supply is not isolated. The whole PCB is at mains potential while plugged in.
> Never open, touch or measure the plug while it is connected to 230 V.

## Getting started

```sh
cp secrets-example.yaml secrets.yaml    # fill in WiFi and IP addresses
nix develop                             # or install ESPHome 2026.11+ yourself
esphome compile power-plug-1.yaml
```

The first flash is done via UART, see [docs/flashing.md](docs/flashing.md). After that, update over WiFi:

```sh
esphome run power-plug-1.yaml --device <ip>
```

To add a plug, copy a `power-plug-<n>.yaml`, change the names and add its IP to `secrets.yaml`.

## Documentation

- [Flashing via UART and reading the boot log](docs/flashing.md)
- [Known issue: plug hangs at power-on](docs/power-on-hang.md)

## License

The original project is licensed under MIT, see [LICENSE.upstream](LICENSE.upstream).
