#!/bin/sh
#source this script from starttde

#flatpak adds the folder of its programs to the session at login only, so a flatpak application installed
#in the same session as flatpak itself was missing in the start menu until the next login
case ":$XDG_DATA_DIRS:" in
  *:/var/lib/flatpak/exports/share:*|*:/var/lib/flatpak/exports/share/:*) ;;
  *) export XDG_DATA_DIRS="${XDG_DATA_DIRS:-/usr/local/share:/usr/share}:/var/lib/flatpak/exports/share" ;;
esac
