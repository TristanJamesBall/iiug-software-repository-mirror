dnl aclocal.m4 generated automatically by aclocal 1.4

dnl Copyright (C) 1994, 1995-8, 1999 Free Software Foundation, Inc.
dnl This file is free software; the Free Software Foundation
dnl gives unlimited permission to copy and/or distribute it,
dnl with or without modifications, as long as this notice is preserved.

dnl This program is distributed in the hope that it will be useful,
dnl but WITHOUT ANY WARRANTY, to the extent permitted by law; without
dnl even the implied warranty of MERCHANTABILITY or FITNESS FOR A
dnl PARTICULAR PURPOSE.

#
# Check to make sure that the build environment is sane.
#

AC_DEFUN(AM_SANITY_CHECK,
[AC_MSG_CHECKING([whether build environment is sane])
# Just in case
sleep 1
echo timestamp > conftestfile
# Do `set' in a subshell so we don't clobber the current shell's
# arguments.  Must try -L first in case configure is actually a
# symlink; some systems play weird games with the mod time of symlinks
# (eg FreeBSD returns the mod time of the symlink's containing
# directory).
if (
   set X `ls -Lt $srcdir/configure conftestfile 2> /dev/null`
   if test "[$]*" = "X"; then
      # -L didn't work.
      set X `ls -t $srcdir/configure conftestfile`
   fi
   if test "[$]*" != "X $srcdir/configure conftestfile" \
      && test "[$]*" != "X conftestfile $srcdir/configure"; then

      # If neither matched, then we have a broken ls.  This can happen
      # if, for instance, CONFIG_SHELL is bash and it inherits a
      # broken ls alias from the environment.  This has actually
      # happened.  Such a system could not be considered "sane".
      AC_MSG_ERROR([ls -t appears to fail.  Make sure there is not a broken
alias in your environment])
   fi

   test "[$]2" = conftestfile
   )
then
   # Ok.
   :
else
   AC_MSG_ERROR([newly created file is older than distributed files!
Check your system clock])
fi
rm -f conftest*
AC_MSG_RESULT(yes)])

dnl @(#)$Id: acdevstd.m4,v 1.2 1999/09/13 05:10:57 jleffler Exp $
dnl
dnl Autoconf macro for determining /dev/stdin, /dev/stdout, /dev/stderr

dnl Determine whether /dev/stdin, /dev/stdout and /dev/stderr exist
dnl Assumes they will be character devices if they do exist
AC_DEFUN(AC_DEV_STDIN,
[
AC_MSG_CHECKING([for /dev/stdin, /dev/stdout, /dev/stderr])
AC_CACHE_VAL(ac_cv_dev_stdin,
[ 
ac_cv_dev_stdin=yes
for dev in /dev/stdin /dev/stdout /dev/stderr
do
	if test -c $dev
	then : OK
	else ac_cv_dev_stdin=no
	fi
done
])

if test $ac_cv_dev_stdin = yes
then
	AC_MSG_RESULT(yes)
	AC_DEFINE(HAVE_DEV_STDIN)
else
	AC_MSG_RESULT(no)
fi
])

dnl @(#)$Id: acinformix.m4,v 1.8 1999/11/16 07:12:02 jleffler Exp $
dnl
dnl Autoconf macros for supporting Informix ESQL/C

dnl Determine correct value for INFORMIXDIR
AC_DEFUN(IX_ENV_INFORMIXDIR,
[
AC_MSG_CHECKING(for INFORMIXDIR)
ixd_specified=false
AC_ARG_WITH(informixdir,
[   --with-informixdir=dir	Where to find your Informix installation.],
[	INFORMIXDIR=${withval}
	ixd_specified=true
])

if test $ixd_specified = false
then
	INFORMIXDIXDIR=$INFORMIXDIR
	if test x$INFORMIXDIR = x
	then INFORMIXDIR=/usr/informix
	fi
fi

if test -d $INFORMIXDIR
then AC_MSG_RESULT($INFORMIXDIR)
else AC_MSG_ERROR(Unable to determine valid value for INFORMIXDIR)
fi

AC_SUBST(INFORMIXDIR)
])

dnl Determine ESQL/C compiler and version number, and whether there
dnl is support for CONNECT and IUS data types.
dnl Set ESQLC_COMMAND, ESQLC_VERSION, ESQLC_VERTEXT
AC_DEFUN(IX_PROG_ESQLC,
[
AC_REQUIRE([IX_ENV_INFORMIXDIR])

AC_MSG_CHECKING(for ESQL/C compiler and version)

ESQLC_COMMAND=""
for esqlc in esql $INFORMIXDIR/bin/esql
do
	dnl Sample output from 'esql -V'
	dnl INFORMIX-ESQL Version 7.24.UC5  
	dnl Software Serial Number ACN#A287337
	dnl Using 'sed 1q' instead of 'sed -n 1p' generates error messages.
	dnl Note that you cannot easily use [0-9] notation in the sed scripts.
	if esql_output=`exec $esqlc -V 2>/dev/null `
	then
		esql_output=`$esqlc -V 2>/dev/null | sed -n 1p`
		esqlv=`echo "$esql_output" |
			   sed -e 's/^INFORMIX-.* Version *//' \
				   -e 's/\\.//' -e 's/\\..*//' `
		if test x$esqlv = x
		then 
			AC_MSG_ERROR(Version information from $esqlc not parsable)
		else
			ESQLC_COMMAND_VALID=TRUE
			AC_MSG_RESULT($esqlc (version $esqlv))
			ESQLC_COMMAND=$esqlc
			ESQLC_VERSION=$esqlv
			ESQLC_VERTEXT="$esql_output"
			break
		fi
	fi
done

if test x$ESQLC_COMMAND = x
then AC_MSG_ERROR(Could not find a valid ESQL/C compiler)
fi

AC_SUBST(ESQLC_COMMAND)
AC_SUBST(ESQLC_VERSION)
AC_SUBST(ESQLC_VERTEXT)

AC_MSG_CHECKING(ESQL/C Features)
esqltest=esql-$$.h
rm -f $esqltest
{
echo "/* ESQL/C Features determined by configure script */"
if test $ESQLC_VERSION -ge 400 && test $ESQLC_VERSION -lt 600
then echo '$undef  ESQLC_CONNECT;'
else echo '$define ESQLC_CONNECT;'
fi
if test $ESQLC_VERSION -ge 400 && test $ESQLC_VERSION -lt 700
then echo '$undef  ESQLC_CONNECT_DORMANT;'
else echo '$define ESQLC_CONNECT_DORMANT;'
fi
if test $ESQLC_VERSION -ge 900
then echo '$define ESQLC_IUSTYPES;'
else echo '$undef  ESQLC_IUSTYPES;'
fi
} > $esqltest
if cmp -s esqlinfo.h $esqltest 2>/dev/null
then
	AC_MSG_RESULT(esqlinfo.h unchanged)
	rm -f $esqltest
else
	rm -f esqlinfo.h
	mv $esqltest esqlinfo.h
	AC_MSG_RESULT(esqlinfo.h written)
fi
])

dnl Determine ESQL/C header directory and set ESQLC_INCLDIR
AC_DEFUN(IX_PATH_ESQLINCL,
[
AC_REQUIRE([IX_ENV_INFORMIXDIR])

AC_MSG_CHECKING(for ESQL/C header directory)
ESQLC_INCLDIR=
for esqli in $INFORMIXDIR/incl/esql $INFORMIXDIR/incl/tools $INFORMIXDIR/incl
do
	if test -d $esqli
	then ESQLC_INCLDIR=$esqli
		break;
	fi
done
if test x$ESQLC_INCLDIR = x
then AC_MSG_ERROR(Could not find a ESQL/C header directory)
else AC_MSG_RESULT($ESQLC_INCLDIR)
fi

AC_SUBST(ESQLC_INCLDIR)
])

dnl Determine presence or absence of ESQL/C varchar.h header
AC_DEFUN(IX_HEADER_VARCHAR,
[
AC_REQUIRE([IX_PATH_ESQLINCL])

AC_MSG_CHECKING(for ESQL/C varchar.h header)
if test -f $ESQLC_INCLDIR/varchar.h
then
	AC_DEFINE(HAVE_VARCHAR_H)
	AC_MSG_RESULT(yes)
else
	if test -f Missing/varchar.h
	then
		if cmp -s varchar.h Missing/varchar.h 2>/dev/null
		then : OK
			AC_MSG_RESULT(no - using version previously copied from Missing directory)
		else
			rm -f varchar.h
			cp Missing/varchar.h .
			AC_MSG_RESULT(no - copying version from Missing directory)
		fi
	else
		AC_MSG_RESULT(no - creating minimal varchar.h)
		cat - <<! | sed 's/^[ 	][ 	]*//' > varchar.h
		#ifndef VARCHAR_H
		#define VARCHAR_H
		#define MAXVCLEN        (255)
		#define VCLENGTH(len)   (VCMAX(len) + 1)
		#define VCMIN(size)     (((size) >> 8) & 0xFF)
		#define VCMAX(size)     ((size) & 0xFF)
		#define VCSIZ(max, min) ((((min) & 0xFF) << 8) | ((max) & 0xFF))
		#endif VARCHAR_H
!
	fi
	AC_DEFINE(HAVE_VARCHAR_H)
fi
])

dnl Sort out whether config.h needs to undo the damage caused
dnl by sqlhdr.h and sqliapi.h, which can both do #define inappropriately
AC_DEFUN(IX_C_CONST,
[
AC_C_CONST
if test "$ac_cv_c_const" = yes
then AC_DEFINE(HAVE_WORKING_CONST)
fi
AC_SUBST(HAVE_WORKING_CONST)
])

dnl determine whether we need to worry about AIX and the loc_t from
dnl /usr/include/sys/localdef31.h; the body of the file is protected
dnl by _H_LOCALEDEF, but the damage is done before config.h is read,
dnl so the define has to be on the command line.
AC_DEFUN(IX_DEFINE_AIXLOCT,
[
AC_CANONICAL_SYSTEM
AC_MSG_CHECKING(for loc_t problems on AIX)

case "$host_os" in
aix*)
	AC_MSG_RESULT([yes; use -D_H_LOCALEDEF workaround])
	ESQLC_AIXLOCT=-D_H_LOCALEDEF;;
*)
	AC_MSG_RESULT([no, thank goodness!])
	ESQLC_AIXLOCT="";;
esac
AC_SUBST(ESQLC_AIXLOCT)
])

dnl
dnl Autoconf macros for supporting dbweb

dnl Determine correct value for INFORMIXSERVER
AC_DEFUN(IX_ENV_INFORMIXSERVER,
[
usr_input=
INFORMIXSERVER=$INFORMIXSERVER
echo
echo
echo
echo
echo
echo "NOW STARTING DBWEB SPECIFIC CHECKS AND CONFIGURATION"
echo
echo
echo
echo
if test x"$INFORMIXSERVER" = x
then
	echo "Please enter in the INFORMIXSERVER - No Default";
else
	echo "Please enter in the INFORMIXSERVER [[$INFORMIXSERVER]]"
fi
read usr_input
if test x"$usr_input" != x; then
	echo "Setting INFORMIXSERVER to $usr_input"
	INFORMIXSERVER=$usr_input
else
	echo "Setting INFORMIXSERVER to $INFORMIXSERVER"
	INFORMIXSERVER=$INFORMIXSERVER
fi

AC_SUBST(INFORMIXSERVER)
])

dnl
dnl AC_DBW_INDENT, the default tab subsitution in the html output
dnl
AC_DEFUN(AC_DBW_TABSTOP,
[
usr_input=
echo
while :
do
	echo "Enter in the value for the variable DBW_TABSTOP [[4]]"
	read usr_input
	if test x"$usr_input" != x; then
		if test 0 -lt $usr_input -a $usr_input -le 20 ; then
			echo "Setting DBW_TABSTOP to $usr_input"
			DBW_TABSTOP=$usr_input;
			break
		else
			echo "The value of DBW_TABSTOP is not between 1 and 20. Please try again ";
			continue
		fi
	else
		DBW_TABSTOP=4;
		echo "Defaulting DBW_TABSTOP to 4"
		break
	fi
done

AC_DEFINE_UNQUOTED(DBW_TABSTOP, $DBW_TABSTOP)
AC_SUBST(DBW_TABSTOP)

])
dnl


dnl
dnl AC_DBW_NODBA, grant or deny user with DBA permission access
dnl
AC_DEFUN(AC_DBW_NODBA,
[
usr_input=
echo
echo "Are users with DBA access permissions allowed to use DBWeb ? [[y]] "
read usr_input
if test "$usr_input" = "N"  -o "$usr_input" = "n" ; then
	echo "DBA access denied"
	AC_DEFINE(DBW_NODBA)
else
	echo "Allowing DBA access"
fi

])
dnl

dnl
dnl AC_DBW_NOINFORMIX, grant or deny informix access
dnl
AC_DEFUN(AC_DBW_NOINFORMIX,
[
usr_input=
echo
echo "Is the user informix allowed to use DBWeb ? [[y]] "
read usr_input
if test "$usr_input" = "N"  -o "$usr_input" = "n" ; then
	echo "Informix access denied"
	AC_DEFINE(DBW_NOINFORMIX)
else
	echo "Informix access granted"
fi

])
dnl

dnl
dnl AC_DBW_TMP, location for temporary files
dnl
AC_DEFUN(AC_DBW_TMP,
[
usr_input=
echo
while :
do
	echo "DBWeb requires a temporary area for the writing of temporary files"
	echo "Please read the SECURITY file for the recommendations"
	echo "Enter directory - No Default"
	read usr_input
	if test x"$usr_input" != x; then
		if test -d $usr_input ; then
			echo "The following directory will be used for temporary files $usr_input"
			DBW_TMP=$usr_input;
			break
		else
			echo "The directory is not valid. Please try again "
			continue
		fi
	else
		echo "This is  no default directory. Please try again."
		continue
	fi
done

AC_DEFINE_UNQUOTED(DBW_TMP, "${DBW_TMP}")
AC_SUBST(DBW_TMP)

])
dnl

dnl
dnl AC_DBW_ABSHTMLROOT, this the filesystem path to the web files
dnl
AC_DEFUN(AC_DBW_ABSHTMLROOT,
[
usr_input=
echo
while :
do
	echo "What is the filesystem path where dbweb.html should be copied to ? "
	echo "There is no default "
	read usr_input
	if test x"$usr_input" != x; then
		if test -d $usr_input ; then
			echo "Setting dbweb document root directory to $usr_input"
			DBW_ABSHTMLROOT=$usr_input;
			break
		else
			echo "The directory does not exist. Please try again."
			continue
		fi
	else
		echo "No directory specified. Please try again."
		continue
	fi
done

AC_SUBST(DBW_ABSHTMLROOT)

])
dnl

dnl
dnl AC_DBW_HTMLROOT, this the URL path to the files
dnl
AC_DEFUN(AC_DBW_HTMLROOT,
[
usr_input=
echo
echo "What would you like the url path for the HTML files to be ?"
echo "[[/private/dbweb]]"
read usr_input
if test x"$usr_input" != x; then
	echo "The URL will be http://<server>/$usr_input/dbweb.html"
	DBW_HTMLROOT=$usr_input;
else
	DBW_HTMLROOT=/private/dbweb;
	echo "Defaulting to http://<server>/$DBW_HTMLROOT/dbweb.html"
fi

AC_DEFINE_UNQUOTED(DBW_HTMLROOT, "${DBW_HTMLROOT}")
AC_SUBST(DBW_HTMLROOT)

])
dnl



dnl
dnl AC_DBW_ALARM
dnl
AC_DEFUN(AC_DBW_ALARM,
[
usr_input=
echo
while :
do
	echo "DBWebd will timeout after a number of seconds if it doen't receive"
	echo "a valid response. If the value is too small then some commands "
	echo "will fail if the server you are monitoring is busy, too larger "
	echo "a value and then the timeout might become unacceptable. "
	echo "The allowed range is between 2 and 20. [[5]]"
	read usr_input
	if test x"$usr_input" != x; then
		if test 2 -lt $usr_input -a $usr_input -le 20 ; then
			echo "Setting timeout to $usr_input"
			DBW_ALARM=$usr_input;
			break
		else
			echo "The value is out of range. Please try again. "
			continue
		fi
	else
		DBW_ALARM=5;
		echo "Defaulting timeout to $DBW_ALARM"
		break
	fi
done

AC_DEFINE_UNQUOTED(DBW_ALARM, $DBW_ALARM)

])
dnl

dnl
dnl AC_DBW_MAXLINE
dnl
AC_DEFUN(AC_DBW_MAXLINE,
[
usr_input=
echo
echo "For communication between DBWeb and DBWebd a buffer size is required"
echo "This can be viewed as a packet size for the data transfer [[4096]]"
read usr_input
if test x"$usr_input" != x; then
	echo "Setting buffer size to $usr_input"
	DBW_MAXLINE=$usr_input;
else
	DBW_MAXLINE=4096;
	echo "Defaulting buffersize to $DBW_MAXLINE"
fi

AC_DEFINE_UNQUOTED(DBW_MAXLINE, $DBW_MAXLINE)

])
dnl

dnl
dnl AC_DBW_TABWIDTH
dnl
AC_DEFUN(AC_DBW_TABWIDTH,
[
usr_input=
echo
echo "The formatting of data within tables can either be computed using "
echo "a fixed width by specifing the number of pixels to be used or by "
echo "relative width whereby a percentage of the screen will ne used. "
echo "Do you want to uses the Percentage [[p]] or the Fixed width [[f]] "
echo "The default method will use Percentage [[p]]"
read usr_input
if test x"$usr_input" != xf; then
	DBW_FORMATING=p;
	echo "Formatting will be computed using a percentage of the screen";
else
	DBW_FORMATING=f;
	echo "Formatting will be computed using Fixed width";
fi

if test x"$DBW_FORMATING" != xf; then
	while true
	do
		echo "Please specify the percentage of the screen that the formatting "
		echo "tables may use. The valid range is 60 - 100  [[90]] "
		read usr_input
		if test x"$usr_input" != x; then
			if test 60 -lt $usr_input -a $usr_input -le 100 ; then
				echo "Formatting using $usr_input percent of the screen ";
				DBW_TABWIDTH=$usr_input;
				AC_DEFINE_UNQUOTED(DBW_TABWIDTH, $DBW_TABWIDTH)
				break
			else
				echo "Value is out of range. Please try again"
				continue
			fi
		else
			echo "Using default value of 90 percent of the screen ";
			DBW_TABWIDTH=90;
			AC_DEFINE_UNQUOTED(DBW_TABWIDTH, $DBW_TABWIDTH)
			break
		fi	
	done
else
	while true
	do
		echo "Please specify the number of pixels that the formatting "
		echo "tables may use. The valid range is 400 - 1200  [[600]] "
		read usr_input
		if test x"$usr_input" != x; then
			if test 400 -lt $usr_input -a $usr_input -le 1200 ; then
				echo "Formatting using $usr_input pixels ";
				DBW_TABWIDTH=$usr_input;
				AC_DEFINE(DBW_TABFIXEDWIDTH)
				AC_DEFINE_UNQUOTED(DBW_TABWIDTH, $DBW_TABWIDTH)
				break
			else
				echo "Value is out of range. Please try again"
				continue
			fi
		else
			echo "Using default value of 600 pixels ";
			DBW_TABWIDTH=600;
			AC_DEFINE(DBW_TABFIXEDWIDTH)
			AC_DEFINE_UNQUOTED(DBW_TABWIDTH, $DBW_TABWIDTH)
			break
		fi	
	done
fi


])
dnl


dnl
dnl AC_DBW_PORT
dnl
AC_DEFUN(AC_DBW_PORT,
[
usr_input=
echo
echo "Which port do you want to use [[6969]] "
read usr_input
if test x"$usr_input" != x; then
	if test $usr_input -le 1024 ; then
		echo "You have chosen to use a priveleged port"
	else
		DBW_PORT=$usr_input;
	fi
else
	DBW_PORT=6969;
	echo "Defaulting to port $DBW_PORT"
fi

AC_DEFINE_UNQUOTED(DBW_PORT, $DBW_PORT)

])
dnl

dnl
dnl AC_DBW_EXPIRY, this is the url path to the cgi-bin directory
dnl
AC_DEFUN(AC_DBW_EXPIRY,
[
usr_input=
echo
echo "For how many seconds are the temporary files valid? [[600]] "
read usr_input
if test x"$usr_input" != x; then
	echo "Temporary files will timeout at $usr_input seconds"
	DBW_EXPIRY=$usr_input
else
	DBW_EXPIRY=600
	echo "Defaulting to $DBW_EXPIRY seconds"
fi

AC_DEFINE_UNQUOTED(DBW_EXPIRY, $DBW_EXPIRY)
AC_SUBST(DBW_EXPIRY)

])
dnl


dnl
dnl AC_DBW_ABSCGIBIN, this is where the dbweb.pl will be copied to
dnl
AC_DEFUN(AC_DBW_ABSCGIBIN,
[
usr_input=
echo
while :
do
	echo "What is the filesystem path to your cgi-bin directory - No Default"
	read usr_input
	if test x"$usr_input" != x; then
		if test -d $usr_input ; then
			echo "Using $usr_input as cgi-bin directory"
			DBW_ABSCGIBIN=$usr_input
			break
		else
			echo "Invalid cgi-bin. Please try again."
			continue
		fi
	else
		echo "No cgi-bin specified. Please try again."
		continue
	fi
done

AC_SUBST(DBW_ABSCGIBIN)

])
dnl

dnl
dnl AC_DBW_CGIBIN, this is the url path to the cgi-bin directory
dnl
AC_DEFUN(AC_DBW_CGIBIN,
[
usr_input=
echo
while :
do
	echo "What is the url path to your cgi-bin - No Default"
	read usr_input
	if test x"$usr_input" != x; then
		echo "Using $usr_input as cgi-bin directory"
		DBW_CGIBIN=$usr_input
		break
	else
		echo "No cgi-bin specified. Please try again."
		continue
	fi
done

AC_DEFINE_UNQUOTED(DBW_CGIBIN, "$DBW_CGIBIN")
AC_SUBST(DBW_CGIBIN)

])
dnl

dnl
dnl AC_DBW_BINPATH, this is where the dbweb.pl will be copied to
dnl
AC_DEFUN(AC_DBW_BINPATH,
[
usr_input=
echo
while :
do
	echo "What is the full path to store your binaries in [[/usr/local/bin]]"
	read usr_input
	if test x"$usr_input" != x; then
		if test -d $usr_input ; then
			DBW_BINPATH=$usr_input
			echo "Using $DBW_BINPATH for the binaries "
			break
		else
			echo "Directory does not exist. Please try again"
			continue
		fi
	else
		DBW_BINPATH=/usr/local/bin
		echo "Using default binary path"
		break
	fi
done

AC_DEFINE_UNQUOTED(DBW_BINPATH, "$DBW_BINPATH")
AC_SUBST(DBW_BINPATH)

])
dnl


dnl
dnl AC_DBW_WEBOWNER, the user who gets to run the webserver
dnl
AC_DEFUN(AC_DBW_WEBOWNER,
[
usr_input=
echo
while :
do
	echo "We need to know the user who will own the binary [[nobody]]"
	read usr_input
	if test x"$usr_input" != x; then
		DBW_WEBOWNER=$usr_input
		echo "Setting the owner of the binaries to $DBW_WEBOWNER"
		break
	else
		echo "Defaulting owner to nobody"
		DBW_WEBOWNER=nobody
		break
	fi
done

AC_SUBST(DBW_WEBOWNER)

])
dnl


dnl
dnl AC_DBW_MONDIR, location for monitoring files
dnl
AC_DEFUN(AC_DBW_MONDIR,
[
usr_input=
echo
while :
do
	echo "dbwebd has the option to read parameters from a monitoring file"
	echo "Enter full path to where the file dbweb.dat will be stored "
	echo "There is no default "
	read usr_input
	if test x"$usr_input" != x; then
		if test -d $usr_input ; then
			echo "The monitoring file will be copied to $usr_input"
			DBW_MONFILE=$usr_input
			break
		else
			echo "The file is not valid. Please try again "
			continue
		fi
	else
		echo "There is no default directory. Please try again "
		continue
	fi
done

DBW_MONFILE="$DBW_MONFILE/dbweb.dat"

AC_DEFINE_UNQUOTED(DBW_MONFILE, "$DBW_MONFILE")
AC_SUBST(DBW_MONFILE)

])
dnl


