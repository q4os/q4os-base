#!/bin/sh

#This was a generic runner ("$@" as root), allowed without a password by /etc/sudoers.d/20_q4os_confd.
#No Q4OS tool calls it, so it runs nothing any more. The file stays because that sudoers line, written
#by the system installer and owned by no package, still names it.
exit 1
