:	"@(#)hier2.sh	1.1 93/03/03"
#
# @(#)Query sequence to demonstrate Depth-First-Search Techniques.

# Sorting the results is a major problem!
# Given:
# RANGE h IS hierarchy
# FORALL h (h.boss < h.body)
# then: the sort can be done on the basis of body number.
#
# However, if the official body numbers are allocated arbitrarily, then
# the technique used near the bottom of this file allocates new sequence
# numbers which satisfy the criterion above.  It works, but it is very
# messy, and it could not be used in an ACE report.

cat <<'EOF' |

SELECT body b0, 0 level
	FROM hierarchy
	WHERE boss = 0
INTO TEMP t0;

-- Start inductive procedure!
SELECT t0.b0 b1, t0.b0 b0, t0.level level
	FROM t0
UNION
SELECT t0.b0, h.body, (t0.level + 1)
	FROM hierarchy h, t0
	WHERE t0.b0 = h.boss
INTO TEMP t1;

SELECT t1.b1 b2, t1.b0 b1, t1.b0, t1.level
	FROM t1
UNION
SELECT t1.b1, t1.b0, h.body, (t1.level + 1)
	FROM hierarchy h, t1
	WHERE t1.b0 = h.boss
	  AND t1.b1 != t1.b0
INTO TEMP t2;

SELECT b2 b3, b1 b2, b0 b1, b0, level
	FROM t2
UNION
SELECT b2, b1, b0, body, (level + 1) level
	FROM hierarchy h, t2
	WHERE t2.b0 = h.boss
	  AND t2.b1 != t2.b0
INTO TEMP t3;

SELECT b3 b4, b2 b3, b1 b2, b0 b1, b0, level
	FROM t3
UNION
SELECT b3, b2, b1, b0, body, (level + 1) level
	FROM hierarchy h, t3
	WHERE t3.b0 = h.boss
	  AND t3.b1 != t3.b0
INTO TEMP t4;

SELECT b4 b5, b3 b4, b2 b3, b1 b2, b0 b1, b0, level
	FROM t4
UNION
SELECT b4, b3, b2, b1, b0, body, (level + 1) level
	FROM hierarchy h, t4
	WHERE t4.b0 = h.boss
	  AND t4.b1 != t4.b0
INTO TEMP t5;

-- ********************************
-- **    The fun starts here!    **
-- ** This cannot be done in ACE **
-- ********************************
CREATE TEMP TABLE t6
(
	seq		SERIAL,
	b5		INTEGER,
	b4		INTEGER,
	b3		INTEGER,
	b2		INTEGER,
	b1		INTEGER,
	b0		INTEGER,
	level	INTEGER
);

-- Ensure that all the level 0 people have smaller numbers sequence numbers
-- than the level 1 people, etc.
INSERT INTO t6
	SELECT 0, b5, b4, b3, b2, b1, b0, level
		FROM t5
		WHERE level = 0;
INSERT INTO t6
	SELECT 0, b5, b4, b3, b2, b1, b0, level
		FROM t5
		WHERE level = 1;
INSERT INTO t6
	SELECT 0, b5, b4, b3, b2, b1, b0, level
		FROM t5
		WHERE level = 2;
INSERT INTO t6
	SELECT 0, b5, b4, b3, b2, b1, b0, level
		FROM t5
		WHERE level = 3;
INSERT INTO t6
	SELECT 0, b5, b4, b3, b2, b1, b0, level
		FROM t5
		WHERE level = 4;
INSERT INTO t6
	SELECT 0, b5, b4, b3, b2, b1, b0, level
		FROM t5
		WHERE level = 5;

-- Now, remap the body number columns to use the newly allocated
-- sequence numbers.  Note that the self-join of t6r and t6a could be
-- eliminated and t6a would supply the values labelled body and level
-- instead.  However, the supplied solution is more symmetric, and
-- performance isn't an issue when proving the technology!

SELECT	t6f.seq b5,
		t6e.seq b4,
		t6d.seq b3,
		t6c.seq b2,
		t6b.seq b1,
		t6a.seq b0,
		t6r.b0  body,
		t6r.level
	FROM
		t6	t6r,		-- Reference
		t6	t6a,		-- Self-join for b0
		t6	t6b,		-- Self-join for b1
		t6	t6c,		-- Self-join for b2
		t6	t6d,		-- Self-join for b3
		t6	t6e,		-- Self-join for b4
		t6	t6f			-- Self-join for b5
	WHERE t6r.b5 = t6f.b0
	  AND t6r.b4 = t6e.b0
	  AND t6r.b3 = t6d.b0
	  AND t6r.b2 = t6c.b0
	  AND t6r.b1 = t6b.b0
	  AND t6r.b0 = t6a.b0
INTO TEMP T7;

-- Now we can sequence the data correctly (adequately) by sorting on
-- all the re-allocated body number columns.

SELECT t7.*, h.name
	FROM t7, hierarchy h
	WHERE t7.body = h.body
	ORDER BY b5, b4, b3, b2, b1, b0;
EOF

sqlcmd -F unload -D'|' -d parts -f - >hier2.out

saceprep -q hier2 && sacego -q hier2
