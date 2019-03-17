#include <stdio.h>

main( argc, argv, env )
int argc;
char **argv;
char **env;
{

FILE *inp_file_ptr ;
char input_file_name[125] ;
int c=0;
int cntr=0;
int inp_cntr = 0;

char buffer[1000] ;

buffer[0] = '\0' ; 

if ( argc <= 1 ) 
	{
	fprintf( stderr, "\n\nUsage: read_file file-name buff-size\n\n" ) ;
	exit(-1) ;
	}

 memset(input_file_name,'\0',strlen(input_file_name));
 memset(buffer,'\0',strlen(buffer));

    strcpy ( input_file_name,  argv[1] ) ;
    inp_cntr = atoi( argv[2] ) ;

    if (( inp_file_ptr=fopen(input_file_name,"r")) == NULL )
        {
        fprintf( stderr, "Cannot open file [%s]\n", input_file_name );
        exit(-1);
        }

    if ( inp_cntr == 0 )
       {
	fprintf( stderr, "%s", "Enter a buffer-size greater than zero or null.\n\n" );
        exit(-1);
       }

    while  (( c=getc(inp_file_ptr)) != EOF )
	{
	    if (  ( cntr == inp_cntr ) || ( c == 10 ) )
               {
               printf( "%s\n", buffer ) ;
               cntr=0;
               memset(buffer,'\0',strlen(buffer));
               }
            else
               {
               buffer[cntr] = c ;
               cntr++ ;
               }
	}
}

