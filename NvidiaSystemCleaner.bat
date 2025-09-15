@echo off
:: ======================================
:: Advanced System & NVIDIA Cache Cleanup
:: ======================================

echo.
echo ---- PREP: Closing NVIDIA/related processes that may lock cache files ----
:: Core NVIDIA containers / UI
taskkill /im nvcontainer.exe /f
taskkill /im nvcplui.exe /f

:: GeForce Experience + Overlay / ShadowPlay
taskkill /im NVIDIA GeForce Experience.exe /f
taskkill /im NVIDIA Share.exe /f
taskkill /im NVIDIA Share.exe /f
taskkill /im NVIDIA ShadowPlay Helper.exe /f
taskkill /im NVIDIA Web Helper.exe /f

:: NVIDIA Camera / Broadcast / RTX Video
taskkill /im NvCameraContainer.exe /f
taskkill /im NvCameraService.exe /f
taskkill /im NvBroadcast.Container.exe /f
taskkill /im NvBroadcast.exe /f
taskkill /im NvRTX.exe /f
taskkill /im NvVideoEngineService.exe /f

:: Misc helpers that sometimes hold files
taskkill /im nvsphelper64.exe /f
taskkill /im nvtray.exe /f
taskkill /im nvtelemetrycontainer.exe /f

echo.
echo ---- Stopping common NVIDIA services (names may vary; errors are OK) ----
sc stop "NVIDIA LocalSystem Container"
sc stop "NVIDIA NetworkService Container"
sc stop "NVIDIA Telemetry Container"
sc stop "NvContainerLocalSystem"
sc stop "NvContainerNetworkService"
sc stop "NvTelemetryContainer"

:: -------------------------------
:: System temporary files
:: -------------------------------
echo.
echo Cleaning system temporary files...
del /s /f /q "%TEMP%\*.*"
rd /s /q "%TEMP%"
md "%TEMP%"

echo.
echo Cleaning Windows Temp folder...
del /s /f /q "C:\Windows\Temp\*.*"
rd /s /q "C:\Windows\Temp"
md "C:\Windows\Temp"

echo.
echo Cleaning Prefetch files...
del /s /f /q "C:\Windows\Prefetch\*.*"

echo.
echo Cleaning Recycle Bin...
rd /s /q C:\$Recycle.Bin

:: -------------------------------
:: NVIDIA Caches
:: -------------------------------
echo.
echo Cleaning NVIDIA DXCache...
rd /s /q "%LOCALAPPDATA%\NVIDIA\DXCache"

echo.
echo Cleaning NVIDIA GLCache...
rd /s /q "%LOCALAPPDATA%\NVIDIA\GLCache"

echo.
echo Cleaning NVIDIA ComputeCache...
rd /s /q "%LOCALAPPDATA%\NVIDIA\ComputeCache"

echo.
echo Cleaning NVIDIA Shader Cache (LocalAppData)...
rd /s /q "%LOCALAPPDATA%\NVIDIA Corporation\NV_Cache"

echo.
echo Cleaning NVIDIA Shader Cache (ProgramData)...
rd /s /q "C:\ProgramData\NVIDIA Corporation\NV_Cache"

:: -------------------------------
:: Windows global DirectX Shader Cache
:: -------------------------------
echo.
echo Cleaning Windows DirectX Shader Cache...
del /s /f /q "%LOCALAPPDATA%\D3DSCache\*.*"
rd /s /q "%LOCALAPPDATA%\D3DSCache"

:: -------------------------------
:: Unreal Engine / UE5 caches
:: -------------------------------
echo.
echo Cleaning Unreal Engine derived data caches (if present)...
rd /s /q "%LOCALAPPDATA%\UnrealEngine\Common\DerivedDataCache"
rd /s /q "%LOCALAPPDATA%\UnrealEngine\ShaderCache"
rd /s /q "%USERPROFILE%\AppData\Local\%USERNAME%\Saved\DerivedDataCache"

:: -------------------------------
:: Final step
:: -------------------------------
echo.
echo Flushing DNS cache...
ipconfig /flushdns

echo.
echo All caches cleared successfully!

:: Reboot prompt
echo.
choice /m "Reboot now to unlock any remaining cache files?"
if errorlevel 1 (
  shutdown /r /t 3
)

pause
