# Starts a packed game on a real Windows, for `look.yml`: does it come up, does it hear what is typed, and does it say so when it
# crashes? GitHub's Windows has no graphics card, so Chrome's driver draws, which needs none.
$ErrorActionPreference = "Stop"
Set-Location played
$driver = Get-ChildItem "C:\Program Files\Google\Chrome\Application\*\vk_swiftshader_icd.json" | Select-Object -First 1
# From the registry: whoever loads the driver hears no variable of an administrator's program.
$drivers = "HKLM:\SOFTWARE\Khronos\Vulkan\Drivers"
New-Item -Force -Path $drivers | Out-Null
New-ItemProperty -Force -Path $drivers -Name $driver.FullName -Value 0 -PropertyType DWord | Out-Null
Copy-Item (Join-Path $driver.DirectoryName "vulkan-1.dll") .
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
$keys = New-Object -ComObject WScript.Shell

function Steps { if (Test-Path small.start.txt) { Get-Content small.start.txt } else { @() } }

function Play($name, $type) {
    Remove-Item small.*.txt -ErrorAction SilentlyContinue
    $game = Start-Process .\small.exe -PassThru
    foreach ($second in 1..60) {
        Start-Sleep 1
        if ($game.HasExited -or (Steps) -contains "the first picture") { break }
    }
    Start-Sleep 4
    foreach ($key in $type) { $keys.SendKeys($key); Start-Sleep 3 }
    $screen = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds
    $seen = New-Object System.Drawing.Bitmap $screen.Width, $screen.Height
    [System.Drawing.Graphics]::FromImage($seen).CopyFromScreen(0, 0, 0, 0, $seen.Size)
    $seen.Save("$PWD\$name.png")
    # As somebody closes it. What the game printed has to stand in its file afterwards.
    Get-Process small -ErrorAction SilentlyContinue | ForEach-Object { $_.CloseMainWindow() | Out-Null }
    if (-not $game.WaitForExit(20000)) { Write-Host "WRONG: it doesn't close"; $script:wrong = $true }
    Get-Process small, luau -ErrorAction SilentlyContinue | Stop-Process -Force
    foreach ($file in Get-ChildItem small.*.txt) {
        Write-Host "== $name, $($file.Name)"
        Get-Content $file | Select-Object -Last 20 | ForEach-Object { Write-Host $_ }
        Copy-Item $file "$name.$($file.Name)"
    }
}

function Right($what, $is) {
    if ($is) { Write-Host "right: $what" } else { Write-Host "WRONG: $what"; $script:wrong = $true }
}

$wrong = $false
Play "plain" @("t", "hallo", "{ENTER}", "e")
$steps = Steps
Right "it comes up at the first try" (($steps -contains "the first picture") -and -not ($steps -match "crash"))
Right "it hears what is typed, and what it says is in its file" ([bool](Get-Content small.said.txt | Select-String "wrote .*hallo, true"))

$env:ANVIL_CRASH = "it asks for the card"
Play "crash" @()
$steps = Steps
Right "a crash stands there with its number and whose it is" ([bool]($steps -match "crash 0xc0000005 in .*small.exe"))
Right "it comes up in the third way" ($steps -contains "the first picture")
if ($wrong) { exit 1 }
