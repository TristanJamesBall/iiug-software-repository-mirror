-- @(#)pp.1.sh	1.1 93/02/27
-- @(#)Transitive closure of PP

SELECT *
	FROM pp
	INTO TEMP t1;

-- Start repeat (Cycle A)
SELECT major_p, minor_p
	FROM t1
UNION
SELECT t1.major_p, pp.minor_p
	FROM pp, t1
	WHERE t1.minor_p = pp.major_p
INTO TEMP t0;

DROP TABLE t1;

-- This count does not change when sufficient iterations have been done
SELECT "List size", COUNT(*) FROM t0;
-- End repeat (Cycle A)

-- Start repeat (Cycle B)
SELECT major_p, minor_p
	FROM t0
UNION
SELECT t0.major_p, pp.minor_p
	FROM pp, t0
	WHERE t0.minor_p = pp.major_p
INTO TEMP t1;

DROP TABLE t0;

-- This count does not change when sufficient iterations have been done
SELECT "List size", COUNT(*) FROM t1;
-- End repeat (Cycle B)

HEADINGS ON;
DELIM "\t";
SELECT * FROM t1 ORDER BY major_p, minor_p;
