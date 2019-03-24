/*      USER DEFINED OPAGUE SPATIAL TYPES
*****************************************/
#define MAX_SH_COORDS   64

typedef	double	mi_double;

typedef enum
{
        pointT = 1,     /* N-d Point */
        hlsegT,         /* N-d Horiz Line Seg */
        lsegT,          /* N-d Line Segment */
        rectT,          /* N-d Rectangle */
        circleT,        /* N-d Circle (shpere) */
        ellipseT,       /* N-d Ellipse (ellipsiod) */
        polyT,          /* N-d Polygon (polyhedron) */
        polylT,         /* N-d Multi-segment Line */
        headrT          /* N-d Generic Shape */
}
ShapeTypeEnum;


typedef struct
{
        ShapeTypeEnum   tag;
        short           nDims;
        short           nSides;
        /* MBR - for later use
        mi_double       xmin, ymin;
        mi_double       xmax, ymax;
        */
}
ShapeHdr;


typedef struct
{
        ShapeHdr        hdr;
        mi_double       data[MAX_SH_COORDS];
}
fixShape_t;

typedef struct
{
        ShapeHdr        hdr;
        mi_double       data[256];
}
Shape_t;

