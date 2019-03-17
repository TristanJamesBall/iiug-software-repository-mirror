/* must use C style #define and comments in here since not seen by 4gl */
#define TRUE	1
#define FALSE	0

#define DT_canon	100
#define DT_aggregate	101
#define PT_canon	0
#define PT_aggregate	1
#define PT_sub_prop	2
#define PT_sub		3
#define PT_sec_prop	4
#define PT_claim_prop	5
#define NT_canon	200	/* 200 so mk_id can handle these too */
#define NT_aggregate	201	/* w/o conflicting with DT, PT, etc. */
#define AT_canon	300
#define AT_aggregate	301
#define CT_canon	400
#define CT_aggregate	401
#define ACT_none	0
#define ACT_insert	1000000
#define ACT_update	1
#define ACT_error	-1000000
#define COMMENTLEN	80
#define NAMELEN		36
#define DATELEN		10
#define QUERYLEN	160
#define PATTERNLEN	40
#define RECDATALEN	50
#define PROPDATALEN	80

#define OOPSLEN 50
#define OOPSWID 60
#define WAITLEN 12
#define WAITWID 16

#define DISPATTR green
#define INPATTR white
#define POPUPATTR yellow
#define ARROWATTR yellow, reverse

#define FIXPAT(var)	if length(var) = 0 then let var = "*" end if
#define NULLFIX(var)	if length(var) = 0 then let var = " " end if

#define PE_ERROR	0
#define PE_OK		1
#define PE_NOEDIT	2
#define PE_VACATED	3
#define PE_NONPOST	4
#define PE_SOFTERR	5

#define ERR_NONE	0
#define ERR_SOFT	1
#define ERR_HARD	2
