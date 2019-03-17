#!/usr/bin/ksh
# dbspace-space.sh - Display vital stats on all dbspaces
# Author: Jacob Salomon
#         JakeSalomon@netscape.net
#         Jun 16, 1999
#
UNL0=/tmp/aaa0-$$.unl
UNL1=/tmp/aaa1-$$.unl
dbaccess sysmaster - <<%%
select d.name dbspace,
       d.dbsnum,
       c.chknum chunknum,
       c.chksize pages, c.nfree FreePages,
       trunc((((c.chksize - c.nfree)/c.chksize)*100), 2) PercentF
  from sysmaster:sysdbspaces d,
       sysmaster:syschunks c 
 where d.dbsnum = c.dbsnum
  into temp dbs_chunks;

unload to $UNL1
select dbspace, dbsnum,
       count(*) nchunks,
       sum(pages) tot_pages,
       sum(freepages) free_pages,
       round((((sum(pages) - sum(freepages))/sum(pages)) * 100), 2)
         pcnt_full
  from dbs_chunks
 group by dbsnum, dbspace
 order by dbsnum, dbspace;
drop table dbs_chunks;
%%
cat >$UNL0 <<%%
DB-Space|DBS-Num|NumChunks|TotPages|FreePages|%-Full|
%%
sed -e 's/\.0|/|/g' $UNL1 >>$UNL0
beautify-unl.sh $UNL0
rm $UNL0 $UNL1
