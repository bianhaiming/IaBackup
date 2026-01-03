:: IA Backup for windows station
::	V1.0  release notes 
::  Weifeng Zhang ShangHai Foxboro
::  
echo off
cls
Title IA Restore For Windows V1.0 Weifeng
::define
set pgmdrive=%~d0
set pgmpath=%~p0
set myd=%pgmdrive%%pgmpath%
set SHD=%myd%mysh\
set SHF=%SHD%mysh.sh
set TARSTF=%myd%targetstation.txt
set WSBF=%myd%WS_list.txt
set CUBF=%myd%cust_list.txt
set MYNAME=%COMPUTERNAME%
set TDATE0=%DATE:~0,10%
set TDATE=%TDATE0:/=-%
set STFILE=%myd%backup\stand.tar
set ONFILE=%myd%backup\online.tar
set OFFFILE=%myd%backup\offline.tar
set RESF=noname
set RESFZ=noname
set RESLOG=%myd%RestoreLog.log
set RESLOGT=%myd%RestoreLogtemp.log
set MYSAVEALL=d:\opt\mysaveall
set SAVEALLD=%MYSAVEALL%\
set ZFILELIST=%myd%ZFLIST.txt
set MYTMP=%myd%mytemp.txt
set CIODIR=d:\opt\fox\ciocfg
set CKPOINTDIR=d:\usr\fox\sp\files
set HISTNAME=d:\etc\fox\histln
set IFFCUR=d:\usr\fox\sp\IIF.cur
set CSADIR=d:\usr\fox\csa
set USRENTER=nosuch
set SALIST=.Compound_Dir
::V1.0 Mar.13.2016 backup IA New Version files
set NVERFILE=%myd%NewVerfile.tar
::end define

::init
mode con: cols=80 lines=100
cd .>%ZFILELIST%
echo ###################################################### > %RESLOGT%
echo %DATE% %Time% >> %RESLOGT%
mkdir %SHD%
::end init

::list Z file and select file to restore
cd %myd%backup
set FLIST=0
set layers=0
set "cur_dir=%cd%\"
:get_cd_layers
set "cur_dir=%cur_dir:*\=%"
if not "%cur_dir%"=="" set /a layers+=1&goto get_cd_layers
for /f "delims=" %%i in ('dir *.zip /a-d /s /b /on') do call :intercept "%%~dpnxi"
:reselectZfile
cls
cat %ZFILELIST%
echo.
echo ########################################### 
echo #                                         # 
echo #    Please enter file num to restore     # 
echo #        or press N to exit               # 
echo #                                         # 
echo ###########################################
set RESFZ=noname
set /p USRENTER=  please select file to restore: 
if "%USRENTER%" == "n" goto :eof 
if "%USRENTER%" == "N" goto :eof
for /f "tokens=1,2 delims=+++++++" %%i in (%ZFILELIST%) do call :getzfile %%i %%j
if "%RESFZ%" == "noname" goto :reselectZfile
cls
color fc
echo !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!! 
echo                               Warning 
echo        You selected restore file: %RESFZ%    
echo                    please press Y to continue 
echo                   or prsee other key to reselect            
echo.
echo !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!! 
set /p USRENTER=  please press y to continue:
color 07
if "%USRENTER%" == "y" goto :selectZfileok 
if "%USRENTER%" == "Y" goto :selectZfileok
goto :reselectZfile  
:selectZfileok
echo. >> %RESLOGT% 
echo Restore file name is %RESFZ% >> %RESLOGT%
echo. >> %RESLOGT%
set RESF=%RESFZ:.zip=%
::end list Z file and select file to restore

:: select restore mode
:ReSelectMode
cls
echo ########################################### 
echo    Please select restore mode
echo    1  ---  online restore
echo    2  ---  offline restore
echo    n  ---  Exit  
echo ########################################### 
set /p USRENTER=  please select:
if "%USRENTER%" == "1" goto :onlineRestore
if "%USRENTER%" == "2" goto :offlineRestore
if "%USRENTER%" == "n" goto :eof
if "%USRENTER%" == "N" goto :eof
goto :ReSelectMode

:: end select resetore mode


:: online restore
:onlineRestore

echo. > %RESLOGT% 
echo selected restore mode is online-mode  >> %RESLOGT%
::V1.0 Mar.13.2016 backup IA New Version files
tar cvf %NVERFILE% /opt/fox/ciocfg
echo Backup New Version IA files  >> %RESLOGT%
::
call :standrestore
if exist %ONFILE% tar xvf %ONFILE%
cls
::V1.0 Mar.13.2016 backup IA New Version files
:ReSelectRe
cls
echo ########################################### 
echo    Please select restore mode
echo    r  ---  Restore IA New Version Files
echo    n  ---  Keep Old WorkStation Files   
echo ########################################### 
set /p USRENTER=  please select:
if "%USRENTER%" == "r" goto :RestoreIA
if "%USRENTER%" == "R" goto :RestoreIA
if "%USRENTER%" == "n" goto :NoRestoreIA
if "%USRENTER%" == "N" goto :NoRestoreIA
goto :ReSelectRe
:RestoreIA
if exist %NVERFILE% tar xvf %NVERFILE%
:NoRestoreIA
:: 
echo.
echo ########################################### 
echo #                                         # 
echo #        On line restore complete         # 
echo #                                         # 
echo ###########################################


goto :finishRestore
:: end online restore


:: offline restore
:offlineRestore
echo. >> %RESLOGT% 
echo selected restore mode is offline-mode >> %RESLOGT%
echo. >> %RESLOGT%
call :standrestore
if exist %OFFFILE% tar xvf %OFFFILE%
cls
color fc
echo.
echo ########################################### 
echo #                                         # 
echo #       Off line restore complete         # 
echo #         please manual load_all          #
echo #            and restore CSA              #
echo #                                         #   
echo ###########################################
goto :finishRestore
:: end offline restore

:finishRestore
echo. >> %RESLOGT% 
echo restore complete at %time% >> %RESLOGT%
echo. >> %RESLOGT%
echo ################################################################################# >> %RESLOGT% 

:: log restore file
type %RESLOG% >> %RESLOGT%
copy %RESLOGT% %RESLOG%
:: end log restore file

::clear temp files
del %RESLOGT%
if exist %STFILE% del %STFILE%
if exist %ONFILE% del %ONFILE%
if exist %OFFFILE% del %OFFFILE%
if exist %RESF% del %RESF%
	::V1.0 Mar.13.2016 backup IA New Version files
if exist %NVERFILE% del %NVERFILE%
rmdir /s /q %SHD%
del %ZFILELIST%
::end clear temp files

pause


::#############################################sub function ############################# 
:: list Z file function
goto :eof
:intercept
set num=0
set sub_path=%1
set "sub_path=%sub_path:~1,-1%"
:loop
set "sub_path=%sub_path:*\=%"
if not %num% equ %layers% set /a num+=1&goto loop
set /a FLIST+=1
echo %FLIST%+++++++%sub_path% >> %ZFILELIST%
goto :eof
:getzfile
if "%USRENTER%" == "%1" if exist %2 (
set RESFZ=%myd%backup\%2
)
goto :eof
:: end list Z file function

::
:standrestore
cd %myd%backup
if exist %RESFZ% (
if exist %STFILE% del %STFILE%
if exist %ONFILE% del %ONFILE%
if exist %OFFFILE% del %OFFFILE%
%myd%7za x %RESFZ%
if exist %RESF% tar xvf %RESF%
if exist d:\opt\fox\env (
tar cvf d:\opt\envold.tar d:\opt\fox\env
)
if exist %STFILE% tar xvf %STFILE%
)
goto :eof




