:	"@(#)$Id: unixwarn.sh,v 1.1 1993/06/13 00:54:15 jl Exp $"
#
#	Print a list of processes which have used more than X cpu minutes
#	Be careful with the quotes in the AWK script.  Additionally, in ASCII,
#	ORD(':') = 58; ORD('0') = 48; ORD('9') = 57; ORD('.' ) = 46.
#	This means that "1:00" > "10:00", which is undesirable.
#	Hence the conversion of ':' to '.' which avoids this problem.

X=${1:-"10:00"}
X=`echo $X | sed 's/:/./'`

n=`ps -e | sed 's/:/./' |
awk '{if ($3 > "'$X'" && $3 != "TIME") {printf("%s%s",pad,$1); pad=",";}}
END {printf"\n";}'`

if [ -n "$n" ]
then ps -fp $n | ixmail -s "Expensive processes"
fi
