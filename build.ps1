$ErrorActionPreference = 'Stop'

$builtImage = Join-Path $PSScriptRoot 'bootloader\target\x86_64-unknown-uefi\release\bootx64.efi'
$bootDirectory = Join-Path $PSScriptRoot 'EFI\BOOT'
$bootImage = Join-Path $bootDirectory 'BOOTX64.EFI'

$wslRustReady = $false
if (Get-Command wsl.exe -ErrorAction SilentlyContinue) {
    wsl.exe -e bash -lc '. "$HOME/.cargo/env" 2>/dev/null; rustup target list --installed | grep -qx x86_64-unknown-uefi'
    $wslRustReady = $LASTEXITCODE -eq 0
}

Push-Location $PSScriptRoot
try {
    if ($wslRustReady) {
        Push-Location (Join-Path $PSScriptRoot 'bootloader')
        try {
            wsl.exe -e bash -lc '. "$HOME/.cargo/env"; cargo build --target x86_64-unknown-uefi --release'
        }
        finally {
            Pop-Location
        }
    }
    else {
        cargo build --manifest-path (Join-Path $PSScriptRoot 'bootloader\Cargo.toml') --target x86_64-unknown-uefi --release
    }

    if ($LASTEXITCODE -ne 0) {
        throw "The UEFI build failed with exit code $LASTEXITCODE."
    }

    New-Item -ItemType Directory -Force -Path $bootDirectory | Out-Null
    Copy-Item -LiteralPath $builtImage -Destination $bootImage -Force
    Write-Host "Built UEFI application: $bootImage"
}
finally {
    Pop-Location
}
