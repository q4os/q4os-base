#!/bin/sh

if [ "$1" = "--noninteractive" ] ; then
  export DEBCONF_FRONTEND="noninteractive"
  export DEBIAN_FRONTEND="noninteractive"
  export APTG_OPT0="--allow-unauthenticated --allow-downgrades --assume-yes -o Dpkg::Options::=--force-confdef -o Dpkg::Options::=--force-confold"
  export APTG_OPT1="--force-confdef --force-confold"
fi

#----------------------------------------------------------------------------------------------
check_pksys_fc ()
{
  local PBRK="0"
  apt-get $APTG_OPT0 check
  if [ "$?" != "0" ] ; then
    local PBRK="1"
  fi
  # dpkg --audit exits 0 whenever it ran (only dpkg's check commands return 1), so it is its output that
  # tells: packages unpacked but not configured, half-installed, needing a reinstall
  local AUDIT="$( dpkg --audit 2>&1 )"
  if [ -n "$AUDIT" ] ; then
    echo "$AUDIT"
    local PBRK="1"
  fi
  return "$PBRK"
}

#----------------------------------------------------------------------------------------------
# packages a killed dpkg left half-installed or flagged "reinstall required": neither
# "dpkg --configure -a" nor "apt-get -f install" brings them back, a reinstall does
reinstall_interrupted ()
{
  local REINST="$( dpkg-query -W -f='${db:Status-Abbrev}\t${binary:Package}\n' 2>/dev/null | awk -F'\t' 'substr($1,2,1)=="H" || substr($1,3,1)=="R" {print $2}' )"
  if [ -n "$REINST" ] ; then
    echo "Reinstalling interrupted packages:" $REINST
    apt-get $APTG_OPT0 install --reinstall $REINST
  fi
}

#----------------------------------------------------------------------------------------------
# Script start
#----------------------------------------------------------------------------------------------
if [ "$( id -u )" != "0" ] ; then
 echo "Only root can run, exiting ..."
 exit 20
fi

echo "Waiting for package system to be released .."
if ! dash /usr/share/apps/q4os_system/bin/qapt_wsr.sh ; then #waiting for apt safe ready
  #only with QAPT_WAIT_MAX set
  echo "Package system busy, repeat a bit later .."
  exit 10
fi
echo "Done."

check-apt-busy
if [ "$?" = "1" ] ; then
  echo "Package system busy, repeat a bit later .."
  exit 10
fi
echo "Checking package system .."

#phase 1
check_pksys_fc
if [ "$?" = "0" ] ; then
  echo "Package system ok."
  exit 0
else
  echo "Package system inconsistent, recovering ..."
  dpkg $APTG_OPT1 --configure -a
  reinstall_interrupted
  apt-get $APTG_OPT0 -f install
fi

#phase 2
check_pksys_fc
if [ "$?" = "0" ] ; then
  echo "Package system ok."
  exit 0
else
  echo "Package system still inconsistent, recovering ..."
  apt-get --assume-yes update
  dpkg $APTG_OPT1 --configure -a
  reinstall_interrupted
  apt-get $APTG_OPT0 -f install
fi

check_pksys_fc
if [ "$?" = "0" ] ; then
  echo "Package system ok."
  exit 0
else
  echo "Package system is in non consistent state, it has to be recovered manually."
  exit 1
fi
