dnl	CONFIGURE.ac - Master autoconf defs
dnl	
dnl	The Structured Query Scripting Language
dnl	Copyright (C) 1992-2009 Marco Greco (marco@@4glworks.com)
dnl	
dnl	Initial release: Feb 05
dnl	Current release: Jan 09
dnl
dnl	This library is free software; you can redistribute it and/or
dnl	modify it under the terms of the GNU Lesser General Public
dnl	License as published by the Free Software Foundation; either
dnl	version 2.1 of the License, or (at your option) any later version.
dnl	
dnl	This library is distributed in the hope that it will be useful,
dnl	but WITHOUT ANY WARRANTY; without even the implied warranty of
dnl	MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
dnl	Lesser General Public License for more details.
dnl	
dnl	You should have received a copy of the GNU Lesser General Public
dnl	License along with this library; if not, write to the Free Software
dnl	Foundation, Inc., 59 Temple Place, Suite 330, Boston, MA 02111-1307 USA

AC_INIT(sqsl, 0.06)
AC_CONFIG_AUX_DIR(./utils)
AM_INIT_AUTOMAKE
AC_SUBST(PACKAGE_DATE, esyscmd(date "+\"%Y-%m-%d %H:%M:%S %z\""))
AC_SUBST(bindir, ${prefix}/sqsl)

#
# need a local tmp
#
mkdir tmp 2>&-

#
# are we running on NT?
#
AC_MSG_CHECKING(operating system)
OS=`uname -s`
AC_MSG_RESULT($OS)
case "$OS" in
  Windows_NT)
    AC_SUBST(DNT, "-DNT")
    AC_SUBST(DLLEXT, ".dll")
    AC_ERROR("Autoconf and MKS do not seem to get along that much...")
    ;;
  CYGWIN*)
    AC_SUBST(DNT, "-DNT")
    AC_SUBST(DLLEXT, ".dll")
    ;;
  *)
    AC_SUBST(DLLEXT, ".so")
    ;;
esac

# AC_PROG_AWK	# apparently already done by AM_INIT_AUTOMAKE
AC_PROG_CC("$INFORMIXC" cc gcc)		# have to take care of INFORMIXC

AC_SUBST(INFORMIXC, $CC)		# and pass it along
#
# we need to be able to export symbols to dynamically loaded shared objects
# ac_cv_c_compiler_gnu unreliable, so we do it our own way
# to top it off, not all compilers return non zero on invalid options
# hence the stderr hack...
#
case "$OS" in
  Windows_NT)
    AC_SUBST(CC_LD_FLAG, "")
    AC_SUBST(CC_SO_FLAG, "-W/dll")
    ;;
  CYGWIN*)
    AC_SUBST(CC_LD_FLAG, "")
    AC_SUBST(CC_SO_FLAG, "-shared")
    ;;
  *)
    echo "main(){}" > /tmp/dyn$$.c
    if test -z "`cc -rdynamic /tmp/dyn$$.c -o /tmp/dyn$$ 2>&1`"
    then
	AC_SUBST(CC_LD_FLAG, "-rdynamic")
	AC_SUBST(CC_SO_FLAG, "-shared")
    else
	AC_SUBST(CC_SO_FLAG, "-G")
    fi
    rm /tmp/dyn$$*
    ;;
esac

AC_PROG_RANLIB
#
# check for bison, fallback on yacc (AC_PROG_YACC just doesn't cut it)
#
AC_CHECK_PROG(YACCCMP, bison, yes)
if test "$YACCCMP" = "yes"
then
    AC_SUBST(YACCCMP, 'bison -b $* -p $* -o $*.c $<')
else
    AC_CHECK_PROG(YACCCMP, yacc, yes)
    if test "$YACCCMP" = "yes"
    then
	AC_SUBST(YACCCMP, 'yacc $<; mv y.tab.c $*.c')
    else
	AC_MSG_ERROR(One of bison or yacc is required to build sqsl)
    fi
fi
#
# this is to keep automake quiet
#
AC_SUBST(YACC, yacc)
#
# need at least one between Informix esql/c and Informix 4gl compiled
# FIXME some esql/c die if awk terminates early
#
AC_CHECK_PROG(ESQLVER, esql,
  `esql -V | $AWK '/Version/ { $0=$NF; FS="."; $0=$0; print $1 $2 }'`)
AC_CHECK_PROG(I4GLVER, c4gl,
  `c4gl -V | $AWK '/Version/ { $0=$NF; FS="."; $0=$0; print $1 $2 }'`)
if test -z "$ESQLVER" -a -z "$I4GLVER"
then
    AC_MSG_ERROR(One of Informix 4gl or esql is required to build sqsl)

dnl FIXME c4gl and esql can't handle -D defines with embedded spaces
elif test -z "$ESQLVER"
then
    AC_SUBST(ESQL, c4gl)
    AC_SUBST(ESQLINC, $INFORMIXDIR/incl/tools)
    if test "$I4GLVER" -lt 600
    then
	AC_SUBST(IFMXSO, ifmx4)
    else
	AC_SUBST(IFMXSO, ifmx)
    fi
else
    case "$OS" in
      CYGWIN*)
	AC_SUBST(ESQL, '${top_srcdir}/tools/esqlcyg')
#
# esql/c runtime library allocate memory through cl's malloc() & free()
# so does mingw, but not cygwin
# we require posix support for the sqsl library, which mingw does not provide
# solution, use cygwin to build the library and the executables, mingw to
# build the sources
#
	AC_SUBST(ESQLDLLEXTRA, "-mno-cygwin")
#
# it's a hack, but it allows to keep things simple
#
	esqlinc=`cygpath -u "$INFORMIXDIR/incl/esql"`
	AC_SUBST(ESQLINC, "\"$esqlinc\" -D\"__int64=long long\"")
	;;
      *)
	AC_SUBST(ESQL, esql)
	AC_SUBST(ESQLINC, $INFORMIXDIR/incl/esql)
	;;
    esac
    AC_SUBST(IFMXSO, ifmx)
fi
if test -n "$I4GLVER"
then
    AC_SUBST(C4GL, "c4gl -DI4GLVER=$I4GLVER")
    AC_SUBST(I4GLUI, "i4gl i4gldemo")
    if test $I4GLVER -gt 499
    then
	AC_SUBST(SQ_freecurs, free)
    else
	AC_SUBST(SQ_freecurs, "--free")
    fi
    mkdir tmp 2>&-
fi

#
# look for Aubit 4gl
#
AC_CHECK_PROG(A4GLVER, 4glpc,
  `4glpc --version | $AWK '/Version/ { print $2 }'`)
if test -n "$A4GLVER"
then
    if test -z "$ESQLVER"
    then
	AC_MSG_ERROR(The Aubit 4gl client requires Informix esql)
    fi
    case "$OS" in
      CYGWIN*)
	AC_SUBST(AUBITINCLDIR, `cygpath -u $AUBITDIR`/incl)
	AC_SUBST(A4GL_EC_COMP, 'sh ${top_srcdir}/tools/esqlcyg')
	AC_SUBST(A4GL_LINK, 'sh ${top_srcdir}/tools/esqlcyg')
	AC_SUBST(A4GL_SETTINGSDIR, '\dummy')
	AC_MSG_WARN(Aubit is not currently supported on windows)
	;;
      *)
	AC_SUBST(AUBITINCLDIR, $AUBITDIR/incl)
	AC_SUBST(A4GLUI, "aubit4gl aubitdemo")
	;;
    esac
    AC_SUBST(A4GL, "4glpc -DA4GL -K")
    AC_SUBST(A4GL_SQLTYPE, "esql")
    AC_SUBST(A4GL_LEXTYPE, "EC")
    AC_SUBST(A4GL_LEXDIALECT, "INFORMIX")
fi

#
# look for DB2
#
AC_CHECK_PROG(DB2VER, db2,
	     `db2level | $AWK '{
				for (i=1; i<=NF; i++)
				    if ($i ~/\"*SQL[[[0-9]]]+\"*$/)
					{ gsub("\\"", "", $i);
					  gsub("SQL", "", $i); print $i; exit }
				}'`)
if test -n "$DB2VER"
then
#
# DB2PATH seems to be the default location on NT
#
    ac_sql_lib_dir=$DB2PATH
#
# if not, try DB2DIR, INSTHOME and the instance owner home directory from
# the passwd file
#
    if test -z "$ac_sql_lib_dir"
    then
	ac_sql_lib_dir=${DB2DIR:-$INSTHOME/sqllib}
    fi
    if test "$ac_sql_lib_dir" = "/sqllib" 
    then
	ac_sql_lib_dir=`$AWK -F ":" "/$DB2INSTANCE/ { print \\$6; exit }" \
	    /etc/passwd`/sqllib
    fi
    if test "$ac_sql_lib_dir" = "/sqllib" 
    then
	ac_sql_lib_dir=`ypcat passwd | $AWK -F ":" "/$DB2INSTANCE/ \
			{ print \\$6; exit }" `/sqllib
    fi
    if test "$ac_sql_lib_dir" = "/sqllib" 
    then
	$ECHO "Cannot determine DB2 instance directory"
    else
dnl FIXME, need to check if can prep
dnl FIXME, need to check for (BINDADD and IMPLICIT_SCHEMA) or DBADM authority
	case "$OS" in
	  CYGWIN*)
	    AC_SUBST(SQLLIBDIR, `cygpath -u "$ac_sql_lib_dir"`)
	    AC_SUBST(DB2LINK, '$(top_srcdir)/tools/db2cyg')
	    AC_SUBST(DB2EXTRA, '$(top_srcdir)/sqsl/libsqsl.a $(top_srcdir)/libdb2.a')
	    ;;
	  *)
	    AC_SUBST(SQLLIBDIR, $ac_sql_lib_dir)
	    AC_SUBST(DB2LINK, '$(CC) $(CC_SO_FLAG) -L$(SQLLIBDIR)/lib -ldb2')
	    ;;
	esac
	AC_SUBST(DB2IFMXINCL, "-I$ESQLINC")	#FIXME
	AC_SUBST(DB2BUILDDB, sample)		#FIXME
	if test "$ESQLVER" -ge 290 -a "$ESQLVER" -lt 500
	then
	    AC_SUBST(DB2SO, "db2sqc db2cli db2esql")			
	else
	    AC_SUBST(DB2SO, "db2sqc db2cli")			
	fi
    fi
fi
    
#
# check for readline library + header files
# first, try user hints
#
AC_ARG_WITH(readline,
  [  --with-readline=PATH absolute path of the readline library,
  --without-readline to disable readline detection],
  [
#
# Run this if -with or -without was specified
#
    if test "$withval" != no 
    then
	READLINE_WANTED=yes
	if test "$withval" != yes
	then
	    READLINE_PATH="$withval"
	    READLINE_LIBRARY="-L$withval"
	fi
    else
	 READLINE_WANTED=no
    fi
  ], [
#
# no suggestion means go look for it
#
    READLINE_WANTED=yes
])
if test $READLINE_WANTED = yes
then
#
# if not specified by caller, search in standard places
#
    AC_CACHE_CHECK([for a readline compatible library],
			ac_cv_lib_readline, [
			ORIG_LIBS=$LIBS
			for readline_lib in readline edit editline
			do
			    for termcap_lib in "" termcap curses ncurses
			    do
				if test -z "$termcap_lib"
				then
				    TRY_LIB="$READLINE_LIBRARY -l$readline_lib"
				else
				    TRY_LIB="$READLINE_LIBRARY -l$readline_lib -l$termcap_lib"
				fi
				LIBS="$ORIG_LIBS $TRY_LIB"
				AC_TRY_LINK_FUNC(readline,
						ac_cv_lib_readline=$TRY_LIB)
				AC_TRY_LINK_FUNC(add_history,
						ac_cv_lib_add_history="yes")
				LIBS="$ORIG_LIBS"
				if test -n "$ac_cv_lib_readline" -a \
					-n "$ac_cv_lib_add_history"
				then
				    READLINE_LIBRARY="$TRY_LIB"
				    break
				fi
			    done
			    if test -n "$ac_cv_lib_readline"
			    then
				break
			    fi
			done
			if test -z "$ac_cv_lib_readline"
			then
			    ac_cv_lib_readline="no"
			fi
		      ])
#
# skip headers check - we use readline at a very basic levels, and really
# can't be bothered to go through all sort of hoops to understand where they
# are...
#
    if test "$ac_cv_lib_readline" != "no"
    then
	AC_SUBST(READLINE_DEFINE, -DREADLINE_LIBRARY)
	AC_SUBST(READLINE_LIBRARY)
    fi
fi

AC_OUTPUT(Makefile cli/Makefile sqsl/Makefile
	  i4gldemo/Makefile i4gl/Makefile 
	  aubitdemo/Makefile aubit4gl/Makefile
	  ifmx/Makefile ifmx4/Makefile
	  db2sqc/Makefile db2cli/Makefile db2esql/Makefile
	  doc/Makefile demo/Makefile tools/Makefile)
#
# EXEEXT is a pain, if you have executable having different extensions in
# different places (That's a requirement of Aubit, BTW)
# It'd be cool if automake would be willing to allow the redefinition of
# output variables, in makefiles. Instead, it issues a warning and forces
# the value pre redefinition.
# Or I could live with AC_UNSUBST'ing an output variable. Not a feature of
# Configure.
# Or maybe you could have multiple AC_OUTPUTs, and re-AC_SUBST output variables
# in between AC_OUTPUT invocations. Oh! only one invocation, at the end of the
# file.
# Well, I'll take matters into my own hands then...
# Might consider making this into a macro, should there ever be a need to
# change more than one output file
# 
if test -z "$DNT"
then
#
# config.status has already been invoked, so hack the file
#
    $AWK '/EXEEXT =/ { print "EXEEXT = .4ae"; next } \
		     { print }' \
		aubitdemo/Makefile > /tmp/Makefile.cf; \
		mv /tmp/Makefile.cf aubitdemo/Makefile
#
# and add to config.status code to perform the same hack
#
    $AWK "/{ \(exit 0\); exit 0; }/ \
	{ print \"$AWK '/EXEEXT =/ { print \\\"EXEEXT = .4ae\\\"; next } \
	      			   { print } ' \
		aubitdemo/Makefile > /tmp/Makefile.cf; \
		mv /tmp/Makefile.cf aubitdemo/Makefile \" }
	{ print }" \
	$CONFIG_STATUS > /tmp/cfs; mv /tmp/cfs $CONFIG_STATUS
    chmod +x $CONFIG_STATUS
fi
