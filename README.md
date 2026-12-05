# K70Pro 全局 120Hz 强制

Redmi K70 Pro（`manet` / 23117RK66C）在 HyperOS 3 上把屏幕钉死在 1440×3200@120Hz 的 Magisk / KernelSU 模块。

**[下载最新版 zip](https://github.com/shuao-pro/k70pro_force120/releases/latest)**

视频播放、静态画面、触摸空闲、第三方工具都会让 MIUI 把刷新率压回 60Hz。这个模块从 SurfaceFlinger 层关掉这些降频逻辑，并用守护进程兜底，防止被系统或其他 root 工具改回去。

## 实测环境

| 项目 | 值 |
|---|---|
| 机型 | Redmi K70 Pro（manet / 23117RK66C） |
| 系统 | HyperOS 3.0.306（Android 16） |
| Root | KernelSU 3.0（Magisk 同样适用，`resetprop` 会自动找路径） |

实测结果：桌面 / 微信 / B站 / 静置 60 秒 / 静置 2 分钟，全部稳定 120Hz。

## 为什么不能只改 settings

HyperOS 3 用自研的 `DisplayModeDirectorImpl` + `MiuiRefreshRatePolicy` 覆盖了 AOSP 的策略，所以下面这些常规做法在 MIUI 上**无效**：

- `settings put system min_refresh_rate 120` —— 写入后 `mDisplayModeSpecs` 仍是 `physical: (0.0 Infinity)`，直接被忽略
- `cmd display set-user-preferred-display-mode 1440 3200 120` —— 命令返回成功，但生成的 mode 是 `id=-1`，MIUI 匹配失败后回落 60Hz

真正有效的是 SurfaceFlinger 启动时读取的属性，必须在 `post-fs-data` 阶段用 `resetprop -n` 写入。

## 原理

开机阶段（`post-fs-data.sh`）：

```
ro.surface_flinger.use_content_detection_for_refresh_rate = false   # 关内容感知降频（视频/静态画面）
ro.surface_flinger.set_idle_timer_ms        = 1000000               # 关空闲降频
ro.surface_flinger.set_touch_timer_ms       = 1000000               # 关触摸空闲降频
ro.surface_flinger.set_display_power_timer_ms = 1000000             # 关显示省电降频
```

守护进程（`service.sh`）：开机 20 秒后每 15 秒检查一次上述属性，以及

```
peak_refresh_rate=120  miui_refresh_rate=120  user_refresh_rate=120  is_smart_fps=0
```

有偏差就写回。运行日志：`/data/local/tmp/k70pro_force120.log`

### 反例：别用这两条

网上很多教程（包括 MIUI Display Refresh Rate Locker 一类模块）会设：

```
ro.vendor.fps.switch.default = false
ro.vendor.fps.switch.thermal = false
```

在 K70 Pro + HyperOS 3 上实测，这两条会让面板**直接锁死在 60Hz** 起不来。本模块刻意不含它们。

## 安装

KernelSU / Magisk 管理器里直接刷入 zip，或命令行：

```sh
su -c 'ksud module install /sdcard/Download/k70pro_force120_v1.2.zip'
```

Magisk：

```sh
adb push k70pro_force120_v1.2.zip /sdcard/Download/
# 然后在 Magisk 里「从本地安装」选择该 zip
```

重启生效。

## 验证

开发者选项里打开「显示刷新率」，或者命令行查实测周期：

```sh
adb shell dumpsys SurfaceFlinger --latency | head -1
# 8333333  ≈ 120Hz
# 16666666 ≈ 60Hz

adb shell dumpsys SurfaceFlinger | grep peak-refresh-rate
```

## 卸载

管理器里关闭或卸载模块即可，`uninstall.sh` 会把 `min_refresh_rate`、`thermal_limit_refresh_rate` 恢复默认。

如果刷完开不了机：开机时长按音量下进入 KernelSU 安全模式，模块会自动禁用。

## 限制

- **只管屏幕刷新率，不管游戏内帧率上限。** 游戏引擎自己写死 60fps 的（部分游戏的高帧率需要白名单），本模块解不了，那需要 hook 游戏进程。
- 常驻 120Hz 相比智能切换多耗电约 5%~10%，高温环境下发热略增。
- 只在这台机器的 HyperOS 3.0.306 上验证过。其他 MIUI / HyperOS 版本理论上同理，但 `ro.*` 属性名可能不同。

## 版本

- **v1.2** 修复脚本 CRLF 换行导致 Android `sh` 语法报错、开机脚本静默不执行的问题；守护进程增加属性自愈
- **v1.1** 剔除会把面板锁死 60Hz 的 `ro.vendor.fps.switch.*` 属性
- **v1.0** 初版

## 文件

```
module.prop       模块元信息
post-fs-data.sh   开机早期写 SurfaceFlinger 属性
service.sh        守护进程，每 15 秒自愈
uninstall.sh      卸载时恢复默认设置
```
