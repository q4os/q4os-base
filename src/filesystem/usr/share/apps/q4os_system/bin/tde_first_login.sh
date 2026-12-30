#!/bin/sh
#the first login of an account to Trinity: called by starttde before the session starts

if ! $TDEDIR/bin/kreadconfig --file "q4osrc" --group "General" --key "first_login" --default "true" --type "bool" ; then
  exit
fi
if ! $TDEDIR/bin/kreadconfig --file "kpersonalizerrc" --group "General" --key "FirstLogin" --default "true" --type "bool" ; then
  #only needed for transiting current installations, remove this condition for future q4os/quark releases as not need
  $TDEDIR/bin/kwriteconfig --file "q4osrc" --group "General" --key "first_login" "false"
  exit
fi

SRCFNAME1="tde_first_login"
LOGT_FILE="$HOME/.appsetup2/log/${SRCFNAME1}_$( date +%Y-%m-%d-%H-%M-%S ).log"
mkdir -p "$( dirname "$LOGT_FILE" )"
echo "Creation time: $( date +%Y-%m-%d-%H-%M-%S )" > "$LOGT_FILE"

( (

PATH=/opt/trinity/bin:$PATH
TDEVESRION1="$(tde-config --version | grep '^TDE:' | awk -F' R' '{print $2}')"
QAPTDISTR_A="$( dash /usr/share/apps/q4os_system/bin/print_qaptdistr.sh )"
ACTIVE_USER="$( whoami )"
echo "Trinity version: $TDEVESRION1"
echo "Distro: $QAPTDISTR_A"
echo "Active user: $ACTIVE_USER"
echo "Running tde_first_login ..."

if [ -f "$HOME/.addlangenv.sh" ] ; then
  . /usr/share/apps/q4os_system/bin/exportlang.sh
fi
xdg-user-dirs-update

echo "ensuring the menu structure directory exists .."
mkdir -p "$( dash /usr/share/apps/q4os_system/bin/print_xdgcfghome_tde.sh )/menus/"

echo "seting keyboard layout .."
dash /usr/share/apps/q4os_system/bin/kblayout_mod.sh --write-tdeconfig

echo "disabling khotkeys daemon"
$TDEDIR/bin/kwriteconfig --file "khotkeysrc" --group "Main" --key "Autostart" "false"
$TDEDIR/bin/kwriteconfig --file "khotkeysrc" --group "Main" --key "Disabled" "true"
pkill khotkeys

if [ "$( $TDEDIR/bin/kreadconfig --file "/etc/q4os/q4base.conf" --group "OnInstall" --key "soundcard" )" = "0" ] ; then
  echo "disabling sound for user: $ACTIVE_USER"
  $TDEDIR/bin/kwriteconfig --file "kcmartsrc" --group "Arts" --key "StartServer" "false"
  $TDEDIR/bin/kwriteconfig --file "knotifyrc" --group "StartProgress" --key "Arts Init" "false"
  $TDEDIR/bin/kwriteconfig --file "knotifyrc" --group "StartProgress" --key "Use Arts" "false"
else
  echo "setting sound volume levels"
  dash /usr/share/apps/q4os_system/bin/set_kmix_levels #unmute/set pcm and master volume after install
fi
q4hw-info --thinkpad-r51
if [ "$?" = "0" ] ; then
  echo "disable numlock on start for user: $ACTIVE_USER"
  $TDEDIR/bin/kwriteconfig --file "kcminputrc" --group "Keyboard" --key "NumLock" "1"
fi
q4hw-info --eeepc
if [ "$?" = "0" ] ; then
  echo "disable numlock on start for user: $ACTIVE_USER"
  $TDEDIR/bin/kwriteconfig --file "kcminputrc" --group "Keyboard" --key "NumLock" "1"
fi

#remove konqueror toolbars configuration as it has changed from 14.1.6
#todo: consider to restore toolbars for new distros
if dpkg --compare-versions "$TDEVESRION1" ge "14.1.6" ; then
  echo "Removing toolbars configuration as it has changed since 14.1.6 ..."
  rm -r $HOME/.trinitykde/share/apps/konqueror/
  rm -r $HOME/.trinity/share/apps/konqueror/
  mkdir -p $HOME/.trinity/share/apps/konqueror/profiles
  cat > "$HOME/.trinity/share/apps/konqueror/profiles/webbrowsing" << EOF
[Profile]
FullScreen=false
Name[\$e]=Web Browsing
RootItem=Tabs0
Tabs0_Children=ViewT0
Tabs0_activeChildIndex=0
ViewT0_LinkedView=false
ViewT0_LockedLocation=false
ViewT0_PassiveMode=false
ViewT0_ServiceName=tdehtml
ViewT0_ServiceType=text/html
ViewT0_ToggleView=false
ViewT0_URL[\$e]=https://trinitydesktop.org/
XMLUIFile=konqueror.rc
EOF
fi

if [ -f "/etc/q4oslivemedia" ] ; then
  echo "Disable screen locking for live session ..."
  $TDEDIR/bin/kwriteconfig --file "kdesktoprc" --group "ScreenSaver" --key "Lock" "false"
fi

$TDEDIR/bin/kwriteconfig --file "kpersonalizerrc" --group "General" --key "FirstLogin" "false" #disable any possible kpersonalizer first boot actions
$TDEDIR/bin/kwriteconfig --file "q4osrc" --group "General" --key "first_login" "false"

) 2>&1 ) >> "$LOGT_FILE"
