# Dynamic Function Calling Interface ( DFCI ) Testing Program

MAIN
  DEFINE 
    IdCache    INTEGER,
    FirstName  VARCHAR(30),
    SecondName VARCHAR(30)

  # the cache is optional and speeds up the application

  # cache initialized here ----------------------------

  LET IdCache = NewCache( ARG_VAL(0) )

  CALL AddCacheFunc( "testthisfunc", IdCache )
  CALL SetDefaultCache( IdCache )
  CALL LoadCache( IdCache )

  LET IdCache = GetFuncId("MyHandler")

  # end of cache initialization -----------------------

  CALL ExecFuncId( '130697', 'Friday', 13, IdCache )
    RETURNING FirstName, SecondName

END MAIN

# this is the dynamic function which is called
# via it's address in MAIN

FUNCTION MyHandler( DateVar, CharVar, IntVar)
  DEFINE
    DateVar    DATE,
    CharVar   VARCHAR(20),
    IntVar    INTEGER

  DISPLAY "Testing Testing Testing..."

  DISPLAY "DateVar is: ", DateVar
  DISPLAY "CharVar is: ", CharVar
  DISPLAY "IntVar is: ", IntVar

  DISPLAY "Testing Testing Testing..."

  RETURN 'Emil','Sarkissian'
END FUNCTION

