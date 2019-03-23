#include "dbweb.h"
#include "dbweb_hooks.h"

char VER_DBVERSION_C[] ="@(#)C-Code dbformat.c 1.6@(#)";

void format_view(char *fulltext)
{
	dbweb_format(fulltext);
}

void format_trigger(char *fulltext)
{
	dbweb_format(fulltext);
}

void format_procedures(char *fulltext)
{
	dbweb_format(fulltext);
}
