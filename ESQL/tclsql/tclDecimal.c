/* tclDecimal.c
**
**  Copyright (C) 1993 BALTIMORE RH TYPING Laboratory, Inc. All Rights Reserved
**
** Program   :    TclSql library
** File      :    Implementation of ESQL/C fixed decimal functions Tcl commands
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
** $Source: /usr5/src/tclsql/lib/RCS/tclDecimal.c $
** $Revision: 0.2 $
** $Date: 1993/08/16 21:18:59 $
**
** $Log: tclDecimal.c $
** Revision 0.2  1993/08/16  21:18:59  bkuhn
**   major naming convention changes; some semantic changes
**
** Revision 0.1  1993/08/08  22:31:30  bkuhn
**   initial revision
**
**
** HISTORY: started by Bradley M. Kuhn on 10 June 1993
*/
#include <decimal.h>
#include <sqlca.h>
#include <string.h>
#include "tclsqlP.h"

static char rcsid[] = 
  "$Id: tclDecimal.c 0.2 1993/08/16 21:18:59 bkuhn Exp $";
/***************************************************************************/
int Tcl_dec_add_Cmd(dummy, interp, argc, argv)
  ClientData dummy;           /* Not used. */
  Tcl_Interp *interp;         /* Current interpreter. */
  int argc;                   /* Number of arguments. */
  char **argv;                /* Argument strings. */
{
  dec_t addand1, addand2, ans;
  dec_t_string ans_str;
  int val = 0;
  char *msg_ptr = (char *) NULL, *ptr = (char *) NULL;

  if (argc != 3) {
    Tcl_AppendResult(interp, "wrong # args: should be \"", argv[0],
                     " <addand1> <addand2>\"", CHARNULL);
    return TCL_ERROR;
  }
  val = deccvasc(argv[1], strlen(argv[1]), &addand1);

  if (val != 0) {
    msg_ptr = FormatSqlcaMsg(val);
    Tcl_AppendResult(interp, "\n", argv[0], ": addand1: ", msg_ptr, CHARNULL);
    return TCL_ERROR;
  }
  val = deccvasc(argv[2], strlen(argv[2]), &addand2);

  if (val != 0) {
    msg_ptr = FormatSqlcaMsg(val);
    Tcl_AppendResult(interp, "\n", argv[0], ": addand2: ", msg_ptr, CHARNULL);
    return TCL_ERROR;
  }
  val = decadd(&addand1, &addand2, &ans);

  if (val != 0) {
    msg_ptr = FormatSqlcaMsg(val);
    Tcl_AppendResult(interp, "\n", argv[0], ": addop: ", msg_ptr, CHARNULL);
    return TCL_ERROR;
  }

  ans_str[0] = '\0';
  val = dectoasc(&ans, ans_str, DEC_T_STR_LEN - 1, -1);

  if (val != 0) {
    msg_ptr = FormatSqlcaMsg(val);
    Tcl_AppendResult(interp, "\n", argv[0], ": answer: ", msg_ptr, CHARNULL);
    return TCL_ERROR;
  }

  ptr = strchr(ans_str, ' ');
  if (ptr != (char *) NULL) *ptr = '\0';

  Tcl_ResetResult(interp);
  Tcl_AppendResult(interp, ans_str, CHARNULL);
  return TCL_OK;
}
/***************************************************************************/
int Tcl_dec_minus_Cmd(dummy, interp, argc, argv)
  ClientData dummy;           /* Not used. */
  Tcl_Interp *interp;         /* Current interpreter. */
  int argc;                   /* Number of arguments. */
  char **argv;                /* Argument strings. */
{
  dec_t  subtractend, subtractor, ans;
  dec_t_string ans_str;
  int val = 0;
  char *msg_ptr = (char *) NULL, *ptr = (char *) NULL;

  if ( (argc != 3) && (argc != 2) ) {
    Tcl_AppendResult(interp, "wrong # args: should be \"", argv[0],
                     " <subtractand> ?<subtractor>?\"", CHARNULL);
    return TCL_ERROR;
  }
  if (argc == 3) val = deccvasc(argv[1], strlen(argv[1]), &subtractend);
  else           val = deccvint(0, &subtractend); /* unary minus */

  if (val != 0) {
    msg_ptr = FormatSqlcaMsg(val);
    Tcl_AppendResult(interp,"\n", argv[0], ": subtractand: ",msg_ptr,CHARNULL);
    return TCL_ERROR;
  }
  if (argc == 3) val = deccvasc(argv[2], strlen(argv[2]), &subtractor);
  else           val = deccvasc(argv[1], strlen(argv[1]), &subtractor);

  if (val != 0) {
    msg_ptr = FormatSqlcaMsg(val);
    Tcl_AppendResult(interp, "\n", argv[0], ": subtractor: ",msg_ptr,CHARNULL);
    return TCL_ERROR;
  }
  val = decsub(&subtractend, &subtractor, &ans);

  if (val != 0) {
    msg_ptr = FormatSqlcaMsg(val);
    Tcl_AppendResult(interp, "\n", argv[0], ": subop: ", msg_ptr, CHARNULL);
    return TCL_ERROR;
  }

  ans_str[0] = '\0';
  val = dectoasc(&ans, ans_str, DEC_T_STR_LEN - 1, -1);

  if (val != 0) {
    msg_ptr = FormatSqlcaMsg(val);
    Tcl_AppendResult(interp, "\n", argv[0], ": answer: ", msg_ptr, CHARNULL);
    return TCL_ERROR;
  }

  ptr = strchr(ans_str, ' ');
  if (ptr != (char *) NULL) *ptr = '\0';

  Tcl_ResetResult(interp);
  Tcl_AppendResult(interp, ans_str, CHARNULL);
  return TCL_OK;
}
/***************************************************************************/
int Tcl_dec_div_Cmd(dummy, interp, argc, argv)
  ClientData dummy;           /* Not used. */
  Tcl_Interp *interp;         /* Current interpreter. */
  int argc;                   /* Number of arguments. */
  char **argv;                /* Argument strings. */
{
  dec_t dividand, divisor, ans;
  dec_t_string ans_str;
  int val = 0;
  char *msg_ptr = (char *) NULL, *ptr = (char *) NULL;

  if (argc != 3) {
    Tcl_AppendResult(interp, "wrong # args: should be \"", argv[0],
                     " <dividand> <divisor>\"", CHARNULL);
    return TCL_ERROR;
  }
  val = deccvasc(argv[1], strlen(argv[1]), &dividand);

  if (val != 0) {
    msg_ptr = FormatSqlcaMsg(val);
    Tcl_AppendResult(interp, "\n", argv[0], ": dividand: ", msg_ptr, CHARNULL);
    return TCL_ERROR;
  }
  val = deccvasc(argv[2], strlen(argv[2]), &divisor);

  if (val != 0) {
    msg_ptr = FormatSqlcaMsg(val);
    Tcl_AppendResult(interp, "\n", argv[0], ": divisor: ", msg_ptr, CHARNULL);
    return TCL_ERROR;
  }
  val = decdiv(&dividand, &divisor, &ans);

  if (val != 0) {
    msg_ptr = FormatSqlcaMsg(val);
    Tcl_AppendResult(interp, "\n", argv[0], ": divop: ", msg_ptr, CHARNULL);
    return TCL_ERROR;
  }

  ans_str[0] = '\0';
  val = dectoasc(&ans, ans_str, DEC_T_STR_LEN - 1, -1);

  if (val != 0) {
    msg_ptr = FormatSqlcaMsg(val);
    Tcl_AppendResult(interp, "\n", argv[0], ": answer: ", msg_ptr, CHARNULL);
    return TCL_ERROR;
  }

  ptr = strchr(ans_str, ' ');
  if (ptr != (char *) NULL) *ptr = '\0';

  Tcl_ResetResult(interp);
  Tcl_AppendResult(interp, ans_str, CHARNULL);
  return TCL_OK;
}
/*****************************************************************************/
int Tcl_dec_mul_Cmd(dummy, interp, argc, argv)
  ClientData dummy;           /* Not used. */
  Tcl_Interp *interp;         /* Current interpreter. */
  int argc;                   /* Number of arguments. */
  char **argv;                /* Argument strings. */
{
  dec_t multiplier1, multiplier2, ans;
  dec_t_string ans_str;
  int val = 0;
  char *msg_ptr = (char *) NULL, *ptr = (char *) NULL;

  if (argc != 3) {
    Tcl_AppendResult(interp, "wrong # args: should be \"", argv[0],
                     " <multiplier1> <multiplier2>\"", CHARNULL);
    return TCL_ERROR;
  }
  val = deccvasc(argv[1], strlen(argv[1]), &multiplier1);

  if (val != 0) {
    msg_ptr = FormatSqlcaMsg(val);
    Tcl_AppendResult(interp,"\n",argv[0], ": multiplier1: ", msg_ptr,CHARNULL);
    return TCL_ERROR;
  }
  val = deccvasc(argv[2], strlen(argv[2]), &multiplier2);

  if (val != 0) {
    msg_ptr = FormatSqlcaMsg(val);
    Tcl_AppendResult(interp,"\n", argv[0], ": multiplier2: ",msg_ptr,CHARNULL);
    return TCL_ERROR;
  }
  val = decmul(&multiplier1, &multiplier2, &ans);

  if (val != 0) {
    msg_ptr = FormatSqlcaMsg(val);
    Tcl_AppendResult(interp, "\n", argv[0], ": mulop: ", msg_ptr, CHARNULL);
    return TCL_ERROR;
  }

  ans_str[0] = '\0';
  val = dectoasc(&ans, ans_str, DEC_T_STR_LEN - 1, -1);

  if (val != 0) {
    msg_ptr = FormatSqlcaMsg(val);
    Tcl_AppendResult(interp, "\n", argv[0], ": answer: ", msg_ptr, CHARNULL);
    return TCL_ERROR;
  }

  ptr = strchr(ans_str, ' ');
  if (ptr != (char *) NULL) *ptr = '\0';

  Tcl_ResetResult(interp);
  Tcl_AppendResult(interp, ans_str, CHARNULL);
  return TCL_OK;
}
/***************************************************************************/
int Tcl_dec_compare_Cmd(dummy, interp, argc, argv)
  ClientData dummy;           /* Not used. */
  Tcl_Interp *interp;         /* Current interpreter. */
  int argc;                   /* Number of arguments. */
  char **argv;                /* Argument strings. */
{
  dec_t left, right, ans;
  dec_t_string ans_str;
  char *msg_ptr = (char *) NULL;
  int val = 0;
  bool flag;

  if (argc != 3) {
    Tcl_AppendResult(interp, "wrong # args: should be \"", argv[0],
                     " <left_hand_num> <right_hand_num>\"", CHARNULL);
    return TCL_ERROR;
  }
  val = deccvasc(argv[1], strlen(argv[1]), &left);

  if (val != 0) {
    msg_ptr = FormatSqlcaMsg(val);
    Tcl_AppendResult(interp, "\n", argv[0], ": left_hand_num: ", msg_ptr,
                     CHARNULL);
    return TCL_ERROR;
  }
  val = deccvasc(argv[2], strlen(argv[2]), &right);

  if (val != 0) {
    msg_ptr = FormatSqlcaMsg(val);
    Tcl_AppendResult(interp, "\n", argv[0], ": right_hand_num: ", msg_ptr,
                     CHARNULL);
    return TCL_ERROR;
  }
  val = deccmp(&left, &right);

  if (val == DECUNKNOWN) {
    Tcl_AppendResult(interp, "\n", argv[0], ": unknown DEC_T value", CHARNULL);
    return TCL_ERROR;
  }
  if      (strequal(argv[0], "dec_>"))   flag = (val == 1);
  else if (strequal(argv[0], "dec_<"))   flag = (val == -1);
  else if (strequal(argv[0], "dec_=="))  flag = (val == 0);
  else if (strequal(argv[0], "dec_!="))  flag = (val != 0);
  else if (strequal(argv[0], "dec_>="))  flag = ( (val == 1) || (val == 0) );
  else if (strequal(argv[0], "dec_<="))  flag = ( (val == -1) || (val == 0) );
  else {
    Tcl_AppendResult(interp, "invalid command name: \"", argv[0], "\"",
                     CHARNULL);
    return TCL_ERROR;
  }

  Tcl_ResetResult(interp);
  if (flag) Tcl_AppendResult(interp, "1", CHARNULL);
  else      Tcl_AppendResult(interp, "0", CHARNULL);
  return TCL_OK;
}
/*****************************************************************************/
int Tcl_dec_format_Cmd(dummy, interp, argc, argv)
  ClientData dummy;           /* Not used. */
  Tcl_Interp *interp;         /* Current interpreter. */
  int argc;                   /* Number of arguments. */
  char **argv;                /* Argument strings. */
{
  dec_t unformatted;
  dec_t_string formatted_str;
  int val = 0, decimal_places = 0;
  char *msg_ptr = (char *) NULL, *ptr = (char *) NULL;

  if (argc != 3) {
    Tcl_AppendResult(interp, "wrong # args: should be \"", argv[0],
                     " <dec_value> <#_of_decimal_places>\"", CHARNULL);
    return TCL_ERROR;
  }
  val = deccvasc(argv[1], strlen(argv[1]), &unformatted);

  if (val != 0) {
    msg_ptr = FormatSqlcaMsg(val);
    Tcl_AppendResult(interp,"\n",argv[0], ": dec_value: ", msg_ptr,CHARNULL);
    return TCL_ERROR;
  }

  if (Tcl_GetInt(interp, argv[2], &decimal_places) != TCL_OK) return TCL_ERROR;

  /* (DEC_T_STR_LEN-4) need to leave room for at least null byte, sign, and 
  **  a 0. before any decimal places 
  */
  if (decimal_places >= DEC_T_STR_LEN - 4) {
    Tcl_AppendResult(interp, argv[0], ": too many decimal places specified",
                     CHARNULL);
    return TCL_ERROR;
  }
  formatted_str[0] = '\0';
  val = dectoasc(&unformatted, formatted_str, DEC_T_STR_LEN-1, decimal_places);

  if (val != 0) {
    msg_ptr = FormatSqlcaMsg(val);
    Tcl_AppendResult(interp, "\n", argv[0], ": format: ", msg_ptr, CHARNULL);
    return TCL_ERROR;
  }

  /* get rid of trailing spaces that dectoasc leaves */
  ptr = strchr(formatted_str, ' ');
  if (ptr != (char *) NULL) *ptr = '\0';

  Tcl_ResetResult(interp);
  Tcl_AppendResult(interp, formatted_str, CHARNULL);
  return TCL_OK;
}
