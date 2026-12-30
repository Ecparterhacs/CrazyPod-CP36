# 已知问题与诊断记录 / Known issues and diagnostics

**CP36 · CrazyPod 1.5.0 · `ipod6g`**

**中文**　实机已通过苹果系统的 USB 模式写入 CP36，直接从设备读回的两个系统文件与构建产物一致。苹果和 CrazyPod 的曲库文件校验值均与更新前一致。尚未收到 CP36 实机启动、播放和电量走势的反馈。**请在苹果系统下传歌和更新系统文件。**

**English**　CP36 was installed over USB using the original Apple firmware. Direct reads from the device matched both build artifacts. The Apple and CrazyPod library files retained their pre-update checksums. Boot, playback and battery behavior on the physical player still await confirmation. **Use Apple firmware for file transfers and system updates.**

## 1. 兼容范围 / Compatibility

**中文**　目前的实机证据来自一台改装的 iPod classic。使用 Rockbox 的 `ipod6g` 目标、512 GB Transcend TS512GMTS400、SSD 固件 `P1225CH1` 和 FAT32。CP36 沿用 CP32 的存储策略。仅在型号、固件、扇区数、512 字节逻辑扇区、LBA48、缓存刷新能力和非 CE-ATA 接口均匹配时，才在普通空闲期间保持存储供电与控制器时钟。这样能减少唤醒失败，也可能增加耗电。其他转接板、SSD 固件、容量和存储类型尚需分别验证。

JM28 是独立的定制引导，还会核对特定磁盘布局。仅凭相同的 iPod 型号或硬盘容量，无法判断该引导是否适用。下文区分实机观察、源码分析和 ARM 模拟结果。模拟器使用虚拟存储，无法验证真实转接板、供电、线缆或主机控制器。

**English**　Hardware evidence comes from one modified iPod classic using the Rockbox `ipod6g` target, a 512 GB Transcend TS512GMTS400 with firmware `P1225CH1`, and FAT32. CP36 retains the CP32 storage policy. It keeps the drive powered and the controller clock running during ordinary idle only when the model, firmware, sector count, 512-byte logical sectors, LBA48, cache flush support and non-CE-ATA interface all match. This avoids some wake failures and may consume more power. Other adapters, SSD revisions, capacities and storage types need separate testing.

JM28 is a separate custom bootloader with additional disk layout checks. Matching the player model or drive capacity alone does not establish compatibility. The notes below distinguish hardware observations, source analysis and ARM simulation. Virtual storage cannot validate the physical adapter, power supply, cable or host controller.

## 2. USB 写入报 CRC 错误 / USB write failure with a CRC error

**中文 · 实机发生，原因未定**　运行 CP35 时，电脑通过 CrazyPod USB 模式写入 CP36 暂存文件 `CP36FW.NEW`，刷新写入时报告循环冗余检查错误。此时还没有切换到 CP36。随后检查发现 FAT32 存在丢失的簇链。备份后使用 Windows 修复，再次只读检查未发现文件系统错误。最后通过苹果模式完成更新和回读校验。

CP36 的改动集中在电量显示。模拟 USB 块读写通过，仍不能据此认定实机 CRC 问题已解决。现有证据也不足以确定出错环节或判断 SSD 损坏。

遇到相同情况，请停止继续写入，保留原始报错和暂存文件。待主机读写结束后安全弹出。进入苹果系统后先核对卷和备份，再决定是否需要修复。若提示初始化、格式化或还原，请先取消。不要把修复文件系统当作常规传歌步骤。

**English · Observed on hardware, cause unresolved**　While the player was running CP35 in CrazyPod USB mode, the host reported a cyclic redundancy check error while flushing the staged CP36 file `CP36FW.NEW`. CP36 had not yet been activated. A subsequent FAT32 check found lost cluster chains. After a backup and a Windows filesystem repair, a read-only check reported no further filesystem errors. The update and readback then succeeded in Apple mode.

CP36 changes the battery display. Simulated USB block transfers passed, but the physical CRC failure remains unresolved. The evidence does not isolate the failing component or establish that the SSD is faulty.

If this happens, stop writing and preserve the error message and staged files. Wait for host I/O to finish and eject safely. In Apple mode, verify the volume and backups before considering repairs. Cancel prompts to initialize, format or restore the device. Filesystem repair is not a routine transfer step.

## 3. 开机时 ATA 错误码变化 / Different ATA errors at boot

**中文 · 实机观察与源码分析**　同一台设备多次开机，存储初始化可能在不同位置超时。早期引导显示的 `ATA error` 或 `Storage error` 出现在挂载 FAT32 和读取播放器程序之前。若已经显示 `Rockbox loaded.`，随后由 CrazyPod 报存储初始化失败，应检查本体再次初始化存储的路径。先记录报错的版本和画面，再对照该版本的驱动。

**English · Hardware observations and source analysis**　Repeated starts on the same player timed out at different stages. The early bootloader's `ATA error` or `Storage error` preceded the FAT32 mount and firmware load. If `Rockbox loaded.` appears first and CrazyPod then reports a storage initialization failure, investigate the application's own storage initialization. Record the build and screen before interpreting a code against its driver.

| 早期引导代码 / Early boot code | 当时所在阶段 / Stage reached |
| --- | --- |
| `-2147483645` · `0x80000003` | 发出首条 IDENTIFY 前等待 BSY 清零超时。 / BSY timed out before the first IDENTIFY command. |
| `-2147483637` · `0x8000000B` | 照片读数存疑。若准确，IDENTIFY 已发出，等待传输开始时 BSY 超时。 / Unconfirmed photo reading. If correct, BSY timed out while waiting for the transfer after IDENTIFY. |
| `-2147483636` · `0x8000000C` | 设置传输模式后 BSY 超时。 / BSY timed out after selecting the transfer mode. |
| `-2147483634` · `0x8000000E` | 启用预读后 BSY 超时。 / BSY timed out after enabling read look-ahead. |

**中文**　仅跳过预读设置仍会在更早阶段失败。JM28 已在这台机器上引导过播放器，冷启动时仍有首次识别失败的记录。CP36 的 ARM 模拟验证了 JM28 读取完整程序的路径，无法保证每次冷启动都能识别 SSD。

**English**　Skipping read look-ahead still left earlier failures. JM28 has booted the player on this device, although initial identification has also failed on cold starts. The CP36 simulation verified that JM28 could read the full image from a virtual volume. Reliable SSD detection on every cold start remains unproven.

## 4. 空闲后中文花字 / Corrupted Chinese glyphs after idle

**中文 · 模拟复现，实机长期表现待验证**　原版对照构建在模拟唤醒失败后，读取新字形时出现显示差异。匹配的 SSD 使用空闲保电策略后，CP36 在模拟空闲 290 秒后读取设置、USB 弹窗和曲库页面的中文字体，抽查字宽及位图与原资源一致。若刚启动就缺字，先检查字库和界面资源是否配套。若只在长时间空闲后出现，请记录空闲时长及首次出错的页面。

**English · Reproduced in simulation, long-term hardware behavior unverified**　The upstream control build rendered newly requested glyphs incorrectly after an injected wake failure. With idle power retention on the matching SSD profile, sampled Chinese glyph widths and bitmaps in settings, the USB prompt and library matched the original assets after 290 seconds of simulated idle. For missing text at startup, check that fonts and UI resources match the build. For failures after idle, record the idle duration and the first affected screen.

## 5. 建库进度与红屏 `-14` / Library progress and red-screen error `-14`

**中文 · 进度显示已加入，存储故障仍可能发生**　早期版本扫描时缺少持续反馈。CP33 起分阶段显示统计、读取、索引和保存进度。索引的 `1/6` 表示第一个处理步骤，各步骤耗时不同。写入后还要确认保存，再处理封面。等待确认时请勿断电。按 MENU 返回会取消当前扫描。

实机曾在保存曲库时出现 `Could not write sector` 和 `-14`。在本次驱动路径中，更新一个 4 KiB 块的一部分时，需要先读出整个块以保留相邻数据。该次错误出在预读阶段。CP34 起，匹配设备若首次预读失败，仅在接口状态正常时重新读取两份完整数据，两份成功且逐字节相同才继续。模拟中短暂故障后曲库可保存并重新打开，持续失败或两次数据不一致时会阻止写回。

CP36 仍可能显示 `CP35 ATA`，这是沿用的驱动诊断标记。请保留扇区号、完整错误码、ATA 行及当前阶段。不要反复重建或删除旧曲库。

**English · Progress added, storage failures remain possible**　Early builds offered little feedback during scanning. Since CP33, the UI reports separate stages for counting, reading, indexing and saving. Indexing at `1/6` means the first of six steps. The steps take different amounts of time. Save confirmation precedes artwork processing. Do not power off the player during confirmation. MENU cancels the current scan.

The physical player reported `Could not write sector` with `-14` while saving the library. In this driver path, updating part of a 4 KiB block requires reading the whole block to preserve adjacent data. The failure occurred during that read. Since CP34, on a matching device with a healthy interface, a failed initial read triggers two fresh full-block reads. Both must succeed and match byte for byte before the update can proceed. In simulation the library saved and reopened after a transient fault. Persistent faults and mismatched reads blocked writeback.

CP36 can still display `CP35 ATA`, a retained storage diagnostic label. Capture the sector number, full error code, ATA line and current stage. Avoid repeated rebuilds and preserve the existing library.

## 6. 启动时出现 `Stkov main` / `Stkov main` at startup

**中文 · CP34 实机报告，CP35 起修正**　CP34 在启动时检查备忘录，即使未创建备忘录也会进入该路径。模拟器测得嵌套调用至少需要 28,872 字节，原主线程栈只有 8,064 字节。CP35 起将主线程栈放到独立的 64 KiB DRAM 区域，保留原有栈检查和中断栈位置。CP36 模拟启动已通过该步骤并创建界面线程。若再次报错，请抄录 `Stkov` 之后的线程名，其他线程使用独立的栈。

**English · Reported on CP34 hardware, corrected from CP35**　CP34 checks Notes at startup even when no notes exist. The simulated call path needed at least 28,872 bytes on an 8,064-byte main stack. CP35 moved the main stack into a separate 64 KiB DRAM region and preserved stack checks and interrupt stack locations. CP36 passed this stage and created the UI thread in simulation. If the error returns, include the thread name after `Stkov`. Other threads use separate stacks.

## 7. 插拔电源时电量跳变 / Battery jumps on cable changes

**中文 · CP35 实机观察，CP36 模拟通过**　实机观察到电量从 25% 跳至 72%。旧版在充放电曲线间直接切换。模拟输入 3,925 mV 充电和 3,932 mV 放电时，CP35 重现了这次跳变。这是测试输入，无法据此反推实机当时的电压或真实余量。

CP36 在同一次开机内保留切换前的显示值，等待约 15 秒后沿新曲线跟踪变化。正常情况下每约 20 秒最多变化一个百分点。充电信号和电压变化都支持上升时才逐步增加，拔线后抑制电压回弹引起的反涨。SSD 持续活跃时，显示仍单独采样。接线供电不足时允许下调，确认充满或低电压时可加快调整。闪电图标表示充电芯片的信号，无法反映实际净电流。

模拟中从 25% 或 72% 开始都能平稳切换。重启后会重新估算，电池容量和实际续航未校准。此改动仅影响状态栏，充电控制、关机阈值和存储保护保持原样。若要报告异常，请记录同一次开机下插拔前、切换后和数分钟后的读数、闪电图标及播放状态。

**English · Observed on CP35 hardware, CP36 passed simulation**　The reported level jumped from 25% to 72%. CP35 switched directly between charging and discharge curves. Simulated inputs of 3,925 mV while charging and 3,932 mV on battery reproduced the jump. Those inputs do not establish the actual voltage or remaining charge at the time.

Within a single boot, CP36 carries the displayed value across a cable change and waits roughly 15 seconds before tracking the new curve. Normal updates move at most one percentage point per roughly 20 seconds. The display rises gradually when both the charging signal and voltage trend support it. On battery, voltage rebound cannot raise the reading. The meter samples separately while the SSD remains active. It can decrease on weak external power and respond faster at confirmed full charge or low voltage. The bolt reflects the charger chip's signal. It cannot measure net battery current.

Simulated transitions stayed steady starting from either 25% or 72%. A reboot starts a fresh estimate. Battery capacity and runtime have not been calibrated. The change affects the status bar only and preserves charge control, shutdown thresholds and storage safeguards. For a useful report, note the level before, immediately after and several minutes after a cable change within one boot, along with the bolt icon and playback state.

## 8. 反馈问题 / Reporting an issue

**中文**　附上引导与播放器版本、硬件型号和固件版本、当前系统、触发动作、实机或模拟环境，以及以上对应章节的症状信息。发布前请遮挡序列号、文件名、个人路径以及其他身份信息。

**English**　Include the bootloader and player builds, hardware model and firmware revision, active system, triggering action, hardware or simulation environment, and the relevant observations above. Redact serial numbers, filenames, personal paths and identifying details before posting.
