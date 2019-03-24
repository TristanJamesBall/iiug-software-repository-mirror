#!/bin/ksh
#
# mkfinderr - Creates an unload file of the first line of all error messages
# in the system (run time is several hours). Once completed, create a database
# If the engine is upgraded, it would be wise to re-run the script.
#
# If the engine is upgraded, it would be wise to re-run the script.
#
# Jay Konigsberg - 4/2001
#
ErrorFile="infx_errors.731.uc7"
MaxErrorNo=-99999
ErrorNo=-1
rm -f $ErrorFile

while [ $ErrorNo -ge $MaxErrorNo ]
do
    Rtn=$(finderr $ErrorNo | head -1)
    if [ "$Rtn" = "Message number $ErrorNo not found." ]
    then
        print -n ""
    elif [ "$Rtn" = "$ErrorNo is outside the range of documented messages." ]
    then
        print Completed
        exit
    else
        Code=${Rtn%%    *}
        Text=${Rtn##*   }
        if [ "${Text##*\|}" != "$Text" ]
        then
            Text=${Text%%\|*}\\\|${Text##*\|}
        fi
        print - "${Code}|${Text}|" | tee -a $ErrorFile
    fi
    ((ErrorNo=ErrorNo-1))
done


