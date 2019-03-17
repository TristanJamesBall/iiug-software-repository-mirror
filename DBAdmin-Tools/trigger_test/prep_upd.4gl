-- ================================================================== --
-- prep_upd.4gl
-- ================================================================== --

--
-- This 4GL program will loop forever until interrupted.
-- Each iteration will try to update the b_tst2 table.
-- Each iteration will halt and not continue until <RETURN> is pressed.
--
-- Triggers should raise exception in each iteration
--
database trg_tst

main

define l_sql    char(99)

whenever error continue

    let l_sql = "update b_tst2 set tst3_cd = 'xxx'",    -- Invalid Data
                "where srv_area_cd = 'SFO'"             -- This Key
Exists
    prepare upd_sid from l_sql

    while (1)
        execute upd_sid


        let l_sql = "Simple Update SQLCODE = ", sqlca.sqlcode
            using "-------"," ",err_get(sqlca.sqlcode) clipped
        prompt l_sql for l_sql
    end while

end main

-- ================================================================== --

