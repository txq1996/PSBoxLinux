# openUBMC Firmware Upgrade V4

BMC 固件自动升级工具。支持 IPv4 / IPv6 link-local 连接，开机自启，失败自动重试。

## 目录结构

```
upgrade_bmc_v4/
├── upgrade_firmware       # 主程序（编译后）
├── upgrade_firmware.c     # 源码
├── upgrade_config.txt     # 配置文件
├── monitor_upgrade.sh     # 监控重试脚本
├── install_upgrade.sh     # 一键安装
├── uninstall_upgrade.sh   # 一键卸载
├── upgrade-firmware.service  # systemd 服务
├── upgrade_log.txt        # 运行日志（自动生成）
├── image.hpm              # BMC 固件镜像
├── SSL.p12                # HTTPS 证书
└── MD5.txt                # 镜像校验
```

## 快速开始

### 安装

```bash
cd /root/upgrade_bmc_v4
./install_upgrade.sh
```

脚本会自动：
- 检测并安装依赖（gcc、sshpass、telnet）
- 编译 `upgrade_firmware`
- 安装并启用 systemd 服务
- 可选立即启动升级

### 卸载

```bash
cd /root/upgrade_bmc_v4
./uninstall_upgrade.sh
```

## 配置文件

编辑 `upgrade_config.txt`：

```ini
# BMC SSH 登录凭据
ssh_user=Administrator
ssh_password=Admin@9000000

# 升级后 BMC 的日期时间
set_date=2026-05-09

# 升级后 BMC 的网络配置
set_ip=192.168.2.100
set_netmask=255.255.255.0
set_gateway=192.168.2.1

# 固件和证书文件
image_file=image.hpm
ssl_file=SSL.p12

# 升级后 BMC 的管理员密码
bmc_password=Admin@999888

# ---- 连接方式（以下三项控制 BMC 的连接方式）----

# BMC IP 地址
#   IPv4 示例: 192.168.2.100  → 使用 ssh user@ip / telnet ip
#   IPv6 示例: fe80::9e7d:a3ff:fe28:6ffa  → 配合 bmc_interface 使用 link-local
#   留空     → 使用默认值 fe80::9e7d:a3ff:fe28:6ffa
bmc_ip=

# BMC 网络接口（仅 IPv6 link-local 时需要）
#   示例: veth, eth0
#   IPv4 时此字段无效，可留空
bmc_interface=

# 最大重试次数（升级失败后，监控脚本重试的总次数）
max_retry_count=3
```

### 连接方式对照表

| bmc_ip | bmc_interface | 连接方式 |
|--------|---------------|----------|
| `192.168.2.100` | 任意或留空 | 直接 SSH/Telnet 到该 IPv4 地址 |
| `fe80::9e7d:a3ff:fe28:6ffa` | `veth` | IPv6 link-local，通过指定接口 |
| 留空 | 留空 | 使用默认值 `fe80::9e7d:a3ff:fe28:6ffa%veth` |

## 升级流程

程序分为 10 个步骤，按顺序执行：

| 步骤 | 功能 | 说明 |
|------|------|------|
| 1 | 加载 veth 驱动 | modprobe + ifconfig，并验证 SSH 连通性 |
| 2 | 传输固件 | SCP 上传 image.hpm 到 BMC |
| 3 | 刷写固件 | 通过 ipmitool 执行固件升级，轮询状态 |
| 4 | 打印 MC info | 验证固件版本 |
| 5 | 修改 BMC 密码 | 设置管理员密码 |
| 6 | Telnet 设置日期 | 同步 BMC 系统时间，修复权限 |
| 7 | 传输 SSL 证书 | SCP 上传 SSL.p12 |
| 8 | 导入证书 | 通过 SSH 执行证书导入命令 |
| 9 | 设置 IP | 配置 BMC 网络地址 |
| 10 | 登录策略 | 设置首次登录密码提示而非强制 |

## 运行模式

### 服务模式（开机自启）

安装后默认启用，每次开机自动执行所有步骤。

**重复开机不会重复刷写**：
- 成功后日志会记录 `[SUCCESS] All steps completed successfully`
- 下次开机 monitor 脚本检测到该记录，直接退出
- 如需重新刷写：`rm -f /root/upgrade_bmc_v4/upgrade_log.txt`

### 手动交互模式

```bash
cd /root/upgrade_bmc_v4 && ./upgrade_firmware
```

显示菜单，选择单个步骤或全部执行。

### 命令行模式

```bash
# 从步骤 1 开始自动执行
./upgrade_firmware --auto 1

# 从步骤 5 开始执行（用于断点续传）
./upgrade_firmware --auto 5
```

## 失败重试机制

```
upgrade-firmware.service
  └─ monitor_upgrade.sh  ← 独立监控进程
       └─ upgrade_firmware --auto N
            ├─ 成功 → monitor 退出（0）
            └─ 失败 → 返回步骤编号 N
                      ↓
               等待 120 秒
                      ↓
               upgrade_firmware --auto N
                      ↓
               重复直到成功或达 max_retry_count
```

- 每个步骤内部也会重试 3 次（间隔 2 秒）
- 整轮失败后 **monitor 脚本等待 2 分钟**再重试
- 重试从**失败的步骤**继续，不从头开始
- 达到 `max_retry_count` 次后放弃（默认 3 次）

## 日志说明

`upgrade_log.txt` 记录所有关键事件：

```
[2026-06-16 12:00:00] [FAIL] Step 3 failed: ...
[2026-06-16 12:02:00] [RETRY] Starting retry from Step 3 ...
[2026-06-16 12:05:00] [SUCCESS] All steps completed successfully
```

## 注意事项

1. **路径依赖**：程序使用相对路径加载配置和日志。移动目录后需更新 systemd 服务中的 `ExecStart` 和 `WorkingDirectory`，或在新位置重新执行 `install_upgrade.sh`
2. **SELinux**：在 CentOS/RHEL/CTyunOS 等系统上，SELinux Enforcing 模式下需使用 `/bin/bash` 前缀执行脚本（安装脚本已自动处理）
3. **网络要求**：升级过程中主机须与 BMC 网络连通（veth 或直连网线）
4. **电源要求**：固件刷写期间请勿断电
5. **sshpass**：程序使用 sshpass 进行非交互 SSH 认证，安装脚本会自动安装
6. **配置文件密码**：`upgrade_config.txt` 包含明文密码，建议安装后限制权限：`chmod 600 upgrade_config.txt`
