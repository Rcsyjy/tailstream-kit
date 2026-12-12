@echo off
setlocal EnableExtensions DisableDelayedExpansion
title Tailstream Kit
echo Tailstream Kit v0.1.0-preview
echo.
echo [1] Install on the Windows host: Tailscale + Sunshine
echo [2] Install on a Windows client: Tailscale + Moonlight
echo [3] Show iPhone / iPad setup instructions
echo [4] Check the Windows host without changing settings
echo [Q] Quit
choice /C 1234Q /N /M "Choose [1/2/3/4/Q]: "
if errorlevel 255 exit /b 1
if errorlevel 5 exit /b 0
if errorlevel 4 goto doctor
if errorlevel 3 goto ios
if errorlevel 2 goto client
if errorlevel 1 goto host
exit /b 1

:host
set "APP=LizardByte.Sunshine"
goto install

:client
set "APP=MoonlightGameStreamingProject.Moonlight"
goto install

:install
set "WINGET=%LOCALAPPDATA%\Microsoft\WindowsApps\winget.exe"
if not exist "%WINGET%" goto nowinget
echo.
echo This uses the WinGet community source and the upstream installers.
echo Their prompts, UAC, and license prompts remain enabled.
echo Existing apps are not upgraded. This script will not change your router,
echo VPN routes, firewall settings, or Sunshine configuration.
choice /C YN /N /M "Continue? [Y/N] "
if errorlevel 2 exit /b 0
if not errorlevel 1 exit /b 1
call :package Tailscale.Tailscale
if errorlevel 1 goto failed
call :package %APP%
if errorlevel 1 goto failed
echo.
echo Install step finished. Sign in to Tailscale from the Start menu.
if /i "%APP%"=="LizardByte.Sunshine" (
  echo On this PC only: open https://localhost:47990 and create your Sunshine login.
  echo Keep UPnP off. Read the pairing / certificate notes in README.md.
  echo Then reopen Setup.cmd and select 4 to see this PC's Tailscale address.
) else (
  echo Connect to the same Tailscale network as the host.
  echo In Moonlight use Add PC and enter the host's Tailscale address, then pair.
)
pause
exit /b 0

:package
"%WINGET%" install --id "%~1" --exact --source winget --no-upgrade --interactive
set "WCODE=%ERRORLEVEL%"
if "%WCODE%"=="0" exit /b 0
if not "%WCODE%"=="-1978335189" goto packagefail
"%WINGET%" list --id "%~1" --exact --source winget
if not errorlevel 1 exit /b 0
:packagefail
echo WinGet did not confirm %~1. Exit code: %WCODE%
exit /b 1

:ios
echo.
echo Install Tailscale and Moonlight Game Streaming from the App Store.
echo Connect Tailscale to the same tailnet, then add the PC by its Tailscale IP.
echo Pair in Sunshine on the PC. See README.md for the full checklist.
pause
exit /b 0

:doctor
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoLogo -NoProfile -ExecutionPolicy RemoteSigned -File "%~dp0Doctor.ps1"
set "DOCTORCODE=%ERRORLEVEL%"
if not "%DOCTORCODE%"=="0" echo Check the messages above and README.md.
pause
exit /b %DOCTORCODE%

:nowinget
echo WinGet was not found. Install or update App Installer from Microsoft, then retry.
goto failed

:failed
echo Setup did not finish. Fix the message above and rerun the same option.
echo A package that finished installing may remain installed.
pause
exit /b 1
