/* sqlFuncsP.ec
**
**  Copyright (C) 1993 BALTIMORE RH TYPING Laboratory, Inc. All Rights Reserved
**
** Program   :    TclSql library
** File      :    Private functions for use by sqlFuncs.ec
**
** Written   :    Bradley M. Kuhn        Computer Systems Development, Inc.
**   By                                  5916 Glenoak Ave.
**                                       Baltimore, MD 21214-2009
**                                       410-254-7060
**
** Written   :    BALTIMORE RH TYPING Laboratory, Inc.
**   For          400 West Franklin Street
**                Baltimore, MD 21201
**                410-225-9595
**
** RCS        :
** $Source: /usr5/src/tclsql/lib/RCS/sqlFuncsP.ec $
** $Revision: 0.5 $
** $Date: 1993/11/02 17:30:09 $
**
** $Log: sqlFuncsP.ec $
** Revision 0.5  1993/11/02  17:30:09  bkuhn
**   # minor changes
**
** Revision 0.4  1993/10/12  14:51:08  bkuhn
**   -- made it work :-)
**
** Revision 0.3  1993/09/28  16:49:05  bkuhn
**   -- changed some outdated code
**
** Revision 0.2  1993/08/26  16:23:23  bkuhn
**   changed the regexp in SqlP_isSelectStatement and took out
**   rupshift call because rupshift() seemed to have memory problems
**
** Revision 0.1  1993/08/16  21:08:08  bkuhn
**   initial revision
**
** Revision 0.2  1993/08/12  18:51:18  bkuhn
**   major changes, mostly just naming conventions
**
** Revision 0.1  1993/08/11  18:14:09  bkuhn
**   initial version -- it works
**
*/
#include <stdio.h>
#include "tclsqlP.h"
#include "sqlFuncsP.h"

EXEC SQL include sqlca;
EXEC SQL include sqlda;
EXEC SQL include sqltypes;

static char rcsid[] =
  "$Id: sqlFuncsP.ec 0.5 1993/11/02 17:30:09 bkuhn Exp $";
/*****************************************************************************
** SqlP_PrepareSD() -- takes a statement descriptor and prepares its 
**                     associated statement
**   PRECONDITONS: FsqlStatement[sd].statement contains the statement to
**                 prepare.
**   POSTCONDTIONS: The statement will be prepared.  The sqlcode will be
**                  returned.
*/
t_sqlCode SqlP_PrepareSD(sd, stmt)
    int sd;
    $char *stmt;
{
    int  ret = 0;

    switch (sd) {
            case 0:
                EXEC SQL prepare q_sql0 from $stmt;
                break;
            case 1:
                EXEC SQL prepare q_sql1 from $stmt;
                break;
            case 2:
                EXEC SQL prepare q_sql2 from $stmt;
                break;
            case 3:
                EXEC SQL prepare q_sql3 from $stmt;
                break;
            case 4:
                EXEC SQL prepare q_sql4 from $stmt;
                break;
            case 5:
                EXEC SQL prepare q_sql5 from $stmt;
                break;
            case 6:
                EXEC SQL prepare q_sql6 from $stmt;
                break;
            case 7:
                EXEC SQL prepare q_sql7 from $stmt;
                break;
            case 8:
                EXEC SQL prepare q_sql8 from $stmt;
                break;
            case 9:
                EXEC SQL prepare q_sql9 from $stmt;
                break;
            case 10:
                EXEC SQL prepare q_sql10 from $stmt;
                break;
            case 11:
                EXEC SQL prepare q_sql11 from $stmt;
                break;
            case 12:
                EXEC SQL prepare q_sql12 from $stmt;
                break;
            case 13:
                EXEC SQL prepare q_sql13 from $stmt;
                break;
            case 14:
                EXEC SQL prepare q_sql14 from $stmt;
                break;
            case 15:
                EXEC SQL prepare q_sql15 from $stmt;
                break;
            case 16:
                EXEC SQL prepare q_sql16 from $stmt;
                break;
            case 17:
                EXEC SQL prepare q_sql17 from $stmt;
                break;
            case 18:
                EXEC SQL prepare q_sql18 from $stmt;
                break;
            case 19:
                EXEC SQL prepare q_sql19 from $stmt;
                break;

            default:
                ret = Sql_InvalidSD(sd);
    }
    if ( (ret == 0) && (sqlca.sqlcode != 0) ) 
      ret = Sql_CheckSqlError();

    return ret;
}
/*****************************************************************************
** SqlP_DescribeSD() -- takes a statement descriptor and an sqlda struct
**                      and describes the statement into the structure
**   PRECONDITONS: The statement descriptor has been prepared with
**                 SqlP_PrepareSD
**   POSTCONDTIONS: The statement will be described.  The sqlcode will be
**                  returned.
**  NB: Needs a pointer to a udesc because describe changes things
*/
t_sqlCode SqlP_DescribeSD(sd, udescPtr)
    int          sd;
    struct sqlda **udescPtr;
{
    t_sqlCode ret = 0;
    struct sqlda *udesc;

    switch (sd) {
      case 0: 
        EXEC SQL describe q_sql0 into udesc; 
        break;
      case 1: 
        EXEC SQL describe q_sql1 into udesc; 
        break;
      case 2: 
        EXEC SQL describe q_sql2 into udesc; 
        break;
      case 3: 
        EXEC SQL describe q_sql3 into udesc; 
        break;
      case 4: 
        EXEC SQL describe q_sql4 into udesc; 
        break;
      case 5: 
        EXEC SQL describe q_sql5 into udesc; 
        break;
      case 6: 
        EXEC SQL describe q_sql6 into udesc; 
        break;
      case 7: 
        EXEC SQL describe q_sql7 into udesc; 
        break;
      case 8: 
        EXEC SQL describe q_sql8 into udesc; 
        break;
      case 9: 
        EXEC SQL describe q_sql9 into udesc; 
        break;
      case 10:    
        EXEC SQL describe q_sql10 into udesc; 
        break;
      case 11:    
        EXEC SQL describe q_sql11 into udesc; 
        break;
      case 12:    
        EXEC SQL describe q_sql12 into udesc; 
        break;
      case 13:    
        EXEC SQL describe q_sql13 into udesc; 
        break;
      case 14:    
        EXEC SQL describe q_sql14 into udesc; 
        break;
      case 15:    
        EXEC SQL describe q_sql15 into udesc; 
        break;
      case 16:    
        EXEC SQL describe q_sql16 into udesc; 
        break;
      case 17:    
        EXEC SQL describe q_sql17 into udesc; 
        break;
      case 18:    
        EXEC SQL describe q_sql18 into udesc; 
        break;
      case 19:    
        EXEC SQL describe q_sql19 into udesc; 
        break;

      default:
        ret = Sql_InvalidSD(sd);
    }
    if ( (ret == 0) && (sqlca.sqlcode != 0) )
      ret = Sql_CheckSqlError();

    *udescPtr = udesc;
    return ret;
}
/*****************************************************************************
** SqlP_DeclareSD() -- takes a statement descriptor and declares a cursor
**                     for the statement
**   PRECONDITONS: The statement descriptor has been prepared with
**                  SqlP_PrepareSD; The statement is a select statement
**   POSTCONDTIONS: The cursor will be declared.  The sqlcode will be
**                  returned.
*/
t_sqlCode SqlP_DeclareSD(sd)
    int sd;
{
    t_sqlCode ret = 0;

    switch (sd) {
        case 0:
            EXEC SQL declare c_sql0 cursor for q_sql0; 
            break;
        case 1:
            EXEC SQL declare c_sql1 cursor for q_sql1; 
            break;
        case 2:
            EXEC SQL declare c_sql2 cursor for q_sql2; 
            break;
        case 3:
            EXEC SQL declare c_sql3 cursor for q_sql3; 
            break;
        case 4:
            EXEC SQL declare c_sql4 cursor for q_sql4; 
            break;
        case 5:
            EXEC SQL declare c_sql5 cursor for q_sql5; 
            break;
        case 6:
            EXEC SQL declare c_sql6 cursor for q_sql6; 
            break;
        case 7:
            EXEC SQL declare c_sql7 cursor for q_sql7; 
            break;
        case 8:
            EXEC SQL declare c_sql8 cursor for q_sql8; 
            break;
        case 9:
            EXEC SQL declare c_sql9 cursor for q_sql9; 
            break;
        case 10:
            EXEC SQL declare c_sql10 cursor for q_sql10; 
            break;
        case 11:
            EXEC SQL declare c_sql11 cursor for q_sql11; 
            break;
        case 12:
            EXEC SQL declare c_sql12 cursor for q_sql12; 
            break;
        case 13:
            EXEC SQL declare c_sql13 cursor for q_sql13; 
            break;
        case 14:
            EXEC SQL declare c_sql14 cursor for q_sql14; 
            break;
        case 15:
            EXEC SQL declare c_sql15 cursor for q_sql15; 
            break;
        case 16:
            EXEC SQL declare c_sql16 cursor for q_sql16; 
            break;
        case 17:
            EXEC SQL declare c_sql17 cursor for q_sql17; 
            break;
        case 18:
            EXEC SQL declare c_sql18 cursor for q_sql18; 
            break;
        case 19:
            EXEC SQL declare c_sql19 cursor for q_sql19; 
            break;

      default:
        ret = Sql_InvalidSD(sd);
    }
    if ( (ret == 0) && (sqlca.sqlcode != 0) )
      ret = Sql_CheckSqlError();
    return ret;
}
/*****************************************************************************
** SqlP_OpenSD() -- takes a statement descriptor, and its initial sqlda struct
**                  and opens the statement
**   PRECONDITONS: The statement descriptor has been prepared with
**                  SqlP_PrepareSD; and declared with SqlP_DeclareSD;
**                  The statement is a select statement
**   POSTCONDTIONS: The statement will be opened.  The sqlcode will be
**                  returned.
*/
t_sqlCode SqlP_OpenSD(sd, udesc)
    int sd;
    struct sqlda *udesc;
{
    t_sqlCode ret = 0;

    switch (sd) {
      case 0:
        if ( (udesc != NULL) && (udesc->sqld != 0) )
          EXEC SQL open c_sql0 using descriptor udesc;
        else
          EXEC SQL open c_sql0;
        break;
      case 1:
        if ( (udesc != NULL) && (udesc->sqld != 0) )
          EXEC SQL open c_sql1 using descriptor udesc;
        else
          EXEC SQL open c_sql1;
        break;
      case 2:
        if ( (udesc != NULL) && (udesc->sqld != 0) )
          EXEC SQL open c_sql2 using descriptor udesc;
        else
          EXEC SQL open c_sql2;
        break;
      case 3:
        if ( (udesc != NULL) && (udesc->sqld != 0) )
          EXEC SQL open c_sql3 using descriptor udesc;
        else
          EXEC SQL open c_sql3;
        break;
      case 4:
        if ( (udesc != NULL) && (udesc->sqld != 0) )
          EXEC SQL open c_sql4 using descriptor udesc;
        else
          EXEC SQL open c_sql4;
        break;
      case 5:
        if ( (udesc != NULL) && (udesc->sqld != 0) )
          EXEC SQL open c_sql5 using descriptor udesc;
        else
          EXEC SQL open c_sql5;
        break;
      case 6:
        if ( (udesc != NULL) && (udesc->sqld != 0) )
          EXEC SQL open c_sql6 using descriptor udesc;
        else
          EXEC SQL open c_sql6;
        break;
      case 7:
        if ( (udesc != NULL) && (udesc->sqld != 0) )
          EXEC SQL open c_sql7 using descriptor udesc;
        else
          EXEC SQL open c_sql7;
        break;
      case 8:
        if ( (udesc != NULL) && (udesc->sqld != 0) )
          EXEC SQL open c_sql8 using descriptor udesc;
        else
          EXEC SQL open c_sql8;
        break;
      case 9:
        if ( (udesc != NULL) && (udesc->sqld != 0) )
          EXEC SQL open c_sql9 using descriptor udesc;
        else
          EXEC SQL open c_sql9;
        break;
      case 10:
        if ( (udesc != NULL) && (udesc->sqld != 0) )
          EXEC SQL open c_sql10 using descriptor udesc;
        else
          EXEC SQL open c_sql10;
        break;
      case 11:
        if ( (udesc != NULL) && (udesc->sqld != 0) )
          EXEC SQL open c_sql11 using descriptor udesc;
        else
          EXEC SQL open c_sql11;
        break;
      case 12:
        if ( (udesc != NULL) && (udesc->sqld != 0) )
          EXEC SQL open c_sql12 using descriptor udesc;
        else
          EXEC SQL open c_sql12;
        break;
      case 13:
        if ( (udesc != NULL) && (udesc->sqld != 0) )
          EXEC SQL open c_sql13 using descriptor udesc;
        else
          EXEC SQL open c_sql13;
        break;
      case 14:
        if ( (udesc != NULL) && (udesc->sqld != 0) )
          EXEC SQL open c_sql14 using descriptor udesc;
        else
          EXEC SQL open c_sql14;
        break;
      case 15:
        if ( (udesc != NULL) && (udesc->sqld != 0) )
          EXEC SQL open c_sql15 using descriptor udesc;
        else
          EXEC SQL open c_sql15;
        break;
      case 16:
        if ( (udesc != NULL) && (udesc->sqld != 0) )
          EXEC SQL open c_sql16 using descriptor udesc;
        else
          EXEC SQL open c_sql16;
        break;
      case 17:
        if ( (udesc != NULL) && (udesc->sqld != 0) )
          EXEC SQL open c_sql17 using descriptor udesc;
        else
          EXEC SQL open c_sql17;
        break;
      case 18:
        if ( (udesc != NULL) && (udesc->sqld != 0) )
          EXEC SQL open c_sql18 using descriptor udesc;
        else
          EXEC SQL open c_sql18;
        break;
      case 19:
        if ( (udesc != NULL) && (udesc->sqld != 0) )
          EXEC SQL open c_sql19 using descriptor udesc;
        else
          EXEC SQL open c_sql19;
        break;

      default:
        ret = Sql_InvalidSD(sd);
    }
    if ( (ret == 0) && (sqlca.sqlcode != 0) )
      ret = Sql_CheckSqlError();

    return ret;
}
/*****************************************************************************
** SqlP_FreeSD() -- takes a statement descriptor, and frees the memory
**                  associated with it
**   PRECONDITONS: None
**   POSTCONDTIONS: The statement will be freed.  The sqlcode will be
**                  returned.
*/
t_sqlCode SqlP_FreeSD(sd, preparedFlag)
    int sd;
    bool preparedFlag;
{
    t_sqlCode ret = 0;

    switch (sd) {
      case 0:
        if (preparedFlag)
          EXEC SQL free q_sql0;
        break;
      case 1:
        if (preparedFlag)
          EXEC SQL free q_sql1;
        break;
      case 2:
        if (preparedFlag)
          EXEC SQL free q_sql2;
        break;
      case 3:
        if (preparedFlag)
          EXEC SQL free q_sql3;
        break;
      case 4:
        if (preparedFlag)
          EXEC SQL free q_sql4;
        break;
      case 5:
        if (preparedFlag)
          EXEC SQL free q_sql5;
        break;
      case 6:
        if (preparedFlag)
          EXEC SQL free q_sql6;
        break;
      case 7:
        if (preparedFlag)
          EXEC SQL free q_sql7;
        break;
      case 8:
        if (preparedFlag)
          EXEC SQL free q_sql8;
        break;
      case 9:
        if (preparedFlag)
          EXEC SQL free q_sql9;
        break;
      case 10:
        if (preparedFlag)
          EXEC SQL free q_sql10;
        break;
      case 11:
        if (preparedFlag)
          EXEC SQL free q_sql11;
        break;
      case 12:
        if (preparedFlag)
          EXEC SQL free q_sql12;
        break;
      case 13:
        if (preparedFlag)
          EXEC SQL free q_sql13;
        break;
      case 14:
        if (preparedFlag)
          EXEC SQL free q_sql14;
        break;
      case 15:
        if (preparedFlag)
          EXEC SQL free q_sql15;
        break;
      case 16:
        if (preparedFlag)
          EXEC SQL free q_sql16;
        break;
      case 17:
        if (preparedFlag)
          EXEC SQL free q_sql17;
        break;
      case 18:
        if (preparedFlag)
          EXEC SQL free q_sql18;
        break;
      case 19:
        if (preparedFlag)
          EXEC SQL free q_sql19;
        break;
 
      default:
        ret = Sql_InvalidSD(sd);
    }
    if ( (ret == 0) && (sqlca.sqlcode != 0) )
      ret = Sql_CheckSqlError();

    return ret;
}
/*****************************************************************************
** SqlP_ExecuteSD() -- takes a statement descriptor, and its sqlda struct
**                     and execute the statement
**   PRECONDITONS: The statement descriptor has been prepared with
**                  SqlP_PrepareSD; and declared with SqlP_DeclareSD;
**                  and opened with SqlP_OpenSD; the statment cannot be a
**                  select statement.
**   POSTCONDTIONS: The statement will be executed.  The sqlcode will be
**                  returned.
*/
t_sqlCode SqlP_ExecuteSD(sd, udesc)
    int sd;
    struct sqlda *udesc;
{
    t_sqlCode ret = 0;

    switch (sd) {
      case 0:
        if (udesc != NULL)
          EXEC SQL execute q_sql0 using descriptor udesc;
        else
          EXEC SQL execute q_sql0;
        break;
      case 1:
        if (udesc != NULL)
          EXEC SQL execute q_sql1 using descriptor udesc;
        else
          EXEC SQL execute q_sql1;
        break;
      case 2:
        if (udesc != NULL)
          EXEC SQL execute q_sql2 using descriptor udesc;
        else
          EXEC SQL execute q_sql2;
        break;
      case 3:
        if (udesc != NULL)
          EXEC SQL execute q_sql3 using descriptor udesc;
        else
          EXEC SQL execute q_sql3;
        break;
      case 4:
        if (udesc != NULL)
          EXEC SQL execute q_sql4 using descriptor udesc;
        else
          EXEC SQL execute q_sql4;
        break;
      case 5:
        if (udesc != NULL)
          EXEC SQL execute q_sql5 using descriptor udesc;
        else
          EXEC SQL execute q_sql5;
        break;
      case 6:
        if (udesc != NULL)
          EXEC SQL execute q_sql6 using descriptor udesc;
        else
          EXEC SQL execute q_sql6;
        break;
      case 7:
        if (udesc != NULL)
          EXEC SQL execute q_sql7 using descriptor udesc;
        else
          EXEC SQL execute q_sql7;
        break;
      case 8:
        if (udesc != NULL)
          EXEC SQL execute q_sql8 using descriptor udesc;
        else
          EXEC SQL execute q_sql8;
        break;
      case 9:
        if (udesc != NULL)
          EXEC SQL execute q_sql9 using descriptor udesc;
        else
          EXEC SQL execute q_sql9;
        break;
      case 10:
        if (udesc != NULL)
          EXEC SQL execute q_sql10 using descriptor udesc;
        else
          EXEC SQL execute q_sql10;
        break;
      case 11:
        if (udesc != NULL)
          EXEC SQL execute q_sql11 using descriptor udesc;
        else
          EXEC SQL execute q_sql11;
        break;
      case 12:
        if (udesc != NULL)
          EXEC SQL execute q_sql12 using descriptor udesc;
        else
          EXEC SQL execute q_sql12;
        break;
      case 13:
        if (udesc != NULL)
          EXEC SQL execute q_sql13 using descriptor udesc;
        else
          EXEC SQL execute q_sql13;
        break;
      case 14:
        if (udesc != NULL)
          EXEC SQL execute q_sql14 using descriptor udesc;
        else
          EXEC SQL execute q_sql14;
        break;
      case 15:
        if (udesc != NULL)
          EXEC SQL execute q_sql15 using descriptor udesc;
        else
          EXEC SQL execute q_sql15;
        break;
      case 16:
        if (udesc != NULL)
          EXEC SQL execute q_sql16 using descriptor udesc;
        else
          EXEC SQL execute q_sql16;
        break;
      case 17:
        if (udesc != NULL)
          EXEC SQL execute q_sql17 using descriptor udesc;
        else
          EXEC SQL execute q_sql17;
        break;
      case 18:
        if (udesc != NULL)
          EXEC SQL execute q_sql18 using descriptor udesc;
        else
          EXEC SQL execute q_sql18;
        break;
      case 19:
        if (udesc != NULL)
          EXEC SQL execute q_sql19 using descriptor udesc;
        else
          EXEC SQL execute q_sql19;
        break;

      default:
        ret = Sql_InvalidSD(sd);
    }
    if ( (ret == 0) && (sqlca.sqlcode != 0) )
      ret = Sql_CheckSqlError();
    return ret;
}
/*****************************************************************************
** SqlP_FetchSD() -- takes a statement descriptor, and its sqlda struct
**                     and fetches the next row from the statement
**   PRECONDITONS: The statement descriptor has been prepared with
**                  SqlP_PrepareSD; and declared with SqlP_DeclareSD;
**                  and opened with SqlP_OpenSD; the statment must be a
**                  select statement.
**   POSTCONDTIONS: The next row will be fetched.  The sqlcode will be
**                  returned.
*/
t_sqlCode SqlP_FetchSD(sd, udesc)
    int sd;
    struct sqlda *udesc;
{
    t_sqlCode ret = 0;

    switch (sd) {
      case 0:
        if ( (udesc != NULL) && (udesc->sqld != 0) )
          EXEC SQL fetch c_sql0 using descriptor udesc;
        else
          EXEC SQL fetch c_sql0;
        break;
      case 1:
        if ( (udesc != NULL) && (udesc->sqld != 0) )
          EXEC SQL fetch c_sql1 using descriptor udesc;
        else
          EXEC SQL fetch c_sql1;
        break;
      case 2:
        if ( (udesc != NULL) && (udesc->sqld != 0) )
          EXEC SQL fetch c_sql2 using descriptor udesc;
        else
          EXEC SQL fetch c_sql2;
        break;
      case 3:
        if ( (udesc != NULL) && (udesc->sqld != 0) )
          EXEC SQL fetch c_sql3 using descriptor udesc;
        else
          EXEC SQL fetch c_sql3;
        break;
      case 4:
        if ( (udesc != NULL) && (udesc->sqld != 0) )
          EXEC SQL fetch c_sql4 using descriptor udesc;
        else
          EXEC SQL fetch c_sql4;
        break;
      case 5:
        if ( (udesc != NULL) && (udesc->sqld != 0) )
          EXEC SQL fetch c_sql5 using descriptor udesc;
        else
          EXEC SQL fetch c_sql5;
        break;
      case 6:
        if ( (udesc != NULL) && (udesc->sqld != 0) )
          EXEC SQL fetch c_sql6 using descriptor udesc;
        else
          EXEC SQL fetch c_sql6;
        break;
      case 7:
        if ( (udesc != NULL) && (udesc->sqld != 0) )
          EXEC SQL fetch c_sql7 using descriptor udesc;
        else
          EXEC SQL fetch c_sql7;
        break;
      case 8:
        if ( (udesc != NULL) && (udesc->sqld != 0) )
          EXEC SQL fetch c_sql8 using descriptor udesc;
        else
          EXEC SQL fetch c_sql8;
        break;
      case 9:
        if ( (udesc != NULL) && (udesc->sqld != 0) )
          EXEC SQL fetch c_sql9 using descriptor udesc;
        else
          EXEC SQL fetch c_sql9;
        break;
      case 10:
        if ( (udesc != NULL) && (udesc->sqld != 0) )
          EXEC SQL fetch c_sql10 using descriptor udesc;
        else
          EXEC SQL fetch c_sql10;
        break;
      case 11:
        if ( (udesc != NULL) && (udesc->sqld != 0) )
          EXEC SQL fetch c_sql11 using descriptor udesc;
        else
          EXEC SQL fetch c_sql11;
        break;
      case 12:
        if ( (udesc != NULL) && (udesc->sqld != 0) )
          EXEC SQL fetch c_sql12 using descriptor udesc;
        else
          EXEC SQL fetch c_sql12;
        break;
      case 13:
        if ( (udesc != NULL) && (udesc->sqld != 0) )
          EXEC SQL fetch c_sql13 using descriptor udesc;
        else
          EXEC SQL fetch c_sql13;
        break;
      case 14:
        if ( (udesc != NULL) && (udesc->sqld != 0) )
          EXEC SQL fetch c_sql14 using descriptor udesc;
        else
          EXEC SQL fetch c_sql14;
        break;
      case 15:
        if ( (udesc != NULL) && (udesc->sqld != 0) )
          EXEC SQL fetch c_sql15 using descriptor udesc;
        else
          EXEC SQL fetch c_sql15;
        break;
      case 16:
        if ( (udesc != NULL) && (udesc->sqld != 0) )
          EXEC SQL fetch c_sql16 using descriptor udesc;
        else
          EXEC SQL fetch c_sql16;
        break;
      case 17:
        if ( (udesc != NULL) && (udesc->sqld != 0) )
          EXEC SQL fetch c_sql17 using descriptor udesc;
        else
          EXEC SQL fetch c_sql17;
        break;
      case 18:
        if ( (udesc != NULL) && (udesc->sqld != 0) )
          EXEC SQL fetch c_sql18 using descriptor udesc;
        else
          EXEC SQL fetch c_sql18;
        break;
      case 19:
        if ( (udesc != NULL) && (udesc->sqld != 0) )
          EXEC SQL fetch c_sql19 using descriptor udesc;
        else
          EXEC SQL fetch c_sql19;
        break;

      default:
        ret = Sql_InvalidSD(sd);
    }
    if ( (ret == 0) && (sqlca.sqlcode != 0) )
        ret = Sql_CheckSqlError();
    return ret;
}
/*****************************************************************************
** SqlP_CloseSD() -- takes a statement descriptor, and closes the statement
**   PRECONDITONS: The statement descriptor was opened with SqlP_OpenSD()
**   POSTCONDTIONS: The statement will be closed.  The sqlcode will be
**                  returned.
*/
t_sqlCode SqlP_CloseSD(sd)
    int sd;
{
    t_sqlCode ret = 0;

    switch (sd) {
      case 0:
        EXEC SQL close c_sql0; 
        break;
      case 1:
        EXEC SQL close c_sql1; 
        break;
      case 2:
        EXEC SQL close c_sql2; 
        break;
      case 3:
        EXEC SQL close c_sql3; 
        break;
      case 4:
        EXEC SQL close c_sql4; 
        break;
      case 5:
        EXEC SQL close c_sql5; 
        break;
      case 6:
        EXEC SQL close c_sql6; 
        break;
      case 7:
        EXEC SQL close c_sql7; 
        break;
      case 8:
        EXEC SQL close c_sql8; 
        break;
      case 9:
        EXEC SQL close c_sql9; 
        break;
      case 10:
        EXEC SQL close c_sql10; 
        break;
      case 11:
        EXEC SQL close c_sql11; 
        break;
      case 12:
        EXEC SQL close c_sql12; 
        break;
      case 13:
        EXEC SQL close c_sql13; 
        break;
      case 14:
        EXEC SQL close c_sql14; 
        break;
      case 15:
        EXEC SQL close c_sql15; 
        break;
      case 16:
        EXEC SQL close c_sql16; 
        break;
      case 17:
        EXEC SQL close c_sql17; 
        break;
      case 18:
        EXEC SQL close c_sql18; 
        break;
      case 19:
        EXEC SQL close c_sql19; 
        break;

      default:
        ret = Sql_InvalidSD(sd);
    }
    if ( (ret == 0) && (sqlca.sqlcode != 0) )
        ret = Sql_CheckSqlError();

    return ret;
}
/******************************************************************************
** SqlP_isSelectStatement() -- find out if stmt is a select statement that
**                             will be fetched on.
**   PRECONDITIONS: None
**   POSTCONDITIONS: returns TRUE iff. this is a select statement;
**                   stmt will be upshifted
*/
bool SqlP_isSelectStatement(stmt)
    char *stmt;
{
    static char *reSelect, *reIntoTemp;
    static bool firstTime = TRUE;

    if (firstTime) {            /* only compile regexp the first time */
        firstTime = FALSE;
        reSelect = regcmp("^[ \t]*[Ss][Ee][Ll][eE][cC][tT][ \t]+", NULL);
        reIntoTemp =
          regcmp("[ \t]+[Ii][Nn][Tt][oO][ \t]+[tT][Ee][Mm][Pp][ \t]+", NULL);
    }
    return ( (regex(reSelect, stmt) != NULL) &&
             (regex(reIntoTemp, stmt) == NULL) );
}
