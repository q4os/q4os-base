#!/bin/sh
#source this script from starttde

#KDE programs started in Trinity knew no applications, "Open with" was empty: they look for applications.menu, which
#/opt/trinity/etc/xdg/menus has now. A list built without it stays empty until it is removed: once per account,
#KDE builds it again by itself
QKSY_STP="$HOME/.local/share/q4os/.kde_applications.stp"
if [ ! -f "$QKSY_STP" ] ; then
  rm -f "${XDG_CACHE_HOME:-$HOME/.cache}"/ksycoca6_* "${XDG_CACHE_HOME:-$HOME/.cache}"/ksycoca5_*
  mkdir -p "$HOME/.local/share/q4os" && : > "$QKSY_STP"
fi
unset QKSY_STP
