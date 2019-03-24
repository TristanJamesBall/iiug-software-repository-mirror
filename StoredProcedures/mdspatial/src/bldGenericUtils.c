/*
** Module Name:
**	bldGenericUtils.c
**
** Description:
**	This module contains INFORMIX DataBlade Generic Utilities
**
** Procedures:
**	INFORMIX BLADESMITH Generated Utilities
**	void	getFileName(
**			MI_AM_TABLE_DESC	*tableDesc,
**			const char		*ext,
**			char			*buf)
**
**	mi_integer	myStartTrace(
**				mi_lvarchar	*tfile,
**				mi_integer	level,
**				MI_FPARAM	*Gen_fparam)
**
**	char	*strtok_r(
**			char		*ptrStart,
**			const char	searchFor)
**
**	gl_mchar_t	*Gen_sscanf (
**				MI_CONNECTION	*Conn,
**				char		*Gen_Caller,
**				gl_mchar_t	*Gen_InData,
**				mi_integer	Gen_InDataLen,
**				mi_integer	Gen_Width,
**				char		*Gen_Format,
**				char		*Gen_Result)
**
**	void	Gen_Trace (
**			MI_CONNECTION	*Conn,
**			char		*Gen_Caller,
**			char		*Gen_FileName,
**			mi_integer	Gen_LineNo,
**			char		*Gen_MsgNo,
**			char		*Gen_Class,
**			mi_integer	Gen_Threshold,
**			mi_integer	Gen_MsgType)
**
**	Other Utilities
**	mi_integer	myOutputResults(
**				MI_CONNECTION	*Conn,
**				char		*stmt,
**				char		*rootFName,
**				char		*filePath,
**				char		*delim,
**				int		*nGoodRecs,
**				int		*nBadRecs)
**
**	===================================================================
**	System Call Interface FUnctions
**		myalloc(), myfreee(), my_file_open(), my_file_close(),
**		my_file_unlink(), my_file_lseek(), my_file_read(),
**		my_file_write(),
**	
*/


/*
**  The following is placed here to insure
**  that name "mangling" does not occur.
*/
#ifdef __cplusplus

extern "C"
{

#endif

	/* External Varialbles */
extern	int	sys_nerr;
extern	char	*sys_errlist[];


/* Include Blade Generic Utilities */
#include "bldGeneric.h"


void
getFileName(MI_AM_TABLE_DESC *tableDesc, const char *ext, char *buf)
{
/*
** Creates a full pathname to a table. The pathname is the directory specified
** for the extspace created with onspaces. Then, the table name and extention
** are added.
*/

	/* Grab the path to the extspace */
	strcpy(buf, mi_tab_spaceloc(tableDesc));

	/* Add table name and extension */
	strcat(buf, PATH_SLASH);
	strcat(buf, mi_tab_name(tableDesc));
	strcat(buf, ext);
}

/********************************************************************
**
** Proc Name:
**	myStartTrace
**
** Description:
**	Initiates debug trace output to an external file
**
** To Run:
**	StartTrace level
**
*/
mi_integer
myStartTrace(mi_lvarchar *tfile, mi_integer level, MI_FPARAM *Gen_fparam)
{
	mi_string	trace_set[32], fName[64], trace_file[128];
	mi_string	*r = "myStartTrace";
	int		slen;


	(void) memset(trace_set, 0, sizeof(trace_set));
	sprintf(trace_set, "%s %d", TRC_CLASS, level);

	/* Construct File Name from user parameter:
	 * Note: the file will be put in /tmp w/ suffix .trc
	 */
	slen = mi_get_varlen(tfile);
	if (slen >= sizeof(fName))
	{
		mi_db_error_raise(NULL,MI_EXCEPTION, "File name given it too long! Max is 63");
		return (MI_ERROR);
	}
	else
	{
		mi_var_to_buffer(tfile, fName);	
		fName[slen] = '\0';
	}
	sprintf(trace_file, "%s%s%s%s.trc", PATH_SLASH, "tmp", PATH_SLASH, fName);

	/* Set the trace file name */
	if (mi_tracefile_set(trace_file) == MI_ERROR)
		mi_db_error_raise(NULL, MI_EXCEPTION, "mi_tracefile_set failed!");

	/* Set the trace level */
	if (mi_tracelevel_set(trace_set) == MI_ERROR)
		mi_db_error_raise(NULL, MI_EXCEPTION, "mi_tracelevel_set failed!");


	DPRINTF(TRC_CLASS, TRC_THRESH, ("%s: Trace Level (%d)", r, level));
	return (0);
}


#if	!(_POSIX1C)
char	*
strtok_r(char *ptrStart, const char searchFor)
{
/*
** Reentrant form of strtok(). After some thought, I realized that this was not
** needed since Informix does non-preemptive threading. This version is
** slightly different than strtok(). It only allows to search for one token,
** and an eoln is also considered an end of string.

** After strtok_r() finishes, ptrStart will point to the new token, and it will
** return NULL if there are no more tokens, or a pointer to use for the next
** call of strtok_r()
*/

	mi_char	*ptrCurr;

	for (ptrCurr = ptrStart; *ptrCurr != searchFor && *ptrCurr != '\0' &&
		*ptrCurr != '\n'; ptrCurr++)
		;

	if (*ptrCurr == '\0')
		return(NULL);
	else
	{
		*ptrCurr = '\0';
		return (++ptrCurr);
	}
}
#endif

#ifdef	NEVERDEF
/*****************************************************************
**
** Function name:
**
**	Gen_sscanf
**
** Description:
**
**	This function converts formatted values.  The types converted are:
**
**		Type                    Format
**		==============================
**		gl_mchar_t                %C
**		mi_boolean                %b
**		mi_char                   %c
**		mi_date                   %D
**		mi_datetime               %T
**		mi_decimal/mi_numeric     %N
**		mi_double_precision       %lf
**		mi_int8                   %8
**		mi_integer                %d
**		mi_interval               %I
**		mi_long                   %ld
**		mi_money                  %m
**		mi_real                   %f
**		mi_unsigned_integer       %x
**
**	Conversion is performed from GLS text to the corresponding binary
**	representation.  The GLS text is assumed to be in the server locale.
**
**	Addition information about these data types may be found in
**	The Informix Guide to SQL: Syntax - Version 9.01.
**
** Parameters:
**
**	MI_CONNECTION * Conn            The database connection.
**	char *          Gen_Caller         Name of the calling function.
**	gl_mchar_t *    Gen_InData         The input string data.
**	mi_integer      Gen_InDataLen      The length of Gen_InData.
**	mi_integer      Gen_Width          Max length if data is text.
**	char *          Gen_Format         The data's format.
**	char *          Gen_Result         Place the result here.
**
** Return value:
**
**	gl_mchar_t *                       The new scan position.
**
** History:
**
**	Jun 19, 1997 - Generated by BladeSmith Version 3.40.TXXXXX.
**
** Identification:
**
**	Warning: Do not remove or modify this comment:
**	    Gen_sscanf FunctionId: 3AC0E360-5A81-11d0-A2E7-00AA0009BF87
**
******************************************************************
*/
gl_mchar_t *
Gen_sscanf
(
MI_CONNECTION *         Conn,           /* The database connection.           */
char *                  Gen_Caller,        /* Name of the calling function.      */
gl_mchar_t *            Gen_InData,        /* The input string data.             */
mi_integer              Gen_InDataLen,     /* The length of Gen_InData.          */
mi_integer              Gen_Width,         /* Max length if data is text.        */
char *                  Gen_Format,        /* The data's format.                 */
char *                  Gen_Result         /* Place the result here.             */
)
{
	gl_mchar_t *    Gen_In;            /* Scanning ptr.                      */
	gl_mchar_t *    Gen_SaveIn;        /* Save Gen_In here.                  */
	gl_mchar_t      Gen_NextChar;      /* Get the next char here.            */
	char *          Gen_InStart;       /* Gen_In before advancement.         */
	gl_mchar_t *    Gen_Out;           /* Place the GLS result here.         */
	mi_integer      Gen_ByteCount;     /* The number of bytes.               */

	Gen_In        = Gen_InData;
	Gen_Out       = (gl_mchar_t *)Gen_Result;
	Gen_ByteCount = 0;

	/* Scan past non-format characters. */
	while( *Gen_Format && *Gen_In )
	{
		/* Scan past and ignore white space in the data. */
		while( Gen_In < Gen_InData + Gen_InDataLen )
		{
			/* Stop at the first non-blank. */
			if( !ifx_gl_ismblank( Gen_In, 4 ) )
			{
				break;
			}

			/* Advance to the next character. */
			Gen_In = ifx_gl_mbsnext( Gen_In, 4 );

			/* Keep track of how far we've advanced. */
			Gen_ByteCount += ifx_gl_mblen( Gen_In, 4 );
		}

		/* Check for the format character. */
		if( *Gen_Format == '%' )
		{
			break;
		}

		/*
		**	The format character and the input string
		**	must match up to the format character.
		**	If not, issue a message.
		*/
		if( *(char *)Gen_In != *Gen_Format )
		{
			goto parse_error;
		}

		/* Keep track of how far we've advanced. */
		Gen_ByteCount += ifx_gl_mblen( Gen_In, 4 );

		/* Advance to the next character. */
		Gen_In = ifx_gl_mbsnext( Gen_In, 4 );

		/* Advance to the next character. */
		++Gen_Format;
	}

	/* The following code now handles the various format types. */

	if( !strncmp( Gen_Format, "%s %n", 5 ) && Gen_Width )
	{
		if( '"' != *Gen_In )
		{
			/*
			** Input parsing has failed so issue
			** the following message and quit.
			**
			** 	"Double-quoted string expected
			**	 in input in <Gen_Caller>."
			*/
			DBDK_TRACE_ERROR( Gen_Caller, ERRORMESG7, 10 );

			/* not reached */
		}

		/* Advance past the leading quote. */
		Gen_In = ifx_gl_mbsnext( Gen_In, 4 );

		/* Copy while there's sufficient room. */
		while( Gen_Width )
		{
			Gen_InStart = (char *)Gen_In;

			switch( *Gen_In )
			{
				/*
				** If '"' is seen, check to see
				** if the next character is also
				** a '"'. If so, '"' is embedded.
				** Otherwise, it is EOS.
				*/
				case '"':
					Gen_SaveIn = Gen_In;
					Gen_NextChar = *ifx_gl_mbsnext( Gen_In, 4 );
					Gen_In = Gen_SaveIn;
					if( Gen_NextChar == '"' )
					{
						*Gen_Out++ = '"';
						break;
					}

					*Gen_Out = '\0';

					/* Advance past the trailing quote. */
					Gen_In = ifx_gl_mbsnext( Gen_In, 4 );

					/* Advance past the trailing space. */
					Gen_In = ifx_gl_mbsnext( Gen_In, 4 );

					return Gen_In;

				case '\0':
					/*
					** Input parsing has failed so issue
					** the following message and quit.
					**
					** 	"Input string is not terminated with double-quote
					**	 in <Gen_Caller>."
					*/
					DBDK_TRACE_ERROR( Gen_Caller, ERRORMESG9, 10 );

					/* not reached */

				default:
					*Gen_Out++ = *Gen_In;
					Gen_In = ifx_gl_mbsnext( Gen_In, 4 );
					Gen_Width -= (char *)Gen_In - Gen_InStart;

					break;
			}
		}

		/*
		** Input parsing has failed so issue
		** the following message and quit.
		**
		** 	"Input string is too long in <Gen_Caller>."
		*/
		DBDK_TRACE_ERROR( Gen_Caller, ERRORMESG10, 10 );

		/* not reached */
	}

	/* Check for an mi_integer. */
	else if( !strncmp( Gen_Format, "%d %n", 5 ) )
	{
		mi_decimal   Gen_dec_number;  /* Store an mi_decimal value here. */

		/* Convert the GLS string to a decimal value. */
		if( ifx_gl_convert_number( &Gen_dec_number, (char *)Gen_In, "%d" ) == -1 )
		{
			goto parse_error;
		}

		/* Convert the decimal to a 'C' integer. */
		if( dectoint( &Gen_dec_number, (int *)Gen_Result ) != 0 )
		{
			goto parse_error;
		}

		/* Scan past the mi_integer value. */
		while( Gen_In < Gen_InData + Gen_InDataLen )
		{
			/* Stop at the first non-number. */
			if( !(ifx_gl_ismdigit( Gen_In, 4 ) ||
				 *Gen_In == 'e'                ||
				 *Gen_In == 'E'                ||
				 *Gen_In == '.'                ||
				 *Gen_In == '+'                ||
				 *Gen_In == '-')               )
			{
				break;
			}

			/* Keep track of how far we've advanced. */
			Gen_ByteCount += ifx_gl_mblen( Gen_In, 4 );

			/* Advance to the next character. */
			Gen_In = ifx_gl_mbsnext( Gen_In, 4 );
		}

		/* Advance the format string. */
		Gen_Format += 5;
	}

	/* Check for a double value. */
	else if( !strncmp( Gen_Format, "%lf %n", 6 ) )
	{
		mi_decimal   Gen_dec_number;  /* Store an mi_decimal value here. */

		/* Convert the GLS string to a decimal value. */
		if( ifx_gl_convert_number( &Gen_dec_number, (char *)Gen_In, "%e" ) == -1 )
		{
			goto parse_error;
		}

		/* Convert the decimal to a 'C' double. */
		if( dectodbl( &Gen_dec_number, (double *)Gen_Result ) != 0 )
		{
			goto parse_error;
		}

		/* Scan past the number. */
		while( Gen_In < Gen_InData + Gen_InDataLen )
		{
			/* Stop at the first non-number. */
			if( !(ifx_gl_ismdigit( Gen_In, 4 ) ||
				 *Gen_In == 'e'                ||
				 *Gen_In == 'E'                ||
				 *Gen_In == '.'                ||
				 *Gen_In == '+'                ||
				 *Gen_In == '-')               )
			{
				break;
			}

			/* Keep track of how far we've advanced. */
			Gen_ByteCount += ifx_gl_mblen( Gen_In, 4 );

			/* Advance to the next character. */
			Gen_In = ifx_gl_mbsnext( Gen_In, 4 );
		}

		/* Advance the format string. */
		Gen_Format += 6;
	}

	/* Check for a float value. */
	else if( !strncmp( Gen_Format, "%f %n", 5 ) )
	{
		mi_double_precision Gen_dbl_number; /* Store an mi_float value here.   */
		mi_decimal          Gen_dec_number; /* Store an mi_decimal value here. */

		/* Convert the GLS string to a decimal value. */
		if( ifx_gl_convert_number( &Gen_dec_number, (char *)Gen_In, "%e" ) == -1 )
		{
			goto parse_error;
		}

		/* Convert the decimal to a 'C' float. */
		if( dectodbl( &Gen_dec_number, &Gen_dbl_number ) != 0 )
		{
			goto parse_error;
		}
		*(float *)Gen_Result = (float)Gen_dbl_number;

		/* Scan past the float value. */
		while( Gen_In < Gen_InData + Gen_InDataLen )
		{
			/* Stop at the first non-number. */
			if( !(ifx_gl_ismdigit( Gen_In, 4 ) ||
				 *Gen_In == 'e'                ||
				 *Gen_In == 'E'                ||
				 *Gen_In == '.'                ||
				 *Gen_In == '+'                ||
				 *Gen_In == '-')               )
			{
				break;
			}

			/* Keep track of how far we've advanced. */
			Gen_ByteCount += ifx_gl_mblen( Gen_In, 4 );

			/* Advance to the next character. */
			Gen_In = ifx_gl_mbsnext( Gen_In, 4 );
		}

		/* Advance the format string. */
		Gen_Format += 5;
	}

	/* Check for a long value. */
	else if( !strncmp( Gen_Format, "%ld %n", 6 ) )
	{
		mi_decimal   Gen_dec_number;  /* Store an mi_decimal value here. */

		/* Convert the GLS string to a decimal value. */
		if( ifx_gl_convert_number( &Gen_dec_number, (char *)Gen_In, "%d" ) == -1 )
		{
			goto parse_error;
		}

		/* Convert the decimal to a 'C' long. */
		if( dectolong( &Gen_dec_number, (long *)Gen_Result ) != 0 )
		{
			goto parse_error;
		}

		/* Scan past the long value. */
		while( Gen_In < Gen_InData + Gen_InDataLen )
		{
			/* Stop at the first non-number. */
			if( !(ifx_gl_ismdigit( Gen_In, 4 ) ||
				 *Gen_In == 'e'                ||
				 *Gen_In == 'E'                ||
				 *Gen_In == '.'                ||
				 *Gen_In == '+'                ||
				 *Gen_In == '-')               )
			{
				break;
			}

			/* Keep track of how far we've advanced. */
			Gen_ByteCount += ifx_gl_mblen( Gen_In, 4 );

			/* Advance to the next character. */
			Gen_In = ifx_gl_mbsnext( Gen_In, 4 );
		}

		/* Advance the format string. */
		Gen_Format += 6;
	}

	/* Check for an int8 value. */
	else if( !strncmp( Gen_Format, "%8 %n", 5 ) )
	{
		gl_mchar_t * Gen_Int8Ptr;     /* Scanning pointer.             */
		gl_mchar_t * Gen_Int8Ptr2;    /* Scanning pointer.             */
		mi_integer   Gen_Int8Index;   /* Keep track of the length.     */
		mi_integer   Gen_Int8Ret;     /* ifx_int8cvasc return value.   */
		char         Gen_Int8Str[80]; /* Hold the mi_int8 string here. */

		/*
		** Transfer the data value to a NULL terminated
		** buffer for conversion by ifx_int8cvasc.
		*/
		for( Gen_Int8Ptr   = (gl_mchar_t *)Gen_Int8Str,
			 Gen_Int8Ptr2  = Gen_In,
			 Gen_Int8Index = 0;
				Gen_In < Gen_InData + Gen_InDataLen &&
				!ifx_gl_ismblank( Gen_In, 4 ); )
		{
			/* Advance the input pointer. */
			Gen_In = ifx_gl_mbsnext( Gen_In, 4 );

			/* Keep track of the length. */
			++Gen_Int8Index;
			++Gen_ByteCount;
		}

		/* Copy the string and terminate. */
		ifx_gl_mbscpy( (gl_mchar_t *)Gen_Int8Str, Gen_Int8Ptr2,
				(int)(Gen_InData - Gen_Int8Ptr2) );
		Gen_Int8Str[Gen_InData - Gen_Int8Ptr2] = '\0';

		/* Check for an empty string. */
		if( Gen_Int8Index == 0 )
		{
			goto parse_error;
		}

		/* Convert the mi_int8 value from text to internal format. */
		Gen_Int8Ret = ifx_int8cvasc( Gen_Int8Str, strlen( Gen_Int8Str ),
		                             (ifx_int8_t *)&Gen_Result );
		if( Gen_Int8Ret )
		{
			goto parse_error;
		}

		/* Scan past the int8 value. */
		while( Gen_In < Gen_InData + Gen_InDataLen )
		{
			/* Stop at the first non-number. */
			if( !(ifx_gl_ismdigit( Gen_In, 4 ) ||
				 *Gen_In == 'e'                ||
				 *Gen_In == 'E'                ||
				 *Gen_In == '.'                ||
				 *Gen_In == '+'                ||
				 *Gen_In == '-')               )
			{
				break;
			}

			/* Keep track of how far we've advanced. */
			Gen_ByteCount += ifx_gl_mblen( Gen_In, 4 );

			/* Advance to the next character. */
			Gen_In = ifx_gl_mbsnext( Gen_In, 4 );
		}

		/* Advance the format string. */
		Gen_Format += 5;
	}

	/*
	** Check for a boolean value.  Only 'T' or 't'
	** (for True) and  'F' or 'f' (for False)  are
	** accepted.
	*/
	else if( !strncmp( Gen_Format, "%b %n", 5 ) )
	{
		if( *(char *)Gen_In == 'T' || *(char *)Gen_In == 't' )
		{
			*(char *)Gen_Result = 1;
		}
		else if( *(char *)Gen_In == 'F' || *(char *)Gen_In == 'f' )
		{
			*(char *)Gen_Result = 0;
		}
		else
		{
			goto parse_error;
		}

		Gen_ByteCount += sizeof(char);

		/* Advance the format string. */
		Gen_Format += 5;
	}

	/* Check for an unsigned int value. */
	else if( !strncmp( Gen_Format, "%x %n", 5 ) )
	{
		mi_decimal Gen_dec_number; /* Store an mi_decimal value here. */

		/* Convert the GLS string to a decimal value. */
		if( ifx_gl_convert_number( &Gen_dec_number, (char *)Gen_In, "%u" ) == -1 )
		{
			goto parse_error;
		}

		/* Convert the decimal to a 'C' unsigned integer. */
		if( dectoint( &Gen_dec_number, (int *)Gen_Result ) != 0 )
		{
			goto parse_error;
		}

		/* Scan past the unsigned int value. */
		while( Gen_In < Gen_InData + Gen_InDataLen )
		{
			/* Stop at the first non-number. */
			if( !(ifx_gl_ismdigit( Gen_In, 4 ) ||
				 *Gen_In == 'e'                ||
				 *Gen_In == 'E'                ||
				 *Gen_In == '.'                ||
				 *Gen_In == '+'                ||
				 *Gen_In == '-')               )
			{
				break;
			}

			/* Keep track of how far we've advanced. */
			Gen_ByteCount += ifx_gl_mblen( Gen_In, 4 );

			/* Advance to the next character. */
			Gen_In = ifx_gl_mbsnext( Gen_In, 4 );
		}

		/* Advance the format string. */
		Gen_Format += 5;
	}

	/* Check for a multibyte character. */
	else if( !strncmp( Gen_Format, "%C %n", 5 ) )
	{
		/* Copy the entire multibyte character. */
		Gen_ByteCount += ifx_gl_mblen( Gen_In, 4 );
		memcpy( Gen_Result, Gen_In, Gen_ByteCount );

		/* Scan to trailing white space. */
		while( Gen_In < Gen_InData + Gen_InDataLen )
		{
			/* Stop at the first non-blank. */
			if( !ifx_gl_ismblank( Gen_In, 4 ) )
			{
				break;
			}

			/* Keep track of how far we've advanced. */
			Gen_ByteCount += ifx_gl_mblen( Gen_In, 4 );

			/* Advance to the next character. */
			Gen_In = ifx_gl_mbsnext( Gen_In, 4 );
		}

		/* Advance the format string. */
		Gen_Format += 5;
	}

	/* Check for an mi_money value. */
	else if( !strncmp( Gen_Format, "%m %n", 5 ) )
	{
		gl_mchar_t *   Gen_MoneyPtr;     /* Scanning pointer.                */
		gl_mchar_t *   Gen_MoneyPtr2;    /* Scanning pointer.                */
		mi_lvarchar *  Gen_MoneyLV;      /* mi_lvarchar ptr to Gen_MoneyStr. */
		mi_money *     Gen_MoneyVal;     /* The binary money value.          */
		mi_integer     Gen_MoneyIndex;   /* Keep track of the length.        */
		char           Gen_MoneyStr[80]; /* Hold the mi_money string here.   */

		/*
		** Transfer the data value to a NULL terminated
		** buffer for conversion by mi_money_to_binary.
		*/
		for( Gen_MoneyPtr   = (gl_mchar_t *)Gen_MoneyStr,
			 Gen_MoneyPtr2  = Gen_In,
			 Gen_MoneyIndex = 0;
				Gen_In < Gen_InData + Gen_InDataLen &&
				!ifx_gl_ismblank( Gen_In, 4 ); )
		{
			/* Advance the input pointer. */
			Gen_In = ifx_gl_mbsnext( Gen_In, 4 );

			/* Keep track of the length. */
			++Gen_MoneyIndex;
			++Gen_ByteCount;
		}

		/* Copy the string and terminate. */
		ifx_gl_mbscpy( (gl_mchar_t *)Gen_MoneyStr, Gen_MoneyPtr2,
					(int)(Gen_In - Gen_MoneyPtr2) );
		Gen_MoneyStr[Gen_In - Gen_MoneyPtr2] = '\0';

		/* Check for an empty string. */
		if( Gen_MoneyIndex == 0 )
		{
			goto parse_error;
		}

		/* Convert the money string to mi_lvarchar. */
		Gen_MoneyLV = mi_string_to_lvarchar( Gen_MoneyStr );

		/* Check for an error in conversion. */
		if( Gen_MoneyLV == 0 )
		{
			goto parse_error;
		}

		/* Convert the money string to internal format. */
		Gen_MoneyVal = mi_money_to_binary( Gen_MoneyLV );

		/* Check for an error in conversion. */
		if( Gen_MoneyVal == NULL )
		{
			goto parse_error;
		}

		/* Copy to the UDT data area. */
		memcpy( Gen_Result, Gen_MoneyVal, sizeof(mi_money) );

		/* ... and free the temporary money data values. */
		mi_free( Gen_MoneyLV );
		mi_free( Gen_MoneyVal );

		/* Scan past the money value. */
		while( Gen_In < Gen_InData + Gen_InDataLen )
		{
			/* Stop at the first non-number. */
			if( !(ifx_gl_ismdigit( Gen_In, 4 ) ||
				 *Gen_In == 'e'                ||
				 *Gen_In == 'E'                ||
				 *Gen_In == '.'                ||
				 *Gen_In == '+'                ||
				 *Gen_In == '-')               )
			{
				break;
			}

			/* Keep track of how far we've advanced. */
			Gen_ByteCount += ifx_gl_mblen( Gen_In, 4 );

			/* Advance to the next character. */
			Gen_In = ifx_gl_mbsnext( Gen_In, 4 );
		}

		/* Advance the format string. */
		Gen_Format += 5;
	}

	/* Check for an mi_numeric/mi_decimal value. */
	else if( !strncmp( Gen_Format, "%N %n", 5 ) )
	{
		gl_mchar_t * Gen_DecPtr;     /* Scanning pointer.                */
		gl_mchar_t * Gen_DecPtr2;    /* Scanning pointer.                */
		mi_decimal   Gen_DecVal;     /* The binary decimal value.        */
		mi_integer   Gen_DecIndex;   /* Keep track of the length.        */
		mi_integer   Gen_DecRet;     /* deccvasc return value.           */
		char         Gen_DecStr[80]; /* Hold the mi_decimal string here. */

		/*
		** Transfer the data value to a NULL terminated
		** buffer for conversion by deccvasc.
		*/
		for( Gen_DecPtr   = (gl_mchar_t *)Gen_DecStr,
			 Gen_DecPtr2  = Gen_In,
			 Gen_DecIndex = 0;
				Gen_In < Gen_InData + Gen_InDataLen &&
				!ifx_gl_ismblank( Gen_In, 4 ); )
		{
			/* Advance the input pointer. */
			Gen_In = ifx_gl_mbsnext( Gen_In, 4 );

			/* Keep track of the length. */
			++Gen_DecIndex;
			++Gen_ByteCount;
		}

		/* Copy the string and terminate. */
		ifx_gl_mbscpy( (gl_mchar_t *)Gen_DecStr, Gen_DecPtr2,
					(int)(Gen_In - Gen_DecPtr2) );
		Gen_DecStr[Gen_In - Gen_DecPtr2] = '\0';

		/* Check for an empty string. */
		if( Gen_DecIndex == 0 )
		{
			goto parse_error;
		}

		/* Convert the mi_decimal value from text to internal format. */
		Gen_DecRet = deccvasc( Gen_DecStr, strlen( Gen_DecStr ), &Gen_DecVal );

		/* Check for an error in conversion. */
		if( Gen_DecRet )
		{
			goto parse_error;
		}

		/* Copy to the UDT data area. */
		memcpy( Gen_Result, &Gen_DecVal, sizeof(mi_decimal) );

		/* Scan past the decimal value. */
		while( Gen_In < Gen_InData + Gen_InDataLen )
		{
			/* Stop at the first non-number. */
			if( !(ifx_gl_ismdigit( Gen_In, 4 ) ||
				 *Gen_In == 'e'                ||
				 *Gen_In == 'E'                ||
				 *Gen_In == '.'                ||
				 *Gen_In == '+'                ||
				 *Gen_In == '-')               )
			{
				break;
			}

			/* Keep track of how far we've advanced. */
			Gen_ByteCount += ifx_gl_mblen( Gen_In, 4 );

			/* Advance to the next character. */
			Gen_In = ifx_gl_mbsnext( Gen_In, 4 );
		}

		/* Advance the format string. */
		Gen_Format += 5;
	}

	/* Check for an mi_date value. */
	else if( !strncmp( Gen_Format, "%D %n", 5 ) )
	{
		gl_mchar_t * Gen_DatePtr;     /* Scanning pointer.             */
		gl_mchar_t * Gen_DatePtr2;    /* Scanning pointer.             */
		long         Gen_DateVal;     /* The binary date value.        */
		mi_integer   Gen_DateIndex;   /* Keep track of the length.     */
		mi_integer   Gen_RstrdateRet; /* rstrdate return value.        */
		char         Gen_DateStr[80]; /* Hold the mi_date string here. */

		/*
		** Transfer the data value to a NULL terminated
		** buffer for conversion by rstrdate.
		*/
		for( Gen_DatePtr   = (gl_mchar_t *)Gen_DateStr,
			 Gen_DatePtr2  = Gen_In,
			 Gen_DateIndex = 0;
				Gen_In < Gen_InData + Gen_InDataLen &&
				!ifx_gl_ismblank( Gen_In, 4 ); )
		{
			/* Advance the input pointer. */
			Gen_In = ifx_gl_mbsnext( Gen_In, 4 );

			/* Keep track of the length. */
			++Gen_DateIndex;
			++Gen_ByteCount;
		}

		/* Copy the string and terminate. */
		ifx_gl_mbscpy( (gl_mchar_t *)Gen_DateStr, Gen_DatePtr2,
					(int)(Gen_In - Gen_DatePtr2) );
		Gen_DateStr[Gen_In - Gen_DatePtr2] = '\0';

		/* Check for an empty string. */
		if( Gen_DateIndex == 0 )
		{
			goto parse_error;
		}

		/* Convert the date string to internal format. */
		Gen_RstrdateRet = rstrdate( Gen_DateStr, &Gen_DateVal );

		/* Check for an error in conversion. */
		if( Gen_RstrdateRet )
		{
			goto parse_error;
		}

		/* Copy to the UDT data area. */
		memcpy( Gen_Result, &Gen_DateVal, sizeof(mi_date) );

		/* Scan past the date string. */
		while( Gen_In < Gen_InData + Gen_InDataLen )
		{
			/* Stop at the first non-number. */
			if( !ifx_gl_ismdigit( Gen_In, 4 ) )
			{
				break;
			}

			/* Keep track of how far we've advanced. */
			Gen_ByteCount += ifx_gl_mblen( Gen_In, 4 );

			/* Advance to the next character. */
			Gen_In = ifx_gl_mbsnext( Gen_In, 4 );
		}

		/* Advance the format string. */
		Gen_Format += 5;
	}

	/* Check for an mi_datetime value. */
	else if( !strncmp( Gen_Format, "%T %n", 5 ) )
	{
		gl_mchar_t * Gen_DTPtr;      /* Scanning pointer.             */
		gl_mchar_t * Gen_DTPtr2;     /* Scanning pointer.             */
		mi_datetime  Gen_DTVal;      /* The binary date value.        */
		mi_integer   Gen_DTIndex;    /* Keep track of the length.     */
		int          Gen_Blanks;     /* Number of blanks scanned.     */
		int          Gen_DtcvascRet; /* dtcvasc return value.         */
		char         Gen_DTStr[80];  /* Hold the mi_date string here. */

		/*
		** Transfer the data value to a NULL terminated
		** buffer for conversion by dtcvasc.
		*/
		for( Gen_DTPtr   = (gl_mchar_t *)Gen_DTStr,
			 Gen_DTPtr2  = Gen_In,
			 Gen_Blanks  = 0,
			 Gen_DTIndex = 0;
				Gen_In < Gen_InData + Gen_InDataLen; )
		{
			/* Stop at the second blank. */
			if( ifx_gl_ismblank( Gen_In, 4 ) && ++Gen_Blanks == 2 )
			{
				break;
			}

			/* Advance the input pointer. */
			Gen_In = ifx_gl_mbsnext( Gen_In, 4 );

			/* Keep track of the length. */
			++Gen_DTIndex;
			++Gen_ByteCount;
		}

		/* Copy the string and terminate. */
		ifx_gl_mbscpy( (gl_mchar_t *)Gen_DTStr, Gen_DTPtr2,
					(int)(Gen_In - Gen_DTPtr2) );
		Gen_DTStr[Gen_In - Gen_DTPtr2] = '\0';

		/* Check for an empty string. */
		if( Gen_DTIndex == 0 )
		{
			goto parse_error;
		}

		/*
		** Set the  mi_datetime  qualifier.   It is
		** copied from the return value's qualifier.
		*/
		Gen_DTVal.dt_qual = ((mi_datetime *)Gen_Result)->dt_qual;

		/* Convert the mi_datetime value to internal format. */
		Gen_DtcvascRet = dtcvasc( Gen_DTStr, &Gen_DTVal );

		/* Check to insure that the conversion was successful. */
		if( Gen_DtcvascRet )
		{
			goto parse_error;
		}

		/* Copy to the UDT data area. */
		memcpy( Gen_Result, &Gen_DTVal, sizeof(mi_datetime) );

		/* Scan past the datetime string. */
		while( Gen_In < Gen_InData + Gen_InDataLen )
		{
			/* Stop at the first non-number. */
			if( !ifx_gl_ismdigit( Gen_In, 4 ) )
			{
				break;
			}

			/* Keep track of how far we've advanced. */
			Gen_ByteCount += ifx_gl_mblen( Gen_In, 4 );

			/* Advance to the next character. */
			Gen_In = ifx_gl_mbsnext( Gen_In, 4 );
		}

		/* Advance the format string. */
		Gen_Format += 5;
	}

	/* Handle all other types using sscanf. */
	else if( 1 != sscanf( (char *)Gen_In, Gen_Format, Gen_Out, &Gen_ByteCount ) )
	{
		goto parse_error;
	}

	/* Satisfy any remaining non-format characters in the format string. */
	while( *Gen_Format && *Gen_In )
	{
		/* Scan past trailing white space in the data. */
		while( Gen_In < Gen_InData + Gen_InDataLen )
		{
			/* Stop at the first non-blank. */
			if( !ifx_gl_ismblank( Gen_In, 4 ) )
			{
				break;
			}

			/* Keep track of how far we've advanced. */
			Gen_ByteCount += ifx_gl_mblen( Gen_In, 4 );

			/* Advance to the next character. */
			Gen_In = ifx_gl_mbsnext( Gen_In, 4 );
		}

		/* Check for the format character. */
		if( *Gen_Format != *(char *)Gen_In )
		{
			break;
		}

		/*
		**	The non-format character and the input data
		**	must match. If not, issue a message.
		*/
		if( *(char *)Gen_In != *Gen_Format )
		{
			goto parse_error;
		}

		/* Keep track of how far we've advanced. */
		Gen_ByteCount += ifx_gl_mblen( Gen_In, 4 );

		/* Advance to the next character. */
		Gen_In = ifx_gl_mbsnext( Gen_In, 4 );

		/* Advance to the next character. */
		++Gen_Format;
	}

	/*	** Finally, scan past trailing spaces
	** and non-format characters.
	*/

	/* Scan past trailing white space in the data. */
	while( Gen_In < Gen_InData + Gen_InDataLen )
	{
		/* Stop at the first non-blank. */
		if( !ifx_gl_ismblank( Gen_In, 4 ) )
		{
			break;
		}

		/* Keep track of how far we've advanced. */
		Gen_ByteCount += ifx_gl_mblen( Gen_In, 4 );

		/* Advance to the next character. */
		Gen_In = ifx_gl_mbsnext( Gen_In, 4 );
	}

	return Gen_InData + Gen_ByteCount;

parse_error:

	/*
	** Input parsing has failed so issue
	** the following message and quit.
	**
	** 	"Input data format error in <Gen_Caller>."
	*/
	DBDK_TRACE_ERROR( Gen_Caller, ERRORMESG11, 10 );

	/* not reached */
	return(NULL);
}
/* Warning: Do not modify. Gen_sscanf checksum: 1109445616 */
#endif


/*************************************************************************
**
** Function name:
**
**	Gen_Trace
**
** Description:
**
**	This function writes trace information to the trace file.
**
**	Complete information about tracing may be found in
**	the INFORMIX-DataBlade API, User's Guide, Version 9.0.
**
**	To enable tracing, you must first create a trace class
**	by inserting a record into the systraceclasses system
**	catalog:
**
**		insert into informix.systraceclasses(name)
**		values('SpatialTypes');
**
**	The name of the trace file must be set. If the file name
**	is not set, the server uses a default file name:
**	the session id followed by ".trc" in the /tmp directory.
**	Use "onstat -g ses" to get the session id.
**
**	The following code snippet may be used to set the name
**	of the output trace file from within your code.
**
**		mi_tracefile_set( "/yourpath/yourfile.trc" );
**
**	Alternately, the TraceSet_SpatialTypes procedure may be
**	used from SQL to set the trace file name and trace threshold
**	level.  See this procedure for more details.
**
**	To insure that tracing text  actually  appears in the
**	output trace file, SERVER_LOCALE, CLIENT_LOCALE,  and
**	DB_LOCALE must be set in the environment to the
**	appropriate locale (e.g., "en_us.1252").
**
** Parameters:
**
**	MI_CONNECTION * Conn            The database connection.
**	char *          Gen_Caller         Call originated from this routine.
**	char *          Gen_FileName       Call originated in this file.
**	mi_integer      Gen_LineNo         Call originated on this line.
**	char *          Gen_MsgNo          ERRORMESG number.
**	char *          Gen_Class          Tracing class.
**	mi_integer      Gen_Threshold      Tracing threshold.
**	mi_integer      Gen_MsgType        MI_SQL | MI_MESSAGE | DBDK_TRACE.
**
** Return value:
**
**	None.
**
** History:
**
**	Jun 19, 1997 - Generated by BladeSmith Version 3.40.TXXXXX.
**
** Identification:
**
**	Warning: Do not remove or modify this comment:
**	    Gen_Trace FunctionId: 59DEDB71-760B-11d0-A2EC-00AA0009BF87
**
*************************************************************************
*/
void
Gen_Trace
(
MI_CONNECTION *         Conn,           /* The database connection.           */
char *                  Gen_Caller,        /* Call originated from this routine. */
char *                  Gen_FileName,      /* Call originated in this file.      */
mi_integer              Gen_LineNo,        /* Call originated on this line.      */
char *                  Gen_MsgNo,         /* ERRORMESG number.                  */
char *                  Gen_Class,         /* Tracing class.                     */
mi_integer              Gen_Threshold,     /* Tracing threshold.                 */
mi_integer              Gen_MsgType        /* MI_SQL | MI_MESSAGE | DBDK_TRACE.  */
)
{
	/* Route the message to the trace file?. */
	if( Gen_MsgType & DBDK_TRACE )
	{
		/* Write the message to the trace file. */
		GL_DPRINTF( Gen_Class,
		            Gen_Threshold,
		            (
		                Gen_MsgNo,
		                "FUNCTION%s", Gen_Caller,      /* Substitute the caller here.    */
		                "FILENAME%s", Gen_FileName,    /* Substitute the file name here. */
		                "LINENO%d",   Gen_LineNo,      /* Substitute the line info here. */
		                MI_LIST_END                    /* Terminate the list!!           */
		            )
		          );
	}

	/* Mask off the mi_db_error_raise flags. */
	Gen_MsgType &= 0xffff;

	/* Route the message back to the user? */
	if( Gen_MsgType )
	{
		/* If requested, also write the message to the user. */
		mi_db_error_raise( Conn,                    /* This is the connection handle. */
		                   Gen_MsgType,                /* Route to the user.             */
		                   Gen_MsgNo,                  /* Print this message.            */
		                   "FUNCTION%s", Gen_Caller,   /* Substitute the caller here.    */
		                   (char *)NULL );             /* Terminator.                    */

		/*
		** mi_db_error_raise may not return
		** and this line may not be reached.
		*/
	}
}
/* Warning: Do not modify. Gen_Trace checksum: 785700874  */


/* Other Utilities
** ====================================================================== */

/* Name:
**	mi_integer	myOutputResults()
**
** Description:
**	This function writes the output of a query to a file.  It creates
** fileName.dat and fileName.log containing good and bad results respectively.
** NULL values are currently considered BAD data.
**	Call this procedure AFTER mi_exec_query();
**
** Arguments:
**	MI_CONNECTION	*Conn		- current Open connection
**	char		*stmt		- Select statement to execute
**	char		*rootFName	- filename w/out path or suffix
**	char		*filePath	- directory path to file
**	char		*delim		- field delimeter string
**	int		*nGoodRecs	- no. of "good" records written
**	int		*nBadRecs	- no. of "bad" records written
*/

mi_integer
myOutputResults(
	MI_CONNECTION	*Conn,
	char		*stmt,
	char		*rootFName,
	char		*filePath,
	char		*delim,
	int		*nGoodRecs,
	int		*nBadRecs
)
{
	MI_ROW		*row;
	MI_ROW_DESC	*rowDesc;
	mi_string	*r = "myOutputResults";
	char		recBuf[1024], outBuf[8192], errBuf[1024],
			outDataFname[256], outErrorFname[256],
			*temp, *cp, *cp1;
	int		i, nRecs = 0, nBRecs = 0, nCols,
			delLen, len, len1, fd = -1, fde = -1, error, rowError;


	/* First Open the Data and Error files
	 */
	sprintf(outDataFname, "%s/%s.dat", filePath, rootFName);
	if ((fd = mi_file_open(outDataFname, (O_RDWR | O_CREAT), 0664)) < 0)
	{
		sprintf(errBuf, "%s: unable to open %s!\n", r, outDataFname);
		goto OutputError;
	}
	sprintf(outErrorFname, "%s/%s.bad", filePath, rootFName);
	if ((fde = mi_file_open(outErrorFname, (O_RDWR | O_CREAT), 0664)) < 0)
	{
		sprintf(errBuf, "%s: unable to open %s!\n", r, outErrorFname);
		goto OutputError;
	}


	/* 2nd Submit the statement
	 */
	if (mi_exec(Conn, stmt, MI_QUERY_NORMAL) == MI_ERROR)
	{
		sprintf(errBuf, "%s: query failed!", r);
		goto OutputError;
	}


	/* Initialize loop constants */
	cp = outBuf;
	delLen = strlen(delim);
	rowDesc = mi_get_row_desc_without_row(Conn);
	nCols = mi_column_count(rowDesc);

	/* 3rd Iterate thru results and write to file
	 */
	while ((row = mi_next_row(Conn, &error)) != NULL)
	{
		/* Iterate thru columns */
		rowError = 0;
		cp1 = recBuf;
		for (i=0; i<nCols; i++)
		{
			switch (mi_value(row, i, (MI_DATUM *) &temp, &len))
			{
			case MI_ERROR:
			case MI_NULL_VALUE:
				rowError = 1;
				goto SkipRow;

			case MI_NORMAL_VALUE:
				strncpy(cp1, temp, len);
				cp1 += len;
				strncpy(cp1, delim, delLen);
				cp1 += delLen;
			}
		}

		/* Append record to outBuf & output if full */
		*cp1++ = '\n';
		len = cp1 - recBuf;
		if ((cp + len - outBuf) > sizeof(outBuf))
		{
			len1 = cp - outBuf;
			if (mi_file_write(fd, outBuf, len1) != len1)
			{
				sprintf(errBuf, "%s: data write failure!\n", r);
				goto OutputError;
			}
			cp = outBuf;
		}
		strncpy(cp, recBuf, len);
		cp += len;
SkipRow:
		if (rowError)
		{
			++nBRecs;
			*cp1 = '\0';
			sprintf(errBuf, "Row [%d] RecBuf [%s]\n", nRecs, recBuf);
			mi_file_write(fde, errBuf, strlen(errBuf));
		}
		++nRecs;
	}

	/* Output anything left in buffer */
	if (cp > outBuf)
	{
		len1 = cp - outBuf;
		if (mi_file_write(fd, outBuf, len1) != len1)
		{
			sprintf(errBuf, "%s: data write failure!\n", r);
			goto OutputError;
		}
	}

	/* 4th Close file, finish query and close DB connection */
	mi_file_close(fd);
	mi_file_close(fde);
	mi_query_finish(Conn);

	/* Fill in record counts and return success */
	*nGoodRecs = nRecs - nBRecs;
	*nBadRecs = nBRecs;
	return(1);

OutputError:
	if (fd >= 0)
		mi_file_close(fd);
	if (fde >= 0)
		mi_file_close(fde);
	mi_db_error_raise(NULL, MI_EXCEPTION, errBuf);
	return(0);
}


/*
** INFORMIX System Call Interface
****************************************************************
*/
char	*
myalloc(int n)
{
	char	*p;

	p = (char *)  mi_dalloc(n, PER_COMMAND);
	if (p == NULL)
		mi_db_error_raise(NULL, MI_EXCEPTION, "Allocation Failure!\n");
	else
		memset(p, 0, n);
	return(p);
}

char	*
mydalloc(int n)
{
	char	*p;

	p = (char *)  mi_dalloc(n, PER_SYSTEM);
	if (p == NULL)
		mi_db_error_raise(NULL, MI_EXCEPTION, "Allocation Failure!\n");
	else
		memset(p, 0, n);
	return(p);
}

void
myfree(char * p)
{
	mi_free(p);
}

int
my_file_open(char *fName, int flags, int mode)
{
	int	fd;
	fd = (int) mi_file_open(fName, flags, mode);
	/*
	DPRINTF(TRC_CLASS, TRC_THRESH, ("Opened %s w/ fd %d\n", fName, fd));
	*/
	return(fd);
}

int
my_file_close(int fd)
{
	mi_file_close(fd);
	return(1);
}

int
my_file_unlink(char *fName)
{
	/* Problem Here - INFORMIX changes unlink call syntax
	 * return((int) mi_file_unlink(fd));
	 */
	return(unlink(fName));
}

long
my_file_lseek(int fd, int offset, int location)
{
	return ((long) mi_file_seek(fd, offset, location));
}

int
my_file_write(int fd, char *ptr, int offset)
{
	int	nb;
	nb = (int) mi_file_write(fd, (void *) ptr, offset);
	return(nb);
}

int
my_file_read(int fd, char *ptr, int size)
{
	int	nb;
	nb = (int) mi_file_read(fd, ptr, size);
	return(nb);
}


/****************************************************************
** ADMS Error Message Fcts
*/
int
sys_os_err(char *msg, char *file, int line)
{
	char	buf[512];

	if (errno < sys_nerr)
		sprintf(buf, "OS Error: %s\n\t[%s in %s line %d]\n",
			sys_errlist[errno], msg, file, line);
	else
		sprintf(buf, "OS Error: No. %dn\t[%s in %s line %d]\n",
			errno, msg, file, line);

	DPRINTF(TRC_CLASS, TRC_THRESH, (buf));
	return (1);
}


int
sys_os_abort(char *msg, char *file, int line)
{
	char	buf[512];

	if (errno < sys_nerr)
		sprintf(buf, "OS Error: %s\n\t[%s in %s line %d]\n",
			sys_errlist[errno], msg, file, line);
	else
		sprintf(buf, "OS Error: No. %dn\t[%s in %s line %d]\n",
			errno, msg, file, line);

	/* End Stmt Processing */
	mi_db_error_raise(NULL, MI_EXCEPTION, buf);
	return(1);
}


int
sys_msg(FILE *fp, int flag, char *msg)
{
	/* Print msg to msgout (if messages are enabled) & return */
	if (flag)
		DPRINTF(TRC_CLASS, TRC_THRESH, ("\t%s", msg));
	return(1);
}

int
sys_err(char *msg)
{
	/* Print msg to stderr, flush it & return */
	DPRINTF(TRC_CLASS, TRC_THRESH, ("\t%s", msg));
	return(1);
}

/* VARARGS
|| Print out an error message w/ a variable no. of str args
|| Note that the first argument *should* contain formats for following ones
*/
int
sys_verr(char *format, char *str1, char *str2, char *str3, char *str4)
{
	char	lformat[1024];

	/* Print (extended) msg to stderr, flush it  & return */
	sprintf(lformat, "System Error: <%s>", format);
	DPRINTF(TRC_CLASS, TRC_THRESH, (lformat, str1, str2));
	return(1);
}

int
sys_abort(char *msg, char *filename, int lineno)
{
	char	buf[512];

	/* Print msg to stderr, flush em & abort */
	sprintf(buf, "System Fatal Error[%s line %d]: \n\t<%s>\n",
		filename, lineno, msg);

	/* End Stmt Processing */
	mi_db_error_raise(NULL, MI_EXCEPTION, buf);
	return(1);
}

/* VARARGS
|| Print out an error message w/ a variable no. of str args and abort
|| Note that the first argument *should* contain formats for following ones
*/
int
sys_vabort(char *format, char *filename, int lineno, char *str1, char *str2, char *str3)
{
	char	buf[1024], lformat[512];

	/* Print msg to stderr, flush em & abort */
	sprintf(lformat, "System Fatal Error[%s line %d]:\n\t<%s>\n",
		filename, lineno, format);
	sprintf(buf, lformat, str1, str2, str3);

	/* End Stmt Processing */
	mi_db_error_raise(NULL, MI_EXCEPTION, buf);
	return(1);
}

#ifdef __cplusplus

}

#endif
