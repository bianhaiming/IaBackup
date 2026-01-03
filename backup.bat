:: IA Windows 工作站备份程序
::	V0.54
:: 	V0.6  May.9.2015
::  V1.0  Nov.19.2015    BugFix // 增加 FCP280 支持
::	V1.1  Oct.11.2016	删除 Iabackup 目录中的备份文件
::
::	Weiefng Zhang
::
@echo off
cls
Title IA BACKUP For Windows V1.1  Weifeng 
::定义变量
set pgmdrive=%~d0
set pgmpath=%~p0
set myd=%pgmdrive%%pgmpath%
set SHD=%myd%mysh\
set SHF=%SHD%mysh.sh
set TARSTF=%myd%targetstation.txt
set WSBF=%myd%WS_list.txt
set CUBF=%myd%cust_list.txt
set MYNAME=%COMPUTERNAME%
set TDATE0=%DATE: =-%
set TDATE=%TDATE0:/=-%
set STFILE=%myd%stand.tar
set ONFILE=%myd%online.tar
set OFFFILE=%myd%offline.tar
set BAKFD=%myd%backup\
set HISTBAKD=%myd%\hist\
set BAKF=%BAKFD%%MYNAME%_%TDATE%bak.tar
set BAKZF=%BAKF%.zip
set BAKLOG=%myd%BLOG%TDATE%.log
set MYSAVEALL=d:\opt\mysaveall
set SAVEALLD=%MYSAVEALL%\
set MYTMP=%myd%mytemp.txt
set CIODIR=d:\opt\fox\ciocfg
set CKPOINTDIR=d:\usr\fox\sp\files
set HISTNAME=d:\etc\fox\histln
set IFFCUR=d:\usr\fox\sp\IIF.cur
set CSADIR=d:\usr\fox\csa
set USRENTER=nosuch
set SALIST=.Compound_Dir
::变量定义结束




::初始化
if not exist %BAKFD% mkdir %BAKFD%
if not exist %HISTBAKD% mkdir %HISTBAKD%
tar cvf %STFILE% %0
tar cvf %ONFILE% %0
tar cvf %OFFFILE% %0
tar cvf %BAKF% %0
tar rvf %BAKF% %WSBF%
tar rvf %BAKF% %CUBF%
tar rvf %BAKF% %TARSTF%
echo             BACKUP Workstation %MYNAME% at %date% %time% > %BAKLOG%
echo. >>%BAKLOG%
if exist %SHD% rmdir /s /q %SHD%
mkdir %SHD%
cd .>%SHF%
if exist %BAKZF% move /y %BAKZF% %BAKF%old.zip
::初始化结束

:: 欢迎信息
cls
echo.
echo "Instructions:"
echo "The function of the program is to backup Windows XP/WIN7 platform workstation."
echo "Please do not turn off IA."
echo.
echo.
echo "please press any key to start backup"
echo.
echo.
pause


cls
:: 欢迎信息结束

::工作站全量备份
echo ##################################### >> %BAKLOG%
echo #                                   # >> %BAKLOG%
echo #       workstation BACKUP          # >> %BAKLOG% 
echo #                                   # >> %BAKLOG%
echo ##################################### >> %BAKLOG%
for /f %%i in (%WSBF%) do if exist %%i (
tar rvf %STFILE% %%i
echo %%i >>  %BAKLOG%
) 
::工作站备份结束


::控制 Win7 数据库在线备份
::V0.6 新增 针对 Win 7 系统
for /f "tokens=1,4 delims= " %%i in (%IFFCUR%) do if "%%j"=="IACTRL" if "%%i"=="%MYNAME%" (
if exist %CIODIR% tar rvf %ONFILE% %CIODIR%
if exist %CKPOINTDIR% tar rvf %ONFILE% %CKPOINTDIR%\DB*
if exist %CKPOINTDIR% tar rvf %ONFILE% %CKPOINTDIR%\BB*
tar rvf %ONFILE% d:\opt\fox\csa
echo. >>%BAKLOG%
echo ##################################### >> %BAKLOG%
echo #                                   # >> %BAKLOG%
echo #        CIO Online BACKUP          # >> %BAKLOG% 
echo #                                   # >> %BAKLOG%
echo ##################################### >> %BAKLOG% 
)
::Win7 CIO 在线备份结束

::控制数据库在线备份

for /f "tokens=1,4 delims= " %%i in (%IFFCUR%) do if "%%j"=="AICC7" if "%%i"=="%MYNAME%" (
if exist %CIODIR% tar rvf %ONFILE% %CIODIR%
if exist %CKPOINTDIR% tar rvf %ONFILE% %CKPOINTDIR%\DB*
if exist %CKPOINTDIR% tar rvf %ONFILE% %CKPOINTDIR%\BB*
tar rvf %ONFILE% d:\opt\fox\csa
echo. >>%BAKLOG%
echo ##################################### >> %BAKLOG%
echo #                                   # >> %BAKLOG%
echo #        CIO Online BACKUP          # >> %BAKLOG% 
echo #                                   # >> %BAKLOG%
echo ##################################### >> %BAKLOG% 
)
::CIO 在线备份结束

::CSA 备份
echo csa backup
for /f "tokens=1,4 delims= " %%i in (%IFFCUR%) do if "%%j"=="ACSA7" if "%%i"=="%MYNAME%" set ISCSA=TRUE
if "%ISCSA%"=="TRUE" (
if exist %CSADIR%\csasave (
xcopy /y %CSADIR%\csasave %CSADIR%\csasaveold\
rmdir /s /q %CSADIR%\csasave )
mkdir %CSADIR%\csasave
echo cd /usr/fox/csa >%SHF%
echo CSA_Save ./csasave >>%SHF%
start /wait sh %SHF%
tar rvf %OFFFILE% %CSADIR%\csasave
echo. >>%BAKLOG%
echo ##################################### >> %BAKLOG%
echo #                                   # >> %BAKLOG%
echo #           CSA BACKUP              # >> %BAKLOG% 
echo #                                   # >> %BAKLOG%
echo ##################################### >> %BAKLOG%
)
::CSA 备份结束

::CPs 保存所有数据 (Save All)
echo CPs SAVE all
cd . > %MYTMP%
if exist %MYSAVEALL% (
if exist %MYSAVEALL%old rmdir /s /q %MYSAVEALL%old
xcopy /y %MYSAVEALL% %MYSAVEALL%old\
rmdir /s /q %SAVEALLD%
)
mkdir %SAVEALLD%
for /f "tokens=2,5 delims= " %%i in (%IFFCUR%) do if "%%j"=="F270FT"  echo %%i >> %MYTMP%
for /f "tokens=2,5 delims= " %%i in (%IFFCUR%) do if "%%j"=="Z270FT"  echo %%i >> %MYTMP%
for /f "tokens=2,5 delims= " %%i in (%IFFCUR%) do if "%%j"=="CP60FT"  echo %%i >> %MYTMP%
for /f "tokens=2,5 delims= " %%i in (%IFFCUR%) do if "%%j"=="CP4BFT"  echo %%i >> %MYTMP%
for /f "tokens=2,5 delims= " %%i in (%IFFCUR%) do if "%%j"=="CP40FT"  echo %%i >> %MYTMP%
for /f "tokens=2,5 delims= " %%i in (%IFFCUR%) do if "%%j"=="MG3B"  echo %%i >> %MYTMP%
::V0.6 新增 单一 CP
for /f "tokens=2,5 delims= " %%i in (%IFFCUR%) do if "%%j"=="FCP270"  echo %%i >> %MYTMP%
for /f "tokens=2,5 delims= " %%i in (%IFFCUR%) do if "%%j"=="FCP280"  echo %%i >> %MYTMP%
::V 1.0 新增 FCP 280FT
for /f "tokens=2,5 delims= " %%i in (%IFFCUR%) do if "%%j"=="F280FT"  echo %%i >> %MYTMP%
set IS_SAVE=no
for /f %%i in (%MYTMP%) do if not "%%i" == "" set IS_SAVE=yes
if not "%IS_SAVE%" == "yes" goto :notsaveall
cls
:reenter
set USRENTER=n
color fc
echo !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
echo !                                                       !
echo !        Please exit CIO,and then press y or Y          !
echo !                                                       !
echo !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
set /p USRENTER=   please press y or Y to start save all:  
if "%USRENTER%" == "y" goto :mygoon 
if "%USRENTER%" == "Y" goto :mygoon
goto :reenter


:mygoon
color 07
cls
for /f %%i in (%MYTMP%) do if not "%%i" == "" call :MYSAVESH %%i
:notsaveall
::CPs Save All 结束

::AIM 历史数据备份
echo save AIM historian cfg
for /f %%i in (%HISTNAME%) do if not "%%i" == "" if not "TES%%i" == "TES" (
echo Now Saving historian name: %%i 
start /wait d:\opt\aim\bin\histcsave.exe %%i -f%HISTBAKD%%%i%TDATE%.inp
ping /n 3 127.1>nul
cd %myd%
tar rvf %STFILE% %HISTBAKD%%%i%TDATE%.inp
tar rvf %STFILE% %HISTBAKD%%%i%TDATE%_del.inp
echo. >>%BAKLOG%
echo #################################################################### >> %BAKLOG%
echo   Historian %%i backup in: %%i%TDATE%.inp      >> %BAKLOG% 
echo #################################################################### >> %BAKLOG% 
)
::Aim 历史数据备份结束

::客户文件备份
echo. >>%BAKLOG%
echo ##################################### >> %BAKLOG%
echo #                                   # >> %BAKLOG%
echo #         customer files            # >> %BAKLOG%
echo #                                   # >> %BAKLOG%
echo ##################################### >> %BAKLOG%
::customer file backup
for /f %%i in (%CUBF%) do if exist %%i (
tar rvf %STFILE% %%i
echo %%i >>  %BAKLOG%
) 
::客户文件备份结束

::打包并压缩文件
echo Compress Tar file Now Please wait!
cd %myd%
tar rvf %BAKF% stand.tar
tar rvf %BAKF% online.tar
tar rvf %BAKF% offline.tar
7za a -tzip %BAKZF% %BAKF%
echo. >>%BAKLOG%
echo #################################################################################### >> %BAKLOG%
echo   zip to %BAKZF%       >> %BAKLOG%
echo #################################################################################### >> %BAKLOG%
::压缩 tar 文件结束

::记录备份结束时间
echo. >>%BAKLOG%
echo             BACKUP complete at %time% >> %BAKLOG%
::记录备份结束时间 结束
 
::复制到另一台工作站 (Target Station)
if exist %TARSTF% for /f "tokens=1,2 delims=," %%i in (%TARSTF%) do call :copyfile %%i %%j
::复制结束

::调试模式
 
if "%1" == "-debug" (
echo %myd% > debug.txt
echo. >> debug.txt
dir %myd% >>debug.txt
echo. >> debug.txt
echo %MYNAME% >> debug.txt
echo %MYNAME% >> debug.txt
echo %TDATE0% >> debug.txt
echo %TDATE% >> debug.txt
echo %BAKF% >> debug.txt
echo %BAKZF% >> debug.txt
echo %MYTMP% >> debug.txt
echo %BAKLOG% >> debug.txt
echo. >> debug.txt
tasklist >> debug.txt
tar cvf debug.tar debug.txt
tar rvf debug.tar d:\usr\fox\sp\IIF.cur
tar rvf debug.tar d:\usr\fox\sp\IIF.prm
tar rvf debug.tar d:\etc\fox\histln
tar rvf debug.tar %SHD%
tar rvf debug.tar %MYTMP%
tar rvf debug.tar %BAKZF%
tar rvf debug.tar %BAKF%
tar rvf debug.tar %BAKLOG%
tar rvf debug.tar d:\usr\fox\sp\lastinst
del debug.txt
)
::调试模式结束

::删除临时文件
rmdir /s /q %SHD%
del %MYTMP%
if exist %BAKZF% del %BAKF%
cd %myd%
del stand.tar
del online.tar
del offline.tar
::删除临时文件结束
::删除 backup 目录中的备份源文件
if exist %BAKZF% del %BAKZF%
if exist %BAKLOG% del %BAKLOG%
if exist %HISTBAKD%%%i%TDATE%.inp del %HISTBAKD%%%i%TDATE%.inp
if exist %HISTBAKD%%%i%TDATE%_del.inp del %HISTBAKD%%%i%TDATE%_del.inp


goto :eof
::##########################################################
::子函数

::复制文件到目标机器
:copyfile
if not "%1" == "" if exist \\%1\IA (
if not exist \\%1\IA\opt\BACKUPIA mkdir \\%1\IA\opt\BACKUPIA
if not exist \\%1\IA\opt\BACKUPIA\%MYNAME% mkdir \\%1\IA\opt\BACKUPIA\%MYNAME%
if exist %BAKZF% copy %BAKZF%  \\%1\IA\opt\BACKUPIA\%MYNAME%
if not exist %BAKZF% copy %BAKF%  \\%1\IA\opt\BACKUPIA\%MYNAME%
copy %BAKLOG% \\%1\IA\opt\BACKUPIA\%MYNAME%
echo. 
echo #################################################################################### >> %BAKLOG%
echo   Copy backup file to %1       >> %BAKLOG%
echo #################################################################################### >> %BAKLOG%
)
goto :eof

::保存所有 CPs 数据
:MYSAVESH
if not "%SAVEALLD%%1" == "%SAVEALLD%" (
if exist %SAVEALLD%%1 rmdir /s /q %SAVEALLD%%1
mkdir %SAVEALLD%%1
echo cd /opt/fox/ciocfg/api > %SHF%
echo save_all %1 /opt/mysaveall/%1 >> %SHF%
start /wait sh %SHF%
CALL :CHECKSAVEALL %1
)
GOTO :EOF 

::检查 Save All 数据是否正确
:CHECKSAVEALL
set ISEMPT=FALSE
for /f %%i in (%SAVEALLD%%1\%SALIST%) do if not "%%i" == "" set ISEMPT=TRUE
if "%ISEMPT%"=="FALSE" call :LOGSAERR %1
if "%ISEMPT%"=="TRUE" (
tar rvf %OFFFILE% %SAVEALLD%%1
echo    %1 Save all complete      >> %BAKLOG% 
)
goto :eof

::记录 Save All 错误日志
:LOGSAERR
echo !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!! >> %BAKLOG%
echo !warning: Saveall %1 error. Please check and manual backup    ! >> %BAKLOG%
echo !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!! >> %BAKLOG%
goto :eof

::警告用户关闭 CIO
:WARNOFFCIO
goto :eof