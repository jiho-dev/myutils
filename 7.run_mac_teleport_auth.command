#!/bin/bash

all_regions=("spc-kr" "spc-sg" "spc-eu" "spc-us")
region=""
re='^[0-9]+$'
 
select_region() {
	PS3="Select Region: "
	item_len=${#all_regions[@]}

	select item in ${all_regions[@]}; do
		if [ "${REPLY}" == "" ]; then
			echo "Wrong selection: Select any number from 1-$item_len"
		elif ! [[ ${REPLY} =~ $re ]] ; then
			echo "Not number: $REPLY"
		elif [ 1 -le "$REPLY" ] && [ "$REPLY" -le $item_len ]; then
			break;
		else
			echo "Wrong selection: Select any number from 1-$item_len"
		fi
	done

	region=$item
	echo
	echo "Selected Region: ${region}"
}

run_tsh_login() {
	# start teleport login
	tsh login --proxy=${region}-access-proxy.spcinfra.cloud:443 --auth=spc-idp-spcinfra 
}

check_status() {
	status=$(tsh status | grep "Logged in as")
	if [ "$status" != "" ]; then
		tsh status
		exit 0
	fi
}

check_status
select_region
run_tsh_login
echo "completed"
