Shell 工具集合（现代化结构）

目录概览

- cleanup/: 清理相关脚本（历史、缓存、临时文件）。
- archiver/: 打包与分割工具（支持 pigz，多核压缩）。
- telegram/: Telegram 专用清理脚本。
- misc/: 杂项小工具（并行、封装命令）。

快速开始

1. 进入子目录并查看 README.md

   cd shell/cleanup
   less README.md

2. 运行脚本（推荐先 dry-run）

   ./script.sh --dry-run

常见示例片段（来自旧 README，已备份到 README.md.bak）

```
unzip -o 文件名.zip -d 目标目录

unzip 06_part1.zip -d ../06/

unzip part7.zip
du -sh /www/wwwroot/shenzhou/wp-content/uploads/2020/08
mv -f ./Users/cluo/code/php/works/zzzzzzz955/shenzhou/wp-content/uploads/2020/08/* /www/wwwroot/shenzhou/wp-content/uploads/2020/08

```

依赖

- bash/zsh
- 推荐安装：pigz（用于并行压缩），pv（可选，用于显示进度）。

贡献指南

- 每个子目录包含独立 README，新增脚本时请在对应子目录添加说明。

联系方式

如需帮助，请在仓库中提交 issue 或联系维护者。
