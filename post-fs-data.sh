#!/system/bin/sh
# 在 SurfaceFlinger / zygote 启动前改属性，这是唯一能改 ro.* 的时机
MODDIR=${0%/*}

RP=/data/adb/ksu/bin/resetprop
[ -x "$RP" ] || RP=/data/adb/magisk/resetprop
[ -x "$RP" ] || RP=resetprop

# 关闭内容感知降频（视频/静态画面不再被压到 60Hz）
$RP -n ro.surface_flinger.use_content_detection_for_refresh_rate false
$RP -n ro.surface_flinger.set_idle_timer_ms 1000000
$RP -n ro.surface_flinger.set_touch_timer_ms 1000000
$RP -n ro.surface_flinger.set_display_power_timer_ms 1000000

if [ -d /data/adb/modules/k70pro_force120 ]; then
  {
    echo "resetprop=$RP"
    getprop ro.surface_flinger.use_content_detection_for_refresh_rate
  } > /data/adb/modules/k70pro_force120/props_applied.txt 2>&1
fi
