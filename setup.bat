@echo off
setlocal enabledelayedexpansion
title [snipe1337/ryze/discord.gg/cse]

call :banner
call :kill_ptb
call :ensure_ptb
call :kill_ptb
call :fetch_modules
call :deploy_modules
call :patch_settings
call :cleanup
call :done
exit /b 0

:banner
echo.
echo   [snipe1337/ryze/discord.gg/cse]
echo   made by ryze
echo.
exit /b 0

:kill_ptb
echo   [*] killing discord ptb...
taskkill /f /im discordptb.exe >nul 2>&1
taskkill /f /im update.exe >nul 2>&1
timeout /t 2 /nobreak >nul
exit /b 0

:ensure_ptb
if exist "%localappdata%\discordptb\app-*" (
    echo   [+] discord ptb found.
    exit /b 0
)
echo   [*] discord ptb not found, grabbing it from ptb.discord.com...
set "ptb_exe=%temp%\discordptbsetup.exe"
powershell -noprofile -executionpolicy bypass -command "[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; Invoke-WebRequest -Uri 'https://ptb.discord.com/api/download?platform=win' -OutFile '%ptb_exe%' -UseBasicParsing"
if not exist "%ptb_exe%" (
    echo   [!] failed to download discord ptb.
    pause
    exit /b 1
)
echo   [*] installing discord ptb...
start /wait "" "%ptb_exe%" -s
timeout /t 5 /nobreak >nul
if not exist "%localappdata%\discordptb\app-*" (
    echo   [!] discord ptb install did not finish in time, finish setup and re-run.
    pause
    exit /b 1
)
exit /b 0

:fetch_modules
echo   [*] downloading modules...
set "zip_path=%temp%\ryze_modules.zip"
set "ext_dir=%temp%\ryze_modules"
if exist "%zip_path%" del /f /q "%zip_path%" >nul 2>&1
if exist "%ext_dir%" rmdir /s /q "%ext_dir%" >nul 2>&1
powershell -noprofile -executionpolicy bypass -command "[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; Invoke-WebRequest -Uri 'https://github.com/snipe1337/discord-voice-modules/releases/download/v1.0.1-final/modules.zip' -OutFile '%zip_path%' -UseBasicParsing; Expand-Archive -Path '%zip_path%' -DestinationPath '%ext_dir%' -Force"
if not exist "%ext_dir%" (
    echo   [!] failed to grab/extract modules.zip.
    pause
    exit /b 1
)
set "mod_src=%ext_dir%"
for /f "delims=" %%F in ('dir /b /s "%ext_dir%\discord_voice.node" 2^>nul') do set "mod_src=%%~dpF"
if "%mod_src:~-1%"=="\" set "mod_src=%mod_src:~0,-1%"
exit /b 0

:deploy_modules
echo   [*] patching all discord ptb voice folders...
set "found=0"
for /d %%A in ("%localappdata%\discordptb\app-*") do (
    if exist "%%A\modules" (
        for /d %%V in ("%%A\modules\discord_voice-*") do (
            if not exist "%%V\discord_voice" mkdir "%%V\discord_voice" >nul 2>&1
            xcopy "%mod_src%\*" "%%V\discord_voice\" /e /y /q >nul
            echo   [+] patched %%~nxA / %%~nxV
            set /a found+=1
        )
    )
)
if "%found%"=="0" (
    echo   [!] no discord_voice-* folders found under %localappdata%\discordptb.
)
exit /b 0

:patch_settings
echo   [*] setting audioSubsystem to standard + read-only...
set "cfg_dir=%appdata%\discordptb"
set "cfg_file=%cfg_dir%\settings.json"
if not exist "%cfg_dir%" mkdir "%cfg_dir%" >nul 2>&1
if exist "%cfg_file%" attrib -r "%cfg_file%" >nul 2>&1
powershell -noprofile -executionpolicy bypass -command "$p='%cfg_file%'; if(Test-Path $p){$j=Get-Content $p -Raw | ConvertFrom-Json}else{$j=[pscustomobject]@{}}; $j | Add-Member -NotePropertyName 'audioSubsystem' -NotePropertyValue 'standard' -Force; $utf8 = New-Object System.Text.UTF8Encoding($false); [System.IO.File]::WriteAllText($p, ($j | ConvertTo-Json -Depth 10), $utf8)"
attrib +r "%cfg_file%"
echo   [+] locked %cfg_file%
exit /b 0

:cleanup
if exist "%temp%\ryze_modules.zip" del /f /q "%temp%\ryze_modules.zip" >nul 2>&1
if exist "%temp%\ryze_modules" rmdir /s /q "%temp%\ryze_modules" >nul 2>&1
if exist "%temp%\discordptbsetup.exe" del /f /q "%temp%\discordptbsetup.exe" >nul 2>&1
exit /b 0

:done
echo.
echo   all done. made by ryze // snipe1337 // discord.gg/cse
echo.
pause
exit /b 0
