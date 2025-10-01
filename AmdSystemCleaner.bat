@echo off
:: ======================================
:: Advanced System, AMD & Unreal Cleanup
:: ======================================

:: --- Ensure we're running as admin ---
NET SESSION >NUL 2>&1
IF %ERRORLEVEL% NEQ 0 (
  echo This script must be run as Administrator.
  echo Right-click the .bat and choose "Run as administrator".
  echo.
  echo Press any key to exit...
  pause >nul
  exit /b 1
)

echo ==================================================
echo Script started successfully!
echo (Admin privileges confirmed)
echo ==================================================

echo.
echo ---- PREP: Closing processes that may lock cache files ----
taskkill /im UnrealEditor.exe /f
taskkill /im UnrealCEFSubProcess.exe /f
taskkill /im EpicGamesLauncher.exe /f
taskkill /im RadeonSoftware.exe /f
taskkill /im AMDRSServ.exe /f
taskkill /im AMDRSSrcExt.exe /f
taskkill /im AIDA64.exe /f
taskkill /im HWiNFO64.EXE /f

echo.
echo ---- Stopping AMD services (OK if not found / not running) ----
sc stop AMDEventService
sc stop "AMD External Events Utility"

echo ==================================================
echo STEP 1: Cleaning System Temporary files
echo ==================================================
del /s /f /q "%TEMP%\*.*"
rd /s /q "%TEMP%"
md "%TEMP%"

echo ==================================================
echo STEP 2: Cleaning Windows Temp folder
echo ==================================================
del /s /f /q "C:\Windows\Temp\*.*"
rd /s /q "C:\Windows\Temp"
md "C:\Windows\Temp"

echo ==================================================
echo STEP 3: Cleaning Prefetch files
echo ==================================================
del /s /f /q "C:\Windows\Prefetch\*.*"

echo ==================================================
echo STEP 4: Cleaning Recycle Bin
echo ==================================================
rd /s /q C:\$Recycle.Bin

echo ==================================================
echo STEP 5: Cleaning AMD Radeon Caches
echo ==================================================
rd /s /q "%LOCALAPPDATA%\AMD\DX9Cache"
rd /s /q "%LOCALAPPDATA%\AMD\DxCache"
rd /s /q "%LOCALAPPDATA%\AMD\DxcCache"
rd /s /q "%LOCALAPPDATA%\AMD\OglCache"
if exist "%LOCALAPPDATA%\AMD\VkCache" rd /s /q "%LOCALAPPDATA%\AMD\VkCache"
if exist "%LOCALAPPDATA%\AMD\cl.cache" rd /s /q "%LOCALAPPDATA%\AMD\cl.cache"

if exist "C:\ProgramData\AMD\DxCache" rd /s /q "C:\ProgramData\AMD\DxCache"
if exist "C:\ProgramData\AMD\GLCache" rd /s /q "C:\ProgramData\AMD\GLCache"
if exist "C:\ProgramData\AMD\VkCache" rd /s /q "C:\ProgramData\AMD\VkCache"

echo ==================================================
echo STEP 6: Cleaning Windows DirectX Shader Cache
echo ==================================================
del /s /f /q "%LOCALAPPDATA%\D3DSCache\*.*"
rd /s /q "%LOCALAPPDATA%\D3DSCache"

echo ==================================================
echo STEP 7: Cleaning Unreal Engine caches
echo ==================================================
if exist "%LOCALAPPDATA%\UnrealEngine\Common\DerivedDataCache" rd /s /q "%LOCALAPPDATA%\UnrealEngine\Common\DerivedDataCache"
if exist "%LOCALAPPDATA%\UnrealEngine\ShaderCache" rd /s /q "%LOCALAPPDATA%\UnrealEngine\ShaderCache"
if exist "%USERPROFILE%\AppData\Local\%USERNAME%\Saved\DerivedDataCache" rd /s /q "%USERPROFILE%\AppData\Local\%USERNAME%\Saved\DerivedDataCache"

echo ==================================================
echo STEP 8: Flushing DNS cache
echo ==================================================
ipconfig /flushdns

echo ==================================================
echo STEP 9: Scheduling LOCKED files for removal on reboot
echo ==================================================
:: Any files that are still in use will be queued in
:: HKLM\...\Session Manager\PendingFileRenameOperations
:: so Windows deletes them early in the next boot.

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$ErrorActionPreference = 'SilentlyContinue';" ^
  "$targets = @(" ^
  "  $env:TEMP," ^
  "  'C:\Windows\Temp'," ^
  "  (Join-Path $env:LOCALAPPDATA 'D3DSCache')," ^
  "  (Join-Path $env:LOCALAPPDATA 'AMD\DX9Cache')," ^
  "  (Join-Path $env:LOCALAPPDATA 'AMD\DxCache')," ^
  "  (Join-Path $env:LOCALAPPDATA 'AMD\DxcCache')," ^
  "  (Join-Path $env:LOCALAPPDATA 'AMD\OglCache')," ^
  "  (Join-Path $env:LOCALAPPDATA 'AMD\VkCache')," ^
  "  (Join-Path $env:LOCALAPPDATA 'AMD\cl.cache')," ^
  "  'C:\ProgramData\AMD\DxCache'," ^
  "  'C:\ProgramData\AMD\GLCache'," ^
  "  'C:\ProgramData\AMD\VkCache'," ^
  "  (Join-Path $env:LOCALAPPDATA 'UnrealEngine\Common\DerivedDataCache')," ^
  "  (Join-Path $env:LOCALAPPDATA 'UnrealEngine\ShaderCache')," ^
  "  (Join-Path $env:USERPROFILE ('AppData\Local\' + $env:USERNAME + '\Saved\DerivedDataCache'))" ^
  ") | ? { $_ -and (Test-Path $_) };" ^
  "$smPath = 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager';" ^
  "$valName = 'PendingFileRenameOperations';" ^
  "try { $existing = (Get-ItemProperty -Path $smPath -Name $valName -ErrorAction Stop).$valName } catch { $existing = @() }" ^
  "$pending = New-Object System.Collections.Generic.List[string]; if ($existing) { $pending.AddRange($existing) }" ^
  "foreach ($t in $targets) {" ^
  "  Write-Host ('Scanning for locked files: ' + $t)" ^
  "  Get-ChildItem -LiteralPath $t -Force -Recurse -File | ForEach-Object {" ^
  "    $f = $_.FullName;" ^
  "    try { Remove-Item -LiteralPath $f -Force -ErrorAction Stop }" ^
  "    catch {" ^
  "      $old = '\\??\' + $f; $pending.Add($old); $pending.Add('') | Out-Null;" ^
  "      Write-Host ('  -> Scheduled for delete on reboot: ' + $f)" ^
  "    }" ^
  "  }" ^
  "}" ^
  "Set-ItemProperty -Path $smPath -Name $valName -Type MultiString -Value $pending;" ^
  "Write-Host 'All locked files have been scheduled for removal on next reboot.'"

echo.
echo ==================================================
echo All caches cleared successfully!
echo (Any locked files will be removed right after the next reboot.)
echo ==================================================

:: -------------------------------
:: Reboot prompt (window stays open regardless)
:: -------------------------------
echo.
choice /m "Reboot now to unlock remaining files?"
if errorlevel 1 (
  echo Rebooting in 3 seconds...
  timeout /t 3 >nul
  shutdown /r /t 0
) else (
  echo Reboot cancelled.
)

echo.
echo Script finished. Press any key to close.
pause >nul
