# ================================================
# Software Installation Script v3.1
# Run as Administrator
# ================================================

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$OutputEncoding = [System.Text.Encoding]::UTF8
chcp 65001 | Out-Null

$scriptPath = $PSScriptRoot
$Host.UI.RawUI.WindowTitle = "Software Installer"

Write-Host "[INFO] Starting software installation..." -ForegroundColor Cyan
Write-Host "Path: $scriptPath`n" -ForegroundColor Gray

# ------------------------------------------------
# Check installed software
# ------------------------------------------------

function Is-Installed {

    param (
        [string]$DisplayName
    )

    $installed = Get-ItemProperty `
        "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*" `
        -ErrorAction SilentlyContinue |

        Where-Object {
            $_.DisplayName -like "*$DisplayName*"
        }

    if (-not $installed) {

        $installed = Get-ItemProperty `
            "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*" `
            -ErrorAction SilentlyContinue |

            Where-Object {
                $_.DisplayName -like "*$DisplayName*"
            }
    }

    return $installed -ne $null
}

# ------------------------------------------------
# Install software
# ------------------------------------------------

function Install-Software {

    param (
        [string]$Name,
        [string]$FilePath,
        [string]$Arguments = "",
        [string]$CheckName = ""
    )

    $searchName = $Name

    if ($CheckName -ne "") {
        $searchName = $CheckName
    }

    Write-Host "Checking: $Name" -ForegroundColor Yellow

    if (Is-Installed $searchName) {

        Write-Host "   [OK] Already installed" -ForegroundColor Green
        Write-Host ""
        return
    }

    if (-not (Test-Path $FilePath)) {

        Write-Host "   [ERROR] File not found: $FilePath" -ForegroundColor Red
        Write-Host ""
        return
    }

    Write-Host "   Installing..." -ForegroundColor Yellow

    try {

        # MSI
        if ($FilePath.ToLower().EndsWith(".msi")) {

            $msiArgs = "/i `"$FilePath`" /quiet /qn /norestart"

            $proc = Start-Process `
                -FilePath "msiexec.exe" `
                -ArgumentList $msiArgs `
                -Wait `
                -PassThru
        }
        else {

            $proc = Start-Process `
                -FilePath $FilePath `
                -ArgumentList $Arguments `
                -Wait `
                -PassThru
        }

        if ($proc.ExitCode -eq 0) {

            Write-Host "   [OK] Successfully installed" -ForegroundColor Green
        }
        elseif ($proc.ExitCode -eq 3010) {

            Write-Host "   [OK] Installed. Reboot required." -ForegroundColor Green
        }
        else {

            Write-Host "   [WARN] Exit code: $($proc.ExitCode)" -ForegroundColor Magenta
        }
    }
    catch {

        Write-Host "   [ERROR] $($_.Exception.Message)" -ForegroundColor Red
    }

    Write-Host ""
}

# =====================================================
# INSTALL
# =====================================================

Install-Software `
    -Name "7-Zip" `
    -FilePath "$scriptPath\7zip\7z2301-x64.exe" `
    -Arguments "/S" `
    -CheckName "7-Zip"

Install-Software `
    -Name "Assistant" `
    -FilePath "$scriptPath\assistant_install_6.2-1\assistant_install_6.2-1.exe" `
    -Arguments "/verysilent /norestart"

Install-Software `
    -Name "Chromium-Gost" `
    -FilePath "$scriptPath\Chromium-Gost\chromium-gost-143.0.7499.40-windows-386.msi" `
    -CheckName "Chromium"

Install-Software `
    -Name "LibreOffice" `
    -FilePath "$scriptPath\LibreOffice\LibreOffice_25.2.4_Win_x86-64.msi" `
    -CheckName "LibreOffice"

Install-Software `
    -Name "Notepad++" `
    -FilePath "$scriptPath\Notepad++\npp.8.5.6.Installer.x64.exe" `
    -Arguments "/S" `
    -CheckName "Notepad++"

Install-Software `
    -Name "WebAccessAgent" `
    -FilePath "$scriptPath\WebAccessAgent\WebAccessAgent.ru.exe" `
    -Arguments "/S"

Install-Software `
    -Name "Yandex Browser" `
    -FilePath "$scriptPath\Yandex\Yandex.exe" `
    -Arguments "--silent" `
    -CheckName "Yandex"

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Installation process completed!" -ForegroundColor Green

Pause