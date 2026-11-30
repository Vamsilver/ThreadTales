@echo off
setlocal

if "%UE5_DIR%"=="" set "UE5_DIR=C:\Program Files\Epic Games\UE_5.7"
"%UE5_DIR%\Engine\Build\BatchFiles\Build.bat" ThreadTalesEditor Win64 Development "%~dp0ThreadTales.uproject" -waitmutex -NoHotReloadFromIDE %*
exit /b %ERRORLEVEL%
