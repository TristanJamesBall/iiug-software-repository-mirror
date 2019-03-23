TABLES=$*

if [ "$TABLES" = "-u" -o "$TABLES" = "-usage" -o "$TABLES" = "-help" ]
then
   cat >&2 <<EOT
dbstruct: dump database tables to stdout in C structure format.

Usage: dbstruct [tablename1 ... tablenameN] > myfile.h
where  tablename  is any table in the current database 
  and  myfile.h   is a file name you choose

Table names may be left out, defaulting to ALL tables in the database.
System tables are excluded from the output.
char() field lengths are incremented to allow for a C null (\0) terminator
EOT
exit 0
fi

if [ -z "$TABLES" ]
then
   TABLES=`isql gateway <<EOT 2>/dev/null | egrep -v "tabname|row(s)|f[0-9]+" 
   select tabname from systables where tabname not like "sys%"
EOT`
fi

for table in $TABLES
do

   echo ""

   dbschema -d gateway -t $table | \
   fgrep -vy 'informix
Copyright 
Software
create unique
create index
' |
   sed "s/smallfloat/float/g; \
s/ integer/ long/g;	\
s/ serial/ long/g;	\
s/ smallint/ short/g;	\
s/ float/ double/g;	\
s/ datetime .*/ dtime_t/g;	\
s/ date .*/ long/g;	\
s/ decimal .*/ dec_t/g;	\
s/ money .*/ dec_t/g;	\
/{.*}/d;			\
s/create table \".*\"\.\(.*\)/\$struct S_\1/g; \
s/create view \".*\"\.\(.*\)/\$struct S_\1/g; \
s/,//g;			\
s/not null//g;		\
s/char(\(.*\))/char[\1]/g;	\
s/^ *);/};/g;		\
s/^ *(/{/g;		\
/($/d;			\
/^ *revoke /d;		\
/^$/d;			\
" | \
   sed "s/^\( *\)\(.*\) char\[\(.*\)\]/\1char \2[\3];/g; \
s/^\( *\)\(.*\) short/\1short \2;/g
s/^\( *\)\(.*\) long/\1long \2;/g; \
s/^\( *\)\(.*\) double/\1double \2;/g; \
s/^\( *\)\(.*\) float/\1float \2;/g; \
s/^\( *\)\(.*\) dtime_t/\1dtime_t \2;/g; \
s/^\( *\)\(.*\) dec_t/\1dec_t \2;/g; \
" | \
   sed -e '/^ *;/!{H; }
/^ *};/{
G
/\$struct/!{d; }
s/\n\$struct S_\([0-9a-zA-Z_]*\).*/$typedef struct S_\1 T_\1; /p
}
' | \
   while read Line
   do
      Num=`echo $Line | sed -n "s/[ a-zA-Z_0-9]*\[\(.*\)];/\1/p"`
      if [ -n "$Num" ]
      then
	 Num=`expr $Num + 1`
      fi
         echo "$Line" | sed "s/\([[ a-zA-Z_0-9]*\[\).*\(];\)/\1$Num\2/p"

   done

   echo ""
done
