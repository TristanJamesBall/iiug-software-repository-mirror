CREATE TABLE dst
(
 tz              CHAR(10),   -- timezone with not DST part, eg MST7
 st_yy           SMALLINT,   -- start year
 st_mm           SMALLINT,   -- start month
 st_dd           SMALLINT,   -- start day; DST actually begins the 1st
                             -- Sunday on or after this day
 st_hh           SMALLINT,   -- start hour, usually 1 (1:00 AM)
 en_mm           SMALLINT,   -- end month; month DST ends.
                             -- If en_mm < st_mm, then DST runs
                             -- through the end of the current year
                             -- and into en_mm of the next year
 en_dd           SMALLINT,   -- end day; DST ends 1st Sunday on/after
 en_hh           SMALLINT    -- end hour, usually 3
);
CREATE UNIQUE INDEX dst_01 ON dst(tz,st_yy);
CREATE INDEX dst_02 ON dst(st_yy);

-- comments above each block of INSERT statements show the
-- tztab entries from which they were derived

-- Mitteleuropaeische Zeit, Mitteleuropaeische Sommerzeit
-- MEZ-1MESZ
-- 0 3 25-31 3  1983-2038 0   MESZ-2
-- 0 2 24-30 9  1983-2038 0   MEZ-1
INSERT INTO dst VALUES ("MEZ-1",1983,3,25,3,9,24,2);

-- Middle European Time, Middle European Time Daylight Savings Time
-- MET-1METDST
-- 0 3 25-31 3  1983-2038 0   METDST-2
-- 0 2 24-30 9  1983-2038 0   MET-1
-- same as MEZ-1 except tz
INSERT INTO dst VALUES ("MET-1",1983,3,25,3,9,24,2);

-- Greenwich Mean Time, British Summer Time
-- GMT0BST
-- 0 3 25-31 3  1983-1984 0   BST-1
-- 0 3 23-29 3  1985-1990 0   BST-1
-- 0 3 25-31 3  1991-2038 0   BST-1
-- 0 1 25-31 10 1983-1985 0   GMT0
-- 0 1 23-29 10 1986-2038 0   GMT0
INSERT INTO dst VALUES ("GMT0",1983,3,25,3,10,25,1);
INSERT INTO dst VALUES ("GMT0",1985,3,23,3,10,25,1);
INSERT INTO dst VALUES ("GMT0",1986,3,23,3,10,23,1);
INSERT INTO dst VALUES ("GMT0",1991,3,25,3,10,23,1);

-- Pacific Standard Time, Pacific Daylight Time
-- PST8PDT
-- 0 3 24-30 4  1970-1973 0   PDT7
-- 0 3 6     1  1974      0-6 PDT7
-- 0 3 22-28 2  1975      0   PDT7
-- 0 3 24-30 4  1976-1986 0   PDT7
-- 0 3 1-7   4  1987-2038 0   PDT7
-- 0 1 25-31 10 1970-1973 0   PST8
-- 0 1 24-30 11 1974      0   PST8
-- 0 1 25-31 10 1975-2038 0   PST8
INSERT INTO dst VALUES ("PST8",1970,4,24,3,10,25,1);
INSERT INTO dst VALUES ("PST8",1974,1,6,3,11,24,1);
INSERT INTO dst VALUES ("PST8",1975,2,22,3,10,25,1);
INSERT INTO dst VALUES ("PST8",1976,4,24,3,10,25,1);
INSERT INTO dst VALUES ("PST8",1987,4,1,3,10,25,1);

-- Eastern Standard Time, Eastern Daylight Time
-- EST5EDT
-- 0 3 24-30 4  1970-1973 0   EDT4
-- 0 3 6     1  1974      0-6 EDT4
-- 0 3 22-28 2  1975      0   EDT4
-- 0 3 24-30 4  1976-1986 0   EDT4
-- 0 3 1-7   4  1987-2038 0   EDT4
-- 0 1 25-31 10 1970-1973 0   EST5
-- 0 1 24-30 11 1974      0   EST5
-- 0 1 25-31 10 1975-2038 0   EST5
-- same as PST8 except tz
INSERT INTO dst VALUES ("EST5",1970,4,24,3,10,25,1);
INSERT INTO dst VALUES ("EST5",1974,1,6,3,11,24,1);
INSERT INTO dst VALUES ("EST5",1975,2,22,3,10,25,1);
INSERT INTO dst VALUES ("EST5",1976,4,24,3,10,25,1);
INSERT INTO dst VALUES ("EST5",1987,4,1,3,10,25,1);

-- Central Standard Time, Central Daylight Time
-- CST6CDT
-- 0 3 24-30 4  1970-1973 0   CDT5
-- 0 3 6     1  1974      0-6 CDT5
-- 0 3 22-28 2  1975      0   CDT5
-- 0 3 24-30 4  1976-1986 0   CDT5
-- 0 3 1-7   4  1987-2038 0   CDT5
-- 0 1 25-31 10 1970-1973 0   CST6
-- 0 1 24-30 11 1974      0   CST6
-- 0 1 25-31 10 1975-2038 0   CST6
-- same as PST8 except tz
INSERT INTO dst VALUES ("CST6",1970,4,24,3,10,25,1);
INSERT INTO dst VALUES ("CST6",1974,1,6,3,11,24,1);
INSERT INTO dst VALUES ("CST6",1975,2,22,3,10,25,1);
INSERT INTO dst VALUES ("CST6",1976,4,24,3,10,25,1);
INSERT INTO dst VALUES ("CST6",1987,4,1,3,10,25,1);

-- Mountain Standard Time, Mountain Daylight Time
-- MST7MDT
-- 0 3 24-30 4  1970-1973 0   MDT6
-- 0 3 6     1  1974      0-6 MDT6
-- 0 3 22-28 2  1975      0   MDT6
-- 0 3 24-30 4  1976-1986 0   MDT6
-- 0 3 1-7   4  1987-2038 0   MDT6
-- 0 1 25-31 10 1970-1973 0   MST7
-- 0 1 24-30 11 1974      0   MST7
-- 0 1 25-31 10 1975-2038 0   MST7
-- same as PST8 except tz
INSERT INTO dst VALUES ("MST7",1970,4,24,3,10,25,1);
INSERT INTO dst VALUES ("MST7",1974,1,6,3,11,24,1);
INSERT INTO dst VALUES ("MST7",1975,2,22,3,10,25,1);
INSERT INTO dst VALUES ("MST7",1976,4,24,3,10,25,1);
INSERT INTO dst VALUES ("MST7",1987,4,1,3,10,25,1);

-- Atlantic Standard Time, Atlantic Daylight Time
-- AST4ADT
-- 0 3 24-30 4  1970-1973 0   ADT3
-- 0 3 6     1  1974      0-6 ADT3
-- 0 3 22-28 2  1975      0   ADT3
-- 0 3 24-30 4  1976-1986 0   ADT3
-- 0 3 1-7   4  1987-2038 0   ADT3
-- 0 1 25-31 10 1970-1973 0   AST4
-- 0 1 24-30 11 1974      0   AST4
-- 0 1 25-31 10 1975-2038 0   AST4
-- same as PST8 except tz
INSERT INTO dst VALUES ("AST4",1970,4,24,3,10,25,1);
INSERT INTO dst VALUES ("AST4",1974,1,6,3,11,24,1);
INSERT INTO dst VALUES ("AST4",1975,2,22,3,10,25,1);
INSERT INTO dst VALUES ("AST4",1976,4,24,3,10,25,1);
INSERT INTO dst VALUES ("AST4",1987,4,1,3,10,25,1);

-- Newfoundland Standard Time, Newfoundland Daylight Time
-- NST3:30NDT
-- 0 3 24-30 4  1970-1973 0   NDT2:30
-- 0 3 6     1  1974      0-6 NDT2:30
-- 0 3 22-28 2  1975      0   NDT2:30
-- 0 3 24-30 4  1976-1986 0   NDT2:30
-- 0 3 1-7   4  1987-2038 0   NDT2:30
-- 0 1 25-31 10 1970-1973 0   NST3:30
-- 0 1 24-30 11 1974      0   NST3:30
-- 0 1 25-31 10 1975-2038 0   NST3:30
-- same as PST8 except tz
INSERT INTO dst VALUES ("NST3:30",1970,4,24,3,10,25,1);
INSERT INTO dst VALUES ("NST3:30",1974,1,6,3,11,24,1);
INSERT INTO dst VALUES ("NST3:30",1975,2,22,3,10,25,1);
INSERT INTO dst VALUES ("NST3:30",1976,4,24,3,10,25,1);
INSERT INTO dst VALUES ("NST3:30",1987,4,1,3,10,25,1);

-- Eastern Standard Time, Central Daylight Time (US: Indiana)
-- EST5CDT
-- 0 3 24-30 4  1970-1973 0   CDT5
-- 0 3 6     1  1974      0-6 CDT5
-- 0 3 22-28 2  1975      0   CDT5
-- 0 3 24-30 4  1976-1986 0   CDT5
-- 0 3 1-7   4  1987-2038 0   CDT5
-- 0 1 25-31 10 1970-1973 0   EST5
-- 0 1 24-30 11 1974      0   EST5
-- 0 1 25-31 10 1975-2038 0   EST5
-- NAR, all rows match Eastern Standard Time, Eastern Daylight Time
-- and besides that, Indiana will be handled as an exception in the
-- 4gl code because they don't change their clocks since they use
-- Eastern Standard Time (5 hours added to GMT),
-- and Central Daylight Time (also 5 hours added to GMT).

-- Aleutian Standard Time, Aleutian Daylight Time
-- AST10ADT
-- 0 3 24-30 4  1970-1973 0   ADT9
-- 0 3 6     1  1974      0-6 ADT9
-- 0 3 22-28 2  1975      0   ADT9
-- 0 3 24-30 4  1976-2038 0   ADT9
-- 0 1 25-31 10 1970-1973 0   AST10
-- 0 1 24-30 11 1974      0   AST10
-- 0 1 25-31 10 1975-2038 0   AST10
-- same as PST8 except tz and no 1987 conversion
INSERT INTO dst VALUES ("AST10",1970,4,24,3,10,25,1);
INSERT INTO dst VALUES ("AST10",1974,1,6,3,11,24,1);
INSERT INTO dst VALUES ("AST10",1975,2,22,3,10,25,1);
INSERT INTO dst VALUES ("AST10",1976,4,24,3,10,25,1);

-- Yukon Standard Time, Yukon Daylight Time
-- YST9YDT
-- 0 3 24-30 4  1970-1973 0   YDT8
-- 0 3 6     1  1974      0-6 YDT8
-- 0 3 22-28 2  1975      0   YDT8
-- 0 3 24-30 4  1976-2038 0   YDT8
-- 0 1 25-31 10 1970-1973 0   YST9
-- 0 1 24-30 11 1974      0   YST9
-- 0 1 25-31 10 1975-2038 0   YST9
-- same as AST10 except tz
INSERT INTO dst VALUES ("YST9",1970,4,24,3,10,25,1);
INSERT INTO dst VALUES ("YST9",1974,1,6,3,11,24,1);
INSERT INTO dst VALUES ("YST9",1975,2,22,3,10,25,1);
INSERT INTO dst VALUES ("YST9",1976,4,24,3,10,25,1);

-- Western European Time, Western European Time Daylight Savings Time
-- WET0WETDST
-- 0 3 25-31 3  1983-1984 0   WETDST-1
-- 0 3 23-29 3  1985-2038 0   WETDST-1
-- 0 1 25-31 10 1983-1985 0   WET0
-- 0 1 23-29 10 1986-2038 0   WET0
-- same as GMT0 except tz and not 1991 change
INSERT INTO dst VALUES ("WET0",1983,3,25,3,10,25,1);
INSERT INTO dst VALUES ("WET0",1985,3,23,3,10,25,1);
INSERT INTO dst VALUES ("WET0",1986,3,23,3,10,23,1);

-- Portuguese Winter Time, Portuguese Summer Time
-- PWT0PST
-- 0 3 25-31 3  1983-2038 0   PST-1
-- 0 2 24-30 9  1983-2038 0   PWT0
-- same as MEZ-1 except tz
INSERT INTO dst VALUES ("PWT0",1983,3,25,3,9,24,2);

-- South Africa Stardard Time, South Africa Daylight Time
-- SAST-2SADT
-- 0 3 25-31 10 1985-2038 0   SADT-3
-- 0 1 1-7   3  1985-2038 0   SAST-2
INSERT INTO dst VALUES ("SAST-2",1985,10,25,3,3,1,1);

-- Australian Central Standard Time, Australian Central Daylight Time
-- CST-9:30CDT
-- 0 3 25-31 10 1971-2038 0   CDT-10:30
-- 0 1 27    2  1972      0-6 CST-9:30
-- 0 1 1-7   3  1973-2038 0   CST-9:30
INSERT INTO dst VALUES ("CST-9:30",1971,10,25,3,2,27,1);
INSERT INTO dst VALUES ("CST-9:30",1972,10,25,3,3,1,1);

-- Australian Eastern Standard Time, Australian Eastern Daylight Time
-- EST-10EDT
-- 0 3 25-31 10 1971-2038 0   EDT-11
-- 0 1 27    2  1972      0-6 EST-10
-- 0 1 1-7   3  1973-1985 0   EST-10
-- 0 1 15-21 3  1986      0   EST-10
-- 0 1 1-7   3  1987-2038 0   EST-10
INSERT INTO dst VALUES ("EST-10",1971,10,25,3,2,27,1);
INSERT INTO dst VALUES ("EST-10",1972,10,25,3,3,1,1);
INSERT INTO dst VALUES ("EST-10",1985,10,25,3,3,15,1);
INSERT INTO dst VALUES ("EST-10",1986,10,25,3,3,1,1);

-- New Zealand Stardard Time, New Zealand Daylight Time
-- NZST-12NZDT
-- 0 3 25-31 10 1985-1988 0   NZDT-13
-- 0 3 8     10 1989      0-6 NZDT-13
-- 0 3 1-7   10 1990-1999 0   NZDT-13
-- 0 1 1-7   3  1985-1989 0   NZST-12
-- 0 1 15-21 3  1990-1999 0   NZST-12
INSERT INTO dst VALUES ("NZST-12",1985,10,25,3,3,1,1);
INSERT INTO dst VALUES ("NZST-12",1989,10,8,3,3,15,1);
INSERT INTO dst VALUES ("NZST-12",1990,10,1,3,3,15,1);
-- No entry after 1999? I'm assuming it means no DST,
-- so for purposes of how I use this table create a row in which
-- DST starts and ends at the same time
INSERT INTO dst VALUES ("NZST-12",2000,10,1,3,10,1,3);

-- The timezones named above should be used in preference to those below except
-- for dates prior to 1987 for Tasmania.  US and Canada use the same rules so
-- the simpler timezone strings above will work for both countries.

-- Australian Eastern Standard Time, Australian Eastern Daylight Time (Tasmania)
-- (same as EST-10EDT for 1987 - 2038)
-- EST-10EDT#Tasmania
-- 0 3 25-31 10 1971-2038 0   EDT#Tasmania-11
-- 0 1 27    2  1972      0-6 EST-10
-- 0 1 1-7   3  1973-2038 0   EST-10
-- Without adding a dst-tz in the table, which I am hesitant to do,
-- I can't track the subtle pre-1987 tz problem with Tasmania. 
-- This is left as a exercise if you REALLY need accuate Tasmania dates
-- between 1975 and 1987, which seems to be the affect epoch

-- Pacific Standard Time, Pacific Daylight Time (Canada)
-- PST8PDT#Canada
-- 0 3 24-30 4  1970-1973 0   PDT#Canada7
-- 0 3 6     1  1974      0-6 PDT#Canada7
-- 0 3 22-28 2  1975      0   PDT#Canada7
-- 0 3 24-30 4  1976-1986 0   PDT#Canada7
-- 0 3 1-7   4  1987-2038 0   PDT#Canada7
-- 0 1 25-31 10 1970-1973 0   PST8
-- 0 1 24-30 11 1974      0   PST8
-- 0 1 25-31 10 1975-2038 0   PST8
-- NAR; all rows match Pacific Standard Time, Pacific Daylight Time

-- Mountain Standard Time, Mountain Daylight Time (Canada)
-- MST7MDT#Canada
-- 0 3 24-30 4  1970-1973 0   MDT#Canada6
-- 0 3 6     1  1974      0-6 MDT#Canada6
-- 0 3 22-28 2  1975      0   MDT#Canada6
-- 0 3 24-30 4  1976-1986 0   MDT#Canada6
-- 0 3 1-7   4  1987-2038 0   MDT#Canada6
-- 0 1 25-31 10 1970-1973 0   MST7
-- 0 1 24-30 11 1974      0   MST7
-- 0 1 25-31 10 1975-2038 0   MST7
-- NAR, all rows match Mountain Standard Time, Mountain Daylight Time

-- Central Standard Time, Central Daylight Time (Canada)
-- CST6CDT#Canada
-- 0 3 24-30 4  1970-1973 0   CDT#Canada5
-- 0 3 6     1  1974      0-6 CDT#Canada5
-- 0 3 22-28 2  1975      0   CDT#Canada5
-- 0 3 24-30 4  1976-1986 0   CDT#Canada5
-- 0 3 1-7   4  1987-2038 0   CDT#Canada5
-- 0 1 25-31 10 1970-1973 0   CST6
-- 0 1 24-30 11 1974      0   CST6
-- 0 1 25-31 10 1975-2038 0   CST6
-- NAR, all rows match Central Standard Time, Central Daylight Time

-- Eastern Standard Time, Eastern Daylight Time (Canada)
-- EST5EDT#Canada
-- 0 3 24-30 4  1970-1973 0   EDT#Canada4
-- 0 3 6     1  1974      0-6 EDT#Canada4
-- 0 3 22-28 2  1975      0   EDT#Canada4
-- 0 3 24-30 4  1976-1986 0   EDT#Canada4
-- 0 3 1-7   4  1987-2038 0   EDT#Canada4
-- 0 1 25-31 10 1970-1973 0   EST5
-- 0 1 24-30 11 1974      0   EST5
-- 0 1 25-31 10 1975-2038 0   EST5
-- NAR, all rows match Eastern Standard Time, Eastern Daylight Time

-- Eastern Standard Time, Central Daylight Time (US: Indiana)
--
-- This entry is for backward compatibility only, the correct entry
-- is the EST5CDT entry above.  This entry is incorrect because the
-- "6" in EST6CDT below should be a "5".  Other than the "6" being
-- changed to "5", this entry and EST5CDT are the same and the
-- end result of using either is identical.
--
-- EST6CDT
-- 0 3 24-30 4  1970-1973 0   CDT5
-- 0 3 6     1  1974      0-6 CDT5
-- 0 3 22-28 2  1975      0   CDT5
-- 0 3 24-30 4  1976-1986 0   CDT5
-- 0 3 1-7   4  1987-2038 0   CDT5
-- 0 1 25-31 10 1970-1973 0   EST5
-- 0 1 24-30 11 1974      0   EST5
-- 0 1 25-31 10 1975-2038 0   EST5
-- for values of EST6, we want to mark that we are ALWAYS in DST,
-- because of the note above.
-- also, Indiana areas with TZ values of EST5CDT will be handled
-- in the 4gl code as an exception that has it NEVER being in DST,
-- since they add 5 hours to GMT during non-DST time (EST5),
-- and also add 5 hours to GMT during DST time, since they used CDT DST
INSERT INTO dst VALUES ("EST6",1970,1,1,0,0,1,1)
