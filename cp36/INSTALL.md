# CrazyPod V1.5.0-CP36 · 安装与回退 / Installation and rollback

**仅供 iPod Classic `ipod6g` 使用。** CP36 是基于 CrazyPod V1.5.0 的社区应用固件。此更新只替换数据卷中的两个文件。它不包含引导程序、苹果固件或完整资源。改装存储、转接板和电池的兼容性取决于具体硬件。

**For iPod Classic `ipod6g` only.** CP36 is a community build of the CrazyPod V1.5.0 application firmware. This update replaces two files on the data volume. It includes no bootloader, Apple firmware or full resource set. Compatibility varies with the storage device, adapter and battery.

请先阅读[已知问题](ISSUES.md)，特别是 USB 写入报错。在 [CP36 发布页](https://github.com/Ecparterhacs/CrazyPod-CP36/releases/tag/v1.5.0-cp36) 选择 `CrazyPod-V1.5.0-CP36-ipod6g.zip`。程序和版本信息在压缩包内的隐藏目录 `.rockbox` 中。

Read [Known issues](ISSUES.md), especially the USB write failure. Choose `CrazyPod-V1.5.0-CP36-ipod6g.zip` on the [CP36 release page](https://github.com/Ecparterhacs/CrazyPod-CP36/releases/tag/v1.5.0-cp36). The application and version file are inside the hidden `.rockbox` folder.

## 1. 选择安装方式 / Choose your starting point

开始前，确认有可用的双启动引导、能进入苹果系统，并能从电脑正常读写目标 iPod 的 FAT32 数据卷。若仅有苹果系统、型号不确定或引导读不到磁盘，请先停下。复制应用文件无法解决引导阶段的读盘故障。

Before starting, confirm that dual boot works, Apple firmware starts and the computer can read and write the intended iPod’s FAT32 data volume. Stop if the player runs only Apple firmware, the model is uncertain or the bootloader cannot read the disk. Copying application files cannot resolve a bootloader storage failure.

- **已有匹配资源。** 查看 `.rockbox/rockbox-info.txt`，确认目标为 `ipod6g`，且当前使用完整的 CrazyPod V1.5.0 资源。保留现有资源，只升级两个文件。
- **Matching resources installed.** Check `.rockbox/rockbox-info.txt` for the `ipod6g` target and confirm the full CrazyPod V1.5.0 resource set is present. Keep those resources and update only the two files.
- **缺少资源或原来使用其他版本。** 从[原作者的 V1.5.0 发布页](https://github.com/Gigass/CrazyPod/releases/tag/V1.5.0)下载完整的 `CrazyPod-V1.5.0-iPod6G.zip` 和 `SHA256SUMS-V1.5.0.txt`。单独的 `.ipod` 文件和源码压缩包都缺少所需资源。若原有系统也使用 `.rockbox`，先确认能从完整备份恢复。
- **Resources missing or a different version installed.** Download the full `CrazyPod-V1.5.0-iPod6G.zip` and `SHA256SUMS-V1.5.0.txt` from the [upstream V1.5.0 release](https://github.com/Gigass/CrazyPod/releases/tag/V1.5.0). The standalone `.ipod` file and source archives lack the required resources. If another system uses `.rockbox`, make sure you can restore it from a complete backup.

## 2. 在电脑上校验 / Verify on the computer

如需完整资源，先将 ZIP 的 SHA-256 与上游清单核对。把需要的压缩包分别解压到电脑上的不同文件夹。确认 CP36 的 `rockbox-info.txt` 标有 `Target: ipod6g` 和 `Version: V1.5.0-CP36`。下表适用于本次发布的文件，自行编译的结果可能不同。

If you need resources, check the ZIP’s SHA-256 against the upstream checksum file first. Extract each archive into a separate folder on the computer. Confirm the CP36 `rockbox-info.txt` lists `Target: ipod6g` and `Version: V1.5.0-CP36`. These hashes cover the distributed files. Local builds may differ.

| 文件 / File | SHA-256 |
| --- | --- |
| CP36 `rockbox.ipod` | `66dddd1a085a71b01e89962b0718cb803993a772f16cd824c46ecd617795a49b` |
| CP36 `rockbox-info.txt` | `bc2111208ae0ffe57023d5f0226b5e735f4d25fabe17e1902f1f50b740b00d70` |
| V1.5.0 `CrazyPod-V1.5.0-iPod6G.zip` | `27766cd00404cc784fb9686b69a5d6a8dbe8e8370223378a2bae0350a1bf69a3` |

在两个文件所在的文件夹中运行对应的只读命令。核对 ZIP 时，将命令里的两个文件名替换为 ZIP 文件名。若有任何不符，停止安装。

Run the appropriate read-only command in the folder containing the pair. To check the ZIP, substitute its filename for both file arguments. Stop if any hash differs.

**Windows PowerShell**

```powershell
Get-FileHash -Algorithm SHA256 -LiteralPath .\rockbox-info.txt, .\rockbox.ipod
```

**macOS**

```sh
shasum -a 256 rockbox-info.txt rockbox.ipod
```

**Linux**

```sh
sha256sum rockbox-info.txt rockbox.ipod
```

## 3. 进入苹果系统并备份 / Start Apple firmware and back up

先充足电，准备可靠的数据线。若已连接电脑，等写入完成后安全弹出并拔线。**已安装 JM28 双启动时**，按住 MENU 和中键至黑屏，只松开中键，继续按住 MENU 直到出现苹果标志。其他引导请按其自身说明操作。

Charge the player and use a reliable data cable. If connected, let writes finish, eject safely and unplug. **With JM28 dual boot already installed**, hold MENU and Select until the screen goes dark. Release only Select and hold MENU until the Apple logo appears. Follow your own bootloader’s instructions for other setups.

进入苹果系统后再连接电脑，暂停自动同步，核对卷的容量、文件系统和目录。显示隐藏文件，把现有的 `.rockbox`、`.crazypod` 和未另行备份的个人资料完整复制到电脑的独立文件夹。检查备份能打开，核对原有两个系统文件与备份的 SHA-256。保留这份备份，避免下次升级时覆盖。

Connect after Apple firmware starts. Pause automatic syncing and check the volume’s capacity, filesystem and folders. Show hidden files. Copy the complete existing `.rockbox` and `.crazypod` folders, plus any personal data without another backup, to a separate computer folder. Check that the backup opens and that both original system files match their backup hashes. Keep this copy separate from future upgrades.

## 4. 按顺序复制 / Copy in order

1. 打开 iPod 数据卷根目录下的 `.rockbox`。若需补齐资源，先从已校验的上游 ZIP 中合并复制 `.rockbox` 内除 `rockbox-info.txt` 和 `rockbox.ipod` 外的全部内容。保留其他文件，不要整目录替换。已有匹配资源可直接进入下一步。

   Open `.rockbox` at the root of the iPod data volume. If resources are needed, merge the contents of the verified upstream `.rockbox` folder except `rockbox-info.txt` and `rockbox.ipod`. Preserve unrelated files and avoid replacing the entire folder. Skip this resource copy if matching resources are already installed.

2. 先复制 CP36 的 `rockbox-info.txt`，**最后复制 `rockbox.ipod`**。只覆盖对应文件。检查路径为 `.rockbox/rockbox.ipod`，避免嵌套两层 `.rockbox`。保留 `iPod_Control`、`Music`、`.crazypod` 和个人设置。

   Copy CP36’s `rockbox-info.txt` first and **`rockbox.ipod` last**. Replace only their matching files. Check that the final path is `.rockbox/rockbox.ipod` with a single `.rockbox` level. Leave `iPod_Control`, `Music`, `.crazypod` and personal settings intact.

3. 等所有写入完成，在 iPod 的 `.rockbox` 内重复第 2 节校验。若补齐了资源，也请核对新增的 `.cpk` 文件与电脑上的原件。安全弹出整台 iPod，成功后再拔线。

   Wait for all writes to finish. Repeat the checks in section 2 from the iPod’s `.rockbox` folder. If you added resources, also compare the copied `.cpk` files with their computer copies. Eject the whole iPod safely before unplugging.

## 5. 启动检查和回退 / Start up and roll back

**JM28 启动 CP36。** 按住 MENU 和中键至黑屏，同时松开两键。进入菜单后检查文字、播放和电量显示。首次建库时请等待完成。电量是估算值，插拔后可能短时间保持不变。校验一致仅表明文件内容匹配。

**Start CP36 with JM28.** Hold MENU and Select until the screen goes dark, then release both together. Check the menus, playback and battery indicator. Allow any first library scan to finish. The battery estimate may briefly stay steady after connecting or disconnecting power. Matching hashes confirm file contents only.

**遇错先停。** 若电脑要求初始化、格式化或修复磁盘，请取消。若文件反复消失、回读不符、出现存储错误或循环重启，停止写入并记录完整报错。CP36 仍可能显示 `CP35 ATA` 驱动标记。请勿在写入过程中拔线或强制重启。若无法稳定挂载，先保护可读数据，不要反复尝试安装。

**Stop on errors.** Cancel prompts to initialize, format or repair the disk. If files disappear, hashes differ, storage errors appear or the player restarts repeatedly, stop further writes and record the full message. CP36 can still show the `CP35 ATA` driver label. Never unplug or force a restart during a write. If mounting is unreliable, preserve readable data before attempting recovery.

**回退。** 按第 3 节进入苹果系统，确认数据卷稳定可读写。若只升级两个文件，先恢复备份的 `rockbox-info.txt`，最后恢复同一备份的 `rockbox.ipod`。若还更换了资源，先恢复原版配套资源，再按相同顺序恢复两个文件。与原备份核对哈希，安全弹出再启动。若没有可用备份或无法进入苹果系统，先按现有引导的恢复说明排查。不要删除整个 `.rockbox` 或重写分区。

**Roll back.** Return to Apple firmware using section 3 and confirm the data volume is stable and writable. For a two-file update, restore the saved `rockbox-info.txt` first and `rockbox.ipod` from the same backup last. If resources changed, restore the matching original resources before restoring the pair. Compare hashes with the backup, eject safely and restart. If the backup is missing or Apple firmware cannot start, consult the recovery instructions for the installed bootloader. Keep the `.rockbox` folder and partitions intact.
