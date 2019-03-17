#include "informix.h"
#include "dl.h"

struct listnode {
	DL_NODE n;
	char data[1];
};

PUBLIC int isnumeric(int nargs)
{
	int t = TRUE;
	char s[STRSIZE], *p;

	CHECKNARGS(isnumeric, 1)

	popvchar(s, STRSIZE);

	for (p = s; *p; p++)
		if (!isdigit(*p)) {
			t = FALSE;
			break;
		}

	retint(t);
	return(1);
}

PUBLIC int strchar(int nargs)
{
	char s[STRSIZE], charlist[STRSIZE], *strpbrk();

	CHECKNARGS(strchar, 2)

	popvchar(charlist, STRSIZE);
	popvchar(s, STRSIZE);

	retint(strpbrk(s, charlist) != NULL);
	return(1);
}

PUBLIC int makelist(int nargs)
{
	DL l;

	CHECKNARGS(makelist, 0)

	l = dl_create(DL_FREE);

	retlong((long) l);
	return(1);
}

PUBLIC int add2list(int nargs)
{
	DL l;
	char buf[1024];
	struct listnode *n;
	void *p;

	CHECKNARGS(add2list, 2)

	popvchar(buf, 1024);
	poplong(&l);

	/* listnode contains has 1 char, count it for the \0, so +strlen */
	if (n = getnode(sizeof(struct listnode)+strlen(buf))) {
		strcpy(n->data, buf);
		dl_append(l, n);
	}

	return(0);
}

PUBLIC int push2list(int nargs)
{
	DL l;
	char buf[1024];
	struct listnode *n;
	void *p;

	CHECKNARGS(push2list, 2)

	popvchar(buf, 1024);
	poplong(&l);

	/* listnode has 1 char, count it for the \0, so +strlen */
	if (n = getnode(sizeof(struct listnode)+strlen(buf))) {
		strcpy(n->data, buf);
		dl_prepend(l, n);
	}

	return(0);
}

int listcmp(struct listnode *n, char *k)
{
	return(strcmp(n->data, k) == 0);
}

PUBLIC int isonlist(int nargs)
{
	DL l;
	char buf[1024];
	struct listnode *n;

	CHECKNARGS(isonlist, 2)

	popvchar(buf, 1024);
	poplong(&l);

	retint(dl_searchlist(l, buf, listcmp));
	return(1);
}

PUBLIC int del1stonlist(int nargs)
{
	DL l;

	CHECKNARGS(del1stonlist, 1)

	poplong(&l);

	dl_shead(l);
	dl_delete(l);

	return(0);
}

PUBLIC int startlist(int nargs)
{
	DL l;
	struct listnode *n;

	CHECKNARGS(startlist, 1)

	poplong(&l);

	if (n = dl_shead(l))
		retvchar(n->data);
	else
		retvchar("");
	return(1);
}

PUBLIC int nextlist(int nargs)
{
	DL l;
	struct listnode *n;

	CHECKNARGS(nextlist, 1)

	poplong(&l);

	if (n = dl_snext(l))
		retvchar(n->data);
	else
		retvchar("");
	return(1);
}

PUBLIC int listsize(int nargs)
{
	DL l;

	CHECKNARGS(listsize, 1)

	poplong(&l);

	retint(dl_size(l));
	return(1);
}

PUBLIC int unmakelist(int nargs)
{
	DL l;

	CHECKNARGS(unmakelist, 1)

	poplong(&l);

	dl_destroy(l);
	return(0);
}

PUBLIC int delzero(int nargs)
{
	char s[STRSIZE], *p;

	CHECKNARGS(delzero, 1)

	popvchar(s, STRSIZE);

	for (p = s; *p && *p == ' ' || *p == '0'; p++)
		;

	retvchar(p);
	return(1);
}

PUBLIC int system_if(int nargs)
{
	char s[STRSIZE], *p;

	CHECKNARGS(system_if, 1)

	popvchar(s, STRSIZE);

	system(s);

	return(0);
}

PUBLIC int preclip(int nargs)
{
	char s[STRSIZE], *p;

	CHECKNARGS(preclip, 1)

	popvchar(s, STRSIZE);

	for (p = s; *p && *p == ' '; p++)
		;

	retvchar(p);
	return(1);
}

PUBLIC int getpid_if(int nargs)
{
	CHECKNARGS(getpid, 0)

	retint(getpid());
	return(1);
}

void clip(char *s)
{
	char *p = s + strlen(s)-1;

	while (p >= s && *p == ' ')
		p--;
	p[1] = '\0';
}
