/*
** Definition File Name:
**	bldGeneric.h
**
** Description:
**	This file contains INFORMIX BladeSmith generated (MOSTLY!)
** constants, macros and function prototypes.  The error/trace macros
** have been modified for use w/ a Generic Spatial Blade.
**
** Note:
**	USR_BLD_NAME needs to be set in Makefile
**
** Special Note: This file should not be  modified.
**	No merging is performed on this header file.  It
**	is regenerated each time the project is written.
*/

#ifndef HDR_bldGeneric_H
#define HDR_bldGeneric_H


#ifdef __cplusplus

extern "C"
{

#endif

/* UN*X Includes */
#include <ctype.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stddef.h>
#include <fcntl.h>	/* For IDN_LogMsg */
#include <errno.h>	/* For IDN_LogMsg */

/* Informix Includes */
#include <ifxgls.h>
#include <mi.h>		/* Prototypes for public functions */
#include <minmdur.h>
#include <memdur.h>
#include <minmprot.h>	/* Prototypes for semi-semi-public functions */
#include <mitypes.h>
#include <milib.h>
#include <miami.h>

/*
**  Configure tracing by setting TRACE_DEBUG_XRtree
**  to 0 to completely disable tracing or 1 to  enable
**  tracing.  This define may be set from the compiler
**  command line by using the -DTRACE_DEBUG_XRtree=0 flag.
*/
#ifndef TRACE_DEBUG_XRtree
#define TRACE_DEBUG_XRtree 1
#endif

	/* Default Trace Class  and Level */
#define	TRC_CLASS	"__myErrors__"
#define	TRC_THRESH	20

#ifndef DBDK_LOHSIZE
#define DBDK_LOHSIZE		sizeof(MI_LO_HANDLE)
#define DBDK_LOBINFNSIZE	DBDK_LOHSIZE
#endif

/* This data structure returned by LOhandles. */
typedef struct
{
	mi_integer	nlos;	/* Number of large object handles. */
	MI_LO_HANDLE	los[1];	/* Valid large object handles.     */
} MI_LO_HANDLES;

/*
**	Large object file name mask.  '?' is a wild-card that
**	is filled in when a large object is written to disk.
*/
#define LO_FN_MASK	"????????.lo"

/*	Error messages
**
**	English  versions  of  these error messages  are  automatically
**	added to the  syserrors  table as part of your DataBlade module
**	registration.  If you do  not  like the  default  messages, you
**	can create new errors  and  change  these  defines to use  your
**	new codes. You can not, however, change the text of the default
**	messages because they are shared by other DataBlade modules.
*/
#define ERRORMESG1	"UGEN1"
#define ERRORMESG2	"UGEN2"
#define ERRORMESG3	"UGEN3"
#define ERRORMESG4	"UGEN4"
#define ERRORMESG5	"UGEN5"
#define ERRORMESG6	"UGEN6"
#define ERRORMESG7	"UGEN7"
#define ERRORMESG8	"UGEN8"
#define ERRORMESG9	"UGEN9"
#define ERRORMESG10	"UGENA"
#define ERRORMESG11	"UGENB"
#define ERRORMESG12	"UGENC"
#define ERRORMESG13	"UGEND"
#define ERRORMESG14	"UGENE"
#define ERRORMESG15	"UGENF"
#define ERRORMESG16	"UGENG"
#define ERRORMESG17	"UGENH"
#define ERRORMESG18	"UGENI"
#define ERRORMESG19	"UGENJ"

/* Use DBDK_TRACE to direct trace messages to the trace file. */
#if TRACE_DEBUG_XRtree
#define DBDK_TRACE		(1 << 16)
#else
#define DBDK_TRACE		0
#endif

/*
** Print a message to the trace file and for  the user.
** N.B.: This macro uses Conn.  Your  function  must
**       declare Conn as MI_CONNECTION * and  either
**       open the connection or set it to NULL.
*/
#define DBDK_TRACE_ERROR(Caller, ErrNo, ErrLevel)	\
			Gen_Trace			\
			(				\
				Conn,			\
				Caller,			\
				__FILE__,		\
				__LINE__,		\
				ErrNo,			\
				USR_BLD_NAME,		\
				ErrLevel,		\
				MI_SQL | DBDK_TRACE	\
			);

/* Print a message to the trace file. */
#if TRACE_DEBUG_XRtree

/*
** Print a message to the trace file.
** N.B.: This macro uses Conn.  Your  function  must
**       declare Conn as MI_CONNECTION * and  either
**       open the connection or set it to NULL.
*/
#define DBDK_TRACE_MSG(Caller, ErrNo, ErrLevel)		\
			Gen_Trace			\
			(				\
				Conn,			\
				Caller,			\
				__FILE__,		\
				__LINE__,		\
				ErrNo,			\
				USR_BLD_NAME,		\
				ErrLevel,		\
				DBDK_TRACE		\
			);

#else

#define DBDK_TRACE_MSG(Caller, ErrNo, ErrLevel)

#endif

/* These macros are used on entry to, and on exit from, a function. */
#define DBDK_TRACE_ENTER( Caller )  DBDK_TRACE_MSG( Caller, ERRORMESG13, 20 )
#define DBDK_TRACE_EXIT( Caller )   DBDK_TRACE_MSG( Caller, ERRORMESG14, 20 )

/*
**	Interval types.
*/
#define YEAR_TO_MONTH   1
#define DAY_TO_SECOND   2


/*
** If this is going to be a windows dll, functions to be used by other programs
** must be exported. Also define the slash character for file paths. 
*/
#ifdef _WIN32
#define DLL_EXPORT __declspec(dllexport)
#define PATH_SLASH      "\\"
#else
#define DLL_EXPORT
#define PATH_SLASH      "/"
#endif


/* Function prototypes. */
mi_integer	Gen_nstrwords( gl_mchar_t *, mi_integer );
mi_integer	myStartTrace(mi_lvarchar *, mi_integer, MI_FPARAM *);
mi_integer	myOutputResults(MI_CONNECTION *, char *, char *, char *, char *, int *, int *);

gl_mchar_t * Gen_sscanf
(
	MI_CONNECTION *                    Gen_Con,
	char *                             Gen_Caller,
	gl_mchar_t *                       Gen_InData,
	mi_integer                         Gen_InDataLen,
	mi_integer                         Gen_Width,
	char *                             Gen_Format,
	char *                             Gen_Result
);

void       Gen_LoadLOFromFile
(
	MI_CONNECTION *                    Gen_Con,
	char *                             Gen_Caller,
	char *                             Gen_LOFile,
	MI_LO_HANDLE *                     Gen_pLOh
);

void Gen_StoreLOToFile
(
	MI_CONNECTION *                    Gen_Con,
	char *                             Gen_Caller,
	char *                             Gen_LOFile,
	MI_LO_HANDLE *                     Gen_pLOh
);

void Gen_Trace
(
	MI_CONNECTION *                    Conn,
	char *                             Caller,
	char *                             FileName,
	mi_integer                         LineNo,
	char *                             MsgNo,
	char *                             Class,
	mi_integer                         Threshold,
	mi_integer                         MsgType
);

#endif

#ifdef __cplusplus

}

#endif

