@echo off
setlocal EnableDelayedExpansion

:: ==========================================
:: Foxboro IA Centralized Backup Collector (Monthly Auto Version)
:: Run on: 1100A1 (Central Station)
:: Function: Collects .tar.zip from 1400A1/1500A1
:: ==========================================

:: 1. Setup Variables
set pgmdrive=%~d0
set pgmpath=%~p0
set myd=%pgmdrive%%pgmpath%
set REMOTE_LIST=%myd%remote_list.txt
set COLLECTION_ROOT=%myd%backup\Remote_Collection\
set TDATE=%DATE: =-%
set TDATE=%TDATE:/=-%
set LOGFILE=%myd%Central_Collection_%TDATE%.log


:: 2. Initialize
if not exist "%COLLECTION_ROOT%" mkdir "%COLLECTION_ROOT%"
echo [START] Central Collection started at %DATE% %TIME% > "%LOGFILE%"

:: 3. Main Loop
if not exist "%REMOTE_LIST%" (
    echo [ERROR] %REMOTE_LIST% not found! >> "%LOGFILE%"
    goto :End
)

for /f "usebackq tokens=*" %%C in ("%REMOTE_LIST%") do (
    set "STATION=%%C"
    echo.
    echoProcessing Station: !STATION!
    echo [INFO] Processing Station: !STATION! >> "%LOGFILE%"

    :: [加固建议] PING 探测，防止网络不可达导致的长时间卡顿
    ping -n 1 -w 500 !STATION! >nul
    if errorlevel 1 (
        echo    [SKIP] Station !STATION! is OFFLINE.
        echo [SKIP] Station !STATION! is OFFLINE >> "%LOGFILE%"
        goto :NextStation
    )

    :: Define Remote Path (Assuming Default D:\IaBackup Location)
    set "REMOTE_PATH=\\!STATION!\D$\IaBackup\backup"
    
    :: Check connectivity
    if exist "!REMOTE_PATH!" (
        echo    Connected to !REMOTE_PATH!
        
        :: 4. Find the LATEST Zip file
        :: 'dir /b /o-d' orders by date descending (newest first)
        set "LATEST_FILE="
        for /f "tokens=*" %%F in ('dir "!REMOTE_PATH!\*.tar.zip" /b /o-d 2^>nul') do (
            set "LATEST_FILE=%%F"
            goto :FoundFile
        )
        
        :FoundFile
        if defined LATEST_FILE (
            echo    Found latest backup: !LATEST_FILE!
            echo [INFO] Found latest backup: !LATEST_FILE! >> "%LOGFILE%"
            
            :: 5. Copy to Local Repository
            set "DEST_DIR=%COLLECTION_ROOT%!STATION!\"
            if not exist "!DEST_DIR!" mkdir "!DEST_DIR!"
            
            echo    Copying to !DEST_DIR!...
            xcopy /d /y "!REMOTE_PATH!\!LATEST_FILE!" "!DEST_DIR!"
            
            if errorlevel 0 (
                echo    [SUCCESS] Copy complete.
                echo [SUCCESS] Copied !LATEST_FILE! >> "%LOGFILE%"
            ) else (
                echo    [FAIL] Copy failed.
                echo [FAIL] Error copying !LATEST_FILE! >> "%LOGFILE%"
            )
            
        ) else (
            echo    [WARN] No .tar.zip files found on !STATION!
            echo [WARN] No .tar.zip files found on !STATION! >> "%LOGFILE%"
        )
        
    ) else (
        echo    [ERROR] Cannot access \\!STATION!\D$
        echo [ERROR] Cannot access \\!STATION!\D$ >> "%LOGFILE%"
    )
    :NextStation
    set "STATION="
)

:End
echo.
echo [END] Collection finished at %DATE% %TIME% >> "%LOGFILE%"
echo All done. Check log at %LOGFILE%
:: 自动化版本跳过 pause
