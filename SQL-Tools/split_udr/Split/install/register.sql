
--
--  File:  Schema.sql
--
--  About:
--
--   This creates the function to do the split. It also tests them.
--
DROP FUNCTION Split ( lvarchar, lvarchar );
DROP FUNCTION SSVersion ();
-- --
CREATE FUNCTION SPLIT ( lvarchar, lvarchar )
RETURNING LIST( lvarchar NOT NULL )
WITH ( NOT VARIANT )
EXTERNAL NAME "$INFORMIXDIR/extend/Examples/Split/bin/Split.bld(StringSplit)"
LANGUAGE C;
--
GRANT EXECUTE ON FUNCTION Split ( lvarchar, lvarchar ) TO PUBLIC;
--
CREATE FUNCTION SSVersion ()
RETURNING INTEGER
EXTERNAL NAME "$INFORMIXDIR/extend/Examples/Split/bin/Split.bld(SS_Version)"
LANGUAGE C;
--
GRANT EXECUTE ON FUNCTION SSVersion() TO PUBLIC;
--
EXECUTE FUNCTION SSVersion();
--
EXECUTE FUNCTION Split('Fe Fii Foo Fummm',' ');
EXECUTE FUNCTION Split('Fe Fii Fooo Fummmmm', ' ');
EXECUTE FUNCTION Split(' Fe  Fii Fooo Fummmmm', ' ');
EXECUTE FUNCTION Split('   Fe Fii Fooo Fummmmm', ' ');
EXECUTE FUNCTION Split('    Fe Fii Fooo Fummmmm', ' ');
EXECUTE FUNCTION Split('Fe+Fii Foo.Fummm',' +.');
EXECUTE FUNCTION Split('Fe Fii Fooo Fummmmm', ' +.');
EXECUTE FUNCTION Split(' Fe+ Fii Fooo-Fummmmm', '_');
EXECUTE FUNCTION Split('   Fe Fii Fooo Fummmmm', '!@#$%^&*()_+=-{}[]., ');
EXECUTE FUNCTION Split('    Fe Fii Fooo Fummmmm', ' ');
--
--
DROP FUNCTION ISplit ( lvarchar, lvarchar );
--
CREATE FUNCTION ISplit ( lvarchar, lvarchar )
RETURNING LVARCHAR
WITH ( NOT VARIANT, ITERATOR )
EXTERNAL NAME "$INFORMIXDIR/extend/Examples/Split/bin/Split.bld(ITerSplitString)"
LANGUAGE C;
--
GRANT EXECUTE ON FUNCTION ISplit ( lvarchar, lvarchar ) TO PUBLIC;
--
EXECUTE FUNCTION ISplit('Fe Fii Foo Fummm',' ');
EXECUTE FUNCTION ISplit('Fe Fii Fooo Fummmmm', ' ');
EXECUTE FUNCTION ISplit(' Fe  Fii Fooo Fummmmm', ' ');
EXECUTE FUNCTION ISplit('   Fe Fii Fooo Fummmmm', ' ');
EXECUTE FUNCTION ISplit('    Fe Fii Fooo Fummmmm', ' ');
EXECUTE FUNCTION ISplit('Fe+Fii Foo.Fummm',' +.');
EXECUTE FUNCTION ISplit('Fe Fii Fooo Fummmmm', ' +.');
EXECUTE FUNCTION ISplit(' Fe+ Fii Fooo-Fummmmm', '_');
EXECUTE FUNCTION ISplit('   Fe Fii Fooo Fummmmm', '!@#$%^&*()_+=-{}[]., ');
EXECUTE FUNCTION ISplit('    Fe Fii Fooo Fummmmm', ' ');
--
--  This function is replaced by the SUBSTRING() function
--
-- DROP FUNCTION SubLvarchar ( LVARCHAR, INTEGER, INTEGER );
--
-- CREATE FUNCTION SubLvarchar ( LVARCHAR, INTEGER, INTEGER )
-- RETURNS LVARCHAR
-- WITH ( NOT VARIANT, PARALLELIZABLE )
-- EXTERNAL NAME "$INFORMIXDIR/extend/Examples/Split/bin/Split.bld(_lv_substring)"
-- LANGUAGE C;
--
-- GRANT EXECUTE ON FUNCTION SubLvarchar ( LVARCHAR, INTEGER, INTEGER ) TO PUBLIC;
--

