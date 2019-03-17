#
# $Header: /home/art/SharedDocuments/iiug/myexport/RCS/to_external.awk,v 3.1 2013/03/21 18:37:41 art Exp $
#
BEGIN {
    # Pass in unload path to variable 'path'
    in_table = 0;
exists=1;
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
    if (!exists) { print $0; }
    printf "CREATE EXTERNAL TABLE %s_myexport SAMEAS %s \n    USING (", table, table;
    printf " FORMAT \"DELIMITED\", \n    DATAFILES ( \"DISK:%s/%s\" ), \n    DELIMITER \"|\" );\n", path, file;
    printf "INSERT INTO %s_myexport \n    SELECT * FROM %s;\n", table, table;
    printf "DROP TABLE %s_myexport;\n", table;
    next;
}
!exists {
    print $0;
}
