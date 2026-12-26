#Q4OS: a graphical login on a full disk ends at once and without a word - Debian's /etc/X11/Xsession cannot write
#the first line of its log and stops. Say why, before the login gets there.
#Every login shell reads this file: it does nothing without an X display, inside a running desktop session, for
#root, or without xmessage. It never stops a login: the window closes by itself after five minutes.
if [ -n "${DISPLAY:-}" ] && [ -z "${SESSION_MANAGER:-}" ] && [ -n "${HOME:-}" ] && [ -x /usr/bin/xmessage ] && [ "$( id -u )" != "0" ] ; then
  q4_dskfree="$( df -Pk "$HOME" 2> /dev/null | awk 'NR == 2 { print $4 }' )"
  case "$q4_dskfree" in
    ''|*[!0-9]*) ;;
    *)
      if [ "$q4_dskfree" -lt 1024 ] ; then
        timeout 300 /usr/bin/xmessage -center -buttons OK "The disk is full. The desktop may not start. You need to free some disk space." < /dev/null > /dev/null 2>&1 || true
      fi
      ;;
  esac
  unset q4_dskfree
fi
