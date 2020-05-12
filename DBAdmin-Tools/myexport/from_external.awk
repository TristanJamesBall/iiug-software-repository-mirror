#
# $Header: /home/art/GoogleDrive/iiug/myexport/RCS/from_external.awk,v 3.2 2018/12/27 16:08:31 art Exp $
#
BEGIN {
    # Pass in unload path to variable 'path'
    # Pass in database name to variable 'dbase'
    in_table = 0;
    exists=1;
    # express=0;
    filespec="%s/%s.%s.myimport.sql";
}
/^{ unload file name = /{
    split( $6, pieces, "." );
    file = pieces[1] "." pieces[2];

}
/CREATE TABLE/{
    in_table = 1;
    table = $3;
}
/create table/{
    in_table = 1;
    table = $3;
}
/CREATE RAW TABLE/{
    in_table = 1;
    table = $4;
}
/create raw table/{
    in_table = 1;
    table = $4;
}
in_table && /;/{
    in_table = 0;
    if (express) { exp_text=", EXPRESS "; } 
    else { exp_text=", DELUXE ";}
    if (!exists) { print $0; }
    filenm = sprintf ( filespec, path, dbase, table );
    printf "SET DEFAULTESCCHAR '%s';\n", escape; >filenm
    printf "CREATE EXTERNAL TABLE %s_myimport SAMEAS %s \n    USING (", table, table >filenm;
    printf " FORMAT \"DELIMITED\", \n    DATAFILES ( \"DISK:%s/%s\" ), \n    DELIMITER \"|\"%s);\n", path, file, exp_text >filenm;
    printf "INSERT INTO %s \n    SELECT * FROM %s_myimport;\n", table, table >filenm;
    printf "DROP TABLE %s_myimport;\n", table >filenm;
    next;
}
!exists {
    print $0;
}
