#!/bin/bash

. /srv/http/bash/common.sh

file_label=$dirshm/dabradio/DABlabel.txt # output from dab-start.sh - dab-rtlsdr-3
file_slide=$dirshm/dabradio/DABslide.jpg # ^^
station=$( sed -n "\|^$( mpc -f %file% current )| {s|.*/||; p; q}" $dirmpd/radio )

for i in {0..9}; do
	[[ -e $file_label ]] && break
	
	sleep 5
done

while true; do
	label=$( < $file_label )
slide=$( stat -c %Y $file_slide 2> /dev/null )
	[[ $label == $label_prev && $slide == $slide_prev ]] && sleep 5 && { [[ $STATUS && -e $file_label ]] && mpc status | grep -q "^.playing" && pushData mpdplayer "$STATUS"; continue; }
	
	label_prev=$label
	slide_prev=$slide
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
		file_cover=$dirshm/online/$( alphaNumeric $label )$slide.jpg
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
, "file"      : "'$( mpc -f %file% current )'"
, "webradio"  : true
}'
	$dirbash/status-push.sh "$STATUS"
	pushData mpdplayer "$STATUS"
	coverFileLimit
	sleep 10
done
