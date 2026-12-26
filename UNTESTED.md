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

- 4.31.21-a1 (published 2026-12-03; a142, forum 6384): `/opt/trinity/env/90_dbus_update-activation-env.sh` also exports
  `PATH XDG_DATA_DIRS XDG_CURRENT_DESKTOP` to the D-Bus/systemd activation env, so xdg-desktop-portal finds
  Konqueror for Flatpak "Show in Folder" in a Trinity session. Verified only by running the same command by hand in
  a 6.11 Trinity live session (portal OpenDirectory: no response before, Konqueror opens the folder after). 2026-12-02
  (a148): the built .deb + a fresh Trinity login on Q4OS 6: the portal opened a folder in Konqueror (the portal
  was restarted by the test script). Still to run: a real Flatpak app, Q4OS 5 / 7 and Quark TDE.
- 2026-10-16 (a33): `appsetup2_helper.sh` 6 sends SIGINT instead of SIGTERM to apt-get when the setup is
  cancelled. VERIFIED in an amd64 trixie VM with q4os-setup 4.10.0-a4 (branch a33-setup-dedup): Trinity
  cancels during dpkg unpack - the window closed, dpkg kept running and apt finished its transaction in the
  background (apt 3.0 completes the whole run on SIGINT, then prints "Operation was interrupted"), nothing
  left to reinstall; with SIGTERM 9 of 58 such cancels left a package needing a reinstall.
  2026-11-29 (a135): with q4os-setup from branch a33-setup-dedup, 3 Trinity + 3 Qt5 cancels during dpkg on Q4OS 6.11
  (trixie) and the same on Q4OS 5.10 (bookworm, apt 2.6.2): no package left broken; apt 2.6 stops after the current
  dpkg call (the package then not installed), apt 3.0 completes the run.
  2026-11-30 (a135, round 3): the built q4os-base 4.31.21-a1 .deb installed by apt as an upgrade on Q4OS 6.11 Trinity and
  Plasma, Q4OS 7 forky, Quark 26.04 Plasma and Quark 22.04 / 24.04 (live, from q4os-base 4.19 / 4.27): installs cleanly,
  the SDDM drop-in, helper 6 SIGINT and qapt_fix.sh in place; setup cancels on all of them left no package broken.
  2026-12-02 (a148): cancels on Q4OS 6 Trinity and Plasma with the published .deb, audit clean.
  Not verified: i386 / arm64 / armhf.
- 2026-10-16 (a33): `qapt_fix.sh` treats non-empty `dpkg --audit` output as inconsistent (its exit status is
  0 whenever it ran) and reinstalls packages left half-installed or flagged reinstall-required. VERIFIED in
  an amd64 trixie VM: dpkg and apt-get killed with SIGKILL during an unpack, three times - each time the
  script reinstalled the package and ended with an empty audit, `apt-get check` ok, exit 0.
  Not verified: the other suites and arches, a package whose archive is not in the apt cache any more.


- 2026-12-01: de and pt_BR catalogs copied from q4os-i18n (volunteer reviews: de 42e32b5, pt_BR abf229a). Test: under German and Brazilian Portuguese the window texts show the revised translations; msgfmt -c passed on both files.

- 2026-12-01: menu entry names (Name[xx]/GenericName[xx]/Comment[xx] in .desktop files) from the q4os-shortcuts catalog of q4os-i18n. Test: under German / Brazilian Portuguese the menu shows the new names; desktop-file-validate shows no new errors.

## 4.31.22-a1 - unattended-upgrades marked manual on upgrade (2026-12-10)

- postinst: under `is_greater_then_former "4.31.22-a1"`, `apt-mark manual unattended-upgrades` if it is installed. The
  4.31.1-a1 mark skipped fresh installs, so systems installed since then (6.11, Q4OS 7, Quark 26.04 media) still have it
  auto-installed (seen on a 6.11 install: `Auto-Installed: 1`, only q4os-desktop Recommends it).
- **Publish together with q4os-desktop 91d447d** (6.11-deb13u2, deb12u7, deb14u7, rpi12u5, uqk3u6, uqk4u6, uqk5u7), or
  before it - never q4os-desktop alone: the updater's `apt-get autoremove` would remove unattended-upgrades and with it
  the user's automatic updates.
- Built and diff-checked against 4.31.21-a1 (only the postinst block changes). Not run yet. Check (P1): a 6.11 install,
  upgrade to both packages, then `apt-mark showmanual | grep unattended`, `apt-get -s autoremove` lists no
  unattended-upgrades, the updater's settings still show automatic updates as before. A fresh install skips the block.
- 2026-12-12 (a176): `ctrl-kmenu --bourbon` (Welcome "Switch start menu", profile restore) also writes
  kickerrc General/Bourbon10=false, so "Bourbon" always gives Bourbon X (before, a user who had chosen Bourbon 10 in
  Configure Panel > Menus got Bourbon 10 back). Built (deb12 sbuild) and diff-checked against 4.31.21-a1: ctrl-kmenu and
  the postinst block only (26 PNGs re-encoded by the toolchain, pixel-identical). Tested in the a176 trixie VM, see
  there; still to run with the other items above.

- 2026-12-22: Swedish added (volunteer, q4os-i18n PR #72). Checked: msgfmt -c, placeholders and tags, every string read. Not checked: a Swedish session on screen.
- 2026-12-22: translations completed to 19 languages (Czech, Hebrew and the gaps in the others written by Claude, not native-reviewed). Checked: msgfmt -c, placeholders and tags. Not checked: on screen, Hebrew right-to-left layout included.

- 4.31.22-a8 (2026-12-23, a219, TODO [72]): private names instead of shared ones in /tmp for files that end up
  in root commands (`dwnld_instl.sh`, `dowqi18.sh`, `addlanguage`, `.addlang_ai_0*.sh`, `dpkg_reconfigure_ni.sh`,
  `qinst-vboxguest`, `reportq4`), a locale-name check in `generate_locale.sh`, an owner check in
  `appsetup2_helper.sh` action 2, and the dead root paths removed (`q4sudo.sh`, helper action 8, `qapt-key add`).
  VERIFIED in amd64 trixie VMs, Trinity and Plasma, old packages against the built debs: Profiler both ways,
  Chrome from the Software Centre, the language pack dialog flow, partial upgrades, the scripted security checks.
  Still to run: the first login of a new install (language, keyboard, locale: where these scripts normally run),
  `qinst-vboxguest` in a VirtualBox guest, the language flow on Plasma, Q4OS 5 / 7 and Quark.
  Known and accepted by the owner: another account can block `reportq4` and the language install by creating
  their /tmp directory first (clear message, nothing leaks).

- 2026-12-23 (a220): translations corrected in 18 languages, 2 menu entry names included after a two-reviewer read by Claude; only agreed, clear errors, not reviewed by native speakers; q4os-i18n carries the same files.
  Checked: msgfmt -c, msgids unchanged, placeholders, tags, accelerators, line breaks. Not checked: on screen (no build, no VM).
  Before / after / reason per string: task record a220 (REPORT.html).

## 4.31.22-a9 - fixes from the general TODO (a224, 2026-12-23)

Tested on 6.11 r2 as an upgrade (.deb), Trinity and Plasma Basic VMs; per item in the commit messages' TODO numbers.
Not tested: Q4OS 5 / 7 and Quark; a real USB stick (rule 85-q4os-usbstick, tested on an emulated USB 3 disk, no loss
of speed seen); a real touchpad (simulated one); the weekly job inside a real release upgrade (checked with a held
dpkg lock: gives up after 60 s); .heic pictures only get their type and icon, Trinity has no viewer for them.

- 2026-12-23 (a224): boot-time repair (q4os_pkgrepair.service), Alt+Shift and screen control defaults of new accounts, leftover first-login sudo rule.
  Tested in VMs on Q4OS 6: a hard reset in the middle of an unpack on Plasma (repaired at start), a healthy start on both desktops (skipped), a new
  account on Trinity, Alt+Shift with us,cz on both, the sudo rule with a finished and an unfinished first login. Not tested: a repair without network
  (the package comes from apt's cache or the next run), a new account on Plasma, Quark, Q4OS 5, a full install with an interrupted first login.

- 2026-12-23 (a224, TODO 197): Korean without a chosen variant gets `kr104` (`kblayout_mod.sh`). Tested on trixie Plasma Wayland (right Alt switches to Hangul), console keymap compiles. Not tested: Korean Trinity (`kr(kr104),us` in kxkbrc), a Korean installation from the ISO, Chinese.

- 2026-12-24 (a224, TODO 89): `addlanguage` asks and reports in windows. Tested on Q4OS 6 Trinity: German chosen, pack installed, German desktop after the restart; Cancel in the chooser and at the password changes nothing. Not tested: without network, Q4OS 5 / 7. The Control panel button is tdebase patch 065 (next TDE round).

- 2026-12-24 (a224, TODO 98): Welcome screen for administrators added later. Tested on Q4OS 6 Trinity and Plasma (Wayland): shown at the first and second login once, unticking removes it, a plain user does not get it. Not tested: Plasma X11, LXQt, Q4OS 5 / 7, Quark.

- 2026-12-24 (a224, TODO 84): `webbrowser_tde.sh`, used by the Web Browser icon after tdebase patch 066 (next TDE round). Tested on Q4OS 6 Trinity: the default browser opens, Konqueror when it is missing.

## 4.31.22-a9 - a226, 2026-12-25 (TODO 264, 40)

- Trinity file type video/webm: tested on trixie Trinity from the package (upgrade from a5). Not tested: bookworm,
  Quark. (The system-wide profilerc with KWrite for text/plain of this entry was taken out again in a229: it
  overrode the user's "Open with > Remember".)
- kmenuedit_q4.sh: tested with the Menu Editor on trixie Trinity.

## 4.31.22-a9 - a229, 2026-12-25 (TODO 257, 264; a225 F98, F99)

- LC_ALL=C pkill for the apt lock (85frstrun.sh, livemedia_localization.sh): the command line tested on trixie under
  tr_TR.UTF-8 (fails without, works with LC_ALL=C). Not tested: a whole first start in Turkish from an install medium.
- First start with SDDM ends with a restart: tested on trixie Plasma (Wayland) with the installer's first-login state
  recreated by hand and the Profiler's "log in again" request planted: old package black screen, new package restart
  and desktop. Not tested: a real offline install from the live medium, Quark, forky.
- System-wide arkrc (ZIP first, no password question): tested on trixie Trinity from the package, also switching
  the question on again in Ark. Not tested: bookworm, Quark; a user who already has LastExtension in the own arkrc
  keeps the own choice (by design, not run).
- addlanguage sets the country with the language (TODO 260, a225 F3): tested on trixie Trinity with the script copied into
  the VM: English account + German -> Country=de, 24-hour clock after the next login; Country=cz + French -> stays cz.
  Not tested: from the built package, bookworm, Quark.
- "Delete" in the Trinity right-click menu (TODO 274, a225 F29; new /opt/trinity/share/config/kdeglobals): tested on trixie
  Trinity from the built package: on a FAT USB stick the entry is there and asks before deleting, the home folder has both
  entries, a user's own ShowDeleteCommand=false hides it again. Not tested: bookworm, Quark, Dolphin (Trinity).

- 2026-12-26 (a229, a225 F104; 4.31.22-a9): postinst step for systems that come from a version before 4.31.22-a9:
  in /etc/apt/apt.conf.d/51unattended-upgrades-q4ossys the installer's line "o=q4os.org,n=<suite>-cn" becomes
  "o=q4os.org" (as new installs write it, TODO 247); on Quark the content of 51mozillateamppa is replaced by an
  Origins-Pattern line when it is exactly the line of the live media. Tested on Q4OS 6 Trinity, upgrade from the
  public 4.31.22-a5 in the automatic mode without "all repositories": before, unattended-upgrade -d marks the
  Trinity repository "not allowed"; after, no repository is refused, both files as expected. The Firefox line was
  tested as a file put there by hand, and its two forms with "q4os.org" in place of the PPA (the old form gives
  "o=...,a=" and does not match). Not tested: a Quark system, Q4OS 5, a real automatic update of a Trinity package.

- 2026-12-26 (a229, a225 F118; 4.31.22-a9): generate_locale.sh --set moves the LC_* lines of /etc/default/locale that name
  the old LANG to the new locale. Tested on Q4OS 6 Trinity with the built package: American formats + Install New Language
  > German through the window -> all nine LC_* lines de_DE, after a restart the session has them, LibreOffice makes an A4
  page (US Letter with the old state), "date" is German. Formats of another country (cs_CZ) kept, no LC_* lines -> none
  added, mixed and quoted lines, generate without --set, a refused name: as designed. Not repaired: a PC that already has
  the new LANG with American LC_* lines from the old tool. Not tested: the first-login language script (.addlang_ai_02.sh)
  and the Windows installer hook, which call the same --set; Q4OS 5, Quark.

## Plasma: music files open in Strawberry (TODO 271, a225 F39) - 4.31.22-a9
New /etc/xdg/kde-mimeapps.list, audio types only. Tested 2026-12-26 on Q4OS 6 Plasma, Desktop profile, with the
built deb: mp3 and wav open Strawberry (before: SMPlayer), a video file still opens SMPlayer, a user's own choice
wins, without Strawberry the file falls back to SMPlayer. Not tested: Q4OS 5, Quark, upgrade from the public media.

## Plasma: Install New Language (a225 F96) - 4.31.22-a9
New addlanguage_plasma.sh + /usr/share/applications/q4os-addlanguage.desktop (OnlyShowIn=KDE). Tested 2026-12-26 on
Q4OS 6 Plasma Desktop (English install) with the built package: start-menu entry found, German chosen - libreoffice-
l10n-de, libreoffice-help-de, thunderbird-l10n-de installed, message, Region & Language opens; with German set there
(for the test written into plasma-localerc by hand, locale generated) LibreOffice is German after the restart; Czech
from the German session; no route - "Unable to update" message, nothing installed; Cancel in the chooser ends it.
Not tested: KDE's page clicked through by hand, an account outside the sudo group, firefox / firefox-esr language
packages, a Trinity session (the entry must not show there), a PC with Trinity's kdialog installed (the chooser then
uses it), CJK languages, Q4OS 5 (kcmshell6 / Plasma 5), Quark.

## Full disk: the graphical login says why (a225 F134) - 4.31.22-a9
New file /etc/profile.d/q4os_diskfull.sh (not a conffile): read by every login shell; with an X display, outside a
running desktop session, not for root, and with less than 1 MB free in the home folder it shows an xmessage window
"The disk is full. The desktop may not start. You need to free some disk space." (English only; it closes by itself
after 5 minutes). Cause of the silent return to the login screen: Debian's /etc/X11/Xsession runs with "set -e" and
its first log line cannot be written - not changed here.
Tested 2026-12-27 on Q4OS 6 Trinity (VM, file copied in, then the built deb): 0 kB free - the window appears, after OK
the login returns to the login screen (once the desktop started: the log file still had room); 600 kB free - window,
then the desktop starts; 700 MB and 21 GB free - no window, desktop as before; login shells of the user and of root
from a console - unchanged; dash and bash with "set -eu" - no error.
Not covered and not tested: Q4OS 5 and Quark 24.04, where /tmp is on the disk and the login manager cannot write the
X access file either, so no window can open (the tester's case, Q4OS 5.10); Plasma (Wayland sessions have no X display
at that point; SDDM X11 sessions not tried); a remote X login; translations.
