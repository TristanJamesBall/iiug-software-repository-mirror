:	"@(#)$Id: ixcomp.sh,v 1.2 1997/05/12 11:25:33 johnl Exp $"
#
#	Informix Log Directory Compression Script

: ${INFORMIXDIR:=/usr/informix}
: ${IXADM_COMPRESS:=gzip}

# Compress any uncompressed files in any directory under $INFORMIXDIR/log.
find $INFORMIXDIR/log/* -type f -print |
egrep -v '\.(Z|z|gz)$' |
grep -v "$INFORMIXDIR/log/[^/]*$" |
xargs ${IXADM_COMPRESS}
