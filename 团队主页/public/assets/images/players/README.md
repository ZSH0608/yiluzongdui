# 球员照片目录

照片直接放在本目录，文件名为数据库球员 ID，例如 `747.jpg`，不要再嵌套 `players/` 子目录。

`View::playerAvatar()` 优先读取 `public/assets/uploads/avatars/`，其次读取本目录，支持 jpg、jpeg、png、webp、svg；缺失时显示备用插画。

`attribution.json` 保存页面使用的作者和许可信息，`ATTRIBUTION.md` 提供便于阅读的来源清单。新增或替换照片时同步维护这两个文件。

2026-10-19：将误放在 players/players/ 的 30 张照片移到本目录，补充佩德里、奥利塞、塞内西、维蒂尼亚及若昂·内维斯照片。
