# LazySU

基于 **SukiSU Nova v3.0.0** 二改的 Android 内核 root 管理器 + GKI LKM 方案。

## 管理器

- 应用名：**LazySU**
- 包名：**com.lazysu.yydsnb**
- 版本：**v.91.78**（versionCode `91078`）
- 架构：arm64-v8a
- 最低系统：Android 7.0（API 24）
- 签名证书 SHA-256：`ad24095bdf74baa4de5eae93f782a9d32c9eda4edc751694af433ec1fefac5cf`

APK 和 LKM 都在 [Releases](../../releases/latest) 里。

## 内核端

内核只认：

```c
KSU_PACKAGE_NAME   = "com.lazysu.yydsnb"
KSU_EXPECTED_SIZE  = 0x371
KSU_EXPECTED_HASH  = "ad24095bdf74baa4de5eae93f782a9d32c9eda4edc751694af433ec1fefac5cf"
KSU_VERSION        = 91078
```

原 `com.sukisu.nova` 和其他签名不会被授权为 manager。

## GKI LKM

已编译两个架构、每个架构 8 个 KMI：

| KMI | 内核 |
|---|---|
| android12-5.10 | 5.10 |
| android13-5.10 | 5.10 |
| android13-5.15 | 5.15 |
| android14-5.15 | 5.15 |
| android14-6.1 | 6.1 |
| android15-6.6 | 6.6 |
| android16-6.12 | 6.12 |
| android17-6.18 | 6.18 |

下载后按手机 `uname -r` 选择对应 KMI；**不要跨 KMI 刷**。  
5.4 / 5.9 / 非 GKI 厂商内核需要把 `kernel/` 合入内核源码重编。

## 编译

Actions → **Build LazySU LKM** → Run workflow，可选 `arch=arm64` / `x86_64` / `both`。

## 刷入

1. 卸载旧管理器；
2. 安装 `LazySU_v91.78.apk`；
3. **已有 root**：LazySU → 安装 → **Direct install (Recommended)**，会自动用 APK 内置的、匹配当前 KMI 的 LKM；
4. **首次/无 root**：LazySU → 安装 → **Use local LKM file**，选对应 KMI 的 `*_kernelsu.ko` + 本机 `boot.img`/`init_boot.img`；
5. fastboot 刷入 patched image；
6. 重启。

刷机有风险，先备份原厂 boot/init_boot。

## 许可

基于 GPL-3.0 的 SukiSU Nova / KernelSU，仅供学习与自用。
