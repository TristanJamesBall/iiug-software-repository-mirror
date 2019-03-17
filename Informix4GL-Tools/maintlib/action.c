/*****************************************************************************
*
*	SCCS IDENTIFICATION
*   -------------------
*
*	MODULE NAME:	action.c
*	RELEASE:		1.1
*	CREATION DATE:	92/01/27	(YY/MM/DD)
*	PATHNAME:		/users/mhac/visits/c/s.action.c
*	AUTHOR:			Mark Denham, Shadowfax Systems Ltd
*					THIS DOCUMENT CONTAINS SOURCE CODE WHICH IS 
*					THE PROPERTY OF SHADOWFAX SYSTEMS LTD. THIS 
*					SOURCE IS SUPPLIED TO RECIPIENT IN CONFIDENCE.
*			 		INFORMATION CONTAINED HEREIN MAY NOT BE USED, 
*					COPIED OR DISCLOSED IN WHOLE OR IN PART EXCEPT
*					AS PERMITTED BY WRITTEN AGREEMENT SIGNED BY AN 
*					EMPLOYEE OF SHADOWFAX SYSTEMS LTD.
*
*	DESCRIPTION:	This function is used to display a list of function keys
*					at the bottom of the screen.
*
*	Current Date:	92/03/18	(YY/MM/DD)		Time:	15:37:39
*
******************************************************************************
*/

/****************************************************************************/
/*
/* FUNCTION:	action_line
/*
/* AUTHOR:		M Denham, Shadowfax Systems Ltd				DATE: 9-9-90
/*
/* PURPOSE: Prepares the action line for display.
/*
/*
/* PARAMETERS:	cols		integer
/*				mode		integer
/*				act_no		integer
/*
/* RETURNS:		TRUE		Request processed successfully.
/*				FALSE		An error occurred.
/*				act_str		char
/*
/* MODIFICATION LOG
/*
/* NAME			DATE			DESCRIPTION									
/*
/****************************************************************************/

#include <stdio.h>
#include <string.h>

#define NEW		0
#define PREV	-1
#define NEXT	1
#define CLEAR	2
#define TRUE	1
#define FALSE	0
#define MESS_NOT_SELECTED	-1
#define MAX_FKEY_LINES	20

#define FKEY_NEXT	"  F10-NEXT>"
#define FKEY_PREV	"<SF10-PREV  "

static char *action_list[] = {
/*0*/  "F1-Help  ESC-Accept  DEL-Quit  ",

#include "action.h"

	"\0"
};

#ifdef USE_STD_FKEYS
#	define STANDARD_FKEYS	action_list[0]
#else
#	define STANDARD_FKEYS	""
#endif

typedef struct fkey_strp {
	char *s_pos;
	int   no_ch;
};

static int min_msg_size;

int action_line(nargs)
int nargs;
{
	static char *mod_action_line = "@(#) $Header: action.ic,v 1.6 93/07/28 16:43:44 ttrdev Exp $";

	int cols,
		mode,
		act_no;
	char actstr[100],
		 *act_str;

	static struct fkey_strp fkey_list[20];

	static int arr_size, 
				curr_line,
				max_lines;

	static char action_msg[300],
				curr_msg_str[100];

	char *tmp;

	int i,
		rval;

	if( nargs != 3 ) return FALSE;

	popint(&act_no);
	popint(&mode);
	popint(&cols);

	memset(actstr, '\0', sizeof(actstr));
	act_str = actstr;

	if( arr_size == 0 )
		arr_size = arr_len();

	if( min_msg_size == 0 )
		min_msg_size = strlen(action_list[1]);

	switch( mode )
	{
		case NEW:
			if( act_no > arr_size || act_no < 1 ) {
				sprintf(act_str, "action_line(): Action %4d does not exist", act_no);
				rval = FALSE;
				break;
			}
			max_lines = setup_lines(cols, act_no, fkey_list, action_msg);
			curr_line = 0;
			strncpy(act_str, fkey_list[0].s_pos, fkey_list[0].no_ch);
			*(act_str + fkey_list[0].no_ch + 1) = '\0';
			tmp = act_str;
			act_str = act_str + strlen(act_str);
			if( max_lines > 0 ) {
				strcpy(act_str, FKEY_NEXT);
			}
			act_str = tmp;

			strcpy(curr_msg_str, act_str);
			rval = TRUE;
			break;

		case NEXT:
			if( max_lines == MESS_NOT_SELECTED ) {
				strcpy(act_str, "actionline(): No action has been selected.");
				rval = FALSE;
				break;
			}
			if( curr_line == max_lines ) {
				strcpy(act_str, curr_msg_str);
				rval = FALSE;
				break;
			}
			curr_line++;
			strcpy(act_str, FKEY_PREV);
			strncat(act_str, fkey_list[curr_line].s_pos, fkey_list[curr_line].no_ch);
			if( curr_line != max_lines )
				strcat(act_str, FKEY_NEXT);

			strcpy(curr_msg_str, act_str);
			rval = TRUE;
			break;

		case PREV:
			if( max_lines == MESS_NOT_SELECTED ) {
				strcpy(act_str, "actionline(): No action has been selected.");
				rval = FALSE;
				break;
			}
			if( curr_line == 0 ) {
				strcpy(act_str, curr_msg_str);
				rval = FALSE;
				break;
			}
			curr_line--;
			if( curr_line != 0 )
				strcpy(act_str, FKEY_PREV);

			strncat(act_str, fkey_list[curr_line].s_pos, fkey_list[curr_line].no_ch);
			strcat(act_str, FKEY_NEXT);

			strcpy(curr_msg_str, act_str);
			rval = TRUE;
			break;

		case CLEAR:
			curr_msg_str[0] = '\0';
			for(i=0; i<20; i++) {
				fkey_list[i].s_pos = curr_msg_str;
				fkey_list[i].no_ch = 0;
			}
			max_lines = MESS_NOT_SELECTED;
			break;
		default:
			sprintf(act_str, "action_line(): Invalid mode specified");
			rval = FALSE;
	}
	retint(rval);
	retquote(actstr);

	return(2);
}

int arr_len()
{
	int i;

	for(i=1; strlen(action_list[i]) > 0; i++);

	return(i);
}

int setup_lines(ncols, act_no, list, curr_msg)
int ncols,
	act_no;
struct fkey_strp *list;
char * curr_msg;
{
	int i, lennext, lenprev;

	char save_char,
		 *save_ptr,
		 *tmp,
		 *end_line;

	lennext = strlen(FKEY_NEXT) - 1;
	lenprev = strlen(FKEY_PREV);

	sprintf(curr_msg, "%s%s", STANDARD_FKEYS, action_list[act_no] );
	tmp = curr_msg;

	for(i=0; strlen(tmp) > ncols; i++) {
		end_line = tmp + ncols  - lennext;
		save_char = *end_line;
		*end_line = '\0';
		save_ptr  = end_line;
		end_line = strrchr(tmp, (int) ' ');
		*save_ptr = save_char;

		list[i].s_pos = tmp;
		list[i].no_ch = (int) (end_line - tmp);
		tmp = end_line+1;
		if(i==0)
			ncols = ncols - lenprev;
	}

	if(strlen(tmp) > 0) {
		list[i].s_pos = tmp;
		list[i].no_ch = strlen(tmp);
	}
	return i;
}
