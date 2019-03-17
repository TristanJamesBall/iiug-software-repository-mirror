
#Keep the first line blank!!
#
#**************************************************************************
#
#			                INFORMIX SOFTWARE, INC.
#			                   PROPRIETARY DATA
#
#	 THIS DOCUMENT CONTAINS TRADE SECRET DATA WHICH IS THE PROPERTY OF 
#   INFORMIX SOFTWARE, INC.  THIS DOCUMENT IS SUBMITTED TO RECIPIENT IN
#   CONFIDENCE.  INFORMATION CONTAINED HEREIN MAY NOT BE USED, COPIED OR 
#   DISCLOSED IN WHOLE OR IN PART EXCEPT AS PERMITTED BY WRITTEN AGREEMENT 
#   SIGNED BY AN OFFICER OF INFORMIX SOFTWARE, INC.
#
#   THIS MATERIAL IS PROTECTED BY COPYRIGHT AS AN UNPUBLISHED WORK UNDER
#   SECTIONS 104 AND 408 OF TITLE 17 OF THE UNITED STATES CODE. UNAUTHORIZED
#   USE, COPYING OR OTHER REPRODUCTION IS PROHIBITED BY LAW, AND MAY GIVE
#   RISE TO CIVIL AND CRIMINAL LIABLILTIES.
# 
#         Title: loadgif.sh
#        SCCSid: @(#)loadgif.sh	1.3 06/27/95 11:03:58 (c) Informix MIS
#   Description: script to load GIF's into catalog table of 
#                stores DB for examples
#        Author: Matthew Eichler, Systems Technology Group, MIS
#       Created: Tue Jun 27 08:42:31 PDT 1995 matthew
# 
#***************************************************************************
#

if [ "$#" != 1 ]
then
    echo "usage: $0 <storesdb name>"
    exit 
else
    STORESDB=$1
fi

if [ "$INFORMIXDIR" = "" ]
then
    echo "set Informix environment"
    exit 1 
else
    if [ -x "$INFORMIXDIR/bin/esql" ]
    then
        COMPILER="$INFORMIXDIR/bin/esql"
    else
        if [ -x "$INFORMIXDIR/bin/c4gl" ]
        then
            COMPILER="$INFORMIXDIR/bin/c4gl"
        else
            echo "No compiler"
            exit 1
        fi
    fi
fi

echo "Compiling blobload utility ..."
$COMPILER -o blobload blobload.ec
chmod 755 blobload

for catalog_num in 10001 10003 10004 10005 10007 10010 \
                   10015 10027 10031 10046 10049 10070
do
    echo "Loading item $catalog_num ..."
    ./blobload -u -f cn_"$catalog_num".gif -d $STORESDB \
             -t catalog -b cat_picture \
             -k catalog_num $catalog_num
    
done

echo "GIF load complete."
