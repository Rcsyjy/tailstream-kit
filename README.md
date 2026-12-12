# Tailstream Kit · 一键远程串流
**v0.1.0-preview** · Windows 11 主机 → iPhone / iPad / Windows 客户端

把安装和诊断放在同一个入口。Windows 主机装 **Sunshine + Tailscale**；Windows 客户端装 **Moonlight + Tailscale**。iOS / iPadOS 端由你从 App Store 安装，不做旁加载。无需在路由器上做端口转发。

## 第一次怎么用
1. 解压整个目录，Windows 双击 `Setup.cmd`。被控电脑选 **1**，另一台 Windows 客户机选 **2**。需要 Windows 的 **App Installer/WinGet**，UAC、许可和上游安装提示照常显示。已装组件不自动升级。
2. 主机与手机登录同一个 **Tailscale 网络**。iPhone/iPad 安装 [Tailscale](https://tailscale.com/download/ios) 和 [Moonlight](https://moonlight-stream.org/)，按系统提示允许 Tailscale 添加 VPN 配置。如果 Karing 启用后 Tailscale 断开，**先暂停 Karing，再用 Tailscale**；本工具不改 VPN，也不需要设置 exit node。
3. 在主机本机打开 **https://localhost:47990**，创建 Sunshine 登录账号，并确认 **UPnP 关着**。只在主机本机核对这个准确的 localhost 地址；默认自签名证书可能提示不受信任，不要把“忽略证书”应用到其他地址或全系统。已有配置不会被脚本重写。
4. 主机重开 `Setup.cmd` 选 **4**，抄下本机 Tailscale IPv4。手机 Moonlight 用「＋」手动添加该地址。点击主机后，**把手机显示的 PIN 输入主机本机 Sunshine**。不把密码、PIN、私有 IP 或 Tailscale 密钥发到群或 GitHub。建议第一次在主机旁配好。
5. 手机关 Wi‑Fi 改 4G/5G，确认 Tailscale 仍连接，播放 **Desktop**。先用 **1080p/60 fps** 跑起来，再调清晰度和码率。开测时主机保持唤醒。Windows 无人值守模式是可选项，本工具不会启用，也不保证重启未登录后可捕获图像。

## 连接不上时
- **选项 4 只核对本机**：Tailscale 的状态、Tailscale IPv4，以及 localhost:47990 的 TCP 监听。成功不代表客户端可达，也不代表视频、配对或 UDP 正常。
- **主机已添加，但卡顿**：播放时在 Windows 主机用 `tailscale status` 查对应客户端是 direct 还是 relay；从中继走时，先降低码率，再判断能否直连。不要用脱离现场的单个延迟数承诺体验。
- **Tailscale 已连接，Moonlight 找不到主机**：确认用了手动添加和主机的 Tailscale IP；检查 tailnet 访问规则和 Sunshine 安装器留下的 Windows 防火墙规则。不建议关闭防火墙或公网暴露管理页。组网只加你信任的设备。
- **选项 4 的脚本被拦**：检查自己下载的包与脚本内容。对信任的单个 `Doctor.ps1` 可在文件「属性」中解除下载标记；如果组织策略禁止执行，不绕过。也可以在 Windows 终端手动查看 `tailscale ip -4` 和主机 Web UI。

## 这个版本做什么、不做什么
- 只通过 WinGet 的明确包 ID 启动官方上游安装器；不重新打包第三方程序，也不在网上下载并直接执行 PowerShell。
- 本脚本不改路由器、防火墙、VPN 路由、唤醒、组网访问规则及 Sunshine 配置。**上游安装器可能会创建各自的服务或防火墙规则**；没有声称把已有主机限制为仅 tailnet 可访问。
- 不写诊断日志、不主动上传诊断，不加入陌生 tailnet，不启用 Tailscale Funnel，不自动配对、不代输账号。
- Windows 安装、GPU 编码和外网端到端串流需真机实测。测试脚本和 GitHub Actions 工作流均不联网安装串流组件。
- 卸载请用 Windows「设置 → 应用 → 已安装的应用」，不要卸载你原本就使用的组件。

## 发 GitHub 前的验收
- 新装与重复运行：安装缺失组件，现有组件不升级；取消时不把未完成说成成功。
- Windows 本机：完成 Sunshine Web UI 登录、用选项 4 读地址。
- iPhone/iPad：用蜂窝网络配对后的实测，结果注明直连/中继、分辨率和码率。
- 发布可复现的脱敏结果，不放真实地址、PIN、账户截图或用户 IP。

参考：[Moonlight 官方安装/组网](https://github.com/moonlight-stream/moonlight-docs/wiki/Setup-Guide) · [Sunshine 配置](https://docs.lizardbyte.dev/projects/sunshine/latest/md_docs_2configuration.html) · [Tailscale 连接类型](https://tailscale.com/docs/reference/connection-types) · [WinGet install](https://learn.microsoft.com/en-us/windows/package-manager/winget/install)

这是独立项目，与 Sunshine、Moonlight、Tailscale 无隶属关系。
