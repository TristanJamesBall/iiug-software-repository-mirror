/*
	Symbol table reading functions.

	Written by Emil Sarkissian and Milen Metodiev
	Copyright( c ) 1997, Svilosa Co.
*/

#include <a.out.h>
#include <stdio.h>
#include <sys/fcntl.h>
#include <syms.h>
#include <ctype.h>
#include <filehdr.h>
#include "error.h"
#include "call.h"

/* #define __DEBUG_ME_ */

static char *strTable=0;

/*
	Load string table from end of file. Offset of string table is
	calculated using information from the file header ( filehdr ).

	The formulae is : f_symptr + ( f_nsyms * SYMESZ )

	The table is loaded in dynamic memory and is not freed until
	the end of the program.
*/

void loadStringTable( fh, fhdr )
int fh;
struct filehdr *fhdr;
{
		long flen;
		long strOffset;
		int i; 
		
		strOffset = fhdr->f_symptr + ( fhdr->f_nsyms * SYMESZ );

		lseek( fh, 0L, SEEK_SET );
		flen = lseek( fh, 0L, SEEK_END );
		
		lseek( fh, strOffset, SEEK_SET );

		if( (strTable = (char*)malloc( flen - strOffset ) ) == NULL )
			SysError("Out of memory: malloc from loadStringtable",M_CALL );

		read( fh, strTable, flen-strOffset );

}

#ifdef __DEBUG_ME_

void printFileHdr( hdr )
struct filehdr *hdr;
{
	fprintf( stderr, "\nFile header: Magic: %X, Sections: %X, Time: %ld,\
 \nSym. Tab. Ptr: %ld, Sym. Tab.Num: %ld, sizeof( opt hdr ): %d, flags: %d\n",
 hdr->f_magic, hdr->f_nscns, hdr->f_timdat, hdr->f_symptr, hdr->f_nsyms,
 hdr->f_opthdr, hdr->f_flags ); 
}

void printSymEntry( entry )
struct syment *entry;
{
	
	entry->n_name[7] = 0; 
	fprintf( stderr, "\nSym name: %s, Sym offset: %ld, Aux: %d\n",
		entry->n_name, entry->n_offset, entry->n_numaux );
}

#endif 

/*
	Opens the file, reads the file header. Then checks to see if the
	string table is loaded, and loads it if it is not.

	The file header contains the offset of the symbol table in 
	f_symptr, and it contains the number of symbols ( including auxentry
	unions ) in f_nsyms. 

	This function traverses the symbol table. When it meets a symbol
	entry, it skips all the auxiliary entries using lseek. If no 
	auxentries are available, it moves to the next symbol and so on.

	Symbols are filtered using the ISFCN( x )  macro, thus letting only
	function names through. 

	Depending on how long the entry is, it could be placed directly in
	the symbol entry ( n_name ) or it could be placed in the string 
	table in the end of the file. This means that if it is longer than
	SYMNLEN, then it goes to the string table because of the fixed size
	of a symbol entry.
 
	PS. Symbol entries and auxentry unions are of the same size which
			is defined to be SYMESZ bytes. 
*/

long getFuncAdr( fileName, funcName )
char *fileName, *funcName;
{
	int fh;
	int i,j;

	union auxent auxentry;
	struct filehdr fhdr; 
	struct syment sym;

	/* open binary file */

	if( ( fh = open(fileName,O_RDONLY) )==-1 )
		SysError( "Can not open executable.",M_CALL );

	/* read file header at beginning of file */

	read( fh, &fhdr, sizeof ( struct filehdr ) );

	/* load string table if not already loaded */

	if( !strTable )
		loadStringTable( fh, &fhdr );

	/* set position to start of symbol table */

	lseek( fh, fhdr.f_symptr, SEEK_SET );
	
	/* traverse through all the symbol table entries */

	while( fhdr.f_nsyms-- )
	{
		read( fh, &sym, SYMESZ );	

		/* skip any auxiliary entries for the current symbol table entry */
		while( sym.n_numaux-- )
		{
			lseek( fh, SYMESZ, SEEK_CUR );
			fhdr.f_nsyms--;									/* f_nsyms includes auxentries. */
		} 

		/* check functions only */

		if( (sym.n_type==0 ) || ISFCN(sym.n_type) ) 
			if( sym.n_zeroes == 0L)	/* in stringTable */
			{
				if( (strcmp( funcName, &strTable[ sym.n_offset ] )) == NULL )
				{
						close( fh );
						return sym.n_value;
				}
			}
			else /* directly placed in syment structure. watchout for trailing 0! */
			{
				/* use strncmp to avoid 8 chars with no 0 at the end of n_name. */

				if( (strncmp( sym.n_name, funcName, SYMNMLEN /* 8 */ )) == NULL )
				{
						close(fh);
						return sym.n_value;
				}
			}
	}

	/* search was not successful */ 

	close( fh );
	return -1;
}

/*
	
	Does the same job as getFuncAdr, but fills an array of structures
	within cache, each of which contains information about one function.

*/

int createCache( cache )
struct DynamicCache *cache;
{
	int fh;
	int i,j,n;

	union auxent auxentry;
	struct filehdr fhdr; 
	struct syment sym;

	/* open binary file */

	if( ( fh = open(cache->fileName,O_RDONLY) )==-1 )
		SysError( "Can not open executable.",M_CALL );

	/* read file header at beginning of file */

	read( fh, &fhdr, sizeof ( struct filehdr ) );

	/* load string table if not already loaded */

	if( !strTable )
		loadStringTable( fh, &fhdr );

	/* set position to start of symbol table */

	lseek( fh, fhdr.f_symptr, SEEK_SET );
	
	/* traverse through all the symbol table entries */

	while( fhdr.f_nsyms-- )
	{
		read( fh, &sym, SYMESZ );	

		/* skip any auxiliary entries for the current symbol table entry */
		while( sym.n_numaux-- )
		{
			lseek( fh, SYMESZ, SEEK_CUR );
			fhdr.f_nsyms--;									/* f_nsyms includes auxentries. */
		} 

		/* check functions only */

		if( (sym.n_type==0 ) || ISFCN(sym.n_type) ) 
			if( sym.n_zeroes == 0L)	/* in stringTable */
			{
				for( n = 0; n<cache->numFuncs; n++ )
					if( (strcmp( cache->funcDefs[n].name, 
									&strTable[ sym.n_offset ] )) == NULL )
					{
							cache->funcDefs[n].value = sym.n_value;
					}
			}
			else /* directly placed in syment structure. watchout for trailing 0! */
			{
				/* use strncmp to avoid 8 chars with no 0 at the end of n_name. */

				for( n = 0; n<cache->numFuncs; n++ )
					if( (strncmp(sym.n_name, cache->funcDefs[n].name, SYMNMLEN)) == NULL )
					{
						cache->funcDefs[n].value = sym.n_value;
					}
			}
	}

	close( fh );
	return 0;
}

#ifdef __DEBUG_ME_ 

void main( argc, argv )
int argc;
char *argv[];
{

	printf("Function address: %ld\n" ,getFuncAdr("ss",argv[1] ));
}

#endif

