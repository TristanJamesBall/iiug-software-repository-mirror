#!/bin/sh
################################################################################
#
# chkinstall.sh
# =============
#
# Author:	mailto:markus.holzbauer@mch.siemens.de
#
# - check informix installation (owner, group, exist, links)
# - Must be started as "root".
#
# usage:
# ------
#	chkinstall.sh [ -f | -l ]
# 		-f	fixes installation errors:
#				owner, group, permissions and not existing
#				or wrong (symbolic) links.
# 		-l	only list installed product files.
#
################################################################################

if [ "X$DEBUG" = "X1" ]
then
	set -x
fi

if [ "X$1" = "X-f" ]
then
	FIX_IT=1
else
	FIX_IT=0
fi

if [ "X$1" = "X-l" ]
then
	LIST_IT=1
else
	LIST_IT=0
fi

echo
echo
echo "Check Installation Script"
echo
echo "This check installation procedure must be run by root (super-user)."
echo "It will check all files of a selected package in this directory."
echo

echo "chkinstall" > __chkinstall__
chown root __chkinstall__ 2> /dev/null
RET=`echo $?`

if [ "$RET" -ne "0" ]
then
	echo
	echo "Please rerun this check procedure as super-user."
	rm __chkinstall__
	exit 1
fi

chmod 4755 __chkinstall__ 2> /dev/null
RET=`echo $?`

if [ "$RET" -ne "0" ]
then
	echo
	echo "Please rerun this check procedure as super-user."
	rm __chkinstall__
	exit 1
fi

rm __chkinstall__

echo
echo "Press RETURN to continue,"
echo "or the interrupt key (usually CTRL-C or DEL) to abort."
echo

read I

#
# Check INFORMIXDIR is set, and we're in it
#

if [ "X$INFORMIXDIR" = "X" ]
then
	echo "INFORMIXDIR is not set."
	exit 1
fi

if [ "$INFORMIXDIR" != `pwd` ]
then
	echo "INFORMIXDIR and working directory do not match."
	echo "INFORMIXDIR is set to        $INFORMIXDIR"
	echo "Current working directory is `pwd`"
	exit 1
fi

#
# Get product names
#
grep "^PRODUCT" etc/*files > __products__
N=1

echo
echo "Please choose which package you wish to CHECK."
echo

while read keywd PRODUCT
do
	echo "($N) - $PRODUCT"
	N=`expr $N + 1`
done < __products__
RET=`echo $?`

#
# Since above while loop is executed in subshell, need to exit script if
# there were any errors.
#
if [ "$RET" -ne "0" ]
then 
	rm __products__
	exit 1
fi

echo
read P

NR_PRODUCTS=`ls -1 etc/*files|awk 'END{print NR}'`
FILELIST=`ls etc/*files|awk '{if(NR=='$P'){print}}'`
PRODUCT=`grep "^PRODUCT" $FILELIST|awk '{print substr($0,9)}'`

#
# Quit if selection is wrong
#
if [ "$P" -lt "1" -o "$P" -gt "$NR_PRODUCTS" ]
then
	echo
	echo "No packages choosed. Check installation complete."
	exit 0
fi

#
# last chance to stop...
#
echo
echo "Check installation of '$PRODUCT' ..."
echo
echo
echo "Press RETURN to continue,"
echo "or the interrupt key (usually CTRL-C or DEL) to abort."
echo

read I

#
# Reset the counters
#
NR_FOUND_ERR=0
rm -f __nr_found_err__

if [ "$FIX_IT" -eq "1" ]
then
	NR_FIXED_ERR=0
	rm -f __nr_fixed_err__
fi

#
# check the files
#
while read NAM OWN GRP MOD FLG FLG2
do
	case $NAM in
		\#* | "" | " "* | "     "* | DISK* )
			continue
			;;
		NAME* )
			continue
			;;
		PRODUCT* )
			continue
			;;
	esac

	if [ "$LIST_IT" -eq "1" ]
	then
		if [ "X$FLG" != "X" ]
		then
			case $FLG in
				REMOVE )
					continue
					;;
				RENAME )
					NAM="$FLG2"
					;;
			esac
		fi

		if [ ! -d "$NAM" ]
		then
			ls -l $NAM
		fi

		case $FLG in
			SHARELIB | LINK | ELINK )
				ls -l $FLG2
				;;
		esac

		continue
	fi

	if [ ! -f "$NAM" -a ! -d "$NAM" -a ! -h "$NAM" ]
	then
		if [ "X$FLG" = "XREMOVE" ]
		then
			continue
		fi

		if [ "X$FLG" = "XRENAME" -a -f "$FLG2" ]
		then
			NAM="$FLG2"
		else
			echo "ERROR: file/directory '$NAM' doesn't exist !"
			NR_FOUND_ERR=`expr $NR_FOUND_ERR + 1`
			echo "$NR_FOUND_ERR" > __nr_found_err__
			continue
		fi
	fi

	if [ ! -f "$NAM" -a "X$FLG" = "XLINK" -a -f "$FLG2" ]
	then
		echo "ERROR: link '$NAM' doesn't exist !"
		NR_FOUND_ERR=`expr $NR_FOUND_ERR + 1`
		echo "$NR_FOUND_ERR" > __nr_found_err__

		if [ "$FIX_IT" -eq "1" ]
		then
			ln $FLG2 $NAM
			echo "       .....fixed."
			NR_FIXED_ERR=`expr $NR_FIXED_ERR + 1`
			echo "$NR_FIXED_ERR" > __nr_fixed_err__
		fi
	fi

	if [ ! -f "$NAM" -a "X$FLG" = "XELINK" -a -f "$FLG2" ]
	then
		echo "ERROR: link '$NAM' doesn't exist !"
		NR_FOUND_ERR=`expr $NR_FOUND_ERR + 1`
		echo "$NR_FOUND_ERR" > __nr_found_err__

		if [ "$FIX_IT" -eq "1" ]
		then
			ln $FLG2 $NAM
			echo "       .....fixed."
			NR_FIXED_ERR=`expr $NR_FIXED_ERR + 1`
			echo "$NR_FIXED_ERR" > __nr_fixed_err__
		fi
	fi

	if [ -f "$NAM" -a "X$FLG" = "XSHARELIB" -a ! -f "$FLG2" ]
	then
		echo "ERROR: link to shared library '$NAM' doesn't exist !"
		NR_FOUND_ERR=`expr $NR_FOUND_ERR + 1`
		echo "$NR_FOUND_ERR" > __nr_found_err__

		if [ -h "$FLG2" ]
		then
			REAL_NAM=`ls -l $FLG2|awk '{print $NF}'`

			if [ "$REAL_NAM" != "$NAM" ]
			then
				echo "ERROR: wrong shared library link:"
				echo "       '$FLG2' points to '$REAL_NAM' !"
				NR_FOUND_ERR=`expr $NR_FOUND_ERR + 1`
				echo "$NR_FOUND_ERR" > __nr_found_err__
			fi
		fi

		if [ "$FIX_IT" -eq "1" ]
		then
			#
			# See if machine supports symbolic links
			#
			echo symlink > _linkfile
			ln -s _linkfile __linkfile

			if [ "$?" -eq "0" ]
			then
				SHCMD="ln -s"
			else
				SHCMD="cp"
			fi

			rm -f _linkfile __linkfile

			if [ -h "$FLG2" -a "$REAL_NAM" != "$NAM" ]
			then
				NR_FIXED_ERR=`expr $NR_FIXED_ERR + 1`
				echo "$NR_FIXED_ERR" > __nr_fixed_err__
			fi

			rm -f $FLG2
			$SHCMD $INFORMIXDIR/$NAM $FLG2

			echo "       .....fixed."
			NR_FIXED_ERR=`expr $NR_FIXED_ERR + 1`
			echo "$NR_FIXED_ERR" > __nr_fixed_err__
		fi
	fi

	FTYPE=""
	LS="ls -l"

	if [ -f "$NAM" ]
	then
		FTYPE="file"
	fi

	if [ -d "$NAM" ]
	then
		FTYPE="dir "
		LS="ls -ld"
	fi

	if [ -h "$NAM" ]
	then
		FTYPE="link"
	fi

	if [ -f "$NAM" -o -d "$NAM" ]
	then
		REAL_OWN=`$LS $NAM|awk '{print $3}'`
		REAL_GRP=`$LS $NAM|awk '{print $4}'`
		REAL_MOD=""
		MOD=`echo $MOD|awk '{if((length($1) == 4) && (substr($1,1,1) == 0)){print substr($1,2,3)}else{print $1}}'`
		MODE=`$LS $NAM|awk '{print substr($1,2,9)}'`

		case $MODE in
			"r--r-----") REAL_MOD=440 ;;
			"r--r--r--") REAL_MOD=444 ;;
			"r-xr--r--") REAL_MOD=544 ;;
			"r-xr-xr-x") REAL_MOD=555 ;;
			"rw-r--r--") REAL_MOD=644 ;;
			"rw-rw----") REAL_MOD=660 ;;
			"rw-rw-r--") REAL_MOD=664 ;;
			"rw-rw-rw-") REAL_MOD=666 ;;
			"rwxr--r--") REAL_MOD=744 ;;
			"rwxr-xr--") REAL_MOD=754 ;;
			"rwxr-xr-x") REAL_MOD=755 ;;
			"rwxrwx---") REAL_MOD=770 ;;
			"rwxrwxr-x") REAL_MOD=775 ;;
			"rwxrwxrwx") REAL_MOD=777 ;;
			"rwxr-sr--") REAL_MOD=2754 ;;
			"rwxr-sr-x") REAL_MOD=2755 ;;
			"rwxrwsr-x") REAL_MOD=2775 ;;
			"rwsr-xr-x") REAL_MOD=4755 ;;
			"rws--s--x") REAL_MOD=6711 ;;
			"rwsr-sr--") REAL_MOD=6754 ;;
			"rwsr-sr-x") REAL_MOD=6755 ;;
		esac
	fi

	if [ "$REAL_OWN" != "$OWN" ]
	then
		if [ "$OWN" != "AAO_O" -a "$OWN" != "DSO_O" ]
		then
			echo "ERROR: "$FTYPE" '$NAM' has wrong owner:"
			echo "       should be '"$OWN"' not '"$REAL_OWN"' !"
			NR_FOUND_ERR=`expr $NR_FOUND_ERR + 1`
			echo "$NR_FOUND_ERR" > __nr_found_err__

			if [ "$FIX_IT" -eq "1" ]
			then
				chown $OWN $NAM
				echo "       .....fixed."
				NR_FIXED_ERR=`expr $NR_FIXED_ERR + 1`
				echo "$NR_FIXED_ERR" > __nr_fixed_err__
			fi
		fi
	fi

	if [ "$REAL_GRP" != "$GRP" ]
	then
		if [ "$GRP" != "AAO_G" -a "$GRP" != "DSO_G" ]
		then
			echo "ERROR: "$FTYPE" '$NAM' has wrong group:"
			echo "       should be '"$GRP"' not '"$REAL_GRP"' !"
			NR_FOUND_ERR=`expr $NR_FOUND_ERR + 1`
			echo "$NR_FOUND_ERR" > __nr_found_err__

			if [ "$FIX_IT" -eq "1" ]
			then
				chgrp $GRP $NAM
				echo "       .....fixed."
				NR_FIXED_ERR=`expr $NR_FIXED_ERR + 1`
				echo "$NR_FIXED_ERR" > __nr_fixed_err__
			fi
		fi
	fi

	if [ "$REAL_MOD" != "$MOD" ]
	then
		echo "ERROR: "$FTYPE" '$NAM' has wrong access rights:"
		echo "       should be '"$MOD"' not '"$REAL_MOD"' !"
		NR_FOUND_ERR=`expr $NR_FOUND_ERR + 1`
		echo "$NR_FOUND_ERR" > __nr_found_err__

		if [ "$FIX_IT" -eq "1" ]
		then
			chmod $MOD $NAM
			echo "       .....fixed."
			NR_FIXED_ERR=`expr $NR_FIXED_ERR + 1`
			echo "$NR_FIXED_ERR" > __nr_fixed_err__
		fi
	fi

done < $FILELIST
RET=`echo $?`

rm __products__

#
# Since above while loop is executed in subshell, need to exit script if
# there were any errors.
#
if [ "$RET" -ne "0" ]
then 
	exit 1
fi

if [ "$LIST_IT" -eq "0" ]
then
	#
	# how many errors found ?
	#
	NR_FOUND_ERR=`cat __nr_found_err__|awk '{print $1}'`
	rm __nr_found_err__

	echo
	echo
	echo "Nr. of errors found:   $NR_FOUND_ERR"

	#
	# how many errors fixed ?
	#
	if [ "$FIX_IT" -eq "1" ]
	then
		NR_FIXED_ERR=`cat __nr_fixed_err__|awk '{print $1}'`
		rm __nr_fixed_err__
		echo "Nr. of errors fixed:   $NR_FIXED_ERR"
	fi
fi

echo
echo "Check installation of '$PRODUCT' complete."
exit 0
