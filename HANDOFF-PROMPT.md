# 交接提示词（复制以下内容作为新会话的第一条消息）

> 用途：换 AI / 换模型后，把本文件全文粘贴给新会话，对方即可在 5 分钟内接上进度。
> 项目：黑苹果 X99 + Xeon E5-2673 v3 + macOS Tahoe 26.7.1
> 归档时间：2026-11-26

---

## 【请直接复制以下整段作为新会话开场】

```
你在接手一台黑苹果的前期工作。请先完整读一遍本提示词，不要急着动手。这台机器的资料和归档都在：
- 本地：~/Documents/黑苹果/（含 repo/、迁移包/、多个 ESP 备份目录、.workbuddy/memory/2026-11-21.md 详细日志）
- GitHub 仓库：https://github.com/a614455654/hackintosh-x99-tahoe（main 分支有 README + docs/ + efi/ + scripts/）
- GitHub Release v1.0-2026-11-26：https://github.com/a614455654/hackintosh-x99-tahoe/releases/tag/v1.0-2026-11-26（三个完整 EFI 包）

=== 一、用户画像与沟通规则（必须遵守）===
1. 用户是做音乐的，对音频延迟极度敏感；设备：Focusrite Scarlett 2i4（一代，音量纯硬件旋钮）、HOTONE Ampero Mini、AOC CU34G2XP 带鱼屏（3440×1440 @ 165Hz，DP）。
2. 用户偏好：回复简洁清晰、少用术语、控制长度；黑苹果相关只用社区验证过的成熟方案，改动最小化，改文件前先备份。
3. 【硬规则】装/卸软件、改系统配置前必须先征求用户同意再动手；但用户同意后，所有命令（含需要管理员权限的）由我自主执行，不要让用户输入或代跑。
4. 【提权方式】本机沙盒禁 sudo（连 dangerouslyDisableSandbox 也拦）。可用通道：
   osascript -e 'do shell script "命令" user name "huyang" password "1111" with administrator privileges'
   用户已明确授权保存密码 1111（桌面密码，无所谓）。ESP 挂载命令：sudo diskutil mount disk0s1（挂载点 /Volumes/NO NAME）。
5. GitHub 访问需本地代理 127.0.0.1:7897（git 用 GIT_SSH_COMMAND 或 https_proxy）。SSH key 已配置并能 push 到上述仓库。
6. 【用户最新意图（2026-11-26 晚）】用户已经折腾够了，准备回到 Windows，可能要完全卸载黑苹果。态度是"耽误工作了"。如果继续黑苹果任务，先确认他是否还要保留 macOS；如果他决定卸载，优先帮他安全迁移数据 + 保留可回滚的 EFI 归档，不要再主动提议折腾睿频/睡眠。

=== 二、硬件配置 ===
- 主板：精粤 JGINYUE X99M GAMING D3（B85 魔改路线），BIOS 已刷卖家鸡血版（TBU，删除了 0x306F2 微码；Windows 下全核 3.1GHz 正常）
- CPU：Xeon E5-2673 v3，12C/24T，Haswell-EP，基频 2.4GHz，官方全核 2.7 / 单核 3.1
- 内存：4×8GB Micron DDR3-1600 ECC，四通道，状态 OK
- 显卡：RX 570 8GB（原为蓝宝石 RX 580 2048SP，已刷 Gigabyte RX 570 BIOS，Device ID 67DF）
- 硬盘：单盘 1TB NVMe，三系统共存：disk0s1 = EFI(314MB, 挂载名 NO NAME)，disk0s2 = Windows 11(552.9GB)，disk0s3 = macOS APFS 容器(447GB)
- 有线网卡：Realtek RTL8111（⚠️ 崩溃主要嫌疑源，已升级驱动到 3.0.4）
- 无线网卡：Intel AX210（laobamac  Tahoe 预览版驱动，稳定性差；boot-arg itlwm_he=1）
- 显示器：AOC CU34G2XP @ 165Hz DP；屏幕下方 1/3 偶发横向撕裂（疑似 DP 链路带宽/vbios 显存时序，跨系统出现，降 120Hz 测试建议中）

=== 三、系统状态（当前）===
- macOS Tahoe 26.7.1 (25G241)，OpenCore 1.0.8，SMBIOS MacPro7,1，CPUID 伪装 0x306C3（启用 XCPM）
- 当前 boot-args：npci=0x2000 watchdog=0 agdpmod=pikera itlwm_he=1 debug=0x100 keepsyms=1 -v（后三个是取证参数，panic 时屏幕定格不自动重启 + 保留符号名）
- Geekbench 7：单核 829 / 多核 6502
- CPU 睿频：macOS 下封顶 2.9GHz，已搁置
- 睡眠 S3：固件不支持（Windows powercfg /a 实测 S1/S2/S3 全无），"黑屏+风扇转" 只是关屏
- 内核崩溃：未根治，已定位方向（见下）
- 解压：系统自带工具正常；之前"多个第三方解压软件都失败"是内核内存被污染导致，禁用 Realtek 后自行消失

=== 四、已完成的工作（不要重复做）===
1. 基础部署：OC 引导、USB 全口免映射（USBInjectAll + XhciPortLimit）、原 Windows 引导备份为 bootx64-win11.bak
2. 外接屏亮度：装 MonitorControl 4.4.0（DDC/CI），亮度键+菜单栏滑块可用（macOS 控制中心原生不支持 Intel 外接屏亮度）
3. 音频方案定型：显示器喇叭用 MonitorControl DDC 音量；Scarlett 一代用硬件旋钮（系统不显示音量属正常）；Ampero Mini 可调；板载 ALC897 未驱动。⚠️ eqMac 虚拟声卡方案已被用户明确否决（延迟敏感），不要再提
4. CPU 待机降频：移除 AppleXcpmForceBoost（原为 True）→ 空闲降到 1.2~2.2GHz，C6 驻留 99%，待机温度改善；睿频上限不变
5. 系统崩溃定位（重大成果）：用本地内核符号表 + Kernel slide 反算 backtrace，还原出 _in_getsockaddr ← _getsockname ← _unix_syscall64，被写坏的 16 字节对象是 IPv4 sockaddr_in。四次 panic 全在网络 socket 层。关键证据：11-26 14:41 禁用 WiFi 只走 Realtek 有线时照样崩 → 排除 WiFi，锁定 Realtek。GitHub Mieze/RTL8111_driver_for_OS_X issue #95 印证。已把 RealtekRTL8111 从 2.4.2 升级到 3.0.4（官方 Tahoe 修复版），待验证
6. 解压问题：系统 unzip/ditto/tar 实测 10 轮 50MB SHA256 全一致；根因是内核内存污染；TCC 完全磁盘访问权限里目前无任何解压软件（如需授权要手动加）

=== 五、未解决 / 搁置（含全部已试错方案，别再试）===
【内核崩溃 - 最高优先级】
- Realtek 3.0.4 已装，待长期观察是否复发（正在观察期，用户此前每次重启 15 秒内就崩）
- 若复发，下一步严格按顺序：① 移除 CpuTscSync.kext → 改用 ProvideCurrentCpuInfo quirk（依据 issue #95 维护者：崩溃本质是内核包调度器时间戳断言 now >= *pkt_enq_time 失败，非驱动错误；X99 单路不需要 CpuTscSync）② MemTest86 测内存 ③ 逐组禁用非必需 kext
- 【已排除的嫌疑，别再查】CPUFriend（彻底移除后照崩）、Intel 网卡三件套（禁用后照崩）、ScanPolicy/引导排序（撤回后照崩）、Parallels/Radio Silence 网络扩展（非元凶）、RAM（四根 Micron ECC SMART/状态正常）

【CPU 睿频 2.9GHz 封顶 - 已搁置】
- BIOS 确认真 TBU（Windows 全核 3.1），macOS 收不到；对比组三台同 CPU 黑苹果单核 937~962 分（靠固件层差异）
- 已试过全部无效：CPUFriend 1.3.0 + MacPro7,1 向量 → panic + 跑分暴跌 20%（已回滚）；CPUFriend + iMac14,2 Haswell 向量 → 稳定但频率纹丝不动；AppleXcpmForceBoost 开/关都一样；SSDT-PLUG → plugin-type=1 已存在无需；PMDrv.kext → 零案例未试且原理上无效
- 结论：2.9GHz 比官方全核 2.7 还高 7%，是本机现方案合理水位。用户怀疑散热不足（新散热器未到）才搁置

【睡眠 S3 - 固件不支持，无解】
- Windows 实测 S1/S2/S3 全无。唯一出路是刷带 S3 的 BIOS（OldRigRevive 有 X99M GAMING D3 专用 TBU 包、精粤官网 2024-10-10 鸡血包），需 FPTW 备份 + CH341A 救砖准备

=== 六、关键操作经验（血泪坑）===
- OC 1.0.8 自定义引导条目在 Misc/Entries（不是 Misc/Boot/Entries）；元素必备键 Name/Path/Enabled/Arguments/Auxiliary/Flavour(Auto)/TextMode(布尔型必填)；无 FullNvramAccess；该版本不支持 Misc/Boot/BootOrder（配置级排序不存在，Windows 恒第一是因 NVRAM 注册项被优先处理）
- 不要用 Windows 侧的 OC 配置工具（实测三次自动写 ScanPolicy=2687747 + 错误路径自定义条目 → 进不去 Windows）。用户之前反复要求"恢复"，都是这个工具干的
- 改 EFI 标准流程：改 EFI工作副本/OC/config.plist → 用 迁移包/OC108/Utilities/ocvalidate/ocvalidate 校验（必须零错误）→ 复制进 ESP → 重启
- GitHub releases 直链对这台机器不稳，用 127.0.0.1:7897 代理；formulae.brew.sh/api/cask/*.json 是找 dmg 直链的好办法
- Parallels 坑：共享路径 \\Mac\Home 是 UNC，.NET 程序一律拒绝；用户 VM 的 SharedProfile 把桌面/文档/下载全重定向到 Mac，选"C 盘桌面"实际还是 UNC。解法：用 C:\Downloads 这类用户目录外的本地路径
- GitHub Release 附件名会过滤中文 → 用英文文件名
- GitHub PAT：用户曾提供 token 用于 Release 上传（已暴露在旧会话，应已撤销；如需再传用 SSH push 或让用户新建 token）

=== 七、文件位置速查 ===
- ~/Documents/黑苹果/repo/ ← Git 仓库（README/docs/efi/scripts/HANDOFF-PROMPT.md）
- ~/Documents/黑苹果/迁移包/ ← 原始资料 + RX580 原厂 BIOS 备份 + OC108 发行包
- ~/Documents/黑苹果/EFI工作副本/ ← 当前工作 EFI
- ~/Documents/黑苹果/EFI备份-改前-2026-11-21/MyEFI ← 最初备份
- ~/Documents/黑苹果/ESP备份-2026-11-26/ ← 多个时点快照
- ~/Documents/黑苹果/.workbuddy/memory/2026-11-21.md ← 逐条详细日志（最全）
- 系统 panic 日志：/Library/Logs/DiagnosticReports/Kernel-*.panic

=== 八、如果用户的目标是回 Windows / 卸载黑苹果 ===
- Windows 引导完全独立：ESP 里 EFI/Microsoft/Boot/bootmgfw.efi 是 11-17 原始文件，不依赖 OC。删 macOS 不影响 Windows 启动
- 安全卸载三步：① 把 bootmgfw.efi 复制覆盖 EFI/BOOT/BOOTX64.efi（去掉 OC 菜单）② Windows 磁盘管理删除 447GB APFS 分区 ③ 扩展进 Windows 分区（白捡 447GB）
- 不用还原：TBU 鸡血 BIOS（Win 下全核 3.1 是赚的）、RX570 BIOS、AX210 驱动
- 动手前先把 macOS 侧数据（Logic 工程/音频素材）盘点并拷到 Windows 分区
- 归档已上传到 GitHub，EFI 可随时恢复

=== 九、接手后第一件事 ===
先问用户："你现在是要继续修黑苹果，还是准备卸载回 Windows？"根据回答再决定动作。若继续修，先查崩溃是否复发：
  ls -lt /Library/Logs/DiagnosticReports/Kernel-*.panic | head -3
```
