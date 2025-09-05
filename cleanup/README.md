cleanup - 常用清理脚本

目的

提供可靠、可配置的历史/临时文件清理脚本，用于清理 shell 历史、临时文件和大文件缓存。

主要脚本

- clean_history.sh: 清理 bash/zsh 历史文件、truncate 或删除重复条目。支持 --dry-run、--apply/--purge、--keep-last N。

用法示例

1. 快速预览模式（安全）

./clean_history.sh --dry-run

2. 实际执行（慎用）

./clean_history.sh --apply --keep-last 2000

参数说明

- --dry-run: 默认，显示将要进行的修改，但不修改文件。
- --apply / --purge: 实际修改历史文件（先会在 /tmp 创建备份）。
- --keep-last N: 保留最近 N 条命令（默认 1000）。

性能与安全建议

- 脚本默认在 dry-run 模式下运行，只有在明确指定 --apply 时才会修改文件。
- 对于包含非 UTF-8 字节的历史文件，部分文本处理命令（如 sed）可能报错；建议先备份再执行。
- 对于非常大的历史文件，建议先压缩备份并使用 --keep-last 限制大小。

注意事项

- 该脚本会在删除或覆盖前把原文件完整复制到 /tmp 下的备份目录。
- 在 zsh 中，历史记录可能带有时间戳前缀（: 12345:0;），脚本会尝试剥离时间戳以做去重。

实现说明

- 使用 awk 去重并保留顺序，使用 tail 保留最近 N 条记录。

文件

- clean_history.sh: 脚本源码和参数说明。
