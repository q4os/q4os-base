#!/bin/sh
#source this script from starttde

#the shadow rule for Firefox went by the window title and took the shadow also from its installer; change it in existing homes
if grep -qsxF '  "n:w:*Firefox*",' "$HOME/.compton-tde.conf" ; then
  sed -i "s/^  \"n:w:\*Firefox\*\",\$/  \"class_g *?= 'firefox'\",/" "$HOME/.compton-tde.conf"
fi

#VirtualBox lays a transparent window over the whole screen in full-screen mode, and its shadow darkened the guest's
#picture; add the rule to existing homes
if [ -f "$HOME/.compton-tde.conf" ] && ! grep -qF "VirtualBoxVM" "$HOME/.compton-tde.conf" ; then
  sed -i "s/^  \"class_g \*?= 'firefox'\",\$/&\n  \"class_g = 'VirtualBoxVM'\",/" "$HOME/.compton-tde.conf"
fi
