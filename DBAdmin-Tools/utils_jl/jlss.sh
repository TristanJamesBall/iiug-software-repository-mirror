:	"$Id: jlss.sh,v 2.10 1997/05/12 11:15:27 johnl Exp $"
#
#   @(#)Generic JLSS Installation and Uninstallation Tool
#   @(#)(C) Copyright JLSS 1992-93,97

################################################################
# This script may be run by Bourne Shell or Korn Shell         #
################################################################
# This is a big script to enable all the products installed    #
# using this system to be handled on both installation and     #
# uninstallation with only two auxilliary files -- the `.lst'  #
# file and the `.ins' file.  And too make life about as easy   #
# as possible for the users, they only have to type 3 words    #
# once they have set the environment correctly:                #
#     Either:  jlss install prodcode                           #
#     Or:      jlss uninstall prodcode                         #
# where "prodcode" is the code name used by JLSS to identify   #
# the set of software which is to be installed or uninstalled. #
# The corresponding configuration files are prodcode.lst and   #
# prodcode.ins, and these are either in the current directory  #
# "." or in "./etc".  The software can be installed in either  #
# the current directory or some other directory, and the other #
# directory need not exist prior to installing the software.   #
################################################################
# This script insists that root runs it to ensure that all the #
# mkdir, chmod, chgrp and chown commands succeed.  If the user #
# will have sufficient privileges without being root, then the #
# test in the "Check Authorisation" section can be removed and #
# installation will proceed without problems.                  #
################################################################
# The script is fussy about the environment variables set in   #
# the configuration file so that any "exec" scripts can tell   #
# where the software has been placed.                          #
################################################################
# Set JLSS_NIS_INSTALL if the system uses NIS (or the user &   #
# group names are not available in /etc/passwd and /etc/group  #
# for any reason.  The install may fail less gracefully if     #
# JLSS_NIS_INSTALL is set (to any non-empty string value).     #
################################################################

################################################################
# Sample installation configuration file                       #
################################################################
# NB: Some variable names in the configuration file are fixed. #
#     These are: envdir, envusr, envgrp, envtmp, defdir,       #
#     defusr, defgrp, deftmp, IN_MSG, IN_TRAP, RM_MSG,         #
#     RM_TRAP, PRODUCT, FILELIST                               #
# Other variables can be defined to suit the installation.     #
# eg for FGLGEN, FGLGENBIN can be defined and exported for use #
# by the customisation script.  The environment variables in   #
# IN_MSG etc could be spelt out literally (eg SCCSDIR instead  #
# of $envdir), but envdir etc must be set.                     #
################################################################
#
#envdir=SCCSDIR
#defdir=/usr/local
#envusr=SCCSUSR
#defusr=bin
#envgrp=SCCSGRP
#defgrp=bin
#envtmp=SCCSTMP
#deftmp=${TMPDIR:-/tmp}/jlss
#
#PRODUCT="SCCS ToolKit Version 1 (1992-12-29)"
#
#IN_MSG='
#echo "    Base Directory:  $envdir=$DIR"
#echo "    Owner:           $envusr=$USR"
#echo "    Group:           $envgrp=$GRP"
#echo ""
#echo "The executables   will go in $envdir/bin"
#echo "The documentation will go in $envdir/doc"
#echo "The other files   will go in $envdir/etc"
#'
#
#IN_TRAP="
#echo 'Set: $envdir to define the location of the programs'
#echo '     $envusr to define the owner'
#echo '     $envgrp to define the group'
#trap 0
#exit 1"
#
#RM_MSG='
#echo "    Base Directory:  $envdir=$DIR"
#echo "    Owner:           $envusr=$USR"
#echo "    Group:           $envgrp=$GRP"
#echo ""
#echo "The executables   were placed in $envdir/bin"
#echo "The documentation were placed in $envdir/doc"
#echo "The other files   were placed in $envdir/etc"
#'
#
#RM_TRAP="
#echo 'Set: $envdir to define the location of the programs'
#echo '     $envusr to define the owner'
#echo '     $envgrp to define the group'
#echo '     $envtmp to define where the files are to be moved to'
#trap 0
#exit 1"
#
#FILELIST=etc/sccs.lst
################################################################

#######################
# Check authorisation #
#######################

arg0=`basename $0 .sh`
uid=`id | sed 's/uid=\([0-9][0-9]*\)[^0-9].*/\1/'`
case "$uid" in
0)	: OK;;
*)	echo "$arg0: You must be root to install this software" >&2
	exit 1;;
esac

#############
# Functions #
#############

usage(){
	echo "Usage: $arg0 [install|uninstall] product" >&2
	exit 1
}

config(){
	error "fault in configuration file $config"
}

error(){
	{
	echo "$arg0: $*"
	echo "$arg0: please report this to your supplier"
	echo
	[ -z "$PRODUCT" ] && echo "*** $MODE failed ***"
	[ -n "$PRODUCT" ] && echo "*** $MODE of $PRODUCT failed ***"
	echo
	} >&2
	exit 1
}

mkpath(){
	# Make all directories leading to named directory
	echo $file |
	awk -F/ '{	string = "";
				# $1 is empty
				for (i = 2; i <= NF; i++) {
					string = string "/" $i;
					print string;
				}
			}' |
	while read directory
	do
		if [ ! -d $directory ]
		then
			mkdir $directory
			chmod $perms $directory
			chgrp $group $directory
			chown $owner $directory
		fi
	done
}

chk_usrgrp(){
	if grep "^$USR:" /etc/passwd >/dev/null
	then	: OK
	else	echo "User $USR does not exist in /etc/passwd" >&2
			exit 1
	fi
	if grep "^$GRP:" /etc/group >/dev/null
	then	: OK
	else	echo "Group $GRP does not exist in /etc/group" >&2
			exit 1
	fi
}

###################
# Check arguments #
###################

case $# in
2)	case $1 in
	install)	MODE=Installation;;
	uninstall)	MODE=Uninstallation;;
	*)			usage;;
	esac;;
*)	usage;;
esac

PATH=$PATH:.:etc
export PATH

#############################
# Locate configuration file #
#############################

config=$2.ins
if [ -f $config -a -r $config ]
then : OK
elif [ -f etc/$config -a -r etc/$config ]
then : OK
else
	echo "$arg0: cannot locate configuration file $config for ${1}ing $2" >&2
	exit 1
fi

###########################
# Read configuration file #
###########################

# Ensure that we don't get affected by stray environment variables
FILELIST=
DIR=
USR=
GRP=
TMP=
PRODUCT=
IN_MSG=
RM_MSG=
RM_TRAP=
IN_TRAP=
envdir=
envgrp=
envusr=
envtmp=
defdir=
defgrp=
defusr=
deftmp=

. $config

#######################
# Check configuration #
#######################

[ -z "$envdir" ] && config
[ -z "$envgrp" ] && config
[ -z "$envusr" ] && config
[ -z "$envtmp" ] && config
[ -z "$defdir" ] && config
[ -z "$defgrp" ] && config
[ -z "$defusr" ] && config
[ -z "$deftmp" ] && config

eval "DIR=\${$envdir:=$defdir}"
eval "USR=\${$envusr:=$defusr}"
eval "GRP=\${$envgrp:=$defgrp}"
eval "TMP=\${$envtmp:=$deftmp}"

# Yes, the $ characters really are required!
export $envdir $envusr $envgrp $envtmp

[ -z "$FILELIST" ] && config
[ -z "$IN_MSG"   ] && config
[ -z "$IN_TRAP"  ] && config
[ -z "$PRODUCT"  ] && config
[ -z "$RM_MSG"   ] && config
[ -z "$RM_TRAP"  ] && config

#################################
# Installation & Uninstallation #
#################################
if [ $MODE = Installation ]
then

	echo ""
	echo ""
	echo "$MODE of $PRODUCT"
	echo ""
	echo "The software will be installed as follows:"
	echo ""
	eval "$IN_MSG"
	echo ""
	echo "If this is incorrect, hit the INTERRUPT key."
	echo "If this is correct,   hit the RETURN    key."
	echo ""
	echo ""

	trap "$IN_TRAP" 0 2 3
	read x || exit
	echo
	trap 0 2 3

	if [ -z "$JLSS_NIS_INSTALL" ]
	then chk_usrgrp
	fi

	echo "$MODE of $PRODUCT started...\c"
	sleep 5
	echo ""
	echo ""

	# Install programs and files
	sed -e 's/[ 	]*#.*//' -e '/^[ 	]*$/d' $FILELIST |
	while read file type link owner group perms
	do
		if [ $owner = - ] ; then owner=$USR ; fi
		if [ $group = - ] ; then group=$GRP ; fi
		case "$type" in
		directory)
			dirlist="$file $dirlist"
			file=$DIR/$file
			echo "Installing directory $file"
			[ -d $file ] || mkpath $file
			;;
		deleted)
			rm -f $DIR/$file
			;;
		link)
			file=$DIR/$file
			link=$DIR/$link
			[ -f $link ] || error "missing link file $link"
			rm -f $file
			ln $link $file
			;;
		symlink)
			file=$DIR/$file
			link=$DIR/$link
			[ -f $link ] || error "missing link file $link"
			rm -f $file
			ln -s $link $file
			;;
		file)
			[ -f $file ] || error "$file not found"
			dname=$DIR/`dirname $file`
			[ -d $dname ] || error "$dname is not a directory"
			mv $file tmp.$$			# Save file (in case it is already in situ)
			rm -f $DIR/$file		# Remove existing destination file (if any)
			mv tmp.$$ $DIR/$file	# Store new file in correct place
			chmod $perms $DIR/$file
			chgrp $group $DIR/$file
			chown $owner $DIR/$file
			;;
		exec)
			file=$DIR/$file
			if [ "$link" != "-" ]
			then link=$DIR/$link
			else link=
			fi
			[ -x $file ] || error "$file not executable"
			$file $link
			;;
		*)	error "unknown file type $type"
			;;
		esac
	done

	echo ""
	echo "$MODE of $PRODUCT complete"
	echo ""

else

	echo ""
	echo ""
	echo "$MODE of $PRODUCT"
	echo ""
	echo "The software was installed as follows:"
	echo ""
	eval "$RM_MSG"
	echo ""
	echo "The uninstalled software will be moved to:"
	echo ""
	echo "    Junk Directory:	$envtmp=$TMP"
	echo ""
	echo "If this is incorrect, hit the INTERRUPT key."
	echo "If this is correct,   hit the RETURN    key."
	echo ""
	echo ""

	trap "$RM_TRAP" 0 2 3
	read x || exit
	echo
	trap 0 2 3

	chk_usrgrp

	echo "$MODE of $PRODUCT started...\c"
	sleep 5
	echo ""
	echo ""

	# Uninstall programs and files
	sed -e 's/[ 	]*#.*//' -e '/^[ 	]*$/d' $FILELIST |
	{
	while read file type link owner group perms
	do
		if [ $owner = - ] ; then owner=$USR ; fi
		if [ $group = - ] ; then group=$GRP ; fi
		case "$type" in
		directory)
			dirlist="$DIR/$file $dirlist"
			file=$TMP/$file
			echo "Creating directory $file"
			[ -d $file ] || mkpath $file
			;;
		deleted|exec)
			: OK
			;;
		file|link)
			ifile=$DIR/$file
			jfile=$TMP/$file
			[ -f $ifile ] && mv $ifile $jfile
			;;
		*)
			error "unknown file type $type"
			;;
		esac
	done
	rmdir $dirlist 2>/dev/null
	}

	echo ""
	echo "$MODE of $PRODUCT complete"
	echo ""
	echo "Remember to remove the software from $TMP as soon as convenient"
	echo ""

fi
