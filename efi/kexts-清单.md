# Kext 清单（ESP 实际状态，2026-11-26）

OpenCore 1.0.8 / macOS Tahoe 26.7.1 / SMBIOS MacPro7,1

| 状态 | Kext | 版本 | 说明 |
|---|---|---|---|
| 启用 | `Lilu.kext` | 1.7.3 | 核心补丁框架（必须第一个加载） |
| 启用 | `VirtualSMC.kext` | 1.3.8 | SMC 模拟（必需） |
| 启用 | `BlueToolFixup.kext` | 2.7.3 | Intel 蓝牙修复 |
| 启用 | `AppleMCEReporterDisabler.kext` | 1.2 | 屏蔽 MCE 上报（X99 必需） |
| 启用 | `CpuTscSync.kext` | 1.1.3 | TSC 同步（⚠️ 疑似与网络栈 panic 相关，待验证） |
| 启用 | `NVMeFix.kext` | 1.1.4 | NVMe 电源管理修复 |
| 启用 | `RealtekRTL8111.kext` | 3.0.4 | 有线网卡（3.0.4 Tahoe 修复版，待验证） |
| 启用 | `RestrictEvents.kext` | 1.1.7 | CPU 名称显示/事件抑制 |
| 启用 | `SMCProcessor.kext` | 1.3.8 | CPU 温度传感器 |
| 启用 | `SMCSuperIO.kext` | 1.3.8 | 主板传感器 |
| 启用 | `USBInjectAll.kext` | 1.0 | USB 端口注入（未定制映射） |
| 启用 | `WhateverGreen.kext` | 1.7.1 | 显卡补丁（RX 570 67DF 注入） |
| 启用 | `AirportItlwm.kext` | 2.4.0 | Intel WiFi（laobamac Tahoe 预览版，稳定性差） |
| 启用 | `IntelBluetoothFirmware.kext` | 2.4.0 | Intel 蓝牙固件 |
| 启用 | `IntelBTPatcher.kext` | 2.4.0 | Intel 蓝牙补丁 |

## boot-args

```
npci=0x2000 watchdog=0 agdpmod=pikera itlwm_he=1 debug=0x100 keepsyms=1 -v
```

## 已启用的 Kernel Quirks

```
AppleXcpmCfgLock = True
AppleXcpmExtraMsrs = True
CustomSMBIOSGuid = True
DisableIoMapper = True
DisableIoMapperMapping = True
DisableLinkeditJettison = True
DisableRtcChecksum = True
IncreasePciBarSize = True
PanicNoKextDump = True
PowerTimeoutKernelPanic = True
SetApfsTrimTimeout = -1
XhciPortLimit = True
```

## SMBIOS

- SystemProductName: `MacPro7,1`
- CPUID 伪装: 0x306C3（Haswell 桌面，为启用 XCPM）
- ScanPolicy: 0（0 = 全设备扫描）
- Timeout: 5 秒
