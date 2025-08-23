#!/bin/bash

user_name="jiho.jung"
server="172.30.1.72"
bind_port=5000
logfile="./teleport_auth.log"
url=""
tsh_login_pid=""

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
	ssh -tt $user_name@$server "tsh login --proxy=${region}-access-proxy.spcinfra.cloud:443 --auth=spc-idp-spcinfra --browser=none --bind-addr $server:$bind_port" 2>&1 > $logfile &
	tsh_login_pid=$!

	echo "tsh login pid: $tsh_login_pid"

	while [ "$url" == "" ]; do
		sleep 1

		# read again last line
		#url=$(tail -n 2 $logfile  | grep http | xargs)
		#
		loggedin=$(cat $logfile  | grep "Logged in as" | xargs)
		if [ "$loggedin" != "" ]; then
			echo "Already Loggined in"
			exit 0
		fi

		url=$(cat $logfile  | grep http | xargs)
	done

	url=$(echo -e "$url" | tr -d '\r')
	url=$(echo -e "$url" | tr -d '\n')
	#hexdump -ve '1/1 "%.2x"' <<< $url
	echo "got url: $url"	
}

parse_url() {
	# Extract the protocol (includes trailing "://").
	parsed_proto="$(echo $url | sed -nr 's,^(.*://).*,\1,p')"

	# Remove the protocol from the URL.
	parsed_url="$(echo ${url/$parsed_proto/})"

	# Extract the user (includes trailing "@").
	parsed_user="$(echo $parsed_url | sed -nr 's,^(.*@).*,\1,p')"

	# Remove the user from the URL.
	parsed_url="$(echo ${parsed_url/$parsed_user/})"

	# Extract the port (includes leading ":").
	parsed_port="$(echo $parsed_url | sed -nr 's,.*(:[0-9]+).*,\1,p' | cut -d ":" -f 2)" 

	# Remove the port from the URL.
	parsed_url="$(echo ${parsed_url/$parsed_port/})"

	# Extract the path (includes leading "/" or ":").
	parsed_path="$(echo $parsed_url | sed -nr 's,[^/:]*([/:].*),\1,p')"

	# Remove the path from the URL.
	parsed_host="$(echo ${parsed_url/$parsed_path/})"

	#echo "proto: $parsed_proto"
	#echo "user: $parsed_user"
	#echo "host: $parsed_host"
	#echo "proxy port: $parsed_port"
	echo "path: $parsed_path"
}

run_tunnel() {
	# set reverse tunnel
	ssh -tt -L $parsed_port:127.0.0.1:$parsed_port $user_name@$server 2>&1 > /dev/null &
	tunnel_pid=$!
	echo "tunnel pid: $tunnel_pid"
}

wait_done() {
	# empty logfile
	echo > $logfile

	# waiting until done
	count=1
	while : ; do
		sleep 1

		echo "Waiting completed authentication: $count"
		loggedin=$(cat $logfile  | grep "Logged in as" | xargs)
		if [ "$loggedin" != "" ]; then
			echo "Loggined in"
			break
		fi

		if [ $count -eq 60 ]; then
			echo
			echo "ERROR: Authentication. "
			break
		fi
		let count=$count+1
	done

	echo "Completed authentication"
	echo 

	cat $logfile
}

kill_process() {
	# kill them
	if [ "$tsh_login_pid" != "" ]; then
		kill $tsh_login_pid
	fi

	if [ "$tunnel_pid" != "" ]; then
		kill $tunnel_pid
	fi
}

select_region
run_tsh_login
#parse_url
#run_tunnel

sleep 1

# run local web browser on MacBook
open $url 

wait_done

kill_process


