{   soundex.4gl   Calculate Soundex Code   }


{
   Summary:  Calculate the 4-character Soundex code for a supplied string

   Environment:  SunOS 4.1, Informix-4GL

   Submitted by:  Walt Hultgren <walt@rmy.emory.edu>


   This function will return the 4-character Soundex code for the string
   supplied by the calling routine.  The "char(100)" definition of "str"
   should be tailored to fit your needs.

}


function soundex ( str )


    define  str       char(100),  { supplied string }
            str_leng  smallint,   { length of string }
            i_str     smallint,   { pointer to string characters }

            s_code    char(4),    { soundex code }
            i_code    smallint,   { pointer to characters of soundex code }

            char3    char(3),
            char1    char(1),
            p_char1  char(1)


    {
       Initilize soundex code and check length of supplied string
    }

    let s_code = "0000"

    if ( str is NULL ) then  let str_leng = 0
    else                     let str_leng = length ( str )
    end if


    {
       Calculate soundex code if string is non-NULL
    }

    if ( str_leng > 0 )
    then

        {
           Step through letters in string
        }

        let i_code = 0

        for i_str = 1 to str_leng

            let char1 = upshift ( str [ i_str, i_str ] )

            if ( char1 < "A" or char1 > "Z" )
            then
                continue for
            end if


            {
               If first letter, start soundex code with it
            }

            if ( i_code = 0 )
            then
                let s_code[1,1] = char1
                let i_code      = 1
                let p_char1     = "0"

                continue for
            end if


            {
               Get group code for this letter
            }

            let char3 = "*", char1, "*"

            case
                when ( "BFPV"    matches char3 )  let char1 = "1"  exit case
                when ( "CGJKSXZ" matches char3 )  let char1 = "2"  exit case
                when ( "DT"      matches char3 )  let char1 = "3"  exit case
                when ( "L"       matches char3 )  let char1 = "4"  exit case
                when ( "MN"      matches char3 )  let char1 = "5"  exit case
                when ( "R"       matches char3 )  let char1 = "6"  exit case
                otherwise                         let char1 = "0"  exit case
            end case


            {
               If group code is non-zero and not the same as the previous code,
               append it to soundex code.  Stop after 4 soundex characters.
            }

            if ( char1 <> p_char1 )
            then

                if ( char1 <> "0" )
                then

                    let i_code = i_code + 1
                    let s_code[i_code,i_code] = char1

                    if ( i_code = 4 )
                    then
                        exit for
                    end if

                end if

                let p_char1 = char1

            end if

        end for

    end if


    {
       Return soundex code to calling routine
    }

    return s_code


end function
