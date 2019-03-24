/*
** Module Name:
**	bldDebugProcs.c
**
** Description:
**	This module contains procs to help debug the SpatialND blade
*/

/*
**  The following is placed here to insure
**  that name "mangling" does not occur.
*/


/* Include SpatialND Class Definitions */
#include "bldGeneric.h"
#include "bldSpatialTypes.h"

#ifdef __cplusplus

extern "C"
{
#endif

/****************************************************************************************
** Debug Formatting Functions
*/

void
fmtSPBObject(Shape_t *objP, char buf[])
{
	char	*cp = buf;

	sprintf(buf,
		"Object:\tType [%s (%d)] Flag [%d] NDims [%d] NEdges [%d]\n\t",
		ShapeTypes[objP->hdr.tag].typeName,
		(int) objP->hdr.tag,
		(int) objP->hdr.flag,
		(int) objP->hdr.nDims,
		(int) objP->hdr.nEdges);
	cp += strlen(buf); *cp = ' ';
	xrtFormatShape(cp, objP, 0);
}

void
fmtSPBCoords(int type, int nDims, double coords[], char buf[])
{
	char	*cp = buf;
	int	i, j;

	switch (type)
	{
	case pointT:
		*cp++ = '(';
		for (i=0; i<nDims; i++)
		{
			sprintf(cp, "%f ", coords[i]);
			cp += strlen(cp);
		}
		*(cp-1) = ')';
		break;
	case lsegT:
	case rectT:
		*cp++ = '(';
		for (i=0; i<nDims; i++)
		{
			sprintf(cp, "%f ", coords[i]);
			cp += strlen(cp);
		}
		*(cp-1) = ',';
		*cp++ = ' ';
		for (i=0; i<nDims; i++)
		{
			sprintf(cp, "%f ", coords[i+nDims]);
			cp += strlen(cp);
		}
		*(cp-2) = ')';
		break;
	}
}

#ifdef __cplusplus

}

#endif
