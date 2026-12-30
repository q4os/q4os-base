#!/bin/sh

#Plasma: install a new language, runs by the command "addlanguage"
#- choose a language and install its packages for the programs that are here: spell checker, LibreOffice,
#  Thunderbird, Firefox - the packages the Desktop Profiler installs with a profile in that language
#- the language and the formats of the desktop itself are set in System Settings > Region & Language, which is
#  opened at the end; that page generates the locale too

. gettext.sh
export TEXTDOMAIN="q4os-base"

QBIN="/usr/share/apps/q4os_system/bin"

for QDBUS in qdbus6 qdbus ; do
  command -v $QDBUS > /dev/null 2>&1 && break
done

progress_close ()
{
  [ -n "$PRGREF" ] || return 0
  $QDBUS $PRGREF close > /dev/null 2>&1
  unset PRGREF
}

is_installed ()
{
  [ "$( dash $QBIN/print_package_version.sh "$1" )" != "0" ]
}

WKVAR01="$( dash $QBIN/dowqi18.sh --select-lang "${LANG%%.*}" )"
if [ "$?" != "0" ] ; then
  echo "Canceled, exiting ..."
  exit 1
fi
LANC="$( echo "$WKVAR01" | awk -F';' '{ print $1 }' | tr '_' ' ' )"
LOCC="$( echo "$WKVAR01" | awk -F';' '{ print $2 }' )"
[ -n "$LOCC" ] || exit 1
echo "Locale selected: \"$LOCC\""

#the language packages of the programs that are installed, named as in the profiles
unset LPCKS
[ -n "$( dpkg-query -W -f='${Status}\n' 'hunspell-*' 2> /dev/null | grep '^install ok installed' )" ] && LPCKS="$LPCKS hunspell-##subst_lcode##"
is_installed "libreoffice-common" && LPCKS="$LPCKS libreoffice-l10n-##subst_lcode##"
[ -n "$( dpkg-query -W -f='${Status}\n' 'libreoffice-help-*' 2> /dev/null | grep '^install ok installed' )" ] && LPCKS="$LPCKS libreoffice-help-##subst_lcode##"
case "$( dash $QBIN/print_qaptdistr.sh )" in
  jammy|noble|resolute)
    #Quark: Ubuntu's names, and its translations of the system and of Plasma, which are packages there
    LPCKS="$LPCKS language-pack-##subst_lcode## language-pack-kde-##subst_lcode##"
    is_installed "thunderbird" && LPCKS="$LPCKS thunderbird-locale-##subst_lcode##"
    is_installed "firefox" && LPCKS="$LPCKS firefox-locale-##subst_lcode##"
    ;;
  *)
    is_installed "thunderbird" && LPCKS="$LPCKS thunderbird-l10n-##subst_lcode##"
    is_installed "firefox-esr" && LPCKS="$LPCKS firefox-esr-l10n-##subst_lcode##"
    is_installed "firefox" && LPCKS="$LPCKS firefox-l10n-##subst_lcode##"
    ;;
esac

PRGREF="$( /usr/bin/kdialog --title "$(eval_gettext "Language")" --progressbar "$(eval_gettext "Downloading language pack, please wait ...")" 0 )"
$QDBUS $PRGREF showCancelButton false > /dev/null 2>&1 #nothing here can be stopped half way
dash $QBIN/dowqi18.sh --aptupdate
RESLT="$?"
if [ "$RESLT" != "0" ] && [ "$RESLT" != "21" ] ; then #21: package system busy
  progress_close
  /usr/bin/kdialog --title "$(eval_gettext "Language pack")" --sorry "<p>$(eval_gettext "Unable to update, check Internet connection please.")</p>"
  exit 1
fi

#the names for the chosen language; a package that does not exist for it is left out
unset TOINST
for PCK1 in $( LANG="$LOCC" LANGUAGE="" LC_ALL="" IAPPS_DEB="$LPCKS" subst_lcode3.exu | sed -n 's/^sbsttapps1: //p' ) ; do
  [ -n "${PCK1##*#*}" ] || continue
  is_installed "$PCK1" && continue
  TOINST="$TOINST $PCK1"
done
echo "Packages to install:$TOINST"

if [ -n "$TOINST" ] ; then
  if [ -n "$( check_apt_busy.sh )" ] ; then
    progress_close
    /usr/bin/kdialog --title "$(eval_gettext "Language pack")" --sorry "<p>$(eval_gettext "Installation has not completed, package system is busy. Try it few minutes later please.")</p>"
    exit 1
  fi
  sudo -n /usr/lib/q4os/qapt-get --assume-yes install $TOINST
  for PCK1 in $TOINST ; do
    if ! is_installed "$PCK1" ; then
      progress_close
      /usr/bin/kdialog --title "$(eval_gettext "Language pack")" --sorry "<p>$(eval_gettext "Installation has not completed, package system is busy. Try it few minutes later please.")</p>"
      exit 1
    fi
  done
fi
progress_close

echo "Language \"$LANC\" has been added to system."
/usr/bin/kdialog --title "$(eval_gettext "Language")" --msgbox "<p>$(eval_gettext "Language <b>\${LANC}</b> has been added to system.")</p>"
#the desktop's own language and formats: KDE's page (Plasma 5 has kcmshell5 only)
KCMSH=kcmshell6 ; command -v $KCMSH > /dev/null || KCMSH=kcmshell5
$KCMSH kcm_regionandlang > /dev/null 2>&1 &
