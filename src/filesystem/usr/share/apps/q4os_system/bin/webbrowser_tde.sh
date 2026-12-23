#!/bin/sh

#"Web Browser" desktop icon in Trinity: start the default web browser. Konqueror starts when no other one is set,
#together with its offer to install a full browser

export PATH="/opt/trinity/bin:$PATH"
BRW1="$( kreadconfig --file kdeglobals --group General --key BrowserApplication )"

case "$BRW1" in
  ""|konq*|kfm*)
    ;;
  "!"*)
    #a command chosen in the Control panel
    ${BRW1#!} &
    exit 0
    ;;
  *)
    for DDIR1 in "$HOME/.local/share/applications" /usr/local/share/applications /usr/share/applications /opt/trinity/share/applications/tde ; do
      if [ -f "$DDIR1/$BRW1" ] ; then
        kfmclient exec "$DDIR1/$BRW1"
        exit 0
      fi
    done
    ;;
esac

( dash "$HOME/.local/share/q4os/konqwhook/kwhksh" & )
konqueror --profile webbrowsing
exit 0
