# CP36 · 编译和验证 / Build and verification

[项目主页 / Repository](https://github.com/Ecparterhacs/CrazyPod-CP36) · [发布源码 / Release source](https://github.com/Ecparterhacs/CrazyPod-CP36/tree/v1.5.0-cp36) · [安装 / Install](INSTALL.md) · [已知问题 / Issues](ISSUES.md)

## 获取源码 / Source

上游为 [CrazyPod V1.5.0](https://github.com/Gigass/CrazyPod/commit/f3855cada4c04251c3e90a49c7922470536c9c8a)。标签 `v1.5.0-cp36` 已包含全部修改。单独的补丁仅供从原版移植的人使用。请勿重复打补丁。

The base is [CrazyPod V1.5.0](https://github.com/Gigass/CrazyPod/commit/f3855cada4c04251c3e90a49c7922470536c9c8a). The tag already includes the changes. The separate patch is for porting the code and tests to the clean upstream base. Do not apply it to the tag.

```sh
git clone --depth 1 --branch v1.5.0-cp36 https://github.com/Ecparterhacs/CrazyPod-CP36.git
cd CrazyPod-CP36
```

## 只编译应用 / Build the application

在有 Bash 的开发环境准备 Git、tar、GNU Make、主机 C 编译器、Perl、Python 3、标准 Unix 工具、GNU Arm Embedded 工具链和 newlib。完整产品与资源构建另见[上游指南](https://github.com/Gigass/CrazyPod/blob/V1.5.0/BUILD.md)。下面的脚本不访问播放器。

Install Bash, Git, tar, GNU Make, a host C compiler, Perl, Python 3, standard Unix utilities, the GNU Arm Embedded toolchain and newlib. See the [upstream build guide](https://github.com/Gigass/CrazyPod/blob/V1.5.0/BUILD.md) for full product and resource builds. The script below does not access a player.

```sh
JOBS=4 bash cp36/build.sh /tmp/cp36-build
cat /tmp/cp36-build/ref/rockbox-info.txt
sha256sum /tmp/cp36-build/ref/rockbox.ipod /tmp/cp36-build/ref/rockbox-info.txt
```

使用仓库外不存在的新目录，建议路径只含 ASCII 且不含空格。Git 模式下只编译已提交的 HEAD。若用源码归档，请用保留执行权限的 tar.gz 解压到干净目录。产物位于新目录下的 `ref/`。可使用 `ref/rockbox.elf` 和 `ref/ref.sym` 调试。升级只需 `rockbox.ipod` 和 `rockbox-info.txt` 两个文件。

Use a fresh absolute directory outside the checkout with a space-free ASCII path. In Git, only committed HEAD is built. For source archives use a clean tar.gz extraction preserving executable bits. Outputs are under `ref/` in the new directory. Keep `ref/rockbox.elf` and `ref/ref.sym` for debugging. Only `rockbox.ipod` and `rockbox-info.txt` are used for an upgrade.

发布构建使用 GNU Arm Embedded 9-2020-q2-update (GCC 9.3.1)、GNU Make 4.4.1、MSYS 主机 GCC 16.2.0。专用 MSYS2 环境使用 `JM_MSYS_HOST=1`，在临时树中调整位图头文件路径和长链接命令。普通 Unix 环境请保持该变量未设置。不同工具链和主机可能改变二进制或版本信息。发布校验值见安装指南。

The release used GNU Arm Embedded 9-2020-q2-update (GCC 9.3.1), GNU Make 4.4.1 and MSYS host GCC 16.2.0. The isolated MSYS2 build used `JM_MSYS_HOST=1` to adapt bitmap header paths and long linker commands inside the temporary tree. Leave this unset on normal Unix hosts. Different toolchains and hosts may change the binary or build metadata. The install guide lists the published hashes.

## 主机测试 / Host tests

```sh
python3 tests/test-ipod6g-status-meter.py
sh tests/check-crazypod-ui-architecture.sh
sh tests/run-crazypod-ui-host-tests.sh
python3 tools/check-crazypod-l10n.py --strict-bare
git diff --check
```

电量测试需要 `cc` 和启用断言的 Python 3。它从当前源码提取电量算法和电压表，回放充放电、供电不足、低电压和存储繁忙时的模拟采样。UI 完整测试需要支持 ASan 和 UBSan 的编译器。

The meter test requires `cc` and Python 3 with assertions enabled. It extracts the meter logic and voltage tables from the current sources and replays charge, discharge, weak-power, low-voltage and busy-storage traces. The full UI suite needs a compiler with ASan and UBSan support.

| 范围 / Scope | 本次结果 / Results |
| --- | --- |
| 主机 / Host | 电量回归、UI 架构及严格本地化检查通过。UI 功能断言通过。MSYS 缺少 ASan 和 UBSan 运行库，字宽测试只验证了功能。 / Meter regression, UI architecture, strict localization and UI functional assertions passed. The font-width test ran without ASan and UBSan due to missing MSYS runtimes. |
| 字库 / Fonts | 按语言映射检查 V1.5.0 运行时字库，新增文案 201 个不同码点均有字形。五套旧静态 LVGL 子集缺少下列七字，未逐屏检查全部语言。 / The V1.5.0 runtime fonts covered all 201 distinct code points in the new strings by locale. Five legacy static LVGL subsets lack the following seven characters. Layout was not checked on every screen in every locale. `勿引找檢請견발` |
| ARM 模拟 / ARM emulation | 164 项块读写检查、3,805 个合成文件的建库与重开、主线程启动、电量切换及虚拟 USB 测试通过。 / Passed 164 block I/O cases, library creation and reopen with 3,805 synthetic files, main-thread startup, charge transitions and virtual USB checks. |
| 实机 / Physical device | 苹果模式写入，读回两个文件校验一致。启动、播放、续航和 CrazyPod USB 写入仍待实机验证。 / Files matched on readback after installation in Apple mode. Physical boot, playback, runtime and CrazyPod USB writes need validation. |

ARM 模拟使用独立实验环境，上方主机命令不会运行这些实验。模拟画面见项目主页。USB 实机报错、硬件范围和恢复流程见问题记录与安装指南。

The ARM results come from a separate lab setup. The host commands above do not run those experiments. See the repository for simulated frames and the issue and installation guides for physical USB failures, compatibility and recovery.
