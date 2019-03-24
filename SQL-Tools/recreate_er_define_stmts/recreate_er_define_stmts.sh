dbaccess syscdr <<! 2>/dev/null
UNLOAD TO unformatted_cdr_defines.unl
SELECT "cdr define repl " ||

-- Conflict Resolution
	"-C ignore " ||	

-- Execution Frequency
	CASE 
	WHEN freqtype = "C" THEN "-i"
	WHEN freqtype = "I" THEN "-e " || NVL(f.min + f.hour * 60 + f.day * 24 * 60, 0)
	WHEN freqtype = "T" THEN "-a " || NVL(f.hour, 0) || ":" || CASE WHEN NVL(f.min, 0) < 10 THEN "0" || NVL(f.min,0) ELSE "" || f.min END
	END || 

-- Flags parameters
	CASE WHEN BITAND(r.flags, 256) != 0 THEN " -S trans " ELSE " -S row " END ||		-- 0x00000100	Scope
	CASE WHEN BITAND(r.flags, 1024) != 0 THEN " -R y " ELSE " -R n " END ||			-- 0x00000400	RIS 
	CASE WHEN BITAND(r.flags, 2048) != 0 THEN " -A y " ELSE " -A n " END ||			-- 0x00000800	ATS
	CASE WHEN BITAND(r.flags, 4096) != 0 THEN " -T y " ELSE " -T n " END ||			-- 0x00001000	Triggers
	CASE WHEN BITAND(r.flags, 67108864) != 0 THEN " -D y " ELSE " -D n " END ||		-- 0x04000000	Ignore Deletes
	CASE WHEN BITAND(r.flags, 268435456) != 0 THEN " -f y " ELSE " -f n " END ||		-- 0x10000000	Full Row Updates

-- Replicate Names
	r.repname ||

-- Primary server
	(SELECT ' "' || p3.partmode || " " || p3.db || "@" || h3.name || ":" || p3.owner || "." || p3.table || '" "' || selecstmt || '"'
        FROM partdef p3, hostdef h3
        WHERE p3.repid = p.repid
	AND p3.partmode = "P"
        AND h3.servid = p3.servid
	) ||

-- Recipient servers
    	' "' || 
	SUBSTR(REPLACE(REPLACE(REPLACE(
	MULTISET(
	SELECT p2.partmode || " " || p2.db || "@" || h2.name || ":" || p2.owner || "." || p2.table || '" "' || selecstmt
	FROM partdef p2, hostdef h2
	WHERE p2.repid = p.repid
	AND p2.partmode = "R"
	AND h2.servid = p2.servid
	)::LVARCHAR
	,"'),ROW('", '"  "'  ),"','", '" "'), "')}", '"') ,  15)

FROM 
	repdef r,
        partdef p,
        hostdef h,
        OUTER freqdef f
WHERE 	r.repid = p.repid
AND 	r.repid = f.repid
AND 	h.servid = p.servid
;
!

cat unformatted_cdr_defines.unl | sed -e 's/ "P/ \\\n"P/' | sed -e 's/ "R/ \\\n"R/g'| sed -e 's/|/\n\n/' >formatted_cdr_defines
cat formatted_cdr_defines
