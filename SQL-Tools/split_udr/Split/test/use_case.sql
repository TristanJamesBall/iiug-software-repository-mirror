--
CREATE TABLE Raw_Phone_Data (
    Name            VARCHAR(64)     NOT NULL,
    EMail           VARCHAR(12)     NOT NULL,
    Location        CHAR(4)         NOT NULL,
    Sub_Location    INTEGER         NOT NULL,
    Department      VARCHAR(5)      NOT NULL,
    Phone_Num       VARCHAR(64)     NOT NULL
);
--
LOAD FROM 'Who.dat' DELIMITER ' ' INSERT INTO Raw_Phone_Data;
--
CREATE TABLE Employees (
    Id              Serial          NOT NULL    PRIMARY KEY,
    Family_Name     VARCHAR(40)     NOT NULL,
    First_Name      VARCHAR(24)     NOT NULL,
    Original_Name   VARCHAR(64)     NOT NULL,
    EMail           VARCHAR(12)     NOT NULL,
    Department      VARCHAR(5)      NOT NULL
);
--
--  But! Crap. All of the Name fields look like 'John Fitzgerald Kennedy'.
-- Time to crank out Perl.
--
--  Oh! Double crap! Perl isn't installed here. Well, can I get by writing
-- a 'Split' routine in 'C', adding it to the server, and using it 
--
CREATE FUNCTION GetFirstName ( Arg1 LVARCHAR )
RETURNING lvarchar;
    DEFINE  lIntVals LIST(lvarchar NOT NULL);
    DEFINE  lvRetVal lvarchar;
 
    LET lIntVals = Split(Arg1, ' ' );
 
    FOREACH cursor1 FOR SELECT * INTO lvRetVal FROM TABLE(lIntVals)
        EXIT FOREACH;
    END FOREACH;
 
    RETURN lvRetVal;
 
END FUNCTION;
--
CREATE FUNCTION GetLastName ( Arg1 LVARCHAR )
RETURNING lvarchar;
    DEFINE  lIntVals LIST(lvarchar NOT NULL);
    DEFINE  lvRetVal lvarchar;
    DEFINE  lvEachWord lvarchar;
    DEFINE  nWords   INTEGER;
 
    LET lIntVals = Split(Arg1, ' ' );
    LET lvRetVal = '';
    LET nWords = 0;
 
    FOREACH cursor1 FOR SELECT * INTO lvEachWord FROM TABLE(lIntVals)
        IF ( nWords = 0 ) THEN
            LET nWords = 1;
        ELSE
            LET lvRetVal = lvEachWord;
        END IF;
    END FOREACH;
 
    RETURN lvRetVal;
 
END FUNCTION;
--
--   Cool!
--
INSERT INTO Employees
( First_Name, Family_Name, Original_Name, EMail, Department )
SELECT GetFirstName(R.Name) AS First_Name,
       GetLastName(R.Name) AS Family_Name,
       R.Name AS Original_Name,
       R.EMail AS EMail,
       R.Department AS Department
  FROM Raw_Phone_Data R
 GROUP BY 1,2,3,4,5;
--
-- 
--
