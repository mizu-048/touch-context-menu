# Ask for target directory
$targetDir = Read-Host "Enter the target directory to copy noWindow.vbs and touch.ps1"

# Resolve full paths of source files (assumed in script directory)
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
$sourceVbs = Join-Path $scriptDir "\scripts\noWindow.vbs"
$sourcePs1 = Join-Path $scriptDir "\scripts\touch.ps1"

# Check source files exist
foreach ($f in @($sourceVbs, $sourcePs1)) {
    if (-not (Test-Path $f)) {
        Write-Error "Source file not found: $f"
        exit 1
    }
}

# Make sure target directory exists (create if needed)
if (-not (Test-Path $targetDir)) {
    Write-Host "Target directory does not exist. Creating..."
    New-Item -ItemType Directory -Path $targetDir | Out-Null
}

# Copy the files to target directory
Copy-Item -Path $sourceVbs -Destination $targetDir -Force
Copy-Item -Path $sourcePs1 -Destination $targetDir -Force

# Build file paths for the copied files with doubled backslashes for .reg file
$targetVbsPath = (Join-Path $targetDir "noWindow.vbs").Replace('\','\\')
$targetPs1Path = (Join-Path $targetDir "touch.ps1").Replace('\','\\')

# Define reg file content template with replacements
$regContent = @"
Windows Registry Editor Version 5.00

[HKEY_CLASSES_ROOT\*\shell\touch]
"Extended"=""
"HideBasedOnVelocityId"=dword:00000000
@="touch"

[HKEY_CLASSES_ROOT\*\shell\touch\command]
@="wscript.exe `\"$targetVbsPath`\" `\"powershell.exe`\" `\"-NoProfile`\" `\"-ExecutionPolicy`\" `\"Bypass`\" `\"-File`\" `\"$targetPs1Path`\" `\"%1`\""

; Folders context menu
[HKEY_CLASSES_ROOT\Directory\shell\touch]
"Extended"=""
"HideBasedOnVelocityId"=dword:00000000
@="touch"

[HKEY_CLASSES_ROOT\Directory\shell\touch\command]
@="wscript.exe `\"$targetVbsPath`\" `\"powershell.exe`\" `\"-NoProfile`\" `\"-ExecutionPolicy`\" `\"Bypass`\" `\"-File`\" `\"$targetPs1Path`\" `\"%1`\""

; Optionally, Background (right-click inside folder background)
[HKEY_CLASSES_ROOT\Directory\Background\shell\touch]
"Extended"=""
"HideBasedOnVelocityId"=dword:00000000
@="touch"

[HKEY_CLASSES_ROOT\Directory\Background\shell\touch\command]
@="wscript.exe `\"$targetVbsPath`\" `\"powershell.exe`\" `\"-NoProfile`\" `\"-ExecutionPolicy`\" `\"Bypass`\" `\"-File`\" `\"$targetPs1Path`\" `\"%V`\""
"@

# Save the reg file in current directory
$regFilePath = Join-Path $scriptDir "reg\REG_Install.reg"
Set-Content -Path $regFilePath -Value $regContent -Encoding Unicode

Write-Host "Copied noWindow.vbs and touch.ps1 to: $targetDir"
Write-Host "Registry file written to: $regFilePath"
Write-Host "You can double-click the .reg file to add the context menu entries."
