# Dota 2 反和谐文件

`Install.cmd` 用于在 Windows 上一键替换 Dota 2 的 `pak01_dir.vpk`。脚本读取同一文件夹里的 VPK，校验后将它安装到游戏的 `game\dota_lv` 目录。如果目标文件内容已经相同，脚本会直接跳过。

## 使用方法

1. 下载并解压仓库 ZIP，让 `Install.cmd` 和 `pak01_dir.vpk` 留在同一个文件夹里。[下载 ZIP](https://github.com/lpppy/dota2-/archive/refs/heads/main.zip)
2. 退出 Dota 2，双击 `Install.cmd`。默认目标是 `E:\SteamLibrary\steamapps\common\dota 2 beta\game\dota_lv`。
3. 如果游戏装在其他位置，把对应的 `game\dota_lv` 文件夹拖到 `Install.cmd` 上即可。

## 备份与恢复

替换已有文件时，旧文件会保存在同一个 `dota_lv` 目录，文件名格式为 `pak01_dir.vpk.<时间戳>-<编号>.bak`。

如需恢复，先退出 Dota 2。把选中的 `.bak` 备份复制到其他位置，将副本改名为 `pak01_dir.vpk`，再复制回 `dota_lv` 并确认覆盖。
