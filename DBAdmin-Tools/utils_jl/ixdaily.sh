:	"@(#)$Id: ixdaily.sh,v 1.2 1993/06/13 01:12:49 jl Exp $"
#
#	Informix DAILY Cron Job

# Run by cron => minimal environment
: ${INFORMIXDIR:=/usr/informix}
export INFORMIXDIR

PATH=$PATH:$INFORMIXDIR/bin
export PATH

# Compress logs
ixcomp

# Check system integrity
ixcheck
