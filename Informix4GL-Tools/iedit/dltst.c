#include <stdio.h>
#include "dl.h"

struct datum {
	DL_NODE n;		/* for linking */
	int item;		/* data fields start here */
};

struct datum *fillnode();
int printnode(), datumcomp(), datumfind();

main()
{
	DL l;			/* a list variable */
	DL lcopy;		/* a list to test copying */
	struct datum *x;	/* a pointer to one node */
	int value;		/* for input from user */
	int sum;		/* sum of values on list */

	if ((l = dl_create(DL_FREE)) == NULL) {
		printf("Not enough memory.\n");
		exit(1);
	}

	while ((value = getvalue("Enter value, 0 to end")) != 0)
		dl_append(l, fillnode(value));

	/* List out elements */
	print_list("Elements are: ", l);

	if (dl_searchlist(l, getvalue("Enter a value to delete"), datumfind))
		dl_delete(l);

	print_list("List after delete is: ", l);

	x = fillnode(getvalue("Enter a value to add"));

	if (dl_searchlist(l, getvalue("value to insert before"), datumfind))
		dl_ins_before(l, x);

	print_list("List after insert is: ", l);

	dl_sort(l, datumcomp);

	print_list("Sorted elements are: ", l);

	sum = 0;
	foreachnode(l, x)
		sum += x->item;
	/*
	 * Alternatively,
	 *	foreach(l)
	 *		sum += ((struct datum *) dl_curr(l))->item)
	 * or
	 *	dl_apply(l, sum_func, &sum)
	 *	...
	 *	sum_func(x, sump)
	 *	struct datum *x;
	 *	int *sump;
	 *	{
	 *		*sump += x->item;
	 *	}
	 * or
	 *	for (x = dl_head(l); x; x = dl_nextof(x))
	 *		sum += x->item;
	 */
	printf("Sum of the %d list values = %d\n", dl_size(l), sum);

	if (lcopy = dl_copy(l)) {
		printf("after copy, compare -> %d\n",
				dl_compare(l, lcopy, datumcomp));
		x = dl_stail(lcopy);
		dl_detach(lcopy);
		printf("after change, compare -> %d\n",
				dl_compare(l, lcopy, datumcomp));
		dl_append(lcopy, x);
		printf("after put back, compare -> %d\n",
				dl_compare(l, lcopy, datumcomp));
	}
	else
		printf("copy failed\n");
}

getvalue(prompt)
char *prompt;
{
	int i;
	printf("%s: ", prompt);
	scanf("%d", &i);
	return(i);
}

printnode(x)
struct datum *x;
{
	printf("%d ", x->item);
}

print_list(label, l)
char *label;
DL l;
{
	printf("%s", label);
	dl_apply(l, printnode);
	printf("\n");
}

datumcomp(p1, p2)
struct datum *p1, *p2;
{
	return(p1->item - p2->item);
}

datumfind(node, key)
struct datum *node;
int key;
{
	return(node->item == key);
}

struct datum *fillnode(value)
int value;
{
	struct datum *x;

	x = getnode(sizeof(struct datum));
	if (x == NULL) {
		printf("Not enough memory.\n");
		exit(1);
	}
	x->item = value;
	return(x);
}
