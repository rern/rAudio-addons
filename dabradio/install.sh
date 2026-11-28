#!/bin/bash

. /srv/http/bash/settings/addons.sh

installstart $@

pacman -Sy --noconfirm dab-scanner
cd $dirbash
for f in dab.service dab-scan.sh dab-start.sh status-dab.sh; do
	curl -LO https://github.com/rern/rAudio-addons/dabradio/archive/refs/$f
done
mv dab.service /etc/systemd/system
chmod +x dab* status-dab.sh

installfinish
