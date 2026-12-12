# Nitro-Racers on a Windows PC, without exporting an executable.
# Downloads Godot 4.7.2 (once) and the latest test version of the game from the "prova-pc" branch
# on GitHub (only when it changed), imports it and starts it. Everything goes in
# %LOCALAPPDATA%\NitroUnderground. Keyboard: WASD drive, Space handbrake, left Shift nitro, arrows move the camera.
$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"  # Invoke-WebRequest is very slow with the progress bar on
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$Repo = "stefanopaglierani/nitro-underground"
$Branch = "prova-pc"
$GodotVersion = "4.7.2-stable"
$Base = Join-Path $env:LOCALAPPDATA "NitroUnderground"
$GodotDir = Join-Path $Base "godot"
$GameDir = Join-Path $Base "gioco"
$ShaFile = Join-Path $Base "versione.txt"
$GodotExe = Join-Path $GodotDir "Godot_v$($GodotVersion)_win64.exe"
$GodotConsole = Join-Path $GodotDir "Godot_v$($GodotVersion)_win64_console.exe"

function Step($text) { Write-Host ""; Write-Host ">> $text" -ForegroundColor Cyan }

New-Item -ItemType Directory -Force -Path $Base | Out-Null

# 1. Godot, once (about 85 MB).
if (-not (Test-Path $GodotExe)) {
    Step "Downloading Godot $GodotVersion (about 85 MB, only the first time)..."
    $zip = Join-Path $Base "godot.zip"
    Invoke-WebRequest "https://github.com/godotengine/godot/releases/download/$GodotVersion/Godot_v$($GodotVersion)_win64.exe.zip" -OutFile $zip
    Expand-Archive $zip -DestinationPath $GodotDir -Force
    Remove-Item $zip
}

# 2. The game, only when the branch has a new commit.
$latest = $null
try {
    $latest = (Invoke-RestMethod "https://api.github.com/repos/$Repo/commits/$Branch" -Headers @{ "User-Agent" = "NitroUnderground" }).sha
} catch {
    Write-Host "Cannot check whether there is a new version: using the one already here." -ForegroundColor Yellow
}
$current = if (Test-Path $ShaFile) { (Get-Content $ShaFile -Raw).Trim() } else { "" }
if ($latest -and $latest -ne $current) {
    Step "Downloading the new version of the game (a few hundred MB, it takes a few minutes)..."
    $zip = Join-Path $Base "gioco.zip"
    Invoke-WebRequest "https://codeload.github.com/$Repo/zip/refs/heads/$Branch" -OutFile $zip
    Step "Estraggo i file..."
    Step "Extracting the files..."
    if (Test-Path $tmp) { Remove-Item $tmp -Recurse -Force }
    Expand-Archive $zip -DestinationPath $tmp -Force
    Remove-Item $zip
    $src = Get-ChildItem $tmp -Directory | Select-Object -First 1
    # Keep the .godot import cache, so unchanged models are not imported again.
    if (Test-Path $GameDir) {
        Get-ChildItem $GameDir -Force | Where-Object { $_.Name -ne ".godot" } | Remove-Item -Recurse -Force
    } else {
        New-Item -ItemType Directory -Force -Path $GameDir | Out-Null
    }
    Get-ChildItem $src.FullName -Force | Move-Item -Destination $GameDir
    Remove-Item $tmp -Recurse -Force
    Step "Preparing models and textures (5-10 minutes the first time, then much less)..."
    & $GodotConsole --headless --path $GameDir --import
    Set-Content $ShaFile $latest
} elseif (-not (Test-Path $GameDir)) {
    throw "The game has not been downloaded yet and GitHub does not answer. Try again in a little while."
}

# 3. Play.
Step "Starting Nitro-Racers..."
Start-Process $GodotExe -ArgumentList @("--path", "`"$GameDir`"") -WorkingDirectory $GameDir
