#!/bin/sh
#print the Trinity theme for a new account, nothing when there is none

THEME1="$( kreadcfgpm --file "/etc/q4os/q4base.conf" --group "General" --key "default_theme" )"
if [ -z "$THEME1" ] && [ "$( uname -m )" = "x86_64" ] && [ -f "/opt/trinity/share/apps/kthememanager/themes/Debonaire/Debonaire.xml" ] ; then
  #installed with Plasma only, Trinity was added later: the installer writes the theme for its own Trinity only
  if [ "$( kreadcfgpm --file "/etc/q4os/q4base.conf" --group "OnInstall" --key "plasma_de" )" = "yes" ] && \
     [ "$( kreadcfgpm --file "/etc/q4os/q4base.conf" --group "OnInstall" --key "trinity_de" )" = "no" ] ; then
    THEME1="Debonaire"
  fi
fi
echo "$THEME1"
