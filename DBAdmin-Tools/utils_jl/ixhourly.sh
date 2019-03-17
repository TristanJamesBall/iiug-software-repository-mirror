:	"@(#)$Id: ixhourly.sh,v 1.4 1995/03/31 11:30:04 johnl Exp $"
#
#	Informix HOURLY Cron Job

# Run by cron => minimal environment
: ${INFORMIXDIR:=/usr/informix}
export INFORMIXDIR

PATH=$PATH:$INFORMIXDIR/bin
export PATH

# Collect statistics
ixstats

# Warn about Informix resource problems
ixwarn

# Warn about Unix resource problems
unixwarn

# Warn about online problems
ixmsgpath

# Zero stats
ixzero
