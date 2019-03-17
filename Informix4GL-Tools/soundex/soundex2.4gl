From: infmx!jupiter!dsimon@uunet.UU.NET (Don Simon)
Date: Mon, 21 Dec 92 12:23:55 CST
Subject: Re: Fuzzy Text search routine for 4GL ??

Here is the requested code.  

don simon

                   TechInfo # 3653

Short Description:
Soundex Sample Code

Long Description: 
From: cortesi@godzilla (David Cortesi)

{ ====================================================================
    Someone (sorry, forget who) asked about the Soundex algorithm.
    Here it is, from Knuth's Art of Computer Programming, Vol 3,
    Searching and Sorting (p 391-2).  quote:
 
    The following `soundex' method, which was originally developed
    by Margaret K. Odell and Robert C. Russell [cf. US Patents 1261167
    (1918), 1435663 (1922)], has often been used for encoding surnames:
 
    1. Retain the first letter of the name, and drop all occurrences
    of a,e, h, i, o, u, w, y in other positions.
 
    2. Assign the following numbers to the remaining letters after
    the first:
     
    b,f,p,v --> 1
    c,g,j,k,q,s,x,z --> 2
    d,t --> 3
    l --> 4
    m, n --> 5
    r --> 6
 
    3. If two or more letters with the same code were adjacent IN THE
    ORIGINAL NAME (before step 1) [emphasis added - dec], omit all but
    the first.
 
    4. Convert to the form letter, digit, digit, digit by adding trailing
    zeros or by dropping rightmost digits.
 
    end quote.
 
    Knuth goes on to note that Soundex brings some nonsimilar names
    together, e.g. Knuth and Kant, and separates some similar ones
    e.g. Rogers, Rodgers.  "But by and large the Soundex code greatly
    increases the chance of finding a name in one of its disguises."

    In implementing the above spec I realized it is ambiguous on the
    question of how to handle names that start with a doubled letter
    such as Lloyd. However from the examples Knuth gives you can deduce
    that they are to be compressed out (Lloyd --> L400, not L430).
    There seems to be an assumption of dealing with only alphabetics.
    Presumably nonalphas should be discarded.  There is no indication
    of how to handle mixed letter case. The following function forces
    its input to all upper case immediately.  A mixed-case function
    is more complicated.
 
    The following 4GL function implements Soundex. The sequence
    of operations is not quite the same as Knuth gives.  In order to
    make it easier to detect digits that *were* adjacent before vowels
    are removed, it defers removal of the vowels until the final step.
 
    The function takes a string of up to 64 characters. It returns a
    string of exactly 4 characters, the Soundex code of the input.

============================================================================ } 

MAIN
DEFINE tst,ans CHAR(64)
WHILE TRUE
  PROMPT "test string: " FOR ans
  LET tst = soundex(ans)
  DISPLAY "<" , tst CLIPPED , ">"
END WHILE
END MAIN

FUNCTION soundex( inp )
DEFINE
    inp CHAR(64),
    wrk CHAR(65),
    len, j, k SMALLINT
 
    LET len = LENGTH(inp)
    IF len == 0 THEN -- all blank or null
        RETURN " 000"
    END IF

    LET inp = UPSHIFT(inp)

    IF inp[2] == inp[1] THEN -- it's Lloyd! Hiya, Lloyd!
    LET inp = inp[2,len]
    LET len = len - 1
    END IF

    LET wrk = inp[1,1] -- initial letter, blank padded to 64 chars
    FOR j = 2 TO len
        CASE
        WHEN inp[j] MATCHES "[BFPV]"
            LET wrk[j] = "1"
        WHEN inp[j] MATCHES "[CGJKQSXZ]"
            LET wrk[j] = "2"
        WHEN inp[j] MATCHES "[DT]"
            LET wrk[j] = "3"
        WHEN inp[j] == "L"
            LET wrk[j] = "4"
        WHEN inp[j] MATCHES "[MN]"
            LET wrk[j] = "5"
        WHEN inp[j] == "R"
            LET wrk[j] = "6"
        OTHERWISE
            LET wrk[j] = "0"
        END CASE
    END FOR
    
    LET j = 2 -- wrk[j] is next char to inspect
    LET k = 1 -- wrk[k] is last char to keep
    LET wrk[len + 1,len + 1] = "9" -- sentinel to stop scan
    WHILE wrk[j] <> "9" -- scan off 0s and duplicate non-0s
        IF wrk[j] == "0" THEN
            LET j = j + 1
        ELSE
            LET k = k + 1
            LET wrk[k] = wrk[j]

            WHILE wrk[k] == wrk[j]
                LET j = j + 1
            END WHILE
        END IF
    END WHILE
 
    IF k < 4 THEN
        LET wrk[k+1,k+3] = "000"
    END IF
    
    RETURN wrk[1,4]
END FUNCTION
