--
--   File:   Examples\Split\install\Test.sql
--
--  About:
--
--      This script tests the Split() functions, doing more than the
--   rudimentary sanity testing contained in the register.sql. The tests
--   are both positive and negative tests. And the point of them is
--   to provide pretty good "code coverage" without to much effort.
--
--      Also, there is a great big mess-o-data here. Scaleability. What!
--

--
CREATE TABLE Test_Stuff (
        Id      SERIAL    PRIMARY KEY,
        Val     LVARCHAR  NOT NULL
);
--
GRANT ALL ON Test_Stuff TO PUBLIC;
--
INSERT INTO Test_Stuff
( Val )
SELECT S1.String || C1.Delim || S2.String AS Val
  FROM TABLE(SET{'The','limerick','packs','jokes','anatomical'}::SET( LVARCHAR NOT NULL)) S1 (String), 
              TABLE(SET{'into','space','that','is','quite','economical'}::SET( LVARCHAR NOT NULL)) S2 (String ),
              TABLE(SET{' ',' , ',' . .'}::SET( LVARCHAR NOT NULL)) C1 (Delim);
--
SELECT S1.String || C1.Delim || S2.String AS Val
  FROM TABLE(SET{'The','limerick','packs','jokes','anatomical'}::SET( LVARCHAR NOT NULL)) S1 (String), 
              TABLE(SET{'into','space','that','is','quite','economical'}::SET( LVARCHAR NOT NULL)) S2 (String ),
              TABLE(SET{' ',' , ',' . .'}::SET( LVARCHAR NOT NULL)) C1 (Delim)
INTO TEMP Test_Temp;
--
INSERT INTO Test_Stuff
( Val )
SELECT T.Val || ',' || S1.String || C1.Delim || S2.String
  FROM TABLE(SET{'the good','ones I have','seen'}::SET( LVARCHAR NOT NULL)) S1 (String), 
              TABLE(SET{'so seldom','are clean'}::SET( LVARCHAR NOT NULL)) S2 (String ),
              TABLE(SET{' ',' , ',' . .'}::SET( LVARCHAR NOT NULL)) C1 (Delim),
              Test_Temp T;
--
DELETE FROM Test_Temp WHERE 1 = 1;
--
INSERT INTO Test_Temp
SELECT Val FROM Test_Stuff;
--
INSERT INTO Test_Stuff
( Val )
SELECT T.Val || C1.Delim || S1.String
  FROM TABLE(SET{'and the','clean ones','so seldom','are comical'}::SET( LVARCHAR NOT NULL)) S1 (String),
              TABLE(SET{' ',' , ',' . .'}::SET( LVARCHAR NOT NULL)) C1 (Delim),
              Test_Temp T;
--
DELETE FROM Test_Temp WHERE 1 = 1;
--
INSERT INTO Test_Temp
SELECT Val FROM Test_Stuff;
--
UPDATE Test_Temp
        SET Val = Val || ' ' || Val || ' , ' || Val;
--
--
INSERT INTO Test_Stuff ( Val ) SELECT Val FROM Test_Temp;
--
DROP TABLE Test_Temp;
--
--   There will be ~ 40,000 rows in the table. The following query summarizes the data
--  profile:
--
SELECT MAX(LENGTH(Val)),
               MIN(LENGTH(Val)),
               AVG(LENGTH(Val))::INTEGER,
               SQRT(VARIANCE(LENGTH(Val)))::INTEGER,
               COUNT(*)
   FROM Test_Stuff;
--
--  These are the magic queries.
-- 
--  Big query - shake out the memory leaks.
--
 SELECT Split ( T.Val, ','::LVARCHAR ), Val
    FROM Test_Stuff T
 WHERE 'are comical' IN Split ( T.Val, ','::LVARCHAR );
--
CREATE FUNCTION Test_ISplit ( Arg1 INTEGER, Arg2 LVARCHAR )
RETURNS INTEGER;

  DEFINE lvIntVal   LVARCHAR;
  DEFINE lvIntIntVal LVARCHAR;
  DEFINE nCnt          INTEGER;
  DEFINE nRetVal     INTEGER;

  LET nRetVal = 0;

  FOREACH SELECT T.Val INTO lvIntVal FROM Test_Stuff T  WHERE Id < 100
     LET nCnt = 0;
     FOREACH EXECUTE FUNCTION ISplit ( lvIntVal, ' '::LVARCHAR ) INTO lvIntIntVal 

          IF ( lvIntIntVal LIKE '%' || Arg2 || '%' ) THEN
             LET nRetVal = nRetVal + 1;
          END IF;

     END FOREACH;
  END FOREACH;
  RETURN nRetVal;
END FUNCTION;
--
EXECUTE FUNCTION Test_ISplit ( 2, 'the');
--
DROP FUNCTION Test_ISplit  ( INTEGER, LVARCHAR );
DROP TABLE Test_Temp;
DROP TABLE Test_Stuff;
