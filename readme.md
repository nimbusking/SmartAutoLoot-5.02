# 《巫师 3》Smart AutoLoot 5.02 临时补丁：我用 GPT 修好了自动拾取

**简体中文** · [English](README.en.md)

[![Smart AutoLoot 原作者 moordeks 的模组封面](https://staticdelivery.nexusmods.com/mods/952/images/headers/13035_1790705195.jpg)](https://www.nexusmods.com/witcher3/mods/13035?tab=description)

《巫师 3》更新到 5.02 后，我用的 Smart AutoLoot 失效了。我用 GPT 把原作者 moordeks 的 1.1.7 版移植到了 5.02，自己进游戏试过，自动拾取已经恢复。

**急着玩？[直接下载可安装的 Release 包（ZIP）](release/SmartAutoLoot-1.1.7-W3-5.02-r1-Install.zip?raw=true)。** 退出游戏，停用旧版 Smart AutoLoot，把 ZIP 里的 `Mods` 和 `bin` 两个文件夹**解压到《巫师 3》游戏根目录**，提示合并文件夹时确认，再启动游戏即可。

不着急的话，建议等 [原作者在 Nexus Mods 更新](https://www.nexusmods.com/witcher3/mods/13035?tab=files)。这是我自己用的非官方临时补丁，实测环境为 Windows、Steam 5.02（Build `26940956`）。

另外，我只是在我这当前自己的游戏环境游玩是成功的，不代表这个临时补丁没有问题，如有问题本人不负责紧急修复，一切以原作者版本为主。
如果你介意，可以选择等待，谢谢

## 安装位置

Steam 库中右键《巫师 3》，选择「管理 → 浏览本地文件」，打开的就是游戏根目录。解压后应看到以下三项：

```text
The Witcher 3/
├── Mods/modSmartAutoLoot502Local/
├── bin/config/base/autoloot.ini
└── bin/config/r4game/user_config_matrix/pc/modAutoLoot.xml
```

若已有同名配置，覆盖前先备份。建议保留一个安装前的手动存档。想快速确认是否生效，可以在默认拾取模式下走近一具有掉落物的普通怪物尸体，看看是否会自动拾取。

## 改了什么

原版模组自带一份旧的 `playerWitcher.ws`。这次以游戏 5.02 的同名脚本为底，移入作者的四段拾取代码，共 43 行（含空行），负责创建拾取管理器、角色生成时重启扫描、补建管理器，以及按设置的间隔扫描物品。

这样保留了 5.02 新增的四个剑术连击重置定时器，以及新版 `GetHeldSwordEntity()` 的返回类型。其余七份脚本、两份配置与 moordeks 的 1.1.7 原包逐字节一致。源代码构建的十个安装文件也已与实际游玩时的文件逐一核对。

## 回滚

退出游戏，移走上面列出的模组子目录和两个配置文件；如果之前备份过同名文件，就把它们放回原处。要撤回已经写进存档的拾取结果，加载安装前的手动存档。

## 从源码构建

想自己构建时，从 [原作者文件页](https://www.nexusmods.com/witcher3/mods/13035?tab=files) 下载 **SmartAutoLoot Remaster V1.1.7** 主文件，然后运行 [src/Build.cmd](src/Build.cmd)，按提示输入原始 ZIP 和游戏根目录的路径。Windows PowerShell 5.1 即可运行。

[移植脚本](src/Build-SmartAutoLoot.ps1) · [安装文件 SHA-256 清单](src/INSTALL-SHA256.txt) · [r1 构建工具目录](src/)

原模组与封面来自 **moordeks**，游戏脚本来自 **CD PROJEKT RED**。仓库的 MIT 许可仅适用于本仓库有权授权的补丁代码。[原作者页面与权限说明](https://www.nexusmods.com/witcher3/mods/13035?tab=description)
