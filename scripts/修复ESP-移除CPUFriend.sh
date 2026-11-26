#!/bin/bash
# ESP 修复脚本：移除 CPUFriend（崩溃元凶），保留用户全部其他配置（含 itlwm 网卡参数）
# 用法：sudo bash "/Users/huyang/Documents/黑苹果/修复ESP-移除CPUFriend.sh"

set -e
ESP="/Volumes/NO NAME"
OC="$ESP/EFI/OC"
BACKUP_DIR="/Users/huyang/Documents/黑苹果/ESP备份-2026-11-25"

echo "== 1/6 挂载 ESP =="
mountpoint -q "$ESP" 2>/dev/null || [ -d "$ESP/EFI" ] || diskutil mount disk0s1
if [ ! -d "$OC/Kexts" ]; then
    echo "错误：ESP 未挂载成功（$OC 不存在），中止"
    exit 1
fi

echo "== 2/6 备份当前 ESP config =="
mkdir -p "$BACKUP_DIR"
cp "$OC/config.plist" "$BACKUP_DIR/config.plist.bak-$(date +%H%M%S)"
cp -R "$OC/Kexts" "$BACKUP_DIR/Kexts.bak-$(date +%H%M%S)" 2>/dev/null || true
echo "备份目录: $BACKUP_DIR"

echo "== 3/6 修改 config（只摘除 CPUFriend 相关，保留其余全部）=="
/usr/bin/python3 << 'PYEOF'
import plistlib
p = '/Volumes/NO NAME/EFI/OC/config.plist'
with open(p, 'rb') as f:
    c = plistlib.load(f)

add = c['Kernel']['Add']
before = [e['BundlePath'] for e in add]
add2 = [e for e in add if 'CPUFriend' not in e.get('BundlePath', '')]
removed = [n for n in before if 'CPUFriend' in n]
c['Kernel']['Add'] = add2

nv = c['NVRAM']['Add']['7C436110-AB2A-4BBB-A880-FE41995C9F82']
ba = nv.get('boot-args', '')
if '-cpufbeta' in ba:
    nv['boot-args'] = ' '.join(x for x in ba.split() if x != '-cpufbeta')
print('  移除的 kext 注册:', removed)
print('  原 boot-args:', ba)
print('  新 boot-args:', nv['boot-args'])

with open(p, 'wb') as f:
    plistlib.dump(c, f)
PYEOF

echo "== 4/6 删除 CPUFriend kext 文件 =="
rm -rf "$OC/Kexts/CPUFriend.kext"
rm -rf "$OC/Kexts/CPUFriendDataProvider.kext"
ls "$OC/Kexts/"

echo "== 5/6 ocvalidate 校验 =="
"/Users/huyang/Documents/黑苹果/迁移包/OC108/Utilities/ocvalidate/ocvalidate" "$OC/config.plist"

echo "== 6/6 完成 =="
echo "CPUFriend 已移除，itlwm 等 全部保留。请重启生效。"
echo "重启后观察：如果 2~3 天不再出现 kalloc panic，崩溃问题即解决。"
