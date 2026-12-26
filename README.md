# POCO X7 Pro (rodin) — One UI 9.0 — Lock Screen Fingerprint Fix

## Overview

KernelSU Next module that fixes fingerprint not appearing on the lock screen after porting One UI 9.0 to Poco X7 Pro (codename `rodin`).

## Root Cause Diagnosed

- Fingerprint is enrolled and functional in apps (`FingerprintProvider`, sensor ID 5, templates present; `BiometricPrompt` working).
- However, in `KeyguardSecUpdateMonitorImpl` of SystemUI:
  - `getBiometricType=0`
  - `isFingerprintOptionEnabled=false`
  - `isFingerprintEnrolledAndEnabled=false`
- The `lockscreen.samsung_biometric` key was missing from `locksettings.db` (handled by `LockPatternUtils.getBiometricType`).
- In `Settings.Secure`: `fingerprint_screen_lock=0`.

In other words, the fingerprint was enrolled but the Keyguard "biometric lock" was never enabled in the port. The `service.sh` script runs at boot, after `lock_settings` is available, and:

1. Sets the fingerprint bit (`0x1`) in `lockscreen.samsung_biometric` using the same binder transaction (`ILockSettings.setLong`) used by `LockPatternUtils.setBiometricState` — preserving other bits, such as face.
2. Sets `Settings.Secure.fingerprint_screen_lock = 1`.

It is idempotent: if already enabled, it does nothing again.

## Installation

- KernelSU Next: install the ZIP via manager or
  `ksud module install Poco_X7_Pro_One_UI_9_Lock_Screen_Fingerprint_Fix.zip`, then reboot.
- Log in `/data/adb/modules/poco_fp_lockscreen/service.log`.

## Observations

- Does not disable authentication: only enables the fingerprint unlock option on the lock screen; authentication is still required normally.
- If the user disables fingerprint on the lock screen in settings, the module reactivates it on the next boot; uninstall the module to prevent reactivation.

---

# English

## Overview

KernelSU Next module that fixes fingerprint not appearing on the lock screen after porting One UI 9.0 to Poco X7 Pro (codename `rodin`).

## Root Cause Diagnosed

- Fingerprint is enrolled and functional in apps (`FingerprintProvider`, sensor ID 5, templates present; `BiometricPrompt` working).
- However, in `KeyguardSecUpdateMonitorImpl` of SystemUI:
  - `getBiometricType=0`
  - `isFingerprintOptionEnabled=false`
  - `isFingerprintEnrolledAndEnabled=false`
- The `lockscreen.samsung_biometric` key was missing from `locksettings.db` (handled by `LockPatternUtils.getBiometricType`).
- In `Settings.Secure`: `fingerprint_screen_lock=0`.

In other words, the fingerprint was enrolled but the Keyguard "biometric lock" was never enabled in the port. The `service.sh` script runs at boot, after `lock_settings` is available, and:

1. Sets the fingerprint bit (`0x1`) in `lockscreen.samsung_biometric` using the same binder transaction (`ILockSettings.setLong`) used by `LockPatternUtils.setBiometricState` — preserving other bits, such as face.
2. Sets `Settings.Secure.fingerprint_screen_lock = 1`.

It is idempotent: if already enabled, it does nothing again.

## Installation

- KernelSU Next: install the ZIP via manager or
  `ksud module install Poco_X7_Pro_One_UI_9_Lock_Screen_Fingerprint_Fix.zip`, then reboot.
- Log in `/data/adb/modules/poco_fp_lockscreen/service.log`.

## Observations

- Does not disable authentication: only enables the fingerprint unlock option on the lock screen; authentication is still required normally.
- If the user disables fingerprint on the lock screen in settings, the module reactivates it on the next boot; uninstall the module to prevent reactivation.

---

Module Details

- **Author**: Hellanoxz Tech
- **Module Name**: Poco X7 Pro One UI 9 Lock Screen Fingerprint Fix
- **Codename**: rodin
- **Platform**: Android 17 (One UI 9.0) / MediaTek MT6899
- **Kernel**: KernelSU Next
- **Version**: v1.0
- **Description**: Fixes fingerprint not appearing on lock screen after One UI 9.0 port. Enables digital biometric option on Keyguard using ILockSettings API. Preserves AOD configuration. Idempotent and reversible.
