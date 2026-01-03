================================================================================
IaBackup 项目学习资源库 (路线图)
Created by bianhaiming
================================================================================

本文档旨在说明本项目的目录结构、各文件的作用，以及学习资源库的导航路径。

---------- 1. 核心目录与脚本说明 ----------

[根目录 (Root)]
* backup.bat: 主备份脚本，负责协调整机备份流程。
* restore.bat: 恢复脚本，支持在线/离线恢复模式。
* 7za.exe: 7-Zip 命令行压缩工具。
* WS_list.txt / cust_list.txt / targetstation.txt: 备份配置清单。

[远程同步模块 (remote_sync/)]
* remote_backup.bat: 远程备份触发脚本（从中心站拉取数据）。
* collect_backups.bat: 中心站汇总备份脚本。
* remote_list.txt: 远程工作站清单。

---------- 2. learn 目录 (体系化学习资源库索引) ----------

该目录存放了本项目所有的核心技术课题，按逻辑序号排列，建议按序号顺序学习：

[第一阶段] 入门与概览
* 02_iabackup_notes.txt: 综合学习笔记（涵盖备份流程图）。
* 03_backup_detailed_explanation.txt: backup.bat 代码逐行白话详解。

[第二阶段] 基础语法与核心工具
* 11_variables_analysis.txt: Batch 变量语法与路径解析逻辑。
* 12_tar_deep_dive.txt: tar 打包工具深度解析。
* 13_7za_deep_dive.txt: 7za 压缩工具深度解析。

[第三阶段] 工业核心逻辑与专用工具
* 21_role_determination.txt: 站台角色 (IACTRL/ACSA7) 自动识别机制。
* 22_foxboro_tools_analysis.txt: Foxboro 专用工具 (CSA_Save/save_all) 深度介绍。
* 23_utility_commands_analysis.txt: 辅助工具 (ping/tasklist/xcopy) 的巧妙用法。

[第四阶段] 高级体系架构与安全策略
* 31_multi_station_collaboration.txt: “节点-远程-中心”级联备份体系。
* 32_remote_logic_and_unc.txt: UNC 路径转换与远程同步技术。
* 33_advanced_batch_techniques.txt: 递归、循环与变量延迟扩展进阶。
* 34_error_handling_and_logging.txt: 工业环境下的健壮性与日志管理。
* 35_restore_safety_strategy.txt: 恢复操作的阶梯式安全保护机制。
* 36_interactive_and_select_logic.txt: 交互式选包菜单实现原理。

---------- 3. 系统外部工具说明 (重要) ----------

以下工具不在本项目文件夹内，而是工业系统 (D:\opt\... 或 /usr/fox/...) 自带的：
* CSA_Save / save_all / histcsave.exe

[提示]:
请点击 learn 文件夹中的各文件开始学习！
================================================================================
Created by bianhaiming
