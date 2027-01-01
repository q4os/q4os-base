#!/bin/sh
#source this script from starttde

#Trinity before 2026-12 replaced its settings file when a look was applied at the first login, and the default web browser
#set for the new account went with it: the taskbar button and the "Web Browser" icon started Konqueror. Take the browser
#over from the copy set_default_browser.sh keeps for Plasma. Once per account, and only when no browser setting is there
#at all - an empty one means Konqueror was chosen in the Control Centre.
QBRW_STP="$HOME/.local/share/q4os/.tdebrowser_takeover.stp"
QBRW_CFG="${TDEHOME:-$HOME/.trinity}/share/config/kdeglobals"
if [ ! -f "$QBRW_STP" ] && [ -f "$QBRW_CFG" ] && ! grep -qs '^BrowserApplication' "$QBRW_CFG" \
   && ! grep -qs '^BrowserApplication[^=]*=.' /etc/trinity/kdeglobals ; then
  QBRW_SRC="$( dash /usr/share/apps/q4os_system/bin/print_xdgcfghome_plasma.sh )/kdeglobals"
  QBRW_VAL=""
  if [ "$QBRW_SRC" != "$QBRW_CFG" ] && grep -qs '^BrowserApplication' "$QBRW_SRC" ; then
    QBRW_VAL="$( kreadcfgpm --file "$QBRW_SRC" --group 'General' --key 'BrowserApplication' )"
  fi
  case "$QBRW_VAL" in
    */*|konq*|kfm*)
      ;;
    *.desktop)
      for QBRW_DIR in "$HOME/.local/share/applications" /usr/local/share/applications /usr/share/applications ; do
        if [ -f "$QBRW_DIR/$QBRW_VAL" ] ; then
          kwrtcfgpm --file "$QBRW_CFG" --group 'General' --key 'BrowserApplication' "$QBRW_VAL"
          mkdir -p "$HOME/.local/share/q4os"
          : > "$QBRW_STP"
          break
        fi
      done
      ;;
  esac
  unset QBRW_SRC QBRW_VAL QBRW_DIR
fi
unset QBRW_STP QBRW_CFG
