#!/bin/sh
#cups-browsed 1.x stores the default options of a network printer as words and hands them back to CUPS, which
#expects numbers for some of them. Such a word turns into 0, the printer refuses it and every page is lost
#without a message. Put the numbers of the IPP standard (RFC 8011) in place of the words.
#Runs before cups-browsed starts and whenever it has written the files. Writes only if there is something to
#correct, otherwise it would trigger itself.

for OPTSFL1 in /var/cache/cups/cups-browsed-options-* ; do
  [ -f "$OPTSFL1" ] || continue
  grep -q '^\(print-quality\|orientation-requested\|finishings\)-default=\(0\|[a-z].*\)\?$' "$OPTSFL1" || continue
  sed -i \
    -e 's/^print-quality-default=draft$/print-quality-default=3/' \
    -e 's/^print-quality-default=normal$/print-quality-default=4/' \
    -e 's/^print-quality-default=high$/print-quality-default=5/' \
    -e 's/^orientation-requested-default=portrait$/orientation-requested-default=3/' \
    -e 's/^orientation-requested-default=landscape$/orientation-requested-default=4/' \
    -e 's/^orientation-requested-default=reverse-landscape$/orientation-requested-default=5/' \
    -e 's/^orientation-requested-default=reverse-portrait$/orientation-requested-default=6/' \
    -e 's/^finishings-default=none$/finishings-default=3/' \
    -e '/^\(print-quality\|orientation-requested\|finishings\)-default=\(0\|[a-z].*\)\?$/d' \
    "$OPTSFL1" #the last one: no number known, the printer uses its own default
done
exit 0
