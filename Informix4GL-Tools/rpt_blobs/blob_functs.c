#include <stdio.h>
#include <fglrep.h>

int page_len();
int ptr_put();
int file_put();

FILE *strm;
FILE *outfpsv;

extern int status;
extern struct repdesc *c_rp;

page_len()
{
    int i;
    popint(&i);
    c_rp->tot=c_rp->tot-c_rp->plength+i;
    c_rp->plength=i;
    outfpsv=c_rp->outfp;
    return(0);
}

ptr_put()
{
    char bf[82];
    popquote(bf, 80);
    trail(bf);
    status=(fputs(bf,outfpsv)==NULL);
    return(0);
}

file_put()
{
    char c[90];
    char bf[131];
    int i;

    popquote(c,89);
    strm=fopen(c,"r");
    if (status=(strm==NULL))
	return(0);
    else
    do
    {
	i=fread(bf,1,128,strm);
	status=(fwrite(bf,1,i,outfpsv)!=i);
    } while (i==128);
    fclose(strm);
    return(0);
}

