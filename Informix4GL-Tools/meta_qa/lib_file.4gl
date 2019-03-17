####################################################################
# SCCS    : @(#) lib_file.4gl 1.1.1.19 97/03/07
# PURPOSE : This suite of functions is specifically designed to handle
#           all procedures that are relevant for interfacing between
#           systems using file transfers.  Most probably, these
#           functions would be utilised by handlers  whose
#           communications service is either FTP or UUCP.
# CREATED :
# MODIFIED:
# AUTHORS : Pratiba Daya, Eric van der Merwe
#
# Function object groups
# ______________________
#
#    find_next_file()
#    unique_out_file()
#    validate_file()
#    poll_file()
#    calc_size()
#    is_file_complete()
#    clean_up()
#    remove_empty_extract_file()
#
# MQ1 - MQ Changes 
###################################################################

define
    _scratch    char(512),
    _error_msg  char(512)


####################################################################
# Purpose: The next file for the in_stream is retrieved
# Returns: The function returns true or false
# Note   : any file found is returned to the calling function.
# Author :
# Date   :
####################################################################
function find_next_file(transit_dir,file_type)
define
    transit_dir      char(64),
    file_type        char(64),
    oldest_file      char(64),
    unique_file      char(64),
    uniq_path        char(128),
    uniq_file_handle integer,
    date_            datetime hour to fraction(5),
    err              integer

    let date_ = current

    # If file type has not been specified return empty string.
    if file_type is null then return "" end if

    # Specify destination to current location id for load.
    let unique_file = "find_file",date_
    let _scratch =
        "cd ",transit_dir clipped,";",
        "ls -tr ",file_type clipped,
        "*  > ",unique_file
    let err = _run( _scratch )

    let uniq_path = transit_dir clipped,unique_file clipped
    # Get the shell command output.
    let uniq_file_handle = open_file(uniq_path,"r")
    if not uniq_file_handle then
        let _scratch = "lib_file.4gl invalid file handle error 3: Opening temp file: ",
            unique_file
        call errorlog(_scratch)
        let oldest_file = ""
    else
        call read_file(uniq_file_handle) returning oldest_file,err
        call close_file(uniq_file_handle) returning err
    end if

    let _scratch = "rm ",uniq_path
    let err = _run(_scratch)

    return oldest_file

end function {  find_next_file()  }


####################################################################
# Purpose: To create a unique name for the output stream file.
# Returns: The function returns a unique name.
# Note   :
####################################################################
function unique_out_file(transit_dir,out_file,com_flag)
define
    #KO
    day_          integer,
    time_         char(10),
    hour_         char(2),
    min_          char(2),
    secs_         integer,

    transit_dir  char(64),
    out_file     char(64),
    file_name    char(64),
    com_flag     char(64),
    date_stamp   datetime year to fraction(5)

    let day_  = day(today)
    let time_ = time
    let hour_ = time_[1,2]
    let min_  = time_[4,5]
    let secs_ = time_[7,8]

    let date_stamp = current
    if com_flag is null or com_flag = " " then
        let file_name =    out_file clipped, hour_, min_, secs_ using "&&",
                        ".", day_ using "&&"
    else
        let file_name = com_file_name(transit_dir,out_file,com_flag)
    end if

    return file_name

end function {  unique_out_file()  }


####################################################################
# Purpose: A file is checked whether it has been completly
#           transmitted before further processing.  If only partial
#           transmission had taken place polling is enabled up
#           to a time limit.
# Returns: True or false
# Author : PD.
# Date   : 8/12/96.
####################################################################
function validate_file(transit_dir,in_file_name,poll_status)
define
	transit_dir  char(128),
	l_file_name  char(128),
    in_file_name char(64),
    poll_status  integer

    let poll_status = ch_null(poll_status)
	let l_file_name = ""
	let l_file_name = transit_dir clipped,in_file_name clipped
    if is_file_complete(l_file_name) then
        return true
    else
        if not poll_status then
            let _scratch = "lib_file.4gl error 4: File incomplete and polling swithed off: ",
                in_file_name
            call errorlog( _scratch )
            return false
        else
            # Call function in main to either poll for
            # file until complete or exit.
            return poll_file(l_file_name,poll_status)
        end if
    end if

end function {  validate_file()  }


####################################################################
# Purpose: Poll for a file on condition that after a maximum of 30
#          minutes the file must increase in size.  If the file
#          size does not increase polling is terminated.
# Returns: The function returns true or  false
# Note   :
# Author :
# Date   :
####################################################################
function poll_file(in_file_name,poll_status)
define
    in_file_name    char(128),
    poll_status,
    poll_counter,
    returned,
    found_it,
    retrys,
    file_size,
    new_file_size   integer

    let file_size = 0
    let retrys = 0
    let found_it = false

    # Poll for complete file.
    for poll_counter = 1 to poll_status
        sleep poll_status
        if is_file_complete(in_file_name) then
            let found_it = true
            exit for
        else
            let new_file_size = calc_size(in_file_name)
            if new_file_size > file_size then
                let file_size = new_file_size
                sleep poll_status
                continue for
            else
                if poll_counter > poll_status then
                    let found_it = false
                    exit for
                else
                    continue for
                end if
            end if
        end if
    end for

    if found_it then return true else return false end if

end function {  poll_file()  }


####################################################################
# Purpose: this function calculates the size of the given file
# Returns: The function returns the size of the file
# Note   :
# Author :
# Date   :
####################################################################
function calc_size(in_file_name)
define
    in_file_name  char(128),
    unique_file char(64),
    file_size     integer,
    file_handle integer,
    date_         datetime hour to fraction(5),
    err           char(1)

    let date_ = current
    let unique_file = "file_size",date_
    let _scratch =
        "ls -al ",in_file_name clipped,
        "|awk '{print ($5)}' > ",unique_file
    let err = _run( _scratch )
    let file_handle =  open_file(unique_file,"r")
    if file_handle then
        call read_file(file_handle) returning file_size, err
        call close_file(file_handle) returning err
    else
        let file_size = 0
    end if

    let _scratch = "rm ",unique_file
    let err = _run(_scratch)
    return file_size

end function {  calc_size(l_filename)  }


####################################################################
# Purpose: a test to ensure a complete file has been received by
#          checking for a valid trailer record.
# Returns: The function returns true or false
# Note   :
# Author :
# Date   :
####################################################################
function is_file_complete(in_file_name)
define
    in_file_name char(128),
    str          char(64),
    unique_name  char(100),
	l_delimiter	 char(1),     		#MQ1
	l_delimiter_flag integer,     	#MQ1
    file_handle  integer,
    err          integer,
    date_        datetime hour to fraction(5)

    # Read last record to test whether it is a trailer.
    let date_ = current
    let unique_name = "./com_file",date_
    let err = is_compressed(in_file_name)
    if err is null then
        call errorlog("lib_file.4gl error 1: in_file_name is null")
        return false
    end if
    if err then
        let _scratch = "zcat ",in_file_name clipped,"| tail -1 >",unique_name
        let err = _run(_scratch)
    else
        let _scratch = "tail -1 ",in_file_name clipped," > ",unique_name
        let err = _run(_scratch)
    end if
    let file_handle = open_file(unique_name,"r")
    if file_handle = 0 then
        # Could not find the file - exit
        let _error_msg = "lib_file.4gl error 2: Trailer file could not be opened "
        call errorlog(_error_msg)
        return false
    end if

	let _scratch = ""
	let str = ""	# MQ1
    call read_file(file_handle) returning _scratch,err
	let str = _scratch  # MQ1

    # MQ1 call split("|",_scratch) returning err  #no need for no of fields
    call close_file(file_handle) returning err
    let _scratch = "rm ",unique_name clipped
    let err = _run(_scratch)
	
	# MQ1 let str = ""
    # MQ1 let str = field(1)

    if str[1,3] = "EOF" then
        return true
    else
        return false
    end if

end function {  is_file_complete()  }


####################################################################
# Purpose: Move processed or unprocessed files to relevant directories
# Returns:
# Note   :
# Author :
#####################################################################
function clean_up(transit_dir,file_name,success_path,unsuccess_path,err)
define
    transit_dir    char(128),
    file_name      char(128),
    success_path   char(128),
    unsuccess_path char(128),
    err            integer

    if err then
        #Move successfully loaded/extracted files to processed directory.
        let _scratch = "mv ", transit_dir clipped, file_name clipped, " ",
                  success_path clipped,file_name clipped
        let err = _run(_scratch)
    else
        #Move unsuccessfully loaded/extracted files to unprocessed directory.
        let _scratch = "mv ", transit_dir clipped,file_name clipped, " ",
                  unsuccess_path clipped,file_name clipped
        let err = _run(_scratch)
    end if

end function {  clean_up(l_file_types)  }


####################################################################
# Purpose: The empty extract file is removed
# Returns:
# Note   :
# Author :
#####################################################################
function remove_empty_extract_file(transit_dir,ostream)
define
    transit_dir    char(64),
    ostream        char(64),
    err          integer

    let _scratch =  "rm ", transit_dir clipped,ostream clipped
    let err = _run( _scratch )

end function {  remove_empty_extract()  }

## EOF
