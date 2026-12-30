#!/bin/sh

#ntfs_readonly.sh <device>: tells why the files of a Windows drive cannot be changed. Trinity's media manager
#of the Q4OS build of tdebase runs it when an NTFS partition was mounted read-only: "Shut down" of Windows
#keeps the drive in use (Fast Startup) and ntfs-3g opens it only for reading

. gettext.sh
export TEXTDOMAIN="q4os-base"

#a write protected stick or card has nothing to do with Windows
[ "$( cat "/sys/class/block/$( basename "$1" )/ro" 2> /dev/null )" = "0" ] || exit 0

exec /opt/trinity/bin/kdialog --title "$(eval_gettext "Windows Drive")" --caption "" --icon "messagebox_info" --dontagain "q4osmessagesrc:ntfs_readonly" \
  --msgbox "<p>$(eval_gettext "You can open the files on this drive, but not change them. Windows was not shut down completely and still uses the drive.")</p><p>$(eval_gettext "You need to start Windows and choose \"Restart\" there, not \"Shut down\".")</p>"
