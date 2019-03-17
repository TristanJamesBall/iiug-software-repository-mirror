MAIN

	DEFINE char_str   char(20)
	DEFINE str_len    integer

	DEFINE char_str1  char(20)
	DEFINE char_str2  char(20)

	DEFINE str_len1   integer
	DEFINE str_len2   integer

	DEFINE ret_code   integer 

	LET char_str  = ""
	LET char_str1 = ""
	LET char_str2 = ""

	LET char_str  = arg_val(1)

	LET char_str1 = arg_val(1)
	LET char_str2 = arg_val(2)

	LET str_len   = length ( char_str  clipped )

	LET str_len1  = length ( char_str1 clipped )
	LET str_len2  = length ( char_str2 clipped )

	LET ret_code = 0
	CALL fgl_isdigit( char_str clipped , str_len ) RETURNING ret_code
	DISPLAY "fgl_isdigit: [", ret_code,"][",char_str clipped,"]"

	LET ret_code = 0
	CALL fgl_strstr( char_str1 clipped , char_str2 clipped, str_len1, 
			str_len2 ) RETURNING ret_code
	DISPLAY " fgl_strstr: [", ret_code,"]"

	LET ret_code = 0
	CALL fgl_strcmp( char_str1 clipped , char_str2 clipped, str_len1, 
			str_len2 ) RETURNING ret_code
	DISPLAY " fgl_strcmp: [", ret_code,"]"

END MAIN
