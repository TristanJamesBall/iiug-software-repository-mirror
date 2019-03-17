:	"@(#)$Id: ixcreate.sh,v 1.16 1997/05/02 15:55:36 johnl Exp $"
#
#   Install selected Informix software.
#
# * Should normally be run by root as it uses chown/chgrp to set permissions.
# * Although intended for use on R&D machines, it will work on others, but
#   typically it will need to be invoked with -L and -R options to specify
#   the correct local and remote directories.
# * The software is assumed to be installed in the remote directory with
#   the correct permissions if symbolic links (the default) are used.
# * If invoked with no filelist arguments, it installs all the products
#   installed in the remote directory.
# * If invoked using symbolic links and the remote directory is specified
#   with a relative path name (instead of an absolute path name), then the
#   links are created correctly even in sub-directories (which takes more
#   fiddling than you'd believe).  Note that the relative mode works with
#   the remote directory in any location relative to the current directory,
#   so that both "ixcreate -R ../some/where" AND "ixcreate -R some/where"
#   will be OK.

arg0=`basename $0 .sh`
usage="Usage: $arg0 [-L localdir] [-R remotedir] [-F filelist] [-c|-l] [-dfgnopsv]"

PATH=$PATH:/etc		# Pick up /etc/chown on SunOS 4.1.3
export PATH

: ${MKDIR:="mkdir -p"}
REMOTE=${REMOTE:-${INFORMIXENG:-${INFORMIXDIR:-/usr/informix}}}
LOCAL=${LOCAL:-${SQLDIST:-`pwd`}}
LINK=""
mode=""
force=no
filelist=""
silent=no
removedemo="-e /demo/d"
verbose=no
execute=yes
chown=chown
chgrp=chgrp
chmod=chmod

error(){
	echo "$*" >&2
	exit 1
}

usage(){
	error "$usage"
}

set -- `getopt cdfglnopsvF:L:R: ${@:+"$@"}`

while [ $# -gt 0 ]
do
	case "$1" in
	--) shift; break;;
	-c) [ -n "$mode" ] && usage; mode="Copy";;
	-d) removedemo=;;
	-f) force=yes;;
	-g) chgrp=":";;
	-l) [ -n "$mode" ] && usage; mode="SymLink";;
	-n) execute=no;;
	-o) chown=":";;
	-p) chmod=":";;
	-s) silent=yes; verbose=no;;
	-v) verbose=yes; silent=no;;
	-L) LOCAL=$2; shift;;
	-R) REMOTE=$2; shift;;
	-F) filelist="$filelist $2"; shift;;
	*)  usage;;
	esac
	shift
done

if [ $# -gt 0 ]
then usage
fi

# On Solaris, in both Bourne and Korn shell, the -d operator will follow
# any symlinks and check the real file at the far end.  This also applies
# to almost all the other test operators that check the file type, except
# for the test operators -h or -L which explicitly test for symlinks.
if [ -d $LOCAL ]
then : OK
elif $MKDIR $LOCAL
then : OK
else error "$arg0: unable to create local 'directory' $LOCAL"
fi

if [ ! -d $REMOTE ]
then error "$arg0: remote 'directory' $REMOTE isn't a directory"
fi

if [ -z "$mode" ]
then mode="SymLink"
fi

if [ -z "$filelist" ]
then filelist=`cd $REMOTE/etc; ls *files`
fi

if [ "$mode" = "SymLink" ]
then LINK="ln -s"
	case "$REMOTE" in
	/*)	: OK;;
	*)  #case "$LOCAL" in
		#.)	mode="RelLink";;
		#*)	error "In relative link mode, the local directory must be '.'";;
		#esac;;
		mode="RelLink";;
	esac
elif [ "$mode" = "Copy" ]
then LINK="cp"
else error "Internal error -- unknown mode '$mode'"
fi

files=""
for file in $filelist
do
	case $file in
	/*) nfile=$file;;
	*)  nfile=$REMOTE/etc/$file;;
	esac
	if [ -r $nfile ]
	then files="$files $nfile"
	else error "$arg0: cannot locate $nfile"
	fi
done

if [ $silent = no ]
then
	echo "Using '$LINK' to install files"
	echo "Old INFORMIXDIR is: $REMOTE"
	echo "New INFORMIXDIR is: $LOCAL"
	sed -n '/^PRODUCT/s/PRODUCT[ 	]*//p' $files
fi

logcommand(){
	if [ $verbose = yes ]
	then echo "	$1	$2"
	fi
	if [ $execute = yes ]
	then shift 2; $*
	fi
}

# setperms owner group perms file...
# NB: C-ISAM lists owner and group as '-'.
setperms(){
	owner=$1
	group=$2
	perms=$3
	shift 3
	$chmod $perms $* &&
	[ "x$group" != "x-" ] && $chgrp $group $* &&
	[ "x$owner" != "x-" ] && $chown $owner $*
}

# Set TEST_SYMLINK_OPTION in the environment if '-h' is not the correct option
H=${TEST_SYMLINK_OPTION:-'-h'}

sed -e 's/#.*//' -e '/^[    ]*$/d' -e '/^PRODUCT/d' -e '/^NAME/d' \
	-e 's/[ 	][ 	]*/ /g' $removedemo $files |
sort -u |

{
links=""
while read file owner group perms link linkfile junk
do
	case $file in
	/*)	# Absolute file names -- typically in /usr/lib.  Ugh!
		local=$file
		remote=$file;;
	*)	# Relative file names -- normal and non-controversial.
		local=$LOCAL/$file
		remote=$REMOTE/$file;;
	esac
    if [ -d $remote ]
    then
		# Install a directory
		if [ ! -d $local ]
		then
			rm -f $local
			logcommand Mkdir $file ${MKDIR} $local &&
			if [ $execute = yes ]
			then setperms $owner $group $perms $local
			fi
		fi
    else
		# Install a file
		if [ $force = yes ]
		then rm -f $local
		fi

		setperm=no
		if [ ! -f $local ]
		then
			# Remove local file if it's a symlink pointing nowhere
			if [ $H $local ]
			then rm -f $local
			fi
			# $link can be plain "-"
			if [ "x$link" = xLINK ]
			then
				logcommand Link "$linkfile to $file" : OK
				case $linkfile in
				/*) links="${links}ln $linkfile $local;";;
				*)  links="${links}ln $LOCAL/$linkfile $local;";;
				esac
			elif [ "x$link" = xREMOVE ]
			then logcommand Remove $file rm -f $local
			elif [ "x$link" = xELINK ]
			then
				: Ignore ELINK
				# ELINK links an existing file $linkfile to the new name
				# specified as $file.  Used in onlinefiles to rename
				# tbconfig to onconfig.
			else
				# "x$link" in {"", "-", "BRAND", "REPLACE", "RENAME"}
				# REPLACE will back up current version of $file and then
				# install new one.  RENAME will copy $file in and then
				# rename it to $linkfile.  In all cases, copy file to
				# distribution.
				if [ "$mode" = "RelLink" ]
				then 
					# Convert the path portion of the local file name into
					# a sequence of "../" units.  Sed script:
					# 1. strips leading "./";
					# 2. prints current directory "." and quit;
					# 3. converts plain directory name to '..';
					# 4. converts leading "xyz/" to "../";
					# 5. converts trailing "/xyz" to "/..".
					relpath=`dirname $local |
							 sed -e 's%^\./%%' \
								 -e '/^\.$/q' \
								 -e 's%^[^/][^/]*$%..%' \
								 -e 's%[^/]*/%../%g' \
								 -e 's%/[^/]*$%/..%'`
					remote=$relpath/$remote
				fi
				logcommand $mode $file $LINK $remote $local &&
				setperm=yes
			fi
		fi

		if [ "$LINK" = cp -a $setperm = yes ]
		then setperms $owner $group $perms $local
		fi
	fi
done

if [ -n "$links" ]
then
	if [ $execute = yes ]
	then eval $links
	fi
fi
}
