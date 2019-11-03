
--  Dbspace 1 -- Chunk 1
--  EXECUTE FUNCTION TASK
 ('create dbspace', 'rootdbs', '/ids_chunks/ids_space01/bench_esql_root01.P.dbs', '1000000', '0', '2', '500', '400');

--  Dbspace 2 -- Chunk 2
EXECUTE FUNCTION TASK
 ('create dbspace', 'data01', '/ids_chunks/ids_space02/bench_esql_data01.P.dbs', '20000000', '0', '2', '100', '400');

--  Dbspace 3 -- Chunk 3
EXECUTE FUNCTION TASK
 ('create dbspace', 'data02', '/ids_chunks/ids_space03/bench_esql_data02.P.dbs', '20000000', '0', '2', '100', '200');

--  Dbspace 4 -- Chunk 4
EXECUTE FUNCTION TASK
 ('create dbspace', 'data03', '/ids_chunks/ids_space04/bench_esql_data03.P.dbs', '20000000', '0', '2', '100', '100');

--  Dbspace 5 -- Chunk 5
EXECUTE FUNCTION TASK
 ('create dbspace', 'loglog', '/ids_chunks/ids_space02/bench_esql_loglog01.P.dbs', '3000000', '0', '2', '100', '100');


--  Physical Log 
EXECUTE FUNCTION TASK
 ('alter plog', 'rootdbs', '4400000');

--  Store pre-existing logical logs information before create new logical logs         
DATABASE sysadmin;         
CREATE TABLE llog (log smallint, flags  smallint);         
INSERT INTO llog SELECT number, flags FROM sysmaster:syslogfil;

--  Logical Log 100
EXECUTE FUNCTION TASK
 ('add log', 'loglog', '5000');

--  Logical Log 101
EXECUTE FUNCTION TASK
 ('add log', 'logicallog', '15000');

--  Logical Log 102
EXECUTE FUNCTION TASK
 ('add log', 'logicallog', '15000');

--  Logical Log 103
EXECUTE FUNCTION TASK
 ('add log', 'logicallog', '15000');

--  Logical Log 104
EXECUTE FUNCTION TASK
 ('add log', 'logicallog', '15000');

--  Logical Log 105
EXECUTE FUNCTION TASK
 ('add log', 'logicallog', '15000');

--  Logical Log 106
EXECUTE FUNCTION TASK
 ('add log', 'logicallog', '15000');

--  Logical Log 107
EXECUTE FUNCTION TASK
 ('add log', 'logicallog', '15000');

--  Logical Log 108
EXECUTE FUNCTION TASK
 ('add log', 'logicallog', '15000');

--  Logical Log 109
EXECUTE FUNCTION TASK
 ('add log', 'logicallog', '15000');

--  Logical Log 110
EXECUTE FUNCTION TASK
 ('add log', 'logicallog', '15000');

--  Logical Log 111
EXECUTE FUNCTION TASK
 ('add log', 'logicallog', '15000');

--  Logical Log 112
EXECUTE FUNCTION TASK
 ('add log', 'logicallog', '15000');

--  Logical Log 113
EXECUTE FUNCTION TASK
 ('add log', 'logicallog', '15000');

--  Logical Log 114
EXECUTE FUNCTION TASK
 ('add log', 'logicallog', '15000');

--  Logical Log 115
EXECUTE FUNCTION TASK
 ('add log', 'logicallog', '15000');

--  Logical Log 116
EXECUTE FUNCTION TASK
 ('add log', 'logicallog', '15000');

--  Logical Log 117
EXECUTE FUNCTION TASK
 ('add log', 'logicallog', '15000');

--  Logical Log 118
EXECUTE FUNCTION TASK
 ('add log', 'logicallog', '15000');

--  Logical Log 119
EXECUTE FUNCTION TASK
 ('add log', 'logicallog', '15000');

--  Logical Log 120
EXECUTE FUNCTION TASK
 ('add log', 'logicallog', '15000');

--  Logical Log 121
EXECUTE FUNCTION TASK
 ('add log', 'logicallog', '15000');

--  Logical Log 122
EXECUTE FUNCTION TASK
 ('add log', 'logicallog', '15000');

--  Logical Log 123
EXECUTE FUNCTION TASK
 ('add log', 'logicallog', '15000');

--  Logical Log 124
EXECUTE FUNCTION TASK
 ('add log', 'logicallog', '15000');

--  Logical Log 125
EXECUTE FUNCTION TASK
 ('add log', 'logicallog', '15000');

--  Logical Log 126
EXECUTE FUNCTION TASK
 ('add log', 'logicallog', '15000');

--  Logical Log 127
EXECUTE FUNCTION TASK
 ('add log', 'logicallog', '15000');

--  Logical Log 128
EXECUTE FUNCTION TASK
 ('add log', 'logicallog', '15000');

--  Logical Log 129
EXECUTE FUNCTION TASK
 ('add log', 'logicallog', '15000');

--  Logical Log 130
EXECUTE FUNCTION TASK
 ('add log', 'logicallog', '15000');

--  Logical Log 131
EXECUTE FUNCTION TASK
 ('add log', 'logicallog', '15000');

--  Logical Log 132
EXECUTE FUNCTION TASK
 ('add log', 'logicallog', '15000');

--  Logical Log 133
EXECUTE FUNCTION TASK
 ('add log', 'logicallog', '15000');

--  Logical Log 134
EXECUTE FUNCTION TASK
 ('add log', 'logicallog', '15000');

--  Logical Log 135
EXECUTE FUNCTION TASK
 ('add log', 'logicallog', '15000');

--  Logical Log 136
EXECUTE FUNCTION TASK
 ('add log', 'logicallog', '15000');

--  Logical Log 137
EXECUTE FUNCTION TASK
 ('add log', 'logicallog', '15000');

--  Logical Log 138
EXECUTE FUNCTION TASK
 ('add log', 'logicallog', '15000');

--  Drop all pre-existing logical logs          
EXECUTE FUNCTION TASK
 ('checkpoint');
         
SELECT TASK ('drop log', log) FROM sysadmin:llog         
WHERE sysmaster:bitval(flags,'0x02')==0; 
         
EXECUTE FUNCTION TASK
 ('checkpoint');
         
SELECT TASK('onmode', 'l') FROM sysmaster:syslogfil         
WHERE chunk = 1 AND sysmaster:bitval(flags,'0x02')>0; 
         
EXECUTE FUNCTION TASK
 ('checkpoint'); 
         
SELECT TASK ('drop log', log) FROM sysadmin:llog         
WHERE sysmaster:bitval(flags,'0x02')==1; 
         
DROP TABLE sysadmin:llog;
