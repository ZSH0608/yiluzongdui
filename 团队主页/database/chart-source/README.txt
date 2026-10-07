射门统计固定快照

来源：https://github.com/mominullptr/FIFA-World-Cup-2026-Dataset
版本：见 revision.txt；原始 CSV 与上游 CC0 许可文件一起保存。
引用的是项目已使用的第三方数据集，不等同于独立核实的官方实时数据。
matches.csv：比赛身份与比分，用于匹配当前数据库，防止跨版本误关联。
match_team_stats.csv：每队每场的 total_shots / shots_on_target。

构建：在团队主页目录运行 python tools/build_shooting_snapshot.py。
输出：data/analysis/shooting.json（104 场、208 条球队-比赛记录）。
原始文件 SHA-256 存在输出 JSON 的 source.sha256 中。
网站运行只读取本地快照，不需要访问外部网络，不需要修改 MySQL 表结构。

更新时须替换同一版本的两个 CSV 及 revision.txt，再运行构建脚本。
球队 ID、比赛日期、主客队和比分须与现有数据库一致；不一致时页面明确提示覆盖不足。
进球分布不读取该快照，而是实时查询项目 goal、match 表。
