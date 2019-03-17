:	"@(#)$Id: ixweekly.sh,v 1.2 1993/06/13 01:12:51 jl Exp $"
#
#	Informix WEEKLY Cron Job

# Run by cron => minimal environment
: ${INFORMIXDIR:=/usr/informix}
export INFORMIXDIR

PATH=$PATH:$INFORMIXDIR/bin
export PATH

# Shut down and restart the OnLine system
ixrestart

# Clean up the log directory
ixclean
