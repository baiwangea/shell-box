misc - 杂项小工具集合

目的

收纳一些通用的轻量脚本，例如并行执行工具、单行任务封装等。

主要脚本

- one.sh: 一个小工具，用于把常用的一次性命令封装为可重用脚本，支持并行与日志。

用法示例

./one.sh --cmd 'sleep 1; echo hello' --cmd 'sleep 2; echo world' --parallel 2

示例输出

- 完成后每个任务的 stdout/stderr 会保存在 /tmp/one_sh_logs_<timestamp>/job_<n>.log

性能提示

- 对于 IO 密集型任务，限制并行数以避免磁盘争用。
- 对于 CPU 密集型任务，根据机器核数设置并行值。

文件

- one.sh: 并行执行封装脚本。
