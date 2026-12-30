#!/bin/sh

export PATH="$PATH:/opt/trinity/bin"

#true when file $1 may be copied into /etc/apt: the caller is root itself, or the file is a regular file
#owned by the user who called sudo, or by root. A file some other account left in a shared directory
#such as /tmp is refused.
tmpsetup_file_ok () {
  if [ ! -f "$1" ] ; then
    return 1
  fi
  if [ -z "$SUDO_UID" ] || [ "$SUDO_UID" = "0" ] ; then
    return 0
  fi
  if [ -L "$1" ] ; then
    return 1
  fi
  FOWNER1="$( stat -c %u "$1" 2>/dev/null )"
  if [ "$FOWNER1" = "$SUDO_UID" ] || [ "$FOWNER1" = "0" ] ; then
    return 0
  fi
  echo "Not used, the file belongs to another user: $1"
  return 1
}

if [ "$1" = "1" ] ; then
  rm -f /etc/apt/sources.list.d/tmpsetup.list
  rm -f /etc/apt/preferences.d/pin98-tmpsetup
  rm -f /etc/apt/trusted.gpg.d/tmpsetup-key*.gpg
fi

if [ "$1" = "2" ] ; then
  rm -f /etc/apt/sources.list.d/tmpsetup.list
  rm -f /etc/apt/preferences.d/pin98-tmpsetup
  rm -f /etc/apt/trusted.gpg.d/tmpsetup-key*.gpg
  #copies, not links: a link left by a crashed setup would point to a free name in /tmp
  CURRDIR1="$(pwd)"
  if tmpsetup_file_ok "$CURRDIR1/tmpsetup.list" ; then
    install -T -o root -g root -m 644 "$CURRDIR1/tmpsetup.list" /etc/apt/sources.list.d/tmpsetup.list
  fi
  if tmpsetup_file_ok "$CURRDIR1/pin-tmpsetup" ; then
    install -T -o root -g root -m 644 "$CURRDIR1/pin-tmpsetup" /etc/apt/preferences.d/pin98-tmpsetup
  fi
  if tmpsetup_file_ok "$CURRDIR1/tmpsetup-key1.gpg" ; then
    install -T -o root -g root -m 644 "$CURRDIR1/tmpsetup-key1.gpg" /etc/apt/trusted.gpg.d/tmpsetup-key1.gpg
  fi
  if tmpsetup_file_ok "$CURRDIR1/tmpsetup-key2.gpg" ; then
    install -T -o root -g root -m 644 "$CURRDIR1/tmpsetup-key2.gpg" /etc/apt/trusted.gpg.d/tmpsetup-key2.gpg
  fi
fi

if [ "$1" = "3" ] ; then
  dash customhook_preapt_r.esh 2>&1
fi

# if [ "$1" = "4" ] ; then
#   echo "Package found: " "$2"
# fi

if [ "$1" = "5" ] ; then
  dash $2/hkprtstp.sh 2>&1
fi

if [ "$1" = "6" ] ; then
  # the setup was cancelled during the installation: stop apt-get, but let the dpkg run in progress finish.
  # SIGINT is apt's own way to do that - it completes the current dpkg call, then stops; it ignores SIGHUP
  # meanwhile, so the setup window and its terminal may go. SIGTERM killed apt-get at once, and dpkg, still
  # writing to apt's status pipe and pty, died in the middle of an unpack - a package left needing a
  # reinstall, in about one cancel in seven. qapt_fix.sh (9) configures what was unpacked afterwards.
  killall -s INT apt-get
fi

if [ "$1" = "7" ] ; then
  kwrtcfgpm --file "/etc/q4os/q4base.conf" --group "DesktopProfiler" --key "needtoapply" "0"
  if [ -n "$3" ] ; then
    kwrtcfgpm --file "/etc/q4os/q4base.conf" --group "DesktopProfiler" --key "appliedprofile" "$3"
  fi
  if [ -z "$( kreadcfgpm --file "/etc/q4os/q4base.conf" --group "DesktopProfiler" --key "defaultdesktopenv" )" ] && [ -n "$2" ] ; then
    kwrtcfgpm --file "/etc/q4os/q4base.conf" --group "DesktopProfiler" --key "defaultdesktopenv" "$2"
  fi
  chmod a+r /etc/q4os/q4base.conf
fi

#"8" ran /tmp/.custom_script.sh as root, a fixed name in a directory every account can write to.
#No Q4OS tool calls it, removed.

if [ "$1" = "9" ] ; then
  dash /usr/share/apps/q4os_system/bin/qapt_fix.sh --noninteractive 2>&1
fi

if [ "$1" = "10" ] ; then
  dash customhook_preapt_r.sh 2>&1
fi

if [ "$1" = "11" ] ; then
  dash customhook_postapt1_r.sh 2>&1
fi

if [ "$1" = "12" ] ; then
  dash /usr/share/apps/q4os_system/bin/prf_add_tderepo.sh
fi

if [ "$1" = "13" ] ; then
  mkdir -p /var/lib/appsetup2/regs/
  cp "$2" "/var/lib/appsetup2/regs/"
fi

if [ "$1" = "14" ] ; then
  flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
fi

if [ "$1" = "15" ] ; then
  #record what the applied desktop profile asked to install, $2 .. prepared state file
  #read back by prf_remove_op.sh and run_fltpk_install.sh to remove only the packages
  #left over from the previous profile, instead of everything not in the new one
  if [ -f "$2" ] ; then
    mkdir -p /var/lib/q4os/
    cp -f "$2" "/var/lib/q4os/swprofiler_applied.lst"
    chmod a+r "/var/lib/q4os/swprofiler_applied.lst"
  fi
fi

if [ "$1" = "16" ] ; then
  #apply the system wide settings of a desktop profile, $2 .. prepared settings file; only the
  #catalogue keys in q4os-sw-profiler-common's prf_settings.sh, each value checked there, a file
  #of anything else does nothing
  if [ -f "$2" ] && [ -f /usr/share/apps/q4os_system/bin/prf_settings.sh ] ; then
    dash /usr/share/apps/q4os_system/bin/prf_settings.sh --apply-system "$2"
  fi
fi

# if [ "$1" = "n" ] ; then
#   echo '/opt/trinity/bin/tdm' | tee /etc/X11/default-display-manager
#   ln -sf /lib/systemd/system/tdm.service /etc/systemd/system/display-manager.service
# fi
