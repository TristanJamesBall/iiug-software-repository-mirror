MAXROW=5
DB=mimo

if [ -n "$1" ]
   then
  if [ "$1" = "-i" ]
   then
         echo "Gerando Catalogo"

         echo " output to partnum.txt without headings       \
         select tabname, lower(hex(partnum)), nrows , npused \
          from systables where partnum>0                     \
        union all                                            \
         select tabname, lower(hex(b.partn)), b.nrows, b.npused \
          from systables a, sysfragments b                      \
           where b.tabid = a.tabid and partnum=0 " | dbaccess $DB 2> /dev/null
  fi

fi 


monta()
{
  while read linha
     do
       PARTN=` echo $linha | awk ' { print substr($1,3,6) } ' `;
       SEQSC=` echo $linha | awk ' { print $2 } ' `;

       linha2=` grep $PARTN /users/dba/SCRIPTS/partnum.txt `
       echo "$SEQSC $linha2 "

     done


}

onstat -g ppf | tail +5 | awk -v MAXR=$MAXROW ' { if( $12 > MAXR ) print $1, $12 } ' | sort -n -r -k2| monta | awk 'BEGIN { printf "%-10s" "%-20s" "%-15s" "%-10s" "%-10s\n", "SeqScan","Table","TblSpace","nrows","npused" }
   { printf "%-10s" "%-20s" "%-15s" "%-10s" "%-10s\n", $1,$2,$3,$4,$5 } '
