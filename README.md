# 黑苹果 X99 + Xeon E5-2673 v3 + Tahoe 26 项目归档

> 归档时间：2026-11-26
> 状态：**基本可用，崩溃问题未根治（已定位到方向），睿频问题搁置**
> 用途：中断后恢复开发用。所有"已试过但无效"的方案都记录在案，避免重复踩坑。

---

## 一、硬件配置

| 部件 | 型号 | 备注 |
|---|---|---|
| 主板 | 精粤 JGINYUE X99M GAMING D3 | B85 魔改路线，**BIOS 已刷卖家鸡血版（TBU）** |
| CPU | Intel Xeon E5-2673 v3 | 12C/24T，Haswell-EP，基频 2.4GHz，官方全核 2.7 / 单核 3.1 |
| 内存 | 4×8GB Micron DDR3-1600 ECC (36JSF1G72PZ-1G6K1) | 四通道，SMART 正常 |
| 显卡 | AMD RX 570 8GB | 原为 RX 580 2048SP，**已刷 Gigabyte RX 570 BIOS（Device ID 67DF）** |
| 硬盘 | UB530-1TB NVMe | 单盘三系统：EFI + Windows 11 + macOS APFS |
| 有线网卡 | Realtek RTL8111 | ⚠️ **崩溃主要嫌疑源**，驱动已升级 3.0.4 |
| 无线网卡 | Intel AX210 | 用 laobamac 的 Tahoe 预览版驱动，**稳定性差** |
| 显示器 | AOC CU34G2XP | 3440×1440 @ 165Hz，DP 连接 |
| 声卡 | 板载 ALC897 + Focusrite Scarlett 2i4（USB） | 板载未驱动，用 USB 声卡 |

## 二、系统状态

| 项目 | 状态 |
|---|---|
| macOS | **Tahoe 26.7.1 (25G241)** |
| 引导 | OpenCore 1.0.8，ESP = disk0s1（挂载名 `NO NAME`） |
| SMBIOS | MacPro7,1 |
| CPUID 伪装 | 0x306C3（Haswell 桌面，为启用 XCPM） |
| 内核崩溃 | ⚠️ **未根治**，kalloc 内存 use-after-free，已锁定网络栈路径 |
| CPU 睿频 | 封顶 2.9GHz（官方全核 2.7，鸡血理论 3.1）——**已搁置** |
| 睡眠 S3 | ❌ 固件不支持（Windows `powercfg /a` 实测 S1/S2/S3 全无） |
| 跑分 | Geekbench 7：单核 829 / 多核 6502 |
| 解压功能 | ✅ 系统自带工具正常；第三方软件需注意 TCC 权限 |

## 三、已解决 ✅

### 1. 基础部署
- macOS Tahoe 26.7.1 部署在 NVMe APFS 分区，OC 引导，ESP 内 `bootx64.efi` 由 OC 接管（原 Windows 引导备份为 `bootx64-win11.bak`）
- USB 24 个口全部正常（USBInjectAll + XhciPortLimit，未做定制映射）

### 2. 外接屏亮度
- 安装 **MonitorControl 4.4.0**（DDC/CI 协议），亮度键与菜单栏滑块可用
- 说明：macOS 控制中心不支持 Intel 平台的外接屏亮度，这是苹果的设计限制

### 3. 音频
- 显示器喇叭：MonitorControl DDC 音量
- Focusrite Scarlett 2i4（一代）：硬件旋钮控制，系统不显示音量属正常
- HOTONE Ampero Mini：系统音量可调
- 板载 ALC897 未驱动（需要 VoodooHDA，暂不需要）

### 4. CPU 待机降频
- **移除 `AppleXcpmForceBoost`**（原 EFI 里是 True）
- 效果：空闲频率降到 1.2~2.2GHz，C6 深睡驻留 99%，待机温度明显下降
- 代价：睿频上限不变（仍 2.9GHz），但不再全时高频

### 5. 系统崩溃定位（未根治但方向明确）
**现象**：不定期内核 panic，签名固定为 `[kalloc.type.varX.16]: element modified after free`，被写坏的 16 字节对象内容固定（`sin_len=1` + 端口字段 `0x8040`）——即 IPv4 的 `sockaddr_in` 结构。

**定位方法**：用本地内核符号表 + Kernel slide 反算 backtrace 每一帧，还原出调用栈：
```
_in_getsockaddr  ← IPv4 地址结构处理
_getsockname     ← socket 系统调用
_unix_syscall64  ← 系统调用入口
```
四次 panic 全部落在网络 socket 层（`getsockname` / `recvfrom` / `soreceive`）。

**关键证据**：11-26 14:41 那次崩溃时 WiFi 驱动已禁用、系统只走 Realtek 有线，照样崩在 `recvfrom` → **排除 WiFi，锁定 Realtek**。

**外部印证**：`Mieze/RTL8111_driver_for_OS_X` 仓库 issue #95 标题即 "Kernel Panics on Mac OS 26.2 (Tahoe)"。

**已做的修复**：RealtekRTL8111 从 2.4.2 升级到 **3.0.4**（官方 Tahoe 修复版，加了 AppleVTD 支持 + 重做接收缓冲区分配）。**待长期验证**。

**副作用已经被验证**：禁用 Realtek 驱动期间，解压失败问题**自行消失**——证明内核内存污染确实会污染用户态程序。

### 6. 解压问题
- 系统自带 `unzip`/`ditto`/`tar` 实测全部正常（10 轮 50MB 数据 SHA256 校验一致）
- 第三方软件失败的原因是**内核内存被 Realtek 驱动污染**（见上）
- 另需注意：TCC「完全磁盘访问权限」里目前**没有任何解压软件**，遇到读不到文件的情况需要手动授权

## 四、未解决 / 搁置 ⏸️

### 1. 内核崩溃（最高优先级）
状态：Realtek 3.0.4 已装，**待观察是否复发**。

如果继续崩溃，下一步排查顺序：
1. **移除 `CpuTscSync.kext`，改用 `ProvideCurrentCpuInfo` quirk**
   - 依据：issue #95 里维护者指出崩溃本质是内核包调度器断言 `now >= *pkt_enq_time` 失败（时间戳在未来），**不是驱动错误**，而是系统时间不同步
   - X99 单路平台不需要 CpuTscSync，官方方案是 `ProvideCurrentCpuInfo`
2. 内存硬件检测（MemTest86，排除 DIMM 故障）
3. 逐组禁用非必需 kext（SMCProcessor / SMCSuperIO / NVMeFix / RestrictEvents）

### 2. CPU 睿频封顶 2.9GHz（已搁置）
- BIOS 已确认是 TBU 鸡血版（删除了 0x306F2 微码，Windows 下全核 3.1GHz 正常）
- macOS 下无论 ForceBoost 开关、无论注入哪个机型的 CPUFriend 向量，都封顶 2.9GHz
- **已试过全部无效**（详见 `docs/进度报告.md`）：
  - CPUFriend 1.3.0 + MacPro7,1（Xeon W）向量 → **内核 panic，已回滚**
  - CPUFriend + iMac14,2（Haswell 桌面）向量 → 稳定但频率无变化
  - PMDrv.kext（2016 年）→ 社区零案例，未试
  - SSDT-PLUG → `plugin-type=1` 已存在，无需
- 结论：2.9GHz 是本机在现有方案下的合理水位，比官方全核 2.7 还高 7%
- **搁置原因**：用户怀疑散热不足（新散热器未到货），待硬件更换后再评估

### 3. 睡眠 S3
- **固件层面不支持**：Windows `powercfg /a` 实测 S1/S2/S3 全部不可用
- 表现为"黑屏+风扇转+鼠标可唤醒"，实为只关屏
- 可能出路：刷带 S3 的 BIOS（OldRigRevive 有 X99M GAMING D3 专用 TBU 包；精粤官网有官方鸡血 BIOS 2024-10-10 版），需 FPTW 备份 + CH341A 准备

## 五、关键文件位置

| 内容 | 路径 |
|---|---|
| 迁移包（原始资料 + BIOS 备份 + OC 1.0.8 发行包） | `~/Documents/黑苹果/迁移包/` |
| 当前可用 EFI（工作副本） | `~/Documents/黑苹果/EFI工作副本/` |
| EFI 改动前备份 | `~/Documents/黑苹果/EFI备份-改前-2026-11-21/MyEFI` |
| ESP 快照（含禁用 Realtek 前） | `~/Documents/黑苹果/ESP备份-2026-11-26/` |
| 原始显卡 BIOS 备份 | `迁移包/Ellesmere-580原厂BIOS备份.rom` |
| U 盘原始包 | `/Volumes/OPENCORE/`（迁移包.zip + 提示词.md） |

**ESP 挂载**：`sudo diskutil mount disk0s1`（挂载点 `/Volumes/NO NAME`）
**Windows 侧访问 ESP**：管理员 cmd → `mountvol Z: \\?\Volume{1770b117-c67f-4d92-a1c8-de562b624af1}`

## 六、日常操作备忘

### 改 EFI 的正确姿势
1. 改 `EFI工作副本/OC/config.plist`
2. 用 `迁移包/OC108/Utilities/ocvalidate/ocvalidate` 校验（**必须零错误**）
3. 复制到 ESP
4. 重启

### OC 1.0.8 配置的两个坑（已踩）
- **自定义引导条目在 `Misc/Entries`**，不是 `Misc/Boot/Entries`
- `TextMode` 在 1.0.8 是**布尔型**，且必填
- 该版本**不支持** `Misc/Boot/BootOrder`（配置级排序功能不存在）

### 不要用 Windows 侧的 OC 配置工具
实测三次被它自动写入 `ScanPolicy=2687747`（屏蔽设备扫描）+ 错误路径的自定义 Windows 条目，导致进不去 Windows、看不到 macOS 启动项。

## 七、已知踩坑清单

| 坑 | 教训 |
|---|---|
| 改 VBIOS 用"改2字节"方式 | 会黑屏，必须刷完整 BIOS 包 |
| 格 U 盘前不列内容 | 曾误删 PE 环境 |
| CPUFriend 在 Tahoe + 伪装 Haswell-EP | 必 panic（kalloc），不要再试 |
| GitHub 直连不稳 | 用 `127.0.0.1:7897` 代理 |
| Parallels 共享 Mac 文件夹 | `\\Mac\Home` 是 UNC 路径，.NET 程序一律拒绝，需关掉文件夹重定向或让程序用本地盘符路径 |
| Realtek 网卡驱动（≤2.4.2） | Tahoe 下污染内核内存 → 崩溃 + 用户态程序异常 |

---

## 恢复开发时的第一步

```bash
# 1. 挂载 ESP
sudo diskutil mount disk0s1

# 2. 看当前实际配置
plutil -p "/Volumes/NO NAME/EFI/OC/config.plist" | head -50

# 3. 检查有没有新的崩溃
ls -lt /Library/Logs/DiagnosticReports/Kernel-*.panic | head -3
```

优先确认：**Realtek 3.0.4 装上后，崩溃是否还复发。**
