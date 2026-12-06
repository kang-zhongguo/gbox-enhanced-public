# GBox Enhanced（GBox 增强修改版）

> 基于 GBox `1.8.4.02` (versionCode 1080402) 的 smali 补丁版本。
> 本仓库**不包含** GBox 原始 APK 与反编译源码，仅包含补丁说明、smali diff 与构建脚本。请自行获取原版 APK 并按脚本构建。

## ⚠️ 免责声明 / 法律说明

- GBox 是商业闭源软件，版权归原厂商所有。本仓库仅提供**个人学习研究用途**的补丁说明，不分发任何原厂二进制文件。
- 修改版 APK 请**勿公开分发**（DMCA 风险自负），仅限个人设备使用。
- 使用本补丁产生的任何问题（稳定性、封号、数据丢失等）与本仓库作者无关。

## 增强内容

针对 **学而思学习机（TALIH-PD3P，MT8786，Android 13 定制 ROM）** 等受限设备：

### 1. 权限检测永远通过（解决图标点不动）
TAL ROM 会把 GBox 申请的运行时权限标记为「永久拒绝」，导致：
- GBox 主页的应用图标点了永远卡在权限申请循环
- 首页出现「必要权限」横幅

补丁（共 6 处）：

| 文件 | 方法 | 修改 |
|---|---|---|
| `permissions/dispatcher/g.smali` | `a()` | 权限分发器检查永远返回已授权（**图标点击拦截点**） |
| `com/gbox/android/utils/PermissionUtils.smali` | `i()` `k()` `l()` | 存储权限检查永远 true |
| `com/gbox/android/utils/PermissionUtils.smali` | `j()` | 「安装未知应用」检查永远 true |
| `androidx/core/content/ContextCompat.smali` | `checkSelfPermission()` | 永远返回 GRANTED |

### 2. 主页「Google Play 商店」条目强制显示
GBox 云端配置 `gpOpen` 控制主页是否显示 Play 商店入口。重装后设备指纹变化，服务器可能下发 `gpOpen=false`，主页的 Play 商店就“消失”了。

补丁：

| 文件 | 方法 | 修改 |
|---|---|---|
| `com/gbox/android/response/CommonConfig.smali` | `isGpOpen()` | 永远返回 true |
| `com/gbox/android/response/CommonConfig_BK.smali` | `isGpOpen()` | 永远返回 true |

### 3. 版本号
`versionCode 1080403` / `versionName 1.8.4.02-enhanced`，便于区分。

## 构建方法

需要：JDK 8+、apktool 2.9.3、uber-apk-signer 1.3.0，以及原版 GBox APK（自行获取）。

```bash
java -jar apktool_2.9.3.jar d -f -o gbox-dec gbox.apk
cd gbox-dec
patch -p1 < ../patches/g.patch
patch -p1 < ../patches/PermissionUtils.patch
patch -p1 < ../patches/ContextCompat.patch
patch -p1 < ../patches/CommonConfig.patch
patch -p1 < ../patches/CommonConfig_BK.patch
cd ..
java -jar apktool_2.9.3.jar b --use-aapt2 -o gbox-enhanced-unsigned.apk gbox-dec
java -jar uber-apk-signer-1.3.0.jar -a gbox-enhanced-unsigned.apk --allowResign
```

本仓库不提供 Release、不附带成品 APK、不包含原版或备份数据文件。
