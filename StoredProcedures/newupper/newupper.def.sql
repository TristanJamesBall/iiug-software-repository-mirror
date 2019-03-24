{

Curtis Crowson
crowson.curtis@bapco.bls.com

use and enjoy. idea taken from Programming Pearls. A very good book.


This is a better upper routine. 

It uses a hard coded binary search of the letters a - z to figure out which letter you have. :-p (yuck, arrays would be nice.) This uses 6 compares vs the average 11 (13 if the letter frequencies are evenly distributed, which they are obviously not) compares of the algorithm that uses 26 ordered if statements. (The words in USA English contain more letters from the first half of the alphabet.) 

if you don't like doing a hard coded binary search you can rearrange your compares in the standard upper
to match the letter frequency in your language. You need to do a letter count of the data you upper and then rearrange the 
compares from most frequent to least frequent. In all cases this will be faster than the a - z ordering. In some cases (specialized reduced alphabets) the reordering will even be faster than the binary search algorithm.
The binary search algorithm is faster in general. 

If you need to make this work with extended alphabets just add code where appropriate ;-). Hint order the letters by a<b<c< ... <z.. Then pick the middle key (or one less or one more if there is no middle.) and continue until you have a full tree.

}

drop procedure upper;
CREATE PROCEDURE "informix".upper(str VARCHAR(255))
        RETURNING VARCHAR(255);

DEFINE i INTEGER;
DEFINE length_str INTEGER;
DEFINE retstr VARCHAR(255);

   IF str IS NULL THEN
      RETURN NULL;
   ELSE
      SELECT length(str) INTO length_str FROM systables WHERE tabid=1;
      LET retstr = '';
      FOR i = 1 TO length_str
         if  str[1,1] < 'a' or  str[1,1] > 'z'  then 
            let retstr = retstr || str[1,1];
         elif  str[1,1] < 'n'  then
            if  str[1,1] < 'h'  then
               if  str[1,1] < 'e'  then
                  if  str[1,1] < 'c'  then
                     if  str[1,1] = 'a'  then
                        let retstr = retstr || "A";
                     else
                        let retstr = retstr || "B";
                     end if;
                  elif  str[1,1] = 'c'  then
                     let retstr = retstr || "C";
                  else 
                     let retstr = retstr || "D";
                  end if;
              
               elif  str[1,1] < 'g'  then
                  if  str[1,1] = 'e'  then
                     let retstr = retstr || "E";
                  else
                     let retstr = retstr || "F";
                  end if;
               else 
                  let retstr = retstr || "G";
               end if;
            elif  str[1,1] < 'k'  then
               if  str[1,1] < 'j'  then
                  if  str[1,1] = 'h'  then
                     let retstr = retstr || "H";
                  else 
                     let retstr = retstr || "I";
                  end if;
               else 
                  let retstr = retstr || "J";
               end if;
            elif  str[1,1] < 'm'  then
               if  str[1,1] = 'k'  then
                  let retstr = retstr || "K";
               else 
                  let retstr = retstr || "L";
               end if;
            else 
               let retstr = retstr || "M";
            end if;
         elif  str[1,1] < 'u'  then
            if str[1,1] < 'r'  then
               if str[1,1] < 'p' then
                  if str[1,1] = 'n' then
                     let retstr = retstr || "N";
                  else
                     let retstr = retstr || "O";
                  end if;
               elif str[1,1] = 'p' then 
                  let retstr = retstr || "P";
               else 
                  let retstr = retstr || "Q";
               end if;
            elif str[1,1] < 't' then
               if str[1,1] = 'r' then
                  let retstr = retstr || "R";
               else
                  let retstr = retstr || "S";
               end if;
            else
               let retstr = retstr || "T";
            end if; 
         elif  str[1,1] < 'x'  then
            if str[1,1] < 'w' then
               if str[1,1] = 'u' then
                  let retstr = retstr || "U";
               else
                  let retstr = retstr || "V";
               end if;
            else 
               let retstr = retstr || "W";
            end if;
         elif str[1,1] < 'z' then
            if str[1,1] = 'x' then
               let retstr = retstr || "X";
            else
               let retstr = retstr || "Y";
            end if;
         else
            let retstr = retstr || "Z";
         end if;
--      end-- if;

      LET str = str[2,255];

   END FOR;

--      LET retstr = retstr[2,255];

      RETURN retstr;

   END IF;

END PROCEDURE;


 
