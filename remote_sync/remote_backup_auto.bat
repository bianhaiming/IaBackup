@echo off
setlocal EnableDelayedExpansion

:: IA 远程备份工具 (Monthly Auto Version)
:: 基于 Weiefng Zhang 的 V1.1 版本开发

:: 定义路径变量
set pgmdrive=%~d0
set pgmpath=%~p0
set myd=%pgmdrive%%pgmpath%
set WSBF=%myd%..\WS_list.txt
set REMOTE_LIST=%myd%remote_list.txt
set BAKFD=%myd%backup\
set TDATE0=%DATE: =-%
set TDATE=%TDATE0:/=-%
set LOGFILE=%myd%RemoteBackup_%TDATE%.log


:: 初始化日志
echo 远程备份开始于 %DATE% %TIME% > "%LOGFILE%"
if not exist "%BAKFD%" mkdir "%BAKFD%"

:: 检查远程列表文件是否存在
if not exist "%REMOTE_LIST%" (
    echo 未找到远程列表文件: %REMOTE_LIST%
    echo 未找到远程列表文件: %REMOTE_LIST% >> "%LOGFILE%"
    :: 自动化版本跳过 pause
    goto :eof
)



:: 遍历 remote_list.txt 中的每一台电脑进行处理
for /f "usebackq tokens=*" %%C in ("%REMOTE_LIST%") do (
    set "REMOTE_HOST=%%C"
    echo.
    echo ------------------------------------------------------------------
    echo 正在处理远程主机: !REMOTE_HOST!，请稍候...
    echo ------------------------------------------------------------------ >> "%LOGFILE%"
    echo 正在处理远程主机: !REMOTE_HOST! >> "%LOGFILE%"
    
    :: [加固建议] 增加 PING 检查，避免网络连接断开导致的长时间挂起
    ping -n 1 -w 500 !REMOTE_HOST! >nul
    if errorlevel 1 (
        echo [ERROR] 无法连接到主机: !REMOTE_HOST!，已根据生产加固策略自动跳过。
        echo [ERROR] PING 失败: !REMOTE_HOST! >> "%LOGFILE%"
        goto :NextHost
    )
    
    set "REMOTE_BAK_FILE=%BAKFD%!REMOTE_HOST!_%TDATE%_bak.tar"
    set "REMOTE_ZIP_FILE=%BAKFD%!REMOTE_HOST!_%TDATE%_bak.tar.zip"

    :: 初始化归档文件
    :: 我们通过循环追加文件的方式创建压缩包
    
    :: 如果存在旧的备份文件，先删除
    if exist "!REMOTE_BAK_FILE!" del "!REMOTE_BAK_FILE!"
    if exist "!REMOTE_ZIP_FILE!" del "!REMOTE_ZIP_FILE!"
    
    :: 遍历 WS_list.txt 获取需要备份的路径
    for /f "usebackq tokens=*" %%P in ("%WSBF%") do (
        set "LOCAL_PATH=%%P"
        
        :: 路径解析逻辑：将本地路径（如 D:\Folder）转换为网络管理共享路径（如 \\Host\D$\Folder）
        :: 1. 获取驱动器盘符（第1个字符）
        set "DRIVE_LETTER=!LOCAL_PATH:~0,1!"
        :: 2. 获取剩余路径（从第2个字符开始，通常去掉冒号）
        set "PATH_REST=!LOCAL_PATH:~2!"
        
        :: 构建 UNC 网络路径: \\REMOTE_HOST\DRIVE_LETTER$\PATH_REST
        set "UNC_PATH=\\!REMOTE_HOST!\!DRIVE_LETTER!$!PATH_REST!"
        
        :: 检查路径是否存在
        :: 注意：如果路径包含通配符 (*)，if exist 可能会有不同表现，但 basic check 依然有必要
        
        if exist "!UNC_PATH!" (
            echo 正在备份路径: !UNC_PATH!
            echo 正在备份路径: !UNC_PATH! >> "%LOGFILE%"
            
            :: 执行 tar 命令进行打包
            :: 使用 rvf 追加模式将文件加入 tar 包
            tar rvf "!REMOTE_BAK_FILE!" "!UNC_PATH!"
        ) else (
            echo 未找到或无法访问: !UNC_PATH!
            echo 未找到或无法访问: !UNC_PATH! >> "%LOGFILE%"
        )
    )
    
    :: 压缩为 ZIP 格式
    if exist "!REMOTE_BAK_FILE!" (
        echo 正在压缩归档文件...
        7za a -tzip "!REMOTE_ZIP_FILE!" "!REMOTE_BAK_FILE!"
        
        :: 验证 ZIP 是否创建成功
        if exist "!REMOTE_ZIP_FILE!" (
            echo !REMOTE_HOST! 备份成功
            echo !REMOTE_HOST! 备份成功 >> "%LOGFILE%"
            :: 删除临时的 tar 文件，只保留 zip
            del "!REMOTE_BAK_FILE!"
        ) else (
            echo !REMOTE_HOST! 压缩失败 >> "%LOGFILE%"
        )
    ) else (
        echo 未从 !REMOTE_HOST! 备份到任何文件 >> "%LOGFILE%"
    )
    :NextHost
    set "REMOTE_HOST="
)

echo.
echo 所有远程备份已完成。详情请查看日志文件 %LOGFILE%。
:: 自动化版本跳过 pause
