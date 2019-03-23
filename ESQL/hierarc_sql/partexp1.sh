#!/bin/ksh
#
#	"@(#)partexp1.sh	1.1 93/02/27"
#
#	Run parts explosion.

# This parts explosion produces the picking list of elementary
# components needed to build 1 unit of any particular assembly.

tmp=${TMPDIR:-/tmp}/mk2.$$
trap "rm -f ${tmp}.*; exit 1" 1 2 3 13 15
p1=${tmp}.1
p2=${tmp}.2
p3=${tmp}.3
p4=${tmp}.4
p5=${tmp}.5

cat >$p1 <<'EOF'
SELECT *
	FROM bom
	INTO TEMP t1;

SELECT "Number of parts not expanded", COUNT(*)
	FROM t1, bom
	WHERE t1.p2 = bom.p1;
EOF

cat >$p2 <<'EOF'
SELECT p1, p2, qty
	FROM t1
	WHERE p2 NOT IN (SELECT p1 FROM bom)
UNION ALL
SELECT t1.p1, bom.p2, SUM(bom.qty * t1.qty) qty
	FROM bom, t1
	WHERE t1.p2 = bom.p1
	GROUP BY 1, 2
INTO TEMP t0;

DELETE FROM t1;

INSERT INTO t1
	SELECT p1, p2, SUM(qty) qty
		FROM t0
		GROUP BY p1, p2;

DROP TABLE t0;

SELECT "Number of parts not expanded", COUNT(*)
	FROM t1, bom
	WHERE t1.p2 = bom.p1;
EOF

cat >$p3 <<'EOF'
SELECT t1.qty, p1.pname p1, p2.pname p2
	FROM parts p1, parts p2, t1
	WHERE t1.p1 = p1.pno
	  AND t1.p2 = p2.pno
	ORDER BY p1, qty;
EOF

cat >$p4 <<'EOF'
SELECT "--", COUNT(*)
	FROM t1, bom
	WHERE t1.p2 = bom.p1;
EOF

iterations="-e 'SET EXPLAIN ON'"
iterations=""
((i=1))
while ((i<10))
do
	echo "`date`: Level $i"
	{
	echo "\nLevel $i"
	eval sqlcmd "-D'	'" -d parts $p1 $iterations $p4 $p3
	} >$p5
	grep "^--[ 	]*0$" $p5 >/dev/null && break
	iterations="$iterations $p2"
	((i=i+1))
done
echo "`date`: Done"

cat $p5 |
awk -F'	' '#
/^--/	{ next; }
		{
			if (NF != 3)
				print;
			else
			{
				if ($2 != old)
				{
					print "";
					old = $2;
				}
				printf("%4d  %-32s %-32s\n", $1, $2, $3);
			}
		}'

rm -f ${tmp}.*
