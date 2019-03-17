drop procedure ratios;
create procedure ratios()
returning char(10) AS which, decimal(20,2) AS BR, decimal(20,2) AS RAU, decimal(20,2) AS BTR, decimal(20,2) AS UBTR,
       decimal(20,2) AS BTR2, decimal(20,2) AS BTR3,
       decimal(20,2) AS LWR, decimal(20,2) AS SSR,
       interval hour(5) to second AS since_reset, datetime year to second AS reset_time;

define pagreads, bufwrites, buffwts, buffers, rapgs_used, btradata,
       btraidx, dpra, stathrs, usedbuffs decimal(20,2);
define lruwrites, chunkwrites, fgwrites, iswrites, isrewrites, isdeletes decimal(20,2);
define br, ubtr, btr, btr2, btr3, rau decimal(20,2);
define tbr, tubtr, tbtr, tbtr2, tbtr3, trau, tlwr, tssr decimal(20,2);
define stattime interval hour(5) to second;
define stattemp interval day(3) to second;
define statsecs interval second(9) to second;
define whenreset datetime year to second;
define lname char(13);
define tempstr char(12);
define lvalue, resettime, tempint decimal(20,0);
define pagsz, mvers  int;
define bufstr char(10);
define seqscans, isopens, lockreqs, lockwts decimal(20,0);

-- trace on;

select dbinfo( 'version', 'major' )
into mvers
from systables where tabid = 1;

FOREACH
   select name, value
   into lname, lvalue
   from sysprofile
   where name in ('pagreads','bufwrites', 'buffwts', 'rapgs_used', 'btradata',
       'btraidx', 'dpra', 'lruwrites', 'chunkwrites', 'fgwrites', 'iswrites', 'isrewrites', 'isdeletes',
       'isopens', 'seqscans', 'lockreqs', 'lockwts'
)

   if lname == 'pagreads' then
       let pagreads = lvalue;
   elif lname == 'bufwrites' then
       let bufwrites = lvalue;
   elif lname == 'buffwts' then
       let buffwts = lvalue;
   elif lname == 'rapgs_used' then
       let rapgs_used = lvalue;
   elif lname == 'btradata' then
       let btradata = lvalue;
   elif lname == 'btraidx' then
       let btraidx = lvalue;
   elif lname == 'dpra' then
       let dpra = lvalue;
   elif lname == 'lruwrites' then
       let lruwrites = lvalue;
   elif lname == 'chunkwrites' then
       let chunkwrites = lvalue;
   elif lname == 'fgwrites' then
       let fgwrites = lvalue;
   elif lname == 'iswrites' then
       let iswrites = lvalue;
   elif lname == 'isrewrites' then
       let isrewrites = lvalue;
   elif lname == 'isdeletes' then
       let isdeletes = lvalue;
   elif lname == 'isopens' then
       let isopens = lvalue;
   elif lname == 'seqscans' then
       let seqscans = lvalue;
   elif lname == 'lockreqs' then
       let lockreqs = lvalue;
   elif lname == 'lockwts' then
       let lockwts = lvalue;
   end if

END FOREACH;

select count(*)
into tempint
from systables st, syscolumns sc
where st.tabid = sc.tabid
 and tabname = 'sysbufhdr'
 and colname = 'pagenum';

if tempint == 0 then
   -- IDS 9.40+
   select count(*)
   into usedbuffs
   from sysbufhdr
   where offset >= 0 and chunk > 0;
else
   -- IDS pre- 9.40
   select count(*)
   into usedbuffs
   from sysbufhdr
   where pagenum > 0;
end if

select current year to second
       - ( sh_curtime - sh_pfclrtime) units second,
       ( sh_curtime - sh_pfclrtime) units second
into whenreset, statsecs
from sysshmvals;

let stattemp = current year to second - whenreset;
let stattime = stattemp;

let tempstr = (statsecs / 3600);
let stathrs = tempstr;

if mvers >= 10 then
   select sum(nbuffs)
   into buffers
   from sysbufpool;
else
   select cf_effective
   into buffers
   from sysconfig
   where cf_name = 'BUFFERS';
end if

if (pagreads + bufwrites) > 0 then
   let tbr = ((buffwts * 100.00) / (pagreads + bufwrites));
else
   let tbr = 0.00;
end if
if (btradata + btraidx + dpra) > 0 then
   let trau = ((rapgs_used * 100) / (btradata + btraidx + dpra));
else
   let trau = 100.00;
end if
if buffers > 0 and stathrs > 0 then
   let tbtr = (((pagreads + bufwrites) / buffers) / stathrs);
else
   let tbtr = 0;
end if
if usedbuffs > 0 and stathrs > 0 then
   let tubtr = (((pagreads + bufwrites) / usedbuffs) / stathrs);
   let tbtr2 = (((pagreads + fgwrites + lruwrites + chunkwrites) / usedbuffs) / stathrs);
   let tbtr3 = (((pagreads + iswrites + isrewrites + isdeletes) / usedbuffs) / stathrs);
else
   let tubtr = 0;
   let tbtr2 = 0;
   let tbtr3 = 0;
end if

let tlwr = (lockwts / lockreqs) * 100.00;
let tssr = (seqscans / isopens) * 100.00;

-- trace off;
if tempint == 0 then
-- return "Total", tbr, trau, tbtr, tubtr, tbtr2, tbtr3, tlwr, tssr, stattime, whenreset with resume;

foreach
       select a.bufsize, a.nbuffs, a.bufwaits, a.pagreads, a.bufwrites, a.fgwrites, a.lruwrites, a.chunkwrites
       into pagsz, buffers, buffwts, pagreads, bufwrites, fgwrites, lruwrites, chunkwrites
       from sysbufpool AS a
       order by 1

   if tempint == 0 then
       -- IDS 9.40+
       select count(*)
       into usedbuffs
       from sysbufhdr
       where offset >= 0 and chunk > 0 and bufsize = pagsz;
   end if

   if (mvers >= 11) then
       select sum(pf_iswrite) iswrite, sum(pf_isrwrite) isrewrite, sum(pf_isdelete) isdeletes
       into iswrites, isrewrites, isdeletes
       from sysactptnhdr
       where pagesize = pagsz;
   else
       let iswrites = 0;
       let isrewrites = 0;
       let isdeletes = 0;
   end if

   if (pagreads + bufwrites) > 0 then
       let br = ((buffwts * 100.00) / (pagreads + bufwrites));
   else
       let br = 0.00;
   end if

   if buffers > 0 and stathrs > 0 then
       let btr = (((pagreads + bufwrites) / buffers) / stathrs);
   else
       let btr = 0;
   end if

   if usedbuffs > 0 and stathrs > 0 then
       let ubtr = (((pagreads + bufwrites) / usedbuffs) / stathrs);
       let btr2 = (((pagreads + fgwrites + lruwrites + chunkwrites) / usedbuffs) / stathrs);
       let btr3 = (((pagreads + iswrites + isrewrites + isdeletes) / usedbuffs) / stathrs);
   else
       let ubtr = 0;
       let btr2 = 0;
       let btr3 = 0;
   end if

   LET bufstr = (pagsz / 1024)::INT || 'K';
   LET rau = -1;

   return bufstr, br, rau, btr, ubtr, btr2, btr3, 0, 0, stattime, whenreset with resume;

end foreach;

else
end if
return "Total", tbr, trau, tbtr, tubtr, tbtr2, tbtr3, tlwr, tssr, stattime, whenreset;

end procedure
document
'Procedure ratios.',
'  Calculate critical ratios BR, BTR, and RAU and return with time of and ',
'  time since stats were last reset (onstat -z).',
'Written and copyright by Art S. Kagel, 2004-2011. ',
'Permission for all reasonable use is granted without restriction. '
with listing in 'ratios.sql';
