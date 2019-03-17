
/* 4glcrypt.c

#   @(#) 4glcrypt.c 1.0   Sat Jun 03 20:15:40 BST 1995

#   4glcrypt.c - generates encrypted/decrypted strings for INFORMIX 4GL.
#   Copyright (C) 1995  Christopher Moore.
#
#  This program is offered 'as is'; the author accepts no responsibility
#  for any consequences of its use.
#  You may freely distribute and use this code your own programs as long as this
#  comment remains. You may NOT sell it or use it in
#  software that is sold , and you must not claim you wrote it.
#  If you modify the source code & distribute it to other people you must
#  include change comments indicating the author of the change, & a description
#  of the modification & the date of the change directly after this comment.
*/





/******
	To encode a string, place the string in stringtoencode &;

	LET encodedstring=cmencode(stringtoencode,length(stringtoencode)+1)
	
	Then just write encodedstring to a database field.		

	--------------------------------------------------------

	To decode the string;

	Select stringtodecode from database field, then;

	LET decodedstring=cmdecode(stringtodecode,length(stringtodecode)+1)

*******/

#include <stdio.h>
#define MAXSTRINGLEN 200 /*** Change this to suit 4GL var, should be at least
				35% lager than the 4GL var you want to encode
			*****/

void uuencode(),outdec(),outdecd();

int cmencode(n)
int n;
	{
		int len, i,cc;
		char s[MAXSTRINGLEN];
		unsigned char c;
		char new[MAXSTRINGLEN];
		static char uunew[MAXSTRINGLEN];
		c = 0;
		i = 150; /* this is the XOR seed can be anything. Someone
			    wanting to decrypt will have to know this or
			    try every combo. But the fact that it is uuencoded
			    as well makes this more difficult. This must match
			    the seed in cmdecode()
			*/

		popint(&len); 		/*** get length of source string ****/
		popquote(s,len); 	/*** get string from 4GL to encode ***/


	/*** Encryption routine - this is simple XOR but could be better,using
		DES crypt or GNU crypt from libufc.a
	****/

		new[0]=NULL;
		for (cc=0;cc<=len;cc++){
			c=s[cc];
			new[cc]=c ^ i;
			i = c;
		}
		new[cc]=NULL;


		/******
			OK we now have an encrypted string, lets uuencode it
			to produce uunew, which is sent back to 4GL.
		******/

		uuencode(new,len,uunew);

		retquote(uunew);
		return(1); /*** send it back to 4gl ****/
	}





int cmdecode(n)
int n;
{


	int len, i,cc;
	char s[MAXSTRINGLEN];
	static char new[MAXSTRINGLEN];
	char uunew[MAXSTRINGLEN];
	unsigned char c;
	c = 0;
	i = 150; /* This must match the seed used to encrypt */

	popint(&len);
	popquote(s,len); /*** Get uuencoded string from 4GL ****/


	len=uudecode(s,uunew); /*** uudecode back to encrypted string **/

	/******
		Simple XOR decryption routine
	*******/

	new[0]=NULL;
	for (cc=0;cc<=len;cc++){
		c=uunew[cc];
		c = c ^ i;
		new[cc]=c;
		i = c;
	}
	new[cc]=NULL;

	/**** Ok got original 7 bit ASCII string send back to 4GL *****/

	retquote(new);
	return(1);
}

/*
 * cmencode.c
 *
 * Encode a string so it can be filed to a database
 */

#include <stdio.h>

/* ENC is the basic 1 character encoding function to make a char printing */
#define ENC(c) (((c) & 077) + ' ')
#define DEC(c)	(((c) - ' ') & 077)
/***#define buildout(c,outt) (outt[*(outpos)++]=c)**/

void uuencode(in,inlen, out)
char *in;
char *out;
int inlen;
{
	char buf[80];
	int i, n;
	int inpos,outpos;

	
	inpos=0; /*** Position in source string ****/
	outpos=0; /*** Position in object string ****/

	for (;;) {
		/* 1 (up to) 45 character line */
		n = breakstring(in, buf, 45,&inpos,inlen);
		out[outpos++]=ENC(n); /*** length of chunk returned in buf **/

		for (i=0; i<n; i += 3)
			outdec(&buf[i], out,&outpos); /** uuencode data ***/

		out[outpos++]='\n';   /**** terminate chunk with newline ***/

		if (n <= 0)
			break;
	}
	out[outpos++]='\0';   /*** OK all chunks processed NULL terminate ***/
}

/*
 * output one group of 3 bytes, pointed at by p, on file f.
 */
void outdec(p, f,outpos)
char *p;
char *f;
int *outpos;
{
	int c1, c2, c3, c4;

	c1 = *p >> 2;
	c2 = (*p << 4) & 060 | (p[1] >> 4) & 017;
	c3 = (p[1] << 2) & 074 | (p[2] >> 6) & 03;
	c4 = p[2] & 077;
	f[(*outpos)++]=ENC(c1);
	f[(*outpos)++]=ENC(c2);
	f[(*outpos)++]=ENC(c3);
	f[(*outpos)++]=ENC(c4);
}

/***    breaks the string pointed to by 'in' into 45 byte chunks ****/
int breakstring(in, buf, cnt,inpos,inlen)
char *in;
char *buf;
int *inpos;
int cnt,inlen;
{
	int c, i;

	for (i=0; i<cnt; i++) {
		if (*inpos >= inlen)
			return(i);
		buf[i] = in[(*inpos)++];
	}
	return (cnt);
}

/*
 * copy from in to out, decoding as you go along.
 */
int uudecode(in, out)
char *in;
char *out;
{
	char buf[80];
	char *bp;
	int n;
	int outpos,inpos,inlen;

	outpos=0;
	inpos=0;
	inlen=strlen(in);

	for (;;) {
		/* for each input line */
		if (getline(buf, in,&inpos,inlen) == 0 ) {
			printf("Short string\n");
			/**exit(10);***/
			return (0);
		}
		n = DEC(buf[0]); /*** get chunk size ****/
		if (n <= 0)
			break;

		bp = &buf[1];
		while (n > 0) {
			outdecd(bp, out, n,&outpos); /*** decode data ****/
			bp += 4;
			n -= 3;
		}
	}
return(outpos);
}

/*
 * output a group of 3 bytes (4 input characters).
 * the input chars are pointed to by p, they are to
 * be output to file f.  n is used to tell us not to
 * output all of them at the end of the file.
 */
void outdecd(p, f, n,outpos)
char *p;
char *f;
int *outpos;
{
	int c1, c2, c3;

	c1 = DEC(*p) << 2 | DEC(p[1]) >> 4;
	c2 = DEC(p[1]) << 4 | DEC(p[2]) >> 2;
	c3 = DEC(p[2]) << 6 | DEC(p[3]);
	if (n >= 1)

f[(*outpos)++]=c1;
	if (n >= 2)
f[(*outpos)++]=c2;
	if (n >= 3)
f[(*outpos)++]=c3;
}

/** get chunks (newline delimited strings )****/
int getline(buf,inn,inpos,inlen)
char *buf,*inn;
int *inpos,inlen;
{
	int c,f,found;

	c=0;
	found=0;

	for (f= *inpos;f<=inlen;f++){
		
		if (inn[f]=='\n'){
			found=1;
			break;
		}

		buf[c++]=inn[f];

	}
	if (!found) return(0);

	buf[c]='\0';
	*inpos = ++f;

return (1);
}

--------- CUT END OF 4glcrypt.c -------------------------------------------
