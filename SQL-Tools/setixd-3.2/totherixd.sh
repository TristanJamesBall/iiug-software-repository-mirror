#!/bin/ksh
#
#   @(#)$Id: totherixd.sh,v 1.1 2006/02/14 18:35:59 jleffler Exp $
#
#   Set Informix environment to alternative values and execute command
#
#   Customization:
#   1.  Change the value of IXD (abbreviation for INFORMIXDIR).
#   2.  Change the pathname of the server environment-setting script.
#   3.  Select the permitted commands (default is dbaccess and onstat).
#       -- one valid option is to permit any command; simply remove the
#       -- conditional code and everything after the exec line

IXD=/opt/tother.informix.server     # Set this to the other INFORMIXDIR
. $IXD/etc/server.env               # Use the environment setting script

command=`basename $0 .sh`
case "$command" in
dbaccess|onstat)
    exec $IXD/bin/$command "$@";;
esac
echo "Unknown or disallowed command $0" 1>&2
exit 1
