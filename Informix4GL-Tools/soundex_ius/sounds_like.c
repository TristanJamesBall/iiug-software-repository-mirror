char *M_SoundsLike(char *HashStr, char *Data, int NoBytes)
/*

*************************************************************************

  * M_SoundsLike()                           Author  :  Andrew
Foster     *
  *                                          Version :
1.0               *
  * "Computes a value representing sounds"   Date    :
19-09-96          *

*************************************************************************

    DESCRIPTION
     Computes a hash value which represents the sounds contained in the
data
     supplied.  This value can then be used to compare the sound of
     different words, names etc. even when they are slightly
mis-spelled.

    PARAMETERS
     HashStr - A pointer to the location where the hash value is to
            be stored.
     Data - The data to be analysed, and a hash value be generated
     NoBytes - The number of bytes to process

    RETURNS
     A null terminated string containing the code representing the
sound.

    OTHER NOTES
     This was apparently adapted originally from an algorithim obtained
     from the book Knuth, D.E. (1973) The art of computer programming,
     Addison-Wesley Publishing Company, Volume 3: Sorting and searching,
P.392.

     However, I obtained it from the internet, so this may or may not be
true!

*/
{
   static int   Weight[] =
      {  0,1,2,3,0,1,2,0,0,2,2,4,5,5,0,1,2,6,2,3,0,1,0,2,0,2 };
      /* a,b,c,d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,t,u,v,w,x,y,z */
   register char  Character;
   register int  Last=0;
   register int  Count=0;
   char   *HashPtr;

   /* Set up default key, complete with trailing '0's */
   strcpy(HashStr,"Z0000");

   // Initialise the hash pointer
   HashPtr = HashStr;

   /* Advance to the first letter.  If none present, return default key
*/
   for(Count = 0; (Count < NoBytes) && !isalpha(*Data); Count++)
   {
      // Advance the data pointer
      Data++;
   }

   if (Count < NoBytes)
   {
      // Pull out the first letter, uppercase it, and set up for main
loop
      *HashPtr = toupper(*Data);
      Last = Weight[*HashPtr - 'A'];
      HashPtr++;
      Data++;
      Count++;

      for (;Count < NoBytes; Data++,Count++)
      {
  if (isalpha(*Data))
  {
            Character = tolower(*Data);

      // Fold together adjacent letters sharing the same code
       if (Last != Weight[Character - 'a'])
       {
        Last = Weight[Character - 'a'];

        // Ignore weight==0 letters except as separators
        if (Last != 0)
        {
           *HashPtr = Weight[Character - 'a'] + '0';
           HashPtr++;
        }
     }
  }
      }
   }

   // Insert the null character
   *HashPtr = 0x0;

   return(HashStr);
}
