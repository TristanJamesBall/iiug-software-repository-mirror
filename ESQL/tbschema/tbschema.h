/******************************************************************************
 *
 * NAME:     tbschema.h
 *           $Id: tbschema.h,v 1.3 1999/07/18 11:36:20 hugo Exp $
 *
 * PROJECT:  tbschema
 *
 * TASK:     Defines and function prototypes (official and non official)
 *
 */
#ifndef TBSCHEMA_H
#define TBSCHEMA_H

/* Calculates the DECIMAL & MONEY datatype minimum and maximum sizes    */
/* from the 'collength' column values stored in 'syscolumns'.           */

#define dcmax( size ) ( ( ( size ) >> 8 ) & 0x00ff )
#define dcmin( size ) ( ( size ) & 0x00ff )

#ifdef NEED_INFORMIX_PROTOTYPES
/*
 * official functions
 */
int sqlbreak(void);
void sqldetach(void);
void sqlexit(void);
int sqlstart(void);

/*
 * not official functions
 */
void _iqcdcl();
void _iqdcopen();
void _iqcftch();
void _iqclose();
void _iqexecute();
void _iqslct();
void _iqcddcl();
#endif /* NEED_INFORMIX_PROTOTYPES */

#endif /* TBSCHEMA_H */
