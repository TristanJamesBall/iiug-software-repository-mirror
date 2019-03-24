/*
|| Module Name:
||	genShapeData.c
||
|| Description:
||	This program generates equally spaced Shape (point, line,
|| rect, circle, ellipse) data in an M1 x M2 ... Mn grid of dimension
|| N and Mi separation Pi.
||
|| Input:
||	Filename	- file name of output file
||	Shape		- int num of shape type
||	NDims		- num of dimensions
||	M0...Mn Min	- min value in each of NDims
||	M0...Mn Max	- max value in each of NDims
||	M0...Mn Step	- increment value in each of NDims
||
|| Output:
||	File filled w/ Informix loadable shape data
*/

#include <stdio.h>
#include "spatialTypes.h"


#define		MAXDIMS	10
#define		MYBUFSIZ	255

/* Cheesy Input Scan Format String */
char	*fmts[MAXDIMS];

/* Define Global Stack Type */
typedef	int	CRD_TYPE;
typedef
struct stk_type
{
	int		stkp;
	int		dim[MAXDIMS];
	CRD_TYPE	val[MAXDIMS];
}	CSTACK;

/* Forward Declarations */
void	processTuple(int, int, int *, int *, char *);
void	initStack(CSTACK *stackP);
void	dumpStack(CSTACK *stackP);
int	push(CSTACK *stackP, int dim, CRD_TYPE val);
int	pop(CSTACK *stackP);

main (int argc, char *argv[])
{
	FILE		*fp;
	char		*cp , inbuf[MYBUFSIZ+1], outBuf[MYBUFSIZ];
	CSTACK		stack, *stackP;
	CRD_TYPE	mMin[MAXDIMS], mMax[MAXDIMS], mStep[MAXDIMS],
			mCur[MAXDIMS];
	int		i, done, nDims, intShape;


	/* Idiot Check No of Args and give usage */
	if (argc != 4)
	{
		fprintf(stderr, "Usage: %s Shape NumDims Filename\n", argv[0]);
		fprintf(stderr, "\tShapes (1 = point, 3 = Seg, 4 = rect)\n");
		exit(1);
	}

	/* Check for valid Shape, NumDims and FileName */
	intShape = atoi(argv[1]);
	if (intShape < 1 || intShape > 4)
	{
		fprintf(stderr, "Invalid shape type: values 1-4 (point, hseg, seg, rect)\n");
		exit(2);
	}
	nDims = atoi(argv[2]);
	if (nDims < 1 || nDims > MAXDIMS)
	{
		fprintf(stderr, "Invalid No. of Dims: Values are [1 to %d]\n",
			MAXDIMS);
		exit(3);
	}
	if ((fp = fopen(argv[3], "w")) == NULL)
	{
		fprintf(stderr, "Unable to open %s to write.\n", argv[3]);
		exit(4);
	}

	/* Init Cheesy input format string */
	fmts[0] = "%d\n";
	fmts[1] = "%d %d\n";
	fmts[2] = "%d %d %d\n";
	fmts[3] = "%d %d %d %d\n";
	fmts[4] = "%d %d %d %d %d\n";
	fmts[5] = "%d %d %d %d %d %d\n";
	fmts[6] = "%d %d %d %d %d %d %d\n";
	fmts[7] = "%d %d %d %d %d %d %d %d\n";
	fmts[8] = "%d %d %d %d %d %d %d %d %d\n";
	fmts[9] = "%d %d %d %d %d %d %d %d %d %d\n";

	/* Read in Min, Max and Setp Arrays */
	printf("Enter %d Blank separated Min Values: ", nDims);
	fgets(inbuf, BUFSIZ, stdin);
	sscanf(inbuf,
		fmts[nDims-1],
		&mMin[0], &mMin[1], &mMin[2], &mMin[3], &mMin[4],
		&mMin[5], &mMin[6], &mMin[7], &mMin[8], &mMin[9]);
	printf("Enter %d Blank separated Max Values: ", nDims);
	fgets(inbuf, BUFSIZ, stdin);
	sscanf(inbuf,
		fmts[nDims-1],
		&mMax[0], &mMax[1], &mMax[2], &mMax[3], &mMax[4],
		&mMax[5], &mMax[6], &mMax[7], &mMax[8], &mMax[9]);
	printf("Enter %d Blank separated Step Values: ", nDims);
	fgets(inbuf, BUFSIZ, stdin);
	sscanf(inbuf,
		fmts[nDims-1],
		&mStep[0], &mStep[1], &mStep[2], &mStep[3], &mStep[4],
		&mStep[5], &mStep[6], &mStep[7], &mStep[8], &mStep[9]);

	fprintf(stderr, "Ndims [%d], Min(%d %d %d %d)\t",
		nDims, mMin[0], mMin[1], mMin[2], mMin[3]);
	fprintf(stderr, "\tMax(%d %d %d %d), Step(%d %d %d %d)\n",
		mMax[0], mMax[1], mMax[2], mMax[3],
		mStep[0], mStep[1], mStep[2], mStep[3]);

	/* Initialize the stack */
	stackP = &stack;
	initStack(stackP);

	/* Init local variables */
	for (i=0; i<nDims; i++)
		mCur[i] = mMin[i];
	i = 0;
	done = 0;

	/* Perform Stack Based Dimension Traversal */
	while (!done)
	{
		while (mCur[i] <= mMax[i])
		{
			if (i == nDims -1)
			{
				processTuple(intShape, nDims, mCur, mStep, outBuf);
				fprintf(fp, "%s\n", outBuf);

				/* Step next */
				mCur[i] += mStep[i];
			}
			else
			{
				if (!push(stackP, i, mCur[i]))
				{
					dumpStack(stackP);
					fflush(stderr);
					exit(4);
				}
				i++;
			}
		}
		/* Reset this level */
		mCur[i] = mMin[i];

		/* Check for completion */
		if ((i = pop(stackP)) < 0)
			done = 1;

		/* Fetch and increment next (higher up) level */
		else
			mCur[i] = stackP->val[i] + mStep[i];
	}

}

void
initStack(CSTACK *stackP)
{
	stackP->stkp = 0;
}

int
push(CSTACK *stackP, int dim, CRD_TYPE val)
{
	if (stackP->stkp >= MAXDIMS)
		return(0);
	else
	{
		stackP->dim[stackP->stkp] = dim;
		stackP->val[stackP->stkp] = val;
	}
	stackP->stkp++;
	return(1);
}

int
pop(CSTACK *stackP)
{
	return(--(stackP->stkp));
}

void
dumpStack(CSTACK *stackP)
{
	int	i;

	fprintf(stderr, "STACK DUMP Stk Ptr [%d], MAX depth [%d]\n",
		stackP->stkp, MAXDIMS);
	for (i=0; i< MAXDIMS; i++)
		fprintf(stderr, "\t Dim [%d], Val [%d]\n", 
			stackP->dim[i], stackP->val[i]);
}


void
processTuple(int shape, int nDims, int coords[], int steps[], char buf[])
{
	Shape_t	tShape;
	int	i;

	tShape.hdr.tag = shape;
	tShape.hdr.nDims = nDims;


	/* Convert input data into Shape Type */
	switch(shape)
	{
	case pointT:
		for (i=0; i<nDims; i++)
			tShape.data[i] = coords[i];
		break;
	case lsegT:
	case rectT:
		for (i=0; i<nDims; i++)
			tShape.data[i] = coords[i] - (double) steps[i] / 2.0;
		for (i=nDims; i<2*nDims; i++)
			tShape.data[i] = coords[i-nDims] + (double) steps[i-nDims] / 2.0;
		break;
	}

	/*
	sprintf(buf, "Shape [%d], NDims [%d], Coords[%d, %d, %d, %d]\n",
		shape, nDims, coords[0], coords[1], coords[2], coords[4]);
	*/
	xrtFormatShape(buf, &tShape);
}



int
xrtFormatShape(char outBuf[], Shape_t *objP)
{
	mi_double	*coords;
	char		*cp;
	int		i, j, nDims, nSides, rtn = 1;


	/* Get No of Dims */
	nDims = objP->hdr.nDims;
	nSides = objP->hdr.nSides;
	coords = objP->data;

	/* Init the output string */
	cp = outBuf;
	*cp++ = '(';


	/* PROGRAMMER's NOTE:
	** Based on the type, we will format the output accordingly
	*/
	switch (objP->hdr.tag)
	{
	case pointT:
		/* Format Point (var dims) into buffer */
		for (i=0; i<nDims; i++)
		{
			sprintf(cp, "%0.3f ", coords[i]);
			cp += strlen(cp);
		}
		break;

	case lsegT:
	case rectT:
		/* Format Segment/Rect  (var dims) into buffer */

		/* Format 1st point */
		for (i=0; i<nDims; i++)
		{
			sprintf(cp, "%0.3f ", coords[i]);
			cp += strlen(cp);
		}

		/* Insert Point separator */
		*(cp -1) = ',';
		*cp++ = ' ';

		/* Format 2nd point */
		for (i=0; i<nDims; i++)
		{
			sprintf(cp, "%0.3f ", coords[i+nDims]);
			cp += strlen(cp);
		}
		break;

	case circleT:
		/* Format Circle (var dims) into buffer */
		for (i=0; i<nDims; i++)
		{
			sprintf(cp, "%0.3f ", coords[i]);
			cp += strlen(cp);
		}

		/* Insert Point/Radius separator */
		*(cp -1) = ',';
		*cp++ = ' ';
		sprintf(cp, "%0.3f ", coords[i+nDims]);
		break;

	case ellipseT:
		/* Format Ellipse  (var dims) into buffer */

		/* Format 1st point */
		for (i=0; i<nDims; i++)
		{
			sprintf(cp, "%0.3f ", coords[i]);
			cp += strlen(cp);
		}

		/* Format Axis Length(s) */
		for (i=0; i<nDims; i++)
		{
			/* Insert Point/Axes separator */
			*(cp -1) = ',';
			*cp++ = ' ';

			sprintf(cp, "%0.3f ", coords[i+nDims]);
			cp += strlen(cp);
		}
		break;

	case polyT:
		/* Format Polygon (var dims, var sides) into buffer
		** Each polygon is of the form
		**	(p11 p12 ... p1n, p21 p22 ... p2n, ..., pm1 pm2 ... pmn)
		** where m = NSides and n = NDims.
		*/

		/* Format each side in outer loop */
		for (j=0; j<nSides; j++)
		{
			/* Format each coordinate in inner loop */
			for (i=0; i<nDims; i++)
			{
				sprintf(cp, "%0.3f ", coords[(j*nDims) + i]);
				cp += strlen(cp);
			}

			/* Insert Point separator */
			*(cp -1) = ',';
			*cp++ = ' ';
		}

		/* Remove trailing ", " */
		cp --;
		break;

	case polylT:
		break;
	default:
		rtn = 0;
		break;
	}

	/* Append ')' and terminate string */
	*(cp -1) = ')';
	*cp = '\0';


	return(rtn);
}

