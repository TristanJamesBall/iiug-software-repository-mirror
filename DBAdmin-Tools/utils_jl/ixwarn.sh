:	"@(#)$Id: ixwarn.sh,v 1.2 1995/03/31 11:30:02 johnl Exp $"
#
#	Warn about critical Informix resource problems

ixb=${INFORMIXDIR:-/usr/informix}/bin
tbstat=$ixb/onstat
if [ ! -f $tbstat ]
then tbstat=$ixb/tbstat
fi
if [ ! -f $tbstat ]
then
	echo "`basename $0 .sh`: cannot locate onstat or tbstat" >&2
	exit 1
fi

$tbstat -Fp |
awk '#
/Fg Writes/	{ fg = 1; next; }
/dskreads/	{ pc = 1; next; }
/ovtbls/	{ ov = 1; next; }
			{
				if (fg == 1) {
					# Non-zero foreground writes are a problem!
					if ($1 != 0)
						print "Foreground Writes = ", $1;
				}
				if (pc == 1) {
					# Read cache less than 90% is a problem
					if ($4 < 90)
						print "Read cache effciency = ", $4;
					# Write cache less than 70% is a problem if the number
					# of writes is a significant proportion of the reads.
					# Significant is deemed to be 5% (1/20).
					if ($8 < 70 && $3 < 20 * $7)
						print "Write cache efficiency = ", $8;
				}
				if (ov == 1) {
					if ($1 > 0)
						print "Over tables = ", $1;
					if ($2 > 0)
						print "Over locks = ", $2;
					if ($3 > 0)
						print "Over users = ", $3;
					if ($4 > 0)
						print "Over buffers = ", $4;
				}
				pc = ov = fg = 0;
			}
#' |
ixmail -s "Informix Resource Problems"
exit 0

### Sample duff data (mangled to be duff)

cat <<!
RSAM Version 5.00.UC2   -- On-Line -- Up 08:37:01 -- 2048 Kbytes

Fg Writes     LRU Writes    Idle Writes   Chunk Writes 
5             29            0             484          

address  flusher  snooze   state    data    
80401ab0 0        60       I        0        = 0       
      states: Exit Idle Chunk Lru

Profile
dskreads pagreads bufreads %cached dskwrits pagwrits bufwrits %cached
9780     8161     96511    89.00   3766     4239     7675     50.00  

isamtot  open     start    read     write    rewrite  delete   commit   rollbk
78339    12318    12430    30047    1870     1181     118      3044     0

ovtbls   ovlock   ovuser   ovbuff   usercpu  syscpu   numckpts flushes 
1        2        3        4        33.36    30.44    3        201     

bufwaits lokwaits lockreqs deadlks  dltouts  lchwaits ckpwaits compress
0        0        103309   0        0        2        1        276     

!
