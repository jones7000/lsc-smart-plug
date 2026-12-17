# Known issue: plug hangs at power-on

Sometimes the plug does not start after power-on: the blue LED stays on, often dim, and WiFi never connects.
Unplugging it for a few seconds usually helps.

## Findings

- Happens with ESPHome 2025.5.2 and 2026.11, so it does not depend on the firmware version.
- The UART log stays empty. The chip hangs before any code runs, so the watchdog and safe mode cannot help.
- A reset via CEN recovers it immediately. Flash, bootloader and firmware are fine.
- On the bench, the hang occurred together with supply voltage drops.

The most likely cause is an unclean reset when the supply ramps up slowly or dips. The BP2525 buck converter has
little headroom. This has not been confirmed inside the plug, because measuring there is dangerous.

## Possible fixes

Only work on the plug while it is disconnected from mains.

1. **Capacitor on CEN:** solder 1-10 µF (start with 4.7 µF, at least 6.3 V) between CEN and GND on the CB2S. The chip then starts only once the supply is stable.
2. **Output capacitor:** replace the 470 µF / 10 V electrolytic capacitor next to the BP2525 with a low-ESR 105 °C type. Check size and polarity.

The firmware also switches the relay on only 5 s after boot (`relay_restore_delay` in `common.yaml`).
This lowers the load during boot but does not prevent the hang itself. Connected devices get power a few seconds later.
