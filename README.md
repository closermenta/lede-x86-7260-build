# LEDE (x86_64 UEFI) + Intel Wireless-AC 7260 云编译工程

本工程基于 [coolsnowwolf/lede](https://github.com/coolsnowwolf/lede)（BleachWrt 的上游源码），已针对当前软路由硬件预设了以下配置：

- **架构与引导**：`x86/64`、`UEFI`（生成 `*-squashfs-combined-efi.img.gz`）
- **分区大小**：`/boot` `64 MiB`、`rootfs` `1024 MiB`（与当前 `nvme0n1p1` / `nvme0n1p2` 一致）
- **默认 LAN IP**：`192.168.2.199`（可在触发编译时修改）
- **无线驱动与固件**：`kmod-cfg80211`、`kmod-mac80211`、`kmod-iwlwifi`、`iwlwifi-firmware-iwl7260`、`wireless-regdb`、`iw`、`wpad-openssl`
- **有线网卡与常用插件**：`kmod-r8168`、`pciutils`、`usbutils`、`htop`、Argon 主题、OpenClash、PassWall、iStore、DockerMan、DiskMan、TurboACC、TTYD 等
- **可选蓝牙**：触发编译时勾选 `enable_bluetooth` 即可附加 `kmod-bluetooth` 与 `ibt-firmware`（对应 `USB 8087:07dc`）

> 说明：`bleach1991/lede` GitHub 仓库本身只存放 `README.md` 与截图，不含完整源码；因此本工作流直接从其上游 `coolsnowwolf/lede` + 第三方软件源编译。

---

## 一、上传到 GitHub（无需安装 git）

1. 登录 GitHub，点击右上角 **+** → **New repository**，新建一个仓库（建议设为 Public 或 Private 均可，例如 `lede-x86-7260-build`）。
2. 在新建的空仓库页面点击 **uploading an existing file**（或点击 **Add file → Upload files**）。
3. 将本文件夹内的目录和文件上传到仓库根目录，确保保持如下路径结构：
   - `.github/workflows/build-openwrt.yml`
   - `configs/x86_64-7260.config`
   - `scripts/diy-part1.sh`
   - `scripts/diy-part2.sh`
   - `README.md`
   > 提示：浏览器拖拽上传有时会忽略隐藏文件夹 `.github`，可在 GitHub 网页上点 **Add file → Create new file**，输入路径 `.github/workflows/build-openwrt.yml` 后直接粘贴内容保存。
4. 点击 **Commit changes** 提交。

---

## 二、触发 GitHub Actions 云编译

1. 打开仓库的 **Actions** 标签页（如首次使用，点击允许启用 Workflows）。
2. 左侧选择 **Build OpenWrt x86_64 (Intel 7260)**。
3. 点击右侧 **Run workflow**，按需确认参数：
   - `lan_ip`：默认 `192.168.2.199`
   - `enable_bluetooth`：是否同时编译 Intel 7260 蓝牙驱动（默认 `false`）
   - `publish_release`：是否自动发布到 GitHub Releases（默认 `true`）
4. 点击绿色按钮 **Run workflow** 开始编译，通常耗时 **1.5–3 小时**。

---

## 三、下载产物

编译完成后，前往仓库的 **Releases** 页面（或该次 Action 运行页面底部的 **Artifacts**）下载：

- **`*-squashfs-combined-efi.img.gz`**：可直接刷入 UEFI 硬盘的系统镜像
- **`kmods-x86_64.tar.gz`**：务必妥善保留！这是与该镜像**完全同内核**的 `kmod-*` 内核模块包集合，以后需要补装其他驱动时可直接离线安装，无需重新整包编译
- **`sha256sums`**：镜像校验值
- **`config.buildinfo`**：实际编译生效的配置快照

---

## 四、刷入前备份与刷入后验证

1. **刷机前务必备份**：
   - 在 LuCI `系统 → 备份与升级` 中导出配置备份。
   - **重要**：当前硬盘存在约 `118 GiB` 的 `nvme0n1p3` 分区，刷写 `combined-efi.img.gz` 会覆盖整盘分区表。若 `nvme0n1p3` 中存有 Docker 数据或其他重要文件，请先备份到外部存储。
2. **默认登录信息**：
   - 管理地址：`http://192.168.2.199`（或你自定义的 `lan_ip`）
   - 用户名：`root`
   - 默认密码：`password`（Lean LEDE 默认密码）
3. **刷入后启用无线**：
   - 进入 LuCI `网络 → 无线` 查看 `Intel Wireless-AC 7260`；若未自动生成配置，SSH 执行：
     ```sh
     wifi config
     /etc/init.d/network reload
     ```
   - 注意：Intel 7260 受固件 LAR 地区限制影响，在 OpenWrt 下更适合作为 **无线客户端（STA）** 连接上级 Wi-Fi；5GHz AP 模式可能不可用。
