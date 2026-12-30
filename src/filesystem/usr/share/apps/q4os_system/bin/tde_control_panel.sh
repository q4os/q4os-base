#!/bin/sh
#kcontrol opens the Control Panel in Konqueror instead of the Trinity Control Center; called by kcontrol itself

if [ "$1" = "--version" ] ; then
  touch /tmp/.enabkcontr.stp
  kcontrol --version
  rm -f /tmp/.enabkcontr.stp
  exit
fi

konqueror --profile "ctrl_panel" --caption "Control Panel" --icon "kcontrol" settings:/ &
