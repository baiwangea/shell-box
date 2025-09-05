telegram - Telegram 客户端清理工具

目的

帮助用户安全地清理 Telegram 桌面/移动缓存、未使用的媒体与临时文件，保留必要的数据库与配置。

主要脚本

- ultimate_clean_tg.sh: 通过安全检查、dry-run、白名单/黑名单规则清理 Telegram 相关目录。

用法示例

./ultimate_clean_tg.sh --dry-run

安全与性能

- 默认 dry-run 模式。使用 --apply 才会删除。
- 支持并行删除、大文件筛选与日志记录。
