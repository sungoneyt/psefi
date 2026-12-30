# StarPSX UEFI

This builds a PlayStation 1 emulator as a native x86-64 UEFI application. It
boots from `EFI\BOOT\BOOTX64.EFI`; it does not run PowerShell in firmware.

The emulator uses the open-source
[StarPSX](https://github.com/kaezrr/starpsx) core. Its GPL-3.0 license
is included at `vendor\starpsx-main\LICENSE`. The emulator requires a legally
obtained 512 KiB PlayStation BIOS and a legally obtained raw disc image; neither
is included.

## Build

Install Rust with the `x86_64-unknown-uefi` target, then run this script in
PowerShell. The script uses WSL Ubuntu when its Rust toolchain has the UEFI
target installed; otherwise it builds with Windows Cargo (which requires the
MSVC linker):

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\build.ps1
```

To prepare Rust in WSL, install `rustup` and run
`rustup target add x86_64-unknown-uefi`.
The execution-policy option applies only to this PowerShell process; it does
not change the machine's policy. The result is `EFI\BOOT\BOOTX64.EFI`. The
first build downloads Rust dependencies from crates.io.

## USB layout

Format a USB drive as FAT32, copy `EFI\BOOT\BOOTX64.EFI` to the same path on
the drive, and put these legally obtained files in its root:

```text
SCPH1001.BIN   512 KiB PlayStation BIOS
GAME.BIN       Raw 2352-byte-sector PlayStation BIN image
CARD.MCD       Optional 128 KiB memory card image
KEYBIND.TXT    Optional keyboard mapping overrides
```

If `CARD.MCD` is absent, the emulator starts with a blank card. It writes
changed card data back to `CARD.MCD` when you press Esc to exit. Keep the USB
drive writable. CUE sheets, 2048-byte ISO images, and multi-track discs are not
supported by this UEFI frontend.

The project includes a default `KEYBIND.TXT`; copy it to the USB root next to
`GAME.BIN` and edit its mappings. The file is optional; missing actions keep
their defaults. Use one `ACTION=KEY` mapping per line. Lines starting with
`#` are comments.

```text
# Example: move with WASD and put the face buttons on J/K/U/I
UP=W
LEFT=A
DOWN=S
RIGHT=D
CROSS=J
CIRCLE=K
SQUARE=U
TRIANGLE=I
START=ENTER
SELECT=BACKSPACE
L1=Q
R1=E
L2=1
R2=2
```

Actions are `UP`, `RIGHT`, `DOWN`, `LEFT`, `CROSS`, `CIRCLE`, `SQUARE`,
`TRIANGLE`, `START`, `SELECT`, `L1`, `R1`, `L2`, and `R2`. Keys can be a
single printable ASCII character, `ARROWUP`, `ARROWRIGHT`, `ARROWDOWN`,
`ARROWLEFT`, `ENTER`, `BACKSPACE`, `SPACE`, or a literal `#`. Esc always saves
and exits.

Boot the PC from the USB drive using x86-64 UEFI. Secure Boot may need to be
disabled because this image is not signed. The emulator displays on the UEFI
Graphics Output Protocol and runs at a 60 Hz frame cadence without adding a
second full-frame delay after drawing. To reduce firmware-side CPU work, the
video is software-upscaled by at most 3x rather than always filling high-
resolution displays. The emulation core generates sound samples, but generic
UEFI provides no standard audio-output interface, so this firmware frontend
cannot play them without a hardware-specific audio driver.

This uses StarPSX's emulator core and inherits its current game-compatibility
and accuracy limitations. Firmware implementations also vary in their UEFI
graphics and keyboard support.
