<#=====================================================================
!!! LƯU Ý:

!!! CẦN CHẠY BẰNG QUYỀN ADMINISTRATOR !!!
=====================================================================#>

# -------------------------------------------------
# HELPER: Show a file-picker dialog
# -------------------------------------------------
function Show-FileBrowser {
    Add-Type -AssemblyName System.Windows.Forms
    $dialog = New-Object System.Windows.Forms.OpenFileDialog
    $dialog.Title = "Select the script.ps1 file you want to schedule"
    $dialog.Filter = "PowerShell Scripts (*.ps1)|*.ps1|All Files (*.*)|*.*"
    
    # Start in the user's 'Documents' folder
    $dialog.InitialDirectory = [Environment]::GetFolderPath("MyDocuments")

    if ($dialog.ShowDialog() -eq 'OK') {
        return $dialog.FileName
    }
    return $null
}

# -------------------------------------------------
# CONFIGURATION (Will be prompted)
# -------------------------------------------------

# 1. The name for your task in Task Scheduler
$TaskName = "DailyVSCodeLauncher"

# 2. Prompt the user to select the script file
Write-Host "Opening file dialog to select .ps1 script..." -ForegroundColor Cyan
$ScriptToRunPath = Show-FileBrowser

# Check if the user clicked 'Cancel'
if (-not $ScriptToRunPath) {
    Write-Error "No file selected. Task creation aborted."
    exit 1
}

Write-Host "Selected file: $ScriptToRunPath" -ForegroundColor Green

# 3. The time you want the task to run (24h format)
#    (You could change this, e.g.: $RunTime = Read-Host "Enter the runtime (e.g., 09:00)")
$RunTime = "20:52" # Kept static, or use Read-Host to ask
# & "D:\CrawlProducts\B1\CrawlProducts\src\schedule_script.ps1"
# -------------------------------------------------
# DEFINE THE TASK
# -------------------------------------------------

# 1. Action: Run PowerShell with the script file
#    -ExecutionPolicy Bypass: Ensures the script can run
#    -File: Specifies the script file to execute
$Action = New-ScheduledTaskAction -Execute "powershell.exe" -Argument "-ExecutionPolicy Bypass -File `"$ScriptToRunPath`""

# 2. Trigger: Daily at the specified time
$Trigger = New-ScheduledTaskTrigger -Daily -At $RunTime

# 3. Settings:
#    -RunOnlyIfUserIsLoggedOn: Only run when you are logged in (IMPORTANT for GUI scripts)
$Settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries

# 4. Principal: Run as the current user
$Principal = New-ScheduledTaskPrincipal -UserId (Get-CimInstance Win32_ComputerSystem).UserName -LogonType Interactive

# -------------------------------------------------
# REGISTER THE TASK
# -------------------------------------------------
Write-Host "Registering task '$TaskName'..."

try {
    Register-ScheduledTask -TaskName $TaskName -Action $Action -Trigger $Trigger -Principal $Principal -Settings $Settings -Description "Automatically run $ScriptToRunPath" -Force
    Write-Host "Success! Task '$TaskName' will run your file daily at $RunTime (when you are logged in)." -ForegroundColor Green
} catch {
    Write-Error "An error occurred while registering the task. Did you run this script as Administrator?"
    Write-Error $_
}