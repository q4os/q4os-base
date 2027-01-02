#!/bin/sh

#open_weblink.sh <file>: opens a web link saved in Windows (a .url file: a favourite, a page dragged to the desktop) in
#the default web browser, by q4os-weblink.desktop. Only a web address (http, https, ftp) is opened; a link to anything
#else - a local file, a program, a script - does nothing.

[ -f "$1" ] || exit 1

#the first address of the file. Windows ends its lines with CR LF; a link file is small, so only its start is read
URL1="$( head -c 65536 "$1" | LC_ALL=C sed -n 's/^[Uu][Rr][Ll]=//p' | head -n1 | tr -d '\r' )"

case "$URL1" in
  *[[:space:][:cntrl:]\"\`\\\<\>]*)
    exit 1
    ;;
  [Hh][Tt][Tt][Pp]://?*|[Hh][Tt][Tt][Pp][Ss]://?*|[Ff][Tt][Pp]://?*)
    ;;
  *)
    exit 1
    ;;
esac

if [ "$( dash /usr/share/apps/q4os_system/bin/print_session.sh )" = "trinity" ] ; then
  exec /opt/trinity/bin/kfmclient openURL "$URL1"
fi
exec xdg-open "$URL1"
