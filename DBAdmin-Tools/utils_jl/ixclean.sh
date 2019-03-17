:	"@(#)$Id: ixclean.sh,v 1.2 1997/05/12 11:30:06 johnl Exp $"
#
#	Informix Log Directory Cleanup Script

: ${INFORMIXDIR:=/usr/informix}

# Remove old files (more than 30 days)
find $INFORMIXDIR/log -type f -mtime +30 -print |
xargs rm -f

# Compress uncompressed files in subdirectories
ixcomp

# Remove empty directories (except $INFORMIXDIR/log)
find $INFORMIXDIR/log/* -type d -depth -print |
xargs rmdir 2>/dev/null
