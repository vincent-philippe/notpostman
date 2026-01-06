 
		==========NOTPOSTMAN===========
	

		This utility is made to send simple request to an API
		And then receive the response.

		It's just a simple wrapper of wget.

		SYNTAX :

		Export the origin of the api such as :

		export ORIGIN=http://my.api.local

		sh notpostman.sh [option] [endpoint] [extra_wget_options]
		
		Endpoint : 

		This might be any endpoint which should be call through the API


		Options :
		- "--verb|method=XXX" : Use the http verb XXX
		- "--body=body" : The file which might contain the body, default is 
		to use the body file provided along this program
	
