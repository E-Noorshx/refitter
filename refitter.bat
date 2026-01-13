@echo off
setlocal enabledelayedexpansion

REM ==================================================
REM Create timestamp (YYYYMMDD-HHMMSS)
REM ==================================================
for /f "tokens=1-4 delims=/ " %%a in ("%date%") do (
    set yyyy=%%d
    set mm=%%b
    set dd=%%c
)
for /f "tokens=1-3 delims=:." %%a in ("%time%") do (
    set hh=%%a
    set min=%%b
    set ss=%%c
)
set timestamp=%yyyy%%mm%%dd%-%hh%%min%%ss%
set timestamp=%timestamp: =0%

REM ==================================================
REM Set Refitter path (dotnet global tool default)
REM ==================================================
set DOTNET_TOOLS=%USERPROFILE%\.dotnet\tools
set REFITTER_EXE=%DOTNET_TOOLS%\refitter.exe

REM ==================================================
REM Check if Refitter exists and works
REM ==================================================
echo Checking if Refitter is installed...

if exist "%REFITTER_EXE%" (
    rem Try running version to validate
    "%REFITTER_EXE%" --version >nul 2>&1
    if errorlevel 1 (
        echo Refitter found but not working. Reinstalling...
        goto InstallRefitter
    ) else (
        for /f "delims=" %%v in ('"%REFITTER_EXE%" --version 2^>nul') do set REFITTER_VERSION=%%v
        echo Refitter is installed and working. Version: !REFITTER_VERSION!
    )
) else (
    echo Refitter not found. Installing...
    goto InstallRefitter
)

goto ContinueScript

REM ==================================================
REM Install Refitter
REM ==================================================
:InstallRefitter
echo Installing Refitter...

set TEMP_NUGET_CONFIG=%TEMP%\nuget.temp.config

(
echo ^<?xml version="1.0" encoding="utf-8"?^>
echo ^<configuration^>
echo   ^<packageSources^>
echo     ^<add key="nuget.org" value="https://api.nuget.org/v3/index.json" /^>
echo   ^</packageSources^>
echo ^</configuration^>
) > "%TEMP_NUGET_CONFIG%"

dotnet tool install --global refitter --configfile "%TEMP_NUGET_CONFIG%"
if errorlevel 1 (
    echo Failed to install Refitter.
    del "%TEMP_NUGET_CONFIG%"
    exit /b 1
)
del "%TEMP_NUGET_CONFIG%"

REM Add dotnet tools path for current session
set PATH=%DOTNET_TOOLS%;%PATH%

rem Validate installation
"%REFITTER_EXE%" --version >nul 2>&1
if errorlevel 1 (
    echo Refitter installation failed.
    exit /b 1
)
for /f "delims=" %%v in ('"%REFITTER_EXE%" --version 2^>nul') do set REFITTER_VERSION=%%v
echo Refitter installed successfully. Version: !REFITTER_VERSION!

goto ContinueScript

REM ==================================================
REM Main script continues
REM ==================================================
:ContinueScript

REM Prompt for Spec.json URL
set /p SPEC_URL=Enter Spec.json URL: 
if "%SPEC_URL%"=="" (
    echo Spec.json URL is required.
    exit /b 1
)

REM Create working directory
set WORKDIR=refitter-%timestamp%
mkdir "%WORKDIR%"
cd "%WORKDIR%"

REM Download Spec.json
echo Downloading Spec.json...
curl -L --fail "%SPEC_URL%" -o "Spec.json"
if errorlevel 1 (
    echo Failed to download Spec.json.
    exit /b 1
)

REM Run Refitter
echo Running Refitter...
"%REFITTER_EXE%" .\Spec.json ^
 --namespace "Test.Infrastructure.Servivces" ^
 --contracts-namespace "Test.Domain.Models" ^
 --output "Sample\resolver" ^
 --contracts-output "Sample\contracts" ^
 --use-api-response ^
 --cancellation-tokens ^
 --no-accept-headers ^
 --use-iso-date-format ^
 --no-deprecated-operations ^
 --no-banner ^
 --use-polymorphic-serialization ^
 --no-operation-headers

if errorlevel 1 (
    echo Refitter execution failed.
    exit /b 1
)

echo.
echo ==========================================
echo Refitter completed successfully
echo Output directory: %CD%
echo ==========================================

endlocal
pause
