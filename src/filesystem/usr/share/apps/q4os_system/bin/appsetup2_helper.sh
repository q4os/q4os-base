#!/bin/sh

export PATH="$PATH:/opt/trinity/bin"

if [ "$1" = "1" ] ; then
  rm -f /etc/apt/sources.list.d/tmpsetup.list
  rm -f /etc/apt/preferences.d/pin98-tmpsetup
  rm -f /etc/apt/trusted.gpg.d/tmpsetup-key*.gpg
fi

if [ "$1" = "2" ] ; then
  rm -f /etc/apt/sources.list.d/tmpsetup.list
  rm -f /etc/apt/preferences.d/pin98-tmpsetup
  rm -f /etc/apt/trusted.gpg.d/tmpsetup-key*.gpg
  CURRDIR1="$(pwd)"
  if [ -f "$CURRDIR1/tmpsetup.list" ] ; then
    ln -f -s $CURRDIR1/tmpsetup.list /etc/apt/sources.list.d/tmpsetup.list
  fi
  if [ -f "$CURRDIR1/pin-tmpsetup" ] ; then
    ln -f -s $CURRDIR1/pin-tmpsetup /etc/apt/preferences.d/pin98-tmpsetup
  fi
  if [ -f "$CURRDIR1/tmpsetup-key1.gpg" ] ; then
    ln -f -s $CURRDIR1/tmpsetup-key1.gpg /etc/apt/trusted.gpg.d/tmpsetup-key1.gpg
  fi
  if [ -f "$CURRDIR1/tmpsetup-key2.gpg" ] ; then
    ln -f -s $CURRDIR1/tmpsetup-key2.gpg /etc/apt/trusted.gpg.d/tmpsetup-key2.gpg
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

if [ "$1" = "8" ] ; then
  dash /tmp/.custom_script.sh
fi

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
