/*	c source *}
{******************************************************************************
*
*	$Author$
*
*	$Date$
*
*	$Revision$
*
*	Doc Refs:
*
*	Purpose:	Allows an RDS program to set environment variables
*
*	Usage:		fgl_putenv	string
*
*				where:
*
*				string		char *	Pointer to a string of the form NAME=value
*									eg DBPATH=/users/oasis_run/oasis
*
*	Library		
*	Functions:	
*
*	Notes:		This function is MUST be linked with the RDS runner and debugger
*				using the cfglgo and cfgldb commands. Refer to the Interactive
*				debugger manual for details.
*
*	Modification Log
*===============================================================================
*
*	$Log$
*
*******************************************************************************}
/*

*/

int dummy_() {

	static char *rcsid = "@(#)$Header: $";

}


#include <malloc.h>
#include <stdlib.h>
#include <stdio.h>

#define MAX_STR_SIZE	300

typedef struct envlist* envlistptr;

typedef struct envlist {
	envlistptr next;
	char envstr[MAX_STR_SIZE];
};

int fgl_putenv(numargs)
int numargs;
{
	envlistptr findvar(), new_item();

	int putenv();
	char *strtok();

	static envlistptr top = (envlistptr) NULL;

	envlistptr curr = top;

	register char newstr[300];

	int rval = 0;

	if( numargs == 1 ) {
		popquote(newstr, MAX_STR_SIZE-1);
		strtok(newstr, " ");				/* Convert first SPACE to NULL */

#ifdef DEBUG
		fprintf(stderr, "\n\nputenv: DBPATH='%s'\n\n", newstr);
#endif

		if( (curr = findvar(top, newstr)) != (envlistptr) NULL ) {
			strcpy(curr->envstr, newstr);
		}
		else {
			/* Get new item */

			if( (curr = new_item()) == (envlistptr) NULL ) {

				/* If space cannot be allocated, error */

				rval = -2;
				retint(rval);
				return(1);
			}
			/* Add string and make this the top of the list */

			strcpy(curr->envstr, newstr);
			curr->next = top;
			top = curr;
		}

		rval = putenv(curr->envstr);		/* Set the enviroment variable */
	}
	else
		rval = -1;

	sleep(3);

	retint(rval);
	return(1);
}

envlistptr new_item()
{
	void *malloc();

	envlistptr new;

#ifdef DEBUG
	fprintf(stderr, "\nnew_item called\n");
#endif

	new = (envlistptr) malloc((size_t) sizeof(struct envlist));

	if( new != (envlistptr) NULL )
		init_item(new);

#ifdef DEBUG
	fprintf(stderr, "\nnew_item exited\n");
#endif

	return new;
}

int init_item(item)
register envlistptr item;
{
	item->next = (envlistptr) NULL;
	item->envstr[0] = '\0';
}

envlistptr findvar(curr, newstr)
register envlistptr curr;
char *newstr;
{
	char *strtok();

	register
		char	varname1[50],
				varname2[50],
				tstr[MAX_STR_SIZE];

	varname1[0] = varname2[0] = '\0';

#ifdef DEBUG
	fprintf(stderr, "\nfindvar called\n");
#endif

	strcpy(tstr, newstr);

	strcpy(varname1, strtok(tstr, "="));

#ifdef DEBUG
	fprintf(stderr, "\nwhile starting\n");
#endif

	while( curr != (envlistptr) NULL ) {

#ifdef DEBUG
		fprintf(stderr, "\ncurr=%d, envstr=%s\n", curr, curr->envstr);
#endif

		strcpy(tstr, curr->envstr);
		strcpy(varname2, strtok(tstr, "="));
		if( strcmp(varname1, varname2) == 0 )
			break;

		curr=curr->next;
	}

#ifdef DEBUG
	fprintf(stderr, "\nvarname1=%s\nvarname2=%s\n", varname1, varname2);
#endif

	return curr;
}
