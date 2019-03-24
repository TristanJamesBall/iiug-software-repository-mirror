execute procedure ifx_allow_newline('t');

-- DEBUG Functions 
create function StartTrace (lvarchar, int) returns int
	with ( not variant)
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(myStartTrace)"
	language c;
grant execute on function StartTrace (lvarchar, int) to public;


-- OPAGUE TYPE SHAPE
-- Generic Spatial Type to Which Any Shape Can be Cast
create opaque type SpObjt( internallength = variable, alignment = 8);
grant usage on type SpObjt to public;

-- Shape INPUT Function
create function ShapeIn (lvarchar) returns SpObjt
	with ( not variant)
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(MyShapeInput)"
	language c;
grant execute on function ShapeIn (lvarchar) to public;
create implicit cast ( lvarchar as SpObjt with  ShapeIn);

-- Shape OUTPUT Function
create function ShapeOut (SpObjt) returns lvarchar
	with ( not variant)
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(MyShapeOutput)"
	language c;
grant execute on function ShapeOut (SpObjt) to public;
create cast ( SpObjt as lvarchar with  ShapeOut);

-- Shape IMPORT Function
create function ShapeImpT (impexp) returns SpObjt
	with ( not variant )
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(MyShapeImpT)"
	language c;
grant execute on function ShapeImpT (impexp) to public;
create implicit cast (impexp as SpObjt with ShapeImpT);

-- Shape EXPORT Function
create function ShapeExpT (SpObjt) returns impexp
	with ( not variant )
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(MyShapeExpT)"
	language c;
grant execute on function ShapeExpT (SpObjt) to public;
create implicit cast (SpObjt as impexp with ShapeExpT);

-- Shape SEND Function
create function ShapeSend (SpObjt) returns sendrecv
	with ( not variant )
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(MyShapeSend)"
	language c;
grant execute on function ShapeSend (SpObjt) to public;
create cast (SpObjt as sendrecv with ShapeSend);

-- Shape RECEIVE Function
create function ShapeReceive (sendrecv) returns SpObjt
	with ( not variant )
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(MyShapeReceive)"
	language c;
grant execute on function ShapeReceive (sendrecv) to public;
create implicit cast (sendrecv as SpObjt with ShapeReceive);

-- Shape COMPARE Function
create function Compare (SpObjt, SpObjt) returns integer
	with ( not variant)
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(spbCompare)"
	language c;
grant execute on function Compare (SpObjt, SpObjt) to public;


-- OPAGUE TYPE POINT
create opaque type Point( internallength = variable, alignment = 8);
grant usage on type Point to public;

-- Point INPUT Function
create function PointIn (lvarchar) returns Point
	with ( not variant)
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(MyShapeInput)"
	language c;
grant execute on function PointIn (lvarchar) to public;
create implicit cast ( lvarchar as Point with  PointIn);

-- Point OUTPUT Function
create function PointOut (Point) returns lvarchar
	with ( not variant)
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(MyShapeOutput)"
	language c;
grant execute on function PointOut (Point) to public;
create cast ( Point as lvarchar with  PointOut);

-- Point IMPORT Function
create function PointImpT (impexp) returns Point
	with ( not variant )
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(MyShapeImpT)"
	language c;
grant execute on function PointImpT (impexp) to public;
create implicit cast (impexp as Point with PointImpT);

-- Point EXPORT Function
create function PointExpT (Point) returns impexp
	with ( not variant )
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(MyShapeExpT)"
	language c;
grant execute on function PointExpT (Point) to public;
create implicit cast (Point as impexp with PointExpT);

-- Point SEND Function
create function PointSend (Point) returns sendrecv
	with ( not variant )
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(MyShapeSend)"
	language c;
grant execute on function PointSend (Point) to public;
create cast (Point as sendrecv with PointSend);

-- Point RECEIVE Function
create function PointReceive (sendrecv) returns Point
	with ( not variant )
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(MyShapeReceive)"
	language c;
grant execute on function PointReceive (sendrecv) to public;
create implicit cast (sendrecv as Point with PointReceive);

-- Point Constructor Functions
create function MakePoint (lvarchar) returns Point
	with ( not variant )
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(xrtMakePointFromText)"
	language c;
grant execute on function MakePoint (lvarchar) to public;

create implicit cast (Point as SpObjt);


-- OPAGUE TYPE LINE SEGMENT
create opaque type LSeg( internallength = variable, alignment = 8);
grant usage on type LSeg to public;

-- LSeg INPUT Function
create function LSegIn (lvarchar) returns LSeg
	with ( not variant)
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(MyShapeInput)"
	language c;
grant execute on function LSegIn (lvarchar) to public;
create implicit cast ( lvarchar as LSeg with  LSegIn);

-- LSeg OUTPUT Function
create function LSegOut (LSeg) returns lvarchar
	with ( not variant)
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(MyShapeOutput)"
	language c;
grant execute on function LSegOut (LSeg) to public;
create cast ( LSeg as lvarchar with  LSegOut);

-- LSeg IMPORT Function
create function LSegImpT (impexp) returns LSeg
	with ( not variant )
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(MyShapeImpT)"
	language c;
grant execute on function LSegImpT (impexp) to public;
create implicit cast (impexp as LSeg with LSegImpT);

-- LSeg EXPORT Function
create function LSegExpT (LSeg) returns impexp
	with ( not variant )
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(MyShapeExpT)"
	language c;
grant execute on function LSegExpT (LSeg) to public;
create implicit cast (LSeg as impexp with LSegExpT);

-- LSeg SEND Function
create function LSegSend (LSeg) returns sendrecv
	with ( not variant )
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(MyShapeSend)"
	language c;
grant execute on function LSegSend (LSeg) to public;
create cast (LSeg as sendrecv with LSegSend);

-- LSeg RECEIVE Function
create function LSegReceive (sendrecv) returns LSeg
	with ( not variant )
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(MyShapeReceive)"
	language c;
grant execute on function LSegReceive (sendrecv) to public;
create implicit cast (sendrecv as Lseg with LSegReceive);

-- LSeg Constructor Functions
create function MakeLSeg (lvarchar) returns LSeg
	with ( not variant )
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(xrtMakeLSegFromText)"
	language c;
grant execute on function MakeLSeg (lvarchar) to public;

create function MakeLSeg (Point, Point) returns LSeg
	with ( not variant)
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(xrtMakeLSegFromPoints)"
	language c;
grant execute on function MakeLSeg (Point, Point) to public;

create implicit cast (LSeg as SpObjt);


-- OPAGUE TYPE CIRCLE
create opaque type Circle( internallength = variable, alignment = 8);
grant usage on type Circle to public;

-- Circle INPUT Function
create function CircleIn (lvarchar) returns Circle
	with ( not variant)
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(MyShapeInput)"
	language c;
grant execute on function CircleIn (lvarchar) to public;
create implicit cast ( lvarchar as Circle with  CircleIn);

-- Circle OUTPUT Function
create function CircleOut (Circle) returns lvarchar
	with ( not variant)
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(MyShapeOutput)"
	language c;
grant execute on function CircleOut (Circle) to public;
create cast ( Circle as lvarchar with  CircleOut);
create implicit cast (Circle as SpObjt);

-- Circle IMPORT Function
create function CircleImpT (impexp) returns Circle
	with ( not variant )
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(MyShapeImpT)"
	language c;
grant execute on function CircleImpT (impexp) to public;
create implicit cast (impexp as Circle with CircleImpT);

-- Circle EXPORT Function
create function CircleExpT (Circle) returns impexp
	with ( not variant )
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(MyShapeExpT)"
	language c;
grant execute on function CircleExpT (Circle) to public;
create implicit cast (Circle as impexp with CircleExpT);

-- Circle SEND Function
create function CircleSend (Circle) returns sendrecv
	with ( not variant )
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(MyShapeSend)"
	language c;
grant execute on function CircleSend (Circle) to public;
create cast (Circle as sendrecv with CircleSend);

-- Circle RECEIVE Function
create function CircleReceive (sendrecv) returns Circle
	with ( not variant )
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(MyShapeReceive)"
	language c;
grant execute on function CircleReceive (sendrecv) to public;
create implicit cast (sendrecv as Circle with CircleReceive);

-- Circle Constructor Functions
create function MakeCircle (lvarchar) returns Circle
	with (not variant)
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(xrtMakeCircleFromText)"
	language c;
grant execute on function MakeCircle (lvarchar) to public;


-- OPAGUE TYPE RECT
create opaque type Rect( internallength = variable, alignment = 8);
grant usage on type Rect to public;

-- Rect INPUT Function
create function RectIn (lvarchar) returns Rect
	with ( not variant)
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(MyShapeInput)"
	language c;
grant execute on function RectIn (lvarchar) to public;
create implicit cast ( lvarchar as Rect with  RectIn);

-- Rect OUTPUT Function
create function RectOut (Rect) returns lvarchar
	with ( not variant)
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(MyShapeOutput)"
	language c;
grant execute on function RectOut (Rect) to public;
create cast ( Rect as lvarchar with  RectOut);

-- Rect IMPORT Function
create function RectImpT (impexp) returns Rect
	with ( not variant )
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(MyShapeImpT)"
	language c;
grant execute on function RectImpT (impexp) to public;
create implicit cast (impexp as Rect with RectImpT);

-- Rect EXPORT Function
create function RectExpT (Rect) returns impexp
	with ( not variant )
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(MyShapeExpT)"
	language c;
grant execute on function RectExpT (Rect) to public;
create implicit cast (Rect as impexp with RectExpT);

-- Rect SEND Function
create function RectSend (Rect) returns sendrecv
	with ( not variant )
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(MyShapeSend)"
	language c;
grant execute on function RectSend (Rect) to public;
create cast (Rect as sendrecv with RectSend);

-- Rect RECEIVE Function
create function RectReceive (sendrecv) returns Rect
	with ( not variant )
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(MyShapeReceive)"
	language c;
grant execute on function RectReceive (sendrecv) to public;
create implicit cast (sendrecv as Rect with RectReceive);

-- Rect Constructor Functions
create function MakeRect (lvarchar) returns Rect
	with ( not variant)
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(xrtMakeRectFromText)"
	language c;
grant execute on function MakeRect (lvarchar) to public;

create function MakeRect (Point, Point) returns Rect
	with ( not variant)
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(xrtMakeRectFromPoints)"
	language c;
grant execute on function MakeRect (Point, Point) to public;

create implicit cast (Rect as SpObjt);


-- OPAGUE TYPE POLYGON
create opaque type Poly( internallength = variable, alignment = 8);
grant usage on type Poly to public;

-- Poly INPUT Function
create function PolyIn (lvarchar) returns Poly
	with ( not variant)
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(MyShapeInput)"
	language c;
grant execute on function PolyIn (lvarchar) to public;
create implicit cast ( lvarchar as Poly with  PolyIn);

-- Poly OUTPUT Function
create function PolyOut (Poly) returns lvarchar
	with ( not variant)
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(MyShapeOutput)"
	language c;
grant execute on function PolyOut (Poly) to public;
create cast ( Poly as lvarchar with  PolyOut);

-- Poly IMPORT Function
create function PolyImpT (impexp) returns Poly
	with ( not variant )
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(MyShapeImpT)"
	language c;
grant execute on function PolyImpT (impexp) to public;
create implicit cast (impexp as Poly with PolyImpT);

-- Poly EXPORT Function
create function PolyExpT (Poly) returns impexp
	with ( not variant )
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(MyShapeExpT)"
	language c;
grant execute on function PolyExpT (Poly) to public;
create implicit cast (Poly as impexp with PolyExpT);

-- Poly SEND Function
create function PolySend (Poly) returns sendrecv
	with ( not variant )
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(MyShapeSend)"
	language c;
grant execute on function PolySend (Poly) to public;
create cast (Poly as sendrecv with PolySend);

-- Poly RECEIVE Function
create function PolyReceive (sendrecv) returns Poly
	with ( not variant )
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(MyShapeReceive)"
	language c;
grant execute on function PolyReceive (sendrecv) to public;
create implicit cast (sendrecv as Poly with PolyReceive);

-- Poly Constructor Functions
create function MakePoly (lvarchar) returns Poly
	with ( not variant)
	external name "$INFORMIXDIR/extend/MdSpatial.1.0/MdSpatial.bld(xrtMakePolyFromText)"
	language c;
grant execute on function MakePoly (lvarchar) to public;

create implicit cast (Poly as SpObjt);

