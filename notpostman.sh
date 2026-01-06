#!/bin/bash
api_origin=${ORIGIN:-https://jsonplaceholder.typicode.com/todos/1}

####################{/HELP PART/}##################
if [[ $1 == "--help" ]]
then
	# when no args are provided or ?, then, display this help
	echo " 
		==========NOTPOSTMAN===========
	"
	echo "
		This utility is made to send simple request to an API
		And then receive the response.

		It's just a simple wrapper of wget.

		{Configuration}

		Export the origin of the api such as (no trailing slash):

		export ORIGIN=http://my.api.local
		
		{Syntax}

		sh notpostman.sh [option] [endpoint] [extra_wget_options]
		
		[option]

		- \"--verb|method=XXX\" : Use the http verb XXX
		- \"--body=body\" : The file which might contain the body, default is 
		to use the body file provided along this program

		[endpoint] 

                This might be any endpoint which should be call through the API
		
		[extra_get_options]

		You can pass any option there. Note that it should just be quoted if 
		it already contain quotes.

		{Example}

		bash notpostman.sh --method=POST /requests '--header=\"Content-type: application/json\"'

		
	"
	exit
fi

####################{\HELP PART\}##################

option_regex="--(method|verb)=(\w*)|--(body)=(\w*)" # detect existing options
argument_regex="^([^--]+.*)\s?" # a regex which detect a non option (meaning it's an argument)

####################{/LOOP OPTIONS/}###############
# default option value
api_method=GET
api_bodyfile=./body

for arg in "$@"
do
       	if [[ $arg =~ $option_regex ]]
	then # it's an option
	        arg_name=${BASH_REMATCH[1]}
        	arg_value=${BASH_REMATCH[2]}
		if [[ $arg_name == "method" || $arg_name == "verb" ]]
		then
			api_method=$arg_value
		fi
	elif [[ ${BASH_REMATCH[1]} =~ $argument_regex ]]
	then # we finished looping over option, now those are aguments
		break
	fi
done
##################{\LOOP OPTIONS\}###############

##################{/LOOP ARGUMENTS/}#############
# matching arguments now
nb_arg=0
wget_extra_args=()
api_ressource="/"

for arg in "$@"
do
	if [[ $arg =~ $argument_regex ]]
	then
		if [[ $nb_arg = 0 ]]
		then # first arg will be the api ressource
			not_starting_with_slash_regex="^[^/].*"
			api_ressource=${BASH_REMATCH[1]}
			if [[ $api_ressource =~ $not_starting_with_slash_regex ]]
			then # there's no starting slash, add it
				api_ressource="/${api_ressource}"
			fi
		fi
		nb_arg=$nb_arg+1
	elif [[ $nb_arg > 0 ]]
	then # remaining args are for wget for now, with no special handling
		wget_extra_args+=$arg
		nb_arg=$nb_arg+1
	fi
done

##################{\LOOP ARGUMENTS\}#############

##################{\CUSTOM BEHAVIOUR\}###########
is_http_regex="^http://"
if [[ $api_origin =~ $is_http_regex ]]
then
	wget_extra_args+=("--no-check-certificate")
fi
##################{/CUSTOM BEHAVIOUR/}###########

wget_cmd="wget $api_origin$api_ressource \
        --method=$api_method \
        -O response \
        --body-file=$api_bodyfile \
        --no-verbose \
        --server-response \
        ${wget_extra_args[@]}"
echo $wget_cmd
wget $api_origin$api_ressource \
	--method=$api_method \
	-O response \
	--body-file=$api_bodyfile \
	--no-verbose \
	--server-response \
	${wget_extra_args[@]}

#################{/INTERPRETING FILE/}###########
mime_type=$(file response --mime-type)
echo "

			RESPONSE FOR 
		
	${api_method} ${api_origin}${api_ressource}

"

plain_regex="application/javascript|text/plain"
if [[ -z $(cat response) ]]
then	
	echo "RESPONSE WAS EMPTY"
elif [[ $mime_type =~ "application/json" ]]
then
	# parse json
	cat response | jq
elif [[ $mime_type =~ $plain_regex ]]
then
	echo $(cat response) > response.html
	cat response.html
	# open response.html could be used to display in browser
else
	cat response
fi

#################{\INTERPRETING FILE\}########### 

echo "



"
