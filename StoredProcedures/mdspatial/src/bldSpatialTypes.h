/*
|| Definition File Name:
||	SpatialTypes.h
||
|| Description:
||	This file contains INFORMIX Spatial Opague Type constants, macros,
|| and type definitions.
*/
#ifndef	HDR_SpatialTypes_H
#define	HDR_SpatialTypes_H


typedef	mi_double_precision	mi_double;


/* OPAGUE SPATIAL TYPES - Informix Parser Names
 *
 * Make SURE these are the same in objects.sql
 **********************************************/
#define	XRT_SQL_SPOBJ_TYPE	"spobjt"
#define	XRT_SQL_POINT_TYPE	"point"
#define	XRT_SQL_LSEG_TYPE	"lseg"
#define	XRT_SQL_RECT_TYPE	"rect"
#define	XRT_SQL_CIRCLE_TYPE	"circle"
#define	XRT_SQL_ELLIPSE_TYPE	"ellipse"
#define	XRT_SQL_POLYGON_TYPE	"poly"
#define	XRT_SQL_POLYLINE_TYPE	"polyl"

/*	USER DEFINED OPAGUE SPATIAL TYPES
*****************************************/
#define	SPB_EPSILON	1e-6
#define	SPB_MAXDIMS	10
#define	SHAPES_ALIGN	sizeof(mi_double)
#define	MAX_SH_COORDS	64
#ifndef	TRUE
#define	TRUE	1
#endif
#ifndef	FALSE
#define	FALSE	0
#endif


/*
** Shape Enumerated Types and Structure Definitions
***************************************************/
typedef	enum
{
	headrT = 0,	/* N-d Internal Node Type */
	pointT,		/* N-d Point */
	hlsegT,		/* N-d Horiz Line Seg */
	lsegT,		/* N-d Line Segment */
	rectT,		/* N-d Rectangle */
	circleT,	/* N-d Circle (shpere) */
	ellipseT,	/* N-d Ellipse (ellipsiod) */
	polyT,		/* N-d Polygon (polyhedron) */
	polylT		/* N-d Multi-segment Line */
}
ShapeTypeEnum;

/*	Shape tag and name lookup table */
#define	XRT_NUM_TYPES	9
typedef	struct
{
	char		typeName[16];
	ShapeTypeEnum	typeEnum;
}	ShapeLookup;

static
ShapeLookup	ShapeTypes[] = 
{	{XRT_SQL_SPOBJ_TYPE,	headrT},
	{XRT_SQL_POINT_TYPE,	pointT},
	{XRT_SQL_LSEG_TYPE,	hlsegT},
	{XRT_SQL_LSEG_TYPE,	lsegT},
	{XRT_SQL_RECT_TYPE,	rectT},
	{XRT_SQL_CIRCLE_TYPE,	circleT},
	{XRT_SQL_ELLIPSE_TYPE,	ellipseT},
	{XRT_SQL_POLYGON_TYPE,	polyT},
	{XRT_SQL_POLYLINE_TYPE,	polylT}
};

typedef	struct
{
	short		tag;	/* ShapeTypeEnum - saves space */
	short		flag;	/* IFX r-tree build sleeze */
	short		nDims;	/* Num of dimensions */
	short		nEdges;	/* Num of sides (for poly types) */
}
ShapeHdr;


	/* MAX fixed-size Shape */
typedef	struct
{
	ShapeHdr	hdr;
	mi_double	data[MAX_SH_COORDS];
}
fixShape_t;

	/* Generic Shape - data[] will be allocated */
typedef	struct
{
	ShapeHdr	hdr;
	mi_double	data[1];
}
Shape_t, Point_t, LSeg_t, Rect_t, Circle_t, Ellipse_t, Poly_t, PLine_t;


/*
** Shape Intersect/Overlap Functions and Function Dispatch Table
****************************************************************/

#ifdef	__cplusplus
extern	"C"
{
#endif

	/* Spatial Precdicate Dispatch Table Definitions */
typedef	mi_boolean (*spatialPredicate)	(Shape_t *, Shape_t *);
typedef	spatialPredicate	*spPredTable;

	/* Point Intersect Functions */
mi_boolean PointXPoint		(Shape_t *obj1, Shape_t *obj2);
mi_boolean PointXLine		(Shape_t *obj1, Shape_t *obj2);
mi_boolean PointXRect		(Shape_t *obj1, Shape_t *obj2);
mi_boolean PointXCircle		(Shape_t *obj1, Shape_t *obj2);
mi_boolean PointXEllipse	(Shape_t *obj1, Shape_t *obj2);
mi_boolean PointXPoly		(Shape_t *obj1, Shape_t *obj2);
mi_boolean PointXPLine		(Shape_t *obj1, Shape_t *obj2);

	/* Line Intersect Functions */
mi_boolean LineXLine		(Shape_t *obj1, Shape_t *obj2);
mi_boolean LineXRect		(Shape_t *obj1, Shape_t *obj2);
mi_boolean LineXCircle		(Shape_t *obj1, Shape_t *obj2);
mi_boolean LineXEllipse		(Shape_t *obj1, Shape_t *obj2);
mi_boolean LineXPoly		(Shape_t *obj1, Shape_t *obj2);
mi_boolean LineXPLine		(Shape_t *obj1, Shape_t *obj2);

	/* Line Contains Functions */
mi_boolean LineILine		(Shape_t *obj1, Shape_t *obj2);
mi_boolean LineIRect		(Shape_t *obj1, Shape_t *obj2);
mi_boolean LineICircle		(Shape_t *obj1, Shape_t *obj2);
mi_boolean LineIEllipse		(Shape_t *obj1, Shape_t *obj2);
mi_boolean LineIPoly		(Shape_t *obj1, Shape_t *obj2);
mi_boolean LineIPLine		(Shape_t *obj1, Shape_t *obj2);

	/* Rect Intersect Functions */
mi_boolean RectXRect		(Shape_t *obj1, Shape_t *obj2);
mi_boolean RectXCircle		(Shape_t *obj1, Shape_t *obj2);
mi_boolean RectXEllipse		(Shape_t *obj1, Shape_t *obj2);
mi_boolean RectXPoly		(Shape_t *obj1, Shape_t *obj2);
mi_boolean RectXPLine		(Shape_t *obj1, Shape_t *obj2);

	/* Rect Contains Functions */
mi_boolean RectIRect		(Shape_t *obj1, Shape_t *obj2);
mi_boolean RectICircle		(Shape_t *obj1, Shape_t *obj2);
mi_boolean RectIEllipse		(Shape_t *obj1, Shape_t *obj2);
mi_boolean RectIPoly		(Shape_t *obj1, Shape_t *obj2);
mi_boolean RectIPLine		(Shape_t *obj1, Shape_t *obj2);

	/* Circle Intersect Functions */
mi_boolean CircleXCircle	(Shape_t *obj1, Shape_t *obj2);
mi_boolean CircleXEllipse	(Shape_t *obj1, Shape_t *obj2);
mi_boolean CircleXPoly		(Shape_t *obj1, Shape_t *obj2);
mi_boolean CircleXPLine		(Shape_t *obj1, Shape_t *obj2);

	/* Circle Contains Functions */
mi_boolean CircleIRect		(Shape_t *obj1, Shape_t *obj2);
mi_boolean CircleICircle	(Shape_t *obj1, Shape_t *obj2);
mi_boolean CircleIEllipse	(Shape_t *obj1, Shape_t *obj2);
mi_boolean CircleIPoly		(Shape_t *obj1, Shape_t *obj2);
mi_boolean CircleIPLine		(Shape_t *obj1, Shape_t *obj2);

	/* Ellipse Intersect Functions */
mi_boolean EllipseXEllipse	(Shape_t *obj1, Shape_t *obj2);
mi_boolean EllipseXPoly		(Shape_t *obj1, Shape_t *obj2);
mi_boolean EllipseXPLine	(Shape_t *obj1, Shape_t *obj2);

	/* Ellipse Contains Functions */
mi_boolean EllipseIEllipse	(Shape_t *obj1, Shape_t *obj2);
mi_boolean EllipseIPoly		(Shape_t *obj1, Shape_t *obj2);
mi_boolean EllipseIPLine	(Shape_t *obj1, Shape_t *obj2);

	/* Polygon Intersect Functions */
mi_boolean PolyXPoly		(Shape_t *obj1, Shape_t *obj2);
mi_boolean PolyXPLine		(Shape_t *obj1, Shape_t *obj2);

	/* Polygon Contains Functions */
mi_boolean PolyIPoly		(Shape_t *obj1, Shape_t *obj2);
mi_boolean PolyIPLine		(Shape_t *obj1, Shape_t *obj2);

	/* Poly-Line Intersect Functions */
mi_boolean PLineXPLine		(Shape_t *obj1, Shape_t *obj2);

	/* Poly-Line Contains Functions */
mi_boolean PLineIPLine		(Shape_t *obj1, Shape_t *obj2);


	/* Distance Functions */
mi_boolean PointWPoint		(Shape_t *pnt1, Shape_t *pnt2, mi_double dist);
mi_boolean PointWPointAng	(Shape_t *pnt1, Shape_t *pnt2, mi_double dist);
mi_boolean PointWRect		(Shape_t *pnt1, Shape_t *pnt2, mi_double dist);
mi_boolean PointWRectANg	(Shape_t *pnt1, Shape_t *pnt2, mi_double dist);

	/* MBS Computation Functions */
mi_boolean spbComputeMBR	(Shape_t *objP, Shape_t *mbrP);

	/* Dispatch Function */
mi_boolean SPPredicateDispatch	(spPredTable tab, mi_boolean commutative,
				Shape_t *obj1, Shape_t *obj2,
				MI_FPARAM *fparam);

#ifdef	__cplusplus
}
#endif

	/* Function Dispatch Tables */
static
spatialPredicate  overlapsTable[] = 
{		/* Point Predicates */
	PointXPoint,
	PointXLine,
	PointXLine,
	PointXRect,
	PointXCircle,
	PointXEllipse,
	PointXPoly,
	PointXPLine,

		/* Line Predicates (Horizontal Segment) */
	NULL,
	LineXLine,
	LineXLine,
	LineXRect,
	LineXCircle,
	LineXEllipse,
	LineXPoly,
	LineXPLine,

		/* Line Predicates */
	NULL,
	LineXLine,
	LineXLine,
	LineXRect,
	LineXCircle,
	LineXEllipse,
	LineXPoly,
	LineXPLine,

		/* Rectangle Predicates */
	NULL, NULL, NULL,
	RectXRect,
	RectXCircle,
	RectXEllipse,
	RectXPoly,
	RectXPLine,

		/* Circle Predicate */
	NULL, NULL, NULL, NULL,
	CircleXCircle,
	CircleXEllipse,
	CircleXPoly,
	CircleXPLine,

		/* Ellipse Predicates */
	NULL, NULL, NULL, NULL, NULL,
	EllipseXEllipse,
	EllipseXPoly,
	EllipseXPLine,

		/* Polygon Predicates */
	NULL, NULL, NULL, NULL, NULL, NULL,
	PolyXPoly,
	PolyXPLine,

		/* Poly-Line Predicates */
	NULL, NULL, NULL, NULL, NULL, NULL, NULL,
	PLineXPLine
};

static
spatialPredicate  containsTable[] =
{		/* Point Predicates */
	PointXPoint,
	PointXLine,
	PointXLine,
	PointXRect,
	PointXCircle,
	PointXEllipse,
	PointXPoly,
	PointXPLine,

		/* Line Predicates (Horizontal Segment) */
	NULL,
	LineILine,
	LineILine,
	LineIRect,
	LineICircle,
	LineIEllipse,
	LineIPoly,
	LineIPLine,

		/* Line Predicates */
	NULL,
	LineILine,
	LineILine,
	LineIRect,
	LineICircle,
	LineIEllipse,
	LineIPoly,
	LineIPLine,

		/* Rectangle Predicates */
	NULL, NULL, NULL,
	RectIRect,
	RectICircle,
	RectIEllipse,
	RectIPoly,
	RectIPLine,

		/* Circle Predicate */
	NULL, NULL, NULL,
	CircleIRect,
	CircleICircle,
	CircleIEllipse,
	CircleIPoly,
	CircleIPLine,

		/* Ellipse Predicates */
	NULL, NULL, NULL, NULL, NULL,
	EllipseIEllipse,
	EllipseIPoly,
	EllipseIPLine,

		/* Polygon Predicates */
	NULL, NULL, NULL, NULL, NULL, NULL,
	PolyIPoly,
	PolyIPLine,

		/* Poly-Line Predicates */
	NULL, NULL, NULL, NULL, NULL, NULL, NULL,
	PLineIPLine
};

#endif
