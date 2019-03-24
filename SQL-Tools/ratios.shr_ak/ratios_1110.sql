{
   Version of the ratios procedure that works with IDS 11.10 
   (may also work with 10.00 and works with 11.50+ but its a bit slower than the one in ratios.sql).
}

drop procedure ratios;
create procedure ratios()
returning char(10) AS which, decimal(20,2) AS BR, decimal(20,2) AS RAU, decimal(20,2) AS BTR, decimal(20,2) AS UBTR,
	decimal(20,2) AS BTR2, decimal(20,2) AS BTR3,
	decimal(20,2) AS LWR, decimal(20,2) AS SSR,
	interval hour(5) to second AS since_reset, datetime year to second AS reset_time;

define pagreads, bufwrites, buffwts, buffers, rapgs_used, btradata,
	btraidx, dpra, stathrs, usedbuffs decimal(20,2);
define br, ubtr, btr, rau decimal(20,2);
define lruwrites, chunkwrites, fgwrites, iswrites, isrewrites, isdeletes decimal(20,2);
define stattime interval hour(5) to second;
define stattemp interval day(3) to second;
define statsecs interval second(9) to second;
define whenreset datetime year to second;
define lname char(13);
define tempstr char(12);
define lvalue, resettime, tempint decimal(20,0);
define pagsz int;
define bufstr char(10);
define seqscans, isopens, lockreqs, lockwts decimal(20,0);

-- trace on;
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

select cf_effective
into buffers
from sysconfig 
where cf_name = 'BUFFERS';

if (pagreads + bufwrites) > 0 then
    let br = ((buffwts * 100.00) / (pagreads + bufwrites));
else
    let br = 0.00;
end if
if (btradata + btraidx + dpra) > 0 then
    let rau = ((rapgs_used * 100) / (btradata + btraidx + dpra));
else
    let rau = 100.00;
end if
if buffers > 0 and stathrs > 0 then
    let btr = (((pagreads + bufwrites) / buffers) / stathrs);
else
    let btr = 0;
end if
if usedbuffs > 0 and stathrs > 0 then
    let ubtr = (((pagreads + bufwrites) / usedbuffs) / stathrs);
else
    let ubtr = 0;
end if

-- trace off;
return "Total", br, rau, btr, ubtr, 0.00, 0.00, 0.00, 0.00, stattime, whenreset with resume;

foreach
	select a.bufsize, a.nbuffs
	into pagsz, buffers
	from sysbufpool AS a
	order by 1

    if (pagsz / 1024) =  2 then
    	 select value
	 into buffwts
	 from sysbufprofile
	 where name = 'bufwaits_2K';
    	 select value
	 into pagreads
	 from sysbufprofile
	 where name = 'pagreads_2K';
    	 select value
	 into bufwrites
	 from sysbufprofile
	 where name = 'bufwrites_2K';

    elif (pagsz / 1024) =  4 then
    	 select value
	 into buffwts
	 from sysbufprofile
	 where name = 'bufwaits_4K';
    	 select value
	 into pagreads
	 from sysbufprofile
	 where name = 'pagreads_4K';
    	 select value
	 into bufwrites
	 from sysbufprofile
	 where name = 'bufwrites_4K';

    elif (pagsz / 1024) =  8 then
    	 select value
	 into buffwts
	 from sysbufprofile
	 where name = 'bufwaits_8K';
    	 select value
	 into pagreads
	 from sysbufprofile
	 where name = 'pagreads_8K';
    	 select value
	 into bufwrites
	 from sysbufprofile
	 where name = 'bufwrites_8K';

    elif (pagsz / 1024) =  10 then
    	 select value
	 into buffwts
	 from sysbufprofile
	 where name = 'bufwaits_10K';
    	 select value
	 into pagreads
	 from sysbufprofile
	 where name = 'pagreads_10K';
    	 select value
	 into bufwrites
	 from sysbufprofile
	 where name = 'bufwrites_10K';

    elif (pagsz / 1024) =  12 then
    	 select value
	 into buffwts
	 from sysbufprofile
	 where name = 'bufwaits_12K';
    	 select value
	 into pagreads
	 from sysbufprofile
	 where name = 'pagreads_12K';
    	 select value
	 into bufwrites
	 from sysbufprofile
	 where name = 'bufwrites_12K';

    elif (pagsz / 1024) =  14 then
    	 select value
	 into buffwts
	 from sysbufprofile
	 where name = 'bufwaits_14K';
    	 select value
	 into pagreads
	 from sysbufprofile
	 where name = 'pagreads_14K';
    	 select value
	 into bufwrites
	 from sysbufprofile
	 where name = 'bufwrites_14K';

    elif (pagsz / 1024) =  16 then
    	 select value
	 into buffwts
	 from sysbufprofile
	 where name = 'bufwaits_16K';
    	 select value
	 into pagreads
	 from sysbufprofile
	 where name = 'pagreads_16K';
    	 select value
	 into bufwrites
	 from sysbufprofile
	 where name = 'bufwrites_16K';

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

    LET bufstr = (pagsz / 1024)::INT || 'K';
    LET rau = -1;
    LET ubtr = -1;

    return bufstr, br, rau, btr, ubtr, 0.00, 0.00, 0.00, 0.00, stattime, whenreset with resume;

end foreach;

end procedure
document
'Procedure ratios.',
'  Calculate critical ratios BR, BTR, and RAU and return with time of and ',
'  time since stats were last reset (onstat -z).',
'Written and copyright by Art S. Kagel, 2004-2011. ',
'Permission for all reasonable use is granted without restriction. '
with listing in 'ratios.sql';
