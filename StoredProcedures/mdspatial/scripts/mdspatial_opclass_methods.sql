-- Spatial Methods for Multi-D Spatial Types
--(for use w/ builtin R-tree)

---- SPATIAL PREDICATES
---- =======================================================================

--- First Define the 4 Builtin R-tree Strategy Functions
--- (create signatures for subtypes if input method will be invoked)

-- OVERLAPS Strategy
create function Overlap(SpObjt, SpObjt)
	returns boolean
	with ( not variant)
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(spbOverlaps)"
	language c;
grant execute on function Overlap(SpObjt, SpObjt) to public;

create function Overlap(Point, Point)
	returns boolean
	with ( not variant)
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(spbOverlaps)"
	language c;
grant execute on function Overlap(Point, Point) to public;

create function Overlap(LSeg, LSeg)
	returns boolean
	with ( not variant)
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(spbOverlaps)"
	language c;
grant execute on function Overlap(LSeg, LSeg) to public;

create function Overlap(Circle, Circle)
	returns boolean
	with ( not variant)
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(spbOverlaps)"
	language c;
grant execute on function Overlap(Circle, Circle) to public;

create function Overlap(Rect, Rect)
	returns boolean
	with ( not variant)
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(spbOverlaps)"
	language c;
grant execute on function Overlap(Rect, Rect) to public;

create function Overlap(Poly, Poly)
	returns boolean
	with ( not variant)
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(spbOverlaps)"
	language c;
grant execute on function Overlap(Poly, Poly) to public;


-- EQUALS Strategy
create function Equal(SpObjt, SpObjt)
	returns boolean
	with ( not variant)
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(spbEquals)"
	language c;
grant execute on function Equal(SpObjt, SpObjt) to public;

create function Equal(Point, Point)
	returns boolean
	with ( not variant)
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(spbEquals)"
	language c;
grant execute on function Equal(Point, Point) to public;

create function Equal(LSeg, LSeg)
	returns boolean
	with ( not variant)
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(spbEquals)"
	language c;
grant execute on function Equal(LSeg, LSeg) to public;

create function Equal(Rect, Rect)
	returns boolean
	with ( not variant)
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(spbEquals)"
	language c;
grant execute on function Equal(Rect, Rect) to public;

create function Equal(Poly, Poly)
	returns boolean
	with ( not variant)
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(spbEquals)"
	language c;
grant execute on function Equal(Poly, Poly) to public;


-- CONTAINS Strategy
create function Contains(SpObjt, SpObjt)
	returns boolean
	with
	(
		commutator = Within,
		not variant
	)
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(spbContains)"
	language c;
grant execute on function Contains(SpObjt, SpObjt) to public;

create function Contains(Point, Point)
	returns boolean
	with
	(
		commutator = Within,
		not variant
	)
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(spbContains)"
	language c;
grant execute on function Contains(Point, Point) to public;

create function Contains(LSeg, LSeg)
	returns boolean
	with
	(
		commutator = Within,
		not variant
	)
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(spbContains)"
	language c;
grant execute on function Contains(LSeg, LSeg) to public;

create function Contains(Rect, Rect)
	returns boolean
	with
	(
		commutator = Within,
		not variant
	)
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(spbContains)"
	language c;
grant execute on function Contains(Rect, Rect) to public;

create function Contains(Poly, Poly)
	returns boolean
	with
	(
		commutator = Within,
		not variant
	)
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(spbContains)"
	language c;
grant execute on function Contains(Poly, Poly) to public;


-- WITHIN Strategy
create function Within(SpObjt, SpObjt)
	returns boolean
	with
	(
		commutator = Contains,
		not variant
	)
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(spbWithin)"
	language c;
grant execute on function Within(SpObjt, SpObjt) to public;

create function Within(Point, Point)
	returns boolean
	with
	(
		commutator = Contains,
		not variant
	)
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(spbWithin)"
	language c;
grant execute on function Within(Point, Point) to public;

create function Within(LSeg, LSeg)
	returns boolean
	with
	(
		commutator = Contains,
		not variant
	)
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(spbWithin)"
	language c;
grant execute on function Within(LSeg, LSeg) to public;

create function Within(Rect, Rect)
	returns boolean
	with
	(
		commutator = Contains,
		not variant
	)
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(spbWithin)"
	language c;
grant execute on function Within(Rect, Rect) to public;

create function Within(Poly, Poly)
	returns boolean
	with
	(
		commutator = Contains,
		not variant
	)
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(spbWithin)"
	language c;
grant execute on function Within(Poly, Poly) to public;


-- NEAREST Predicate
create function Nearest(SpObjt, Point)
	returns boolean
	with ( not variant)
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(spbNearest)"
	language c;
grant execute on function Nearest(SpObjt, Point) to public;

-- KNABORS Predicate
create function KNabors(integer, SpObjt)
	returns boolean
	with ( not variant)
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(spbKNabors)"
	language c;
grant execute on function KNabors(integer, SpObjt)  to public;



---- SPATIAL INDEX SUPPORT FUNCTIONS
---- ========================================================================

--- Define the 3 Builtin R-tree Support Functions
--- NOTE:  SUPPORT Function Definitions MUST EXIST for ALL TYPES

-- SPATIAL OBJECT Support Functions
create function Union(SpObjt, SpObjt, SpObjt)
	returns integer
	with ( not variant)
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(spbUnion)"
	language c;
grant execute on function Union(SpObjt, SpObjt, SpObjt) to public;


create function Size(SpObjt, double precision)
	returns integer
	with ( not variant)
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(spbSize)"
	language c;
grant execute on function Size(SpObjt, double precision) to public;


create function Inter(SpObjt, SpObjt, SpObjt)
	returns integer
	with ( not variant)
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(spbInter)"
	language c;
grant execute on function Inter(SpObjt, SpObjt, SpObjt) to public;


-- POINT  Support Functions
create function Union(Point, Point, Point)
	returns integer
	with ( not variant)
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(spbUnion)"
	language c;
grant execute on function Union(Point, Point, Point) to public;


create function Size(Point, double precision)
	returns integer
	with ( not variant)
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(spbSize)"
	language c;
grant execute on function Size(Point, double precision) to public;


create function Inter(Point, Point, Point)
	returns integer
	with ( not variant)
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(spbInter)"
	language c;
grant execute on function Inter(Point, Point, Point) to public;


-- SEGMENT  Support Functions
create function Union(LSeg, LSeg, LSeg)
	returns integer
	with ( not variant)
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(spbUnion)"
	language c;
grant execute on function Union(LSeg, LSeg, LSeg) to public;


create function Size(LSeg, double precision)
	returns integer
	with ( not variant)
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(spbSize)"
	language c;
grant execute on function Size(LSeg, double precision) to public;


create function Inter(LSeg, LSeg, LSeg)
	returns integer
	with ( not variant)
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(spbInter)"
	language c;
grant execute on function Inter(LSeg, LSeg, LSeg) to public;


-- RECT Support Functions
create function Union(Rect, Rect, Rect)
	returns integer
	with ( not variant)
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(spbUnion)"
	language c;
grant execute on function Union(Rect, Rect, Rect) to public;


create function Size(Rect, double precision)
	returns integer
	with ( not variant)
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(spbSize)"
	language c;
grant execute on function Size(Rect, double precision) to public;


create function Inter(Rect, Rect, Rect)
	returns integer
	with ( not variant)
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(spbInter)"
	language c;
grant execute on function Inter(Rect, Rect, Rect) to public;


-- POLY Support Functions
create function Union(Poly, Poly, Poly)
	returns integer
	with ( not variant)
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(spbUnion)"
	language c;
grant execute on function Union(Poly, Poly, Poly) to public;


create function Size(Poly, double precision)
	returns integer
	with ( not variant)
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(spbSize)"
	language c;
grant execute on function Size(Poly, double precision) to public;


create function Inter(Poly, Poly, Poly)
	returns integer
	with ( not variant)
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(spbInter)"
	language c;
grant execute on function Inter(Poly, Poly, Poly) to public;


--- Finally, Define the R-tree Operator Class for the Spatial Opague Type
create opclass shapet_ops for rtree
	strategies (overlap, equal, contains, within)
	support(union, size, inter);
