#!/bin/bash

. /srv/http/bash/common.sh

file_label=$dirshm/dabradio/DABlabel.txt # output from dab-start.sh - dab-rtlsdr-3
file_slide=$dirshm/dabradio/DABslide.jpg # ^^
station=$( < $dirshm/radio )

for i in {0..9}; do
	[[ -e $file_label ]] && break
	
	sleep 5
done

while true; do
	label=$( < $file_label )
	[[ $label == $label_prev ]] && sleep 2 && continue
	
	label_prev=$label
	artist=
	artist_title=$( sed -E 's/ - |: /^/' <<< $label )
	if [[ $artist_title == *^* ]]; then
		artist=${artist_title/^*}
		title=${artist_title/*^}
	else
		title=$artist_title
	fi
	coverart=
	if [[ -e $file_slide ]]; then
		file_cover=$dirshm/online/$( alphaNumeric $label ).jpg
		cp -f $file_slide $file_cover
		coverart=${file_cover:9} # web path without /srv/http
	fi
	STATUS='{
  "Album"     : ""
, "Artist"    : "'$( quoteEscape $artist )'"
, "coverart"  : "'$coverart'"
, "play"      : true
, "state"     : "play"
, "station"   : "'$station'"
, "Time"      : 0
, "timestamp" : '$( date +%s%3N )'
, "Title"     : "'$( quoteEscape $title )'"
, "webradio"  : true
}'
	$dirbash/status-push.sh "$STATUS"
	coverFileLimit
	sleep 10
done
