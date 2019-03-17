/*
 *
 *    This program is the property of Oninit LLC. 
 *
 *    This version of the code is distributed under the 
 *    GNU General Public Licence version 3, and is only 
 *    distributed under that version General Public Licence 
 *    to this code. 
 *    
 *    The master versions of the GPL at the GNU web sites:
 *    
 *    http://www.gnu.org/licenses/gpl.html
 *
 *    Copyright (c) 2010 by Oninit LLC
 *
 */

#include <stdio.h>
#include <string.h>
#include <ctype.h>
#include <stdlib.h>
#include <sys/errno.h>
#include <sys/types.h>
#include <fcntl.h>
#include <sys/stat.h>
#include <unistd.h>
#ifdef LINUX
	#include <stdint.h>
#endif
#define _GNU_SOURCE
	#include <getopt.h>

#define UINT64  long long unsigned int

extern int	optind;
extern char	*optarg;

int           usage(char *pname);
unsigned char printit(unsigned char ebcdic);
unsigned char translator(unsigned char ebcdic);

static const char  VER_ONDUMP_C[] ="ondump 1.1";

const unsigned char translate[256] =
{
    0x00, 0x01, 0x02, 0x03, 0x04, 0x05, 0x06, 0x07, 0x08,
    0x09, 0x0A, 0x0B, 0x0C, 0x0D, 0x0E, 0x0F,
    0x10, 0x11, 0x12, 0x13, 0x14, 0x15, 0x16, 0x17, 0x18,
    0x19, 0x1A, 0x1B, 0x1C, 0x1D, 0x1E, 0x1F,
    0x20, 0x21, 0x22, 0x23, 0x24, 0x25, 0x26, 0x27, 0x28,
    0x29, 0x2A, 0x2B, 0x2C, 0x2D, 0x2E, 0x2F,
    0x2E, 0x2E, 0x32, 0x33, 0x34, 0x35, 0x36, 0x37, 0x38,
    0x39, 0x3A, 0x3B, 0x3C, 0x3D, 0x2E, 0x3F,
    0x20, 0x2E, 0x2E, 0x2E, 0x2E, 0x2E, 0x2E, 0x2E, 0x2E,
    0x2E, 0x2E, 0x2E, 0x3C, 0x28, 0x2B, 0x7C,
    0x26, 0x2E, 0x2E, 0x2E, 0x2E, 0x2E, 0x2E, 0x2E, 0x2E,
    0x2E, 0x21, 0x24, 0x2A, 0x29, 0x3B, 0x5E,
    0x2D, 0x2F, 0x2E, 0x2E, 0x2E, 0x2E, 0x2E, 0x2E, 0x2E,
    0x2E, 0x7C, 0x2C, 0x25, 0x5F, 0x3E, 0x3F,
    0x2E, 0x2E, 0x2E, 0x2E, 0x2E, 0x2E, 0x2E, 0x2E, 0x2E,
    0x2E, 0x3A, 0x23, 0x40, 0x27, 0x3D, 0x22,
    0x2E, 0x61, 0x62, 0x63, 0x64, 0x65, 0x66, 0x67, 0x68,
    0x69, 0x2E, 0x2E, 0x2E, 0x2E, 0x2E, 0x2E,
    0x2E, 0x6A, 0x6B, 0x6C, 0x6D, 0x6E, 0x6F, 0x70, 0x71,
    0x72, 0x2E, 0x2E, 0x2E, 0x2E, 0x2E, 0x2E,
    0x2E, 0x7E, 0x73, 0x74, 0x75, 0x76, 0x77, 0x78, 0x79,
    0x7A, 0x2E, 0x2E, 0x2E, 0x5B, 0x2E, 0x2E,
    0x2E, 0x2E, 0x2E, 0x2E, 0x2E, 0x2E, 0x2E, 0x2E, 0x2E,
    0x2E, 0x2E, 0x2E, 0x2E, 0x5D, 0x2E, 0x2E,
    0x7B, 0x41, 0x42, 0x43, 0x44, 0x45, 0x46, 0x47, 0x48,
    0x49, 0x2E, 0x2E, 0x2E, 0x2E, 0x2E, 0x2E,
    0x7D, 0x4A, 0x4B, 0x4C, 0x4D, 0x4E, 0x4F, 0x50, 0x51,
    0x52, 0x2E, 0x2E, 0x2E, 0x2E, 0x2E, 0x2E,
    0x5C, 0x2E, 0x53, 0x54, 0x55, 0x56, 0x57, 0x58, 0x59,
    0x5A, 0x2E, 0x2E, 0x2E, 0x2E, 0x2E, 0x2E,
    0x30, 0x31, 0x32, 0x33, 0x34, 0x35, 0x36, 0x37, 0x38,
    0x39, 0x2E, 0x2E, 0x2E, 0x2E, 0x2E, 0x2E
};

int main(int args, char **argv)
{
	int	        c;
	int         i;
	int         n;
	int         ebcdic=0;
	int         upper=0;
	int         swapit=0;
	uint32_t    u=0;
	uint32_t    u2=0;
	uint32_t    len=0;
	uint64_t    offset=0;
	uint64_t    cnt=(uint32_t)-1;
	uint64_t    group=2;
	uint64_t    vaddr=0;
	int         fd;
	uint8_t     buf[16];
	uint8_t     prev[16];
	int	        skip=0;
	int         start=0;
	int         skipit=0;
	int         virtual=0;
	int         psize=1;
	struct stat filedet;

	while((c=getopt(args,argv,"o:p:n:g:eusv:bf"))!=EOF)
	{
		switch(c)
		{
			case 'b':
				swapit=1;
				break;
			case 'e':
				ebcdic=1;
				break;
			case 'f':
				len=64;
				break;
			case 'o':
				offset=strtoull(optarg,NULL,0);
				break;
			case 'p':
				psize=strtoull(optarg,NULL,0);
				break;
			case 'n':
				cnt=strtoull(optarg,NULL,0);
				break;
			case 's':
				skip=1;
				break;
			case 'u':
				upper=1;
				break;
			case 'v':
				vaddr=strtoull(optarg,NULL,0);
				virtual=1;
				break;
			case 'g':
				i=strtoull(optarg,NULL,0);
				switch(i)
				{
					case 1:
					case 2:
					case 4:
					case 8:
					case 16:
						group=i;
						break;
					default:
						printf("Error: Grouping must be 1,2,4,8 or 16.\n");
						return -2;
				}
				break;
			default:
				return usage(argv[0]);
		}
	}

	if(optind!=args-1)
		return usage(argv[0]);

	/*
	*  Basic sanity checks to make sure user is not a moron
	*/
	if((fd=open(argv[args-1],O_RDONLY))==-1)
	{
		printf("Error opening '%s'. (%d)\n",argv[args-1],errno);
		return -__LINE__;
	}

	if(fstat(fd,&filedet)!=0)
	{
		perror("fstat");
		close(fd);
		return -__LINE__;
	}
	offset=offset*psize;

	if((off_t)offset>filedet.st_size)
	{
		printf("Cannot seek beyond end of file.\n" "Offset=%llu, size=%llu.\n" ,(UINT64)offset ,(UINT64)filedet.st_size);
		close(fd);
		return -__LINE__;
	}

	if(lseek(fd,(off_t)offset,SEEK_SET)==-1)
	{
		printf("Error seeking to offset %llu. (%d)\n",(UINT64)offset,errno);
		close(fd);
		return -__LINE__;
	}

	/*
	*   How are we going to block the output
	*/
	if(len==0)
	{
		switch (group)
		{
			case 1:
				len=64;    /* 14+2+(3*16)  */
				break;
			case 2:
				len=56;    /* 14+2+(5*8);  */
				break;
			case 4:
				len=52;    /* 14+2+(9*4);  */
				break;
			case 8:
				len=50;    /* 14+2+(17*2); */
				break;
			default: 
				len=49;    /* 14+2+(33*1); */
				break;
		}
	}
	if(virtual) 
		vaddr-=offset;

	while(cnt>0)
	{
		n=(cnt<16?cnt:16);
		if((c=read(fd,buf,n))!=n)
		{
			if(c!=-1)
			{
				if(c==0)
					break;
				n=c;
			}
			else
			{
				perror("read");
				close(fd);
				return -__LINE__;
			}
		}
		cnt-=n;

		if (skipit)
		{
			if (memcmp(buf,prev,n)==0)
			{
				offset+=n;
				continue;
			}
			skipit = 0;
		}

		/*
		*   Only pretty to the terabyte - we'll cope
		*/
		if(upper)
			c=printf("0x%010llX  ",(UINT64)(vaddr+offset));
		else
			c=printf("0x%010llx  ",(UINT64)(vaddr+offset));
		offset+=n;

		if(skip&&start)
		{
			if(memcmp(buf,prev,n)==0)
			{
				skipit=1;
				printf("*\n");
				continue;
			}
		}

		if(group==1)
			swapit=0;
		else
			u=group-1;

		u2=0;
		for(i=0;i<n;i++)
		{
			if(!swapit)
			{
				if(upper)
					c+=printf("%02X",buf[i]);
				else
					c+=printf("%02x",buf[i]);
			}
			else
			{
				if(upper)
					c+=printf("%02X",buf[u-i+u2]);
				else
					c+=printf("%02x",buf[u-i+u2]);
			}

			if(group==1)
				c+=printf(" ");
			else
			{
				if((i % group)==(group-1))
				{
					c+=printf(" ");
					u+=group;
					u2+=group;
				}
			}

		}
		while(c++<len) 
			putchar(' ');

		if(!ebcdic)
		{
			for(i=0;i<n;i++)
			{
				if(isprint(buf[i]))
					putchar(buf[i]);
				else
					putchar('.');
			}
		}
		else
		{
			for(i=0;i<n;i++)
				putchar(printit(buf[i]));
		}
		printf("\n");

		if(skip)
		{
			start=1;
			memcpy(prev,buf,16);
		}
	}
	close(fd);

	return 0;
}

unsigned char translator(unsigned char ebcdic)
{
    return translate[ebcdic];
}

unsigned char printit(unsigned char ebcdic)
{
    unsigned char       ch;

    if(ebcdic==0)
		return ebcdic;
    ch=translator(ebcdic);

    if(!isprint(ch)||ch=='\t') 
		ch='.';

    return ch;
}

/*
	OK we have to have a usage message so here it is
*/
int usage(char *pname)
{
	printf("usage: %s [-o offset][-n count][-w grouping][-e][-f]\n",pname);
	printf("\t\t-v <virtual address> <file>\n");
	printf("\t-b\tByteswap groups\n");
	printf("\t-e\tDump as EBCDIC\n");
	printf("\t-f\tFix character dump to column 64\n");
	printf("\t-g\tGroup hex output: 1,2,4,8 or 16 byte groupings\n");
	printf("\t-n\tDump only count bytes\n");
	printf("\t-o\tOffset into file\n");
	printf("\t-p\tPage size\n");
	printf("\t-s\tUse '*' for duplicate lines\n");
	printf("\t-u\tUppercase for hex digits\n");
	printf("\t-v\tPrint virtual address offset\n");
	printf("\n");
	printf("\t[%s] %s %s\n",VER_ONDUMP_C,__DATE__,__TIME__);
	return 2;
}

