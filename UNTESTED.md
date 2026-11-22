# Untested changes

Install-test each item, then delete it; delete this file when it is empty.

- 4.31.20-a1 (2026-10-16, a34): `efi_fallback_boot.sh`, run from the postinst on upgrade and by the live
  installer's hook3. PUBLISHED 2026-11-22 with Q4OS 6.11 (a137). Verified since: the built .deb under a real apt
  upgrade 4.31.19-a1 -> 4.31.20-a1 on a public Q4OS 6.10 TDE r2 install AND a public Quark 26.04 TDE r3 install
  (Ubuntu shim/grub, `EFI/ubuntu`; Ubuntu's fbx64.efi is kept): before, a blank OVMF varstore refused the fallback
  ("Access Denied"); after, both reach the login screen with Secure Boot enforcing and off. Fresh 6.11 Trinity and
  Plasma installs (hook3) boot with a blank varstore, both modes. Postinst runs cleanly in chroots of bookworm
  (amd64, i386), trixie (amd64, arm64), forky, raspbian12 (armhf), jammy, noble, resolute (no ESP there).
  Still not verified: an ESP shared with Windows or another Linux, an unsigned-grub install, real hardware,
  a real Q4OS 5 / Q4OS 7 / Quark 22.04 / 24.04 UEFI system.
