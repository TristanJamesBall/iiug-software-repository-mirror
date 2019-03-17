#   @(#)$Id: rdslib.msd,v 3.18 2010/09/05 01:43:55 jleffler Exp $
#
#   @(#)RDSLIB/RDSLINK -- Library tool and Linker for I4GL-RDS
#   @(#)RDSLIB Version 2010.02 (2010-09-04)
#   @(#)Definitive list of files -- Modifiable Source Distribution
#
#   -- The MSD SCCS file column contains the name of the SCCS file to be
#      created.  The name is quoted relative to the destination directory.
#   -- The master file column contains the name of the master file.
#      Relative names are quoted relative to the source directory.
#
#   -- It is assumed that all files are under SCCS control.
#      Despite this, the `s.' prefix and the SCCS sub-directory name
#      MUST be specified.
#
#   -- Note that it is possible to rename files using this mechanism.
#
#   -- Note that it is possible to include variable definitions as in a
#      shell script.  If necessary, these can include defaults such as
#      ${JH:-/u/j/h} but not termination constructs such as: ${XYZ:?}
#      Note that spaces are not allowed in definitions.
#
#   -- Comment lines start with a hash (#)
#   -- Blank lines are ignored
#   -- Tabs are non-preferred characters
##################################################################

JL=${HOME}
JLIS=${JL}/inc/RCS
JLLS=${JL}/lib/JL/RCS
JLES=${JL}/lib/ESQL/RCS
JLBS=${JL}/bin/RCS
JLSSDIST=${JL}/bin/JLSS-Dist/RCS

##################################################################
# MSD SCCS file                 Master SCCS file                 #
##################################################################

# Library header files
RCS/bitmap.h,v                  ${JLLS}/bitmap.h,v
RCS/debug.h,v                   ${JLLS}/debug.h,v
RCS/emalloc.h,v                 ${JLLS}/emalloc.h,v
RCS/filter.h,v                  ${JLLS}/filter.h,v
RCS/getopt.h,v                  ${JLLS}/getopt.h,v
RCS/imageprt.h,v                ${JLLS}/imageprt.h,v
RCS/jlss.h,v                    ${JLLS}/jlss.h,v
RCS/stderr.h,v                  ${JLLS}/stderr.h,v

# Likely to move
RCS/stldint.h,v                 ${JLIS}/stldint.h,v
RCS/decimal.h,v                 ${JLIS}/decimal.h,v

# Unlikely to move
RCS/config.h,v                  ${JLIS}/config.h,v
RCS/limits.h,v                  ${JLIS}/limits.h,v
RCS/unistd.h,v                  ${JLIS}/unistd.h,v
RCS/utime.h,v                   ${JLIS}/utime.h,v
RCS/sysstat.h,v                 ${JLIS}/sysstat.h,v

# Library source files
RCS/bitmap.c,v                  ${JLLS}/bitmap.c,v
RCS/debug.c,v                   ${JLLS}/debug.c,v
RCS/dirname.c,v                 ${JLLS}/dirname.c,v
RCS/efopen.c,v                  ${JLLS}/efopen.c,v
RCS/emalloc.c,v                 ${JLLS}/emalloc.c,v
RCS/errerr1.c,v                 ${JLLS}/errerr1.c,v
RCS/errerr2.c,v                 ${JLLS}/errerr2.c,v
RCS/errhelp.c,v                 ${JLLS}/errhelp.c,v
RCS/estrdup.c,v                 ${JLLS}/estrdup.c,v
RCS/filterio.c,v                ${JLLS}/filterio.c,v
RCS/getopt.c,v                  ${JLLS}/getopt.c,v
RCS/imageprt.c,v                ${JLLS}/imageprt.c,v
RCS/ldint.c,v                   ${JLES}/ldint.c,v
RCS/ldlong.c,v                  ${JLES}/ldlong.c,v
RCS/memmove.c,v                 ${JLLS}/memmove.c,v
RCS/mkpath.c,v                  ${JLLS}/mkpath.c,v
RCS/stderr.c,v                  ${JLLS}/stderr.c,v
RCS/stdfilter.c,v               ${JLLS}/stdfilter.c,v
RCS/stint.c,v                   ${JLES}/stint.c,v
RCS/stlong.c,v                  ${JLES}/stlong.c,v
RCS/vstrcpy.c,v                 ${JLLS}/vstrcpy.c,v

# Surrogates for possibly missing functions
Missing/RCS/mkstemp.c,v         ${JLLS}/mkstemp.c,v
Missing/RCS/openfile.c,v        ${JLLS}/openfile.c,v
Missing/RCS/openfile.h,v        ${JLLS}/openfile.h,v

# RDSLIB header files
RCS/archive.h,v                 RCS/archive.h,v
RCS/rdslib.h,v                  RCS/rdslib.h,v
RCS/rdsscan.h,v                 RCS/rdsscan.h,v
RCS/system.h,v                  RCS/system.h,v

# RDSLIB source files
RCS/archive.c,v                 RCS/archive.c,v
RCS/p4gl.sh,v                   RCS/p4gl.sh,v
RCS/pcode.c,v                   RCS/pcode.c,v
RCS/rdsblock.c,v                RCS/rdsblock.c,v
RCS/rdslib.c,v                  RCS/rdslib.c,v
RCS/rdslink.c,v                 RCS/rdslink.c,v
RCS/rdsscan.c,v                 RCS/rdsscan.c,v
RCS/rdssplit.c,v                RCS/rdssplit.c,v
RCS/signal.c,v                  RCS/signal.c,v
RCS/symbol.c,v                  RCS/symbol.c,v
RCS/xdefs.c,v                   RCS/xdefs.c,v

# RDSLIB documentation
RCS/LICENCE,v                   RCS/LICENCE,v
RCS/README,v                    RCS/README,v
RCS/i4glrds.doc,v               RCS/i4glrds.doc,v
RCS/p4gl.1,v                    RCS/p4gl.1,v
RCS/rdslib.1,v                  RCS/rdslib.1,v
RCS/rdslink.1,v                 RCS/rdslink.1,v
RCS/rdsscan.1,v                 RCS/rdsscan.1,v
RCS/rdssplit.1,v                RCS/rdssplit.1,v

# RDSLIB test files
RCS/multi1a.4gl,v               RCS/multi1a.4gl,v
RCS/multi1b.4gl,v               RCS/multi1b.4gl,v
RCS/multi1c.4gl,v               RCS/multi1c.4gl,v
RCS/multi1d.4gl,v               RCS/multi1d.4gl,v
RCS/multi2a.4gl,v               RCS/multi2a.4gl,v
RCS/multi2b.4gl,v               RCS/multi2b.4gl,v
RCS/multi2c.4gl,v               RCS/multi2c.4gl,v
RCS/multi2d.4gl,v               RCS/multi2d.4gl,v
RCS/multi3a.4gl,v               RCS/multi3a.4gl,v
RCS/multi3b.4gl,v               RCS/multi3b.4gl,v
RCS/multi3c.4gl,v               RCS/multi3c.4gl,v
RCS/multi3d.4gl,v               RCS/multi3d.4gl,v
RCS/multi4a.4gl,v               RCS/multi4a.4gl,v
RCS/multi4b.4gl,v               RCS/multi4b.4gl,v
RCS/multi4c.4gl,v               RCS/multi4c.4gl,v
RCS/multi4d.4gl,v               RCS/multi4d.4gl,v
RCS/test.mk,v                   RCS/test.mk,v
RCS/test01.4gl,v                RCS/test01.4gl,v
RCS/test02.4gl,v                RCS/test02.4gl,v
RCS/test03.4gl,v                RCS/test03.4gl,v
RCS/test04.4gl,v                RCS/test04.4gl,v
RCS/test05.4gl,v                RCS/test05.4gl,v
RCS/test06.4gl,v                RCS/test06.4gl,v
RCS/test07.4gl,v                RCS/test07.4gl,v
RCS/test08.4gl,v                RCS/test08.4gl,v
RCS/test09.4gl,v                RCS/test09.4gl,v
RCS/test10.4gl,v                RCS/test10.4gl,v
RCS/test11.4gl,v                RCS/test11.4gl,v
RCS/test12.4gl,v                RCS/test12.4gl,v
RCS/test13.4gl,v                RCS/test13.4gl,v

# RDSLIB maintenance files
RCS/Makefile,v                  RCS/Makefile,v

##################################################################
# RDSLIB Distribution Mechanism                                  #
##################################################################

RCS/jlss.sh,v                   ${JLSSDIST}/jlss.sh,v
RCS/mkbod.sh,v                  ${JLSSDIST}/mkbod.sh,v
RCS/mkmsd.sh,v                  ${JLSSDIST}/mkmsd.sh,v
RCS/mknmd.sh,v                  ${JLSSDIST}/mknmd.sh,v
RCS/prodverstamp.sh,v           ${JLSSDIST}/prodverstamp.sh,v
RCS/updnmd.sh,v                 ${JLSSDIST}/updnmd.sh,v
RCS/rdslib.bod,v                RCS/rdslib.bod,v
RCS/rdslib.ins,v                RCS/rdslib.ins,v
RCS/rdslib.jdc,v                RCS/rdslib.jdc,v
RCS/rdslib.lst,v                RCS/rdslib.lst,v
RCS/rdslib.msd,v                RCS/rdslib.msd,v
RCS/rdslib.nmd,v                RCS/rdslib.nmd,v
