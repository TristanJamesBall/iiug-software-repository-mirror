#!/bin/ksh
#
#	"@(#)partexp2.sh	1.1 93/02/27"
#
#	Run parts explosion Mk II

# This parts explosion produces the picking list of elementary
# components needed to build 1 unit of any particular assembly.
# It lists part names as well as part numbers.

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

SELECT "Parts unexpanded", COUNT(*)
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

DROP TABLE t1;

SELECT p1, p2, SUM(qty) qty
	FROM t0
	GROUP BY p1, p2
	INTO TEMP t1;

DROP TABLE t0;

SELECT "Parts unexpanded", COUNT(*)
	FROM t1, bom
	WHERE t1.p2 = bom.p1;

EOF

cat >$p3 <<'EOF'
SELECT t1.qty, p1.pno p1n, p1.pname p1,
		p2.pno p2n, p2.pname p2
	FROM parts p1, parts p2, t1
	WHERE t1.p1 = p1.pno
	  AND t1.p2 = p2.pno
	ORDER BY p1, qty, p2;
EOF

cat >$p4 <<'EOF'
SELECT "--", COUNT(*)
	FROM t1, bom
	WHERE t1.p2 = bom.p1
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
/^--/	{
			printf("\n");
			printf("%3s %-32s %-37s\n",
					"Qty", "Assembly", "Component");
			printf("%3s %-32s %-37s\n",
					"---", "--------", "---------");
			next;
		}
		{
			if (NF != 5)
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
				printf("%3d %-3s %-28s %-3s %-28s\n",
						$1, $2, $3, $4, $5);
			}
		}'

rm -f ${tmp}.*
