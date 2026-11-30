#!/bin/sh
#source this script from starttde

#needed for gtk3 applications to save settings properly
dbus-update-activation-environment --systemd XDG_CONFIG_HOME
#D-Bus/systemd activated services (xdg-desktop-portal) must see the Trinity desktop:
#flatpak "show in folder" opens the folder via the portal, which looks up the inode/directory
#handler (/opt/trinity/share/applications, trinity-mimeapps.list, Exec=kfmclient in /opt/trinity/bin)
dbus-update-activation-environment --systemd PATH XDG_DATA_DIRS XDG_CURRENT_DESKTOP
#fixme, or report a debian bug:
#'dbus-update-activation-environment' doesn't re-set variables,
#if they were set before ; how to do re-set env. variable ?
