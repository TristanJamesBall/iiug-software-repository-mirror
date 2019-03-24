#!/bin/ksh
###############################################################################
# Exports a database selectively using HPL on large tables.
# Usage: hpexport.ksh ploaddir dbname datedir1 datedir2 ... datedirn
#
# Multiple directories may be used to spread files out over many filesystems.
#
## CAVEATS:
## Coltype 11(267) & 12(268) are byte and text and are not supported for HPL
##   in express mode.
## Sorry - HPL doesn't work with ANSI databases either.
## Doesn't work to tape (hasn't been tried).
## Can't change the database name.
## Uses "binary mode" unload so is not portable (easily altered). Binary
##   unload/loads are really fast though.
#
# NOTE! NOTE! NOTE!
# This programs deletes large tables after they are unloaded! Make sure that an
# archive is made before running this program!
#
#


[ "$1" ] || {
    echo "Usage: hpexport.ksh ploaddir dbname datadir1 datadir2 ... datadirn"
    exit 1
}

npages=4000

pload_dir=$1
shift
dbname=$1
shift

dbaccess sysmaster <<! 2>/dev/null | grep ASD | read asd is_ansi
select "ASD", is_ansi
  from sysdatabases
 where name = "$dbname"
!
[ "$asd" = "ASD" ] || {
    echo "$0: Can't connect to database $dbname"
    exit 2
}
[ "$is_ansi" -eq 1 ] && {
    echo "$0: Sorry, HPL does not support ANSI databases."
    exit 2
}

[ -x $pload_dir/create_pload.sh ] || {
    echo "$0: $pload_dir/create_pload.sh is nonexistent or nonexecutable"
    exit 2
}


# Current directory.
cwd=`pwd`

# Get the directory(s) - /tmp is the default.
dir[1]="/tmp"
dircnt=0
while [ "$1" ]
do
    let dircnt="$dircnt + 1"
    dir[$dircnt]=$1
    [ -w $1 -a -d $1 ] || {
       echo "$0: $1 is not a writable directory"
       exit 3
    }
    shift
done
[ $dircnt -eq 0 ] && dircnt=1

# Check for existence of the dbexport directory.
[ -d `pwd`/${dbname}.exp ] && {
    echo "$0: The dbexport directory ${dbname}.ext already exists"
    exit 4
}

# Initialize the schema file and make (if nonexistent) the hpexport directory.
[ -d `pwd`/${dbname}_pload.exp -a -w `pwd`/${dbname}_pload.exp ] || mkdir `pwd`/${dbname}_pload.exp || {
    echo "$0: Can't make directory `pwd`/${dbname}_pload.exp"
    exit 5
}    
>${dbname}_pload.exp/${dbname}.sql || {
    echo "$0: Can't create ${dbname}_pload.exp/${dbname}.sql"
    exit 4
}

# CREATE A WHOLE SQL FILE JUST IN CASE! 
dbschema -ss -d $dbname | sed '1,4d' >>${dbname}_pload.exp/${dbname}_whole.sch
    
# Use HPL for large tables ( >= ${npages} pages).
# Don't select any with text or byte datatypes.
dbaccess $dbname <<! 2>&1 | grep ASD | while :
select "ASD", tabname, owner, npused
  from systables t
 where tabid > 99
   and tabtype = 'T'
   and npused >= ${npages}
   and not exists (select 1
                     from syscolumns
                    where t.tabid = tabid
                      and (coltype = 11 or coltype = 12
                       or coltype = 267 or coltype = 268))
order by npused desc;
!
do
    # Read in the list of large tables, break when done.
    read dummy tabname owner size || break

    # Append to the schema file.
    dbschema -ss -d $dbname -t "${owner}".${tabname} | sed '1,4d' >>${dbname}_pload.exp/${dbname}.sql

    # Create the HPL jobs.
    cd $pload_dir
    name=`./create_pload.sh $dbname $tabname ${cwd}/${dbname}_pload.exp $dircnt`
    cd $cwd

    # Create the symbolic links to the unload files for each table.
    # Remove any existing files
    cnt=1
    while [ "${dir[${cnt}]}" ]
    do
        # This results in ps_job1.unl -> /cv/fs1/ps_job1.unl (/cv/fs1 is dir1)
        #                 ps_job2.unl -> /cv/fs2/ps_job2.unl (/cv/fs2 is dir2)
        #                 ps_job3.unl -> /cv/fs3/ps_job3.unl (/cv/fs3 is dir3)
        >${dir[${cnt}]}/${tabname}${cnt}.unl || {
            echo "$0: Can't truncate (or create) ${dir[${cnt}]}/${tabname}${cnt}.unl"
            exit 7
        }
        ln -s ${dir[${cnt}]}/${tabname}${cnt}.unl ${cwd}/${dbname}_pload.exp/${tabname}${cnt}.unl 2>/dev/null
        let cnt="$cnt + 1"
    done

    # Unload the table.
    onpload -j${name}U -fu 2>onpload.err || {
       echo "$0: The onpload unload of $tabname failed."
       exit 6
    }
    # Test the HPL log for success
    grep 'Database Unload Completed' /tmp/${name}U.log >/dev/null 2>&1 || {
       echo "$0: The onpload unload of $tabname failed, see /tmp/${name}U.log."
       exit 6
    }

done


# Drop the large tables.
dbaccess $dbname <<! 2>&1 | grep ASD | while :
select "ASD", tabname, owner
  from systables t
 where tabid > 99
   and tabtype = 'T'
   and npused >= ${npages}
   and not exists (select 1
                     from syscolumns
                    where t.tabid = tabid
                      and (coltype = 11 or coltype = 12
                       or coltype = 267 or coltype = 268));
!
do
    # Read in the list of large tables, break when done.
    read dummy tabname owner || break
    echo "Drop ${owner}.${tabname}"
    dbaccess $dbname <<!
        drop table "${owner}".${tabname};
!
done

# All large tables unloaded and dropped, do the dbexport now.

# Loop waiting for exclusive access to the database.
while :
do
dbaccess - <<! >/dev/null 2>&1 && break
database $dbname exclusive;
!
sleep 5
done

# Export it.
dbexport $dbname -X -ss
