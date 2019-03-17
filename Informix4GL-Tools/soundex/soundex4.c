/***
*
*   soundex()
*   adopted for 4gl
*
**/
#include "stdio.h"
#include "ctype.h"
#define MAX_DIGITS  4   /** number of digits in code sequence **/

static char omit_letter[]   ={"AEHIOUWY"};
static char *code_group[] = 
{
    "BFPV", "CGJKQSXZ", "DT", "L", "MN", "R", NULL 
};
/*
If one wants to test this stand alone than remove the comments

#define popquote(a,b) strcpy(a,str)
#define pushquote(a) strcpy(rstr,a)
char str[100];
char rstr[100];
main()
{
    while(gets(str))
    {
        if(strcmp (str,"end") == 0) break;
        soundex(1);
        *str = 0;
        printf("code = %s for name %s\n",rstr,str);
    }
}
*/
soundex(args)
int args;
{
    char name_for_soundex[100];
    char soundex[MAX_DIGITS];
    char *p;
    int k,i,j;

    popquote(name_for_soundex,sizeof(name_for_soundex));

    /**
       first character not translated. But shouldn't we make sure
       it is an alpha? In case a funny user enters "   Smith";
    **/
    for(i = j = 0; !isalpha(name_for_soundex[i]);i++)
        ;

    soundex[j++] = toupper(name_for_soundex[i]);

    for (i++;j < MAX_DIGITS && name_for_soundex[i];i++)
    {
        /**
           Only alpha's are allowed why this should return an error
           if the letter isn't an alpha I don't know.
           it would prohibit names like D'artagne. Who was 
           one of the three musketeers
        **/
        if (isalpha(name_for_soundex[i]))
        {
            name_for_soundex[i] = toupper(name_for_soundex[i]);
            if (strchr(omit_letter,name_for_soundex[i]) == NULL)
            {
                for(k = 0; code_group[k];k++)
                {
                    if(strchr(code_group[k],name_for_soundex[i]))
                        soundex[j++] = (k + 1) + 48; 
                }
            }
        }
    }

    /** fill string if neccesary **/
    while (j < MAX_DIGITS)
    {
        soundex[j++] = '0';
    }
    soundex[j] = '\0';        
    pushquote(soundex);
    return(args);
}
