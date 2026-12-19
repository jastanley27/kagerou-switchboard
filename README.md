# Kagerou Switchboard (SNES Homebrew)

An original Super Nintendo Entertainment System (SNES) tactical railway & telegraph switchboard puzzle game built with `wla-65816`, `wlalink`, and a resident `SPC700` SFX/echo driver.

## Quick Build (Linux / WSL / GitHub Actions)
```bash
make clean && make
```
Output ROM: `build/kagerou_switchboard.sfc` (256 KiB LoROM).

## Controls
- **D-Pad:** Move jack cursor across switch lanes (0-3)
- **A:** Toggle active switch bit
- **B:** Trigger boiler vent SFX
- **Start:** Start run / advance / retry on Fault or Clear
