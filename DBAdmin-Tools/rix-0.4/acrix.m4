dnl $Id: acrix.m4,v 1.6 2002/12/03 17:09:31 rix Exp $
dnl
dnl Richard Harnden <rh@oninit.com>
dnl
dnl Autoconf macros for rix
dnl

AC_DEFUN([RIX_ASK_YN],
[
while :
do
	echo $ac_n "$1 [[Yn]] : $ac_c"
	read YN

	test -z "$YN" && YN="Y"
	test $YN = "y" && YN="Y"
	test $YN = "n" && YN="N"

	test $YN = "Y" -o $YN = "N" && break

	echo "Eh?"
done
]
)

AC_DEFUN([RIX_LOCAL_HOST_NAMES],
[
LOCAL_HOST_NAMES=
LHN_TMP=

echo $ac_n "Getting name of this host... $ac_c"

test -z "$HOSTNAME" || LHN_TMP="$HOSTNAME $LHN_TMP"

hostname >/dev/null 2>&1 && LHN_TMP="`hostname` $LHN_TMP"
hostname >/dev/null 2>&1 && LHN_TMP="`hostname | cut -d\. -f1` $LHN_TMP"
uname -n >/dev/null 2>&1 && LHN_TMP="`uname -n` $LHN_TMP"

if	test -z "$LHN_TMP"
then
	echo "?"
	AC_MSG_ERROR([Cannot get name of local host])
fi

LOCAL_HOST_NAMES=`echo "$LHN_TMP" | tr " " "\n" | sort -u`

echo $LOCAL_HOST_NAMES
]
)

AC_DEFUN([RIX_CREATE_MAIN_CONFIG],
[
rix_confs="rix.rix"

echo "Creating main configuration file, rix.rix ..."

echo "#main rixd config-file" >rix.rix
echo >>rix.rix
echo "#Define commands ..." >>rix.rix
echo "<INCLUDE onstat.rix>" >>rix.rix
echo >>rix.rix
echo "#Define hosts ..." >>rix.rix

for HOST in $SQLHOST_LIST
do
	echo "<INCLUDE $HOST.rix>" >>rix.rix
done
]
)

AC_DEFUN([RIX_CREATE_REMOTE_CONFIGS],
[
for HOST in $SQLHOST_LIST
do
	SKIP_HOST="N"

	for	LOCAL_HOST in $LOCAL_HOST_NAMES
	do
		if	test $HOST = $LOCAL_HOST
		then
			SKIP_HOST="Y"
			break
		fi
	done

	test $SKIP_HOST = "Y" && continue

	CFG_NAME=$HOST.rix
	rix_confs="$rix_confs $CFG_NAME"

	echo "Creating configuration file, $CFG_NAME, for remote host $HOST"

	echo "#rixd configuration file for remote host $HOST" >$CFG_NAME
	echo >>$CFG_NAME
	echo "<HOST $HOST>" >>$CFG_NAME
	echo >>$CFG_NAME

	IX_GET_DBSERVERS_FOR_HOST($HOST)

	for	DBSERVER in $HOST_SERVER_LIST
	do
		echo "${ac_t}Adding instance: $DBSERVER"

		echo "	<INSTANCE $DBSERVER>" >>$CFG_NAME
		echo "		<PERMISSIONS>" >>$CFG_NAME
		echo "			DENY	*	*	root" >>$CFG_NAME
		echo "			<INCLUDE onstat_perms.rix>" >>$CFG_NAME
		echo "		</PERMISSIONS>" >>$CFG_NAME
		echo "	</INSTANCE>" >>$CFG_NAME
		echo >>$CFG_NAME
	done

	echo "</HOST>" >>$CFG_NAME
done
]
)

AC_DEFUN([RIX_CREATE_LOCAL_CONFIG],
[

CFG_NAME=

for HOST in $SQLHOST_LIST
do
	for	LOCAL_HOST in $LOCAL_HOST_NAMES
	do
		if	test $HOST = $LOCAL_HOST
		then
			CFG_NAME=$HOST.rix
			rix_confs="$rix_confs $CFG_NAME"
			break
		fi
	done

	test -z "$CFG_NAME" || break
done

if	test -z "$CFG_NAME"
then
	echo "There are no local instances"
else
	echo "Creating configuration file, $CFG_NAME, for local host $HOST"

	IX_CHECK_ONCONFIG
	IX_CAN_READ_ONCONFIG

	echo "#rixd configuration file for local host $HOST" >$CFG_NAME

	echo >>$CFG_NAME
	echo "<HOST $HOST>" >>$CFG_NAME

	for	LOCAL_HOST in $LOCAL_HOST_NAMES
	do
		test $HOST = $LOCAL_HOST && continue

		echo "	ALIAS	$LOCAL_HOST" >>$CFG_NAME
	done

	echo "	ALIAS	localhost" >>$CFG_NAME

	echo >>$CFG_NAME
	echo "	<ENVIRONMENT>" >>$CFG_NAME
	echo "		PATH=/bin:/usr/bin" >>$CFG_NAME
	echo "		INFORMIXSQLHOSTS=$INFORMIXSQLHOSTS" >>$CFG_NAME
	echo "	</ENVIRONMENT>" >>$CFG_NAME

	IX_GET_DBSERVERS_FOR_HOST($HOST)

	IX_GET_DBSERVERNAME($INFORMIXDIR/etc/$ONCONFIG)
	IX_GET_DBSERVERALIASES($INFORMIXDIR/etc/$ONCONFIG)

	DONE_LIST="$DBSERVERNAME"

	while :
	do
		echo >>$CFG_NAME

		echo $ac_n "${ac_t}Adding instance $DBSERVERNAME $ac_c"

		echo "	<INSTANCE $DBSERVERNAME>" >>$CFG_NAME
	
		if	test "x$DBSERVERALIASES" != "x"
		then
			for	DBSERVERALIAS in $DBSERVERALIASES
			do
				echo $ac_n "($DBSERVERALIAS) $ac_c"
				echo "		ALIAS	$DBSERVERALIAS" >>$CFG_NAME
				DONE_LIST="$DONE_LIST $DBSERVERALIAS"
			done

			echo >>$CFG_NAME
		fi

		echo "		<ENVIRONMENT>" >>$CFG_NAME
		echo "			INFORMIXDIR=$INFORMIXDIR" >>$CFG_NAME
		echo "			ONCONFIG=$ONCONFIG" >>$CFG_NAME
		echo "			PATH=\$PATH:\$INFORMIXDIR/bin" >>$CFG_NAME
		echo "		</ENVIRONMENT>" >>$CFG_NAME
		echo >>$CFG_NAME
		echo "		<PERMISSIONS>" >>$CFG_NAME
		echo "			DENY	*	*	root" >>$CFG_NAME
		echo "			<INCLUDE onstat_perms.rix>" >>$CFG_NAME
		echo "		</PERMISSIONS>" >>$CFG_NAME
		echo "	</INSTANCE>" >>$CFG_NAME

		echo 

		TODO_LIST=
		for X in $HOST_SERVER_LIST
		do
			DONE_THIS_SERVER="N"

			for Y in $DONE_LIST
			do
				if	test $X = $Y
				then
					DONE_THIS_SERVER="Y"
					break
				fi
			done

			test $DONE_THIS_SERVER = "N" && TODO_LIST="$TODO_LIST $X"
		done

		test "x$TODO_LIST" = "x" && break

		for	NEWSERVER in $TODO_LIST
		do
			echo "The dbserver $NEWSERVER is not defined in $INFORMIXDIR/etc/$ONCONFIG."

			RIX_ASK_YN([Do you want to add dbserver $NEWSERVER ?])

			DONE_LIST="$DONE_LIST $NEWSERVER"

			test $YN = "Y" && break
		done
				
		test $YN = "N" && break

		IX_GET_ENV_FOR_DBSERVER($NEWSERVER)
	done

	echo "</HOST>" >>$CFG_NAME
fi
]
)

AC_DEFUN([RIX_CREATE_CONFIG_FILES],
[
RIX_ASK_YN([Do you want to create the configuration files for rixd ?])

if	test $YN = "Y"
then
	IX_CHECK_INFORMIXDIR
	IX_CHECK_INFORMIXSQLHOSTS
	IX_CAN_READ_INFORMIXSQLHOSTS

	IX_GET_HOSTNAMES_FROM_INFORMIXSQLHOSTS
	RIX_LOCAL_HOST_NAMES

	RIX_CREATE_MAIN_CONFIG
	RIX_CREATE_REMOTE_CONFIGS
	RIX_CREATE_LOCAL_CONFIG

	AC_SUBST(rix_confs)
fi
]
)


