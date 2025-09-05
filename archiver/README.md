archiver - 高性能打包/分割工具

目的

提供高性能打包（支持 pigz）并分割大文件为多个 archive 分片，便于传输与备份。

主要脚本

- split_archive.sh: 使用 tar + pigz 创建并按大小分割压缩归档。

用法示例

./split_archive.sh -s 500M -o backup.tar.gz /path/to/dir

如果系统已安装 pigz 会自动使用以提高压缩速度；可使用 --no-pigz 强制使用 gzip。

性能与安全建议

- 支持 pigz（并行 gzip），在多核机器上能大幅提升压缩速度。
- 使用合适的 split 大小（例如 100M - 1G）以平衡传输与并行处理开销。
- 脚本使用 tar 的 --sparse 选项以更好地支持稀疏文件。

扩展

- 可结合 pv 监控进度（需要调整管道以使用 pv）。

文件

- split_archive.sh: 脚本源码和参数说明。
