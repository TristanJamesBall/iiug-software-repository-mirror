#!/bin/ksh
#
#	"@(#)partexp4.sh	1.1 93/02/27"
#
#	Run parts explosion Mk II

# This parts explosion produces the picking list of components needed
# to build 1 unit of any particular assembly, but the list is layered
# so that you get the information about the components needed for the
# assemblies at each level, and a record of which sub-assembly each
# set of components is destined for.

tmp=${TMPDIR:-/tmp}/mk2.$$
trap "rm -f ${tmp}.*; exit 1" 1 2 3 13 15
p1=${tmp}.1
p2=${tmp}.2
p3=${tmp}.3
p4=${tmp}.4
p5=${tmp}.5

cat >$p1 <<'EOF'
SELECT p1, p1 expof, p2, qty, 1 level
	FROM bom
	INTO TEMP t1;

SELECT "Parts unexpanded", COUNT(*)
	FROM t1, bom
	WHERE t1.p2 = bom.p1
	  AND t1.level = (SELECT MAX(level) FROM t1);
EOF

cat >$p2 <<'EOF'
SELECT p1, expof, p2, qty, level
	FROM t1
UNION ALL
SELECT t1.p1, t1.p2 expof, bom.p2, SUM(bom.qty * t1.qty) qty, t1.level + 1 level
	FROM bom, t1
	WHERE t1.p2 = bom.p1
	  AND level = (SELECT MAX(level) FROM t1)
	GROUP BY 1, 2, 3, 5
INTO TEMP t0;

DELETE FROM t1;

INSERT INTO t1
	SELECT p1, expof, p2, SUM(qty) qty, level
		FROM t0
		GROUP BY p1, expof, p2, level;

DROP TABLE t0;

UPDATE STATISTICS FOR TABLE t1;

SELECT "Parts unexpanded", COUNT(*)
	FROM t1, bom
	WHERE t1.p2 = bom.p1
	  AND t1.level = (SELECT MAX(level) FROM t1);
EOF

cat >$p3 <<'EOF'
SELECT t1.qty, p1.pno p1n, p1.pname p1,
		p2.pno p2n, p2.pname p2, t1.level, t1.expof
	FROM parts p1, parts p2, t1
	WHERE t1.p1 = p1.pno
	  AND t1.p2 = p2.pno
	ORDER BY p1, level, expof, qty, p2;
EOF

cat >$p4 <<'EOF'
SELECT "--", COUNT(*)
	FROM t1, bom
	WHERE t1.p2 = bom.p1
	  AND t1.level = (SELECT MAX(level) FROM t1);
EOF

iterations="-e 'SET EXPLAIN ON'"
iterations=""
((i=1))
while ((i<10))
do
	{
	echo "\nLevel $i"
	eval sqlcmd "-D'	'" -d parts $p1 $iterations $p4 $p3
	} >$p5
	grep "^--[ 	]*0$" $p5 >/dev/null && cat $p5 && break
	iterations="$iterations $p2"
	((i=i+1))
done |

awk -F'	' '#
/^--/	{
			printf("\n");
			printf("%3s %3s %-32s %-37s\n",
					"Lvl", "Qty", "Assembly", "Component");
			printf("%3s %3s %-32s %-37s\n",
					"---", "---", "--------", "---------");
			next;
		}
		{
			if (NF != 7)
				print;
			else
			{
				if ($2 != old)
				{
					print "";
					old = $2;
				}
				else
				{
					$2 = "";
					$3 = "";
				}
				printf("%3d %3d %-3s %-28s %-3s %-3s %-28s\n",
						$6, $1, $2, $3, $7, $4, $5);
			}
		}'

rm -f ${tmp}.*
