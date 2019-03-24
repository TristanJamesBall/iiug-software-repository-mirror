/*
** Module Name:
**      bldSpatialMethods.c
**
** Description:
**      This module contains INFORMIX DataBlade API procedures for the
** R-tree search capability of the XSpatial Blade.
**
** Notes:
**	This module contains OPS(Shape_t, Shape_t) functions.
** Many OBJ x OBJ of Strategy and Support functions still have to be written.
**
** Functions:
**
**	Strategy Functions
**	mi_boolean	spbOverlaps(mi_bitvarying *, mi_bitvarying *);
**	mi_boolean	spbEquals(mi_bitvarying *, mi_bitvarying *);
**	mi_boolean	spbContains(mi_bitvarying *, mi_bitvarying *);
**	mi_boolean	spbWithin(mi_bitvarying *, mi_bitvarying *);
**	mi_boolean	spbNearest(mi_bitvarying *, mi_bitvarying *);
**	mi_boolean	spbKNabors(mi_integer, mi_bitvarying *);
**
**	Support Functions
**	mi_integer	sbpUnion(mi_bitvarying *, mi_bitvarying *, mi_bitvarying *);
**	mi_integer	sbpSize(mi_bitvarying *, mi_double *);
**	mi_integer	sbpInter(mi_bitvarying *, mi_bitvarying *, mi_bitvarying *);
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

/* Forward/External Declarations */
extern	void	fmtSPBObject(Shape_t *objP, char buf[]);

/****************************************************************
**
** Function name:
**	spbOverlaps
**
** Description:
**
** Special Comments:
**	Entrypoint for the SQL routine Overlaps(Shape, Shape) returns boolean.
**
** Parameters:
**	Shape_t	- shape (in index) to check for overlaps
**	Shape_t	- shape (const) to check against index
**
** Return Value:
**	mi_boolean
**
*****************************************************************/
mi_boolean
spbOverlaps(mi_bitvarying *idxObj, mi_bitvarying *constObj, MI_FPARAM *fparam)
{
	mi_boolean	rVal = MI_TRUE;
	Shape_t		*shape1P, *shape2P;
	int		bool1, bool2;



	/* Extract Opague Types from LVarChar's */
	shape1P = (Shape_t *) mi_get_vardata_align((mi_lvarchar *) idxObj, SHAPES_ALIGN);
	shape2P = (Shape_t *) mi_get_vardata_align((mi_lvarchar *) constObj, SHAPES_ALIGN);

	/* Check for Header or Rect Shapes */
	bool1 = shape1P->hdr.tag == headrT || shape1P->hdr.tag == rectT;
	bool2 = shape2P->hdr.tag == headrT || shape2P->hdr.tag == rectT;
	if (bool1 && bool2)
	{
		/* Call RxR Overlap Fct */
		rVal = RectXRect(shape1P, shape2P);
	}
	else
	{
		/* Invoke ShapeXShape via Table */
		rVal = SPPredicateDispatch(
			overlapsTable, MI_TRUE, shape1P, shape2P, fparam);
	}

	return(rVal);
}


/****************************************************************
**
** Function name:
**      spbCompare
**
** Description:
**	Opague type Shape comparison function
**
** Special Comments:
**	Called by SQL function Compare
**
** Parameters:
**	Shape	- Shape (in index) to check for Equals
**	Shape	- Shape (const) to check against index
**
** Return Value:
**	0	- idxObj = constObj (same type, same dim, bitwise compare)
**	1	- idxObj > constObj
**	-1	- idxObj < constObj
**
*****************************************************************/
mi_integer
spbCompare (mi_bitvarying *idxObj, mi_bitvarying *constObj, MI_FPARAM *fparam)
{
	MI_CONNECTION	*Conn = NULL;
	mi_integer	rVal = 0;
	mi_string	*r = "spbCompare";
	Shape_t		*shape1P, *shape2P;
	int		nDims, slen;



	/* Extract Opague Types from LVarChar's */
	shape1P = (Shape_t *) mi_get_vardata_align((mi_lvarchar *) idxObj, SHAPES_ALIGN);
	shape2P = (Shape_t *) mi_get_vardata_align((mi_lvarchar *) constObj, SHAPES_ALIGN);

	/* Note: (from Shapes2 demo)
	 * If the two shapes compared are different, then they are compared
	 * and their order in the ShapeTypeEnum determines which shape
	 * is greater, else, a bitwise compare is done of their data.
	 * 
	 * Before bitwise compare, a dimension comparison is done.
	 */
	nDims = shape1P->hdr.nDims;
	if (shape1P->hdr.tag != shape2P->hdr.tag)
		rVal = (shape1P->hdr.tag > shape2P->hdr.tag) ? 1 : -1;
	else if (nDims != shape2P->hdr.nDims)
		rVal = (nDims > shape2P->hdr.nDims) ? 1 : -1;
	else
	{
		switch(shape1P->hdr.tag)
		{
		case pointT:
			slen = nDims * sizeof(mi_double);
			break;
		case circleT:
			slen = (nDims + 1)  * sizeof(mi_double);
			break;
		case headrT:
		case hlsegT:
		case lsegT:
		case rectT:
		case ellipseT:
			slen = 2 * nDims * sizeof(mi_double);
			break;
		case polyT:
			slen = (shape1P->hdr.nEdges + 1) * nDims * sizeof(mi_double);
			break;
		case polylT:
			slen = shape1P->hdr.nEdges * nDims * sizeof(mi_double);
			break;
		default:
			DBDK_TRACE_ERROR( "spbCompare", ERRORMESG1, 10 );
		}
		rVal = memcmp((const void *) &(shape1P->data),
			(const void *) &(shape2P->data),
			slen);
		if (rVal > 0)
			rVal = 1;
		else if (rVal < 0)
			rVal = -1;
	}

	return(rVal);
}


/****************************************************************
**
** Function name:
**	spbEquals
**
** Description:
**
** Special Comments:
**	Entrypoint for the SQL routine Equals(Shape, Shape) returns boolean.
**
** Parameters:
**	Shape	- Shape (in index) to check for Equals
**	Shape	- Shape (const) to check against index
**
** Return Value:
**	mi_boolean
**
*****************************************************************/
mi_boolean
spbEquals(mi_bitvarying *idxObj, mi_bitvarying *constObj, MI_FPARAM *fparam)
{
	/* Call spbCompare to perform the comparison */
	return ((mi_boolean)
		(0 == spbCompare(idxObj, constObj, fparam)));
}


/****************************************************************
**
** Function name:
**	spbContains
**
** Description:
**	This function determines if Shape 1 (parm 1) CONTAINS Shape 2.
**
** Special Comments:
**	Entrypoint for the SQL routine Contains(Shape, Shape) returns boolean.
** 
**
** Parameters:
**	Shape_t	- Shape (in index) to check for containment
**	Shape_t	- Shape to check 
**
** Return value:
**	mi_boolean
**
*****************************************************************/
mi_boolean
spbContains(mi_bitvarying *obj1P, mi_bitvarying *obj2P, MI_FPARAM *fparam)
{
	mi_boolean      done = MI_FALSE, rVal = MI_TRUE;
	Shape_t		*shape1P, *shape2P;
	int		nDims, type;



	/* Extract Opague Types from LVarChar's */
	shape1P = (Shape_t *) mi_get_vardata_align((mi_lvarchar *) obj1P, SHAPES_ALIGN);
	shape2P = (Shape_t *) mi_get_vardata_align((mi_lvarchar *) obj2P, SHAPES_ALIGN);

	/* CONTAINS Algorithm
	** This function determines if shape 1 (arg 1) contains shape 2 (arg 2).
	** If the first region is a point, then NULL value is returned.
	** Otherwise, we return the true only if the objects are of the same
	** dimensionality and second region is completely contained in the
	** first.
	*/
	nDims = shape1P->hdr.nDims;
	type = (int) shape1P->hdr.tag;
	switch (shape1P->hdr.tag)
	{
	case pointT:
		mi_fp_setreturnisnull((fparam), 0, MI_TRUE);
		done = MI_TRUE;
		break;
	case headrT:
		/* Note: Invoke OVERLAP Predicate for Internal nodes */
		rVal = RectXRect(shape1P, shape2P);
		done = MI_TRUE;
		break;
	default:
		if (type < (int) headrT || type > (int) polylT)
		{
			mi_fp_setreturnisnull((fparam), 0, MI_TRUE);
			done = MI_TRUE;
		}
		break;
	}

	/* Compute Containment of Non-Rect Leaf Objects */
	if (!done)
	{
		/* Invoke ShapeIShape via Table */
		rVal = SPPredicateDispatch(
			containsTable, MI_FALSE, shape2P, shape1P, fparam);
	}

	return(rVal);
}


/****************************************************************
**
** Function name:
**      spbWithin
**
** Description:
**
** Special Comments:
**      Entrypoint for the SQL routine Within(Shape, Shape) returns boolean.
**
** Parameters:
**	Shape_t	- Shape (in index) to check for Within
**	Shape_t	- Shape (const) to check against index
**
** Return Value:
**	mi_boolean
**
*****************************************************************/
mi_boolean
spbWithin(mi_bitvarying *idxObj, mi_bitvarying *constObj, MI_FPARAM *fparam)
{
	MI_CONNECTION	*Conn = NULL;
	mi_string	*r = "spbWithin";
	mi_boolean	rVal = MI_FALSE;
	Shape_t		*shape1P, *shape2P;


	DPRINTF(TRC_CLASS, TRC_THRESH, ("%s: entering function",r));

	/* Extract Opague Types from LVarChar's */
	shape1P = (Shape_t *) mi_get_vardata_align((mi_lvarchar *) idxObj, SHAPES_ALIGN);
	shape2P = (Shape_t *) mi_get_vardata_align((mi_lvarchar *) constObj, SHAPES_ALIGN);

	/* WITHIN Algorithm
	** Return NULL if 2nd shape is non-region or of less dimension
	** than the first one.  Otherwise, execute shape INSIDE fct
	** via indirection function.
	*/
	if (shape2P->hdr.tag == pointT || shape2P->hdr.nDims < shape1P->hdr.nDims)
	{
		mi_fp_setreturnisnull((fparam), 0, MI_TRUE);
	}
	else if (shape1P->hdr.tag == headrT)
	{
		/* Invoke RectXRect Directly for Internal Node */
		rVal = RectIRect(shape1P, shape2P);
	}
	else
	{
		/* Invoke ShapeIShape via Table */
		rVal = SPPredicateDispatch(
			containsTable, MI_FALSE, shape1P, shape2P, fparam);
	}

	DPRINTF(TRC_CLASS, TRC_THRESH, ("%s: leaving function",r));
	return(rVal);
}



/****************************************************************
**
** Function name:
**      spbNearest
**
** Description:
** 	Find spatial object Nearest to a given point
**
** Special Comments:
**	This is currently only a placeholder. 'k Nearest to Pnt' is
** passed to eXternal RTree in 'initScan' which does the evaluation
** internally.
**
** Parameters:
**	Shape_t	- Shape (in index) to check for Within
**	Point_t	- Point from which to start searching
**
** Return Value:
**	mi_boolean
**
*****************************************************************/
mi_boolean
spbNearest(mi_bitvarying *spobj, mi_bitvarying *point, MI_FPARAM *fparam)
{
	MI_CONNECTION	*Conn = NULL;
	mi_string	*r = "spbNearest";
	mi_boolean	rVal = MI_FALSE;
	Shape_t		*shapeP, *pointP;

	/* Extract Opague Types from LVarChar's
	shapeP = (Shape_t *) mi_get_vardata_align((mi_lvarchar *) spobj, SHAPES_ALIGN);
	pointP = (Shape_t *) mi_get_vardata_align((mi_lvarchar *) point, SHAPES_ALIGN);
	*/

	DPRINTF(TRC_CLASS, TRC_THRESH, ("%s: Entering Function", r));

	return(rVal);
}


mi_boolean
spbKNabors (mi_integer k, mi_bitvarying *spobj, MI_FPARAM *fparam)
{
	MI_CONNECTION	*Conn = NULL;
	mi_string	*r = "spbKNabors";
	mi_boolean	rVal = MI_FALSE;

	DPRINTF(TRC_CLASS, TRC_THRESH, ("%s: Entering Function", r));

	return(rVal);
}


/****************************************************************
**
** R-TREE SUPPORT FUNCTIONS
****************************************************************/

/****************************************************************
**
** Support Function name:
**	spbUnion
**
** Description:
**	Construct the Union of the MBRs of two spatial objects
** Used by builtin Rtree index creation
**
** Special Comments:
**      Entrypoint for the SQL routine Union(Obj1, Obj2, Obj3)
**
** Parameters:
**	sobj1	- 1st (source) object in union
**	sobj2	- 2nd (source) object in union
**	dobj	- returned (destination) object
**
** Return Value:
**	mi_integer
**
*****************************************************************/
mi_integer
spbUnion(mi_bitvarying *sobj1, mi_bitvarying *sobj2, mi_bitvarying *dobj, MI_FPARAM *fparam)
{
	MI_CONNECTION	*Conn = NULL;
	mi_string	*r = "spbUnion";
	mi_double	databuf[32];
	mi_integer	i, nDims, size, rVal = 1;
	fixShape_t	tShape1, tShape2;
	Shape_t		*sobj1P, *sobj2P, *dobjP;

#ifdef	DEBUG
	char		buf[512];
#endif


	/* Extract Opague Types from LVarChar's */
	sobj1P = (Shape_t *) mi_get_vardata_align((mi_lvarchar *) sobj1, SHAPES_ALIGN);
	sobj2P = (Shape_t *) mi_get_vardata_align((mi_lvarchar *) sobj2, SHAPES_ALIGN);
	dobjP = (Shape_t *) mi_get_vardata_align((mi_lvarchar *) dobj, SHAPES_ALIGN);
	nDims = sobj1P->hdr.nDims;
	size = nDims * 2 * sizeof(mi_double);

	if (sobj1P->hdr.nDims != sobj2P->hdr.nDims)
	{
		DPRINTF(TRC_CLASS, TRC_THRESH, ("%s: NDIMS diff! [%d] %d]",
			r, sobj1P->hdr.nDims, sobj2P->hdr.nDims));
	}

	/* Fill in Header Info for Returned Object
	 * Always needs to be done.
	 */
	dobjP->hdr.tag = headrT;
	dobjP->hdr.flag = 0;
	dobjP->hdr.nDims = nDims;
	dobjP->hdr.nEdges = sobj1P->hdr.nEdges;

	/* This is a 'self-union', which is how the rtree determines how
	 * big your header structure is.
	 */
	if (sobj1P == sobj2P)
	{
		DPRINTF(TRC_CLASS, TRC_THRESH, ("%s: self union", r));

		/* If source obj is a leaf obj construct and return MBR */
		if (sobj1P->hdr.tag != headrT && sobj1P->hdr.tag != rectT)
			spbComputeMBR(sobj1P, dobjP);

		/* Otherwise, just copy the data */
		else
			memcpy((char *) &(dobjP->data[0]),
				(char *) &(sobj1P->data[0]), size);
	}

	/* Caution!  sobj1, sobj2 and dobj may share memory!
	 * So, form MBR in local memory THEN copy it to result obj
	 *
	 * Compute MBR of 2 internal nodes
	 * Note: must be of same dimension.
	 */
	else
	{
		/* If either source obj is other than a rect, compute MBR */
		if (sobj1P->hdr.tag != headrT && sobj1P->hdr.tag != rectT)
		{
			spbComputeMBR(sobj1P, (Shape_t *) &tShape1);
			sobj1P = (Shape_t *) &tShape1;
		}
		if (sobj2P->hdr.tag != headrT && sobj2P->hdr.tag != rectT)
		{
			spbComputeMBR(sobj2P, (Shape_t *) &tShape2);
			sobj2P = (Shape_t *) &tShape2;
		}


		for (i=0; i<nDims; i++)
		{
			/* Compare 1st coords in ith dimension */
			if (sobj1P->data[i] < sobj2P->data[i])
				databuf[i] = sobj1P->data[i];
			else
				databuf[i] = sobj2P->data[i];

			/* Compare  2nd coords in ith dimension */
			if (sobj1P->data[i+nDims] > sobj2P->data[i+nDims])
				databuf[i+nDims] = sobj1P->data[i+nDims];
			else
				databuf[i+nDims] = sobj2P->data[i+nDims];
		}

		/* Bulk Copy data from buffer to dest obj */
		memcpy((char *) &(dobjP->data[0]),
			(char *) &databuf[0], size);
	}

#ifdef	DEBUG
	fmtSPBObject(dobjP, buf);
	DPRINTF(TRC_CLASS, TRC_THRESH, ("%s: %s\n", r, buf));
#endif

	/* Set Size of Internal node (must be fixed size)
	 * Note: Only *needs* to be done for Self-Union but earlier versions
	 * of ILLUSTRA Rtrees had problems.
	 */
	size += sizeof(ShapeHdr);
	mi_set_varlen((mi_lvarchar *) dobj, size);

	return(rVal);
}


/****************************************************************
**
** Support Function name:
**      spbSize
**
** Description:
**
** Special Comments:
**      Entrypoint for the SQL routine Size(Shape) returns boolean.
**
** Parameters:
**	obj	- rshape (in index) to check for Size
**	objSize	- size of object (returned)
**
** Return Value:
**	mi_boolean
**
*****************************************************************/
mi_integer
spbSize(mi_bitvarying *Obj, mi_double *objSize, MI_FPARAM *fparam)
{
	mi_double	size = 1.0;
	mi_integer	rVal = 1;
	fixShape_t	tShape;
	Shape_t		*objP;
	int		i, oSize, nDims;


	/* Extract Opague Type from LVarChar */
	objP = (Shape_t *) mi_get_vardata_align((mi_lvarchar *) Obj, SHAPES_ALIGN);


	/* This function is only called to compute internal object size
	 * Note: '0' size is problematic.  It is only valid if SIZE()
	 * followed INTER() and the 2 Rects didn't intersect (overlap).
	 * In other cases return EPSILON.
	 */

	/* %%%% Header Flag Sleaze %%%% */
	if (objP->hdr.flag == 1)
	{
		/* Sleaze Flag Set
		 * This call follows INTER() call.  Return '0'
		 */
		*objSize = 0.0;
	}
	else
	{
		nDims = objP->hdr.nDims;

		/* If source obj is other than a rect, compute MBR */
		if (objP->hdr.tag != headrT && objP->hdr.tag != rectT)
		{
			spbComputeMBR(objP, (Shape_t *) &tShape);
			objP = (Shape_t *) &tShape;
		}

		/* ComputeSize of MBR of Object */
		for(i=0; i<nDims; i++)
			size *= (objP->data[i+nDims] - objP->data[i]);

		if (size < SPB_EPSILON)
			size = SPB_EPSILON;
		*objSize = size;

		oSize = nDims * 2 * sizeof(mi_double) + sizeof(ShapeHdr);
	}

	return(rVal);
}


/****************************************************************
**
** Support Function name:
**      spbInter
**
** Description:
**
** Special Comments:
**      Entrypoint for the SQL routine Inter(Shape, Shape) returns boolean.
**
** Parameters:
**	sObj1	- 1st source object to intersect
**	sObj2	- 2nd source object to intersect
**	dObj	- destination object
**
** Return Value:
**	mi_boolean
**
*****************************************************************/
mi_integer
spbInter(mi_bitvarying *sObj1, mi_bitvarying *sObj2, mi_bitvarying *dObj, MI_FPARAM *fparam)
{
	MI_CONNECTION	*Conn = NULL;
	mi_string	*r = "spbInter";
	mi_integer	rVal = 1;
	Shape_t		*sobj1P, *sobj2P, *dobjP;
	fixShape_t	tShape1, tShape2;
	int		i, j, size, nDims;

#ifdef	DEBUG
	char		buf[512];
#endif

	DPRINTF(TRC_CLASS, TRC_THRESH, ("%s: entering function",r));

	/* Extract Opague Types from LVarChar's */
	sobj1P = (Shape_t *) mi_get_vardata_align((mi_lvarchar *) sObj1, SHAPES_ALIGN);
	sobj2P = (Shape_t *) mi_get_vardata_align((mi_lvarchar *) sObj2, SHAPES_ALIGN);
	dobjP = (Shape_t *) mi_get_vardata_align((mi_lvarchar *) dObj, SHAPES_ALIGN);

	nDims = sobj1P->hdr.nDims;
	size = nDims * 2 * sizeof(mi_double);
	dobjP->hdr.tag = headrT;
	dobjP->hdr.flag = 0;
	dobjP->hdr.nDims = nDims;

	/* The Destination Object is always an internal node (i.e. rect)
	 * but the source objects my not be. So, sheck them and compute
	 * MBR if necessary.
	 */
	
	/* If either source obj is other than a rect, compute MBR */
	if (sobj1P->hdr.tag != headrT && sobj1P->hdr.tag != rectT)
	{
		spbComputeMBR(sobj1P, (Shape_t *) &tShape1);
		sobj1P = (Shape_t *) &tShape1;
	}
	if (sobj2P->hdr.tag != headrT && sobj2P->hdr.tag != rectT)
	{
		spbComputeMBR(sobj2P, (Shape_t *) &tShape2);
		sobj2P = (Shape_t *) &tShape2;
	}


	/* Construct Dest Obj as Intersection of Source MBRs */
	for (i=0; i<nDims; i++)
	{
		j = i+nDims;
		if (sobj1P->data[i] > sobj2P->data[j] ||
			sobj1P->data[j] < sobj2P->data[i])
		{
			rVal = 0;
			break;
		}
		else
		{
			dobjP->data[i] =
				(sobj1P->data[i] > sobj2P->data[i]) ?
				sobj1P->data[i] : sobj2P->data[i];
			dobjP->data[j] =
				(sobj1P->data[j] < sobj2P->data[j]) ?
				sobj1P->data[j] : sobj2P->data[j];
		}
	}

	/* If no Intersect, 0 out dist obj (just in case) and 'mark'
	 * the object.
	 * Note: hmm looks like I need 'flag' field
	 */
	if (!rVal)
	{
		dobjP->hdr.flag = 1;
		/*memset((char *) &(dobjP->data[0]), '\0', size);*/
	}

#ifdef	DEBUG
	fmtSPBObject(dobjP, buf);
	DPRINTF(TRC_CLASS, TRC_THRESH, ("%s:\n%s\n", r, buf));
#endif

	/* Set size of Destination Obj (N-D rect size) */
	size += sizeof(ShapeHdr);
	mi_set_varlen( (mi_lvarchar *) dObj, size);

	DPRINTF(TRC_CLASS, TRC_THRESH,
		("%s: leaving function, size [%d]",
			r, mi_get_varlen((mi_lvarchar *) dObj)));
	return(rVal);
}


#ifdef __cplusplus

}
#endif
