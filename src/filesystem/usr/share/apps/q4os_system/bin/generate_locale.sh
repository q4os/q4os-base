#!/bin/sh

if [ "$( id -u )" != "0" ] ; then
  echo "[E] This script needs root privileges, exiting ..."
  exit 10
fi

LOCCL="$1"
if [ -z "$LOCCL" ] ; then
  LOCCL="C.UTF-8"
  echo "[E] No locale specified, falling to locale: $LOCCL"
  dash /usr/share/apps/q4os_system/bin/dpkg_reconfigure_ni.sh "locales" "default_environment_locale" "$LOCCL"
  exit 11
fi
if [ "$LOCCL" = "C" ] ; then
  LOCCL="C.UTF-8"
  echo "Setting locale: $LOCCL"
  dash /usr/share/apps/q4os_system/bin/dpkg_reconfigure_ni.sh "locales" "default_environment_locale" "$LOCCL"
  exit
fi
if [ "$LOCCL" = "POSIX" ] ; then
  LOCCL="C.UTF-8"
  echo "Setting locale: $LOCCL"
  dash /usr/share/apps/q4os_system/bin/dpkg_reconfigure_ni.sh "locales" "default_environment_locale" "$LOCCL"
  exit
fi
if [ "$LOCCL" = "None" ] ; then
  LOCCL="C.UTF-8"
  echo "Setting locale: $LOCCL"
  dash /usr/share/apps/q4os_system/bin/dpkg_reconfigure_ni.sh "locales" "default_environment_locale" "$LOCCL"
  exit
fi
if [ "${#LOCCL}" -lt "5" ] ; then
  echo "[E] Too short locale \"$LOCCL\", not adding this to generate."
  exit 12
fi
#the name goes into the sed expressions below: only the characters a locale name is made of
case "$LOCCL" in
  *[!A-Za-z0-9_.@-]*)
    echo "[E] Not a locale name \"$LOCCL\", not adding this to generate."
    exit 12
    ;;
esac
echo "Setting locale: $LOCCL"
if [ -z "$( cat /etc/locale.gen | grep -v "^#" | grep "^$LOCCL UTF-8" )" ] ; then
  sed -i "/#\s*$LOCCL/s/#//g" /etc/locale.gen #uncomment lines with matched locale
  sed -i "/$LOCCL/s/^[ \t]*//g" /etc/locale.gen #remove leading whitespaces from that lines
  dpkg-reconfigure -fnoninteractive locales #generate locales
else
  echo "Locale already generated, continue .."
fi

if [ "$2" = "--set" ] ; then
  #The formats that followed the old language follow the new one: the LC_TIME, LC_PAPER ... lines of /etc/default/locale
  #that name the locale of the old LANG, as the live installer writes them. They stayed, so after an English install
  #with American formats and "Install New Language" LibreOffice kept "US Letter" and dates stayed American. Formats of
  #another country (a location chosen in the installer) are kept; without such lines LANG rules and nothing is added.
  OLDLNG="$( tr -d '"' < /etc/default/locale 2>/dev/null | sed -n 's/^LANG=//p' | tail -n1 )"
  unset LCFOLLOW
  if [ -n "$OLDLNG" ] && [ "$OLDLNG" != "$LOCCL" ] ; then
    LCFOLLOW="$( tr -d '"' < /etc/default/locale | awk -F'=' -v old="$OLDLNG" '/^LC_[A-Z]+=/ && $1 != "LC_ALL" && $2 == old { print $1 }' | sort -u )"
  fi
  dash /usr/share/apps/q4os_system/bin/dpkg_reconfigure_ni.sh "locales" "default_environment_locale" "$LOCCL"
  if [ -n "$LCFOLLOW" ] && [ "$( tr -d '"' < /etc/default/locale | sed -n 's/^LANG=//p' | tail -n1 )" = "$LOCCL" ] ; then
    echo "Regional formats follow the language: $( echo $LCFOLLOW )"
    update-locale $( for LCV1 in $LCFOLLOW ; do echo "$LCV1=$LOCCL" ; done )
  fi
  if [ "$( tr -d '"' < /etc/default/locale | sed -n 's/^LANG=//p' | tail -n1 )" = "$LOCCL" ] ; then
    #Q4OS 5 installed from the live media has two files: /etc/default/locale, changed above, and /etc/locale.conf,
    #which the login screen and the system services read - it kept the old language. On the later systems they are
    #one file (a link).
    if [ -f /etc/locale.conf ] && [ ! -L /etc/locale.conf ] && [ ! -L /etc/default/locale ] && ! cmp -s /etc/default/locale /etc/locale.conf ; then
      echo "Updating /etc/locale.conf"
      cat /etc/default/locale > /etc/locale.conf
    fi
    #Programs started as the administrator (User Manager ...) take the language from root's Trinity settings, written
    #at the first start of the desktop: they follow the new language too.
    RTLC="$( dash /usr/share/apps/q4os_system/bin/dowqi18.sh --print-tdecode "$LOCCL" 2>/dev/null | sed -n 's/^Kdeglobals_Language_Code: //p' )"
    for RTKG in "/root/.trinity/share/config/kdeglobals" "$( dash /usr/share/apps/q4os_system/bin/printvar_tdehome_plasma.sh root )/share/config/kdeglobals" ; do
      if [ -f "$RTKG" ] && [ -n "$( kreadcfgpm --file "$RTKG" --group "Locale" --key "Language" )" ] ; then
        kwrtcfgpm --file "$RTKG" --group "Locale" --key "Language" "${RTLC:-en_US}"
      fi
    done
  fi
else
  dash /usr/share/apps/q4os_system/bin/dpkg_reconfigure_ni.sh "locales" "default_environment_locale" "$LANG" #in dependency of debconf cache, 'dpkg-reconfigure' could disable record in /etc/default/locale, so we need to reset it
fi
