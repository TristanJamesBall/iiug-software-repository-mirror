select first 30 
s.hostname,s.username,s.feprogram,s.sid,s.pid,p.isreads,p.iswrites,p.isrewrites,p.isdeletes,p.iscommits,p.isrollbacks,p.seqscans,p.pagreads,p.pagwrites,p.max_sortdiskspace,
s.is_wlock,s.is_wckpt,s.is_wbuff,s.is_wlatch,s.is_wlogbuf
from syssesprof p,
syssessions s
where p.sid = s.sid
and pid != 0
order by 6 desc
