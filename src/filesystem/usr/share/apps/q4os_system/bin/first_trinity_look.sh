#!/bin/sh
#an existing account logs in to Trinity for the first time, e.g. Trinity was added to a Plasma PC: give it the look of a
#new account; the first login script has run already, in the other desktop, when there was no Trinity theme to apply

[ "$QDSK_SESSION" = "trinity" ] || exit 0
CFGD="${TDEHOME:-$HOME/.trinity}/share/config"
[ -e "$CFGD/tdeconf_updaterc" ] && exit 0 #every Trinity session writes it: not the first one
[ -e "$CFGD/kcmthememanagerrc" ] && exit 0 #a theme has been set

THEME1="$( dash /usr/share/apps/q4os_system/bin/print_default_theme.sh )"
[ -n "$THEME1" ] || exit 0
[ -x "/opt/trinity/bin/ktheme_setter" ] || exit 0

echo "First Trinity login of this account, applying theme: $THEME1"
export TDEDIR="/opt/trinity"
export PATH="/opt/trinity/bin:$PATH"
export XDG_CONFIG_DIRS="/opt/trinity/etc/xdg:/etc/xdg:$XDG_CONFIG_DIRS"
dcopserver --nosid
tdebuildsycoca
THQ_THNAME="$THEME1" timeout 60 ktheme_setter
dcopserver_shutdown --wait
