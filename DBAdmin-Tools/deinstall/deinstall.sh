#!/bin/sh
################################################################################
#
# deinstall.sh
# ============
#
# Author:	mailto:markus.holzbauer@mch.siemens.de
#		(C) 2000
#
# - Deinstall informix products.
# - Must be started as "root".
# - Tested on LINUX, SGI IRIX and SUN SOLARIS (not Reliant UNIX: use pkgrm)
#
# Notes:
# ------
# - User changed configuration-files (e.g.: "$INFORMIXDIR/etc/sqlhosts" )
#   will be removed without warnings.
# - The script DO NOT remove $INFORMIXDIR and DO NOT remove
#   "informix" in "/etc/passwd", "/etc/shadow" and "/etc/group"
#
################################################################################

if [ "X$DEBUG" = "X1" ]
then
	set -x
fi

echo
echo
echo "Deinstallation Script"
echo
echo "This deinstallation procedure must be run by root (super-user)."
echo "It will remove all files of a selected package in this directory."
echo

echo "deinstall" > __deinstall__
chown root __deinstall__ 2> /dev/null

if [ "$?" -ne "0" ]
then
	echo
	echo "Please rerun this installation procedure as super-user."
	rm __deinstall__
	exit 1
fi

chmod 4755 __deinstall__ 2> /dev/null

if [ "$?" -ne "0" ]
then
	echo
	echo "Please rerun this installation procedure as super-user."
	rm __deinstall__
	exit 1
fi

rm __deinstall__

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
echo "Please choose which package you wish to DEINSTALL."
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
FILELIST=`ls etc/*files|awk '{if(NR=='"$P"'){print}}'`
PRODUCT=`grep "^PRODUCT" $FILELIST|awk '{print substr($0,9)}'`

#
# Quit if selection is wrong
#
if [ "$P" -lt "1" -o "$P" -gt "$NR_PRODUCTS" ]
then
	echo
	echo "No packages choosed. Deinstallation complete."
	exit 0
fi

#
# last chance to stop...
#
echo
echo "Deinstalling '$PRODUCT' ..."
echo
echo
echo "Press RETURN to continue,"
echo "or the interrupt key (usually CTRL-C or DEL) to abort."
echo

read I
#
# save the 'etc/...files' filelist
#

FLIST=`echo "$FILELIST"|awk 'BEGIN{FS="/"}{print $2}'`
cp $FILELIST __"$FLIST"__
rm $FILELIST
FILELIST=`find etc -type f -name "*files" -print`

#
# delete the files (and links)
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

	if [ -f "$NAM" ]
	then
		if [ "$NR_PRODUCTS" -gt "1" -a -n "$FILELIST" ]
		then
			NR_FILES=`grep "^$NAM" $FILELIST|awk 'END{print NR}'`

			if [ "$NR_FILES" -eq "0" ]
			then
				rm $NAM

				case $FLG in
					SHARELIB | LINK | ELINK )
						if [ -f "$FLG2" -o -h "$FLG2" ]
						then
							rm $FLG2
						fi
						;;
				esac
			fi
		else
			rm $NAM

			case $FLG in
				SHARELIB | LINK | ELINK )
					if [ -f "$FLG2" -o -h "$FLG2" ]
					then
						rm $FLG2
					fi
					;;
			esac
		fi
	fi

	if [ -d "$NAM" -a "$NAM" != "." ]
	then
		echo "$NAM" >> __directories__
	fi

	if [ -h "$NAM" ]
	then
		if [ "$NR_PRODUCTS" -gt "1" -a -n "$FILELIST" ]
		then
			NR_FILES=`grep "^$NAM" $FILELIST|awk 'END{print NR}'`

			if [ "$NR_FILES" -eq "0" ]
			then
				rm $NAM

				case $FLG in
					SHARELIB | LINK | ELINK )
						if [ -f "$FLG2" -o -h "$FLG2" ]
						then
							rm $FLG2
						fi
						;;
				esac
			fi
		else
			rm $NAM

			case $FLG in
				SHARELIB | LINK | ELINK )
					if [ -f "$FLG2" -o -h "$FLG2" ]
					then
						rm $FLG2
					fi
					;;
			esac
		fi
	fi
done < __"$FLIST"__
RET=`echo $?`

rm __"$FLIST"__

#
# Since above while loop is executed in subshell, need to exit script if
# there were any errors.
#
if [ "$RET" -ne "0" ]
then 
	rm __products__
	exit 1
fi

#
# sort the directory list
#
cat __directories__|sort -r > __dirs__
rm __directories__

#
# remove product name and serial number in etc/.snfile and remove it
# if the file is empty
#
if [ -f "etc/.snfile" ]
then
	if [ -s "etc/.snfile" ]
	then
		cat etc/.snfile|awk '!/^'"$PRODUCT"'/{print}' > __snfile__

		if [ ! -s "__snfile__" ]
		then
			rm etc/.snfile
		else
			cp __snfile__ etc/.snfile
		fi

		rm __snfile__
	fi
fi

#
# remove the directories (if we can)
#
while read NAM
do
	if [ -d "$NAM" ]
	then
		RET=0
		echo "Removing directory $NAM"

		if [ "$NR_PRODUCTS" -gt "1" -a -n "$FILELIST" ]
		then
			NR_DIRS=`grep "^$NAM" $FILELIST|awk 'END{print NR}'`

			if [ "$NR_DIRS" -eq "0" ]
			then
				rmdir $NAM 2>/dev/null
				RET=`echo $?`
			fi
		else
			rm $NAM 2>/dev/null
			RET=`echo $?`
		fi

		if [ "$RET" -ne "0" ]
		then
			echo "Cannot remove '$NAM' - directory not empty."
		fi
	fi
done < __dirs__
RET=`echo $?`

rm __dirs__
rm __products__

#
# Since above while loop is executed in subshell, need to exit script if
# there were any errors.
#
if [ "$RET" -ne "0" ]
then 
	exit 1
fi

echo
echo "Deinstallation of '$PRODUCT' complete."
exit 0
