#!/bin/sh

#no_browser.sh <address>: opens web addresses in Plasma while no web browser is installed (Basic profile), by
#q4os-no-browser.desktop of q4os-desktop-plasma. Without it the pages were shown as HTML code in Kate

. gettext.sh
export TEXTDOMAIN="q4os-base"

QBIN="/usr/share/apps/q4os_system/bin"
THIS="q4os-no-browser.desktop"

if [ "$( dash $QBIN/print_session.sh )" = "trinity" ] ; then
  exec /opt/trinity/bin/kfmclient openURL "$1"
fi

#a real browser goes before this one in Plasma (InitialPreference), other programs may choose by name
for DDIR in "$HOME/.local/share/applications" "$HOME/.local/share/flatpak/exports/share/applications" \
            /usr/local/share/applications /usr/share/applications /var/lib/flatpak/exports/share/applications ; do
  for DFILE in $( grep -ls '^MimeType=.*x-scheme-handler/https\{0,1\}\(;\|$\)' "$DDIR"/*.desktop 2> /dev/null ) ; do
    [ "$( basename "$DFILE" )" = "$THIS" ] && continue
    #its command without the field codes, "@@u ... @@" is Flatpak's
    BRW1="$( grep -m1 '^Exec=' "$DFILE" | sed 's/^Exec=//; s/@@[a-z]*//g; s/%[a-zA-Z]//g' )"
    [ -n "$BRW1" ] || continue
    eval "exec $BRW1 \"\$1\""
  done
done

kdialog --title "$(eval_gettext "Web Browser")" --icon "globe" --yes-label "$(eval_gettext "Software Centre")" --no-label "$(eval_gettext "Cancel")" \
  --yesno "$(eval_gettext "No web browser is installed. You need to install one to open web pages.")"
if [ "$?" = "0" ] ; then
  exec /usr/bin/swcentre5.exu
fi
exit 0
