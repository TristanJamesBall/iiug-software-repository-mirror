# Process this file with autoconf to produce a configure script.
AC_INIT(load2, 1.70,, load2-1.70.tar.gz)
AC_CONFIG_SRCDIR([src/load2.ec])
AC_CONFIG_HEADER([src/load2cfg.h:load2cfg.h.in])
AC_REVISION($Revision: 1.70 $)
AC_CANONICAL_HOST

# Checks for programs.
case $host in
    *-*-msdos* | *-*-go32* | *-*-mingw32* | *-*-cygwin* | *-*-windows*)
    AC_CHECK_PROGS(WIN_CC, [$CC cl gcc bcc32 lc ] )
    export WIN_CC
    CC=./cc.sh
    ;;
  *)
    ;;
esac
#AC_PROG_CC ( $CC xlc gcc cc CC cl)
AC_PROG_CC ( $CC )

AC_PROG_CC_STDC
AC_PROG_INSTALL
AC_PROG_MAKE_SET
AC_C_CONST
AC_C_INLINE
AC_OBJEXT
IX_PROG_ESQLC

AC_CHECK_FUNC(SqlFreeMem, AC_DEFINE(HAVE_SQLFREEMEM, 1, Define to 1 if you have the `sqlfreemem' function.))
AC_CHECK_FUNC(sqlfreemem, AC_DEFINE(HAVE_SQLFREEMEM2, 1, [Define to 1 if you have the `sqlfreemem' function, lower letters.]))
#AC_SYS_LARGEFILE
    
# Checks for libraries.
AC_CHECK_LIB([expat], [XML_ParserCreate],
             [AC_DEFINE(HAVE_LIBEXPAT,1,"Define to 1 if you have expat library")
	      AC_SUBST(EXPAT_LIB, "-lexpat")
	      HAVE_LIBEXPAT=1])
if test "x$HAVE_LIBEXPAT" = x
then
  saved_libs="$LIBS"
  LIBS="$LIBS libexpat.lib"
  AC_CHECK_FUNC(XML_ParserCreate,
             [AC_DEFINE(HAVE_LIBEXPAT,1,"Define to 1 if you have expat library")
              AC_SUBST(EXPAT_LIB, "libexpat.lib")
              HAVE_LIBEXPAT=1])
  LIBS="$saved_libs"
fi

AC_CONDITIONAL2(EXPAT, test "x$HAVE_LIBEXPAT" != x)

# Checks for header files.
AC_HEADER_STDC
AC_CHECK_HEADERS([ctype.h fcntl.h errno.h expat.h malloc.h memory.h stddef.h stdlib.h string.h unistd.h getopt.h io.h time.h iconv.h sys\types.h])

# Checks for typedefs, structures, and compiler characteristics.
AC_C_CONST
jm_AC_TYPE_UINTMAX_T
AC_TYPE_OFF_T
AC_TYPE_SIZE_T

# Checks for library functions.
AC_CHECK_FUNCS([mktemp mkstemp tmpnam tmpfile tempnam _mktemp _tempnam stricmp strcasecmp getenv time ctime open close read _open _close _read snprintf _snprintf iconv fseeko fsetpos ftello fgetpos])
AC_CHECK_FUNC(getopt, [AC_DEFINE(HAVE_GETOPT,1,"Define to 1 if you have the `getopt' function.")
              	         HAVE_GETOPT=1],
                         [AC_SUBST(GETOPT_OBJ, getopt.$ac_objext)]
)
AC_CONDITIONAL2(GETOPT, test "x$HAVE_GETOPT" != x)


AC_CONFIG_FILES([src/Makefile:Makefile.in Makefile:top.mk])
AC_OUTPUT
