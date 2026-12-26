#!/system/bin/sh
# POCO X7 Pro (rodin) - One UI 9.0 port
# Fixes fingerprint not appearing on lock screen after One UI 9.0 port.
#
# Cause: User has fingerprint enrolled and apps use BiometricPrompt, but the
# biometric state for Keyguard was never enabled:
#   locksettings DB: lockscreen.samsung_biometric = 0/absent
#   Settings.Secure: fingerprint_screen_lock = 0
# The SystemUI (KeyguardSecUpdateMonitorImpl) reads
# LockPatternUtils.getBiometricType(0); with 0 it doesn't offer the fingerprint.
#
# This script uses the same API (ILockSettings.setLong) that the
# LockPatternUtils.setBiometricState uses, without editing the locksettings database directly.
# Also preserves AOD default values (fingerprint_screen_off_icon_aod and fingerprint_effect).

MODDIR=${0%/*}
LOG="$MODDIR/service.log"

log() {
  echo "$(date '+%Y-%m-%d %H:%M:%S') $*" >> "$LOG"
}

# Wait for boot to complete (limit ~150s)
i=0
while [ "$(getprop sys.boot_completed)" != "1" ] && [ "$i" -lt 150 ]; do
  sleep 1
  i=$((i + 1))
done

# Wait for lock_settings binder to exist (limit ~60s)
i=0
while ! service check lock_settings 2>/dev/null | grep -q 'found'; do
  sleep 1
  i=$((i + 1))
  [ "$i" -ge 60 ] && break
done

# 1) Enable the fingerprint bit (0x1) in lockscreen.samsung_biometric,
#    preserving other bits (e.g. face 0x100) and other users' state.
#    ILockSettings transactions: getLong=49 (0x31), setLong=46 (0x2e)
#    Signature: getLong(String key, long def, int userId)
#                setLong(String key, long value, int userId)
reply="$(service call lock_settings 49 s16 "lockscreen.samsung_biometric" i64 0 i32 0 2>/dev/null)"
words="$(echo "$reply" | sed -n 's/.*Parcel([[:space:]]*\([0-9a-fA-F]*\)[[:space:]]*\([0-9a-fA-F]*\)[[:space:]]*\([0-9a-fA-F]*\).*/\1 \2 \3/p')"
set -- $words
if [ "${1:-}" = "0" ] && [ -n "${2:-}" ]; then
  low=$((0x$2))
  if [ $((low & 1)) -eq 0 ]; then
    new=$((low | 1))
    service call lock_settings 46 s16 "lockscreen.samsung_biometric" i64 "$new" i32 0 >/dev/null 2>&1
    log "lockscreen.samsung_biometric: $low -> $new"
  else
    log "lockscreen.samsung_biometric already enabled ($low)"
  fi
else
  service call lock_settings 46 s16 "lockscreen.samsung_biometric" i64 1 i32 0 >/dev/null 2>&1
  log "lockscreen.samsung_biometric: fallback -> 1 (reply: $reply)"
fi

# 2) Flag used by One UI lock screen UI (Settings.Secure)
cur="$(settings get secure fingerprint_screen_lock 2>/dev/null)"
if [ "$cur" != "1" ]; then
  settings put secure fingerprint_screen_lock 1
  log "fingerprint_screen_lock: $cur -> 1"
else
  log "fingerprint_screen_lock already enabled (1)"
fi

# 3) Preserve fingerprint icon on AOD (default value 2 = normal icon)
#    values: 0=no icon, 1=small icon, 2=default icon, 3=large icon
icon_cur="$(settings get secure fingerprint_screen_off_icon_aod 2>/dev/null)"
if [ "$icon_cur" != "2" ]; then
  settings put secure fingerprint_screen_off_icon_aod 2
  log "fingerprint_screen_off_icon_aod: $icon_cur -> 2 (default)"
else
  log "fingerprint_screen_off_icon_aod already default (2)"
fi

# 4) Preserve fingerprint AOD effect (default -1 = transparent/preserved)
#    values: 0=effect 1, 1=effect 2, 2=effect 3, -1=don't alter (original)
eff_cur="$(settings get secure fingerprint_effect -1 2>/dev/null)"
if [ "$eff_cur" != "-1" ]; then
  settings put secure fingerprint_effect -1
  log "fingerprint_effect: $eff_cur -> -1 (default/transparent)"
else
  log "fingerprint_effect already default (-1)"
fi

log "finalizado"
exit 0
