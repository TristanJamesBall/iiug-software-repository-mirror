/*
** Module Name:
**      bldSpatialXConv.c
**
** Description:
**      This module contains INFORMIX Spatial DataBlade Type Comparison
** functions.
**
** Notes:
**	This module contains OPS(Shape_t, Shape_t) functions that compare
** R-tree "leaf level" spatial objects.  These functions are called by
** both INFORMIX (internal) and external Spatial Methods.
**
** Functions:
**		Spatial Predicate Dispatch Function
**	mi_boolean SPPredicateDispatch(spPredTable tab, mi_boolean commutes,
**			Shape_t *obj1, Shape_t *obj2, MI_FPARAM *fparam)
**
**		Point Intersect Functions
**	mi_boolean PointXPoint		(Shape_t *obj1, Shape_t *obj2)
**	mi_boolean PointXLine		(Shape_t *obj1, Shape_t *obj2)
**	mi_boolean PointXRect		(Shape_t *obj1, Shape_t *obj2)
**	mi_boolean PointXCircle		(Shape_t *obj1, Shape_t *obj2)
**	mi_boolean PointXEllipse	(Shape_t *obj1, Shape_t *obj2)
**	mi_boolean PointXPoly		(Shape_t *obj1, Shape_t *obj2)
**	mi_boolean PointXPLine		(Shape_t *obj1, Shape_t *obj2)
**
**		Line Intersect Functions
**	mi_boolean LineXLine		(Shape_t *obj1, Shape_t *obj2)
**	mi_boolean LineXRect		(Shape_t *obj1, Shape_t *obj2)
**	mi_boolean LineXCircle		(Shape_t *obj1, Shape_t *obj2)
**	mi_boolean LineXEllipse		(Shape_t *obj1, Shape_t *obj2)
**	mi_boolean LineXPoly		(Shape_t *obj1, Shape_t *obj2)
**	mi_boolean LineXPLine		(Shape_t *obj1, Shape_t *obj2)
**	
**		Line Contains Functions
**	mi_boolean LineILine		(Shape_t *obj1, Shape_t *obj2)
**	mi_boolean LineIRect		(Shape_t *obj1, Shape_t *obj2)
**	mi_boolean LineICircle		(Shape_t *obj1, Shape_t *obj2)
**	mi_boolean LineIEllipse		(Shape_t *obj1, Shape_t *obj2)
**	mi_boolean LineIPoly		(Shape_t *obj1, Shape_t *obj2)
**	mi_boolean LineIPLine		(Shape_t *obj1, Shape_t *obj2)
**	
**		Rect Intersect Functions
**	mi_boolean RectXRect		(Shape_t *obj1, Shape_t *obj2)
**	mi_boolean RectXCircle		(Shape_t *obj1, Shape_t *obj2)
**	mi_boolean RectXEllipse		(Shape_t *obj1, Shape_t *obj2)
**	mi_boolean RectXPoly		(Shape_t *obj1, Shape_t *obj2)
**	mi_boolean RectXPLine		(Shape_t *obj1, Shape_t *obj2)
**
**		Rect Contains Functions
**	mi_boolean RectIRect		(Shape_t *obj1, Shape_t *obj2)
**	mi_boolean RectICircle		(Shape_t *obj1, Shape_t *obj2)
**	mi_boolean RectIEllipse		(Shape_t *obj1, Shape_t *obj2)
**	mi_boolean RectIPoly		(Shape_t *obj1, Shape_t *obj2)
**	mi_boolean RectIPLine		(Shape_t *obj1, Shape_t *obj2)
**
**		Circle Intersect Functions
**	mi_boolean CircleXCircle	(Shape_t *obj1, Shape_t *obj2)
**	mi_boolean CircleXEllipse	(Shape_t *obj1, Shape_t *obj2)
**	mi_boolean CircleXPoly		(Shape_t *obj1, Shape_t *obj2)
**	mi_boolean CircleXPLine		(Shape_t *obj1, Shape_t *obj2)
**	
**		Circle Contains Functions
**	mi_boolean CircleICircle	(Shape_t *obj1, Shape_t *obj2)
**	mi_boolean CircleIEllipse	(Shape_t *obj1, Shape_t *obj2)
**	mi_boolean CircleIPoly		(Shape_t *obj1, Shape_t *obj2)
**	mi_boolean CircleIPLine		(Shape_t *obj1, Shape_t *obj2)
**
**		Ellipse Intersect Functions
**	mi_boolean EllipseXEllipse	(Shape_t *obj1, Shape_t *obj2)
**	mi_boolean EllipseXPoly		(Shape_t *obj1, Shape_t *obj2)
**	mi_boolean EllipseXPLine	(Shape_t *obj1, Shape_t *obj2)
**
**		Ellipse Contains Functions
**	mi_boolean EllipseIEllipse	(Shape_t *obj1, Shape_t *obj2)
**	mi_boolean EllipseIPoly		(Shape_t *obj1, Shape_t *obj2)
**	mi_boolean EllipseIPLine	(Shape_t *obj1, Shape_t *obj2)
**
**		Polygon Intersect Functions
**	mi_boolean PolyXPoly		(Shape_t *obj1, Shape_t *obj2)
**	mi_boolean PolyXPLine		(Shape_t *obj1, Shape_t *obj2)
**
**		Polygon Contains Functions
**	mi_boolean PolyIPoly		(Shape_t *obj1, Shape_t *obj2)
**	mi_boolean PolyIPLine		(Shape_t *obj1, Shape_t *obj2)
**
**		Poly-Line Intersect Functions
**	mi_boolean PLineXPLine		(Shape_t *obj1, Shape_t *obj2)
**
**		Poly-Line Contains Functions
**	mi_boolean PLineIPLine		(Shape_t *obj1, Shape_t *obj2)
**
**
**		Various Primitives
**	mi_boolean PointInPoly		(mi_double point[], mi_double outPoint[],
**						Shape_t *polyP)
**		Distance Functions
**	mi_boolean PointWPoint   (Shape_t *obj1, Shape_t *obj2, mi_double dist)
**	mi_boolean PointWPointAng(Shape_t *obj1, Shape_t *obj2, mi_double dist)
**	mi_boolean PointWRect    (Shape_t *obj1, Shape_t *obj2, mi_double dist)
**	mi_boolean PointWRectAng (Shape_t *obj1, Shape_t *obj2, mi_double dist)
**
**		MBR Functions
**	mi_boolean spbComputeMBR	(Shape_t *objP, Shape_t *mbrP)
*/

/*
**  The following is placed here to insure
**  that name "mangling" does not occur.
*/
#ifdef __cplusplus

extern "C"
{

#endif

/* Standard library includes. */
#include <ctype.h>
#include <stdio.h>
#include <math.h>
#define _REENTRANT
#include <string.h>
#undef _REENTRANT
#include <stddef.h>
#include <stdlib.h>

/* Used by Informix GLS routines. */
#include <ifxgls.h>

/* Include when accessing the Informix API. */
#include <mi.h>

/* This is the project include file. */
#include "bldGeneric.h"
#include "bldSpatialTypes.h"


/* Forward References */
extern		void	fmtSPBCoords(int, int, double *, char *);
mi_boolean	PointOnLine(Shape_t *obj1P, Shape_t *obj2P);
mi_boolean	PointInPoly(mi_double *, mi_double *, Shape_t *);
mi_boolean	LineIntersectLine(double *, double *, double *, double *, int, int);
mi_boolean	LineOverCircle ( mi_double *, mi_double *, mi_integer);

/*
** SPATIAL PREDICATE TABLE DISPATCH
***********************************/
mi_boolean
SPPredicateDispatch(spPredTable tab, mi_boolean commutes,
	Shape_t *obj1, Shape_t *obj2, MI_FPARAM *fparam)
{
	MI_CONNECTION		*Conn = NULL;
	mi_string		*r = "SPPredicateDispatch";
	mi_integer		nTypes = polylT, type1, type2, fnum;
	mi_boolean		rVal = MI_FALSE;
	spatialPredicate	fct;
	Shape_t			*shape1P, *shape2P;
	char			buf[1024];

	/* Dispatch Spatial Predicate via Table
	 * for commutative operations put arg of smaller tag first
	 */
	type1 = obj1->hdr.tag;
	type2 = obj2->hdr.tag;

#ifdef	XDDEBUG
	fmtSPBObject(obj1, buf);
	DPRINTF(TRC_CLASS, TRC_THRESH, ("%s: Object 1\n%s", r, buf));
	fmtSPBObject(obj2, buf);
	DPRINTF(TRC_CLASS, TRC_THRESH, ("%s: Object 2\n%s", r, buf));
#endif

	if (type1 <= type2 || !commutes)
	{
		fnum = nTypes * (type1 - 1) + (type2-1);
		fct = tab[fnum];
		shape1P = obj1; shape2P = obj2;
	}
	else
	{
		fnum = nTypes * (type2 - 1) + (type1-1);
		fct = tab[fnum];
		shape1P = obj2; shape2P = obj1;
	}

	/* Idiot Check NULL Fct */
	if (fct == NULL)
	{
		DPRINTF(TRC_CLASS, TRC_THRESH, ("%s: NULL Precidate! fnum %d", r, fnum));
	}
	else
	{
		rVal = (* fct) (shape1P, shape2P);
	}

	return(rVal);
}


/*
** POINT INTERSECT (OVERLAPS) FUNCTIONS
***************************************/
/*---------------------------------------------------------------------------
 * Point intersect Point
 *
 * Return true if two points are very close to each other, where
 * 'very close' is defined as less than SPB_EPSILON in each axis, e.g.:
 *
 *           |----dx----|
 *       --- * p1       |
 *        |             |    p1 = p2 if (dx < epsilon) and (dy < epsilon)
 *       dy             |
 *        |             |
 *       -------------- * p2
 *
 * Note: Generalized for N-Dimensions
 *--------------------------------------------------------------------------*/
mi_boolean
PointXPoint(Shape_t *obj1, Shape_t *obj2)
{
	mi_double	*pnt1, *pnt2;
	mi_boolean	rVal = MI_TRUE;
	int		i, nDims = obj1->hdr.nDims;


	pnt1 = obj1->data;
	pnt2 = obj2->data;
	for (i=0; i<nDims; i++)
		if (fabs(pnt1[i] - pnt2[i]) > SPB_EPSILON)
		{
			rVal = MI_FALSE;
			break;
		}

	return(rVal);
}

mi_boolean
PointXLine(Shape_t *obj1, Shape_t *obj2)
{
	return(PointOnLine(obj1, obj2));
}

mi_boolean
PointXRect(Shape_t *obj1, Shape_t *obj2)
{
	return(PointWRect(obj1, obj2, SPB_EPSILON));
}

mi_boolean
PointXCircle(Shape_t *obj1, Shape_t *obj2)
{
	mi_double	*point, *circ, distsq = 0.0, mdist;
	int		i, nDims = obj1->hdr.nDims,
			result = MI_TRUE;


	/* Idiot Check Dimensions */
	if (obj2->hdr.nDims != nDims)
		return(result);

	point = obj1->data;
	circ = obj2->data;

	/* Compute Radius**2 + Error Factor */
	mdist = circ[nDims] * circ[nDims] + SPB_EPSILON;

	for(i=0; i<nDims; i++)
	{
		/* Compute Sum of Squares of Coordinate Differences */
		distsq += (point[i] - circ[i]) * (point[i] - circ[i]);

		/* Failure if sum of squares gets too large */
		if (distsq > mdist)
		{
			result = MI_FALSE;
			break;
		}
	}

	return(result);
}

mi_boolean
PointXEllipse(Shape_t *obj1, Shape_t *obj2)
{
	mi_double	*point, *ellipse, diffsq, distsq, divsq;
	int		i, nDims = obj1->hdr.nDims,
			result = MI_FALSE;


	/* Idiot Check Dimensions */
	if (obj2->hdr.nDims != nDims)
		return(result);

	point = obj1->data;
	ellipse = obj2->data;

	/* Method:
	 *	A point intersects an ellipse/ellipsiod of n dimensions
	 * if (P1-EC1)*(P1-EC1)/EA1*EA1 + ... + (Pn-ECn)*(Pn-ECn)/EAn*EAn <= 1.0
	 *
	 * err, right?!?
	 */

	/* Compute Sum of Squares of Coordinate Differences and
	 * Sum of Squares of axes
	 */
	divsq = 0.0;
	for(i=0; i<nDims; i++)
	{
		distsq = (point[i] - ellipse[i]) * (point[i] - ellipse[i]);
		diffsq = (ellipse[i+nDims] * ellipse[i+nDims]);
		divsq += distsq / diffsq;
	}

	/* if DIVSQ <= 1.0 then point in ellispoid, right??? */
	if (divsq <= 1.0)
		result = MI_TRUE;

	return(MI_FALSE);
}

mi_boolean
PointXPoly(Shape_t *pointP, Shape_t *polyP)
{
	MI_CONNECTION	*Conn = NULL;
	mi_string	*r = "PointXPoly";
	mi_double	pCoords[SPB_MAXDIMS],
			*pntDP = pointP->data,
			*polyDP= polyP->data;
	int		i, j,
			nDims = polyP->hdr.nDims,
			nEdges = polyP->hdr.nEdges;


	/* Construct Point Outside of Polygon */
	for (i=0; i<nDims; i++)
		pCoords[i] = polyDP[i];
	for (j=1; j<nEdges; j++)
		for (i=0; i<nDims; i++)
			if (pCoords[i] < polyDP[(j*nDims)+i])
				pCoords[i] = polyDP[(j*nDims)+i] + 10.0;

	return(PointInPoly(pntDP, pCoords, polyP));
}

mi_boolean
PointXPLine(Shape_t *obj1, Shape_t *obj2)
{
	MI_CONNECTION	*Conn = NULL;
	mi_string	*r = "PointXPLine";

	DPRINTF(TRC_CLASS, TRC_THRESH, ("%s: NOT IMPLEMENTED",r));
	return(MI_FALSE);
}


/*
** LINE SEGMENT  INTERSECT (OVERLAPS) FUNCTIONS
***********************************************/

/* LineXLine
 * 	This function computes the intersection of two N-Dimensional
 * line segmemts.  It calls the line intersection primitive LineIntersectLine
 * to perform the computations.
 */
mi_boolean
LineXLine(Shape_t *obj1P, Shape_t *obj2P)
{
	mi_double	*line1DP = obj1P->data,
			*line2DP = obj2P->data,
			S, T;
	int		nDims = obj1P->hdr.nDims;

	return(LineIntersectLine(line1DP, line2DP, &S, &T, nDims, FALSE));
}

mi_boolean
LineXRect(Shape_t *obj1, Shape_t *obj2)
{
	mi_double	*seg, *rect;
	int		nDims = obj1->hdr.nDims;


	/* Idiot check dimensions */
	if (nDims != obj2->hdr.nDims)
		return(MI_FALSE);

	seg = obj1->data;
	rect = obj2->data;
	return(clipND(seg, &seg[nDims], rect, nDims));
}

mi_boolean
LineXCircle(Shape_t *line, Shape_t *circ)
{
	MI_CONNECTION	*Conn = NULL;
	mi_string	*r = "LineXCircle";
	mi_double	*circD, *lineD;
	mi_integer	nDims = circ->hdr.nDims;
	mi_boolean	result=MI_FALSE;


	circD = circ->data;
	lineD = line->data;

	/* Idiot check dimensions */
	if (nDims != line->hdr.nDims)
	{
		DPRINTF(TRC_CLASS, TRC_THRESH, ("%s: dimension mismatch", r));
		return (result);
	}

	/* Call Line Overlaps Circle to do the real work */
	result = LineOverCircle (circD, lineD, nDims);
	return(result);
}

mi_boolean
LineOverCircle(mi_double *circD, mi_double *lineD, mi_integer nDims)
{
	MI_CONNECTION	*Conn = NULL;
	mi_string	*r = "LineOverCircle";
	mi_double	r2, dist[3], t, sroot[3],
			cosinAlpha, cosinBeta;
	mi_integer	i, j, flagg;
	mi_boolean	result=MI_FALSE;


	/* Idea:
	 * check wheter distance between circle's center C and line's end
	 * points A, B is less than radius r.
	 * Next compute the cosines of alpha and beta. If both carry
	 * the same sign the triangle's height touches c
	 *
	 *  A
	 *  |\ b    + : alpha
	 *  |+\     * : gamma
	 * c| *> C  ~ : beta
	 *  |~/
	 *  |/ a
	 *  B
	 *
	 */


	/* compare with squared distance so we don't have to compute square roots */
	r2 = circD[nDims]*circD[nDims] + SPB_EPSILON;

	/* check distance a,b c
	 * since we'll need that distances later again
	 * we could very well keep them in an array dist[2]
	 */
	for (i=0; i<2; i++)
	{	/* both line ends */
		dist[i] = 0.0;
		for (j=0; j<nDims; j++)
		{	/* all dimensions */
			t=lineD[i*nDims+j]-circD[j];
			dist[i] += t*t;
		}

		if ( dist[i] < r2 )
		{
			result = MI_TRUE;
			break;
		}
	}

	if ( result == MI_TRUE )
		return result;


	/* what is left:
	 * check the triangle constraint lined out above
	 *
	 * h_c = a sin Beta
	 * sin^2 Beta + cos^2 Beta = 1
	 * b^2 = a^2 + c^2 - 2ac cos Beta
	 *
	 */
	dist[2]=0.0; /* distance A to B (=c)*/
	for (i=0; i<nDims; i++)
	{
		t = lineD[i] - lineD[i+nDims];
		dist[2] += t*t;
	}

	/* remember that we work with squared distances so here
	 * there's no need to square them again !
	 * We'll need the sqrt's twice so it might safe some time to store them
	 */
	sroot[0] = sqrt(dist[0]);
	sroot[1] = sqrt(dist[1]);

	/* compute the cosines of alpha and beta */
	cosinBeta  = (dist[0]+dist[2]-dist[1])/(-2*sroot[0]*sroot[2]);
	cosinAlpha = (dist[1]+dist[2]-dist[0])/(-2*sroot[1]*sroot[2]);

	/* they should both be negative to guarantee that h_c actually
	 * hits c. Otherwise either a or b is the shortest distance
	 * (we have checked that above!)
	 */
	if (( cosinAlpha > 0 ) || ( cosinBeta > 0 ))
		return (MI_FALSE);

	/* so h_c is actually the shortest distance.
	 * h_c^2=a^2*(1-cos^2 beta)
	 */
	t  = dist[0] * (1 - (cosinBeta * cosinBeta));
	result = (t <= r2) ? MI_TRUE : MI_FALSE;

	return (result);
}


mi_boolean
LineXEllipse(Shape_t *obj1, Shape_t *obj2)
{
	MI_CONNECTION	*Conn = NULL;
	mi_string	*r = "LineXEllipse";

	DPRINTF(TRC_CLASS, TRC_THRESH, ("%s: NOT IMPLEMENTED",r));
	return(MI_FALSE);
}
mi_boolean
LineXPoly(Shape_t *obj1, Shape_t *obj2)
{
	MI_CONNECTION	*Conn = NULL;
	mi_string	*r = "LineXPoly";

	DPRINTF(TRC_CLASS, TRC_THRESH, ("%s: NOT IMPLEMENTED",r));
	return(MI_FALSE);
}
mi_boolean
LineXPLine(Shape_t *obj1, Shape_t *obj2)
{
	MI_CONNECTION	*Conn = NULL;
	mi_string	*r = "LineXPLine";

	DPRINTF(TRC_CLASS, TRC_THRESH, ("%s: NOT IMPLEMENTED",r));
	return(MI_FALSE);
}


/*
** LINE SEGMENT CONTAINBY FUNCTIONS
**********************************/
mi_boolean
LineILine(Shape_t *obj1, Shape_t *obj2)
{
	mi_double	coords[SPB_MAXDIMS];
	mi_integer	nDims = obj1->hdr.nDims, size,
			rval = MI_FALSE;


	/* Line 2 Contains Line 1 => Endpoints of Line 1 are both on Line 2
	 * CHEAT - give PointOnLine APPROPRIATE segment data
	 */
	if ((rval = PointOnLine(obj1, obj2)) == MI_TRUE)
	{
		size = nDims * sizeof(mi_double);
		memcpy((char *) coords, obj1->data, size);
		memcpy(obj1->data, &(obj1->data[nDims]), size);
		rval = PointOnLine(obj1, obj2);
		memcpy(obj1->data, (char *) coords, size);
	}
	return(rval);
}

mi_boolean
LineIRect(Shape_t *line, Shape_t *rect)
{
	mi_double	*lineDP, *rectDP;
	mi_integer	i, nDims = line->hdr.nDims,
			result = MI_TRUE;


	/* Rect Contains Line => Endpoints of Line are Contained in Rect */
	for (i=0; i<nDims; i++)
	{
		if ((lineDP[i] < rectDP[i]) || (lineDP[i] > rectDP[i+nDims]))
		{
			result = MI_FALSE;
			break;
		}

		if ((lineDP[i+nDims] < rectDP[i]) || (lineDP[i+nDims] > rectDP[i+nDims]))
		{
			result = MI_FALSE;
			break;
		}
	}

	return(result);
}

mi_boolean
LineICircle(Shape_t *lineP, Shape_t *circleP)
{
	mi_double	coords[SPB_MAXDIMS];
	mi_integer	nDims = lineP->hdr.nDims, size,
			rval = MI_FALSE;


	/* Line Inside Circle => Endpoints of Line Intersect Circle
	 * CHEAT - give PointXCircle APPROPRIATE Segment Data
	 */
	if ((rval = PointXCircle(lineP, circleP)) == MI_TRUE)
	{
		size = nDims * sizeof(mi_double);
		memcpy((char *) coords, lineP->data, size);
		memcpy(lineP->data, &(lineP->data[nDims]), size);
		rval = PointXCircle(lineP, circleP);
		memcpy(lineP->data, (char *) coords, size);
	}

	return(rval);
}

mi_boolean
LineIEllipse(Shape_t *lineP, Shape_t *ellipseP)
{
	mi_double	coords[SPB_MAXDIMS];
	mi_integer	nDims = lineP->hdr.nDims, size,
			rval = MI_FALSE;


	/* Line Inside Ellipse => Endpoints of Line Intersect Ellipse
	 * CHEAT - give PointXEllipse APPROPRIATE Segment Data
	 */
	if ((rval = PointXEllipse(lineP, ellipseP)) == MI_TRUE)
	{
		size = nDims * sizeof(mi_double);
		memcpy((char *) coords, lineP->data, size);
		memcpy(lineP->data, &(lineP->data[nDims]), size);
		rval = PointXEllipse(lineP, ellipseP);
		memcpy(lineP->data, (char *) coords, size);
	}

	return(rval);
}

mi_boolean
LineIPoly(Shape_t *obj1, Shape_t *obj2)
{
	MI_CONNECTION	*Conn = NULL;
	mi_string	*r = "LineIPoly";

	DPRINTF(TRC_CLASS, TRC_THRESH, ("%s: NOT IMPLEMENTED",r));
	return(MI_FALSE);
}
mi_boolean
LineIPLine(Shape_t *obj1, Shape_t *obj2)
{
	MI_CONNECTION	*Conn = NULL;
	mi_string	*r = "LineIPLine";

	DPRINTF(TRC_CLASS, TRC_THRESH, ("%s: NOT IMPLEMENTED",r));
	return(MI_FALSE);
}


/*
** RECTANGLE INTERSECT (OVERLAPS)  FUNCTIONS
********************************************/
mi_boolean
RectXRect(Shape_t *r1, Shape_t *r2)
{
	mi_boolean	rVal = MI_TRUE;
	int		i, j, nDims, tDims;



	nDims = r1->hdr.nDims;

	/* 1st check for and handle Overlap of Rects of same Dimension */
	if (nDims == r2->hdr.nDims)
	{
		for (i=0; i<nDims; i++)
		{
			j = i+nDims;
			if (r1->data[i] > r2->data[j] || r2->data[i] > r1->data[j])
			{
				rVal = MI_FALSE;
				break;
			}
		}
	}

	/* Index is of greater dimension than comparison rect */
	else if (nDims > r2->hdr.nDims)
	{
		tDims = r2->hdr.nDims;
		for (i=0; i<tDims; i++)
		{
			/* Compare non-null dimension */
			if (r1->data[i] > r2->data[i+tDims] ||
				r2->data[i] > r1->data[i+nDims])
			{
				rVal = MI_FALSE;
				break;
			}
		}
		/* Compare null dimensions */
		if (rVal == MI_TRUE)
		{
			for (i=tDims; i<nDims; i++)
			{
				if (r1->data[i] > 0 || r1->data[i+nDims] < 0)
				{
					rVal = MI_FALSE;
					break;
				}
			}
		}
	}
	/* Index is of lesser dimension than comparison rect */
	else
	{
		tDims = r2->hdr.nDims;
		for (i=0; i<nDims; i++)
		{
			/* Compare non-null dimensions */
			if (r1->data[i] > r2->data[i+tDims] ||
				r2->data[i] > r1->data[i+nDims])
			{
				rVal = MI_FALSE;
				break;
			}
		}
		/* Compare null dimensions - arguably not needed */
		/*
		if (rVal == MI_TRUE)
		{
			for (i=nDims; i<tDims; i++)
			{
			}
		}
		*/
	}

	return(rVal);
}

mi_boolean
RectXCircle(Shape_t *rectP, Shape_t *circP)
{
	MI_CONNECTION	*Conn = NULL;
	mi_string	*r = "RectXCircle";
	mi_double	temp, circMBR[2*SPB_MAXDIMS], pCoords[SPB_MAXDIMS],
			*rect, *circ, radius, mradius, d1, d2, d;
	int		i, j, k, ccorners, mcorners,
			nDims = circP->hdr.nDims, size;
	mi_boolean	result = MI_TRUE;


	/* Rect Overlaps Circle
	 * Chris Hahn
	 *
	 * Plan: compute MBR for circle
	 * 	do they overlap?
	 *	a) use algorith from rectxrect
	 *	b) same but construct nearest corner + count corners within
	 *	c) if distance corner center or no. of corners > 1 => overlaps
	 */

	/* Idiot check dimensions */
	if (nDims != rectP->hdr.nDims)
	{
		DPRINTF(TRC_CLASS, TRC_THRESH, ("%s: dimension mismatch!", r));
		return (MI_FALSE);
	}

	rect = rectP->data;
	circ = circP->data;
	radius = circ[nDims];

	/* compute MBR for circle
	 * for each dimension set corner to center -/+ radius
	 */
	for (i=0; i<nDims; i++)
	{
		circMBR[i] = circ[i]-radius;
		circMBR[i+nDims] = circ[i]+radius;
	}

	/* (a) does the circle MBR overlap the rectangle ?
	 *
	 * we could skip this one if it is guaranteed by the rtree index
	 * that this function is never called for shapes that are definitely
	 * apart.
	 */
	for (i=0; i<nDims; i++)
	{
		j = i+nDims;
		if (rect[i] > circMBR[j] || circMBR[i] > rect[j])
			return (MI_FALSE);
	}


	/* (b) construct nearest corner
	 *
	 * initialise nearest corner to first corner
	 */
	size = nDims * sizeof(mi_double);
	memcpy((char *) pCoords, rect, size);
	ccorners = 0;  mcorners = 2*nDims-1;

	/* construct nearest corner and count corners within rectangle
	 * actually we don't count corners but since any combination of
	 * the rectangle's defining points' coordinates is a valid corner
	 * coordinate and two corners are sufficiant we need 2 times no. of
	 * dimensions -1 inside to guarantee that.
	 * Note that for corners of the MBR inside the rect this is sufficiant
	 * while the other way around this is not true: they could very well
	 * still be outside the circle 
	 */
	for (i=0; i<nDims; i++)
	{
		j = i+nDims;
		/* take care of the coordinates */
		if ( (rect[i] <= circMBR[i]) && (rect[j] >= circMBR[i]) )
			ccorners++;
		if ( (rect[i] <= circMBR[j]) && (rect[j] >= circMBR[j]) )
			ccorners++;

		if (ccorners >= mcorners )
			break;

		/* for last resort keep coordinate of closest corner */
		d1 = rect[i] -circ[i];
		d2 = rect[j] -circ[i];
		d = (d1 < 0) ? -1*d1 : d1;
		d2= (d2 < 0) ? -1*d2 : d2;
		pCoords[i] = rect[i];
		if ( d2 < d )
		{
			d = d2;
			pCoords[i] = rect[j];
		}
	}


	/* (c) last chance: nearest corner is within circle */
	if ( ccorners < mcorners )
	{
		mradius=radius*radius+SPB_EPSILON;
		d = 0;
		for (i=0; i<nDims; i++)
		{
			d1 = pCoords[i] - circ[i];
			d += d1*d1;
			if ( d > mradius )
			{
				result = MI_FALSE;
				break;
			}
		}
	}


	return (result);
}

mi_boolean
RectXEllipse(Shape_t *obj1, Shape_t *obj2)
{
	MI_CONNECTION	*Conn = NULL;
	mi_string	*r = "RectXEllipse";

	DPRINTF(TRC_CLASS, TRC_THRESH, ("%s: NOT IMPLEMENTED",r));
	return(MI_FALSE);
}

mi_boolean
RectXPoly(Shape_t *rectP, Shape_t *polyP)
{
	MI_CONNECTION	*Conn = NULL;
	mi_string	*r = "RectXPoly";
	mi_double	temp, polyMBR[2*SPB_MAXDIMS], pCoords[SPB_MAXDIMS],
			*seg1D, *seg2D;
	int		i, j, isin,
			nDims = polyP->hdr.nDims,
			nEdges = polyP->hdr.nEdges;
	mi_boolean	result = MI_FALSE;


	/* Compute Poly MBR & Check for Poly Vertex in Rect
	 * First init MBR to 1st vertex and check it
	 */
	isin = 1;
	for (i=0; i<nDims; i++)
	{
		temp = polyP->data[i];
		polyMBR[i] = polyMBR[i+nDims] = temp;
		pCoords[i] = polyMBR[i] + 10.0;
		if (temp > rectP->data[i+nDims] || temp < rectP->data[i])
			isin = 0;
	}

	/* If we lucked out w/ 1st vertex - exit */
	if (isin)
		return(MI_TRUE);

	/* Compute MBR for rest of vertices */
	for (j=1; j<nEdges; j++)
	{
		isin = 1;
		for (i=0; i<nDims; i++)
		{
			temp = polyP->data[(j*nDims) + i];
			/* Compute MBR of Poly (and Point outside of Poly) */
			if (polyMBR[i] > temp)
				polyMBR[i] = temp;

			if (polyMBR[i+nDims] < temp)
			{
				polyMBR[i+nDims] = temp;
				pCoords[i] = temp + 10.0;
			}

			/* Last time thru vertex loop check for MBR Overlap */
			if (j == nEdges-1)
				if (polyMBR[i] > rectP->data[i+nDims] ||
					polyMBR[i+nDims] < rectP->data[i])
					return(result);

			/* Mark vertex as OUTSIDE of Rect */
			if (temp >rectP->data[i+nDims] || temp < rectP->data[i])
				isin = 0;
		}

		/* Exit early if current vertex is in Rect */
		if (isin)
			return(MI_TRUE);
	}


	/* The MBRS overlap but no vertex of Poly is inside Rect
	 * So, iteratively clip poly edges against Rect
	 */
	for (j=0; j<nEdges; j++)
	{
		/* Compute Endpoints of Edge */
		seg1D = &polyP->data[j*nDims];
		if (j < nEdges -1)
			seg2D = &polyP->data[(j+1)*nDims];
		else
			seg2D = &polyP->data[0];

		/* Call Line X Rect Clipper */
		result = clipND(seg1D, seg2D, rectP->data, nDims);

		if (result == MI_TRUE)
			return(result);
	}

	/* Last check. Rect must either be properly contained by Poly or
	 * by MBR of Poly.
	 * So, Just check PointInPoly for 1 vertex of Rect
	 */
	result = PointInPoly(rectP->data, pCoords, polyP);
	
	return(result);
}

mi_boolean
RectXPLine(Shape_t *rect, Shape_t *pline)
{
	MI_CONNECTION	*Conn = NULL;
	mi_string	*r = "RectXPLine";
	mi_double	*rectD, *plineD, plcoord;
	mi_integer	i, j,
			nDims = rect->hdr.nDims,
			nEdges = pline->hdr.nEdges;
	mi_boolean	tval, result = MI_FALSE;


	/* Idiot check dimensions */
	if (nDims != pline->hdr.nDims)
	{
		DPRINTF(TRC_CLASS, TRC_THRESH, ("%s: dimension mismatch!", r));
		return (result);
	}

	rectD = rect->data;
	plineD = pline->data;

	/* 1st  check if any vertex is in the rect */
	for (i=0; i <nEdges; i++)
	{
		tval = MI_TRUE;
		for (j=0; j<nDims; j++)
		{
			/* If any coord outside rect interval mark and break */
			plcoord = plineD[i*nDims+j];
			if (rectD[j] > plcoord || rectD[j+nDims] < plcoord)
			{
				tval = MI_FALSE;
				break;
			}
		}

		/* If tval == TRUE rect contains a vertex - were done */
		if (tval == MI_TRUE)
		{
			return (tval);
		}
	}


	/* 2nd check if any edge intersects the rect */
	for (i=0; i<nEdges; i++)
	{
		if ( (i+1) < nEdges)
			result = clipND(&plineD[i*nDims], &plineD[(i+1)*nDims], rectD, nDims);
		else
			result = clipND(&plineD[i*nDims], plineD, rectD, nDims);

		if (result == MI_TRUE)
			break;
	}


	return (result);
}


/*
** RECTANGLE INSIDE (CONTAINED BY)  FUNCTIONS
********************************************/
mi_boolean
RectIRect(Shape_t *r1, Shape_t *r2)
{
	mi_boolean	rVal = MI_TRUE;
	int		i, j, nDims, tDims;



	nDims = r1->hdr.nDims;


	/* 1st handle rects of same dimensionality */
	if (r2->hdr.nDims == nDims)
	{
		for (i=0; i<nDims; i++)
		{
			j = i + nDims;
			if (r1->data[i] < r2->data[i] ||
				r1->data[j] > r2->data[j])
			{
				rVal = MI_FALSE;
				break;
			}
		}
	}

	/* 1st Rect of greater dimensionality */
	else if (r2->hdr.nDims < nDims)
	{
		tDims = r2->hdr.nDims;

		/* Compare Index Rect and Const Rect on Dimensions */
		for (i=0; i<tDims; i++)
		{
			if (r1->data[i] < r2->data[i] ||
				r1->data[i+tDims] > r2->data[i+nDims])
			{
				rVal = MI_FALSE;
				break;
			}
		}

		/* Compare 1st Rect to Projected Const Dimensions */
		if (rVal == MI_TRUE)
		{
			for (i=tDims; i<nDims; i++)
			{
				if (r1->data[i] > 0 || r1->data[i+nDims] < 0)
				{
					rVal = MI_FALSE;
					break;
				}
			}
		}
	}

	/* 1st Rect of lesser dimensionality */
	else
	{
		tDims = r2->hdr.nDims;
		for (i=0; i<nDims; i++)
		{
			if (r1->data[i] < r2->data[i] ||
				r1->data[i+tDims] > r2->data[i+nDims])
			{
				rVal = MI_FALSE;
				break;
			}
		}
	}
	return(rVal);
}

mi_boolean
RectICircle(Shape_t *rectP, Shape_t *circleP)
{
	mi_string	*r = "RectICircle";
	mi_double	*rectD, *circD, distsq, rcoord, rsqpe;
	int		i, j, nDims = rectP->hdr.nDims,
			nVertx,	result = MI_TRUE;


	rectD = rectP->data;
	circD = circleP->data;
	rsqpe = circD[nDims] * circD[nDims] + SPB_EPSILON;

	/* Possible problem w/ pow(), use shift instead; faster, too
	 * nVertx = (int) pow(2.0, (double) nDims);
	 *
	 * 1st idiot check no. of dimensions
	 */
	if (nDims > 8*sizeof(int))
	{
		DPRINTF(TRC_CLASS, TRC_THRESH, ("%s: too many dimensions (%d)", r, nDims));
		return (MI_FALSE);
	}
	nVertx = 1 << nDims;


	/* Rect INSIDE Circle => all vertices in Circle */
	for (i=0; i<nVertx; i++)
	{
		distsq = 0.0;


		/* Idea: use binary representation of i to enumerate all
		 * vertices. You'll need exactly nDims binary digits and
		 * whenever there's a 1 take the coords of the far point
		 * otherwise the near point.
		 */
		for (j=0; j<nDims; j++)
		{
			rcoord = rectD[((i >> j) & 1)*nDims +j];
			distsq += (rcoord - circD[j]) * (rcoord - circD[j]);
		}

		/* If DISTSQ < R**2 + EPSILON then inside (or on ) circle */
		if (distsq > rsqpe)
		{
			result = MI_FALSE;
			break;
		}
	}


	return(result);
}

mi_boolean
RectIEllipse(Shape_t *rectP, Shape_t *ellipseP)
{
	mi_string	*r="RectIEllipse";
	mi_double	*rectD, *ellipseD,
			rcoord, distsq, diffsq, divsq;
	int		i, j, nDims = rectP->hdr.nDims,
			nVertx,	result = MI_TRUE;


	rectD = rectP->data;
	ellipseD = ellipseP->data;


	/* Possible problem w/ pow(), use shift instead
	 *
	 * nVertx = (int) pow(2.0, (double) nDims);
	 */
	if (nDims > 8*sizeof(int))
	{
		DPRINTF(TRC_CLASS, TRC_THRESH, ("%s: too many dimensions (%d)",r, nDims));
		return (MI_FALSE);
	}


	/* Rect INSIDE Ellipse => all vertices in Ellipse
	 * Assumptions:
	 *	1) upright Rects & ellipses,
	 *	2) ellipse stored as center & axis length for each dimension
	 * See rationale in PointIEllipse
	 */
	for (i=0; i<nVertx; i++)
	{
		distsq = 0.0;

		/* Choose Rect Coord via bit vector */
		for (j=0; j<nDims; j++)
		{
			rcoord = rectD[((i >> j) & 1)*nDims +j];
			distsq = (rcoord - ellipseD[j]) * (rcoord - ellipseD[j]);
			diffsq = (ellipseD[j+nDims] * ellipseD[j+nDims]);
			divsq += distsq / diffsq;
		}

		/* if DIVSQ <= 1.0 then point in ellispoid, right??? */
		if (divsq > 1.0)
		{
			result = MI_FALSE;
			break;
		}
	}

	return(result);
}


mi_boolean
RectIPoly(Shape_t *rectP, Shape_t *polyP)
{
	MI_CONNECTION	*Conn = NULL;
	mi_double	temp, pCoords[SPB_MAXDIMS], polyMBR[SPB_MAXDIMS*2],
			*rectDP = rectP->data,
			*seg1D, *seg2D;
	mi_string	*r = "RectIPoly";
	int		i, j,
			result = MI_FALSE,
			nDims = polyP->hdr.nDims,
			nEdges = polyP->hdr.nEdges;



	/* Compute Poly MBR & Check for Poly Vertex in Rect
	 * First init MBR to 1st vertex and check it
	 */
	for (i=0; i<nDims; i++)
	{
		temp = polyP->data[i];
		polyMBR[i] = polyMBR[i+nDims] = temp;
	}

	/* Compute MBR for rest of vertices */
	for (j=1; j<nEdges; j++)
	{
		for (i=0; i<nDims; i++)
		{
			temp = polyP->data[(j*nDims) + i];
			/* Compute MBR of Poly (and Point outside of Poly) */
			if (polyMBR[i] > temp)
			{
				polyMBR[i] = temp;
				pCoords[i] = temp + 10.0;
			}
			if (polyMBR[i+nDims] < temp)
				polyMBR[i+nDims] = temp;

			/* Last time thru vertex loop check for MBR Overlap */
			if (j == nEdges-1)
				if (polyMBR[i] > rectDP[i+nDims] ||
					polyMBR[i+nDims] < rectDP[i])

					/* NO MBR OVERLAP - RETURN FAIL */
					return(result);
		}
	}


	/* The MBRS overlap but no vertex of Poly is inside Rect
	 * So, iteratively clip poly edges against Rect
	 * If Edge Intercects Poly - then NOT Contained
	 */
	for (j=0; j<nEdges; j++)
	{
		/* Compute Endpoints of Edge */
		seg1D = &polyP->data[j*nDims];
		if (j < nEdges -1)
			seg2D = &polyP->data[(j+1)*nDims];
		else
			seg2D = &polyP->data[0];

		/* Call Line X Rect Clipper */
		result = clipND(seg1D, seg2D, rectP->data, nDims);

		/* If an Edge Clips - Then NOT Contained */
		if (result == MI_TRUE)
			return(MI_FALSE);
	}

	/* Last check. Rect must either be properly contained by Poly or
	 * by MBR of Poly.
	 * So, Just check PointInPoly for 1 vertex of Rect
	 */
	result = PointInPoly(rectP->data, pCoords, polyP);
	

	return(result);
}

mi_boolean
RectIPLine(Shape_t *obj1, Shape_t *obj2)
{
	MI_CONNECTION	*Conn = NULL;
	mi_string	*r = "RectPLine";

	DPRINTF(TRC_CLASS, TRC_THRESH, ("%s: NOT IMPLEMENTED",r));
	return(MI_FALSE);
}


/*
** CIRCLE INTERSECT (OVERLAPS)  FUNCTIONS
*****************************************/
mi_boolean
CircleXCircle(Shape_t *obj1, Shape_t *obj2)
{
	MI_CONNECTION	*Conn = NULL;
	mi_string	*r = "CircleXCircle";
	mi_double	*circ1, *circ2, d, mdist, dist = 0;
	int		i, nDims = obj1->hdr.nDims,
			result = MI_TRUE;

	/* CH
	 * Plan: Two circles overlap, if the distance of their
	 * centers is less than the sum of their radiuses
	 */

	/* Idiot check dimensions */
	if (obj2->hdr.nDims != nDims)
	{
		DPRINTF(TRC_CLASS, TRC_THRESH, ("%s: mismatched dimensions!", r));
		return (MI_FALSE);
	}

	circ1 = obj1->data;
	circ2 = obj2->data;

	mdist = circ1[nDims] + circ2[nDims];
	mdist = mdist * mdist + SPB_EPSILON;

	for (i=0; i<nDims; i++)
	{
		d = (circ1[i] - circ2[i]);
		dist += d * d;
		if ( dist > mdist ) /* break early */
		{
			result = MI_FALSE;
			break;
		}
	}

	return (result);
}

mi_boolean
CircleXEllipse(Shape_t *obj1, Shape_t *obj2)
{
	MI_CONNECTION	*Conn = NULL;
	mi_string	*r = "CircleXEllipse";

	DPRINTF(TRC_CLASS, TRC_THRESH, ("%s: NOT IMPLEMENTED",r));
	return(MI_FALSE);
}
mi_boolean
CircleXPoly(Shape_t *circle, Shape_t *poly)
{
	MI_CONNECTION	*Conn = NULL;
	mi_string	*r = "CircleXPoly";
	mi_double	*circD,
			pCoords[SPB_MAXDIMS],
			*polyD,
			lineD[2*SPB_MAXDIMS];
	mi_integer	i, j, size,
			nDims = circle->hdr.nDims,
			nEdges = poly->hdr.nEdges;
	mi_boolean	result = MI_FALSE;

	/* CH
	 * Idea:
	 * a) check whether the circle's center is inside the Polygon
	 * b) the circle overlaps any edge of the polygon LineOverCircle
	 */

	/* Idiot check the dimensions */
	if (nDims != poly->hdr.nDims)
	{
		DPRINTF(TRC_CLASS, TRC_THRESH, ("%s: dimension mismatch!", r));
		return(MI_FALSE);
	}

	circD = circle->data;
	polyD = poly->data;

	/* a) center within poly
	 *
	 * Construct Point Outside of Polygon 
	 */
	for (i=0; i<nDims; i++)
		pCoords[i] = polyD[i];
	for (j=1; j<nEdges; j++)
		for (i=0; i<nDims; i++)
			if (pCoords[i] < polyD[(j*nDims)+i])
				pCoords[i] = polyD[(j*nDims)+i] + 10.0;

	result = PointInPoly(circD, pCoords, poly);

	/* Center in poly. were done */
	if (result == MI_TRUE)
		return (result);


	/* b) circle overlaps any edge
	 * for all edges ...
	 */
	size = nDims * sizeof(mi_double);
	for (j=0; j < nEdges; j++)
	{
		if ( j == (nEdges -1) )
		{	/* last edge from last point to starting point */
			memcpy (lineD, &polyD[j*nDims], size);
			memcpy (&lineD[nDims], &polyD[0], size);
		}
		else
		{	/* else two consecutive points */
			memcpy (lineD, &polyD[j*nDims], 2*size);
		}

		/* Invoke Line Overlap Circle */
		result = LineOverCircle (circD, lineD, nDims);

		if (result == MI_TRUE)
			break;
	}


	return (result);
}

mi_boolean
CircleXPLine(Shape_t *circle, Shape_t *poly)
{
	MI_CONNECTION	*Conn = NULL;
	mi_string	*r = "CircleXPLine";
	mi_double	*circD,
			*polyD,
			lineD[2*SPB_MAXDIMS];
	mi_integer	i, j, size,
			nDims = circle->hdr.nDims,
			nEdges = poly->hdr.nEdges;
	mi_boolean	result=MI_FALSE;


	/* CH
	 * Idea:
	 * check whether the circle overlaps any edge of the polygon LineOverCircle
	 */

	/* Idiut check dimensions */
	if (nDims != poly->hdr.nDims)
	{
		DPRINTF(TRC_CLASS, TRC_THRESH, ("%s: mismatched dimensions!", r));
		return (MI_FALSE);
	}

	circD = circle->data;
	polyD = poly->data;
	size = nDims * sizeof(mi_double);

	for (j=0; j < nEdges; j++)
	{
		if ( j == (nEdges -1) )
		{	/* last edge from last point to starting point */
			memcpy (lineD, &polyD[j*nDims], size);
			memcpy (&lineD[nDims], &polyD[0], size);
		}
		else
		{	/* else two consecutive points */
			memcpy (lineD, &polyD[j*nDims], 2*size);
		}

		result = LineOverCircle ( circD, lineD, nDims );
		if (result == MI_TRUE)
			break;
	}

	return (result);
}


/*
** CIRCLE INSIDE (CONTAINED BY)  FUNCTIONS
******************************************/
mi_boolean
CircleIRect(Shape_t *obj1, Shape_t *obj2)
{
	mi_double	*rect, *circ, rad;
	mi_integer	i, nDims = obj1->hdr.nDims,
			result = MI_TRUE;


	/* Idiot Check Dimensions */
	if (obj2->hdr.nDims != nDims)
		return(MI_FALSE);

	circ = obj1->data;
	rad = obj1->data[nDims];
	rect = obj2->data;

	/* Rect Contains Circle => Center +/- Rad must be in Rect */
	for (i=0; i<nDims; i++)
	{
		if (circ[i] - rad < rect[i])
		{
			result = MI_FALSE;
			break;
		}
		if (circ[i] + rad > rect[i+nDims])
		{
			result = MI_FALSE;
			break;
		}
	}

	return(result);
}

mi_boolean
CircleICircle(Shape_t *obj1, Shape_t *obj2)
{
	MI_CONNECTION	*Conn = NULL;
	mi_string	*r = "CircleICircle";
	mi_double	*circ1, *circ2, d, mdist, dist = 0;
	int		i, nDims = obj1->hdr.nDims,
			result = MI_TRUE;

	/* CH
	 * Plan: A circle is contained in another one, if the distance of their
	 * centers plus one radius is less than the radius of the other
	 */

	/* Idiot check the dimensions */
	if (obj2->hdr.nDims != nDims)
		return (MI_FALSE);

	circ1 = obj1->data;
	circ2 = obj2->data;

	/* if the sencond's radius is larger than the first's
	 * it can't be contained
	 */
	if (circ1[nDims] < circ2[nDims])
		return (MI_FALSE);

	mdist = circ1[nDims] - circ2[nDims];
	mdist = mdist * mdist + SPB_EPSILON;

	for (i=0; i < nDims; i++)
	{
		d = (circ1[i] - circ2[i]);
		dist += d * d;
		if ( dist > mdist ) /* break early */
		{
			result = MI_FALSE;
			break;
		}
	}

	return(MI_FALSE);
}

mi_boolean
CircleIEllipse(Shape_t *obj1, Shape_t *obj2)
{
	MI_CONNECTION	*Conn = NULL;
	mi_string	*r = "CircleIEllipse";

	DPRINTF(TRC_CLASS, TRC_THRESH, ("%s: NOT IMPLEMENTED",r));
	return(MI_FALSE);
}
mi_boolean
CircleIPoly(Shape_t *obj1, Shape_t *obj2)
{
	MI_CONNECTION	*Conn = NULL;
	mi_string	*r = "CircleIPoly";

	DPRINTF(TRC_CLASS, TRC_THRESH, ("%s: NOT IMPLEMENTED",r));
	return(MI_FALSE);
}
mi_boolean
CircleIPLine(Shape_t *obj1, Shape_t *obj2)
{
	MI_CONNECTION	*Conn = NULL;
	mi_string	*r = "CircleIPLine";

	DPRINTF(TRC_CLASS, TRC_THRESH, ("%s: NOT IMPLEMENTED",r));
	return(MI_FALSE);
}


/*
** ELLIPSE INTERSECT (OVERLAPS)  FUNCTIONS
******************************************/
mi_boolean
EllipseXEllipse(Shape_t *obj1, Shape_t *obj2)
{
	MI_CONNECTION	*Conn = NULL;
	mi_string	*r = "EllipseXEllipse";

	DPRINTF(TRC_CLASS, TRC_THRESH, ("%s: NOT IMPLEMENTED",r));
	return(MI_FALSE);
}
mi_boolean
EllipseXPoly(Shape_t *obj1, Shape_t *obj2)
{
	MI_CONNECTION	*Conn = NULL;
	mi_string	*r = "EllipseXPoly";

	DPRINTF(TRC_CLASS, TRC_THRESH, ("%s: NOT IMPLEMENTED",r));
	return(MI_FALSE);
}
mi_boolean
EllipseXPLine(Shape_t *obj1, Shape_t *obj2)
{
	MI_CONNECTION	*Conn = NULL;
	mi_string	*r = "EllipseXPLine";

	DPRINTF(TRC_CLASS, TRC_THRESH, ("%s: NOT IMPLEMENTED",r));
	return(MI_FALSE);
}


/*
** ELLIPSE INSIDE (CONTAINEDBY)  FUNCTIONS
******************************************/
mi_boolean
EllipseIRect(Shape_t *obj1, Shape_t *obj2)
{
	mi_double	*rect, *ellipse, axis;
	mi_integer	i, nDims = obj1->hdr.nDims,
			result = MI_TRUE;


	/* Idiot Check Dimensions */
	if (obj2->hdr.nDims != nDims)
		return(MI_FALSE);

	rect = obj1->data;
	ellipse = obj2->data;

	/* Rect Contains Ellipse => Center +/- Axis length must be contained
	 * for each dimension.
	 */
	for (i=0; i<nDims; i++)
	{
		axis = ellipse[i+nDims];
		if (ellipse[i] - axis < rect[i])
		{
			result = MI_FALSE;
			break;
		}
		if (ellipse[i] + axis > rect[i+nDims])
		{
			result = MI_FALSE;
			break;
		}
	}

	return(MI_FALSE);
}
mi_boolean
EllipseIEllipse(Shape_t *obj1, Shape_t *obj2)
{
	MI_CONNECTION	*Conn = NULL;
	mi_string	*r = "EllipseIEllipse";

	DPRINTF(TRC_CLASS, TRC_THRESH, ("%s: NOT IMPLEMENTED",r));
	return(MI_FALSE);
}
mi_boolean
EllipseIPoly(Shape_t *obj1, Shape_t *obj2)
{
	MI_CONNECTION	*Conn = NULL;
	mi_string	*r = "EllipsePoly";

	DPRINTF(TRC_CLASS, TRC_THRESH, ("%s: NOT IMPLEMENTED",r));
	return(MI_FALSE);
}
mi_boolean
EllipseIPLine(Shape_t *obj1, Shape_t *obj2)
{
	MI_CONNECTION	*Conn = NULL;
	mi_string	*r = "EllipseIPLine";

	DPRINTF(TRC_CLASS, TRC_THRESH, ("%s: NOT IMPLEMENTED",r));
	return(MI_FALSE);
}


/*
** POLYGON INTERSECT (OVERLAPS)  FUNCTIONS
******************************************/
mi_boolean
PolyXPoly(Shape_t *obj1, Shape_t *obj2)
{
	MI_CONNECTION	*Conn = NULL;
	mi_string	*r = "PolyXPoly";

	DPRINTF(TRC_CLASS, TRC_THRESH, ("%s: NOT IMPLEMENTED",r));
	return(MI_FALSE);
}
mi_boolean
PolyXPLine(Shape_t *obj1, Shape_t *obj2)
{
	MI_CONNECTION	*Conn = NULL;
	mi_string	*r = "PolyXPLine";

	DPRINTF(TRC_CLASS, TRC_THRESH, ("%s: NOT IMPLEMENTED",r));
	return(MI_FALSE);
}


/*
** POLYGON INSIDE (CONTAINEDBY)  FUNCTIONS
******************************************/
mi_boolean
PolyIRect(Shape_t *obj1, Shape_t *obj2)
{
	mi_double	*polyD, *rectD, pval;
	int		i, j, 
			nDims = obj1->hdr.nDims,
			nEdges = obj1->hdr.nEdges,
			result = MI_TRUE;

	rectD = obj2->data;
	polyD = obj1->data;

	/* POLYGON Inside Rect => every vertex of polygon inside Rect */
	for (i=0; i<nEdges; i++)
	{
		for (j=0; j<nDims; j++)
		{
			pval = polyD[(i*nDims)+j];
			if (pval < rectD[j] || pval > rectD[j+nDims])
			{
				result = MI_FALSE;
					break;
			}
		}
	}
	return(result);
}

mi_boolean
PolyICircle(Shape_t *obj1, Shape_t *obj2)
{
	mi_double	*polyD, *circD, pval, distsq, rsqpe;
	int		i, j, 
			nDims = obj1->hdr.nDims,
			nEdges = obj1->hdr.nEdges,
			result = MI_TRUE;

	circD = obj2->data;
	polyD = obj1->data;
	rsqpe = circD[nDims] * circD[nDims] + SPB_EPSILON;

	/* POLYGON Inside Circle  => every vertex of polygon inside Circle */
	for (i=0; i<nEdges; i++)
	{
		distsq = 0.0;
		for (j=0; j<nDims; j++)
		{
			pval = polyD[(i*nDims)+j];
			distsq += (pval - circD[j]) * (pval - circD[j]);
		}

		/* If DISTSQ < R**2 + EPSILON then inside (or on ) circle */
		if (distsq > rsqpe)
		{
			result = MI_FALSE;
			break;
		}
	}
	return(result);
}

mi_boolean
PolyIEllipse(Shape_t *obj1, Shape_t *obj2)
{
	mi_double	*polyD, *ellipseD, pval, distsq, sumaxsq;
	int		i, j, 
			nDims = obj1->hdr.nDims,
			nEdges = obj1->hdr.nEdges,
			result = MI_TRUE;

	ellipseD = obj2->data;
	polyD = obj1->data;
	sumaxsq = 0.0;

	/* POLYGON Inside Ellipse  => every vertex of polygon inside Ellipse */
	for (i=0; i<nEdges; i++)
	{
		distsq = 0.0;
		for (j=0; j<nDims; j++)
		{
			pval = polyD[(i*nDims)+j];
			distsq += (pval - ellipseD[j]) * (pval - ellipseD[j]);

			/* Compute Sum of Squares of Axis Lengths  ONLY Once */
			if (!i)
				sumaxsq = ellipseD[j+nDims] * ellipseD[j+nDims];
		}

		/* If DISTSQ < R**2 + EPSILON then inside (or on) ellipse */
		if (distsq > sumaxsq + SPB_EPSILON)
		{
			result = MI_FALSE;
			break;
		}
	}

	return(result);
}

mi_boolean
PolyIPoly(Shape_t *obj1, Shape_t *obj2)
{
	MI_CONNECTION	*Conn = NULL;
	mi_string	*r = "PolyIPoly";

	DPRINTF(TRC_CLASS, TRC_THRESH, ("%s: NOT IMPLEMENTED",r));
	return(MI_FALSE);
}
mi_boolean
PolyIPLine(Shape_t *obj1, Shape_t *obj2)
{
	MI_CONNECTION	*Conn = NULL;
	mi_string	*r = "PolyIPLine";

	DPRINTF(TRC_CLASS, TRC_THRESH, ("%s: NOT IMPLEMENTED",r));
	return(MI_FALSE);
}


/*
** POLY-LINE INTERSECT (OVERLAPS)  FUNCTIONS
********************************************/
mi_boolean
PLineXPLine(Shape_t *obj1, Shape_t *obj2)
{
	MI_CONNECTION	*Conn = NULL;
	mi_string	*r = "PLineXPLine";

	DPRINTF(TRC_CLASS, TRC_THRESH, ("%s: NOT IMPLEMENTED",r));
	return(MI_FALSE);
}


/*
** POLY-LINE INSIDE (CONTAINS)  FUNCTIONS
*****************************************/
mi_boolean
PLineIPLine(Shape_t *obj1, Shape_t *obj2)
{
	MI_CONNECTION	*Conn = NULL;
	mi_string	*r = "PLineIPLine";

	DPRINTF(TRC_CLASS, TRC_THRESH, ("%s: NOT IMPLEMENTED",r));
	return(MI_FALSE);
}


/*
** POINT DISTANCE FUNCTIONS
***************************/
/*---------------------------------------------------------------------------
 * Point within distance of Point
 *
 * Return true if two points are within specified distance of each other.
 *--------------------------------------------------------------------------*/
mi_boolean
PointWPoint(Shape_t *obj1, Shape_t *obj2, mi_double dist)
{
	mi_double	*pnt1, *pnt2,
			d1, sumd1sqr = 0.0, dsqr;
	mi_boolean	rVal = MI_TRUE;
	int		i, nDims = obj1->hdr.nDims;


	pnt1 = obj1->data;
	pnt2 = obj2->data;
	dsqr = dist * dist;
	for (i=0; i<nDims; i++)
	{
		d1 = (pnt1[i] - pnt2[i]);
		sumd1sqr += d1 * d1;
		if (sumd1sqr > dsqr)
		{
			rVal = MI_FALSE;
			break;
		}
	}

	return(rVal);
}

mi_boolean
PointWPointAng(Shape_t *obj1, Shape_t *obj2, mi_double dist)
{
	return(MI_FALSE);
}

/*---------------------------------------------------------------------------
 * Point within distance of Rect
 *
 * Return true if:
 *   a. point is outside, but within specified distance of a box
 *   b. point is inside or on a box.
 *
 * Note: Generalized to N-Dimensions (as follows)
 * 	calculates (|P1 - R1|)**2 + (|P2 - R2|)**2 + ... + (|Pn - Rn|)**2
 *
 *			Si: Pi < Si
 *	where Ri =	Ti: Pi > Ti
 *			0: Si <= Pi <= Ti
 *--------------------------------------------------------------------------*/
mi_boolean
PointWRect(Shape_t *obj1, Shape_t *obj2, mi_double dist)
{
	mi_double	*point, *rect,
			distsqr, prdist, sumprdist = 0.0;
	mi_boolean	rVal = MI_TRUE;
	int		i, j, nDims = obj1->hdr.nDims;


	point = obj1->data;
	rect = obj2->data;
	distsqr = dist * dist;
	/* Sequence thru dimensions */
	for (i=0, j=nDims; i<nDims; i++, j++)
	{
		/* Accumulate sum of squares of differences to 'nearest' sides */
		if (point[i] < rect[i])
		{
			prdist = rect[i] - point[i];
			sumprdist += (prdist * prdist);
		}
		else if (point[i] > rect[j])
		{
			prdist = point[i] - rect[j];
			sumprdist += (prdist * prdist);
		}

		/* Check Current DIST against given value */
		if (sumprdist > distsqr)
		{
			rVal = MI_FALSE;
			break;
		}
	}

	return(rVal);
}

mi_boolean
PointWRectAng(Shape_t *obj1, Shape_t *obj2, mi_double dist)
{
	return(MI_FALSE);
}

/* mi_boolean	PointOnLine(Shape_t *obj1P, Shape_t *obj2P)
 *
 * This function determines if an N-D point lies on an N-D line
 * It uses the Triangle Inequality as follows:
 *	Let P = point
 *	Let (R,S) = segment
 *	P is on (R, S) iff Sum((Si - Ri)**2) = Sum((Si - Pi)**2) + Sum ((Pi - Ri)**2)
 */
mi_boolean
PointOnLine(Shape_t *obj1P, Shape_t *obj2P)
{
	mi_double	*point, *seg, sumsp=0.0, sumpr=0.0, sumsr,
			diffpr[SPB_MAXDIMS], diffsp[SPB_MAXDIMS], diffsr[SPB_MAXDIMS];
	mi_boolean	result = MI_FALSE;
	int		i, nDims = obj1P->hdr.nDims;



	/* Idiot Check dimensions */
	if (obj2P->hdr.nDims != nDims)
		return(result);

	point = obj1P->data;
	seg = obj2P->data;

	/* Compute Coord Differences */
	for (i=0; i<nDims; i++)
	{
		diffpr[i] = point[i] - seg[i];
		diffsp[i] = seg[i+nDims] - point[i];
		diffsr[i] = seg[i+nDims] - seg[i];
		sumsp += diffsp[i];
		sumpr += diffpr[i];
	}

	/* Quick check for Point = R or S */
	if (fabs(sumsp) < SPB_EPSILON || fabs(sumpr) < SPB_EPSILON)
		return(MI_TRUE);

	/* Compute Squares of Differences of Coordinates */
	sumsp = sumpr = sumsr = 0.0;
	for (i=0; i<nDims; i++)
	{
		sumsp += diffsp[i] * diffsp[i];
		sumpr += diffpr[i] * diffpr[i];
		sumsr += diffsr[i] * diffsr[i];
	}

	/* Apply Triangle inequality */
	if ((sumpr + sumsp - sumsr) < SPB_EPSILON)
		result = MI_TRUE;

	return(result);
}

mi_boolean
PointInPoly(mi_double point[], mi_double outPoint[], Shape_t *polyP)
{
	MI_CONNECTION	*Conn = NULL;
	mi_double	*polyDP, S, T,
			seg1DP[SPB_MAXDIMS*2], seg2DP[SPB_MAXDIMS*2];
	mi_string	*r = "PointInPoly";
	char		buf[256];
	int		i, j, pSize,
			nIsects = 0,
			nIV = 0,
			nDims = polyP->hdr.nDims,
			nEdges = polyP->hdr.nEdges,
			result = MI_FALSE;


	/* Init Point Ptrs */
	polyDP = polyP->data;

	/* Form Segment Type from input points */
	pSize = nDims * sizeof(mi_double);
	memcpy((char *) seg1DP, (char *) point, pSize);
	memcpy((char *) &seg1DP[nDims], (char *) outPoint, pSize);

#ifdef	XDEBUG	
	fmtSPBCoords(3, nDims, seg1DP, buf);
	DPRINTF(TRC_CLASS, TRC_THRESH, ("%s: Test Seg\n\t%s\n",r, buf));
#endif

	/* Iterate thru polygon edges counting and saving intersection points */
	for (j=0; j<nEdges; j++)
	{
		/* Form 2nd Segment (Polygon Edge) from Poly Points */
		memcpy((char *) seg2DP, (char *) &polyDP[j*nDims], pSize);
		if (j<nEdges-1)
			memcpy((char *) &seg2DP[nDims], (char *) &polyDP[(j+1)*nDims], pSize);
		else
			memcpy((char *) &seg2DP[nDims], (char *) &polyDP[0], pSize);

#ifdef	XDEBUG	
		fmtSPBCoords(3, nDims, seg2DP, buf);
		DPRINTF(TRC_CLASS, TRC_THRESH, ("%s: Poly Edge\n\t%s\n",r, buf));
#endif
		/* Test/Compute Intersection of these segs */
		if (LineIntersectLine(seg1DP, seg2DP, &S, &T, nDims, TRUE))
		{
			/* Check Parametric Line Parameter for Endpoints */
			if (fabs(T) < SPB_EPSILON || fabs(1.0-T) < SPB_EPSILON)
				nIV++;

			nIsects++;
		}
	}

	/* Check for even/odd number of intersections and adjust for intersections
	 * at polygon vertices.
	 */
	if (nIsects)
	{
		/* Remove duplicate intersections that occur at vertices
		 * Assume 2 edges per vertex (for now)
		 */
		nIsects -= nIV/2;

		/* FINALLY, if nIsects is ODD then PointInPoly = TRUE */
		if (nIsects % 2)
			result = MI_TRUE;
	}

	return(result);
}

/*
** Line Intersection Primitives
*******************************/

/* This array is the set of coordinate difference permutations
 * which are needed to compute the numerator and denominator
 * expressions in LineXLine.  
 */
static
short	dpmute[6][5] =
{
	{1, 2, 3, 4, 5},
	{0, 2, 3, 4, 5},
	{0, 1, 3, 4, 5},
	{0, 1, 2, 4, 5},
	{0, 1, 2, 3, 5},
	{0, 1, 2, 3, 4}
};

/* LineIntersectLine
 * 	This function computes the intersection of two N-Dimensional
 * line segmemts (up to 6 dims - see table above).  It computes then
 * (as necessary) solves the parametric simultaneous equations.
 * If "rtnXP" is passed in as TRUE, then the coordinates of the intersection
 * point will be returned if there is one.
 */
mi_boolean
LineIntersectLine(mi_double *line1P, mi_double *line2P, mi_double *t1P, mi_double *t2P, int nDims, int rtnXP)
{
	MI_CONNECTION	*Conn = NULL;
	mi_string	*r = "LineIntersectLine";
	mi_double	prod, denom, numor, S, T;
	mi_double	p0mp1[SPB_MAXDIMS], q0mq1[SPB_MAXDIMS], p0mq0[SPB_MAXDIMS];
	int		i, j, result = FALSE;


	/* Solve the parametric equations for S & T
	 * S = [(ax0-bx0)(by0-by1)-(ay0-by0)(bx0-bx1)] / DENOM
	 * T = [(ax0-bx0)(ay0-ay1)-(ay0-by0)(ax0-ax1)] / DENOM
	 *	where
	 * DENOM = [(ax0-ax1)(by0-by1)-(ay0-ay1)(bx0-bx1)]
	 */


	/* Compute Denominator
	 * ====================
	 */

	/* First compute P0 P1 and Q0 Q1 differences */
	for (i=0; i<nDims; i++)
	{
		p0mp1[i] = line1P[i] - line1P[i+nDims];
		q0mq1[i] = line2P[i] - line2P[i+nDims];
	}

	/* Compute DENOMINATOR Expression */
	for (i=0; i<nDims; i++)
	{
		prod = p0mp1[i];
		for (j=1; j<nDims; j++)
			prod *= q0mq1[dpmute[i][j-1]];
		if (i)
			denom -= prod;
		else
			denom = prod;
	}

	/* If DENOM is 0 lines are parallel */
	if (fabs(denom) < SPB_EPSILON)
		return(result);

	/* Compute NUMERATORS (parametric variables) S and T
	 * =================================================
	 */

	/* First Compute P0 Q0 Differences */
	for (i=0; i<nDims; i++)
		p0mq0[i] = line1P[i] - line2P[i];

	/* Compute and test for valid S: 0<= S <=1.0 */
	for (i=0; i<nDims; i++)
	{
		prod = p0mq0[i];
		for (j=1; j<nDims; j++)
			prod *= q0mq1[dpmute[i][j-1]];
		if (i)
			numor -= prod;
		else
			numor = prod;
	}
	S = numor / denom;
	if (S <0.0 || S > 1.0)
		return (result);

	/* Compute and test for valid T: 0 <= T <= 1.0 */
	for (i=0; i<nDims; i++)
	{
		prod = p0mq0[i];
		for (j=1; j<nDims; j++)
			prod *= p0mp1[dpmute[i][j-1]];
		if (i)
			numor -= prod;
		else
			numor = prod;
	}
	T = numor / denom;
	if (T <0.0 || T > 1.0)
		return (result);

	/* Intersection Point found and it is internal to both segments.
	 * Return Parameters S & T
	 */
	if (rtnXP)
	{
		*t1P = S;
		*t2P = T;
	}

	return(TRUE);
}

/*
** MBR Computation Functions
****************************/
mi_boolean
spbComputeMBR(Shape_t *objP, Shape_t *mbrP)
{
	mi_double	minv[16], maxv[16];
	int		i, j, nDims, nEdges;

	nDims = objP->hdr.nDims;
	nEdges = objP->hdr.nEdges;

	/* Fill in Header of MBR */
	mbrP->hdr.tag = headrT;
	mbrP->hdr.flag = 0;
	mbrP->hdr.nDims = nDims;
	mbrP->hdr.nEdges = 0;

	/* Compute MBR based on Opague Type */
	switch(objP->hdr.tag)
	{
	case pointT:
		/* Copy Point Data twice */
		memcpy((char *) &mbrP->data[0], (char *) &objP->data[0],
			nDims * sizeof(mi_double));
		memcpy((char *) &mbrP->data[nDims], (char *) &objP->data[0],
			nDims * sizeof(mi_double));
		break;
	case hlsegT:
	case lsegT:
		/* Compute Min and Max Coords (in case directed seg) */
		minv[0] = objP->data[0];
		maxv[0] = objP->data[nDims];
		for (i=1; i<nDims; i++)
		{
			if (objP->data[i] < minv[i])
				minv[i] = objP->data[i];
			if (objP->data[i+nDims] > maxv[i])
				maxv[i] = objP->data[i];
		}

		/* Bulk Copy Data into Dest Obj */
		memcpy((char *) &mbrP->data[0], (char *) &minv[0],
			nDims * sizeof(mi_double));
		memcpy((char *) &mbrP->data[nDims], (char *) &maxv[0],
			nDims * sizeof(mi_double));
		break;

	case rectT:
		/* Bulk copy Rect data as is */
		memcpy((char *) &mbrP->data[0], (char *) &objP->data[0],
			2 * nDims * sizeof(mi_double));
		break;
	case circleT:
		/* Compute Min and Max for each dimension
		 * Note: Radius stored after Center
		 */
		for (i=0; i<nDims; i++)
		{
			mbrP->data[i] = objP->data[i] - objP->data[nDims];
			mbrP->data[i+nDims] = objP->data[i] + objP->data[nDims];
		}
		break;
	case ellipseT:
		/* Compute Min and Max for each dimension
		 * Note: Axis lengths stored after Center
		 */
		for (i=0; i<nDims; i++)
		{
			mbrP->data[i] = objP->data[i] - objP->data[i+nDims];
			mbrP->data[i+nDims] = objP->data[i] + objP->data[i+nDims];
		}
		break;
	case polyT:
	case polylT:
		/* Compute Min and Max Coord Vals for each dimension
		 * by cycling thru sides (really edges)
		 */
		for (i=0; i<nDims; i++)
		{
  			minv[i] = objP->data[i];
			maxv[i] = objP->data[i];
			for (j=1; j<nEdges; j++)
			{
				if (objP->data[(j*nDims)+i] < minv[i])
					minv[i] = objP->data[(j*nDims)+i];
				if (objP->data[(j*nDims)+i] > maxv[i])
					maxv[i] = objP->data[(j*nDims)+i];
			}
		}

		/* Bulk Copy Data into Dest Obj */
		memcpy((char *) &mbrP->data[0], (char *) &minv[0],
			nDims * sizeof(mi_double));
		memcpy((char *) &mbrP->data[nDims], (char *) &maxv[0],
			nDims * sizeof(mi_double));
		break;
	}
	return(MI_TRUE);
}

/*
** Clipping Algorithms
**********************************************************************/

/*
** N-D Liang-Barsky Parameteric Line Clipping Algorithm
*/

/*
** int	clipT(double num, double denom, double *tE, double *tL)
**
** This function computes a new value of tE or tL for an interior
** intersection of a line segment and and edge.  Parameter DENOM is
** -(N[i] o D) (dot prod of Normal in ith dimension w/ vect P0->P1),
** which reduces to +/- delta[i] for upright N-D rectangles.  It's
** sign determines whether the intersection is PE (entering) or PL
** leaving.  Parameter NUM is N[i] o (P0[i] - PE[i]) for a particular
** edge/line combination, which reduces to directed horizontal and
** vertical distances from P0 to and edge; it's sign determines
** "visibility" (w/in clip rect) of P0 and is used to trivially
** reject horizontal or vertical (or equiv in N-D; actually multiples
** of base vector).  If the segment can be trivially rejected, FALSE
** is returned; if it cannot be, TRUE is returned and the valueof tL
** ot tE is adjusted, if needed, for the portion of the segment that
** is inside the edge.
*/
int
clipT(double denom, double num, double *tE, double *tL)
{
	double	t;
	int	result = TRUE;

	/* PE Intersection */
	if (denom > 0.0)
	{
		t = num / denom;

		/* tL larger than current (off edge) */
		if (t > *tL)
			result = FALSE;

		/* Adjust tE */
		else if (t > *tE)
			*tE = t;
	}

	/* PL Intersection */
	else if (denom < 0.0)
	{
		t = num / denom;

		/* tE smaller than current (off edge) */
		if (t < *tE)
			result = FALSE;

		/* Adjust tL */
		else if (t < *tL)
			*tL = t;
	}

	else if (num > 0.0)
		result = FALSE;
	
	return (result);
}


/*
** int	clipND(double p0[], double p1[], double rcoords, int nDims)
**
** This procedure implements the Liang-Barsky line clipping algorithm
** defined in "Computer Graphics" (aka Foley and Van Dam).
**
** rCoords contains Rect Coords of endpoints of Major Diagonal serialized
** i.e. (s1 s2 ... sn t1 t2 ... tn) for dimension 'n'.
**
** Note: Deltas needed ONLY if new segment is to be returned
*/
int
clipND(double p0[], double p1[], double rCoords[], int nDims)
{
	MI_CONNECTION	*Conn = NULL;
	mi_string	*r = "clipND";
	char		*cp, buf[256];
	double	delta[16], tE, tL;
	int	i, visible = TRUE;


	cp = buf;
	fmtSPBCoords(pointT, nDims, p0, buf);
	cp += strlen(buf);
	fmtSPBCoords(pointT, nDims, p1, cp);
	cp += strlen(cp);
	fmtSPBCoords(rectT, nDims, rCoords, cp);

	/* Initial Parametric Line Values */
	tE = 0.0;
	tL = 1.0;

	/* Call clipT twice for each dimension
	 * ANY failure means we're done
	 */
	for (i=0; i<nDims; i++)
	{
		/* Compute delta for this dimension */
		delta[i] = p1[i] - p0[i];

		if (clipT(delta[i], rCoords[i] - p0[i], &tE, &tL) == TRUE)
		{
			if (clipT(-delta[i], p0[i] - rCoords[i+nDims], &tE, &tL) == FALSE)
			{
				visible = FALSE;
				break;
			}
		}
		else
		{
			visible = FALSE;
			break;
		}
	}


#ifdef	LATERDEF
	/* Compute Intersection Points and return them */
	if (visible)
	{
		if (tL < 1.0)
			for (i=0; i< nDims; i++)
				p1[i] = p0[i] + tL * delta[i];
		if (tE > 0)
			for (i=0; i<nDims; i++)
				p0[i] = p0[i] + tE * delta[i];
	}
#endif

	return(visible);
}


#ifdef __cplusplus

}
#endif
