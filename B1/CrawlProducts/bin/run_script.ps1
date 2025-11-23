<#=====================================================================
  open-vscode.ps1
  Open Visual Studio Code in the current folder.
  If the 'code' command is missing, a GUI folder-picker lets you
  select the VS Code installation folder.
=====================================================================#>

# -------------------------------------------------
# Helper: Show a folder-browser dialog
# -------------------------------------------------
function Show-FolderBrowser {
    Add-Type -AssemblyName System.Windows.Forms
    $dialog = New-Object System.Windows.Forms.FolderBrowserDialog
    $dialog.Description = "Select the folder that contains Code.exe (usually 'Microsoft VS Code')"
    $dialog.ShowNewFolderButton = $false

    if ($dialog.ShowDialog() -eq 'OK') {
        return $dialog.SelectedPath
    }
    return $null
}

# -------------------------------------------------
# Config file (stores the user-selected VS Code path)
# -------------------------------------------------
$ConfigFile = "$env:USERPROFILE\.vscode-path.json"

# Load saved path (if any)
$savedPath = $null
if (Test-Path $ConfigFile) {
    try {
        $json = Get-Content $ConfigFile -Raw | ConvertFrom-Json
        $savedPath = $json.InstallFolder
    }
    catch { }
}

# -------------------------------------------------
# Read variables from variable.csv
# -------------------------------------------------
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$csvFile = Join-Path $scriptDir 'variable.csv'
$vars = @{}
if (Test-Path $csvFile) {
    Import-Csv -Path $csvFile | ForEach-Object {
        $val = ($_.value -as [string])
        if ($null -eq $val) { $val = '' }
        $clean = $val.Trim('"', "'").Trim()
        $vars[$_.variable] = $clean
    }
}

$toolPath = $vars['toolPath']
$crawToolPath = $vars['crawToolPath']
$csvPath = $vars['csvPath']

# -------------------------------------------------
# Resolve full path to Java file
# -------------------------------------------------
$fullToolPath = $null
if ($toolPath) {
    if (Test-Path $toolPath) {
        $fullToolPath = (Resolve-Path $toolPath -ErrorAction SilentlyContinue).ProviderPath
    }
    if (-not $fullToolPath -and $crawToolPath) {
        $joined = Join-Path $crawToolPath $toolPath
        if (Test-Path $joined) {
            $fullToolPath = (Resolve-Path $joined -ErrorAction SilentlyContinue).ProviderPath
        }
    }
    if (-not $fullToolPath) {
        $rel = Join-Path $scriptDir $toolPath
        if (Test-Path $rel) {
            $fullToolPath = (Resolve-Path $rel -ErrorAction SilentlyContinue).ProviderPath
        }
    }
}

# -------------------------------------------------
# Open VS Code in Java file's folder and open CSV file
# -------------------------------------------------
$codeCmd = Get-Command code -ErrorAction SilentlyContinue
$vsCodeOpened = $false
if ($fullToolPath) {
    $rootDir = Split-Path $scriptDir -Parent
    if ($codeCmd) {
        if ($csvPath -and (Test-Path $csvPath)) {
            & code -n $rootDir $csvPath
        }
        else {
            & code -n $rootDir
        }
        $vsCodeOpened = $true
    }
    # Compile and run the Java file
    $className = [System.IO.Path]::GetFileNameWithoutExtension($fullToolPath)
    $toolDir = Split-Path $fullToolPath -Parent
    $libDir = Join-Path $rootDir 'lib'
    $classpath = "$libDir\*"
    Push-Location $toolDir
    try {
        $javac = Get-Command javac -ErrorAction SilentlyContinue
        $javaCmd = Get-Command java -ErrorAction SilentlyContinue
        if (-not $javac -or -not $javaCmd) {
            Write-Host "javac/java not found on PATH. Skipping compile/run." -ForegroundColor Yellow
        }
        else {
            & javac -cp $classpath $fullToolPath
            if ($LASTEXITCODE -eq 0) { & java -cp ".;$classpath" $className } else { Write-Host "Compilation failed." -ForegroundColor Red }
        }
    }
    finally { Pop-Location }
}
else {
    Write-Host "Tool file not found: $toolPath (tried crawToolPath=$crawToolPath and script folder)" -ForegroundColor Yellow
}

# -------------------------------------------------
# If VS Code not opened, fallback to old logic
# -------------------------------------------------
if (-not $vsCodeOpened) {
    # 1. Try the `code` CLI (fastest)
    $folderToOpen = if ($args.Count -gt 0) { Resolve-Path $args[0] } else { Get-Location }
    if ($codeCmd) {
        & code $folderToOpen
        exit
    }

    # 2. Try a saved custom path
    if ($savedPath -and (Test-Path "$savedPath\Code.exe")) {
        & "$savedPath\Code.exe" $folderToOpen
        exit
    }

    # 3. Ask the user to locate VS Code
    Write-Host "VS Code ('code') not found in PATH." -ForegroundColor Yellow
    Write-Host "Please select the folder that contains Code.exe" -ForegroundColor Cyan

    $selected = Show-FolderBrowser
    if (-not $selected) {
        Write-Error "No folder selected - aborting."
        exit 1
    }

    $codeExe = Join-Path $selected "Code.exe"
    if (-not (Test-Path $codeExe)) {
        Write-Error "Code.exe not found in the selected folder: $selected"
        exit 1
    }

    # Save the choice for next runs
    @{
        InstallFolder = $selected
    } | ConvertTo-Json | Set-Content $ConfigFile -Encoding UTF8

    Write-Host "VS Code location saved for future use." -ForegroundColor Green

    & $codeExe $folderToOpen
}