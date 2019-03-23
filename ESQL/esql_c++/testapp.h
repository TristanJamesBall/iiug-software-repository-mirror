/*
@(#)File:            $RCSfile: testapp.h,v $
@(#)Version:         $Revision: 1.4 $
@(#)Last changed:    $Date: 1998/08/17 21:42:59 $
@(#)Purpose:         Header for ESQL++ Test Application
@(#)Author:          J Leffler
@(#)Copyright:       (C) JLSS 1997-98
@(#)Product:         :PRODUCT:
*/

/*TABSTOP=4*/

#ifndef TESTAPP_H
#define TESTAPP_H

extern void const_tester(const char *);
extern void sqlerror(void);
extern int sql_select(char *);

#ifdef __cplusplus
extern "C"
#endif
int pure_c_function();

#endif	/* TESTAPP_H */
