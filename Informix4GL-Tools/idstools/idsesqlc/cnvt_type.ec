/*

cnvt_type.ec - new version

Fri Sep 24 08:38:29 EDT 1999


*/

$include "cnvt_type.h" ;
#include <string.h>

convert_type (coltype_num, col_length)
long  coltype_num;
long  col_length ;
{
long cnv_coltype = 0;
long cnv_collen  = 0;

  strcpy( not_null , " " ) ;

  if ( coltype_num >= 256 )  
     {
      cnv_coltype = coltype_num - 256 ;
      coltype_num = cnv_coltype;
      strcpy( not_null , " NOT NULL " );
     }
    
  switch( coltype_num )
        {
           case 0:
                 sprintf( ct_str, "CHAR (%d)", col_length );
                 break;
           case 1:
                strcpy( ct_str , "SMALLINT" );
                 break;
           case 2:
                strcpy( ct_str , "INTEGER" );
                 break;
           case 3:
                strcpy( ct_str , "FLOAT" );
                 break;
           case 4:
                strcpy( ct_str , "SMALLFLOAT" );
                 break;
           case 5:
                msize = col_length / 256;
                nsize = col_length % 256;
                 if ( nsize == 255 || nsize <= 0 )
                   {
                    sprintf(ct_str , "DECIMAL (%d)", msize );
                    }
                 else
                    {
                    sprintf(ct_str , "DECIMAL (%d,%d)", msize, nsize );
                    }
                 break;
           case 6:
           case 18:
           case 4102:
                strcpy( ct_str , "SERIAL" );
                 break;
           case 7:
                strcpy( ct_str , "DATE" );
                 break;
           case 8:
                msize = ( col_length / 256 ) ;
                nsize = ( col_length % 256 ) ;
                if ( nsize != 2 ) 
                   {
                   sprintf( ct_str , "MONEY (%d,%d)", msize , nsize );
                   }
                else
                   {
                   sprintf( ct_str , "MONEY (%d)", msize );
                   }
                 break;

           case 9:
                strcpy( ct_str , "UNDEFINED" );
                 break;

           case 10:
                cnvrt_dt (col_length) ;
                sprintf( ct_str , "DATETIME %s", dt_size ) ; 
                 break;

           case 11:
                strcpy ( ct_str , "BYTE" );
                 break;

           case 12:
                strcpy ( ct_str , "TEXT" );
                 break;

           case 13:
                min_length = 0;
                max_length = 0;
                if ( col_length >= 256 )  
                   {
                     cnv_collen = col_length - 256 ;
                     col_length = cnv_collen;
                   }
                cnvrt_varch (col_length) ;
                sprintf( ct_str , ""  );
                if ( min_length > 0 ) 
                   {
                   sprintf( ct_str , "VARCHAR(%d,%d)", max_length, min_length );
                   }
                else
                   {
                   sprintf( ct_str , "VARCHAR(%d)", max_length );
                   }
                break;

           case 14:
                cnvrt_intvl(col_length) ;
                sprintf( ct_str , "INTERVAL %s\n", intv_size );
                break;

       default:     
                sprintf( ct_str , "UNDEFINED: %d", coltype_num );
       }

       strcat( ct_str , not_null );
}
/*
 *------------------------------------------------------------------------------
 * Convert Datetime
 *------------------------------------------------------------------------------
 */

cnvrt_dt (clngth)
long clngth;
{
  sprintf(hex_string, "%4x", clngth );

  qual_fld ('l', hex_string[2]) ;
   strcpy( large_fld, fld_nm );

  qual_fld ('s', hex_string[3]) ;
  strcpy( small_fld, fld_nm );

  strcpy( dt_size , large_fld );
  strcat( dt_size , " TO "    );
  strcat( dt_size , small_fld );
}

/*
 *------------------------------------------------------------------------------
 *  Convert Interval 
 *------------------------------------------------------------------------------
 */
cnvrt_intvl (clngth)
int  clngth ;
{
  int  fld_lngth ;
  int  large_size = 0 ;
  int  small_size = 0 ;
  int  i;

  sprintf(hex_string, "%3x", clngth );

  qual_fld ('l', hex_string[1]) ;

  strcpy( large_fld, fld_nm );

  large_size = fld_size ;

  qual_fld ('s', hex_string[2]) ;

  strcpy( small_fld, fld_nm );

  small_size = fld_size ;
    
  fld_lngth = 0 ;

  intvl_lngth(clngth, large_size, small_size );

  fld_lngth = ret_lngth ;

  if ( fld_lngth > 0 )
     {
     sprintf( intv_size, " %s(%d) TO %s ", large_fld , fld_lngth, small_fld );
     }
  else
     {
     sprintf( intv_size, " %s TO %s ", large_fld , small_fld );
     }
}

/*
 *------------------------------------------------------------------------------
 * Convert Varchar
 *------------------------------------------------------------------------------
 */
cnvrt_varch (clngth)
long  clngth ; 
{
  long str0;
  long str1;
  long str2;
  long str3;

  sprintf(hex_string, "%4x", clngth );

  str0 = dec_digit(hex_string[0]) ;
  str1 = dec_digit(hex_string[1]) ; 
  str2 = dec_digit(hex_string[2]) ;
  str3 = dec_digit(hex_string[3]) ;

  min_length = ( str0 * 16 ) + str1 ;
  max_length = ( str2 * 16 ) + str3 ;

  if ( min_length <= 0 )
     {
       min_length = 1 ;
     }

}

/*
 *------------------------------------------------------------------------------
 * Qualify Field
 *------------------------------------------------------------------------------
 */
qual_fld (ftype, fvalue)
char ftype;
char fvalue;
{

/*
  fprintf( stderr, "ftype [%c] fvalue [%c]\n", ftype, fvalue ) ;
*/

    switch( fvalue )
          { 
          case  '0':          
                  strcpy ( fld_nm , "YEAR" );
                  fld_size = 4 ;
                  break;
     
          case  '2':          
                  strcpy ( fld_nm , "MONTH" );
                  fld_size = 2 ;
                  break;
     
         case  '4':          
                  strcpy ( fld_nm , "DAY" );
                  fld_size = 2 ;
                  break;
     
         case  '6':          
                  strcpy ( fld_nm , "HOUR" );
                  fld_size = 2 ;
                  break;
     
         case  '8':          
                  strcpy ( fld_nm , "MINUTE" );
                  fld_size = 2 ;
                  break;
     
         case  'A':  
         case  'a':  
                  strcpy ( fld_nm , "SECOND" );
                  fld_size = 2 ;
                  break;
     
         case  'B':  
         case  'b':  
                  strcpy ( fld_nm , "FRACTION (1)" );
                  fld_size = 1 ;
                  break;
     
         case  'C':  
         case  'c':  
                  fld_size = 2 ;
                  if ( ftype == 'l' )
                     {
                     strcpy ( fld_nm , "FRACTION" );
                     }
                  else
                     {
                     strcpy ( fld_nm , "FRACTION (2)" );
                     }
                  break;
     
         case  'D':  
         case  'd':  
                  strcpy ( fld_nm , "FRACTION"    );
                  fld_size = 3 ;
                  break;
     
         case  'E':  
         case  'e':  
                  strcpy ( fld_nm , "FRACTION (4)" );
                  fld_size = 4 ;
                  break;
     
         case  'F':  
         case  'f':  
                  strcpy ( fld_nm , "FRACTION (5)" );
                  fld_size = 5 ;
                  break;
     
         default:
                  sprintf ( fld_nm , "uh oh:%s", fvalue );
                  fld_size = 0 ;
                  break;
    }
}

/*
 *------------------------------------------------------------------------------
 * Interval Length
 *------------------------------------------------------------------------------
 */
intvl_lngth(clngth, large_size, small_size )
int  clngth ; 
int  large_size ;
int  small_size ;
{
  int   dec_lngth     = 0 ;
  int   num_flds      = 0 ;
  int   default_lngth = 0 ;
  int chk_digit = 0 ;
  int dec_digit_1 = 0 ;
  int dec_digit_2 = 0 ;
  
  ret_lngth = 0 ;

  sprintf(hex_string, "%3x", clngth );

  dec_lngth   = dec_digit( hex_string[0] ) ;
  dec_digit_1 = dec_digit( hex_string[1] ) ;
  dec_digit_2 = dec_digit( hex_string[2] ) ;

  num_flds = dec_digit_2 - dec_digit_1   ;

    switch( num_flds )
          {
          case 0 :   
              if ( dec_lngth == large_size )  
                 {
                 ret_lngth = 0;
                 }
              else
                 {
                 ret_lngth = dec_lngth;
                 }
                 break;
              
          case 1:  ret_lngth = 0 ;
                  break;

         case -1:    
                  ret_lngth = 0 ;
                  break;
         default:   
              default_lngth =  (large_size + small_size) +  (num_flds - 2);
              if ( default_lngth == dec_lngth )    
                 {
                 ret_lngth = 0 ;
                 }
              else    
                 {
                 ret_lngth = large_size +  ( dec_lngth - default_lngth );
                 }
                 break;
          }
}

/*
 *------------------------------------------------------------------------------
 *
 *------------------------------------------------------------------------------
 */
atolong( s )
char *s ;
{

long i, n;

n = 0;

for ( i= 0; s[i] >= '0' && s[i] <= '9'; ++i )
    n = 10 * n + (s[i] - '0');
return (n);

}

/*
 *------------------------------------------------------------------------------
 *
 *------------------------------------------------------------------------------
 */
dec_digit( char_2_dig )
long char_2_dig ;
{
   long ret_int;

    switch( char_2_dig )
        {

        case 48:
            ret_int = 0;
            break;

        case 49:
            ret_int = 1;
            break;

        case 50:
            ret_int = 2;
            break;

        case 51:
            ret_int = 3;
            break;

        case 52:
            ret_int = 4;
            break;

        case 53:
            ret_int = 5;
            break;

        case 54:
            ret_int = 6;
            break;

        case 55:
            ret_int = 7;
            break;

        case 56:
            ret_int = 8;
            break;

        case 57:
            ret_int = 9;
            break;

        case 65:
        case 32:
            ret_int = 0;
            break;

        case 66:
        case 97:
            ret_int = 10;
            break;

        case 67:
        case 98:
            ret_int = 11;
            break;

        case 68:
        case 99:
            ret_int = 12;
            break;

        case 69:
        case 100:
            ret_int = 13;
            break;

        case 70:
        case 101:
            ret_int = 14;
            break;

        case 102:
            ret_int = 15;
            break;

        default:
            ret_int = char_2_dig ;
            break;
        }

    return ( ret_int );
}

/*
 *------------------------------------------------------------------------------
 *
 *------------------------------------------------------------------------------
 */

str_isdigit( char_str )
char char_str[];
{
int ret_code = 0 ;
long i = 0 ;

for ( i = 0 ; i < strlen( char_str ) ; i++ )
    {
       ret_code = 0;
       ret_code = isdigit ( char_str[i] ) ;
       if ( ret_code == 0 && i < strlen(char_str) )
          {
          break;
          }
    }

   /*  printf("ret_code: [%d] char_str[%d]: [%c]\n", ret_code, i, char_str[i] ) ; */

   /* printf("%d", ret_code ) ; */

   return ( ret_code ) ;
}

