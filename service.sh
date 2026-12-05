#!/system/bin/sh
# 守护进程：开机后持续把属性 / 设置压回 120Hz 状态
MODDIR=${0%/*}
LOGF=/data/local/tmp/k70pro_force120.log
RP=/data/adb/ksu/bin/resetprop
[ -x "$RP" ] || RP=/data/adb/magisk/resetprop
[ -x "$RP" ] || RP=resetprop

log() { echo "$(date '+%m-%d %H:%M:%S') $*" >> "$LOGF"; }

i=0
while [ "$(getprop sys.boot_completed)" != "1" ] && [ $i -lt 120 ]; do
  sleep 2
  i=$((i + 1))
done
sleep 20

fix_props() {
  if [ "$(getprop ro.surface_flinger.use_content_detection_for_refresh_rate)" != "false" ]; then
    $RP -n ro.surface_flinger.use_content_detection_for_refresh_rate false
    log "heal: content_detection -> false"
  fi
  [ "$(getprop ro.surface_flinger.set_idle_timer_ms)" = "1000000" ] || \
    $RP -n ro.surface_flinger.set_idle_timer_ms 1000000
  [ "$(getprop ro.surface_flinger.set_touch_timer_ms)" = "1000000" ] || \
    $RP -n ro.surface_flinger.set_touch_timer_ms 1000000
  [ "$(getprop ro.surface_flinger.set_display_power_timer_ms)" = "1000000" ] || \
    $RP -n ro.surface_flinger.set_display_power_timer_ms 1000000
  [ "$(getprop persist.sys.smartfps)" = "0" ] || \
    $RP -n persist.sys.smartfps 0
}

fix_settings() {
  [ "$(settings get system peak_refresh_rate)" = "120" ] || settings put system peak_refresh_rate 120
  [ "$(settings get system is_smart_fps)" = "0" ] || settings put system is_smart_fps 0
  [ "$(settings get secure miui_refresh_rate)" = "120" ] || settings put secure miui_refresh_rate 120
  [ "$(settings get secure user_refresh_rate)" = "120" ] || settings put secure user_refresh_rate 120
  [ "$(settings get secure support_highfps)" = "1" ] || settings put secure support_highfps 1
}

fix_props
fix_settings
log "init done: detect=$(getprop ro.surface_flinger.use_content_detection_for_refresh_rate) touch=$(getprop ro.surface_flinger.set_touch_timer_ms) peak=$(settings get system peak_refresh_rate)"

while true; do
  sleep 15
  fix_props
  fix_settings
done
