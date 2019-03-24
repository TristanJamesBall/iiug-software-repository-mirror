/*
**  File:  Split.c
**
** About:
**
**   This file implements a pair of useful UDRs. Both of them take a 
** string and split it into its components, using the characters in 
** the second string as the delimiters.
**
**   The first function returns a COLLECTION.
**
**   The second is an iterator function.
**
**   Both of these are used in different places in the book.
**  
**  
*/
#include "Split.h"

#define MI_TRY(X, Y) if ((X) == NULL ){\
sprintf(pchErrBuf,"Error: SplitString %s",Y);\
mi_db_error_raise ((MI_CONNECTION *)NULL, MI_EXCEPTION, pchErrBuf);}

MI_COLLECTION *
StringSplit ( 
mi_lvarchar	*	plvArg,
mi_lvarchar *	plvSplitDelim,
MI_FPARAM * Gen_Fparam  /* Standard info - see DBDK docs. */
)
{
    MI_CONNECTION * Gen_Con;           /* The connection handle.        */
    MI_TYPEID *     Gen_TypeId;        /* The collection's type ID.     */
    MI_COLLECTION * Gen_RetVal;        /* The return value wrapper.     */
    MI_COLL_DESC *  Gen_OutCollDesc;   /* The collection descriptor.    */
    mi_integer      Gen_Result;        /* The return value of insert    */
	mi_char			pchErrBuf[128];
	mi_char	     *	pchSplitDelim;
	
	mi_integer		i;
	mi_lvarchar	*	pvlLVToInput;
	mi_char		*	pchInputStr;
	mi_char	    *	pchPrev;
	mi_char	    *	pchCurr;

	MI_TRY ( Gen_Con = mi_open( NULL, NULL, NULL ), "mi_open failed!");

	/* Get the TypeId for the new COLLECTION */
    MI_TRY ( Gen_TypeId = mi_typestring_to_id( Gen_Con,\
                                            "list(lvarchar not null)"\
                                          ),
          "mi_typestring_to_id failed"
        );

	/* Create a COLLECTION to insert the return results into */
	MI_TRY ( Gen_RetVal = mi_collection_create( Gen_Con, Gen_TypeId ) ,
          "mi_collection_create failed" );

    /* Open the collection for use and get a handle to it. */
    MI_TRY ( Gen_OutCollDesc = mi_collection_open( Gen_Con, Gen_RetVal ) ,
          "mi_collection_open failed" )
	/*
	**  Now, Loop through the Input String, clipping it as I go. I break it
    ** into a COLLECTION of individual words that I then insert into the
    ** COLLECTION as I go.
    **/
	pchSplitDelim = mi_lvarchar_to_string ( plvSplitDelim );
	pchInputStr = mi_lvarchar_to_string ( plvArg );

	/*
	** Step over any prefixed delimeters
    */
	while( strspn( pchInputStr, pchSplitDelim) > 0)
		pchInputStr++;
	pchPrev = pchCurr = pchInputStr;

	i=0;
	while (i!=1)
	{
		if ((strspn(pchCurr,pchSplitDelim)!=0)||(*pchCurr == '\0'))
		{
			if (strspn(pchCurr,pchSplitDelim)!=0)
				*pchCurr = '\0';
			else
				i = 1;

			pvlLVToInput = mi_string_to_lvarchar (pchPrev);
	        MI_TRY ( (Gen_Result = mi_collection_insert(Gen_Con,\
            									     Gen_OutCollDesc,\
												  	 pvlLVToInput,\
													 MI_CURSOR_LAST,\
                                                     0) == MI_OK ),
                          "mi_collection_insert failed"
				);
			pchPrev = pchCurr + 1;
		}
		pchCurr++;
	}

	/* Close the open COLLECTION */
    mi_collection_close( Gen_Con, Gen_OutCollDesc );

	mi_close ( Gen_Con );
	return (MI_COLLECTION *)Gen_RetVal;
}

/*
**  This is the ITERATOR version
*/
mi_lvarchar *
ITerSplitString (
	mi_lvarchar *   plvArg,
	mi_lvarchar *   plvSplitDelim,
	MI_FPARAM   *   Gen_Fparam      /* Standard info - see DBDK docs. */
)
{

	Iter_Split_FParam * pIterFPAram;
	mi_char			  * pchWhere;
	mi_lvarchar       * plvRetVal;
    mi_char         pchErrBuf[128];

    switch(mi_fp_request(Gen_Fparam))
    {
        case SET_INIT:

			mi_switch_mem_duration( PER_COMMAND );

			MI_TRY(pIterFPAram=
                    (Iter_Split_FParam *)mi_alloc(sizeof(Iter_Split_FParam)),
                "alloc of Iter failed");

			pIterFPAram->pchInterChar=mi_lvarchar_to_string(plvArg);
			pIterFPAram->pchDelim=mi_lvarchar_to_string(plvSplitDelim);

			mi_switch_mem_duration( PER_FUNCTION );

			pIterFPAram->pchWhere=pIterFPAram->pchInterChar;

			mi_fp_setfuncstate(Gen_Fparam,pIterFPAram);
		
		 break;

		case SET_RETONE:

         	pIterFPAram = ( Iter_Split_FParam *)mi_fp_funcstate(Gen_Fparam);

			/*
			** Step over any delim characters
			*/
		    while((strspn(pIterFPAram->pchWhere, pIterFPAram->pchDelim) > 0) &&
				  (*(pIterFPAram->pchWhere) != '\0') )
        		pIterFPAram->pchWhere++;

		 	pchWhere = pIterFPAram->pchWhere;

		 	if (*pchWhere == '\0')
		 	{
            	mi_fp_setisdone(Gen_Fparam,MI_TRUE);
				return mi_string_to_lvarchar("Ignore");
		 	}
			else
			{
				
		       while((strspn(pIterFPAram->pchWhere,pIterFPAram->pchDelim)==0)&&
				     (*(pIterFPAram->pchWhere) != '\0'))
        		pIterFPAram->pchWhere++;
	
		 		if ( *pIterFPAram->pchWhere == '\0' )
		 		{
		 			plvRetVal = mi_string_to_lvarchar(pchWhere);
  	     		}
		 		else
		 		{
		 			*pIterFPAram->pchWhere = '\0';
		 			plvRetVal = mi_string_to_lvarchar(pchWhere);
					pIterFPAram->pchWhere++;
		 		}
	
		 		return plvRetVal;
			}

		 break;

		case SET_END:

            pIterFPAram = ( Iter_Split_FParam *)mi_fp_funcstate(Gen_Fparam);
		
			mi_free(  pIterFPAram->pchInterChar );
			mi_free(  pIterFPAram->pchDelim );
			mi_free(  pIterFPAram );

		 break;
	}
    return (mi_lvarchar *)NULL;
}
/*
**   Function: _lv_substring
**
**   About:
**
**     Grabs the range of characters in the string Arg1 between Arg2 and Arg3.
**
**   Note: This function is replaced by the SUBSTRING() function in 9.2
**
**
**
*/
mi_lvarchar *
_lv_substring (
mi_lvarchar *   plvArg1,
mi_integer      nStart,
mi_integer      nEnd,
MI_FPARAM   *   Gen_Fparam
)
{
    mi_char     pchErrBuf[128];
    mi_integer  nLength, i;
    mi_char     * pchRetBuf,
                * pchPtr,
                * pchInp;                              
    mi_lvarchar * plvRetVal;

    MI_TRY((nStart > 0),
                "SubString(String, Start, End) Start must be > 0");

    MI_TRY(((nEnd - nStart) > 0),
                "SubString(String, Start, End) Start before End");

    MI_TRY((nEnd <= mi_get_varlen(plvArg1)),
                "SubString(String, Start, End) End > Length(String)");

    pchInp = mi_lvarchar_to_string(plvArg1);

    MI_TRY ((pchPtr = (pchRetBuf = ( mi_char *)mi_alloc((nEnd - nStart + 1 )))),
            "SubString(String, Start, End) mi_alloc() failed");

    for(i=(nStart-1);i<nEnd;i++)
    {
        *pchRetBuf=(mi_char)pchInp[i];
        pchRetBuf++;
    }
    *pchRetBuf='\0';

    MI_TRY((plvRetVal = mi_string_to_lvarchar(pchPtr)),
           "SubString(String, Start, End) mi_string_to_lvarchar() failed");

    return ( plvRetVal );
}

mi_integer
SS_Version
()
{
	return 1;
}

