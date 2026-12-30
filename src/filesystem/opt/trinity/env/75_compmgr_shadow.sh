#!/bin/sh
#source this script from starttde

#the shadow rule for Firefox went by the window title and took the shadow also from its installer; change it in existing homes
if grep -qsxF '  "n:w:*Firefox*",' "$HOME/.compton-tde.conf" ; then
  sed -i "s/^  \"n:w:\*Firefox\*\",\$/  \"class_g *?= 'firefox'\",/" "$HOME/.compton-tde.conf"
fi
