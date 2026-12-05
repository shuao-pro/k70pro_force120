#!/system/bin/sh
# 卸载时把设置恢复成官方默认，避免残留锁帧
settings put system min_refresh_rate 0.0
settings put system thermal_limit_refresh_rate 0
settings put secure user_refresh_rate 120
cmd display clear-user-preferred-display-mode >/dev/null 2>&1
rm -f /data/local/tmp/k70pro_force120.log
