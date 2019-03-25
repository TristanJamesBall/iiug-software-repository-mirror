0 ########################### loop_scr: Make an INFORMIX screen #################
1 if [ $# -lt 3 ]; then
2  echo "Usage: loop_scr database  table.lst  output_file  [project]"
3  exit
4 else
5   i=0
6   for TBL in `cat $TAB_LIST`
7   do
8       i=`expr $i + 1`
9       TAG_PFX=`echo ${TAG_PREFIX_ARR} | awk -F":" ' BEGIN { arr_cnt=0
10                               idx_no='${i}'
11                               }
12      { arr_cnt = split( $0, pic_arr , ":" ) }
13      { print  pic_arr[idx_no]  } ' `
14       INFO_ZERO=${TBL}_0.tmp
15        INFO_ONE=${TBL}_1.tmp
16        INFO_TWO=${TBL}_2.tmp
17      INFO_THREE=${TBL}_3.tmp
18      echo $TAG_PFX
19      get_data_types
20      cnvt_data_types
21  done
22  cat *_3.tmp > ${GRAND_ATTR}1.tmp
23  make_attr_list
24  draw_screen
25  build_scr_hdr
26  build_screen
27  build_scr_tbl
28  dump_attrs
29  append_instr
30  add_req_cmts
31  put_borders
32  rm *.tmp
33 fi

#!/bin/sh
###############################################################################
#                                   loop_scr
###############################################################################
#      AUTHOR:  Tim Schaefer, The Computer Business Company, Inc.
#               Copyright 1991, 1992, 1993, 1994, 1995  ALL RIGHTS RESERVED
#               No warranty expressed or implied.  This program remains the
#               property of Tim Schaefer and The Computer Business Company.
#               You are hereby granted a license to use this program.  You
#               may not reproduce, sell, distribute, publish, circulate, or 
#               commercially exploit the program(s), or any portion thereof,
#               without the written consent of Tim Schaefer and/or The Computer
#               Business Company.  This software is being made available to 
#               you as is, and Tim Schaefer and TCBC are not liable for 
#               any damages or loss from the use of this program.  
#               Use of this program constitutes an agreement with these terms.
###############################################################################
#       LATEST: Sat Jul  8 10:53:22 EDT 1995
#        USAGE: loop_scr  database  table.lst  output_file  [project ]
###############################################################################
DB=$1
TAB_LIST=$2
NEW_PER=$3
PROJECT=$4
AWK=nawk
TAG_PREFIX_ARR="a:b:c:d:e:f:g:h:i:j:k:l:m:n:o:p:q:r:s:t:u:v:w:x:y:z"
if [ -z "$PROJECT" ]; then
   PROJECT=$LOGNAME
fi
SCR_REC=$5
if [ -z "$SCR_REC" ]; then
   SCR_REC=${LOGNAME}_rec
fi
GRAND_ATTR=grand_attr
ATTR_FILE=${GRAND_ATTR}2.tmp
SCREEN_TMP=${NEW_PER}.tmp
###############################################################################
convert_type()
{
coltype_num=$coltype
col_length=$collength
n_null_flag=0
if [ $coltype_num -ge 256 ] ; then
    coltype_num=`expr $coltype_num - 256 `
    n_null_flag=1
fi
#-----------------------------------------------
case $coltype_num in
     0) coltype_nm="char |$col_length|"      ;;
     1) coltype_nm="smallint|6|"             ;;
     2) coltype_nm="integer|11|"             ;;
     3) coltype_nm="float|14|"               ;;
     4) coltype_nm="smallfloat|14|"          ;;
     5) coltype_nm="decimal|20|"             ;;
     6) coltype_nm="serial|11|"              ;;
     7) coltype_nm="date|10|"                ;;
     8) coltype_nm="money|10|"               ;;
     9) coltype_nm="undefined|0|"            ;;
    10) coltype_nm="datetime|20|"            ;;
    11) coltype_nm="byte|10|"                ;;
    12) coltype_nm="text|20|"                ;;
    13) coltype_nm="varchar|20|"             ;;
    14) coltype_nm="interval|20|"            ;;
     *) coltype_nm="undefined|0|"            ;;
esac 
#-----------------------------------------------
if [ $n_null_flag -eq 1 ] ; then
    coltype_nm="$coltype_nm$TAG_PFX|N|"
else
    coltype_nm="$coltype_nm$TAG_PFX|Y|"
fi
echo "$TBL|$colname|$coltype_nm"
}
#############################################################################
get_data_types()
{
$INX_SQL $DB - > ${INFO_ZERO} <<-!
select tabid from systables where tabname = "$TBL"; 
!
sed -e '/^$/d'  -e '/tabid/d' -e 's/ //g'  ${INFO_ZERO} > FOO.TMP
mv FOO.TMP ${INFO_ZERO}
TABID=`cat ${INFO_ZERO}`
echo "$DB.$TBL : $TABID"
$INX_SQL $DB - > ${INFO_ONE} <<-!
select colname    ,  colno    , coltype , collength  
  from syscolumns where tabid = $TABID 
 order by colno
!
sed -e '/colname/d' -e '/^$/d' -e '/^$/d'  ${INFO_ONE} > ${INFO_TWO}
$AWK ' { printf("'$TBL'|%s|%s|%s|%s|%s|\n", $1, $2, $3, $4,"'${TAG_PFX}'" ) } ' ${INFO_TWO} > ${INFO_ONE}
}
#############################################################################
cnvt_data_types()
{
LINECNT=`wc -l ${INFO_ONE} | $AWK ' { print $1 } '` 
cat ${INFO_TWO} | while read colname col_ord coltype collength
do
 convert_type
done > ${INFO_THREE}
}
#############################################################################
make_attr_list()
{
sed -e 's/ //g' ${GRAND_ATTR}1.tmp > FOO.tmp
mv FOO.tmp ${GRAND_ATTR}1.tmp
$AWK -F"|" ' BEGIN { tag_mkr=0; count=0; tbl_col=""; div_cnt=0; scr_cnt=0
    alpha = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ" 
             one_cntr = 0; sub_str=""; fld_wdth=0; req_string="";
             # tag_pfx="'${TAG_PFX}'"
             tag_pfx=""
    }
{
    tag_pfx=$5
    { if ( $3 == "char" )     {  count=$4  } }
    { if ( $3 == "smallint" ) {  count=$4  } }
    { if ( $3 == "integer" )  {  count=$4  } }
    { if ( $3 == "float" )    {  count=$4  } }
    { if ( $3 == "decimal" )  {  count=$4  } }
    { if ( $3 == "serial" )   {  count=$4  } }
    { if ( $3 == "date" )     {  count=$4  } }
    { if ( $3 == "money" )    {  count=$4  } }
    { if ( $3 == "datetime" ) {  count=$4  } }
    { if ( $3 == "byte" )     {  count=$4  } }
    { if ( $3 == "text" )     {  count=$4  } }
    { if ( $3 == "varchar" )  {  count=$4  } }
    { if ( $3 == "interval" ) {  count=$4  } }
    
    { if ( $6 == "N" )     {  req_string=", REQUIRED "  } }
    { if ( $6 == "Y" )     {  req_string=" "  } }

    fld_wdth=40
#-------
    { if ( count == 1 )
         {
          ++one_cntr
          sub_str = substr( alpha, one_cntr, 1 )
          { printf("%s|%s|%s|, COMMENTS = \"%s - %s %d\"%s;|%d| \n",  sub_str,  $1, $2, $2, $3, count, 
req_string, count ) } 
         }
    }
#-------
    { if ( ( count > 1 )  && ( count <= fld_wdth ) )
         {
         { printf("%s%0u|%s|%s|, COMMENTS = \"%s - %s %d\"%s;|%d|\n", tag_pfx, tag_mkr, $1, $2 , $2, $3, 
count,  req_string, count ) }
         }
    } 
#-------
 { if ( count > fld_wdth )    
      {
        lin_cnt=( count / fld_wdth );         # establish number of lines
        { if ( lin_cnt < 2 ) { lin_cnt=2; } }
        start_pos=-39; end_pos=0;                       # initial values

     #  { printf("%d %d %d \n", start_pos, end_pos, fld_wdth ) }

        { for( i = 0; i <= lin_cnt; i++ )
             {
               start_pos+=fld_wdth;
               end_pos+=fld_wdth;
               
               { if ( end_pos > count )
               {
                     end_pos = count;
                    fld_wdth = count - start_pos;
               }
               }

               { if ( ( start_pos == end_pos ) || ( fld_wdth <= 0 ) )
               {
                    break;
               }
                else
                    {
                    { printf("%s%0u%d|%s|%s|[%d,%d], COMMENTS = \"%s - %s %d\"%s;|%d|\n", 
tag_pfx,tag_mkr,i, $1, $2 ,start_pos, end_pos,  $2, $3, count, req_string, fld_wdth ) }
                    }
               }
            }
        }
      }
  }
    ++tag_mkr;
}
' ${GRAND_ATTR}1.tmp > ${ATTR_FILE}
# grep "=" ${ATTR_FILE} > FOO.tmp
# mv FOO.tmp $ATTR_FILE
}
#############################################################################
draw_screen()
{
$AWK -F"|" ' BEGIN { tag_mkr = 0; count = 0; one_cntr = 0; sub_str=""; tab="" }
   {
    attr=$1
    tab=$2
    column_name=$3
    count=$5
     { if ( count == 1 )
          {
          { printf("%20s:[%s] | %s |\n", column_name, attr, tab ) }
          }
     }
     { if ( count > 1 )
          {
           ln_chk= length( attr )
           count = count - ln_chk
           { printf("%20s:[%s ", column_name, attr ) }
           { for ( i = 1; i < count ; ++i  )
                 {
                   { printf(" ") }
                 }
           }
           { printf("] | %s |\n", tab ) }
          }
     }
     ++tag_mkr
   }
' ${ATTR_FILE} > $SCREEN_TMP
# grep ":" ${SCREEN_TMP} > FOO.tmp
# cp FOO.tmp $SCREEN_TMP
}
#############################################################################
build_scr_hdr()
{
echo "DATABASE $DB" > $NEW_PER
}
#############################################################################
build_screen()
{
$AWK -F"|" '  BEGIN { line_cnt=0; prj="'$PROJECT'"; db="'$DB'"; tbl="";
               page_no=1; last_tab="O";
                    }
  {       
   ++line_cnt
   { if ( last_tab ~ "O" )
          {
          page_no=1;
          scr_header()
          }
   }
   { if ( last_tab !~ $2 && last_tab !~ "O" )
          {
          { printf ("%c\n",125 ) }
          page_no=1;
          scr_header()
          line_cnt=0;
          }
   }
   { if ( line_cnt == 15 ) 
          {
          { printf ("%c\n",125 ) }
          ++page_no;
          scr_header()
          line_cnt=0;
          }
   }
   { printf("%s\n",$1 ) }
   last_tab = $2
  }
  function scr_header()
  {
  { printf("SCREEN\n\%c\n",123 ) }
  { printf(" %8-s %10s.%18s Table Maintenance Screen         %2d \n\n" , prj, db, $2, page_no ) }
  { printf("\\gt-----------------------------------------------------------------------------u\n" ) }  
  }
 ' $SCREEN_TMP >> $NEW_PER
echo "}
" >> $NEW_PER
}
#############################################################################
build_scr_tbl()
{
echo "TABLES\n" >> $NEW_PER
for table_name in `cat $TAB_LIST`
do
    echo "$table_name" >> $NEW_PER
done
echo "\nATTRIBUTES" >> $NEW_PER
}
#############################################################################
dump_attrs()
{
$AWK -F"|" ' { printf("%s = %s.%s %s\n", $1, $2 , $3, $4 )} ' $ATTR_FILE >> $NEW_PER
}
#############################################################################
append_instr()
{
echo "INSTRUCTIONS
DELIMITERS \"  \" 
" >> $NEW_PER
}
#############################################################################
add_req_cmts()
{
sed 's/\", REQUIRED/  - REQUIRED \", REQUIRED/' $NEW_PER > FOO.TMP
mv FOO.TMP $NEW_PER
}
#############################################################################
put_borders()
{
$AWK ' BEGIN { ln_len=0 ; end_pt=0; start_pt=0; cnt=0;
               pad_cnt=0; pad_char=" "; trip_wire=0;
               max_width=76;
             }
/^\{/ {  trip_wire=1; cnt=1 }
/^\}/ {  trip_wire=2; cnt=1 }
{
    ++cnt
    ln_len  = length( $0 )
    pad_cnt = max_width - ln_len 
    # { printf("%d : %d \n", NR, ln_len ) }
 { if ( trip_wire == 2 )
      {
      { if ( ln_len == 1 ) 
           { 
           # { printf("%s\n",$0 ) }  
           { 
printf("\\gb-----------------------------------------------------------------------------d\n" ) }  
           } 
      }
      }
 }
      # { print cnt }
 { if ( trip_wire == 1 )
      {
      pad_cnt = max_width - ln_len 
      { if ( ln_len == 1 ) 
           { 
           { printf("%s\n",$0 ) }  
           { 
printf("\\gp-----------------------------------------------------------------------------q\n" ) }  
           } 
      }
      { if ( ln_len > 1 )
         {
         { if ( cnt == 5 )
               {
              { printf("%s\n" ,$0 ) }
               }
            else
              {
              { printf("\\g\|\\g %s" ,$0 ) }
              { if ( ln_len < max_width )
                   {
                   pad_cnt = max_width - ln_len 
                   # { print pad_cnt " " ln_len }
                   { for ( i=0; i < pad_cnt; i++ )
                         {
                          { printf("%s", pad_char ) }
                         }
                   }
                   }
              }
               { printf("\\g\|\\g\n", $0 ) }
               }
            }
            }
      }
     # { printf("%d : %d : %s \n", NR, ln_len, $0 ) }
      }
    else
       {
       { printf("%s\n", $0 ) }
       }
  }
}

' $NEW_PER > FOO.TMP
mv FOO.TMP $NEW_PER
}
########################### loop_scr: Make an INFORMIX screen #################
if [ $# -lt 3 ]; then
   echo "Usage: loop_scr database  table.lst  output_file  [project]"
   exit
else
    i=0
    for TBL in `cat $TAB_LIST`
    do
        i=`expr $i + 1`
        TAG_PFX=`echo ${TAG_PREFIX_ARR} | awk -F":" ' BEGIN { arr_cnt=0 
                                 idx_no='${i}' 
                                 }
        { arr_cnt = split( $0, pic_arr , ":" ) }
        { print  pic_arr[idx_no]  } ' `
         INFO_ZERO=${TBL}_0.tmp
          INFO_ONE=${TBL}_1.tmp
          INFO_TWO=${TBL}_2.tmp
        INFO_THREE=${TBL}_3.tmp
        echo $TAG_PFX
        get_data_types
        cnvt_data_types
    done
    cat *_3.tmp > ${GRAND_ATTR}1.tmp
    make_attr_list
    draw_screen
    build_scr_hdr
    build_screen
    build_scr_tbl
    dump_attrs
    append_instr
    add_req_cmts
    put_borders
    rm *.tmp
fi

