#include <string.h>

int get_token();

get_token()
{
    int i;
    char *p, *q;
    char bf[132];

    popquote(bf, 132);
    p=bf;
    if (!*p)
    {
        retquote("");
        retquote("");
        return(2);
    }
    i=strspn(p, " \t");
    if (i==132)
    {
        retquote("");
        retquote("");
        return(2);
    }
    p=p+i;
    i=strcspn(p, " \t");
    q=p+i;
    *q=0;
    q++;
    i=strspn(q, " \t");
    q=q+i;
    retquote(p);
    retquote(q);
    return(2)
}

