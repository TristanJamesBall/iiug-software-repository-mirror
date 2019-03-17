dnl $Id: acix.m4,v 1.4 2002/10/30 12:20:43 rix Exp $
dnl
dnl Richard Harnden <rh@oninit.com>
dnl
dnl autoconf macros for Informix
dnl
dnl NB: none of these AC_DEFINE or AC_SUBST anything
dnl
dnl These macros check, and possibly prompt for, a valid Informix environment
dnl
dnl IX_CHECK_INFORMIXDIR, sets $INFORMIXDIR
dnl IX_CHECK_ONCONFIG, sets $ONCONFIG
dnl IX_CHECK_INFORMIXSQLHOSTS, sets $INFORMIXSQLHOSTS
dnl IX_CHECK_INFORMIXSERVER, sets $INFORMIXSERVER
dnl
dnl IX_GET_ENV_FOR_DBSERVER($DBSERVERNAME)
dnl   asks for and sets: $INFORMIXDIR, $ONCONFIG
dnl   sets: $DBSERVERNAME, $DBSERVERALIASES
dnl
dnl These macros check for read access, AC_MSG_ERRORing otherwise
dnl
dnl IX_CAN_READ_INFORMIXSQLHOSTS, $INFORMIXSQLHOSTS is readable
dnl IX_CAN_READ_ONCONFIG, $INFORMIXDIR/etc/$ONCONFIG is readable
dnl IX_CAN_READ_FILE(filename), filename is readable
dnl
dnl These macros read $INFORMIXSQLHOSTS ...
dnl
dnl IX_GET_HOSTNAMES_FROM_INFORMIXSQLHOSTS, sets $SQLHOST_LIST to unique
dnl   hostnames in $INFORMIXSQLHOSTS
dnl IX_GET_DBSERVERS_FROM_INFORMIXSQLHOSTS, sets $DBSERVER_LIST to dbservernames
dnl   defined in $INFORMIXSQLHOSTS
dnl IX_GET_DBSERVERS_FOR_HOST(hostname), sets $HOST_SERVER_LIST to dbservernames
dnl   defined for hostname from $INFORMIXSQLHOSTS
dnl
dnl These macros read $INFORMIXDIR/etc/$ONCONFIG
dnl
dnl IX_GET_DBSERVERNAME(path-to-onconfig), sets $DBSERVERNAME
dnl IX_GET_DBSERVERALIASES(path-to-onconfig), sets $DBSERVERALIASES (space-separated)
dnl IX_VALID_INFORMIXSERVER(informixserver, path-to-config)
dnl   sets $VALID_INFORMIXSERVER="Y"
dnl   if informixserver is a dbservername or dbserveralias in path-to-config
dnl
dnl

AC_DEFUN([IX_GUESS_INFORMIXDIR],
[
for TRY in /usr/informix /opt/informix /u/informix /informix /usr/local/informix /*informix* /*/*informix*
do
	if	test -d $TRY
	then
		INFORMIXDIR=$TRY
		break
	fi
done
]
)

dnl IX_CHECK_INFORMIXDIR
dnl Prompt for INFORMIXDIR if it isn't set
AC_DEFUN([IX_CHECK_INFORMIXDIR],
[
AC_MSG_CHECKING([for \$INFORMIXDIR])

if	test -z "$INFORMIXDIR"
then
	AC_MSG_RESULT([Not set])
else
	AC_MSG_RESULT([$INFORMIXDIR])

	if	test ! -d $INFORMIXDIR
	then
		AC_MSG_WARN([\$INFORMIXDIR, $INFORMIXDIR, is not a directory !])
		INFORMIXDIR=
	fi
fi

if	test -z "$INFORMIXDIR"
then
	IX_GUESS_INFORMIXDIR

	while :
	do
		echo $ac_n "Please enter \$INFORMIXDIR $ac_c"

		if	test -z "$INFORMIXDIR"
		then
			echo $ac_n "(no default) : $ac_c"
		else
			echo $ac_n "[[$INFORMIXDIR]] : $ac_c"
		fi

		read IXDIR

		test -z "$IXDIR" && IXDIR=$INFORMIXDIR
		test -z "$IXDIR" && continue

		if	test -d $IXDIR
		then
			INFORMIXDIR=$IXDIR
			break
		fi

		AC_MSG_WARN([$IXDIR is not a directory !])
	done
fi
]
)

dnl IX_CHECK_ONCONFIG
dnl Prompt for $ONCONFIG is it isn't set
AC_DEFUN([IX_CHECK_ONCONFIG],
[
AC_REQUIRE([IX_CHECK_INFORMIXDIR])

AC_MSG_CHECKING([for \$ONCONFIG])

if	test -z "$ONCONFIG"
then
	AC_MSG_RESULT([Not set])
else
	AC_MSG_RESULT([$ONCONFIG])

	if	test ! -f $INFORMIXDIR/etc/$ONCONFIG
	then
		AC_MSG_WARN([\$INFORMIXDIR/etc/\$ONCONFIG, $INFORMIXDIR/etc/$ONCONFIG, does not exist !])
		ONCONFIG=
	fi
fi

if	test -z "$ONCONFIG"
then
	ONCONFIG=onconfig
	test -f $INFORMIXDIR/etc/$ONCONFIG || ONCONFIG=

	while :
	do
		echo $ac_n "Please enter \$ONCONFIG $ac_c"

		if	test -z "$ONCONFIG"
		then
			echo $ac_n "(no default) : $ac_c"
		else
			echo $ac_n "[[$ONCONFIG]] : $ac_c"
		fi

		read IXCFG

		test -z "$IXCFG" && IXCFG=$ONCONFIG
		test -z "$IXCFG" && continue

		if	test -f $INFORMIXDIR/etc/$IXCFG
		then
			test $IXCFG = "onconfig.std" && AC_MSG_WARN([You shouldn't be using onconfig.std !])
			ONCONFIG=$IXCFG
			break
		else
			AC_MSG_WARN([$INFORMIXDIR/etc/$IXCFG, does not exist !])
		fi
	done
fi
]
)

dnl IX_CHECK_INFORMIXSQLHOSTS
dnl Prompt for $INFORMIXSQLHOSTS is it isn't set
AC_DEFUN([IX_CHECK_INFORMIXSQLHOSTS],
[
AC_REQUIRE([IX_CHECK_INFORMIXDIR])

AC_MSG_CHECKING([for \$INFORMIXSQLHOSTS])

if	test -z "$INFORMIXSQLHOSTS"
then
	AC_MSG_RESULT([Not set])
else
	AC_MSG_RESULT([$INFORMIXSQLHOSTS])

	if	test ! -f $INFORMIXSQLHOSTS
	then
			AC_MSG_WARN([\$INFORMIXSQLHOSTS, $INFORMIXSQLHOSTS, is not a file !])
			INFORMIXSQLHOSTS=
	fi
fi

if	test -z "$INFORMIXSQLHOSTS"
then
	INFORMIXSQLHOSTS=$INFORMIXDIR/etc/sqlhosts
	test -f $INFORMIXSQLHOSTS || INFORMIXSQLHOSTS=

	while :
	do
		echo $ac_n "Please enter \$INFORMIXSQLHOSTS $ac_c"

		if	test -z "$INFORMIXSQLHOSTS"
		then
			echo $ac_n "(no default) : $ac_c"
		else
			echo $ac_n "[[$INFORMIXSQLHOSTS]] : $ac_c"
		fi

		read IXHOSTS

		test -z "$IXHOSTS" && IXHOSTS=$INFORMIXSQLHOSTS
		test -z "$IXHOSTS" && continue

		if	test -f $IXHOSTS
		then
			INFORMIXSQLHOSTS=$IXHOSTS
			break
		else
			AC_MSG_WARN([$IXHOSTS does not exist])
		fi
	done
fi
]
)

dnl IX_CAN_READ_FILE(filename)
dnl Causes an AC_MSG_ERROR if filename is not readable
dnl (used by IX_CAN_READ_INFORMIXSQLHOSTS and IX_CAN_READ_ONCONFIG)
AC_DEFUN([IX_CAN_READ_FILE],
[
AC_MSG_CHECKING([for read access to $1])

if	test -r $1
then
	AC_MSG_RESULT([yes])
else
	AC_MSG_RESULT([no])
	AC_MSG_ERROR([Cannot read $1 !])
fi
]
)

dnl IX_CAN_READ_INFORMIXSQLHOSTS
dnl AC_MSG_ERRORs if $INFORMIXSQLHOSTS is not readable
AC_DEFUN([IX_CAN_READ_INFORMIXSQLHOSTS],
[
AC_REQUIRE([IX_CHECK_INFORMIXSQLHOSTS])

IX_CAN_READ_FILE([$INFORMIXSQLHOSTS])
]
)

dnl IX_CAN_READ_ONCONFIG
dnl AC_MSG_ERRORs if $INFORMIXDIR/etc/$ONCONFIG is not readable
AC_DEFUN([IX_CAN_READ_ONCONFIG],
[
AC_REQUIRE([IX_CHECK_ONCONFIG])

IX_CAN_READ_FILE([$INFORMIXDIR/etc/$ONCONFIG])
]
)

dnl IX_GET_HOSTNAMES_FROM_INFORMIXSQLHOSTS
dnl set SQLHOST_LIST to unique hostnames from $INFORMIXSQLHOSTS
AC_DEFUN([IX_GET_HOSTNAMES_FROM_INFORMIXSQLHOSTS],
[
AC_REQUIRE([IX_CAN_READ_INFORMIXSQLHOSTS])
AC_REQUIRE([AC_PROG_AWK])

echo $ac_n "Getting hosts from $INFORMIXSQLHOSTS ... $ac_c" >&6

SQLHOST_LIST=`cat $INFORMIXSQLHOSTS | \
	cut -d# -f1 | \
	grep -v "^$" | \
	$AWK '{if (NF >=4) {print [$]3}}' | \
	sort -u`

echo $SQLHOST_LIST >&6
]
)

dnl IX_GET_DBSERVERS_FROM_INFORMIXSQLHOSTS
dnl set DBSERVER_LIST to unique dbservers from $INFORMIXSQLHOSTS
AC_DEFUN([IX_GET_DBSERVERS_FROM_INFORMIXSQLHOSTS],
[
AC_REQUIRE([IX_CAN_READ_INFORMIXSQLHOSTS])
AC_REQUIRE([AC_PROG_AWK])

echo $ac_n "Getting dbservers from $INFORMIXSQLHOSTS ... $ac_c" >&6

DBSERVER_LIST=`cat $INFORMIXSQLHOSTS | \
	cut -d# -f1 | \
	grep -v "^$" | \
	$AWK '{if (NF >=4) {print [$]1}}' | \
	sort -u`

echo $DBSERVER_LIST >&6
]
)

dnl IX_GET_DBSERVERS_FOR_HOST(hostname)
dnl set HOST_SERVER_LIST to dbservers for hostname defined in $INFORMIXSQLHOSTS
AC_DEFUN([IX_GET_DBSERVERS_FOR_HOST],
[
AC_REQUIRE([IX_CAN_READ_INFORMIXSQLHOSTS])
AC_REQUIRE([AC_PROG_AWK])

HOST=$1
export HOST

changequote(<<, >>)

HOST_SERVER_LIST=`cat $INFORMIXSQLHOSTS | \
	cut -d# -f1 | \
	grep -v "^$" | \
	$AWK '{if (NF >=4 && ENVIRON["HOST"] == <<$>>3) {print <<$>>1}}' | \
	sort -u`

changequote([, ])
]
)

dnl IX_GET_DBSERVERNAME(path-to-onconfig)
dnl sets DBSERVERNAME
AC_DEFUN([IX_GET_DBSERVERNAME],
[
AC_REQUIRE([AC_PROG_AWK])
IXCFG=$1

DBSERVERNAME=`cat $IXCFG | \
				cut -d# -f1 | \
				grep -v "^$" | \
				grep DBSERVERNAME | \
				$AWK '{print [$]2}'`
]
)

dnl IX_GET_DBSERVERALIASES(path-to-onconfig)
dnl sets DBSERVERALIASES
AC_DEFUN([IX_GET_DBSERVERALIASES],
[
IXCFG=$1

DBSERVERALIASES=

XYZZY=`cat $IXCFG | \
				cut -d# -f1 | \
				grep -v "^$" | \
				grep DBSERVERALIASES | \
				tr "," " "`

for X in $XYZZY
do
	test $X = DBSERVERALIASES && continue
	DBSERVERALIASES="$DBSERVERALIASES $X"
done
]
)

dnl IX_VALID_INFORMIXSERVER(informixserver, path-to-config)
AC_DEFUN([IX_VALID_INFORMIXSERVER],
[
IX_GET_DBSERVERNAME($2)
IX_GET_DBSERVERALIASES($2)

TRY="$DBSERVERNAME $DBSERVERALIASES"

VALID_INFORMIXSERVER="N"
for CHK in $TRY
do
	if	test $1 = $CHK
	then
		VALID_INFORMIXSERVER="Y"
		break
	fi
done
]
)
		
dnl IX_CHECK_INFORMIXSERVER
dnl Prompt for $INFORMIXSERVER is it isn't set
AC_DEFUN([IX_CHECK_INFORMIXSERVER],
[
AC_MSG_CHECKING([for \$INFORMIXSERVER])

if	test -z "$INFORMIXSERVER"
then
	AC_MSG_RESULT([Not set])
else
	AC_MSG_RESULT([$INFORMIXSERVER])
fi

if	test -z "$INFORMIXSERVER"
then
	HAVE_IXCFG="N"

	if	test ! -z "$INFORMIXDIR"
	then
		if	test ! -z "$ONCONFIG"
		then
			if	test -f $INFORMIXDIR/etc/$ONCONFIG
			then
				HAVE_IXCFG="Y"

				IX_GET_DBSERVERNAME($INFORMIXDIR/etc/$ONCONFIG)
				INFORMIXSERVER=$DBSERVERNAME
			fi
		fi
	fi

	while :
	do
		echo $ac_n "Please enter \$INFORMIXSERVER $ac_c"

		if	test -z "$INFORMIXSERVER"
		then
			echo $ac_n "(no default) : $ac_c"
		else
			echo $ac_n "[[$INFORMIXSERVER]] : $ac_c"
		fi

		read IXSVR

		test -z "$IXSVR" && IXSVR=$INFORMIXSERVER
		test -z "$IXSVR" && continue

		if	test $HAVE_IXCFG = "Y"
		then
			IX_VALID_INFORMIXSERVER($IXSVR, $INFORMIXDIR/etc/$ONCONFIG)
			
			test $VALID_INFORMIXSERVER = "Y" && break

			echo "\$INFORMIXSERVER, $INFORMIXSERVER, is not a defined by $INFORMIXDIR/etc/$ONCONFIG !"
		else
			break
		fi
	done

	INFORMIXSERVER=$IXSVR
fi
]
)

dnl IX_GET_ENV_FOR_DBSERVER($DBSERVERNAME)
dnl assumes that $DBSERVERNAME is not in the current $INFORMIXDIR/etc/$ONCONFIG
dnl asks for and sets: $INFORMIXDIR, $ONCONFIG
dnl sets: $DBSERVERNAME, $DBSERVERALIASES
AC_DEFUN([IX_GET_ENV_FOR_DBSERVER],
[
DBSERVER=$1

if	test -z "$INFORMIXDIR"
then
	IX_GUESS_INFORMIXDIR
fi

while :
do
	echo $ac_n "Please enter \$INFORMIXDIR for $DBSERVER $ac_c"

	if	test -z "$INFORMIXDIR"
	then
		echo $ac_n "(no default) : $ac_c"
	else
		echo $ac_n "[[$INFORMIXDIR]] : $ac_c"
	fi

	read IXDIR

	test -z "$IXDIR" && break

	if	test ! -d $IXDIR
	then
		echo "\"$IXDIR\" is not a directory !"
		continue
	fi

	INFORMIXDIR=$IXDIR
	break
done

CFGTRY=`grep -l $DBSERVER $INFORMIXDIR/etc/*onconfig* 2>/dev/null`
	
if	test $? -eq 0
then
	for IXCFG in $CFGTRY
	do
		ONCONFIG=`basename $IXCFG`

		test -f $INFORMIXDIR/etc/$ONCONFIG && break

		ONCONFIG=
	done
else
	ONCONFIG=
fi

while :
do
	echo -n "Please enter \$ONCONFIG for instance $DBSERVER "

	if	test -z "$ONCONFIG"
	then
		echo -n "(no default) : "
	else
		echo -n "[[$ONCONFIG]] : "
	fi

	read CFG

	test -z "$CFG" && CFG=$ONCONFIG
	test -z "$CFG" && continue

	if	test ! -f $INFORMIXDIR/etc/$CFG
	then
		echo "\"$INFORMIXDIR/etc/$CFG\" does not exist !"
		continue
	fi

	IX_CAN_READ_FILE($INFORMIXDIR/etc/$CFG)
	IX_GET_DBSERVERNAME($INFORMIXDIR/etc/$CFG)
	IX_GET_DBSERVERALIASES($INFORMIXDIR/etc/$CFG)

	if	test -z $DBSERVERNAME
	then
		echo "There is no DBSERVERNAME defined in $INFORMIXDIR/etc/$CFG !"
		continue
	fi

	test "x$DBSERVER" = "x$DBSERVERNAME" && break

	if	test ! -z "$DBSERVERALIASES"
	then
		echo $DBSERVERALIASES | grep $DBSERVER >/dev/null 2>&1

		if	test $? -ne 0
		then
			echo "\"$DBSERVER\" is not defined in \"$INFORMIXDIR/etc/$CFG\" !"
			continue
		fi

		echo "$DBSERVER is an alias for $DBSERVERNAME"
	fi

	break
done

ONCONFIG=$CFG
]
)
