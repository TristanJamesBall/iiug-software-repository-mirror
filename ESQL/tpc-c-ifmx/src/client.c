#include <sqlhdr.h>
#include <sqliapi.h>
static const char _Cn34[] = "pi_payment_01";
static const char _Cn33[] = "pu_payment_04";
static const char _Cn32[] = "ps_payment_04";
static const char _Cn31[] = "pu_payment_03";
static const char _Cn30[] = "ps_payment_03";
static const char _Cn29[] = "pu_payment_02";
static const char _Cn28[] = "ps_payment_02";
static const char _Cn27[] = "pu_payment_01";
static const char _Cn26[] = "cur_ord_lines";
static const char _Cn25[] = "p_cur_ord_lines";
static const char _Cn24[] = "cur_ordenes";
static const char _Cn23[] = "p_cur_ordenes";
static const char _Cn22[] = "ps_tostat_02";
static const char _Cn21[] = "ps_payment_05";
static const char _Cn20[] = "c_porlast2";
static const char _Cn19[] = "pc_porlast2";
static const char _Cn18[] = "c_porlast";
static const char _Cn17[] = "pc_porlast";
static const char _Cn16[] = "ps_tostat_01";
static const char _Cn15[] = "pu_new_order_07";
static const char _Cn14[] = "pu_new_order_06";
static const char _Cn13[] = "ps_payment_01";
static const char _Cn12[] = "pu_new_order_05";
static const char _Cn11[] = "pi_new_order_03";
static const char _Cn10[] = "pu_new_order_04";
static const char _Cn9[] = "pu_new_order_03";
static const char _Cn8[] = "pu_new_order_02";
static const char _Cn7[] = "ps_new_order_04";
static const char _Cn6[] = "ps_new_order_03";
static const char _Cn5[] = "pi_new_order_02";
static const char _Cn4[] = "pi_new_order_01";
static const char _Cn3[] = "pu_new_order_01";
static const char _Cn2[] = "ps_new_order_02";
static const char _Cn1[] = "ps_new_order_01";
#line 1 "client.ec"
/*
 * TPCC-UVa Project: Open-source implementation of TPCC-v5
 *
 * clitrans.c: Remote Terminal Emulator
 *
 * Developed by
 *      Eduardo Hernandez Perdiguero
 *      Julio Alberto Hernandez Gonzalo
 * under the advise of Diego R. Llanos.
 *
 * Adapted for IBM Informix Dynamic Server by
 * Eric Vercelletto ( eric@vercelletto.com )
 * with the kind permission of Diego Llanos ( muchas gracias Diego! )
 *
 *
 * Information on how the software works and implementation details in:
 * "TPCC-UVa: An Open-Source implementation of the TPC-C Benchmark",
 * available at http://www.infor.uva.es/~diego/tpcc.html
 *
 * Specific information on the IBM Informix platform can be requested
 * to eric@vercelletto.com
 * Copyright (C) 2000-2006 Diego R. Llanos <diego@infor.uva.es>
 *
 * This program is free software; you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation; either version 2 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program; if not, write to the Free Software
 * Foundation, Inc., 675 Mass Ave, Cambridge, MA 02139, USA.
 *
 */

// "@(#)$Id: client.ec 85 2013-03-04 15:15:37Z  $:                                              last commit revision number"
// $Author: $:                                          last commit author

/********************************************************************\
|*         PROGRAMA EMULADOR DE TERMINAL REMOTO (ETR)	            *|
|* -----------------------------------------------------------------*|
|* Simulas las funciones de un usuario emulado. Realiza las funcnes *|
|* de terminal remoto. Genera transacciones, con sus datos          *|
|* correspondientes, y las envía al Monitor de Transacciones.       *|
|* Registra los tiempos de respuesta en un fichero de bitácora.     *|
|* ---------------------------------------------------------------- *|
|* El ETR se conecta con el MT mediante un mensaje de conexión      *|
|* pasándole la llave del semáforo y de la memoria compartida. A    *|
|* A continuación el ETR envía transacciones. El ETR se desconecta  *|
|* del MT mediante un mensaje de desconexión.                       *|
\********************************************************************/

/********************************************************************\
|* Header files.                                                    *|
\* ---------------------------------------------------------------- */
#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#include "../include/tpcc.h"
/********************************************************************/
/* 
 * EXEC SQL INCLUDE sqlca;		** IDS library **
 */
#line 65 "client.ec"

#line 65 "client.ec"
#line 1 "/opt/informix/frontend/csdk_450.FC2/incl/esql/sqlca.h"
/****************************************************************************
 *
 * Licensed Materials - Property of IBM and/or HCL
 *
 * IBM Informix Client-SDK
 * Copyright IBM Corporation 1997, 2008. All rights reserved.
 * (c) Copyright HCL Technologies Ltd. 2017.  All Rights Reserved.
 *
 *  Title:       sqlca.h
 *  Description: SQL Control Area
 *
 ***************************************************************************
 */

#ifndef SQLCA_INCL
#define SQLCA_INCL

#include "ifxtypes.h"

#ifdef __cplusplus
extern "C" {
#endif

typedef struct sqlca_s
    {
    int4 sqlcode;
#ifdef DB2CLI
    char sqlerrm[600]; /* error message parameters */
#else /* DB2CLI */
    char sqlerrm[72]; /* error message parameters */
#endif /* DB2CLI */
    char sqlerrp[8];
    int4 sqlerrd[6];
		    /* 0 - estimated number of rows returned */
		    /* 1 - serial value after insert or  ISAM error code */
		    /* 2 - number of rows processed */
		    /* 3 - estimated cost */
		    /* 4 - offset of the error into the SQL statement */
		    /* 5 - rowid after insert  */
#ifdef _FGL_
    char sqlawarn[8];
#else
    struct sqlcaw_s
	{
	char sqlwarn0; /* = W if any of sqlwarn[1-7] = W */
	char sqlwarn1; /* = W if any truncation occurred or
				database has transactions or
			        no privileges revoked */
	char sqlwarn2; /* = W if a null value returned or
				ANSI database */
	char sqlwarn3; /* = W if no. in select list != no. in into list or
				turbo backend or no privileges granted */
	char sqlwarn4; /* = W if no where clause on prepared update, delete or
				incompatible float format */
	char sqlwarn5; /* = W if non-ANSI statement */
	char sqlwarn6; /* = W if server is in data replication secondary mode */
	char sqlwarn7; /* = W if database locale is different from proc_locale
                          = W if backend XPS and if explain avoid_execute is set
                              (for select, insert, delete and update only)
			*/
	} sqlwarn;
#endif
    } ifx_sqlca_t;

/* NOTE: 4gl assumes that the sqlwarn structure can be defined as
 *	sqlawarn -- an 8 character string, because single-char
 *	variables are not recognized in 4gl.
 *
 * If this structure should change, the code generated by 4gl compiler
 *	must also change
 */

#define SQLNOTFOUND 100

#ifndef IFX_THREAD
#ifdef DB2CLI
#define sqlca ifmxsqlca
extern struct sqlca_s sqlca;
#else /* DB2CLI */
extern struct sqlca_s sqlca;
#endif /* DB2CLI */

#ifndef DRDAHELP
extern int4 SQLCODE;
#endif

extern char SQLSTATE[];
#else /* IFX_THREAD */
extern int4 * ifx_sqlcode(void);
extern struct sqlca_s * ifx_sqlca(void);
/* ifx_sqlstate() declared in sqlhdr.h */
#define SQLCODE (*(ifx_sqlcode()))
#define SQLSTATE ((char *)(ifx_sqlstate()))
#define sqlca (*(ifx_sqlca()))
#endif /* IFX_THREAD */

#ifdef __cplusplus
}
#endif

#endif /* SQLCA_INCL */

#line 102 "/opt/informix/frontend/csdk_450.FC2/incl/esql/sqlca.h"
#line 66 "client.ec"
/********************************************************************\
|* Constants declaration                                            *|
\* ---------------------------------------------------------------- */
/*                      Messages                                    */
#define MSGTRM 2		/*identificador de mensaje de trminal       */
#define CONECTAR 0		/*Connection terminal message identificator */
#define DESCONECTAR 1		/*Disconnection terminal message            */
/*Identificator                             */
#define NEW_ORDER 3		/*New-Order Transaction indentificator      */
#define PAYMENT 4		/*Payment Transaction identificator         */
#define ORDER_STATUS 5		/*Order-Status Transaction identificator    */
#define DELIVERY 6		/*Delivery transaction identificator        */
#define STOCK_LEVEL 7		/*Stock-Level transaction identificator     */
#define LLAVE_COLA 5		/*Key for the message queue                 */
/********************************************************************/
#define NUM_MAX_CLIENT 10 * NUM_MAX_ALM  /* número maximo de clientes */
#define NO_HAY_LINEAS 100 /* error de Informix 'no encontrado'      */

/*               Constants for the  vectores de estado                   */
/*Vector de estado para la selección de transacciones */
#define E_TRAN 0

/*Vectores de estado para la transacción New-Order */
#define E_NO_D_ID 1
#define E_NO_C_ID 2
#define E_NO_A_C_ID 3
#define E_NO_OL_CNT 4
#define E_NO_RBK 5
#define E_NO_OL_I_ID 6
#define E_NO_A_OL_I_ID 7
#define E_NO_LOCAL  8
#define E_NO_R_W 9
#define E_NO_OL_QUAN 10

/*Vectores de estado para la transacción Payment */
#define E_P_D_ID 11
#define E_P_SELEC 12
#define E_P_C_LAST 13
#define E_P_A_C_LAST 14
#define E_P_C_ID 15
#define E_P_A_C_ID 16
#define E_P_LOCAL 17
#define E_P_R_W 18
#define E_P_C_D_ID 19
#define E_P_H_AMOUNT 20

/*Vectores de estado para la transacción Order-Status */
#define E_OS_D_ID 21
#define E_OS_SELEC 22
#define E_OS_C_LAST 23
#define E_OS_A_C_LAST 24
#define E_OS_C_ID 25
#define E_OS_A_C_ID 26

/*Vectores de estado para la transacción Delivery */
#define E_D_O_CARR 27

/*Vectores de estado para la transacción Stock-Level */
#define E_SL_THR 28

/*Vectores de estado para los Tiempos de Pensar */
#define E_TP_NEW_ORDER 29	/*New-Order                           */
#define E_TP_PAYMENT 30		/*Payment                             */
#define E_TP_STOCK_LEVEL 31	/*Stock-Level                         */
#define E_TP_OSTATUS 32		/*Order-Status                        */
#define E_TP_DELIVERY 33	/*Delivery                            */

// prototypes
int double2int (double f) ;
int decimal (double f, int pos) ;
int aleat_int (int inicio, int fin) ;
int cad_alfa_num (int ini, int fin, char *cadena, char *estado1, char *estado2) ;
int cad_num (int tam, char *cadena, char *estado) ;
int nurand (int A, int x, int y, int C, char *estado1, char *estado2) ;
int buscar_n_vector (int *v, int tam, int num) ;
int es_entero (char *s) ;
int es_real (char *s) ;
int es_alfa (char *s) ;
void permutacion_int (int *v, int tam, char *estado) ;
void posicion_cartas (int *v, int tam, char *estado) ;
void insert_ord (int *v, int tam, int num) ;
void aleat_vect (int *v, int tam, int i, int f) ;
double aleat_dbl (double inicio, double fin) ;
double resta_tiempos (struct timeb *tAnt, struct timeb *tPost) ;
char * getfechahora (char *cad) ;
char * ctime_sin_salto (time_t * tiempo) ;
char * crea_clast (int num, char *cadena) ;
// end prototypes

/********************************************************************\
|* Global variables.                                                *|
\* ---------------------------------------------------------------- */
char VARDIR[256];
char EXECDIR[256];
char TPC_TEMPDIR[256];
int MAX_SQEXPLAIN;
int TPC_VERBOSE ;
char estado[50][32];		/*Vectores de apuntadores a vectores de estado */
char e_global[32];		/*Vector de estado genérico                    */
int prt_screen;                 /* do or do not print 'pantallas'              */
int C_C_LAST;			/*Variable para la generación de c_last        */
int C_C_ID;			/*Variable para la generación de c_id          */
int C_OL_I_ID;			/*Variable para la generación de c_ol_i_id     */
char entrada[20];		/*Cadena de caracteres para los datos generados */


struct mensaje men;		/*Estructura de mensaje que el ETR envía el MT  */

FILE *out;			/*Puntero para el fichero de salidas por pantalla */
FILE *flog;			/*Puntero al fichero de bitácora                */
FILE *fcons;			/*Puntero al fichero de constantes              */
int i;
int semid, shmid, colid;	/*Identificadores de memoria, semáforo y cola */
int cod_term;			/*Identificadoe de terminal                */
int tipo;			/*Tipo de mensaje                          */
int semilla;			/*Smilla para la generación de números     */
/*aleatorios                               */
int ol_cnt;			/*Número de artículos por orden                 */
int w_id, d_id;			/*Identificadores de almacén y de distrito      */
int art_remoto;			/*Número de artículos remotos                   */
int paym_remota;		/*Indicador de transacción payment remota       */
int clien_paym;			/*Indicador de modo de seleccion de cliente en  */
/* la transacción payment                       */
int clien_os;			/*Indicador de modo de seleccion de cliente en  */
/*la transacción order_status                   */
key_t llave;			/*Variable para almacenar llaves                */
int flag = 0;			/*Determina la permanencia en el bucle de       */
/*eleccion de transacciones                     */

FILE *f_tr_deli;  /* Fichero de tiempos de respuesta de la transacion delivery          */
FILE *f_res_deli; /* Fichero de resultado de la ejecucion de las transacciones delivery */
FILE *ferr;       /* Fichero de errores                                                 */
double NewOrderTransactions=0;
IFX_LAYOUT this_layout;

void read_bench_config () ;

/* ---------------------------------------------------------------- *\
|* Variables SQL COMPARTIDAS                                        *|
\* ---------------------------------------------------------------- */
/*
 * EXEC SQL BEGIN DECLARE SECTION;
 */
#line 206 "client.ec"
#line 207 "client.ec"
struct ifx_layout ly;
  char informixserver[32];
  char dbname[32];
  char uid[32];
  char pwd[32];
  char dbs_global[32];
  char dbs_d_warehouse[32];
  char dbs_i_warehouse[32];
  char dbs_d_item[32];
  char dbs_i_item[32];
  char dbs_d_stock[32];
  char dbs_i_stock[32];
  char dbs_d_district[32];
  char dbs_i_district[32];
  char dbs_d_customer[32];
  char dbs_i_customer[32];
  char dbs_d_history[32];
  char dbs_i_history[32];
  char dbs_d_oorder[32];
  char dbs_i_oorder[32];
  char dbs_d_order_line[32];
  char dbs_i_order_line[32];
  char dbs_d_new_order[32];
  char dbs_i_new_order[32];
  char connectstring[128];
int ifmxsession;
int tr_type;
int w_id;
  char w_name[11];
  char w_street_1[21];
  char w_street_2[21];
  char w_city[21];
  char w_state[3];
  char w_zip[10];
float w_tax;
double w_ytd;
int d_id;
int d_w_id;
  char d_name[11];
  char d_street_1[21];
  char d_street_2[21];
  char d_city[21];
  char d_state[3];
  char d_zip[10];
float d_tax;
double d_ytd;
int d_next_o_id;
int i_id;
int i_im_id;
  char i_name[25];
float i_price;
  char i_data[51];
int s_i_id;
int s_w_id;
int s_quantity;
  char s_dist_01[25];
  char s_dist_02[25];
  char s_dist_03[25];
  char s_dist_04[25];
  char s_dist_05[25];
  char s_dist_06[25];
  char s_dist_07[25];
  char s_dist_08[25];
  char s_dist_09[25];
  char s_dist_10[25];
double s_ytd;
int s_order_cnt;
int s_remote_cnt;
  char s_data[51];
int c_id;
int c_d_id;
int c_w_id;
  char c_first[17];
  char c_middle[3];
  char c_last[17];
  char c_street_1[21];
  char c_street_2[21];
  char c_city[21];
  char c_state[3];
  char c_zip[10];
  char c_phone[17];
  char c_since[21];
  char c_credit[3];
double c_credit_lim;
float c_discount;
double c_balance;
double c_ytd_payment;
int c_payment_cnt;
int c_delivery_cnt;
  char c_data[501];
  char c_new_data[501];
int o_id;
int o_d_id;
int o_w_id;
int o_c_id;
  char o_entry_d[21];
int o_carrier_id;
int o_ol_cnt;
int o_all_local;
int ol_o_id;
int ol_d_id;
int ol_w_id;
int ol_number;
int ol_i_id;
int ol_supply_w_id;
  char ol_delivery_d[21];
int ol_quantity;
float ol_amount;
  char ol_dist_info[25];
int h_c_id;
int h_c_d_id;
int h_c_w_id;
int h_d_id;
int h_w_id;
  char h_date[21];
double h_amount;
  char h_data[25];
int no_o_id;
int no_d_id;
int no_w_id;
int ol_cnt;
int threshold;
int lowstock;
  dtime_t timestamp = {4879};
/*
 * EXEC SQL END DECLARE SECTION;
 */
#line 349 "client.ec"



union tshm *shm;		/*estructura de mensaje de respuesta             */
int ncli ;

/*Este vector almacena los identificadores de semáforo y de memoria y*/
/*el puntero a esta, de cada ETR que se ha conectado al MT*/
struct tclientes
{
    int shmid;      /* Identificador de Memoria compartida con el Terminal*/
    int semid;      /* Semaphore set identifier */
    int ident;      /* Semaphore identifier (inside the set) */
    union tshm *shm;	/* Puntero a Memoria Compartida con el Teminal */
} clientela [NUM_MAX_CLIENT];

int aleat_tpensar (int media, char *estado)
{
    /* ---------------------------------------------- *\
    |* Función de cálculo del tiempo de pensar        *|
    |* ---------------------------------------------- *|
    |* Genera el tiempo de pensar del ETR según las   *|
    |* especificaciones de la cláusula 5.2.5.4 del    *|
    |* TPC-C                                          *|
    |* ---------------------------------------------- *|
    |* Parámetro media: media de la distribución      *|
    |* aleatória                                      *|
    |* Parámetro estado: vector de estado asignado a  *|
    |* la variable aleatória                          *|
    \* ---------------------------------------------- */


    double t;			/* tiempo de pensar                     */
    int result;

    setstate (estado);
    t = -log (((double) random ()) / RAND_MAX) * media;
    if (errno == ERANGE)
    {
        t = 10 * media;
    }
    if (t > 10 * media)
    {
        t = 10 * media;
    }
    result = (int) lrint (t);
    //  printf("----- Este cliente dormira %lf, esto, %i, segundos\n",
    //  t, lrint(t));

    return (result);
}

void genera_datos_new_order (int w, struct tnew_order_men *new_order)
{
    /* ---------------------------------------------- *\
    |* Función de generación de datos de transacción  *|
    |* New-Order                                      *|
    |* ---------------------------------------------- *|
    |* Genera los datos de transacción según la       *|
    |* cláusula 2.4 del TPC-C                         *|
    |* ---------------------------------------------- *|
    |* Parámetro w: numero de almacenes.              *|
    |* Parámetro new_order: puntero a la estructura   *|
    |* de mensaje donde se almacenan los datos        *|
    |* generados.                                     *|
    \* ---------------------------------------------- */

    int i, x, y, rbk;		/*variables auxiliares            */

    new_order->w_id = w_id;	/*almecén del terminal    */

    setstate (estado[E_NO_D_ID]);	/*se fija el estado para la generación de no_d_id */

    art_remoto = 0;		/*se inicializa el número de artículos remotos */

    /* Seleccion del distrito */
    do
    {
        sprintf (entrada, "%d\n", aleat_int (1, 10));
    }
    while (!es_entero (entrada));	/*Validación de dato generado */

    sscanf (entrada, "%d\n", &new_order->d_id);	/*se escribe el dato generado en la estructura de mensaje */

    /* Seleccion del cliente */
    do
    {
        sprintf (entrada, "%d\n",
                 nurand (1023, 1, NUM_CLIENT, C_C_ID, estado[E_NO_C_ID],
                         estado[E_NO_A_C_ID]));
    }
    while (!es_entero (entrada));	/*Validación de dato generado */
    sscanf (entrada, "%d\n", &new_order->c_id);

    /*Generación del número de artículos para la orden*/
    setstate (estado[E_NO_OL_CNT]);
    ol_cnt = (int) aleat_int (5, 15);

    /*Se ponen a cero los flag que indican le presencia de artículos en el vector*/
    for (i = 0; i < 15; i++)
        new_order->item[i].flag = 0;

    /*Generación de datos de cada artículo*/
    for (i = 0; i < ol_cnt; i++)
    {

        /*Se decide si el artículo ha de inválido en el 1% de los casos */
        setstate (estado[E_NO_RBK]);
        rbk = (int) aleat_int (1, 100);
        new_order->item[i].flag = 1;	/*presencia de artículo */
        if (i == ol_cnt - 1)
        {
            /*si es el último artículo se mira si es inválido */
            if (rbk == 20)
            {
                /*artículo no usado */
                do
                {
                    sprintf (entrada, "%d\n", ART_UNUSED);
                }
                while (!es_entero (entrada));	/*se comprueba el dato */
                sscanf (entrada, "%d\n", &new_order->item[i].ol_i_id);
            }
            else
            {
                /*artículo válido */
                do
                {
                    /*se genera el número de artículo */
                    sprintf (entrada, "%d\n",
                             nurand (8191, 1, NUM_ART, C_OL_I_ID,
                                     estado[E_NO_OL_I_ID],
                                     estado[E_NO_A_OL_I_ID]));
                }
                while (!es_entero (entrada));	/*se comprueba el dato */
                sscanf (entrada, "%d\n", &new_order->item[i].ol_i_id);
            }
        }
        else
        {
            /*no es el último artículo de la orden */
            do
            {
                /*Se genera el número del artículo */
                sprintf (entrada, "%d\n",
                         nurand (8191, 1, NUM_ART, C_OL_I_ID,
                                 estado[E_NO_OL_I_ID],
                                 estado[E_NO_A_OL_I_ID]));
            }
            while (!es_entero (entrada));	/*Se valida el número generado */
            sscanf (entrada, "%d\n", &new_order->item[i].ol_i_id);	/*Se escribe el dato */
        }

        /*Selección de ol_supply_w_id: 99% local; 1% remoto */
        if (w != 1)
        {
            /*si hay mas de un almacén */
            setstate (estado[E_NO_LOCAL]);
            x = (int) aleat_int (1, 100);
            if (x > 1)
            {
                /*almacén local */
                do
                {
                    sprintf (entrada, "%d\n", w_id);	/*se genera el dato */
                }
                while (!es_entero (entrada));	/*se valida el dato */
                /*Se escribe el dato */
                sscanf (entrada, "%d\n", &new_order->item[i].ol_supply_w_id);
            }
            else
            {
                /*almacén remoto */
                /*Se selecciona uno de los almacenes restantes */
                setstate (estado[E_NO_R_W]);
                y = (int) aleat_int (1, w - 1);
                if (y == w_id)
                    y = w;
                do
                {
                    sprintf (entrada, "%d\n", y);
                }
                while (!es_entero (entrada));
                sscanf (entrada, "%d\n", &new_order->item[i].ol_supply_w_id);
                art_remoto++;	/*incrementamos el recuento de artículos remotos */
            }
        }
        else
        {
            /*sólo hay un almacén */
            do
            {
                sprintf (entrada, "%d\n", 1);
            }
            while (!es_entero (entrada));
            sscanf (entrada, "%d\n", &new_order->item[i].ol_supply_w_id);	/*Se escribe el dato */
        }

        /*Generación de ol_quantity */
        setstate (estado[E_NO_OL_QUAN]);
        do
        {
            sprintf (entrada, "%d\n", aleat_int (1, 10));	/*Se genera el dato */
        }
        while (!es_entero (entrada));	/*Se comprueba el dato */
        sscanf (entrada, "%d\n", &new_order->item[i].ol_quantity);	/*Se escribe el dato */
    }				/*de for */
}				/*de genera_datos_new_order */

void genera_datos_payment (int w, struct tpayment_men *payment)
{
    /* ---------------------------------------------- *\
    |* Función de generación de datos de transacción  *|
    |* Payment                                        *|
    |* ---------------------------------------------- *|
    |* Genera los datos de transacción según la       *|
    |* cláusula 2.5 del TPC-C                         *|
    |* ---------------------------------------------- *|
    |* Parámetro w: numero de almacenes.              *|
    |* Parámetro payment: puntero a la estructura     *|
    |* de mensaje donde se almacenan los datos        *|
    |* generados.                                     *|
    \* ---------------------------------------------- */

    int i, x, y;			/*variables auxiliares                 */
    char cad[20];


    payment->w_id = w_id;
    paym_remota = 0;
    clien_paym = 0;

    /* Seleccion del distrito */
    setstate (estado[E_P_D_ID]);
    do
    {
        sprintf (entrada, "%d\n", aleat_int (1, 10));
    }
    while (!es_entero (entrada));
    sscanf (entrada, "%d\n", &payment->d_id);

    /*Se determina si el cliente se selecciona por c_last o por c_id*/
    setstate (estado[E_P_SELEC]);
    x = aleat_int (1, 100);
    if (x <= 60)
    {
        /*se selecciona por C_LAST */
        do
        {
            /* se genera c_last */
            crea_clast (nurand
                        (255, 0, MAX_C_LAST, C_C_LAST, estado[E_P_C_LAST],
                         estado[E_P_A_C_LAST]), cad);
            sprintf (entrada, "%s\n", cad);
        }
        while (!es_alfa (entrada));
        sscanf (entrada, "%s\n", payment->c_last);
        payment->c_id = 0;	/*se indica que se ha seleccionado por c_last */
    }				/*de if */
    else
    {
        /*se selecciona por C_ID */
        do
        {
            /*Se selecciona por c_id */
            sprintf (entrada, "%d\n",
                     nurand (255, 0, NUM_CLIENT, C_C_ID, estado[E_P_C_ID],
                             estado[E_P_A_C_ID]));
        }
        while (!es_entero (entrada));
        sscanf (entrada, "%d\n", &payment->c_id);
        payment->c_last[0] = '\0';	/*Se indica que se ha seleccionado por c_id */
        clien_paym = 1;		/*Se indica que la transacción se ha seleccionado por c_id */
    }				/*de else */

    /*Se determina si la transacción es local o remota*/
    setstate (estado[E_P_LOCAL]);
    x = aleat_int (1, 100);
    if (x <= 85)
    {
        /*almacén local */
        do
        {
            sprintf (entrada, "%d\n", payment->w_id);
        }
        while (!es_entero (entrada));
        sscanf (entrada, "%d\n", &payment->c_w_id);
        do
        {
            sprintf (entrada, "%d\n", payment->d_id);
        }
        while (!es_entero (entrada));
        sscanf (entrada, "%d\n", &payment->c_d_id);
    }
    else
    {
        /*almacén remoto */
        if (w > 1)
        {
            /*Si hay mas de un almacén se selecciona uno de los restantes */
            setstate (estado[E_P_R_W]);
            x = (int) aleat_int (1, w - 1);
            if (x == w_id)
                x = w;
            paym_remota = 1;
        }
        else
            x = 1;			/*Si sólo hay un almacén se asigna el primero */

        /*almacén del cliente */
        do
        {
            sprintf (entrada, "%d\n", x);
        }
        while (!es_entero (entrada));
        sscanf (entrada, "%d\n", &payment->c_w_id);

        /*distrito del cliente */
        setstate (estado[E_P_C_D_ID]);
        do
        {
            sprintf (entrada, "%d\n", aleat_int (1, 10));
        }
        while (!es_entero (entrada));
        sscanf (entrada, "%d\n", &payment->c_d_id);
    }				/*de else */

    /*Generación de h_amount*/
    setstate (estado[E_P_H_AMOUNT]);
    do
    {
        sprintf (entrada, "%4.2lf\n", aleat_dbl (1, 5000));	/*Se genera el dato */
    }
    while (!es_real (entrada));	/*se valida el dato */
    sscanf (entrada, "%lf\n", &payment->h_amount);	/*se escribe el dato */
}				/*de genera_datos_payment */

void genera_datos_order_status (int w, struct torder_status_men *ostatus)
{

    /* ---------------------------------------------- *\
    |* Función de generación de datos de transacción  *|
    |* Order-Status                                   *|
    |* ---------------------------------------------- *|
    |* Genera los datos de transacción según la       *|
    |* cláusula 2.6 del TPC-C                         *|
    |* ---------------------------------------------- *|
    |* Parámetro w: numero de almacenes.              *|
    |* Parámetro ostatus: puntero a la estructura     *|
    |* de mensaje donde se almacenan los datos        *|
    |* generados.                                     *|
    \* ---------------------------------------------- */

    int x;			/*variable auxiliar */
    char cad[20];

    clien_os = 0;			/*al modo de selección de cliente se inicializa a 0 */
    ostatus->w_id = w_id;		/*se asigna el terminal del cliente */
    /*Se genera el número de distrito*/
    setstate (estado[E_OS_D_ID]);
    do
    {
        sprintf (entrada, "%d\n", aleat_int (1, 10));	/*se genera el dato */
    }
    while (!es_entero (entrada));	/*se comprueba el dato */
    sscanf (entrada, "%d\n", &ostatus->d_id);	/*se escribe el dato */

    /*Se determina si el cliente se selecciona por c_last o por c_id*/
    setstate (estado[E_OS_SELEC]);
    x = aleat_int (1, 100);
    if (x <= 60)
    {
        /*selección de cliente por c_last */
        do
        {
            /*Se genera c_last */
            crea_clast (nurand
                        (255, 0, MAX_C_LAST, C_C_LAST, estado[E_OS_C_LAST],
                         estado[E_OS_A_C_LAST]), cad);
            sprintf (entrada, "%s\n", cad);
        }
        while (!es_alfa (entrada));	/*se comprueba el dato */
        sscanf (entrada, "%s\n", ostatus->c_last);	/*se escribe el dato */
        ostatus->c_id = 0;
    }
    else
    {
        /*selección de cliente por c_id */
        do
        {
            /*se genera c_id */
            sprintf (entrada, "%d\n",
                     nurand (255, 0, NUM_CLIENT, C_C_ID, estado[E_OS_C_ID],
                             estado[E_OS_A_C_ID]));
        }
        while (!es_entero (entrada));	/*se comprueba el dato */
        sscanf (entrada, "%d\n", &ostatus->c_id);	/*se escribe el dato */
        clien_os = 1;		/*se indica que se ha seleccionado por c_id */
    }				/*de else */
}				/*de genera_datos_order_status */

void genera_datos_stock_level (int w, struct tstock_level_men *stock_level)
{
    /* ---------------------------------------------- *\
    |* Función de generación de datos de transacción  *|
    |* Stock-Level                                    *|
    |* ---------------------------------------------- *|
    |* Genera los datos de transacción según la       *|
    |* cláusula 2.8 del TPC-C                         *|
    |* ---------------------------------------------- *|
    |* Parámetro w: numero de almacenes.              *|
    |* Parámetro stock_level: puntero a la estructura *|
    |* de mensaje donde se almacenan los datos        *|
    |* generados.                                     *|
    \* ---------------------------------------------- */

    stock_level->w_id = w_id;	/*almacén del terminal */
    stock_level->d_id = d_id;	/*distrito del terminal */

    /*se genera el umbral*/
    setstate (estado[E_SL_THR]);
    do
    {
        sprintf (entrada, "%d\n", aleat_int (10, 20));	/*se genera el dato */
    }
    while (!es_entero (entrada));	/*se comprueba el dato */
    sscanf (entrada, "%d\n", &stock_level->threshold);	/*se escribe el dato */
}				/*de genera_datos_stock_level */

void genera_datos_delivery (int w, struct tdelivery_men *delivery)
{
    /* ---------------------------------------------- *\
    |* Función de generación de datos de transacción  *|
    |* Delivery                                       *|
    |* ---------------------------------------------- *|
    |* Genera los datos de transacción según la       *|
    |* cláusula 2.7 del TPC-C                         *|
    |* ---------------------------------------------- *|
    |* Parámetro w: numero de almacenes.              *|
    |* Parámetro delivery: puntero a la estructura    *|
    |* de mensaje donde se almacenan los datos        *|
    |* generados.                                     *|
    \* ---------------------------------------------- */

    delivery->w_id = w_id;	/*almacén del terminal  */
    delivery->d_id = d_id;	/*distrito del terminal */

    /*Se genera o_carrier_id*/
    setstate (estado[E_D_O_CARR]);
    do
    {
        sprintf (entrada, "%d\n", aleat_int (1, 10));	/*se genera el dato */
    }
    while (!es_entero (entrada));	/*se comprueba el dato */
    sscanf (entrada, "%d\n", &delivery->o_carrier_id);	/*se escribe el dato */
}				/*de genera_datos_delivery */

void pant_new_order_pet ()
{
    /* ---------------------------------------------- *\
    |* Función que muentra la pantalla de petición de *|
    |* datos de la transacción New-Order, según la    *|
    |* cáusula 2.4 del TPC-C.                         *|
    \* ---------------------------------------------- */

    int i;
    fprintf (out, "%33cNew Order\n", 32);
    fprintf (out,
             "Warehouse: %4d   District: ##%24cDate: YYYY-MM-DD hh:mm:ss\n",
             w_id, 32);
    fprintf (out,
             "Customer:  ####   Name: ----------------   Credit: --   %Disc: --,--\n");
    fprintf (out,
             "Order Number: --------  Number of Lines: --%8cW_tax: --,--   D_tax: --,--\n\n",
             32);
    fprintf (out,
             " Supp_W  Item_Id  Item Name%17cQty  Stock  B/G   Price    Amount\n",
             32);
    for (i = 0; i < 15; i++)
        fprintf (out,
                 "  ####   ######   ------------------------  ##    ---    -    ---,--E  ----,--E\n");
    fprintf (out,
             "Execution Status: ------------------------%20cTotal:  -----,--E\n",
             32);
    fprintf (out,
             "Select next transaction type: N (New Order), P (Payment), S (Order Status),\n");
    fprintf (out,
             "                              D (Delivery), L (Stock Level). SELECTION:  N\n");

}


void pant_new_order_muest (struct tnew_order_men *new_order)
{
    /* ---------------------------------------------- *\
    |* Función que muestra la pantalla de muestra de  *|
    |* de datos generados de la transacción New-Order,*|
    |* según la cláusula 2.4 del TPC-C                *|
    |* ---------------------------------------------- *|
    |* Parámetro new_order: puntero a la estructura de*|
    |* datos de transacción generados                 *|
    \* ---------------------------------------------- */

    int i;

    fprintf (out, "%33cNew Order\n", 32);
    fprintf (out,
             "Warehouse: %4d   District: %2d%24cDate: YYYY-MM-DD hh:mm:ss\n",
             new_order->w_id, new_order->d_id, 32);
    fprintf (out,
             "Customer:  %4d   Name: ----------------   Credit: --   %Disc: --.--\n",
             new_order->c_id);
    fprintf (out,
             "Order Number: --------  Number of Lines: --%8cW_tax: --,--   D_tax: --,--\n\n",
             32);
    fprintf (out,
             " Supp_W  Item_Id  Item Name%17cQty  Stock  B/G   Price    Amount\n",
             32);
    for (i = 0; i < 15; i++)
    {
        if (new_order->item[i].flag == 1)
            fprintf (out,
                     "  %4d   %6d   ------------------------  %2d    ---    -    ---,--E  ----,--E\n",
                     new_order->item[i].ol_supply_w_id,
                     new_order->item[i].ol_i_id, new_order->item[i].ol_quantity);
        else
            fprintf (out, "\n");
    }
    fprintf (out,
             "Execution Status: ------------------------%20cTotal:  -----,--E\n",
             32);
    fprintf (out,
             "Select next transaction type: N (New Order), P (Payment), S (Order Status),\n");
    fprintf (out,
             "                              D (Delivery), L (Stock Level). SELECTION:  N\n");
}



void pant_new_order_menu (struct tnew_order_men *new_order)
{
    /* ---------------------------------------------- *\
    |* Función que muestra la pantalla de resultados  *|
    |* de la transacción New-Order, y muestra el menú *|
    |* de selección de la siguiente transacción, según*|
    |* la cláusula 2.4 del TPC-C.                     *|
    |* ---------------------------------------------- *|
    |* La función lee de la memoria compartida los    *|
    |* los resultados de la transacción               *|
    |* ---------------------------------------------- *|
    |* Parámetro new_order: puntero a la estructura de*|
    |* datos de transacción generados                 *|
    \* ---------------------------------------------- */

    int i;

    if (shm->new_order.ctl == 0)
    {
        fprintf (out, "%33cNew Order\n", 32);
        fprintf (out, "Warehouse: %4d   District: %2d%24cDate: %s\n",
                 new_order->w_id, new_order->d_id, 32,
                 shm->new_order.o_entry_d);
        fprintf (out,
                 "Customer:  %4d   Name: %16s   Credit: %s   %Disc: %#2d,%-2d\n",
                 new_order->c_id, shm->new_order.c_last,
                 shm->new_order.c_credit,
                 double2int (shm->new_order.c_discount),
                 decimal (shm->new_order.c_discount, 2));
        fprintf (out,
                 "Order Number: %8d  Number of Lines: %2d%8cW_tax: %#2d,%-2d   D_tax: %#2d,%-2d\n\n",
                 shm->new_order.o_id, shm->new_order.o_ol_cnt, 32,
                 double2int (shm->new_order.w_tax),
                 decimal (shm->new_order.w_tax, 2),
                 double2int (shm->new_order.d_tax),
                 decimal (shm->new_order.d_tax, 2));
        fprintf (out,
                 " Supp_W  Item_Id  Item Name%17cQty  Stock  B/G   Price    Amount\n",
                 32);

        /*Para cada uno de los ol_cnt artículos */
        for (i = 0; i < 15; i++)
        {
            if (new_order->item[i].flag == 1)
                fprintf (out,
                         "  %4d   %6d   %-24s  %2d    %3d    %c    %#3d,%-2dE  %#4d,%-2dE\n",
                         new_order->item[i].ol_supply_w_id,
                         new_order->item[i].ol_i_id,
                         shm->new_order.item[i].i_name,
                         new_order->item[i].ol_quantity,
                         shm->new_order.item[i].s_quantity,
                         shm->new_order.item[i].b_g,
                         double2int (shm->new_order.item[i].i_price),
                         decimal (shm->new_order.item[i].i_price, 2),
                         double2int (shm->new_order.item[i].ol_amount),
                         decimal (shm->new_order.item[i].ol_amount, 2));
            else
                fprintf (out, "\n");
        }
        fprintf (out,
                 "Execution Status: TRANSACTION COMMITED    %20cTotal:  %#5d,%-2dE\n",
                 32, double2int (shm->new_order.total_amount),
                 decimal (shm->new_order.total_amount, 2));
        fprintf (out,
                 "Select next transaction type: N (New Order), P (Payment), S (Order Status),\n");
        fprintf (out,
                 "                              D (Delivery), L (Stock Level). SELECTION:  _\n");
    }
    else
    {
        fprintf (out, "%33cNew Order\n", 32);
        fprintf (out,
                 "Warehouse: %4d   District: %2d%24cDate: YYYY-MM-DD hh:mm:ss\n",
                 new_order->w_id, new_order->d_id, 32);
        fprintf (out,
                 "Customer:  %4d   Name: %16s   Credit: %s   %Disc: --.--\n",
                 new_order->c_id, shm->new_order.c_last,
                 shm->new_order.c_credit);
        fprintf (out,
                 "Order Number: %8d  Number of Lines: --%8cW_tax: --,--   D_tax: --,--\n\n",
                 shm->new_order.o_id, 32);
        fprintf (out,
                 " Supp_W  Item_Id  Item Name%17cQty  Stock  B/G   Price    Amount\n",
                 32);
        for (i = 0; i < 15; i++)
        {
            if (new_order->item[i].flag == 1)
                fprintf (out,
                         "  %4d   %6d   ------------------------  %2d    ---    -    ---,--E  ----,--E\n",
                         new_order->item[i].ol_supply_w_id,
                         new_order->item[i].ol_i_id,
                         new_order->item[i].ol_quantity);
            else
                fprintf (out, "\n");
        }
        fprintf (out,
                 "Execution Status: ITEM NUMBER IS NO VALID %20cTotal:  -----,--E\n",
                 32);
        fprintf (out,
                 "Select next transaction type: N (New Order), P (Payment), S (Order Status),\n");
        fprintf (out,
                 "                              D (Delivery), L (Stock Level). SELECTION:  _\n");
    }				/*de else */

}

void pant_payment_pet ()
{
    /* ---------------------------------------------- *\
    |* Función que muentra la pantalla de petición de *|
    |* datos de la transacción Payment, según la      *|
    |* cáusula 2.5 del TPC-C.                         *|
    \* ---------------------------------------------- */
    fprintf (out, "%35cPayment\n", 32);
    fprintf (out, "Date: YYYY-MM-DD hh:mm:ss\n\n");
    fprintf (out, "Warehouse: %4d%21cDistrict: ##\n", w_id, 32);
    fprintf (out, "--------------------%21c--------------------\n", 32);
    fprintf (out, "--------------------%21c--------------------\n", 32);
    fprintf (out,
             "-------------------- -- ----------%7c-------------------- -- ----------\n\n",
             32);
    fprintf (out, "Customer: ####  Cust-Warehouse: ####  Cust-District: ##\n");
    fprintf (out,
             "Name:   ---------------- -- ################%5cSince:  YYYY-MM-DD\n",
             32);
    fprintf (out, "        --------------------%21cCredit: --\n", 32);
    fprintf (out, "        --------------------%21c%Disc: --,--\n", 32);
    fprintf (out,
             "        -------------------- -- ----------%7cPhone: -------------------\n\n",
             32);
    fprintf (out,
             "Amount Paid:%10c ####,##E      New-Cust-Balance: -----------,--E\n",
             32);
    fprintf (out, "Credit Limit:   ----------,--E\n\n");
    fprintf (out,
             "Cust-Data: --------------------------------------------------\n");
    fprintf (out, "%11c--------------------------------------------------\n",
             32);
    fprintf (out, "%11c--------------------------------------------------\n",
             32);
    fprintf (out, "%11c--------------------------------------------------\n\n",
             32);
    fprintf (out,
             "Select next transaction type: N (New Order), P (Payment), S (Order Status),\n");
    fprintf (out,
             "                              D (Delivery), L (Stock Level). SELECTION:  P\n");
}

void pant_payment_muest (struct tpayment_men *payment)
{
    /* ---------------------------------------------- *\
    |* Función que muestra la pantalla de muestra de  *|
    |* de datos generados de la transacción Payment,  *|
    |* según la cláusula 2.5 del TPC-C.               *|
    |* ---------------------------------------------- *|
    |* Parámetro payment: puntero a la estructura de  *|
    |* datos de transacción generados.                *|
    \* ---------------------------------------------- */
    fprintf (out, "%35cPayment\n", 32);
    fprintf (out, "Date: YYYY-MM-DD hh:mm:ss\n\n");
    fprintf (out, "Warehouse: %4d%21cDistrict: %2d\n", payment->w_id, 32,
             payment->d_id);
    fprintf (out, "--------------------%21c--------------------\n", 32);
    fprintf (out, "--------------------%21c--------------------\n", 32);
    fprintf (out,
             "-------------------- -- ----------%7c-------------------- -- ----------\n\n",
             32);
    if (payment->c_id == 0)
    {
        fprintf (out,
                 "Customer: ####  Cust-Warehouse: %4d  Cust-District: %2d\n",
                 payment->c_w_id, payment->c_d_id);
        fprintf (out,
                 "Name:   ---------------- -- %-16s%5cSince:  YYYY-MM-DD\n",
                 payment->c_last, 32);
    }
    else
    {
        fprintf (out,
                 "Customer: %4d  Cust-Warehouse: %4d  Cust-District: %2d\n",
                 payment->c_id, payment->c_w_id, payment->c_d_id);
        fprintf (out,
                 "Name:   ---------------- -- ################%5cSince:  YYYY-MM-DD\n",
                 32);
    }

    fprintf (out, "        --------------------%21cCredit: --\n", 32);
    fprintf (out, "        --------------------%21c%Disc:  --,--\n", 32);
    fprintf (out,
             "        -------------------- -- ----------%7cPhone:  -------------------\n\n",
             32);
    fprintf (out,
             "Amount Paid:%11c%#4d,%-2dE      New-Cust-Balance: -----------,--E\n",
             32, double2int (payment->h_amount), decimal (payment->h_amount,
                     2));
    fprintf (out, "Credit Limit:   ----------,--E\n\n");
    fprintf (out,
             "Cust-Data: --------------------------------------------------\n");
    fprintf (out, "%11c--------------------------------------------------\n",
             32);
    fprintf (out, "%11c--------------------------------------------------\n",
             32);
    fprintf (out, "%11c--------------------------------------------------\n\n",
             32);
    fprintf (out,
             "Select next transaction type: N (New Order), P (Payment), S (Order Status),\n");
    fprintf (out,
             "                              D (Delivery), L (Stock Level). SELECTION:  P\n");
}


void pant_payment_menu (struct tpayment_men *payment)
{
    /* ---------------------------------------------- *\
    |* Función que muestra la pantalla de resultados  *|
    |* de la transacción New-Order, y muestra el menú *|
    |* de selección de la siguiente transacción, según*|
    |* la cláusula 2.5 del TPC-C.                     *|
    |* ---------------------------------------------- *|
    |* La función lee de la memoria compartida los    *|
    |* los resultados de la transacción.              *|
    |* ---------------------------------------------- *|
    |* Parámetro payment: puntero a la estructura de  *|
    |* datos de transacción generados                 *|
    \* ---------------------------------------------- */
    int i, l;
    fprintf (out, "%35cPayment\n", 32);
    fprintf (out, "Date: %s\n\n", shm->payment.h_date);
    fprintf (out, "Warehouse: %4d%21cDistrict: %2d\n", payment->w_id, 32,
             payment->d_id);
    fprintf (out, "%-20s%21c%-20s\n", shm->payment.w_street_1, 32,
             shm->payment.d_street_1);
    fprintf (out, "%-20s%21c%-20s\n", shm->payment.w_street_2, 32,
             shm->payment.d_street_2);
    fprintf (out, "%-20s %2s %.5s-%4s%7c%-20s %2s %.5s-%4s\n\n",
             shm->payment.w_city, shm->payment.w_state, shm->payment.w_zip,
             &(shm->payment.w_zip[5]), 32, shm->payment.d_city,
             shm->payment.d_state, shm->payment.d_zip,
             &(shm->payment.d_zip[5]));
    if (payment->c_id == 0)
    {
        fprintf (out,
                 "Customer: %4d  Cust-Warehouse: %4d  Cust-District: %2d\n",
                 shm->payment.c_id, payment->c_w_id, payment->c_d_id);
        fprintf (out, "Name:   %16s %s %-16s%5cSince:  %.10s\n",
                 shm->payment.c_first, shm->payment.c_middle,
                 shm->payment.c_last, 32, shm->payment.c_since);
    }
    else
    {
        fprintf (out,
                 "Customer: %4d  Cust-Warehouse: %4d  Cust-District: %2d\n",
                 payment->c_id, payment->c_w_id, payment->c_d_id);
        fprintf (out, "Name:   %16s %2s %-16s%5cSince:  %.10s\n",
                 shm->payment.c_first, shm->payment.c_middle,
                 shm->payment.c_last, 32, shm->payment.c_since);
    }
    fprintf (out, "        %-20s%21cCredit: %2s\n", shm->payment.c_street_1, 32,
             shm->payment.c_credit);
    fprintf (out, "        %-20s%21c%Disc:  %#2d,%-2d\n",
             shm->payment.c_street_2, 32, double2int (shm->payment.c_discount),
             decimal (shm->payment.c_discount, 2));

    // New for version 1.2.3: Incorrect number of descriptors in fprintf().
    // fprintf(out, "        %-20s %s %.3s-%.4s%7cPhone:  %.6s-%.3s-%.3s-%.4s\n\n"
    fprintf (out, "        %-20s %s %.3s-%.4s%7cPhone:  %.6s-%.3s-%.4s\n\n",
             shm->payment.c_city, shm->payment.c_state, shm->payment.c_zip,
             &(shm->payment.c_zip[5]), 32, shm->payment.c_phone,
             &(shm->payment.c_phone[6]), &(shm->payment.c_phone[9]));

    fprintf (out,
             "Amount Paid:%11c%#4d,%-2dE       New-Cust-Balance: %#10d,%-2dE\n",
             32, double2int (payment->h_amount), decimal (payment->h_amount, 2),
             double2int (shm->payment.c_balance),
             decimal (shm->payment.c_balance, 2));

    fprintf (out, "Credit Limit:   %#10d,%-2dE\n\n",
             double2int (shm->payment.c_credit_lim),
             decimal (shm->payment.c_credit_lim, 2));

    fprintf (out, "Cust-Data: ");
    i = 0;
    l = 0;
    while ((shm->payment.c_data[i] != '\0') && (i < 200))
    {
        if (((i + 1) % 50) == 0)
        {
            fprintf (out, "%c\n           ", shm->payment.c_data[i]);
            i++;
            l++;
        }
        else
        {
            fprintf (out, "%c", shm->payment.c_data[i]);
            i++;
        }
    }				/*de while */
    for (; l < 5; l++)
        fprintf (out, "\n");

    fprintf (out,
             "Select next transaction type: N (New Order), P (Payment), S (Order Status),\n");
    fprintf (out,
             "                              D (Delivery), L (Stock Level). SELECTION:  _\n");
}

void pant_ostatus_pet ()
{
    /* ---------------------------------------------- *\
    |* Función que muentra la pantalla de petición de *|
    |* datos de la transacción Order-Status, según la *|
    |* cáusula 2.6 del TPC-C.                         *|
    \* ---------------------------------------------- */

    int i;

    fprintf (out, "%34cOrder-Status\n", 32);
    fprintf (out, "Warehouse: %4d   District: ##\n", w_id);
    fprintf (out,
             "Customer: ####   Name: ---------------- -- ################\n");
    fprintf (out, "Cust-Balance: ------,--E\n\n");
    fprintf (out,
             "Order-Number: --------   Entry-Date: YYYY-MM-DD hh:mm:ss   Carrier-Number: --\n");
    fprintf (out,
             "Supply_W     Item_Id    Qty     Amount      Delivery_Date\n");
    for (i = 0; i < 15; i++)
        fprintf (out,
                 "  ----       ------     --     -----.--E       YYYY-MM-DD\n",
                 32);
    fprintf (out,
             "Select next transaction type: N (New Order), P (Payment), S (Order Status),\n");
    fprintf (out,
             "                              D (Delivery), L (Stock Level). SELECTION:  S\n");
}

void pant_ostatus_muest (struct torder_status_men *ostatus)
{
    /* ---------------------------------------------- *\
    |* Función que muestra la pantalla de muestra de  *|
    |* de datos generados de la transacción           *|
    |* Order-Status según la cláusula 2.6 del TPC-C.  *|
    |* ---------------------------------------------- *|
    |* Parámetro ostatus: puntero a la estructura de  *|
    |* datos de transacción generados.                *|
    \* ---------------------------------------------- */

    int i;

    fprintf (out, "%34cOrder-Status\n", 32);
    fprintf (out, "Warehouse: %4d   District: %2d\n", ostatus->w_id,
             ostatus->d_id);
    if (ostatus->c_id == 0)
        fprintf (out, "Customer: ####   Name: ---------------- -- %-16s\n",
                 ostatus->c_last);
    else
        fprintf (out,
                 "Customer: %4d   Name: ---------------- -- ################\n",
                 ostatus->c_id);
    fprintf (out, "Cust-Balance: ------,--E\n\n");
    fprintf (out,
             "Order-Number: --------   Entry-Date: YYYY-MM-DD hh:mm:ss   Carrier-Number: --\n");
    fprintf (out,
             "Supply_W     Item_Id    Qty     Amount      Delivery_Date\n");
    for (i = 0; i < 15; i++)
        fprintf (out,
                 "  ----       ------     --     -----.--E       YYYY-MM-DD\n",
                 32);
    fprintf (out,
             "Select next transaction type: N (New Order), P (Payment), S (Order Status),\n");
    fprintf (out,
             "                              D (Delivery), L (Stock Level). SELECTION:  S\n");
}

void pant_ostatus_menu (struct torder_status_men *ostatus)
{
    /* ---------------------------------------------- *\
    |* Función que muestra la pantalla de resultados  *|
    |* de la transacción Order-Status, y muestra el   *|
    |* menú de selección de la siguiente transacción, *|
    |* según la cláusula 2.6 del TPC-C.               *|
    |* ---------------------------------------------- *|
    |* La función lee de la memoria compartida los    *|
    |* los resultados de la transacción               *|
    |* ---------------------------------------------- *|
    |* Parámetro ostatus: puntero a la estructura de  *|
    |* datos de transacción generados.                *|
    \* ---------------------------------------------- */

    int i;

    fprintf (out, "%34cOrder-Status\n", 32);
    fprintf (out, "Warehouse: %4d   District: %2d\n", ostatus->w_id,
             ostatus->d_id);
    fprintf (out, "Customer: %4d   Name: %16s %2s %-16s\n", shm->ostatus.c_id,
             shm->ostatus.c_first, shm->ostatus.c_middle, shm->ostatus.c_last);
    fprintf (out, "Cust-Balance: %#5d,%-2dE\n\n",
             double2int (shm->ostatus.c_balance),
             decimal (shm->ostatus.c_balance, 2));
    fprintf (out, "Order-Number: %8d   Entry-Date: %.19s   Carrier-Number:",
             shm->ostatus.o_id, shm->ostatus.o_entry_d);
    if (shm->ostatus.o_carrier_id == 0)
        fprintf (out, " --\n");
    else
        fprintf (out, " %2d\n", shm->ostatus.o_carrier_id);
    fprintf (out,
             "Supply_W     Item_Id    Qty     Amount      Delivery_Date\n");
    for (i = 0; i < 15; i++)
    {
        if ((i + 1) <= shm->ostatus.num_art)
        {
            fprintf (out, "  %4d       %6d     %2d     %#5d,%-2dE       ",
                     shm->ostatus.item[i].ol_supply_w_id,
                     shm->ostatus.item[i].ol_i_id,
                     shm->ostatus.item[i].ol_quantity,
                     double2int (shm->ostatus.item[i].ol_amount),
                     decimal (shm->ostatus.item[i].ol_amount, 2));
            if (strncmp (shm->ostatus.item[i].ol_delivery_d, "1970-01-01", 8)
                    == 0)
                fprintf (out, "YYYY-MM-DD\n");
            else
                fprintf (out, "%.10s\n", shm->ostatus.item[i].ol_delivery_d);
        }			/*if */
        else
            fprintf (out, "\n");
    }				/*de for */
    fprintf (out,
             "Select next transaction type: N (New Order), P (Payment), S (Order Status),\n");
    fprintf (out,
             "                              D (Delivery), L (Stock Level). SELECTION:  _\n");
}

void pant_delivery_pet ()
{
    /* ---------------------------------------------- *\
    |* Función que muentra la pantalla de petición de *|
    |* datos de la transacción Delivery, según la     *|
    |* cáusula 2.7 del TPC-C.                         *|
    \* ---------------------------------------------- */
    fprintf (out, "%36cDelivery\n", 32);
    fprintf (out, "Warehouse: %4d\n\n", w_id);
    fprintf (out, "Carrier Number: ##\n\n");
    fprintf (out,
             "Execution Status: -------------------------\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n");
    fprintf (out,
             "Select next transaction type: N (New Order), P (Payment), S (Order Status),\n");
    fprintf (out,
             "                              D (Delivery), L (Stock Level). SELECTION:  D\n");
}

void pant_delivery_muest (struct tdelivery_men *delivery)
{
    /* ---------------------------------------------- *\
    |* Función que muestra la pantalla de datos       *|
    |* generados de la transacción Payment, según la  *|
    |* cláusula 2.7 del TPC-C.                        *|
    |* ---------------------------------------------- *|
    |* Parámetro payment: puntero a la estructura de  *|
    |* datos de transacción generados.                *|
    \* ---------------------------------------------- */
    fprintf (out, "%36cDelivery\n", 32);
    fprintf (out, "Warehouse: %4d\n\n", delivery->w_id);
    fprintf (out, "Carrier Number: %2d\n\n", delivery->o_carrier_id);
    fprintf (out,
             "Execution Status: -------------------------\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n");
    fprintf (out,
             "Select next transaction type: N (New Order), P (Payment), S (Order Status),\n");
    fprintf (out,
             "                              D (Delivery), L (Stock Level). SELECTION:  D\n");
}

void pant_delivery_menu (struct tdelivery_men *delivery)
{
    /* ---------------------------------------------- *\
    |* Función que muestra la pantalla de resultados  *|
    |* de la transacción Delivery, y muestra el       *|
    |* menú de selección de la siguiente transacción, *|
    |* según la cláusula 2.7 del TPC-C.               *|
    |* ---------------------------------------------- *|
    |* La función lee de la memoria compartida los    *|
    |* los resultados de la transacción               *|
    |* ---------------------------------------------- *|
    |* Parámetro delivery: puntero a la estructura de *|
    |* datos de transacción generados.                *|
    \* ---------------------------------------------- */

    fprintf (out, "%36cDelivery\n", 32);
    fprintf (out, "Warehouse: %4d\n\n", delivery->w_id);
    fprintf (out, "Carrier Number: %2d\n\n", delivery->o_carrier_id);
    fprintf (out,
             "Execution Status: TRANSACTION QUEUED          \n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n");
    fprintf (out,
             "Select next transaction type: N (New Order), P (Payment), S (Order Status),\n");
    fprintf (out,
             "                              D (Delivery), L (Stock Level). SELECTION:  _\n");
}

void pant_stock_level_pet ()
{
    /* ---------------------------------------------- *\
    |* Función que muentra la pantalla de petición de *|
    |* datos de la transacción Stock-Level, según la  *|
    |* cáusula 2.8 del TPC-C.                         *|
    \* ---------------------------------------------- */
    fprintf (out, "%33cStock-Level\n", 32);
    fprintf (out, "Warehouse: %4d    District: %2d\n\n", w_id, d_id);
    fprintf (out, "Stock-Level Threshold: ##\n\n");
    fprintf (out, "low stock: ---\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n");
    fprintf (out,
             "Select next transaction type: N (New Order), P (Payment), S (Order Status),\n");
    fprintf (out,
             "                              D (Delivery), L (Stock Level). SELECTION:  L\n");
}

void pant_stock_level_muest (struct tstock_level_men *stock_level)
{
    /* ---------------------------------------------- *\
    |* Función que muestra la pantalla de datos       *|
    |* generados de la transacción Payment, según la  *|
    |* cláusula 2.8 del TPC-C.                        *|
    |* ---------------------------------------------- *|
    |* Parámetro payment: puntero a la estructura de  *|
    |* datos de transacción generados.                *|
    \* ---------------------------------------------- */
    fprintf (out, "%33cStock-Level\n", 32);
    fprintf (out, "Warehouse: %4d    District: %2d\n\n", stock_level->w_id,
             stock_level->d_id);
    fprintf (out, "Stock-Level Threshold: %2d\n\n", stock_level->threshold);
    fprintf (out, "low stock: ---\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n");
    fprintf (out,
             "Select next transaction type: N (New Order), P (Payment), S (Order Status),\n");
    fprintf (out,
             "                              D (Delivery), L (Stock Level). SELECTION:  L\n");
}


void pant_stock_level_menu (struct tstock_level_men *stock_level)
{
    /* ---------------------------------------------- *\
    |* Función que muestra la pantalla de resultados  *|
    |* de la transacción Stock-Level, y muestra el    *|
    |* menú de selección de la siguiente transacción, *|
    |* según la cláusula 2.8 del TPC-C.               *|
    |* ---------------------------------------------- *|
    |* La función lee de la memoria compartida los    *|
    |* los resultados de la transacción               *|
    |* ---------------------------------------------- *|
    |* Parámetro stock_level: puntero a la estructura *|
    |* de datos de transacción generados.             *|
    \* ---------------------------------------------- */

    fprintf (out, "%33cStock-Level\n", 32);
    fprintf (out, "Warehouse: %4d    District: %2d\n\n", stock_level->w_id,
             stock_level->d_id);
    fprintf (out, "Stock-Level Threshold: %2d\n\n", stock_level->threshold);
    fprintf (out, "low stock: %3d\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n",
             shm->stock_level.lowstock);
    fprintf (out,
             "Select next transaction type: N (New Order), P (Payment), S (Order Status),\n");
    fprintf (out,
             "                              D (Delivery), L (Stock Level). SELECTION:  _\n");

}

void leyenda ()
{
    /* ---------------------------------------------- *\
    |* Función que muestra los parámetros con los que *|
    |* se debe llamar al programa                     *|
    \* ---------------------------------------------- */


    fprintf (stdout, "\nHa llamado mal al programa. Uso: \n");
    fprintf (stdout, " $ clien <ARG1> <ARG2> <ARG3> <ARG4> <ARG5> \n\n");
    fprintf (stdout,
             "\t<ARG1>: llave del semáforo y de la memoria compartida\n");
    fprintf (stdout, "\t<ARG2>: número de almacén\n");
    fprintf (stdout, "\t<ARG3>: número de distrito\n");
    fprintf (stdout, "\t<ARG4>: número total de almacenes\n");
    fprintf (stdout, "\t<ARG5>: modo de ejecución\n\n");
}

int prepare_queries () {
	int status ;
/*
 *     EXEC SQL BEGIN DECLARE SECTION;
 */
#line 1471 "client.ec"
#line 1472 "client.ec"
  char stmt[2049];
/*
 *     EXEC SQL END DECLARE SECTION;
 */
#line 1473 "client.ec"


// queries from trans_new_order
	// INTO :w_tax, :c_discount, :c_last, :c_credit
	// w_id=:w_id AND c_w_id=:w_id AND c_d_id=:d_id AND c_id=:c_id
	// ps_new_order_01
	sprintf (stmt,"SELECT w_tax, c_discount, c_last, c_credit FROM warehouse, customer WHERE w_id=? AND c_w_id=? AND c_d_id=? AND c_id=?");
/*
 * 	EXEC SQL PREPARE ps_new_order_01 FROM :stmt ;
 */
#line 1480 "client.ec"
  {
#line 1480 "client.ec"
  sqli_prep(ESQLINTVERSION, _Cn1, stmt,(ifx_literal_t *)0, (ifx_namelist_t *)0, -1, 0, 0 ); 
#line 1480 "client.ec"
  }
	if ( sqlca.sqlcode < 0 ) {
		fprintf(stderr,"Cannot prepare stmt tno_01: error %d, isam %d\n",sqlca.sqlcode,sqlca.sqlerrd[1]);
	}
	
	// ps_new_order_02
	// INTO :d_next_o_id, :d_tax
	// d_id=:d_id AND d_w_id=:w_id;
	sprintf (stmt,"SELECT d_next_o_id, d_tax FROM district WHERE d_id=? AND d_w_id=?");
/*
 * 	EXEC SQL PREPARE ps_new_order_02 FROM :stmt ;
 */
#line 1489 "client.ec"
  {
#line 1489 "client.ec"
  sqli_prep(ESQLINTVERSION, _Cn2, stmt,(ifx_literal_t *)0, (ifx_namelist_t *)0, -1, 0, 0 ); 
#line 1489 "client.ec"
  }
	if ( sqlca.sqlcode < 0 ) {
		fprintf(stderr,"Cannot prepare stmt tno_02: error %d, isam %d\n",sqlca.sqlcode,sqlca.sqlerrd[1]);
	}

	// pu_new_order_01
	// EXEC SQL UPDATE district SET  d_next_o_id=:d_next_o_id+1
	// WHERE d_id=:d_id AND d_w_id=:w_id;
	sprintf(stmt,"UPDATE district SET  d_next_o_id=?+1 WHERE d_id=? AND d_w_id=?");
/*
 * 	EXEC SQL PREPARE pu_new_order_01 FROM :stmt ;
 */
#line 1498 "client.ec"
  {
#line 1498 "client.ec"
  sqli_prep(ESQLINTVERSION, _Cn3, stmt,(ifx_literal_t *)0, (ifx_namelist_t *)0, -1, 0, 0 ); 
#line 1498 "client.ec"
  }
	if ( sqlca.sqlcode < 0 ) {
		fprintf(stderr,"Cannot prepare stmt pu_new_order_01: error %d, isam %d\n",sqlca.sqlcode,sqlca.sqlerrd[1]);
	}


	// pi_new_order_01
	// EXEC SQL INSERT INTO oorder (o_id, o_d_id, o_w_id, o_c_id, o_entry_d, o_carrier_id, o_all_local)
	// VALUES (:o_id, :d_id, :w_id, :c_id, :o_entry_d, 0, :o_all_local);
	sprintf(stmt,"INSERT INTO oorder (o_id, o_d_id, o_w_id, o_c_id, o_entry_d, o_carrier_id, o_all_local) VALUES (?,?,?,?,?,0,?)");
/*
 * 	EXEC SQL PREPARE pi_new_order_01 FROM :stmt ;
 */
#line 1508 "client.ec"
  {
#line 1508 "client.ec"
  sqli_prep(ESQLINTVERSION, _Cn4, stmt,(ifx_literal_t *)0, (ifx_namelist_t *)0, -1, 0, 0 ); 
#line 1508 "client.ec"
  }
	if ( sqlca.sqlcode < 0 ) {
		fprintf(stderr,"Cannot prepare stmt pi_new_order_01: error %d, isam %d\n",sqlca.sqlcode,sqlca.sqlerrd[1]);
	}

	// pi_new_order_02
	//EXEC SQL INSERT INTO new_order (no_o_id, no_d_id, no_w_id)
	//VALUES (:o_id, :d_id, :w_id);
	sprintf(stmt,"INSERT INTO new_order (no_o_id, no_d_id, no_w_id) VALUES (?,?,?)");
/*
 * 	EXEC SQL PREPARE pi_new_order_02 FROM :stmt ;
 */
#line 1517 "client.ec"
  {
#line 1517 "client.ec"
  sqli_prep(ESQLINTVERSION, _Cn5, stmt,(ifx_literal_t *)0, (ifx_namelist_t *)0, -1, 0, 0 ); 
#line 1517 "client.ec"
  }
	if ( sqlca.sqlcode < 0 ) {
		fprintf(stderr,"Cannot prepare stmt pi_new_order_02: error %d, isam %d\n",sqlca.sqlcode,sqlca.sqlerrd[1]);
	}


	//ps_new_order_03
	// EXEC SQL SELECT i_price, i_name, i_data INTO :i_price, :i_name, :i_data
	// FROM item
	// WHERE i_id=:ol_i_id;
	sprintf (stmt,"SELECT i_price, i_name, i_data FROM item WHERE i_id = ?");
/*
 * 	EXEC SQL PREPARE ps_new_order_03 FROM :stmt ;
 */
#line 1528 "client.ec"
  {
#line 1528 "client.ec"
  sqli_prep(ESQLINTVERSION, _Cn6, stmt,(ifx_literal_t *)0, (ifx_namelist_t *)0, -1, 0, 0 ); 
#line 1528 "client.ec"
  }
	if ( sqlca.sqlcode < 0 ) {
		fprintf(stderr,"Cannot prepare stmt ps_new_order_03: error %d, isam %d\n",sqlca.sqlcode,sqlca.sqlerrd[1]);
	}


	// ps_new_order_04
	//EXEC SQL SELECT s_quantity, s_data, s_dist_01, s_dist_02, s_dist_03, s_dist_04, s_dist_05, s_dist_06, s_dist_07, s_dist_08, s_dist_09, s_dist_10
	//INTO :s_quantity, :s_data, :s_dist_01, :s_dist_02, :s_dist_03, :s_dist_04, :s_dist_05, :s_dist_06, :s_dist_07, :s_dist_08, :s_dist_09, :s_dist_10
	//FROM stock
	//WHERE s_i_id = :ol_i_id
	//AND s_w_id = :ol_supply_w_id;

	sprintf(stmt,"SELECT s_quantity, s_data, s_dist_01, s_dist_02, s_dist_03, s_dist_04, s_dist_05, s_dist_06, s_dist_07, s_dist_08, s_dist_09, s_dist_10 ");
	strcat(stmt,"FROM stock WHERE s_i_id = ? AND s_w_id = ?");
/*
 * 	EXEC SQL PREPARE ps_new_order_04 FROM :stmt ;
 */
#line 1543 "client.ec"
  {
#line 1543 "client.ec"
  sqli_prep(ESQLINTVERSION, _Cn7, stmt,(ifx_literal_t *)0, (ifx_namelist_t *)0, -1, 0, 0 ); 
#line 1543 "client.ec"
  }
	if ( sqlca.sqlcode < 0 ) {
		fprintf(stderr,"Cannot prepare stmt ps_new_order_04: error %d, isam %d\n",sqlca.sqlcode,sqlca.sqlerrd[1]);
	}


	// pu_new_order_02
	// EXEC SQL UPDATE stock
	// SET  s_quantity=:s_quantity
	// WHERE s_i_id = :ol_i_id
	// AND s_w_id = :ol_supply_w_id;
	sprintf(stmt,"UPDATE stock SET s_quantity=? WHERE s_i_id = ? AND s_w_id = ?") ;
/*
 * 	EXEC SQL PREPARE pu_new_order_02 FROM :stmt ;
 */
#line 1555 "client.ec"
  {
#line 1555 "client.ec"
  sqli_prep(ESQLINTVERSION, _Cn8, stmt,(ifx_literal_t *)0, (ifx_namelist_t *)0, -1, 0, 0 ); 
#line 1555 "client.ec"
  }
	if ( sqlca.sqlcode < 0 ) {
		fprintf(stderr,"Cannot prepare stmt ps_new_order_02: error %d, isam %d\n",sqlca.sqlcode,sqlca.sqlerrd[1]);
	}


	// pu_new_order_03
	//EXEC SQL UPDATE stock
	//SET s_ytd=:s_ytd+:ol_quantity, s_order_cnt=:s_order_cnt+1
	//WHERE s_i_id = :ol_i_id
	//AND s_w_id = :ol_supply_w_id;
	sprintf(stmt,"UPDATE stock SET s_ytd=?+?,s_order_cnt=? WHERE s_i_id = ? AND s_w_id = ?");
/*
 * 	EXEC SQL PREPARE pu_new_order_03 FROM :stmt ;
 */
#line 1567 "client.ec"
  {
#line 1567 "client.ec"
  sqli_prep(ESQLINTVERSION, _Cn9, stmt,(ifx_literal_t *)0, (ifx_namelist_t *)0, -1, 0, 0 ); 
#line 1567 "client.ec"
  }
	if ( sqlca.sqlcode < 0 ) {
		fprintf(stderr,"Cannot prepare stmt ps_new_order_03: error %d, isam %d\n",sqlca.sqlcode,sqlca.sqlerrd[1]);
	}

	// pu_new_order_04
	// EXEC SQL UPDATE stock
	// SET s_remote_cnt=:s_remote_cnt+1,s_order_cnt=:s_order_cnt+1
	// WHERE s_i_id = :ol_i_id
	// AND s_w_id = :ol_supply_w_id;
	sprintf(stmt,"UPDATE stock SET s_remote_cnt=?+1 ,s_order_cnt=?+1 WHERE s_i_id = ? AND s_w_id = ?");
/*
 * 	EXEC SQL PREPARE pu_new_order_04 FROM :stmt ;
 */
#line 1578 "client.ec"
  {
#line 1578 "client.ec"
  sqli_prep(ESQLINTVERSION, _Cn10, stmt,(ifx_literal_t *)0, (ifx_namelist_t *)0, -1, 0, 0 ); 
#line 1578 "client.ec"
  }
	if ( sqlca.sqlcode < 0 ) {
		fprintf(stderr,"Cannot prepare stmt pu_new_order_04: error %d, isam %d\n",sqlca.sqlcode,sqlca.sqlerrd[1]);
	}


	// pi_new_order_03
	//EXEC SQL INSERT INTO order_line (ol_o_id, ol_d_id, ol_w_id, ol_number, ol_i_id, ol_supply_w_id, ol_quantity, ol_amount, ol_dist_info)
	//VALUES (:o_id, :d_id, :w_id, :ol_number, :ol_i_id, :ol_supply_w_id, :ol_quantity, :ol_amount, :ol_dist_info);
	sprintf(stmt,"INSERT INTO order_line (ol_o_id,ol_d_id,ol_w_id,ol_number,ol_i_id,ol_supply_w_id,ol_quantity,ol_amount, ol_dist_info) ");
	strcat(stmt,"VALUES (?,?,?,?,?,?,?,?,?)");
/*
 * 	EXEC SQL PREPARE pi_new_order_03 FROM :stmt ;
 */
#line 1589 "client.ec"
  {
#line 1589 "client.ec"
  sqli_prep(ESQLINTVERSION, _Cn11, stmt,(ifx_literal_t *)0, (ifx_namelist_t *)0, -1, 0, 0 ); 
#line 1589 "client.ec"
  }
	if ( sqlca.sqlcode < 0 ) {
		fprintf(stderr,"Cannot prepare stmt pi_new_order_03: error %d, isam %d\n",sqlca.sqlcode,sqlca.sqlerrd[1]);
	}


	// pu_new_order_05
	//EXEC SQL UPDATE oorder
	//SET o_all_local=:o_all_local
	//WHERE o_id=:o_id
	//AND o_d_id=:d_id
	//AND o_w_id=:w_id;
	sprintf(stmt,"UPDATE oorder SET o_all_local=? WHERE o_id=? AND o_d_id=? AND o_w_id=?");
/*
 * 	EXEC SQL PREPARE pu_new_order_05 FROM :stmt ;
 */
#line 1602 "client.ec"
  {
#line 1602 "client.ec"
  sqli_prep(ESQLINTVERSION, _Cn12, stmt,(ifx_literal_t *)0, (ifx_namelist_t *)0, -1, 0, 0 ); 
#line 1602 "client.ec"
  }
	if ( sqlca.sqlcode < 0 ) {
		fprintf(stderr,"Cannot prepare stmt pu_new_order_05: error %d, isam %d\n",sqlca.sqlcode,sqlca.sqlerrd[1]);
	}

// payment
    sprintf(stmt,"SELECT w_name, w_street_1, w_street_2, w_city, w_state, w_zip FROM warehouse WHERE w_id = ?");
/*
 * 	EXEC SQL PREPARE ps_payment_01 FROM :stmt ;
 */
#line 1609 "client.ec"
  {
#line 1609 "client.ec"
  sqli_prep(ESQLINTVERSION, _Cn13, stmt,(ifx_literal_t *)0, (ifx_namelist_t *)0, -1, 0, 0 ); 
#line 1609 "client.ec"
  }


	// pu_new_order_06
	//EXEC SQL UPDATE oorder
	//SET o_ol_cnt=:o_ol_cnt
	//WHERE o_id=:o_id
	//AND o_d_id=:d_id
	//AND o_w_id=:w_id;
	sprintf(stmt,"UPDATE oorder SET o_ol_cnt=? WHERE o_id=? AND o_d_id=? AND o_w_id=?");
/*
 * 	EXEC SQL PREPARE pu_new_order_06 FROM :stmt ;
 */
#line 1619 "client.ec"
  {
#line 1619 "client.ec"
  sqli_prep(ESQLINTVERSION, _Cn14, stmt,(ifx_literal_t *)0, (ifx_namelist_t *)0, -1, 0, 0 ); 
#line 1619 "client.ec"
  }
	if ( sqlca.sqlcode < 0 ) {
		fprintf(stderr,"Cannot prepare stmt pu_new_order_06: error %d, isam %d\n",sqlca.sqlcode,sqlca.sqlerrd[1]);
	}
	sprintf(stmt,"UPDATE stock SET s_quantity=? WHERE s_i_id = ? AND s_w_id = ?");
/*
 * 	EXEC SQL PREPARE pu_new_order_07 FROM :stmt ;
 */
#line 1624 "client.ec"
  {
#line 1624 "client.ec"
  sqli_prep(ESQLINTVERSION, _Cn15, stmt,(ifx_literal_t *)0, (ifx_namelist_t *)0, -1, 0, 0 ); 
#line 1624 "client.ec"
  }

   sprintf(stmt,"SELECT c_balance, c_first, c_middle, c_last FROM customer WHERE c_w_id = ? AND c_d_id = ? AND c_id = ?");
/*
 * 	EXEC SQL PREPARE ps_tostat_01 FROM :stmt ;
 */
#line 1627 "client.ec"
  {
#line 1627 "client.ec"
  sqli_prep(ESQLINTVERSION, _Cn16, stmt,(ifx_literal_t *)0, (ifx_namelist_t *)0, -1, 0, 0 ); 
#line 1627 "client.ec"
  }

  /*Se declara un cursor para recorrer todas las filas coincidentes*/
  // EXEC SQL DECLARE  c_porlast CURSOR FOR
  sprintf(stmt,"SELECT c_id, c_first, c_middle, c_street_1, c_street_2, c_city, c_state, c_zip, c_phone, c_credit, c_credit_lim, c_discount, c_balance, c_since FROM customer WHERE c_w_id = ?  AND c_d_id = ?  AND c_last = ?  ORDER BY c_first");
	
/*
 * 	EXEC SQL PREPARE pc_porlast FROM :stmt ;
 */
#line 1633 "client.ec"
  {
#line 1633 "client.ec"
  sqli_prep(ESQLINTVERSION, _Cn17, stmt,(ifx_literal_t *)0, (ifx_namelist_t *)0, -1, 0, 0 ); 
#line 1633 "client.ec"
  }
/*
 *    EXEC SQL DECLARE  c_porlast CURSOR FOR pc_porlast ;
 */
#line 1634 "client.ec"
  {
#line 1634 "client.ec"
  sqli_curs_decl_dynm(ESQLINTVERSION, sqli_curs_locate(ESQLINTVERSION, _Cn18, 512), _Cn18, sqli_curs_locate(ESQLINTVERSION, _Cn17, 513), 0, 0);
#line 1634 "client.ec"
  }

	  /*Se Declara un cursor para recorrer todas las filas coincidentes*/
	  //EXEC SQL DECLARE  c_porlast2 CURSOR FOR
	sprintf(stmt,"SELECT c_id, c_first, c_middle, c_balance FROM customer WHERE c_w_id = ? AND c_d_id = ? AND c_last = ?  ORDER BY c_first") ;
/*
 * 	EXEC SQL PREPARE pc_porlast2 FROM :stmt ;
 */
#line 1639 "client.ec"
  {
#line 1639 "client.ec"
  sqli_prep(ESQLINTVERSION, _Cn19, stmt,(ifx_literal_t *)0, (ifx_namelist_t *)0, -1, 0, 0 ); 
#line 1639 "client.ec"
  }
/*
 *    EXEC SQL DECLARE  c_porlast2 CURSOR FOR pc_porlast2 ;
 */
#line 1640 "client.ec"
  {
#line 1640 "client.ec"
  sqli_curs_decl_dynm(ESQLINTVERSION, sqli_curs_locate(ESQLINTVERSION, _Cn20, 512), _Cn20, sqli_curs_locate(ESQLINTVERSION, _Cn19, 513), 0, 0);
#line 1640 "client.ec"
  }


	sprintf(stmt,"SELECT c_first, c_middle, c_last, c_street_1, c_street_2, c_city, c_state, c_zip, c_phone, c_credit, c_discount, c_balance,c_since FROM customer WHERE c_w_id = ? AND c_d_id = ? AND c_id = ?");
/*
 * 	EXEC SQL PREPARE ps_payment_05 from :stmt ;
 */
#line 1644 "client.ec"
  {
#line 1644 "client.ec"
  sqli_prep(ESQLINTVERSION, _Cn21, stmt,(ifx_literal_t *)0, (ifx_namelist_t *)0, -1, 0, 0 ); 
#line 1644 "client.ec"
  }

	sprintf(stmt,"SELECT count(c_id) FROM customer WHERE c_last = ?  AND c_w_id = ? AND c_d_id = ?");
/*
 * 	EXEC SQL PREPARE ps_tostat_02 FROM :stmt ;
 */
#line 1647 "client.ec"
  {
#line 1647 "client.ec"
  sqli_prep(ESQLINTVERSION, _Cn22, stmt,(ifx_literal_t *)0, (ifx_namelist_t *)0, -1, 0, 0 ); 
#line 1647 "client.ec"
  }

	sprintf(stmt,"SELECT o_id, o_entry_d, o_carrier_id FROM oorder WHERE o_w_id = ? AND o_d_id = ? AND o_c_id = ? ORDER BY o_id DESC");
/*
 * 	EXEC SQL PREPARE p_cur_ordenes FROM :stmt ;
 */
#line 1650 "client.ec"
  {
#line 1650 "client.ec"
  sqli_prep(ESQLINTVERSION, _Cn23, stmt,(ifx_literal_t *)0, (ifx_namelist_t *)0, -1, 0, 0 ); 
#line 1650 "client.ec"
  }
/*
 * 	EXEC SQL DECLARE cur_ordenes CURSOR FOR p_cur_ordenes ;
 */
#line 1651 "client.ec"
  {
#line 1651 "client.ec"
  sqli_curs_decl_dynm(ESQLINTVERSION, sqli_curs_locate(ESQLINTVERSION, _Cn24, 512), _Cn24, sqli_curs_locate(ESQLINTVERSION, _Cn23, 513), 0, 0);
#line 1651 "client.ec"
  }

	sprintf(stmt,"SELECT ol_i_id,ol_supply_w_id,ol_quantity,ol_amount,ol_delivery_d FROM order_line WHERE ol_w_id = ? AND ol_d_id = ?  AND ol_o_id = ?");
/*
 * 	EXEC SQL PREPARE p_cur_ord_lines FROM :stmt ;
 */
#line 1654 "client.ec"
  {
#line 1654 "client.ec"
  sqli_prep(ESQLINTVERSION, _Cn25, stmt,(ifx_literal_t *)0, (ifx_namelist_t *)0, -1, 0, 0 ); 
#line 1654 "client.ec"
  }
/*
 * 	EXEC SQL DECLARE cur_ord_lines CURSOR FOR p_cur_ord_lines ;
 */
#line 1655 "client.ec"
  {
#line 1655 "client.ec"
  sqli_curs_decl_dynm(ESQLINTVERSION, sqli_curs_locate(ESQLINTVERSION, _Cn26, 512), _Cn26, sqli_curs_locate(ESQLINTVERSION, _Cn25, 513), 0, 0);
#line 1655 "client.ec"
  }

	sprintf(stmt,"UPDATE warehouse	SET w_ytd = w_ytd + ? WHERE w_id = ?");
/*
 * 	EXEC SQL PREPARE pu_payment_01 FROM :stmt ;
 */
#line 1658 "client.ec"
  {
#line 1658 "client.ec"
  sqli_prep(ESQLINTVERSION, _Cn27, stmt,(ifx_literal_t *)0, (ifx_namelist_t *)0, -1, 0, 0 ); 
#line 1658 "client.ec"
  }

	sprintf(stmt,"SELECT d_name, d_street_1, d_street_2, d_city, d_state, d_zip FROM district WHERE d_w_id = ?  AND d_id = ?");
/*
 * 	EXEC SQL PREPARE ps_payment_02 FROM :stmt ;
 */
#line 1661 "client.ec"
  {
#line 1661 "client.ec"
  sqli_prep(ESQLINTVERSION, _Cn28, stmt,(ifx_literal_t *)0, (ifx_namelist_t *)0, -1, 0, 0 ); 
#line 1661 "client.ec"
  }

	sprintf(stmt,"UPDATE district SET d_ytd = d_ytd + ? WHERE d_id = ? AND d_w_id = ?");
/*
 * 	EXEC SQL PREPARE pu_payment_02 FROM :stmt ;
 */
#line 1664 "client.ec"
  {
#line 1664 "client.ec"
  sqli_prep(ESQLINTVERSION, _Cn29, stmt,(ifx_literal_t *)0, (ifx_namelist_t *)0, -1, 0, 0 ); 
#line 1664 "client.ec"
  }

	sprintf(stmt,"SELECT count(c_id) FROM customer WHERE c_last = ? AND c_d_id = ? AND c_w_id = ?");
/*
 * 	EXEC SQL PREPARE ps_payment_03 FROM :stmt ;
 */
#line 1667 "client.ec"
  {
#line 1667 "client.ec"
  sqli_prep(ESQLINTVERSION, _Cn30, stmt,(ifx_literal_t *)0, (ifx_namelist_t *)0, -1, 0, 0 ); 
#line 1667 "client.ec"
  }
	
	sprintf(stmt,"UPDATE customer SET c_balance = c_balance - ?,c_ytd_payment = c_ytd_payment + ?,c_payment_cnt = c_payment_cnt +1 WHERE c_w_id = ? AND c_d_id = ?  AND c_id = ?") ;
/*
 * 	EXEC SQL PREPARE pu_payment_03 FROM :stmt ;
 */
#line 1670 "client.ec"
  {
#line 1670 "client.ec"
  sqli_prep(ESQLINTVERSION, _Cn31, stmt,(ifx_literal_t *)0, (ifx_namelist_t *)0, -1, 0, 0 ); 
#line 1670 "client.ec"
  }

	sprintf(stmt,"SELECT c_data FROM customer WHERE c_id =? AND c_w_id=? AND c_d_id=?");
/*
 * 	EXEC SQL PREPARE ps_payment_04 FROM :stmt ;
 */
#line 1673 "client.ec"
  {
#line 1673 "client.ec"
  sqli_prep(ESQLINTVERSION, _Cn32, stmt,(ifx_literal_t *)0, (ifx_namelist_t *)0, -1, 0, 0 ); 
#line 1673 "client.ec"
  }

	sprintf(stmt,"UPDATE customer SET c_data=? WHERE c_w_id=? AND c_d_id = ? AND c_id = ?");
/*
 * 	EXEC SQL PREPARE pu_payment_04 FROM :stmt ;
 */
#line 1676 "client.ec"
  {
#line 1676 "client.ec"
  sqli_prep(ESQLINTVERSION, _Cn33, stmt,(ifx_literal_t *)0, (ifx_namelist_t *)0, -1, 0, 0 ); 
#line 1676 "client.ec"
  }

	sprintf(stmt,"INSERT INTO  history (h_c_d_id, h_c_w_id, h_c_id, h_d_id, h_w_id, h_date, h_amount, h_data) VALUES (?,?,?,?,?,?,?,?)");
/*
 * 	EXEC SQL PREPARE pi_payment_01 FROM :stmt ;
 */
#line 1679 "client.ec"
  {
#line 1679 "client.ec"
  sqli_prep(ESQLINTVERSION, _Cn34, stmt,(ifx_literal_t *)0, (ifx_namelist_t *)0, -1, 0, 0 ); 
#line 1679 "client.ec"
  }

	return(status);

}
int main (int argc, char *argv[])
{

    /* ---------------------------------------------- *\
    |* Función principal del programa                 *|
    |* ---------------------------------------------- *|
    |* Argumento 1= llave del semáforo y de la memoria*|
    |* compartida.                                    *|
    |* Argumento 2= almacén del ETR                   *|
    |* Argumento 3= distrito del ETR                  *|
    |* Argumento 4= número total de almacenes         *|
    |* Argumento 5= modo de ejecución:                *|
    |* salida por pantalla o a /dev/null              *|
    \* ---------------------------------------------- */

    void sigterm ();		/*puntero a la función sigterm()  */
	void ctl_c ();		/*puntero a la función ctl_c()    */
    int salir=0 ;

    int w;			/*almacén del terminal            */
    int wt;			/*numero de almacenes            */
    struct sembuf operacion;	/*estrctura de operación sobre el semáforo */
    char n_fichero[30];		/*cadena que contiene el nombre del fichero de bitácora */
    char ssystem[512];		/*cadena donde se almacena la oden de copia de focheros de bitácora */
    struct timeb sellohora;
    struct timeb sellohora2;	/* estructuras para almacenar sellos de hora */
    int tpensar;			/*tiempo de pensar del cliente */
    int carta = 0;
    int xx = 0 ;
	int num_term=0;
    /*   Baraja para la implementación de las transacciones  */
    char baraja[] = { NEW_ORDER, NEW_ORDER, NEW_ORDER, NEW_ORDER, NEW_ORDER,
                      NEW_ORDER, NEW_ORDER, NEW_ORDER, NEW_ORDER, NEW_ORDER,
                      PAYMENT, PAYMENT, PAYMENT, PAYMENT, PAYMENT,
                      PAYMENT, PAYMENT, PAYMENT, PAYMENT, PAYMENT,
                      ORDER_STATUS, DELIVERY, STOCK_LEVEL
                    };
    int ind_baraja[23];		/*vector de apuntadores a la baraja */
    int x_failed = 0 ;
	int explain_on=0 ;
	int pstat=0 ;
	long tx_new_order=0;
	long tx_payment=0;
	long tx_order_status=0;
	long tx_delivery=0 ;
	long tx_stock_level=0 ;
    // IFX_LAYOUT *  this_layout;
/*
 *     EXEC SQL BEGIN DECLARE SECTION ;
 */
#line 1731 "client.ec"
#line 1732 "client.ec"
  char stmt[1025];
/*
 *     EXEC SQL END DECLARE SECTION ;
 */
#line 1733 "client.ec"

    /*Se comprueba que se han pasado correctamente los parámetros al programa*/
    if (argc != 6)
    {
        leyenda ();		/*Se avisa mediante la función leyenda si se ha pasado */
        /* un número incorrecto de parámetros */
        exit (-1);		/*y se sale del programa */
    }
    else
        /*Si alguno de los argumentos no es un número entero se informa */
        /*mediante leyenda() y se sale del programa                     */
        if (!es_entero (argv[1]) || !es_entero (argv[2]) || !es_entero (argv[3])
                || !es_entero (argv[4]) || !es_entero (argv[5]))
        {
            leyenda ();
            exit (-1);
        }

    /* Extraemos los parámetros */
	
    read_bench_config (&ly);
    strcpy(uid,ly.uid) ;
    strcpy(pwd,ly.pwd) ;
    strcpy(VARDIR,ly.vardir) ;
    strcpy(EXECDIR,ly.execdir) ;
    MAX_SQEXPLAIN=atoi(ly.max_sqexplain);
	TPC_VERBOSE=atoi(ly.tpc_verbose) ;
    strcpy(TPC_TEMPDIR,ly.tempdir) ;
	
	if (TPC_TEMPDIR==NULL) strcpy(TPC_TEMPDIR,"/tmp") ;
    wt = atoi (argv[1]);		/*número de almacenes */
    w = atoi (argv[4]);		/*número de almacenes */
    w_id = atoi (argv[2]);	/*asignamos un almacén al terminal */
    d_id = atoi (argv[3]);	/*asignamos un distrito al terminal */
    llave = LLAVE_COLA;		/*llave de la cola TODOS LOS CLIENTES COMPARTEN LA MISMA LLAVE */

    num_term = ( wt*(w_id-1))+d_id ;	/*asignamos un numero global de terminal */

    /*Se activan las funciones de tratamiento de las señales SIGTERM y SIGINT*/
    if (signal (SIGTERM, sigterm) == SIG_ERR)
    {
        fprintf (stderr, "Error en SIGNAL (SIGTERM)\n");
        exit (-1);
    }


    if (signal (SIGINT, ctl_c) == SIG_ERR)
    {
        fprintf (stderr, "Error en SIGNAL (SIGINT)\n");
        exit (-1);
    }


    /*Se determina el modo de ejecución en función del quinto parámetro de la llamada*/
    if (argv[5][0] == '1') {
        /* Salida a null */
        if ((out = fopen ("/dev/null", "w")) == NULL)
            fprintf (stderr, "ERROR AL ABRIR /dev/null\n");
            prt_screen=0;
    }
    else
    {
        /* Salida por stdout */
        prt_screen=1;
        out = stdout;
    }
    /*Se genera el nombre del fichero de bitácora a partir del número*/
    /*de almacén y de terminal que se pasan como parámetros          */

    // sprintf (n_fichero, "/tmp/F_%d_%d.log\0", w_id, d_id);
    sprintf (n_fichero, "%s/F_%04d_%02d.log\0", TPC_TEMPDIR,w_id, d_id);
    if ((flog = fopen (n_fichero, "w")) == NULL)
    {
        fprintf (stderr, "error opening log file %s\n",n_fichero);
        exit (-1);
    }


    /* Se abren los ficheros de bitácora de transacciones DELIVERY */
    strcpy(filenameBuffer,VARDIR);
    strcat(filenameBuffer,"tm_delivery_tr.log");
    f_tr_deli=fopen(filenameBuffer,"w+"); /*fichero de segistro de tiempos de respuesta*/

    strcpy(filenameBuffer,VARDIR);
    strcat(filenameBuffer,"tm_delivery_res.log");
    f_res_deli=fopen(filenameBuffer,"w+");  /*fichero de resultados*/

    /* Se abre el fichero de bitácora de errores */
    sprintf(filenameBuffer, "%s/F_%04d_%02d.err\0", VARDIR,w_id, d_id);
    //sprintf(filenameBuffer, "%s/tm_err.log", VARDIR);
    ferr = fopen(filenameBuffer, "w+");

    /* Se inicializa el valor del identificador del siguiente terminal que intente conectar*/
    ncli=0;
    /*se almacena el nombre del fichero de bitácora para usarlo posteriormente*/
    sprintf (n_fichero, "F_%04d_%02d.log\0", w_id, d_id);

    /*Se determina la semilla inicial para la creación de vectores de estaso*/
    /*para la generación de números aleatórios                              */
    semilla = (int) (w_id * 100 + d_id);

    /*	estado de uso general		*/
    initstate (semilla++, e_global, 32);


    /*	generación de datos new_order      */
    initstate (semilla++, estado[E_NO_D_ID], 32);
    initstate (semilla++, estado[E_NO_C_ID], 32);
    initstate (semilla++, estado[E_NO_A_C_ID], 32);
    initstate (semilla++, estado[E_NO_OL_CNT], 32);
    initstate (semilla++, estado[E_NO_RBK], 32);
    initstate (semilla++, estado[E_NO_OL_I_ID], 32);
    initstate (semilla++, estado[E_NO_A_OL_I_ID], 32);
    initstate (semilla++, estado[E_NO_LOCAL], 32);
    initstate (semilla++, estado[E_NO_R_W], 32);
    initstate (semilla++, estado[E_NO_OL_QUAN], 32);

    /*generación de datos payment*/
    initstate (semilla++, estado[E_P_D_ID], 32);
    initstate (semilla++, estado[E_P_SELEC], 32);
    initstate (semilla++, estado[E_P_C_LAST], 32);
    initstate (semilla++, estado[E_P_A_C_LAST], 32);
    initstate (semilla++, estado[E_P_C_ID], 32);
    initstate (semilla++, estado[E_P_A_C_ID], 32);
    initstate (semilla++, estado[E_P_LOCAL], 32);
    initstate (semilla++, estado[E_P_R_W], 32);
    initstate (semilla++, estado[E_P_C_D_ID], 32);
    initstate (semilla++, estado[E_P_H_AMOUNT], 32);

    /*generación de datos order status*/
    initstate (semilla++, estado[E_OS_D_ID], 32);
    initstate (semilla++, estado[E_OS_SELEC], 32);
    initstate (semilla++, estado[E_OS_C_LAST], 32);
    initstate (semilla++, estado[E_OS_A_C_LAST], 32);
    initstate (semilla++, estado[E_OS_C_ID], 32);
    initstate (semilla++, estado[E_OS_A_C_ID], 32);

    /*generación de datos order delivery*/
    initstate (semilla++, estado[E_D_O_CARR], 32);

    /*generación de datos order stock level*/
    initstate (semilla++, estado[E_SL_THR], 32);

    /*generación de estado para la elección de transacciones*/
    initstate (semilla++, estado[E_TRAN], 32);

    /*generacion de estados para los tiempos de pensar */
    initstate (semilla++, estado[E_TP_NEW_ORDER], 32);
    initstate (semilla++, estado[E_TP_PAYMENT], 32);
    initstate (semilla++, estado[E_TP_OSTATUS], 32);
    initstate (semilla++, estado[E_TP_STOCK_LEVEL], 32);
    initstate (semilla++, estado[E_TP_DELIVERY], 32);

    /* Se leen las constantes C_RUN */

    strcpy (filenameBuffer, VARDIR);
    strcat (filenameBuffer, "cons.dat");
    // fprintf(stdout,"cons.dat file is:%s\n",filenameBuffer) ;

    if ((fcons = fopen (filenameBuffer, "r")) == NULL)
    {
        fprintf (stderr, "clien: Error: %s file cons.dat can not be opened.\n",filenameBuffer);
        exit (-1);		/*En este caso salimos del programa */
    }

    fscanf (fcons, "%d %d %d\n", &C_C_LAST, &C_C_ID, &C_OL_I_ID);	/* En la primera fila estan los C_LOAD */
    fscanf (fcons, "%d %d %d\n", &C_C_LAST, &C_C_ID, &C_OL_I_ID);	/* Se capturan los C_RUN */
    fclose (fcons);

    /*creamos la cola de mensajes*/
    if ((colid = msgget (llave, IPC_CREAT | 0600)) == -1)
    {
        switch (errno)
        {
            /*se trata el posible error */
        case ENOENT:		/*la cola no está creada */
            fprintf (out, "No Hay Cola de Mensajes\n");
            fprintf (out, "Compruebe que el tm se esté ejecutando \n");
            exit (-1);		/*Salimos del programa en caso de error */
        default:		/*si es otro error */
            fprintf (out,
                     "Ha ocurrido un error al conectar con la cola de mensajes\n");
            exit (-1);		/*Salimos del programa en caso de error */

        }			/*de switch */
    }				/*de if */

    llave = atoi (argv[1]);	/* Valor de llave pasado como parametro */

    /*creamos la memoria compartida*/
    if ((shmid =
                shmget (llave, sizeof (union tshm),
                        IPC_CREAT | IPC_EXCL | 0600)) == -1)
    {
        do
        {
            /*En caso de error probamos con otras llaves incrementando la anterior */
            switch (errno)
            {
            case EINVAL:
                fprintf (out, "\nNO PUEDO CREAR EL SEGMENTO DE MEMORIA\n");
                exit (-1);	/*En este caso salimos del programa */
            case EEXIST:
                fprintf (out,
                         "\nHAY UN SEGMENTO PARA ESA LLAVE\n PROBAMOS CON %d\n",
                         ++llave);
                break;		/*probamos con una llave una unidad mayor */
            case EIDRM:
                fprintf (out,
                         "\nHAY UN SEGMENTO LIBERADO PARA ESA LLAVE\n PROBAMOS CON %d\n",
                         ++llave);
                break;		/*probamos con una llave una unidad mayor */
            case EACCES:
                fprintf (stdout, "\nNO TENGO DERECHOS SOBRE ESE SEGMENTO\n");
                exit (-1);	/*En este caso salimos del programa */
            default:
                fprintf (stdout,
                         "\nNO PUEDO CREAR EL SEGMENTO DE MEMORIA\n");
                exit (-1);	/*En este caso salimos del programa */
            }		/* switch */
        }
        while ((shmid =
                    shmget (llave, sizeof (union tshm),
                            IPC_CREAT | IPC_EXCL | 0600)) == -1);
    }				/*En este punto la memoria ha sido creada correctamente */

    fprintf (out, "Llave shm: %d", llave);
    men.tran.msgtrm.shm_llave = llave;	/*Se introdce en el mensaje de conexión la llave de la memoria para */
    /*que el MT se enganche a ese segmento                             */

    shm = shmat (shmid, 0, 0);	/*El cliente enlaza con la memoria compartida */

    llave = atoi (argv[1]);	/* valor de llave pasado como parametro */


    /*En este punto ya conocemos el identificador del semaforo */
    fprintf (out, "Llave semaforo: %d", llave);
    men.tran.msgtrm.sem_llave = w_id;	/*se introduce en el mensaje de conexión la llave del set de semaforos */
    men.tran.msgtrm.sem_ident = d_id - 1;	/*se introduce en el mensaje de conexión el indice dentro del set (DESDE CERO!) */

    // semctl (semid, d_id - 1, SETVAL, 0);	/*inicializamos el semaforo a 0: será el TM quien lo abra */
    /* permitiendonos leer la respuesta                      */

    fprintf (out, "ID. SEM: %d, ID. SHM: %d\n", semid, shmid);

    /**********EL CLIENTE ENVIA EL MENSAJE DE CONEXION*********/
    men.tipo = MSGTRM;		/*Tipo de mensaje = mensaje de terminal */
    men.tran.msgtrm.codctl = CONECTAR;	/*de conexión */



    // msgsnd (colid, &men, sizeof (men) - sizeof (men.tipo), 0);	/*Se envia el mensaje */
    fprintf (out,
             "\n ENVIADA SOLICITUD DE CONEXION \n Esperando respuesta ...\n");

    /*Esperamos a que el semaforo este a 1 para recoger la respuesta*/
    /*y cerramos el semaforo para esperar otro mensaje*/
    operacion.sem_num = d_id - 1;
    operacion.sem_op = -1;
    operacion.sem_flg = 0;
    // semop (semid, &operacion, 1);
//
	if ( TPC_VERBOSE > 1 )
		fprintf(stdout, "tm: Connection request. ");
    if (ncli >= NUM_MAX_CLIENT)
    {
        fprintf(stderr, "tm: Error: Connection rejected.\n");
        return 1;
    }

    /*obtenemos del mensaje el identificador para la memoria compartida y enganchamos con ella*/
    if( (shmid=shmget(men.tran.msgtrm.shm_llave,sizeof(union tshm), IPC_CREAT | 0600))==-1)
    {
        /* Ha habido un error al crear la memoria compartida */
        fprintf(stderr, "Error en la creacion de la memoria\n");
        return(2);;
    }

    /*obtenemos del mensaje el identificador para el semaforo y enganchamos con él*/
    //if ((semid = semget(men.tran.msgtrm.sem_llave, 10, IPC_CREAT|0600)) == -1)
    //{
    //    /* Ha habido un error al crear el semáforo */
    //    perror("tm: Error in semaphore creation");
    //    return(2);
    // }

    // diego: We get the identifier inside the semaphore set for this particular client.
    clientela[ncli].ident = men.tran.msgtrm.sem_ident;
    // diego: end of change

    /*Almacenamos los identificadores en el vector de clientela*/
    clientela[ncli].shmid= shmid; /*identificador de la memoria*/
    clientela[ncli].semid= semid; /*identificador del semáforo*/
    clientela[ncli].shm=shmat(shmid,0 ,0); /* puntero a la memoria compartida*/

    /*Se escribe en la memoria compartida el identificador de terminal*/
    clientela[ncli].shm->id=ncli;

    /*Se informa de la conexión al terminal correspondiente*/
    operacion.sem_num= clientela[ncli].ident;
    operacion.sem_op=1;  /*Se abre el semáforo: el terminal */
    operacion.sem_flg=0; /*recojerá su identificador de terminal*/

    // if ((semop(clientela[ncli].semid, &operacion, 1))== -1) {
// 		fprintf(stderr, "tm: Error in semop() call.\n");
    // fprintf(stderr, "    Parameters: sem_num=%i, sem_op=%i, sem_flg=%i.\n",
    // operacion.sem_num, operacion.sem_op, operacion.sem_flg);
    // fprintf(stderr, "    Error identifier: %s\n", strerror(errno));
    // return(3);
    // }
	if ( TPC_VERBOSE > 1 ) {
		fprintf(stdout, "SEM %d. ",clientela[ncli].semid);
		fprintf(stdout, "SHM %d. ",clientela[ncli].shmid);
		fprintf(stdout, "Assigned Terminal no. %d.\n", ncli);
	}

    /*Se prepara el número de identificación de terminal para una nueva conexión*/
    ncli++;

//

    /*En este punto el TM ha contestado asignando un número de terminal*/
	if ( TPC_VERBOSE > 1 ) {
		fprintf (stdout, "TERMINAL #: %d  ",shm->id);
		fflush (stdout);
	}
    cod_term = shm->id;		/*codigo de terminal asignado */

    sprintf(connectstring,"%s@%s",ly.dbname,ly.informixserver) ;
    // initialize client connection
/*
 * 	EXEC SQL CONNECT TO :connectstring USER :uid using :pwd;
 */
#line 2063 "client.ec"
  {
#line 2063 "client.ec"
  ifx_conn_t      *_sqiconn;
  _sqiconn = (ifx_conn_t *)ifx_alloc_conn_user(uid, pwd);
  sqli_connect_open(ESQLINTVERSION, 0, connectstring, (char *)0, _sqiconn, 0);
  ifx_free_conn_user(&_sqiconn);
#line 2063 "client.ec"
  }

    if ( sqlca.sqlcode != 0 )
    {
        fprintf(stdout, "ERROR, cannot connect to database %s in server %s (%d)\n",ly.dbname,ly.informixserver,sqlca.sqlcode);
        exit(-1);
    } else {
	  // pick ifmx session #
/*
 * 		EXEC SQL SELECT DBINFO ("sessionid") INTO :ifmxsession FROM systables where tabid = 100 ;
 */
#line 2071 "client.ec"
  {
#line 2071 "client.ec"
  static const char *sqlcmdtxt[] =
#line 2071 "client.ec"
    {
#line 2071 "client.ec"
    "SELECT DBINFO ( \"sessionid\" ) FROM systables where tabid = 100",
    0
    };
#line 2071 "client.ec"
static ifx_cursor_t _SQ0 = {0};
  static ifx_sqlvar_t _sqobind[] = 
    {
      { 102, sizeof(ifmxsession), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
#line 2071 "client.ec"
    };
#line 2071 "client.ec"
  _sqobind[0].sqldata = (char *) &ifmxsession;
#line 2071 "client.ec"
  sqli_slct(ESQLINTVERSION, &_SQ0,sqlcmdtxt,0,(ifx_sqlvar_t *)0,1,_sqobind,0,(ifx_literal_t *)0,(ifx_namelist_t *)0,0);
#line 2071 "client.ec"
  }
        if ( sqlca.sqlcode == 0 ) {
			if ( TPC_VERBOSE > 0 ) {
				fprintf(stdout, " connected to %s@%s , ifmx session # %d\n",ly.dbname,ly.informixserver,ifmxsession);
				fflush (out);
			}
/*
 * 			EXEC SQL SET LOCK MODE TO WAIT 1 ;
 */
#line 2077 "client.ec"
  {
#line 2077 "client.ec"
  static const char *sqlcmdtxt[] =
#line 2077 "client.ec"
    {
#line 2077 "client.ec"
    "SET LOCK MODE TO WAIT 1",
    0
    };
#line 2077 "client.ec"
  static ifx_statement_t _SQ0 = {0};
#line 2077 "client.ec"
  sqli_stmt(ESQLINTVERSION, &_SQ0, sqlcmdtxt, 0, (ifx_sqlvar_t *)0, (struct value *)0, (ifx_literal_t *)0, (ifx_namelist_t *)0, (ifx_cursor_t *)0, -1, 0, 0);
#line 2077 "client.ec"
  }
			} else {
				fprintf(stderr, "ERROR terminal # %d connected to %s@%s , ifmx session # %d\n",cod_term,dbname,informixserver,ifmxsession);
			}
	}
/*
 * 	EXEC SQL SET CONSTRAINTS ALL DEFERRED ;
 */
#line 2082 "client.ec"
  {
#line 2082 "client.ec"
  static const char *sqlcmdtxt[] =
#line 2082 "client.ec"
    {
#line 2082 "client.ec"
    "SET CONSTRAINTS ALL DEFERRED",
    0
    };
#line 2082 "client.ec"
  static ifx_statement_t _SQ0 = {0};
#line 2082 "client.ec"
  sqli_stmt(ESQLINTVERSION, &_SQ0, sqlcmdtxt, 0, (ifx_sqlvar_t *)0, (struct value *)0, (ifx_literal_t *)0, (ifx_namelist_t *)0, (ifx_cursor_t *)0, -1, 0, 0);
#line 2082 "client.ec"
  }
	pstat=prepare_queries () ;

	// set explain on for terminal # 1 until all transactions have completed
	 if ( num_term > 1 ) {
		;
	} else {
		if ( MAX_SQEXPLAIN > 0 ) {
/*
 * 			EXEC SQL SET EXPLAIN ON ;
 */
#line 2090 "client.ec"
  {
#line 2090 "client.ec"
  static const char *sqlcmdtxt[] =
#line 2090 "client.ec"
    {
#line 2090 "client.ec"
    "SET EXPLAIN ON",
    0
    };
#line 2090 "client.ec"
  static ifx_statement_t _SQ0 = {0};
#line 2090 "client.ec"
  sqli_stmt(ESQLINTVERSION, &_SQ0, sqlcmdtxt, 0, (ifx_sqlvar_t *)0, (struct value *)0, (ifx_literal_t *)0, (ifx_namelist_t *)0, (ifx_cursor_t *)0, -1, 0, 0);
#line 2090 "client.ec"
  }
			fprintf(stdout,"Terminal # %d: SET EXPLAIN ON\n",num_term) ;
			explain_on = 1  ;
		}
	}
    /*INICIALIZAMOS LA BARAJA: el vector ind_baraja contendrá una permutación*/
    /*de número entre 0 y 22 que indicará la posición del vector baraja que  */
    /*será el siguiente tipo de transacción seleccionado                     */
    posicion_cartas (ind_baraja, 23, estado[E_TRAN]);

    while (flag == 0)
    {
        /*El ETR permanece en este bucle hasta que el Controlador del Benchmark le */
        /*envíe la señal SIGTERM, momento en el se pone el flag a 1 mediante la    */
        /*función sigterm()                                                        */
        /******* ELECCIÓN  DE TRANSACCIÖN SEGÚN MEZCLA DE TRANSACCIONES *******/
        if (carta >= 23)
        {
            /*si se ha racorrido la baraja se renueba */
            posicion_cartas (ind_baraja, 23, estado[E_TRAN]);
            carta = 0;
        }
        /*Se selecciona el tipo de transacción recorriendo el vector de apuntadores */
        /*a la baraja ind_baraja                                                    */
        tipo = baraja[ind_baraja[carta++]];
        ftime (&sellohora);	/* Sello de hora de comienzo de transacción              */
        /*Se escribe en la bitácora el tipo de transacción seleccionado y el sello   */
        /*de hora de comienzo                                                        */
        // fprintf (flog, "\n*%d> %d %d ", tipo, sellohora.time, sellohora.millitm);

        /*Se discrimina el tipo de transacción a ejecutar                            */
	
		if ( num_term > 1 || MAX_SQEXPLAIN < 1 ) {
			;
		} else {
			// check that all transaction have completed MAX_SQEXPLAIN transactions
			if ( explain_on == 1
			&& tx_new_order > MAX_SQEXPLAIN + 1
			&& tx_payment > MAX_SQEXPLAIN + 1
			&& tx_order_status > MAX_SQEXPLAIN + 1
			&& tx_delivery > MAX_SQEXPLAIN + 1
			&& tx_stock_level >  MAX_SQEXPLAIN + 1 ) {
				fprintf(stdout,"Terminal # %d: SET EXPLAIN OFF\n",num_term) ;
/*
 * 				EXEC SQL SET EXPLAIN OFF;
 */
#line 2133 "client.ec"
  {
#line 2133 "client.ec"
  static const char *sqlcmdtxt[] =
#line 2133 "client.ec"
    {
#line 2133 "client.ec"
    "SET EXPLAIN OFF",
    0
    };
#line 2133 "client.ec"
  static ifx_statement_t _SQ0 = {0};
#line 2133 "client.ec"
  sqli_stmt(ESQLINTVERSION, &_SQ0, sqlcmdtxt, 0, (ifx_sqlvar_t *)0, (struct value *)0, (ifx_literal_t *)0, (ifx_namelist_t *)0, (ifx_cursor_t *)0, -1, 0, 0);
#line 2133 "client.ec"
  }
				explain_on = 0  ;
			}
		}

        switch (tipo)
        {
            /*Dependiendo del tipo de transaccion hacemos lo que corresponda */
        case NEW_ORDER:		/********TRANSACCION NEW ORDER*********/
            men.tipo = tipo;	/*Tipo de transección que enviamos */
            men.id = cod_term;	/*Idenentificador de terminal */

            /*pantalla de introducción de datos */
            if ( prt_screen == 1 )
               pant_new_order_pet ();

            /*GENERACIÓN DE DATOS DE TRANSACCIÓN */
            genera_datos_new_order (w, &men.tran.new_order);

            /* TIEMPO DE TECLADO */
            sleep (TT_NEW_ORDER);

            /*Mostrar datos introducidos */
            if ( prt_screen == 1 )
                pant_new_order_muest (&men.tran.new_order);

            /*PRIMER SELLO DE HORA: sello de envío */
            ftime (&sellohora);
            /*Se escribe en la bitácora el sello de hora */
            // fprintf (flog, "%d %d ", sellohora.time, sellohora.millitm);

            /*Se envía la transacción a través de la cola de mensajes */
            //msgsnd (colid, &men, sizeof (men) - sizeof (men.tipo), 0);

            // receive the message
            // msgrcv(colid, &men, sizeof(men)-sizeof(men.tipo),0,0);
            if (men.id >= ncli)
            {
                fprintf(stdout, "Nº de terminal no reconocido\n");
                break;
            }
            /********************** EJECUCIÓN DE TRANSACCIÓN *************************/
            if ( trans_new_order(&men.tran.new_order, clientela[men.id].shm) != 0 )
            {
                fprintf(ferr,"New Order transaction rolled back\n");
                x_failed = 1 ;
            }
            else
            {
                ftime (&sellohora2);
                fprintf (flog, "\n*%d> %d %d ", tipo, sellohora.time, sellohora.millitm);
                fprintf (flog, "%d %d ", sellohora2.time, sellohora2.millitm);
                fprintf (flog, "%f ", resta_tiempos (&sellohora, &sellohora2));
                x_failed = 0 ;
                NewOrderTransactions++;
            }

            /*********************	RESPUESTA DE TRANSACCIÓN**************************/
            operacion.sem_num= clientela[men.id].ident;
            operacion.sem_op=1;  /*abrimos el semaforo: el terminal podrá acceder a los resultados*/
            operacion.sem_flg=0;
            // if (semop(clientela[men.id].semid, &operacion, 1) == -1) {
            /* Se ha producido un error al abrir el semáforo */
            // fprintf(stderr, "Error al abrir el semáforo\n");
            // fprintf(stderr, "Error: %s", strerror(errno));
            // break;
            // }
            // fprintf(stdout, "\tDone.\n");

            /*Se espera a que el MT responda */
            // operacion.sem_num = d_id - 1;
            // operacion.sem_op = -1;
            // operacion.sem_flg = 0;
            // semop (semid, &operacion, 1);	/*esperamos a que el semaforo este a 1 para */
            /*recoger la respuesta */
            /*y cerramos el semaforo para esperar otro mensaje */
            /*SEGUNDO SELLO DE HORA: recepción de resultados */
            //ftime (&sellohora2);

            /*RESULTADO DE LA TRANSACCION */
            /*Imprimir pantalla de menu */
            if ( prt_screen == 1 )
                pant_new_order_menu (&men.tran.new_order);

            /*Se calcula el tiempo de respuesta de tranasacción como la diferencia */
            /*de los dos sellos de hora anteriores, y se escribe en el fichero de */
            /*bitácora                                                            */
            // fprintf (flog, "%f ", resta_tiempos (&sellohora, &sellohora2));

            /* calculo de Tiempo de Pensar */
            tpensar =
                (int) aleat_tpensar (TMP_NEW_ORDER, estado[E_TP_NEW_ORDER]);
            if ( ! x_failed )
            {
                fprintf (flog, "%d ", tpensar);	/*Se escribe en la bitácora */
            }

            /*Se espera el tiempo de pensar */
				// fprintf(stdout,"Thinking for %d seconds\n",tpensar);
            sleep (tpensar);
            /*imprimimos la información acerca de la ejecución de la transacción */
            if ( ! x_failed )
            {
                fprintf (flog, "%d %d %d ", shm->new_order.ctl, shm->new_order.o_ol_cnt, art_remoto);
            }
				tx_new_order++ ;

            break;

        case PAYMENT:	/********TRANSACCION PAYMENT*********/
            men.tipo = tipo;	/*Tipo de transacción que enviamos */
            men.id = cod_term;	/*Idenentificador de terminal */

            /*patalla de introducción de datos */
            if ( prt_screen == 1 )
                pant_payment_pet ();

            /*GENERACIÓN DE DATOS DE TRANSACCIÓN */
            genera_datos_payment (w, &men.tran.payment);

            /* TIEMPO DE TECLADO */
            sleep (TT_PAYMENT);

            /*Se muestran los datos introducidos */
            if ( prt_screen == 1 )
                pant_payment_muest (&men.tran.payment);

            /*PRIMER SELLO DE HORA */
            ftime (&sellohora);
            /*Se escribe el sello de hora */
            // fprintf (flog, "%d %d ", sellohora.time, sellohora.millitm);
            /*Mandar transaccición */
            // msgsnd (colid, &men, sizeof (men) - sizeof (men.tipo), 0);
            /*enviamos el mensaje y esperamos la respuesta */
            operacion.sem_num = d_id - 1;
            operacion.sem_op = -1;
            operacion.sem_flg = 0;
            // semop (semid, &operacion, 1);	/*esperamos a que el semaforo este a 1 para recojer la respuesta */
            // msgrcv(colid, &men, sizeof(men)-sizeof(men.tipo),0,0);
            /********************** EJECUCIÓN DE TRANSACCIÓN *************************/


            if ( trans_payment(&men.tran.payment, clientela[men.id].shm) != 0 )
            {
                fprintf(ferr,"Payment transaction rolled back\n");
                x_failed=1;
            }
            else
            {
                ftime (&sellohora2);
                x_failed=0;
                fprintf (flog, "\n*%d> %d %d ", tipo, sellohora.time, sellohora.millitm);
                fprintf (flog, "%d %d ", sellohora2.time, sellohora2.millitm);
                fprintf (flog, "%f ", resta_tiempos (&sellohora, &sellohora2));
            }
            /*********************	RESPUESTA DE TRANSACCIÓN**************************/
            operacion.sem_num= clientela[men.id].ident;
            operacion.sem_op=1;  /*abrimos el semaforo: el terminal podrá acceder a los resultados*/
            operacion.sem_flg=0;
            //if (semop(clientela[men.id].semid, &operacion, 1) == -1) {
            /* Se ha producido un error al abrir el semáforo */
            // fprintf(stderr, "Error al abrir el semáforo\n");
            // fprintf(stderr, "Error: %s\n", strerror(errno));
            // break;
            // }
            /*y cerramos el semaforo para esperar otro mensaje */
            /*SEGUNDO SELLO DE HORA */
            // ftime (&sellohora2);
            /*Imprimir pantalla de menu */
            if ( prt_screen == 1 )
                pant_payment_menu (&men.tran.payment);
            /*Se calcula el tiempo de respuesta de transacción y se escribe en */
            /* la bitácora                                                    */
            // fprintf (flog, "%f ", resta_tiempos (&sellohora, &sellohora2));
            /* calculo del tiempo de pensar y se escribe en la bitácora */
            tpensar = (int) aleat_tpensar (TMP_PAYMENT, estado[E_TP_PAYMENT]);
            if ( ! x_failed )
            {
                fprintf (flog, "%d ", tpensar);
            }
            /*TIEMPO DE PENSAR */
            sleep (tpensar);
            /*imprimimos la información acerca de la ejecución de la transacción */
            if ( ! x_failed )
            {
                fprintf (flog, "0 %d %d ", paym_remota, clien_paym);
            }
				tx_payment++ ;
            break;

        case ORDER_STATUS:		/********TRANSACCION ORDER_STATUS*********/
            men.tipo = tipo;	/*Tipo de transección que enviamos */
            men.id = cod_term;	/*Idenentificador de terminal */


            /*Pantalla de introducción de datos */
            if ( prt_screen == 1 )
               pant_ostatus_pet ();
            /*GENERACIÓN DE DATOS DE TRANSACCIÓN */
            genera_datos_order_status (w, &men.tran.ostatus);

            /*TIEMPO DE TECLADO */
            sleep (TT_OSTATUS);

            /*Mostrar datos introducidos */
            if ( prt_screen == 1 )
               pant_ostatus_muest (&men.tran.ostatus);

            /*PRIMER SELLO DE HORA */
            ftime (&sellohora);
            /*Se escribe el sello en la bitácora */
            // fprintf (flog, "%d %d ", sellohora.time, sellohora.millitm);
            /*Mandar transaccición */
            // msgsnd (colid, &men, sizeof (men) - sizeof (men.tipo), 0);
            /*Se espera a que el MT responda */
            operacion.sem_num = d_id - 1;
            operacion.sem_op = -1;
            operacion.sem_flg = 0;
            // msgrcv(colid, &men, sizeof(men)-sizeof(men.tipo),0,0);
            // semop (semid, &operacion, 1);	/*esperamos a que el semaforo este a 1 para recojer la respuesta */

            /********************** EJECUCIÓN DE TRANSACCIÓN *************************/


            if ( trans_ostatus(&men.tran.ostatus, clientela[men.id].shm) != 0)
            {
                fprintf(ferr,"Order Status transaction rolled back\n");
                x_failed = 1;
            }
            else
            {
                ftime (&sellohora2);
                x_failed = 0;
                fprintf (flog, "\n*%d> %d %d ", tipo, sellohora.time, sellohora.millitm);
                fprintf (flog, "%d %d ", sellohora2.time, sellohora2.millitm);
                fprintf (flog, "%f ", resta_tiempos (&sellohora, &sellohora2));
                NewOrderTransactions++;
            }

            /*********************	RESPUESTA DE TRANSACCIÓN**************************/
            operacion.sem_num= clientela[men.id].ident;
            operacion.sem_op=1; /*abrimos el semaforo: el terminal podrá acceder a los resultados*/
            operacion.sem_flg=0;
            //if (semop(clientela[men.id].semid, &operacion, 1) == -1) {
            //    /* Se ha producido un error al abrir el semáforo */
            //    fprintf(stderr, "Error al abrir el semáforo\n");
            //    fprintf(stderr, "Error: %s\n", strerror(errno));
            //    break;
            //}
            //fprintf(stdout, "\tDone.\n");

            /*y cerramos el semaforo para esperar otro mensaje */
            /*SEGUNDO SELLO DE HORA */
            ftime (&sellohora2);

            /*Imprimir pantalla de menu */
            if ( prt_screen == 1 )
               pant_ostatus_menu (&men.tran.ostatus);

            /*Se imprime el tiempo de respuesta y se escribe en la bitácora */
            // fprintf (flog, "%f ", resta_tiempos (&sellohora, &sellohora2));
            /* Se calcula el tiempo de pensar y se escribe en la bitácora */
            tpensar = (int) aleat_tpensar (TMP_OSTATUS, estado[E_TP_OSTATUS]);
            if ( ! x_failed )
            {
                fprintf (flog, "%d ", tpensar);
            }

            /*TIEMPO DE PENSAR */
            sleep (tpensar);
            /*imprimimos la información acerca de la ejecución de la transacción */
            if ( ! x_failed )
            {
                fprintf (flog, "0 %d 0 ", clien_os);
            }
				tx_order_status++ ;
            break;

        case DELIVERY:		  /********TRANSACCION DELIVERY*********/
            men.tipo = tipo;	/*Tipo de transección que enviamos */
            men.id = cod_term;	/*Idenentificador de terminal */


            /*Pantalla de introducción de datos */
            if ( prt_screen == 1 )
                pant_delivery_pet ();
            /*GENERACIÓN DE DATOS DE TRANSACCIÓN */
            genera_datos_delivery (w, &men.tran.delivery);
            /*TIEMPO DE TECLADO */
            sleep (TT_DELIVERY);
            /*Mostrar datos introducidos */
            pant_delivery_muest (&men.tran.delivery);

            /*PRIMER SELLO DE HORA */
            ftime (&sellohora);
            /*Se escribe el sello en la bitácora */
            // fprintf (flog, "%d %d ", sellohora.time, sellohora.millitm);
            /*Se manda al tm el primen sello de hora para poder calcular */
            /*el tiempo de ejecución                                                                        */
            men.tran.delivery.seg = sellohora.time;
            men.tran.delivery.mseg = sellohora.millitm;
            /*Mandar transaccición */
            // msgsnd (colid, &men, sizeof (men) - sizeof (men.tipo), 0);
            /********************** EJECUCIÓN DE TRANSACCIÓN *************************/


            if ( trans_delivery(&men.tran.delivery) )
            {
                fprintf(ferr,"Delivery transaction rolled back\n");
                x_failed = 1;
            }
            else
            {
                ftime (&sellohora2);
                x_failed = 0;
                fprintf (flog, "\n*%d> %d %d ", tipo, sellohora.time, sellohora.millitm);
                fprintf (flog, "%d %d ", sellohora2.time, sellohora2.millitm);
                fprintf (flog, "%f ", resta_tiempos (&sellohora, &sellohora2));
                NewOrderTransactions++;
            }

            /*********************	RESPUESTA DE TRANSACCIÓN**************************/
            /*Se toma el sello de hora que indica la finalización de la transacción y se*/
            /*escribe en el fichero de tiempos de respuesta junto con el sello de hora que ha enviado el */
            /*terminal y que indica el inicio de la transacción. De esta forma se podrá calcular */
            /*el tiempo de respuesta en el recuento de resultados*/
            ftime(&sellohora);
            fprintf(f_tr_deli,"\n %d %d %d %d %d %d ",men.tran.delivery.w_id,men.tran.delivery.d_id,men.tran.delivery.seg,men.tran.delivery.mseg,sellohora.time,sellohora.millitm);
            /*Se escribe en el fichero de resultados el sollo de hora de finalización*/
            fprintf(f_res_deli, "Terminada a las: %d %d\n\n", sellohora.time, sellohora.millitm);

            // fprintf(stdout, "\tDone.\n");

            /*SEGUNDO SELLO DE HORA */
            ftime (&sellohora2);
            /*RESULTADO DE LA TRANSACCION */
            /*Imprimir pantalla de menú */
            if ( prt_screen == 1 )
                pant_delivery_menu (&men.tran.delivery);
            /*Se calcula el tiempo de respuesta (encolado) y se escribe en la bitácora */
            // fprintf (flog, "%f ", resta_tiempos (&sellohora, &sellohora2));

            /* Se calcula el tiempo de pensar y se escribe en la bitácora */
            tpensar = (int) aleat_tpensar (TMP_DELIVERY, estado[E_TP_DELIVERY]);
            if ( ! x_failed )
            {
                fprintf (flog, "%d ", tpensar);
            }
            /*TIEMPO DE PENSAR */
            sleep (tpensar);
            if ( ! x_failed )
            {
                fprintf (flog, "0 0 0 ");
            }
				tx_delivery++;
            break;

        case STOCK_LEVEL:			/********TRANSACCION STOCK_LEVEL*********/
            men.tipo = tipo;	/*Tipo de transección que enviamos */
            men.id = cod_term;	/*Idenentificador de terminal */


            /*Pantalla de introducción de datos */
            if ( prt_screen == 1 )
                pant_stock_level_pet ();
            /*GENERACIÓN DE DATOS DE TRANSACCIÓN */
            genera_datos_stock_level (w, &men.tran.stock_level);
            /*TIEMPO DE TECALDO */
            sleep (TT_STOCK_LEVEL);
            /*Mostrar datos introducidos */
            if ( prt_screen == 1 )
                pant_stock_level_muest (&men.tran.stock_level);

            /*PRIMER SELLO DE HORA */
            ftime (&sellohora);
            /*Se imprime el sello de hora */
            // fprintf (flog, "%d %d ", sellohora.time, sellohora.millitm);
            /*Mandar transacción */
            // msgsnd (colid, &men, sizeof (men) - sizeof (men.tipo), 0);
            /*Se envia la transacción y se espera a que el MT responda */
            operacion.sem_num = d_id - 1;
            operacion.sem_op = -1;
            operacion.sem_flg = 0;

            // semop (semid, &operacion, 1);	/*esperamos a que el semaforo este a 1 para recojer la respuesta */
            // msgrcv(colid, &men, sizeof(men)-sizeof(men.tipo),0,0);
            /********************** EJECUCIÓN DE TRANSACCIÓN *************************/


            if ( trans_stock_level(&men.tran.stock_level,clientela[men.id].shm) )
            {
                fprintf(ferr,"Trans Stock Level transaction rolled back\n");
                x_failed = 1;
            }
            else
            {
                ftime (&sellohora2);
                x_failed = 0;
                fprintf (flog, "\n*%d> %d %d ", tipo, sellohora.time, sellohora.millitm);
                fprintf (flog, "%d %d ", sellohora2.time, sellohora2.millitm);
                fprintf (flog, "%f ", resta_tiempos (&sellohora, &sellohora2));
                NewOrderTransactions++;
            }

            /*********************	RESPUESTA DE TRANSACCIÓN**************************/
            operacion.sem_num= clientela[men.id].ident;
            operacion.sem_op=1;  /*abrimos el semaforo: el terminal podrá acceder a los resultados*/
            operacion.sem_flg=0;
            // if (semop(clientela[men.id].semid, &operacion, 1) == -1) {
            /* Se ha producido un error al abrir el semáforo */
            //    fprintf(stderr, "Error al abrir el semáforo\n");
            //    fprintf(stderr, "Error: %s\n", strerror(errno));
            // }
            // fprintf(stdout, "\tDone.\n");
            /*y cerramos el semaforo para esperar otro mensaje */
            /*SEGUNDO SELLO DE HORA */
            ftime (&sellohora2);
            /*Imprimir pantalla de menu */
            if ( prt_screen == 1 )
               pant_stock_level_menu (&men.tran.stock_level);
            /*Se calcula el tiempo de respuesta y se escribe en la bitácora */
            // fprintf (flog, "%f ", resta_tiempos (&sellohora, &sellohora2));
            /* Se calcula el tiempo de pensar y se escribe en la bitácora */
            tpensar =
                (int) aleat_tpensar (TMP_STOCK_LEVEL, estado[E_TP_STOCK_LEVEL]);
            if ( ! x_failed )
            {
                fprintf (flog, "%d ", tpensar);
            }
            /*TIEMPO DE PENSAR */
            sleep (tpensar);
            if ( ! x_failed )
            {
                fprintf (flog, "0 0 0 ");
            }
				tx_stock_level++ ;
            break;

        default:		/*Se sale del programa en caso de que la selección del tipo */
            /*de transacción haya fallado */
            fprintf (out, "Aleat_int ha sobrepasado el rango\n");
            exit (-1);
        }			/* switch */
        /*Se toma el sello de hora de finalización de la transacción y */
        /*se escreibe en la bitácora                                 */
        ftime (&sellohora);
        if ( ! x_failed )
        {
            fprintf (flog, "%d %d ", sellohora.time, sellohora.millitm);
        }

        xx=0;
        tr_type = men.tipo ;
        dtcurrent(&timestamp) ;
    }				/* de while */

    /*Cuando el Controlador del Benchmark envía la señal SIGTERM se deja de enviar transacciones*/
    /*y se manda al TM un mensaje de desconexión.                                               */
    /* MENSAJE DE DESCONEXION DEL TM*/
    fprintf (out, "\nTerminal %d: ENVIANDO SOLICITUD DE DESCONEXION ... \n", cod_term);
    /*Escribimos el mensaje de desconexión*/
    men.tipo = MSGTRM;		/*tipo de mensaje: mensaje de terminal */
    men.tran.msgtrm.codctl = DESCONECTAR;	/*de desconexión */
    men.id = cod_term;		/*identificador de terminal */

    /*forzamos el valor del semaforo a 0*/
    //if (semctl (semid, d_id - 1, SETVAL, 0) == -1)
    //{
    //    fprintf (out, "EROR AL ASIGNAR VALOR AL SEMAFORO\n");
    //};

    /*Se envia el mensaje de desconexión*/
    //msgsnd (colid, &men, sizeof (men) - sizeof (men.tipo), 0);
    /*Se espera a que el MT responda */
    operacion.sem_num = d_id - 1;
    operacion.sem_op = -1;
    operacion.sem_flg = 0;

/*
 *      EXEC SQL DISCONNECT current;
 */
#line 2611 "client.ec"
  {
#line 2611 "client.ec"
  sqli_connect_close(3, (char *)0, 0, 0);
#line 2611 "client.ec"
  }
    fprintf (out, "DESCONECTADO DEL SERVIDOR\n");


    /*Removing semaphores*/
// diego: Now this is done in bench.c.
// if (semctl(semid,d_id-1,IPC_RMID,0) == -1){
    // fprintf(out,"PROBLEMAS PARA BORRAR EL SEMAFORO EN LA DESCONEXIÓN\n");
    // switch(errno){
    // case EIDRM: fprintf(out,"El semaforo ya estaba eliminada\n");
    // break;
    // case EINVAL: fprintf(out,"Valor invalido de semid\n");
    // break;
    // }
// }


    /*Desconectamos de la memoria compartida*/
    if (shmdt (shm) == -1)
    {
        fprintf (out, "PROBLEMAS PARA DESENGANCHARSE DE MEMORIA EN LA DESCONEXIÓN\n");
        switch (errno)
        {
        case EIDRM:
            fprintf (out, "La memoria ya estaba eliminada\n");
            break;
        case EINVAL:
            fprintf (out, "Valor invalido de shmdid\n");
            break;
        }
    }
    /*Eliminamos la memoria compartida */
    if (shmctl (shmid, IPC_RMID, 0) == -1)
    {
        fprintf (out, "PROBLEMAS PARA BORRAR MEMORIA EN LA DESCONEXIÓN\n");
        switch (errno)
        {
        case EIDRM:
            fprintf (out, "La memoria ya estaba eliminada\n");
            break;
        case EINVAL:
            fprintf (out, "Valor invalido de shmid\n");
            break;
        }
    };

    fprintf (out, "ENLACES BORRADOS\n");
    fprintf (out, "MOVIENDO BITÁCORA... ");

    fflush (flog);
    fclose (flog);

    /*Se mueve la bitácora al directorio VARDIR. Se introduce la orden en */
    /*la cadena ssystem                                                   */

    strcpy (filenameBuffer, VARDIR);
    sprintf (ssystem, "cp %s/%s %s", TPC_TEMPDIR,n_fichero, filenameBuffer);
    if (system (ssystem) != 0)
        fprintf (stderr, "clien: Error en la ejecucion del comando %s.\n", ssystem);

    sprintf (ssystem, "rm %s/%s",TPC_TEMPDIR,n_fichero);
    if (system (ssystem) != 0)
        fprintf (stderr, "clien: Error en la ejecucion del comando %s\n", ssystem);
    fprintf (out, "OK\n");
    fprintf (out, "TERMINAL %d APAGADO\n\n", cod_term);

    fclose (out);

}				/*main */

void sigterm ()
{
    /* ---------------------------------------------- *\
    |* Función de tratamiento de la señal SIGTERM     *|
    |* ---------------------------------------------- *|
    |* Modifica el flag que hará que se dejen de      *|
    |* enviar transacciones cuando llege la señal     *|
    |* SIGTERM                                        *|
    \* ---------------------------------------------- */
    if (signal (SIGTERM, sigterm) == SIG_ERR)
    {
        fprintf (out, "error en signal (SIGTERM)\n");
        exit (-1);
    }

    flag = 1;			/*Modificación del flag */
    fprintf (out, "INICIANDO EL PROCESO DE APAGADO DEL TERMINAL %d ...\n",
             cod_term);
    fprintf (out, "ESTOY REALIZANDO TRANSACCION nº %d\n", tipo);
}

void ctl_c ()
{
    /* ---------------------------------------------- *\
    |* Función de tratamiento de la señal SIGINT      *|
    |* ---------------------------------------------- *|
    |* No realiza ninguna función. Su función en que  *|
    |* el ETR no se vea afectado por el ctrl-c        *|
    |* que introduce el usuario para parar el test.   *|
    \* ---------------------------------------------- */
    if (signal (SIGINT, ctl_c) == SIG_ERR)
    {
        fprintf (out, "Error en signal (SIGINT)\n");
        exit (-1);
    }
}

int trans_new_order(struct tnew_order_men *new_order, union tshm *shm)
{
    /* ---------------------------------------------------------------- *\
    |* Función que implementa la transacción New-Order según el perfil  *|
    |* de la cláusula 2.4 del TPC-C.                                    *|
    |*------------------------------------------------------------------*|
    |* Parámetro new_order: puntero a la estructura de mensaje recibida.*|
    |* Parámetro shm: Puntero a la memoria compartida donde se escriben.*|
    |* losresultados.                                                   *|
    \* ---------------------------------------------------------------- */

    int i;
    double sum_amount; /*Suma de cantidades de artículo*/

    getfechahora(o_entry_d); /*Se toma la fecha y la hora del sistema*/
    /******RESPUESTA EN MEMORIA COMPARTIDA***/
    strcpy(shm->new_order.o_entry_d,o_entry_d);

    o_ol_cnt=0; /*Se inicializa el contador de artículos de la orden*/

    /*Extracción de datos de la estructura de mensaje recibida*/
    w_id=new_order->w_id;
    d_id=new_order->d_id;
    c_id=new_order->c_id;

/*
 *     EXEC SQL BEGIN; **COMIENZO DE TRANSACCION**
 */
#line 2743 "client.ec"
  {
#line 2743 "client.ec"
  sqli_trans_begin2((mint)1);
#line 2743 "client.ec"
  }
	// tno_01
/*
 * 	EXEC SQL EXECUTE ps_new_order_01 INTO :w_tax, :c_discount, :c_last, :c_credit
 * 	USING :w_id,:w_id,:d_id,:c_id;
 */
#line 2745 "client.ec"
  {
#line 2746 "client.ec"
  static ifx_sqlvar_t _sqibind[] = 
    {
      { 102, sizeof(w_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(w_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(d_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(c_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
#line 2746 "client.ec"
    };
  static ifx_sqlda_t _SD0 = { 4, _sqibind, {0}, 4, 0 };
  static ifx_sqlvar_t _sqobind[] = 
    {
      { 104, sizeof(w_tax), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 104, sizeof(c_discount), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 100, 17, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 100, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
#line 2746 "client.ec"
    };
  static ifx_sqlda_t _SD1 = { 4, _sqobind, {0}, 4, 0 };
#line 2746 "client.ec"
  _sqibind[0].sqldata = (char *) &w_id;
#line 2746 "client.ec"
  _sqibind[1].sqldata = (char *) &w_id;
#line 2746 "client.ec"
  _sqibind[2].sqldata = (char *) &d_id;
#line 2746 "client.ec"
  _sqibind[3].sqldata = (char *) &c_id;
#line 2746 "client.ec"
  _sqobind[0].sqldata = (char *) &w_tax;
#line 2746 "client.ec"
  _sqobind[1].sqldata = (char *) &c_discount;
#line 2746 "client.ec"
  _sqobind[2].sqldata = c_last;
#line 2746 "client.ec"
  _sqobind[3].sqldata = c_credit;
  sqli_exec(ESQLINTVERSION, sqli_curs_locate(ESQLINTVERSION, _Cn1, 769), &_SD0, (char *)0, (struct value *)0, &_SD1, (char *)0, (struct value *)0, 0);
#line 2746 "client.ec"
  }

    if (sqlca.sqlcode<0)
    {
        /********ERROR*********/
        fprintf(ferr, "NEW - ORDER linea 1\n");
        fprintf(ferr, "SE HA PRODUCIDO UN ERROR AL SELECCIAR EN WARE Y CUST\n");
        fprintf(ferr, "TIPO DE ERROR: %d\n", sqlca.sqlcode);
        fprintf(ferr, "      %d\n", sqlca.sqlerrd[1]);
        fprintf(ferr, "VALORES DE LOS CAMPOS:\n");
        fprintf(ferr, "w_id= %d, c_w_id = %d, c_d_id = %d, c_id = %d\n", w_id, w_id, d_id, c_id);
/*
 *         EXEC SQL ROLLBACK; **Se redhaza la transacción**
 */
#line 2757 "client.ec"
  {
#line 2757 "client.ec"
  sqli_trans_rollback();
#line 2757 "client.ec"
  }
        shm->new_order.o_ol_cnt=o_ol_cnt; /*se indica en la respuesta que la transacción */
        /*ha sido cancelada*/
        return -1;
    } /* if */
    /*****RESPUESTA******/
    shm->new_order.w_tax=w_tax;
    shm->new_order.c_discount=c_discount;
    strcpy(shm->new_order.c_last,c_last);
    strcpy(shm->new_order.c_credit,c_credit);
    /********************/

    /*Se actualiza el número para la siguiente orden de ese distrito*/
	//ps_new_order_02
/*
 * 	EXEC SQL EXECUTE ps_new_order_02 INTO :d_next_o_id, :d_tax
 * 	USING :d_id,:w_id;
 */
#line 2771 "client.ec"
  {
#line 2772 "client.ec"
  static ifx_sqlvar_t _sqibind[] = 
    {
      { 102, sizeof(d_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(w_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
#line 2772 "client.ec"
    };
  static ifx_sqlda_t _SD0 = { 2, _sqibind, {0}, 2, 0 };
  static ifx_sqlvar_t _sqobind[] = 
    {
      { 102, sizeof(d_next_o_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 104, sizeof(d_tax), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
#line 2772 "client.ec"
    };
  static ifx_sqlda_t _SD1 = { 2, _sqobind, {0}, 2, 0 };
#line 2772 "client.ec"
  _sqibind[0].sqldata = (char *) &d_id;
#line 2772 "client.ec"
  _sqibind[1].sqldata = (char *) &w_id;
#line 2772 "client.ec"
  _sqobind[0].sqldata = (char *) &d_next_o_id;
#line 2772 "client.ec"
  _sqobind[1].sqldata = (char *) &d_tax;
  sqli_exec(ESQLINTVERSION, sqli_curs_locate(ESQLINTVERSION, _Cn2, 769), &_SD0, (char *)0, (struct value *)0, &_SD1, (char *)0, (struct value *)0, 0);
#line 2772 "client.ec"
  }

    if (sqlca.sqlcode<0)
    {
        /********ERROR*********/
        fprintf(ferr, "NEW - ORDER linea 2\n");
        fprintf(ferr, "SE HA PRODUCIDO UN ERROR AL SELECIONAR EN DIST.\n");
        fprintf(ferr, "TIPO DE ERROR: %d\n", sqlca.sqlcode);
        fprintf(ferr, "      %d\n", sqlca.sqlerrd[1]);
        fprintf(ferr, "VALORES DE LOS CAMPOS:\n");
        fprintf(ferr, "d_id= %d, d_w_id = %d\n", d_id, w_id);
/*
 *         EXEC SQL ROLLBACK;
 */
#line 2783 "client.ec"
  {
#line 2783 "client.ec"
  sqli_trans_rollback();
#line 2783 "client.ec"
  }
        shm->new_order.o_ol_cnt=o_ol_cnt;
        return -1;
    } /* if */

    /**RESPUESTA*****/
    shm->new_order.d_tax=d_tax;
    shm->new_order.o_id=d_next_o_id;
    /****************/

/*
 * 	EXEC SQL EXECUTE pu_new_order_01
 * 	USING :d_next_o_id,:d_id,:w_id;
 */
#line 2793 "client.ec"
  {
#line 2794 "client.ec"
  static ifx_sqlvar_t _sqibind[] = 
    {
      { 102, sizeof(d_next_o_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(d_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(w_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
#line 2794 "client.ec"
    };
  static ifx_sqlda_t _SD0 = { 3, _sqibind, {0}, 3, 0 };
#line 2794 "client.ec"
  _sqibind[0].sqldata = (char *) &d_next_o_id;
#line 2794 "client.ec"
  _sqibind[1].sqldata = (char *) &d_id;
#line 2794 "client.ec"
  _sqibind[2].sqldata = (char *) &w_id;
  sqli_exec(ESQLINTVERSION, sqli_curs_locate(ESQLINTVERSION, _Cn3, 769), &_SD0, (char *)0, (struct value *)0, (ifx_sqlda_t *)0, (char *)0, (struct value *)0, 0);
#line 2794 "client.ec"
  }

    if (sqlca.sqlcode<0)
    {
        /********ERROR*********/
        fprintf(ferr, "NEW - ORDER linea 3\n");
        fprintf(ferr, "SE HA PRODUCIDO UN ERROR AL ACTUALIZAR DIST.\n");
        fprintf(ferr, "TIPO DE ERROR: %d\n", sqlca.sqlcode);
        fprintf(ferr, "      %d\n", sqlca.sqlerrd[1]);
        fprintf(ferr, "VALORES DE LOS CAMPOS:\n");
        fprintf(ferr, "d_id= %d, d_w_id = %d\n", d_id, w_id);
/*
 *         EXEC SQL ROLLBACK;
 */
#line 2805 "client.ec"
  {
#line 2805 "client.ec"
  sqli_trans_rollback();
#line 2805 "client.ec"
  }
        shm->new_order.o_ol_cnt=o_ol_cnt;
        return -1;
    } /* if */

    sum_amount=0;
    o_id = d_next_o_id;
    o_all_local=1;

    /*se inicializa la fila de oorder suponiendo que tódos los artículos son locales: o_all_local=1*/
/*
 * 	EXEC SQL EXECUTE pi_new_order_01
 * 	USING :o_id,:d_id,:w_id,:c_id,:o_entry_d,:o_all_local ;
 */
#line 2815 "client.ec"
  {
#line 2816 "client.ec"
  static ifx_sqlvar_t _sqibind[] = 
    {
      { 102, sizeof(o_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(d_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(w_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(c_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 100, 21, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(o_all_local), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
#line 2816 "client.ec"
    };
  static ifx_sqlda_t _SD0 = { 6, _sqibind, {0}, 6, 0 };
#line 2816 "client.ec"
  _sqibind[0].sqldata = (char *) &o_id;
#line 2816 "client.ec"
  _sqibind[1].sqldata = (char *) &d_id;
#line 2816 "client.ec"
  _sqibind[2].sqldata = (char *) &w_id;
#line 2816 "client.ec"
  _sqibind[3].sqldata = (char *) &c_id;
#line 2816 "client.ec"
  _sqibind[4].sqldata = o_entry_d;
#line 2816 "client.ec"
  _sqibind[5].sqldata = (char *) &o_all_local;
  sqli_exec(ESQLINTVERSION, sqli_curs_locate(ESQLINTVERSION, _Cn4, 769), &_SD0, (char *)0, (struct value *)0, (ifx_sqlda_t *)0, (char *)0, (struct value *)0, 0);
#line 2816 "client.ec"
  }
	
    if (sqlca.sqlcode<0)
    {
        /********ERROR*********/
        fprintf(ferr, "NEW - ORDER linea 4\n");
        fprintf(ferr, "SE HA PRODUCIDO UN ERROR INSER EN ORDERR.\n");
        fprintf(ferr, "TIPO DE ERROR: %d\n", sqlca.sqlcode);
        fprintf(ferr, "      %d\n", sqlca.sqlerrd[1]);
        fprintf(ferr, "VALORES DE LOS CAMPOS:\n");
        fprintf(ferr, "o_id = %d, d_id = %d, w_id = %d, c_id = %d, o_entry_d = %d, o_all_local = %d\n", o_id, d_id, w_id, c_id, o_entry_d, o_all_local);
/*
 *         EXEC SQL ROLLBACK;
 */
#line 2827 "client.ec"
  {
#line 2827 "client.ec"
  sqli_trans_rollback();
#line 2827 "client.ec"
  }
        shm->new_order.o_ol_cnt=o_ol_cnt;
        return -1;
    } /* if */

    /*Se inserta una nueva fila en new_order para reflejar la transacción*/
/*
 * 	EXEC SQL EXECUTE pi_new_order_02
 * 	USING :o_id,:d_id,:w_id;
 */
#line 2833 "client.ec"
  {
#line 2834 "client.ec"
  static ifx_sqlvar_t _sqibind[] = 
    {
      { 102, sizeof(o_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(d_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(w_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
#line 2834 "client.ec"
    };
  static ifx_sqlda_t _SD0 = { 3, _sqibind, {0}, 3, 0 };
#line 2834 "client.ec"
  _sqibind[0].sqldata = (char *) &o_id;
#line 2834 "client.ec"
  _sqibind[1].sqldata = (char *) &d_id;
#line 2834 "client.ec"
  _sqibind[2].sqldata = (char *) &w_id;
  sqli_exec(ESQLINTVERSION, sqli_curs_locate(ESQLINTVERSION, _Cn5, 769), &_SD0, (char *)0, (struct value *)0, (ifx_sqlda_t *)0, (char *)0, (struct value *)0, 0);
#line 2834 "client.ec"
  }
    if (sqlca.sqlcode<0)
    {
        /********ERROR*********/
        fprintf(ferr, "NEW - ORDER linea 5\n");
        fprintf(ferr, "SE HA PRODUCIDO UN ERROR INSER EN ORDER_LINE.\n");
        fprintf(ferr, "TIPO DE ERROR: %d\n", sqlca.sqlcode);
        fprintf(ferr, "      %d\n", sqlca.sqlerrd[1]);
        fprintf(ferr, "VALORES DE LOS CAMPOS:\n");
        fprintf(ferr, "o_id = %d, d_id = %d, w_id = %d\n", o_id, d_id, w_id);
/*
 *         EXEC SQL ROLLBACK;
 */
#line 2844 "client.ec"
  {
#line 2844 "client.ec"
  sqli_trans_rollback();
#line 2844 "client.ec"
  }
        shm->new_order.o_ol_cnt=o_ol_cnt;
        return -1;
    } /* if */

    /************* procesamos cada artículo de la orden***************/

    i=0;
    while((i<15) && (new_order->item[i].flag==1))   /*mientras no se llegue al artículo 15 y siga */
    {
        /*habiendo artículos en el vector             */
        /*extracción los datos del mensaje*/
        ol_i_id=new_order->item[i].ol_i_id;
        ol_supply_w_id=new_order->item[i].ol_supply_w_id;
        ol_quantity=new_order->item[i].ol_quantity;
        ol_number = i+1;

/*
 * 			EXEC SQL EXECUTE ps_new_order_03 INTO :i_price, :i_name, :i_data
 * 			USING :ol_i_id;
 */
#line 2861 "client.ec"
  {
#line 2862 "client.ec"
  static ifx_sqlvar_t _sqibind[] = 
    {
      { 102, sizeof(ol_i_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
#line 2862 "client.ec"
    };
  static ifx_sqlda_t _SD0 = { 1, _sqibind, {0}, 1, 0 };
  static ifx_sqlvar_t _sqobind[] = 
    {
      { 104, sizeof(i_price), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 100, 25, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 100, 51, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
#line 2862 "client.ec"
    };
  static ifx_sqlda_t _SD1 = { 3, _sqobind, {0}, 3, 0 };
#line 2862 "client.ec"
  _sqibind[0].sqldata = (char *) &ol_i_id;
#line 2862 "client.ec"
  _sqobind[0].sqldata = (char *) &i_price;
#line 2862 "client.ec"
  _sqobind[1].sqldata = i_name;
#line 2862 "client.ec"
  _sqobind[2].sqldata = i_data;
  sqli_exec(ESQLINTVERSION, sqli_curs_locate(ESQLINTVERSION, _Cn6, 769), &_SD0, (char *)0, (struct value *)0, &_SD1, (char *)0, (struct value *)0, 0);
#line 2862 "client.ec"
  }

        if (sqlca.sqlcode==NO_HAY_LINEAS)
        {
            /******ROLLBACK DE TRANSACCION POR ARTÏCULO INVÁLIDO*******/
            shm->new_order.ctl=-1; /**Indicación de transaccción rechazada**/
/*
 *             EXEC SQL ROLLBACK WORK;
 */
#line 2868 "client.ec"
  {
#line 2868 "client.ec"
  sqli_trans_rollback();
#line 2868 "client.ec"
  }
            shm->new_order.o_ol_cnt=o_ol_cnt;
            return(0);
        }

        if (sqlca.sqlcode<0)
        {
            /*Otro error distinto al anterior*/
            fprintf(ferr, "NEW - ORDER linea 6\n");
            fprintf(ferr, "SE HA PRODUCIDO UN ERROR EN SELECT ITEM.\n");
            fprintf(ferr, "TIPO DE ERROR: %d\n", sqlca.sqlcode);
            fprintf(ferr, "      %d\n", sqlca.sqlerrd[1]);
            fprintf(ferr, "VALORES DE LOS CAMPOS:\n");
            fprintf(ferr, "i_id = %d\n", i_id);
/*
 *             EXEC SQL ROLLBACK;
 */
#line 2882 "client.ec"
  {
#line 2882 "client.ec"
  sqli_trans_rollback();
#line 2882 "client.ec"
  }
            shm->new_order.o_ol_cnt=o_ol_cnt;
            return -1;
        } /* if */
        /**************************************/
        /***RESPUESTA***/
        shm->new_order.item[i].i_price=i_price;
        strcpy(shm->new_order.item[i].i_name,i_name);
        /***************/
			// ps_new_order_04
/*
 * 			EXEC SQL EXECUTE ps_new_order_04
 * 			INTO :s_quantity, :s_data, :s_dist_01, :s_dist_02, :s_dist_03, :s_dist_04, :s_dist_05, :s_dist_06, :s_dist_07, :s_dist_08, :s_dist_09, :s_dist_10
 * 			USING :ol_i_id,:ol_supply_w_id;
 */
#line 2892 "client.ec"
  {
#line 2894 "client.ec"
  static ifx_sqlvar_t _sqibind[] = 
    {
      { 102, sizeof(ol_i_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(ol_supply_w_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
#line 2894 "client.ec"
    };
  static ifx_sqlda_t _SD0 = { 2, _sqibind, {0}, 2, 0 };
  static ifx_sqlvar_t _sqobind[] = 
    {
      { 102, sizeof(s_quantity), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 100, 51, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 100, 25, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 100, 25, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 100, 25, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 100, 25, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 100, 25, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 100, 25, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 100, 25, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 100, 25, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 100, 25, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 100, 25, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
#line 2894 "client.ec"
    };
  static ifx_sqlda_t _SD1 = { 12, _sqobind, {0}, 12, 0 };
#line 2894 "client.ec"
  _sqibind[0].sqldata = (char *) &ol_i_id;
#line 2894 "client.ec"
  _sqibind[1].sqldata = (char *) &ol_supply_w_id;
#line 2894 "client.ec"
  _sqobind[0].sqldata = (char *) &s_quantity;
#line 2894 "client.ec"
  _sqobind[1].sqldata = s_data;
#line 2894 "client.ec"
  _sqobind[2].sqldata = s_dist_01;
#line 2894 "client.ec"
  _sqobind[3].sqldata = s_dist_02;
#line 2894 "client.ec"
  _sqobind[4].sqldata = s_dist_03;
#line 2894 "client.ec"
  _sqobind[5].sqldata = s_dist_04;
#line 2894 "client.ec"
  _sqobind[6].sqldata = s_dist_05;
#line 2894 "client.ec"
  _sqobind[7].sqldata = s_dist_06;
#line 2894 "client.ec"
  _sqobind[8].sqldata = s_dist_07;
#line 2894 "client.ec"
  _sqobind[9].sqldata = s_dist_08;
#line 2894 "client.ec"
  _sqobind[10].sqldata = s_dist_09;
#line 2894 "client.ec"
  _sqobind[11].sqldata = s_dist_10;
  sqli_exec(ESQLINTVERSION, sqli_curs_locate(ESQLINTVERSION, _Cn7, 769), &_SD0, (char *)0, (struct value *)0, &_SD1, (char *)0, (struct value *)0, 0);
#line 2894 "client.ec"
  }
        if (sqlca.sqlcode<0)
        {
            /********ERROR*********/
            fprintf(ferr, "NEW - ORDER linea 7\n");
            fprintf(ferr, "SE HA PRODUCIDO UN ERROR EN SELECT STOCK.\n");
            fprintf(ferr, "TIPO DE ERROR: %d\n", sqlca.sqlcode);
            fprintf(ferr, "      %d\n", sqlca.sqlerrd[1]);
            fprintf(ferr, "VALORES DE LOS CAMPOS:\n");
            fprintf(ferr, "s_i_id = %d, s_w_id = %d, s_w_id = %d\n", ol_i_id, s_w_id, ol_supply_w_id);
/*
 *             EXEC SQL ROLLBACK;
 */
#line 2904 "client.ec"
  {
#line 2904 "client.ec"
  sqli_trans_rollback();
#line 2904 "client.ec"
  }
            shm->new_order.o_ol_cnt=o_ol_cnt;
            return -1;
        } /* if */
        /**RESPUESTA**/
        shm->new_order.item[i].s_quantity=s_quantity;
        /*************/
        switch(d_id)
        {
        case 1:
            strcpy(ol_dist_info,s_dist_01);
            break;
        case 2:
            strcpy(ol_dist_info,s_dist_02);
            break;
        case 3:
            strcpy(ol_dist_info,s_dist_03);
            break;
        case 4:
            strcpy(ol_dist_info,s_dist_04);
            break;
        case 5:
            strcpy(ol_dist_info,s_dist_05);
            break;
        case 6:
            strcpy(ol_dist_info,s_dist_06);
            break;
        case 7:
            strcpy(ol_dist_info,s_dist_07);
            break;
        case 8:
            strcpy(ol_dist_info,s_dist_08);
            break;
        case 9:
            strcpy(ol_dist_info,s_dist_09);
            break;
        case 10:
            strcpy(ol_dist_info,s_dist_10);
            break;
        } /* switch */

        if (s_quantity>=ol_quantity+10)   /*Se actualiza el Stock del artículo*/
        {
            s_quantity=s_quantity-ol_quantity;
/*
 * 				EXEC SQL EXECUTE pu_new_order_07
 * 				USING :s_quantity, :ol_i_id,:ol_supply_w_id;
 */
#line 2948 "client.ec"
  {
#line 2949 "client.ec"
  static ifx_sqlvar_t _sqibind[] = 
    {
      { 102, sizeof(s_quantity), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(ol_i_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(ol_supply_w_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
#line 2949 "client.ec"
    };
  static ifx_sqlda_t _SD0 = { 3, _sqibind, {0}, 3, 0 };
#line 2949 "client.ec"
  _sqibind[0].sqldata = (char *) &s_quantity;
#line 2949 "client.ec"
  _sqibind[1].sqldata = (char *) &ol_i_id;
#line 2949 "client.ec"
  _sqibind[2].sqldata = (char *) &ol_supply_w_id;
  sqli_exec(ESQLINTVERSION, sqli_curs_locate(ESQLINTVERSION, _Cn15, 769), &_SD0, (char *)0, (struct value *)0, (ifx_sqlda_t *)0, (char *)0, (struct value *)0, 0);
#line 2949 "client.ec"
  }
            if (sqlca.sqlcode<0)
            {
                /********ERROR*********/
                fprintf(ferr, "NEW - ORDER linea 7\n");
                fprintf(ferr, "SE HA PRODUCIDO UN ERROR EN SELECT STOCK.\n");
                fprintf(ferr, "TIPO DE ERROR: %d\n", sqlca.sqlcode);
                fprintf(ferr, "      %s\n", sqlca.sqlerrm);
                fprintf(ferr, "VALORES DE LOS CAMPOS:\n");
                fprintf(ferr, "s_i_id = %d, s_w_id = %d\n", ol_i_id, ol_supply_w_id);
/*
 *                 EXEC SQL ROLLBACK;
 */
#line 2959 "client.ec"
  {
#line 2959 "client.ec"
  sqli_trans_rollback();
#line 2959 "client.ec"
  }
                shm->new_order.o_ol_cnt=o_ol_cnt;
                return -1;
            } /* if */
        }
        else     /*Se renueba el stock del artículo*/
        {
            s_quantity=(s_quantity-ol_quantity)+91;

				// pu_new_order_02
/*
 * 				EXEC SQL EXECUTE pu_new_order_02
 * 				USING :s_quantity,:ol_i_id,:ol_supply_w_id;
 */
#line 2969 "client.ec"
  {
#line 2970 "client.ec"
  static ifx_sqlvar_t _sqibind[] = 
    {
      { 102, sizeof(s_quantity), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(ol_i_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(ol_supply_w_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
#line 2970 "client.ec"
    };
  static ifx_sqlda_t _SD0 = { 3, _sqibind, {0}, 3, 0 };
#line 2970 "client.ec"
  _sqibind[0].sqldata = (char *) &s_quantity;
#line 2970 "client.ec"
  _sqibind[1].sqldata = (char *) &ol_i_id;
#line 2970 "client.ec"
  _sqibind[2].sqldata = (char *) &ol_supply_w_id;
  sqli_exec(ESQLINTVERSION, sqli_curs_locate(ESQLINTVERSION, _Cn8, 769), &_SD0, (char *)0, (struct value *)0, (ifx_sqlda_t *)0, (char *)0, (struct value *)0, 0);
#line 2970 "client.ec"
  }
            if (sqlca.sqlcode<0)
            {
                /********ERROR*********/
                fprintf(ferr, "NEW - ORDER linea 8\n");
                fprintf(ferr, "SE HA PRODUCIDO UN ERROR EN UPDATE STOCK pu_new_order_02.\n");
                fprintf(ferr, "TIPO DE ERROR: %d\n", sqlca.sqlcode);
                fprintf(ferr, "      %d\n", sqlca.sqlerrd[1]);
                fprintf(ferr, "VALORES DE LOS CAMPOS:\n");
                fprintf(ferr, "s_i_id = %d, s_w_id = %d\n", ol_i_id, ol_supply_w_id);
/*
 *                 EXEC SQL ROLLBACK;
 */
#line 2980 "client.ec"
  {
#line 2980 "client.ec"
  sqli_trans_rollback();
#line 2980 "client.ec"
  }
                shm->new_order.o_ol_cnt=o_ol_cnt;
                return -1;
            } /* if */
        }

		// pu_new_order_03
/*
 * 		EXEC SQL EXECUTE pu_new_order_03
 * 		USING :s_ytd,:ol_quantity,:s_order_cnt,:ol_i_id,:ol_supply_w_id ;
 */
#line 2987 "client.ec"
  {
#line 2988 "client.ec"
  static ifx_sqlvar_t _sqibind[] = 
    {
      { 105, sizeof(s_ytd), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(ol_quantity), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(s_order_cnt), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(ol_i_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(ol_supply_w_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
#line 2988 "client.ec"
    };
  static ifx_sqlda_t _SD0 = { 5, _sqibind, {0}, 5, 0 };
#line 2988 "client.ec"
  _sqibind[0].sqldata = (char *) &s_ytd;
#line 2988 "client.ec"
  _sqibind[1].sqldata = (char *) &ol_quantity;
#line 2988 "client.ec"
  _sqibind[2].sqldata = (char *) &s_order_cnt;
#line 2988 "client.ec"
  _sqibind[3].sqldata = (char *) &ol_i_id;
#line 2988 "client.ec"
  _sqibind[4].sqldata = (char *) &ol_supply_w_id;
  sqli_exec(ESQLINTVERSION, sqli_curs_locate(ESQLINTVERSION, _Cn9, 769), &_SD0, (char *)0, (struct value *)0, (ifx_sqlda_t *)0, (char *)0, (struct value *)0, 0);
#line 2988 "client.ec"
  }

        if (sqlca.sqlcode<0)
        {
            /********ERROR*********/
            fprintf(ferr, "NEW - ORDER linea 9\n");
            fprintf(ferr, "SE HA PRODUCIDO UN ERROR EN UPDATE STOCK pu_new_order_03.\n");
            fprintf(ferr, "TIPO DE ERROR: %d\n", sqlca.sqlcode);
            fprintf(ferr, "      %d\n", sqlca.sqlerrm);
            fprintf(ferr, "VALORES DE LOS CAMPOS:\n");
            fprintf(ferr, "s_i_id = %d, s_w_id = %d\n", ol_i_id, ol_supply_w_id);
/*
 *             EXEC SQL ROLLBACK;
 */
#line 2999 "client.ec"
  {
#line 2999 "client.ec"
  sqli_trans_rollback();
#line 2999 "client.ec"
  }
            shm->new_order.o_ol_cnt=o_ol_cnt;
            return -1;
        } /* if */
        /*ARTICULO REMOTO*/
        if(ol_supply_w_id!=w_id)
        {
			// pu_new_order_04
/*
 * 			EXEC SQL EXECUTE pu_new_order_04
 * 			USING :s_remote_cnt,:s_order_cnt,:ol_i_id,:ol_supply_w_id;
 */
#line 3007 "client.ec"
  {
#line 3008 "client.ec"
  static ifx_sqlvar_t _sqibind[] = 
    {
      { 102, sizeof(s_remote_cnt), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(s_order_cnt), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(ol_i_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(ol_supply_w_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
#line 3008 "client.ec"
    };
  static ifx_sqlda_t _SD0 = { 4, _sqibind, {0}, 4, 0 };
#line 3008 "client.ec"
  _sqibind[0].sqldata = (char *) &s_remote_cnt;
#line 3008 "client.ec"
  _sqibind[1].sqldata = (char *) &s_order_cnt;
#line 3008 "client.ec"
  _sqibind[2].sqldata = (char *) &ol_i_id;
#line 3008 "client.ec"
  _sqibind[3].sqldata = (char *) &ol_supply_w_id;
  sqli_exec(ESQLINTVERSION, sqli_curs_locate(ESQLINTVERSION, _Cn10, 769), &_SD0, (char *)0, (struct value *)0, (ifx_sqlda_t *)0, (char *)0, (struct value *)0, 0);
#line 3008 "client.ec"
  }

            if (sqlca.sqlcode<0)
            {
                /********ERROR*********/
                fprintf(ferr, "NEW - ORDER linea 10\n");
                fprintf(ferr, "SE HA PRODUCIDO UN ERROR EN UPDATE STOCK pu_new_order_04.\n");
                fprintf(ferr, "TIPO DE ERROR: %d\n", sqlca.sqlcode);
                fprintf(ferr, "      %s\n", sqlca.sqlerrm);
                fprintf(ferr, "VALORES DE LOS CAMPOS:\n");
                fprintf(ferr, "s_i_id = %d, s_w_id = %d\n", ol_i_id, ol_supply_w_id);
/*
 *                 EXEC SQL ROLLBACK;
 */
#line 3019 "client.ec"
  {
#line 3019 "client.ec"
  sqli_trans_rollback();
#line 3019 "client.ec"
  }
                shm->new_order.o_ol_cnt=o_ol_cnt;
                return -1;
            } /* if */
            o_all_local=0;
        }/*de if*/

        /*Se comprueba si i_data contiene la cadena 'original'*/
        if ((strstr(i_data,"original") != (char *)NULL) && (strstr(s_data,"original") != (char *)NULL))
            shm->new_order.item[i].b_g= 'B';  /**RESPUESTA**/
        else shm->new_order.item[i].b_g= 'G'; /**RESPUESTA**/

        /*Se calcula la cuantia de la orden*/
        ol_amount=ol_quantity*i_price;
        shm->new_order.item[i].ol_amount=ol_amount; /**RESPUESTA**/
        sum_amount=sum_amount+ol_amount;

		// pi_new_order_03
/*
 * 		EXEC SQL EXECUTE pi_new_order_03
 * 		USING  :o_id, :d_id, :w_id, :ol_number, :ol_i_id, :ol_supply_w_id, :ol_quantity, :ol_amount, :ol_dist_info ;
 */
#line 3037 "client.ec"
  {
#line 3038 "client.ec"
  static ifx_sqlvar_t _sqibind[] = 
    {
      { 102, sizeof(o_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(d_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(w_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(ol_number), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(ol_i_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(ol_supply_w_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(ol_quantity), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 104, sizeof(ol_amount), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 100, 25, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
#line 3038 "client.ec"
    };
  static ifx_sqlda_t _SD0 = { 9, _sqibind, {0}, 9, 0 };
#line 3038 "client.ec"
  _sqibind[0].sqldata = (char *) &o_id;
#line 3038 "client.ec"
  _sqibind[1].sqldata = (char *) &d_id;
#line 3038 "client.ec"
  _sqibind[2].sqldata = (char *) &w_id;
#line 3038 "client.ec"
  _sqibind[3].sqldata = (char *) &ol_number;
#line 3038 "client.ec"
  _sqibind[4].sqldata = (char *) &ol_i_id;
#line 3038 "client.ec"
  _sqibind[5].sqldata = (char *) &ol_supply_w_id;
#line 3038 "client.ec"
  _sqibind[6].sqldata = (char *) &ol_quantity;
#line 3038 "client.ec"
  _sqibind[7].sqldata = (char *) &ol_amount;
#line 3038 "client.ec"
  _sqibind[8].sqldata = ol_dist_info;
  sqli_exec(ESQLINTVERSION, sqli_curs_locate(ESQLINTVERSION, _Cn11, 769), &_SD0, (char *)0, (struct value *)0, (ifx_sqlda_t *)0, (char *)0, (struct value *)0, 0);
#line 3038 "client.ec"
  }
        if (sqlca.sqlcode<0)
        {
            /********ERROR*********/
            fprintf(ferr, "NEW - ORDER linea 11\n");
            fprintf(ferr, "SE HA PRODUCIDO UN ERROR EN INSERT ORDER_LINE pi_new_order_03.\n");
            fprintf(ferr, "TIPO DE ERROR: %d\n", sqlca.sqlcode);
            fprintf(ferr, "      %d\n", sqlca.sqlerrd[1]);
            fprintf(ferr, "VALORES DE LOS CAMPOS:\n");
            fprintf(ferr, "ol_o_id = %d, ol_d_id = %d, ol_w_id = %d, ol_number = %d, ol_i_id = %d, ol_supply_w_id = %d, ol_quantity = %d, ol_amount = %f, ol_dist_info = %s\n", o_id, d_id, ol_w_id, ol_number);
/*
 *             EXEC SQL ROLLBACK;
 */
#line 3048 "client.ec"
  {
#line 3048 "client.ec"
  sqli_trans_rollback();
#line 3048 "client.ec"
  }
            shm->new_order.o_ol_cnt=o_ol_cnt;
            return -1;
        } /* if */
        i++; /*se incrementa el contador de artículos*/
    }/*de while*/

    o_ol_cnt=i; /*recuento de artículos*/
    /*Si algún artículo ha sido remoto se indica en la línea correspondiente*/
    if (o_all_local==0)
    {
		// pu_new_order_05
/*
 * 		EXEC SQL EXECUTE pu_new_order_05
 * 		USING :o_all_local,:o_id,:d_id,:w_id;
 */
#line 3060 "client.ec"
  {
#line 3061 "client.ec"
  static ifx_sqlvar_t _sqibind[] = 
    {
      { 102, sizeof(o_all_local), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(o_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(d_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(w_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
#line 3061 "client.ec"
    };
  static ifx_sqlda_t _SD0 = { 4, _sqibind, {0}, 4, 0 };
#line 3061 "client.ec"
  _sqibind[0].sqldata = (char *) &o_all_local;
#line 3061 "client.ec"
  _sqibind[1].sqldata = (char *) &o_id;
#line 3061 "client.ec"
  _sqibind[2].sqldata = (char *) &d_id;
#line 3061 "client.ec"
  _sqibind[3].sqldata = (char *) &w_id;
  sqli_exec(ESQLINTVERSION, sqli_curs_locate(ESQLINTVERSION, _Cn12, 769), &_SD0, (char *)0, (struct value *)0, (ifx_sqlda_t *)0, (char *)0, (struct value *)0, 0);
#line 3061 "client.ec"
  }

        if (sqlca.sqlcode<0)
        {
            /********ERROR*********/
            fprintf(ferr, "NEW - ORDER linea 12\n");
            fprintf(ferr, "SE HA PRODUCIDO UN ERROR AL ACTUALIZAR ORDERR pu_new_order_05.\n");
            fprintf(ferr, "TIPO DE ERROR: %d\n", sqlca.sqlcode);
            fprintf(ferr, "      %d\n", sqlca.sqlerrd[1]);
            fprintf(ferr, "VALORES DE LOS CAMPOS:\n");
            fprintf(ferr, "o_id = %d, o_d_id = %d, o_w_id = %d\n", o_id, d_id, w_id);
/*
 *             EXEC SQL ROLLBACK;
 */
#line 3072 "client.ec"
  {
#line 3072 "client.ec"
  sqli_trans_rollback();
#line 3072 "client.ec"
  }
            shm->new_order.o_ol_cnt=o_ol_cnt;
            return -1;
        } /* if */
    }/*de if*/

	// pu_new_order_06

/*
 * 	EXEC SQL EXECUTE pu_new_order_06
 * 	USING :o_ol_cnt,:o_id,:d_id,:w_id;
 */
#line 3080 "client.ec"
  {
#line 3081 "client.ec"
  static ifx_sqlvar_t _sqibind[] = 
    {
      { 102, sizeof(o_ol_cnt), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(o_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(d_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(w_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
#line 3081 "client.ec"
    };
  static ifx_sqlda_t _SD0 = { 4, _sqibind, {0}, 4, 0 };
#line 3081 "client.ec"
  _sqibind[0].sqldata = (char *) &o_ol_cnt;
#line 3081 "client.ec"
  _sqibind[1].sqldata = (char *) &o_id;
#line 3081 "client.ec"
  _sqibind[2].sqldata = (char *) &d_id;
#line 3081 "client.ec"
  _sqibind[3].sqldata = (char *) &w_id;
  sqli_exec(ESQLINTVERSION, sqli_curs_locate(ESQLINTVERSION, _Cn14, 769), &_SD0, (char *)0, (struct value *)0, (ifx_sqlda_t *)0, (char *)0, (struct value *)0, 0);
#line 3081 "client.ec"
  }

    if (sqlca.sqlcode<0)
    {
        /********ERROR*********/
        fprintf(ferr, "NEW - ORDER linea 13\n");
        fprintf(ferr, "SE HA PRODUCIDO UN ERROR AL ACTUALIZAR ORDERR pu_new_order_06.\n");
        fprintf(ferr, "TIPO DE ERROR: %d\n", sqlca.sqlcode);
        fprintf(ferr, "      %d\n", sqlca.sqlerrd[1]);
        fprintf(ferr, "VALORES DE LOS CAMPOS:\n");
        fprintf(ferr, "o_id = %d, o_d_id = %d, o_w_id = %d\n", o_id, d_id, w_id);
/*
 *         EXEC SQL ROLLBACK;
 */
#line 3092 "client.ec"
  {
#line 3092 "client.ec"
  sqli_trans_rollback();
#line 3092 "client.ec"
  }
        shm->new_order.o_ol_cnt=o_ol_cnt;
        return -1;
    } /* if */

    /**RESPUESTA**/
    shm->new_order.o_ol_cnt=o_ol_cnt;
    shm->new_order.total_amount=sum_amount*(1-c_discount)*(1+w_tax+d_tax);
    shm->new_order.ctl=0; /**Indicación de transacción realizada**/
    /*************/
    /*SE CONFURMA LA TRANSACCIÓN*/
/*
 *     EXEC SQL COMMIT WORK;
 */
#line 3103 "client.ec"
  {
#line 3103 "client.ec"
  sqli_trans_commit();
#line 3103 "client.ec"
  }
    /********ERROR*********/
    if (sqlca.sqlcode<0)
    {
        fprintf(ferr, "NEW - ORDER linea 14\n");
        fprintf(ferr, "SE HA PRODUCIDO UN ERROR EN EL COMMIT.\n");
        fprintf(ferr, "TIPO DE ERROR: %d\n", sqlca.sqlcode);
        fprintf(ferr, "      %s\n", sqlca.sqlerrm);
    } /* if */
    return(0);
} /*de trans_new_order*/

int trans_payment(struct tpayment_men *payment, union tshm *shm)
{
    /* ---------------------------------------------------------------- *\
    |* Función que implementa la transacción Payment según el perfil    *|
    |* de la cláusula 2.5 del TPC-C.                                    *|
    |*------------------------------------------------------------------*|
    |* Parámetro payment: puntero a la estructura de mensaje recibida.  *|
    |* Parámetro shm: Puntero a la memoria compartida donde se escriben.*|
    |* losresultados.                                                   *|
    \* ---------------------------------------------------------------- */

    int i;
    /*   Variable compartida       */
/*
 *     EXEC SQL BEGIN DECLARE SECTION;
 */
#line 3128 "client.ec"
#line 3129 "client.ec"
int cont;
/*
 *     EXEC SQL END DECLARE SECTION;
 */
#line 3130 "client.ec"


    /*Se extraen los datos de la memoria compartida*/
    w_id = payment->w_id;
    d_id = payment->d_id;
    c_w_id=payment->c_w_id;
    c_d_id=payment->c_d_id;
    h_amount = payment->h_amount;
    strcpy(c_last, payment->c_last);
    c_id = payment->c_id;

    getfechahora(h_date); /*Se toma la fecha y la hora del sistema*/

/*
 *     EXEC SQL BEGIN; **Se comienza la transacción**
 */
#line 3143 "client.ec"
  {
#line 3143 "client.ec"
  sqli_trans_begin2((mint)1);
#line 3143 "client.ec"
  }
/*
 *     EXEC SQL EXECUTE ps_payment_02
 * 	INTO :w_name, :w_street_1, :w_street_2, :w_city, :w_state, :w_zip
 * 	USING :w_id,:d_id;
 */
#line 3144 "client.ec"
  {
#line 3146 "client.ec"
  static ifx_sqlvar_t _sqibind[] = 
    {
      { 102, sizeof(w_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(d_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
#line 3146 "client.ec"
    };
  static ifx_sqlda_t _SD0 = { 2, _sqibind, {0}, 2, 0 };
  static ifx_sqlvar_t _sqobind[] = 
    {
      { 100, 11, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 100, 21, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 100, 21, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 100, 21, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 100, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 100, 10, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
#line 3146 "client.ec"
    };
  static ifx_sqlda_t _SD1 = { 6, _sqobind, {0}, 6, 0 };
#line 3146 "client.ec"
  _sqibind[0].sqldata = (char *) &w_id;
#line 3146 "client.ec"
  _sqibind[1].sqldata = (char *) &d_id;
#line 3146 "client.ec"
  _sqobind[0].sqldata = w_name;
#line 3146 "client.ec"
  _sqobind[1].sqldata = w_street_1;
#line 3146 "client.ec"
  _sqobind[2].sqldata = w_street_2;
#line 3146 "client.ec"
  _sqobind[3].sqldata = w_city;
#line 3146 "client.ec"
  _sqobind[4].sqldata = w_state;
#line 3146 "client.ec"
  _sqobind[5].sqldata = w_zip;
  sqli_exec(ESQLINTVERSION, sqli_curs_locate(ESQLINTVERSION, _Cn28, 769), &_SD0, (char *)0, (struct value *)0, &_SD1, (char *)0, (struct value *)0, 0);
#line 3146 "client.ec"
  }
    if (sqlca.sqlcode<0)
    {
        /*********ERROR*****************/
        fprintf(ferr, "PAYMENT linea 1\n");
        fprintf(ferr, "SE HA PRODUCIDO UN ERROR AL SELECCIAR EN WARE\n");
        fprintf(ferr, "TIPO DE ERROR: %d\n", sqlca.sqlcode);
        fprintf(ferr, "      %s\n", sqlca.sqlerrm);
        fprintf(ferr, "VALORES DE LOS CAMPOS:\n");
        fprintf(ferr, "w_id = %d\n", w_id);
/*
 *         EXEC SQL ROLLBACK; **Se rechaza la transacción en caso de error**
 */
#line 3156 "client.ec"
  {
#line 3156 "client.ec"
  sqli_trans_rollback();
#line 3156 "client.ec"
  }
        return -1;
    } /* if */

    /*********RESPUESTA*********/
    strcpy(shm->payment.w_street_1,w_street_1);
    strcpy(shm->payment.w_street_2,w_street_2);
    strcpy(shm->payment.w_city,w_city);
    strcpy(shm->payment.w_state,w_state);
    strcpy(shm->payment.w_zip,w_zip);


    //EXEC SQL UPDATE warehouse
	//SET w_ytd = w_ytd + :h_amount
	//WHERE w_id = :w_id;
/*
 * 	EXEC SQL EXECUTE pu_payment_01 USING :h_amount,:w_id;
 */
#line 3171 "client.ec"
  {
#line 3171 "client.ec"
  static ifx_sqlvar_t _sqibind[] = 
    {
      { 105, sizeof(h_amount), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(w_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
#line 3171 "client.ec"
    };
  static ifx_sqlda_t _SD0 = { 2, _sqibind, {0}, 2, 0 };
#line 3171 "client.ec"
  _sqibind[0].sqldata = (char *) &h_amount;
#line 3171 "client.ec"
  _sqibind[1].sqldata = (char *) &w_id;
  sqli_exec(ESQLINTVERSION, sqli_curs_locate(ESQLINTVERSION, _Cn27, 769), &_SD0, (char *)0, (struct value *)0, (ifx_sqlda_t *)0, (char *)0, (struct value *)0, 0);
#line 3171 "client.ec"
  }
    if (sqlca.sqlcode<0)
{
        /*********ERROR*****************/
        fprintf(ferr, "PAYMENT linea 2\n");
        fprintf(ferr, "SE HA PRODUCIDO UN ERROR AL ACTUALIZAR EN WARE\n");
        fprintf(ferr, "TIPO DE ERROR: %d\n", sqlca.sqlcode);
        fprintf(ferr, "      %s\n", sqlca.sqlerrm);
        fprintf(ferr, "VALORES DE LOS CAMPOS:\n");
        fprintf(ferr, "w_id = %d\n", w_id);
/*
 *         EXEC SQL ROLLBACK;
 */
#line 3181 "client.ec"
  {
#line 3181 "client.ec"
  sqli_trans_rollback();
#line 3181 "client.ec"
  }
        return -1;
}

    // EXEC SQL SELECT d_name, d_street_1, d_street_2, d_city, d_state, d_zip
	// INTO :d_name, :d_street_1, :d_street_2, :d_city, :d_state, :d_zip
    // FROM district
	// WHERE d_w_id = :w_id
	// AND d_id = :d_id;
/*
 * 	EXEC SQL EXECUTE ps_payment_02
 * 	INTO :d_name, :d_street_1, :d_street_2, :d_city, :d_state, :d_zip
 * 	USING :w_id,:d_id;
 */
#line 3190 "client.ec"
  {
#line 3192 "client.ec"
  static ifx_sqlvar_t _sqibind[] = 
    {
      { 102, sizeof(w_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(d_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
#line 3192 "client.ec"
    };
  static ifx_sqlda_t _SD0 = { 2, _sqibind, {0}, 2, 0 };
  static ifx_sqlvar_t _sqobind[] = 
    {
      { 100, 11, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 100, 21, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 100, 21, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 100, 21, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 100, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 100, 10, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
#line 3192 "client.ec"
    };
  static ifx_sqlda_t _SD1 = { 6, _sqobind, {0}, 6, 0 };
#line 3192 "client.ec"
  _sqibind[0].sqldata = (char *) &w_id;
#line 3192 "client.ec"
  _sqibind[1].sqldata = (char *) &d_id;
#line 3192 "client.ec"
  _sqobind[0].sqldata = d_name;
#line 3192 "client.ec"
  _sqobind[1].sqldata = d_street_1;
#line 3192 "client.ec"
  _sqobind[2].sqldata = d_street_2;
#line 3192 "client.ec"
  _sqobind[3].sqldata = d_city;
#line 3192 "client.ec"
  _sqobind[4].sqldata = d_state;
#line 3192 "client.ec"
  _sqobind[5].sqldata = d_zip;
  sqli_exec(ESQLINTVERSION, sqli_curs_locate(ESQLINTVERSION, _Cn28, 769), &_SD0, (char *)0, (struct value *)0, &_SD1, (char *)0, (struct value *)0, 0);
#line 3192 "client.ec"
  }

    if (sqlca.sqlcode<0)
    {
        /*********ERROR*****************/
        fprintf(ferr, "PAYMENT linea 3\n");
        fprintf(ferr, "SE HA PRODUCIDO UN ERROR AL SELECCIAR EN DISTRICT (payment)\n");
        fprintf(ferr, "TIPO DE ERROR: %d\n", sqlca.sqlcode);
        fprintf(ferr, "      %s\n", sqlca.sqlerrm);
        fprintf(ferr, "VALORES DE LOS CAMPOS:\n");
        fprintf(ferr, "d_w_id = %d, d_id = %d\n", w_id, d_id);
/*
 *         EXEC SQL ROLLBACK;
 */
#line 3203 "client.ec"
  {
#line 3203 "client.ec"
  sqli_trans_rollback();
#line 3203 "client.ec"
  }
        return -1;
    }

    /**RESPUESTA**/
    strcpy(shm->payment.d_street_1,d_street_1);
    strcpy(shm->payment.d_street_2,d_street_2);
    strcpy(shm->payment.d_city,d_city);
    strcpy(shm->payment.d_state,d_state);
    strcpy(shm->payment.d_zip,d_zip);
    /************/

    //EXEC SQL UPDATE district
	//SET d_ytd = d_ytd + :h_amount
	//WHERE d_id = :d_id
		//AND d_w_id = :w_id;
/*
 * 	EXEC SQL EXECUTE pu_payment_02 USING :h_amount, :d_id,:w_id ;
 */
#line 3219 "client.ec"
  {
#line 3219 "client.ec"
  static ifx_sqlvar_t _sqibind[] = 
    {
      { 105, sizeof(h_amount), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(d_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(w_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
#line 3219 "client.ec"
    };
  static ifx_sqlda_t _SD0 = { 3, _sqibind, {0}, 3, 0 };
#line 3219 "client.ec"
  _sqibind[0].sqldata = (char *) &h_amount;
#line 3219 "client.ec"
  _sqibind[1].sqldata = (char *) &d_id;
#line 3219 "client.ec"
  _sqibind[2].sqldata = (char *) &w_id;
  sqli_exec(ESQLINTVERSION, sqli_curs_locate(ESQLINTVERSION, _Cn29, 769), &_SD0, (char *)0, (struct value *)0, (ifx_sqlda_t *)0, (char *)0, (struct value *)0, 0);
#line 3219 "client.ec"
  }

    if (sqlca.sqlcode<0)
    {
        /*********ERROR*****************/
        fprintf(ferr, "PAYMENT linea 4\n");
        fprintf(ferr, "SE HA PRODUCIDO UN ERROR AL ACTUALIZAR EN DIST\n");
        fprintf(ferr, "TIPO DE ERROR: %d\n", sqlca.sqlcode);
        fprintf(ferr, "      %s\n", sqlca.sqlerrm);
        fprintf(ferr, "VALORES DE LOS CAMPOS:\n");
        fprintf(ferr, "d_id = %d, d_w_id = %d\n", d_id, w_id);
/*
 *         EXEC SQL ROLLBACK;
 */
#line 3230 "client.ec"
  {
#line 3230 "client.ec"
  sqli_trans_rollback();
#line 3230 "client.ec"
  }
        return -1;
    }

    if (c_id == 0)   /*CLIENTE SELECCIONADO POR C_LAST*/
    {
        /*Se declara un cursor para recorrer todas las filas coincidentes*/
        //EXEC SQL DECLARE  c_porlast CURSOR FOR

        /*Se cuenta el número de filas coincidentes*/
		// EXEC SQL SELECT count(c_id)
		// INTO :cont
		// FROM customer
		// WHERE c_last = :c_last
		// AND c_d_id = :c_d_id
		// AND c_w_id = :c_w_id;
/*
 * 		EXEC SQL EXECUTE ps_payment_03
 * 		INTO :cont
 * 		USING  :c_last, :c_d_id, :c_w_id;
 */
#line 3246 "client.ec"
  {
#line 3248 "client.ec"
  static ifx_sqlvar_t _sqibind[] = 
    {
      { 100, 17, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(c_d_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(c_w_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
#line 3248 "client.ec"
    };
  static ifx_sqlda_t _SD0 = { 3, _sqibind, {0}, 3, 0 };
  static ifx_sqlvar_t _sqobind[] = 
    {
      { 102, sizeof(cont), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
#line 3248 "client.ec"
    };
  static ifx_sqlda_t _SD1 = { 1, _sqobind, {0}, 1, 0 };
#line 3248 "client.ec"
  _sqibind[0].sqldata = c_last;
#line 3248 "client.ec"
  _sqibind[1].sqldata = (char *) &c_d_id;
#line 3248 "client.ec"
  _sqibind[2].sqldata = (char *) &c_w_id;
#line 3248 "client.ec"
  _sqobind[0].sqldata = (char *) &cont;
  sqli_exec(ESQLINTVERSION, sqli_curs_locate(ESQLINTVERSION, _Cn30, 769), &_SD0, (char *)0, (struct value *)0, &_SD1, (char *)0, (struct value *)0, 0);
#line 3248 "client.ec"
  }

        if ((cont%2) != 0) cont++; /* si el número de coincidencias es par, se suma 1 */

/*
 *         EXEC SQL OPEN c_porlast USING :c_w_id,:c_d_id, :c_last ;
 */
#line 3252 "client.ec"
  {
#line 3252 "client.ec"
  static ifx_sqlvar_t _sqibind[] = 
    {
      { 102, sizeof(c_w_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(c_d_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 100, 17, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
#line 3252 "client.ec"
    };
  static ifx_sqlda_t _SD0 = { 3, _sqibind, {0}, 3, 0 };
#line 3252 "client.ec"
  _sqibind[0].sqldata = (char *) &c_w_id;
#line 3252 "client.ec"
  _sqibind[1].sqldata = (char *) &c_d_id;
#line 3252 "client.ec"
  _sqibind[2].sqldata = c_last;
  sqli_curs_open(ESQLINTVERSION, sqli_curs_locate(ESQLINTVERSION, _Cn18, 768), &_SD0, (char *)0, (struct value *)0, 1, 0);
#line 3252 "client.ec"
  }
        if (sqlca.sqlcode<0)
        {
            /*********ERROR*****************/
            fprintf(ferr, "PAYMENT linea 5\n");
            fprintf(ferr, "SE HA PRODUCIDO UN ERROR AL open c_porlast\n");
            fprintf(ferr, "TIPO DE ERROR: %d\n", sqlca.sqlcode);
            fprintf(ferr, "      %s\n", sqlca.sqlerrm);
            fprintf(ferr, "VALORES DE LOS CAMPOS:\n");
            fprintf(ferr, "c_w_id = %d, c_d_id = %d, c_last = %s\n", c_w_id, c_d_id, c_last);
/*
 *             EXEC SQL ROLLBACK;
 */
#line 3262 "client.ec"
  {
#line 3262 "client.ec"
  sqli_trans_rollback();
#line 3262 "client.ec"
  }
            return -1;
        } /* if */

        /*Se captura la coincidencia que ocupe un lugar intermedio*/
        for (i = 0; i < cont/2; i++)
        {
/*
 * 			EXEC SQL FETCH c_porlast
 * 			INTO :c_id, :c_first, :c_middle, :c_street_1, :c_street_2, :c_city, :c_state, :c_zip, :c_phone,
 * 			:c_credit, :c_credit_lim, :c_discount, :c_balance,  :c_since;
 */
#line 3269 "client.ec"
  {
#line 3271 "client.ec"
  static ifx_sqlvar_t _sqobind[] = 
    {
      { 102, sizeof(c_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 100, 17, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 100, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 100, 21, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 100, 21, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 100, 21, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 100, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 100, 10, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 100, 17, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 100, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 105, sizeof(c_credit_lim), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 104, sizeof(c_discount), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 105, sizeof(c_balance), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 100, 21, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
#line 3271 "client.ec"
    };
  static ifx_sqlda_t _SD0 = { 14, _sqobind, {0}, 14, 0 };
  static _FetchSpec _FS1 = { 0, 1, 0 };
#line 3271 "client.ec"
  _sqobind[0].sqldata = (char *) &c_id;
#line 3271 "client.ec"
  _sqobind[1].sqldata = c_first;
#line 3271 "client.ec"
  _sqobind[2].sqldata = c_middle;
#line 3271 "client.ec"
  _sqobind[3].sqldata = c_street_1;
#line 3271 "client.ec"
  _sqobind[4].sqldata = c_street_2;
#line 3271 "client.ec"
  _sqobind[5].sqldata = c_city;
#line 3271 "client.ec"
  _sqobind[6].sqldata = c_state;
#line 3271 "client.ec"
  _sqobind[7].sqldata = c_zip;
#line 3271 "client.ec"
  _sqobind[8].sqldata = c_phone;
#line 3271 "client.ec"
  _sqobind[9].sqldata = c_credit;
#line 3271 "client.ec"
  _sqobind[10].sqldata = (char *) &c_credit_lim;
#line 3271 "client.ec"
  _sqobind[11].sqldata = (char *) &c_discount;
#line 3271 "client.ec"
  _sqobind[12].sqldata = (char *) &c_balance;
#line 3271 "client.ec"
  _sqobind[13].sqldata = c_since;
  sqli_curs_fetch(ESQLINTVERSION, sqli_curs_locate(ESQLINTVERSION, _Cn18, 768), (ifx_sqlda_t *)0, &_SD0, (char *)0, &_FS1);
#line 3271 "client.ec"
  }

            if (sqlca.sqlcode<0)
            {
                /*********ERROR*****************/
                fprintf(ferr, "PAYMENT linea 6\n");
                fprintf(ferr, "SE HA PRODUCIDO UN ERROR AL CAPTURAR CON EL CURSOR c_porlast \n");
                fprintf(ferr, "TIPO DE ERROR: %d\n", sqlca.sqlcode);
                fprintf(ferr, "      %s\n", sqlca.sqlerrm);
                fprintf(ferr, "VALORES DE LOS CAMPOS:\n");
                fprintf(ferr, "c_id = %d, c_first = %s, c_middle = %s, c_street_1 = %s, c_street_2 = %s, c_city = %s, c_state = %s, c_zip = %s, c_phone = %s, c_credit = %s, c_credit_lim = %f, c_discount = %f, c_balance = %f, c_since = %s\n",c_id, c_first, c_middle, c_street_1, c_street_2, c_city, c_state, c_zip, c_phone, c_credit, c_credit_lim, c_discount, c_balance, c_since );
/*
 *                 EXEC SQL ROLLBACK;
 */
#line 3282 "client.ec"
  {
#line 3282 "client.ec"
  sqli_trans_rollback();
#line 3282 "client.ec"
  }
                return -1;

            }

        }/* en este punto tenemos la llave primaria del cliente seleccionado*/

/*
 *         EXEC SQL CLOSE c_porlast;
 */
#line 3289 "client.ec"
  {
#line 3289 "client.ec"
  sqli_curs_close(ESQLINTVERSION, sqli_curs_locate(ESQLINTVERSION, _Cn18, 768));
#line 3289 "client.ec"
  }

    }
    else      /* CLIENTE SELECCIONADO POR C_ID */
    {
/*
 * 		EXEC SQL EXECUTE ps_payment_05
 * 		INTO :c_first, :c_middle, :c_last, :c_street_1, :c_street_2, :c_city, :c_state, :c_zip, :c_phone, :c_credit, :c_discount, :c_balance,:c_since
 * 		USING :w_id,:d_id,:c_id ;
 */
#line 3294 "client.ec"
  {
#line 3296 "client.ec"
  static ifx_sqlvar_t _sqibind[] = 
    {
      { 102, sizeof(w_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(d_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(c_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
#line 3296 "client.ec"
    };
  static ifx_sqlda_t _SD0 = { 3, _sqibind, {0}, 3, 0 };
  static ifx_sqlvar_t _sqobind[] = 
    {
      { 100, 17, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 100, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 100, 17, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 100, 21, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 100, 21, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 100, 21, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 100, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 100, 10, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 100, 17, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 100, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 104, sizeof(c_discount), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 105, sizeof(c_balance), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 100, 21, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
#line 3296 "client.ec"
    };
  static ifx_sqlda_t _SD1 = { 13, _sqobind, {0}, 13, 0 };
#line 3296 "client.ec"
  _sqibind[0].sqldata = (char *) &w_id;
#line 3296 "client.ec"
  _sqibind[1].sqldata = (char *) &d_id;
#line 3296 "client.ec"
  _sqibind[2].sqldata = (char *) &c_id;
#line 3296 "client.ec"
  _sqobind[0].sqldata = c_first;
#line 3296 "client.ec"
  _sqobind[1].sqldata = c_middle;
#line 3296 "client.ec"
  _sqobind[2].sqldata = c_last;
#line 3296 "client.ec"
  _sqobind[3].sqldata = c_street_1;
#line 3296 "client.ec"
  _sqobind[4].sqldata = c_street_2;
#line 3296 "client.ec"
  _sqobind[5].sqldata = c_city;
#line 3296 "client.ec"
  _sqobind[6].sqldata = c_state;
#line 3296 "client.ec"
  _sqobind[7].sqldata = c_zip;
#line 3296 "client.ec"
  _sqobind[8].sqldata = c_phone;
#line 3296 "client.ec"
  _sqobind[9].sqldata = c_credit;
#line 3296 "client.ec"
  _sqobind[10].sqldata = (char *) &c_discount;
#line 3296 "client.ec"
  _sqobind[11].sqldata = (char *) &c_balance;
#line 3296 "client.ec"
  _sqobind[12].sqldata = c_since;
  sqli_exec(ESQLINTVERSION, sqli_curs_locate(ESQLINTVERSION, _Cn21, 769), &_SD0, (char *)0, (struct value *)0, &_SD1, (char *)0, (struct value *)0, 0);
#line 3296 "client.ec"
  }

        if (sqlca.sqlcode<0)
        {
            /*********ERROR*****************/
            fprintf(ferr, "PAYMENT linea 7\n");
            fprintf(ferr, "SE HA PRODUCIDO UN ERROR AL SELECCIAR EN CLIENTE\n");
            fprintf(ferr, "TIPO DE ERROR: %d\n", sqlca.sqlcode);
            fprintf(ferr, "      %s\n", sqlca.sqlerrm);
/*
 *             EXEC SQL ROLLBACK WORK;
 */
#line 3305 "client.ec"
  {
#line 3305 "client.ec"
  sqli_trans_rollback();
#line 3305 "client.ec"
  }
            return -1;
        } /* if */

    } /* if (c_id == 0) */

    /**RESPUESTA**/
    shm->payment.c_id=c_id;
    strcpy(shm->payment.c_first,c_first);
    strcpy(shm->payment.c_middle,c_middle);
    strcpy(shm->payment.c_last,c_last);
    strcpy(shm->payment.c_street_1,c_street_1);
    strcpy(shm->payment.c_street_2,c_street_2);
    strcpy(shm->payment.c_city,c_city);
    strcpy(shm->payment.c_state,c_state);
    strcpy(shm->payment.c_zip,c_zip);
    strcpy(shm->payment.c_phone,c_phone);
    strcpy(shm->payment.c_credit,c_credit);
    strcpy(shm->payment.c_since,c_since);
    shm->payment.c_credit_lim=c_credit_lim;
    shm->payment.c_discount=c_discount;
    shm->payment.c_balance=c_balance;
    strcpy(shm->payment.h_date,h_date);
    /************/

	//EXEC SQL UPDATE customer
	//SET c_balance = c_balance - :h_amount,c_ytd_payment = c_ytd_payment + :h_amount,c_payment_cnt = c_payment_cnt +1
	//WHERE c_w_id = :c_w_id
	//AND c_d_id = :c_d_id
	//AND c_id = :c_id;
/*
 * 	EXEC SQL EXECUTE pu_payment_03
 * 	USING :h_amount,:h_amount,:c_w_id,:c_d_id,:c_id;
 */
#line 3335 "client.ec"
  {
#line 3336 "client.ec"
  static ifx_sqlvar_t _sqibind[] = 
    {
      { 105, sizeof(h_amount), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 105, sizeof(h_amount), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(c_w_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(c_d_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(c_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
#line 3336 "client.ec"
    };
  static ifx_sqlda_t _SD0 = { 5, _sqibind, {0}, 5, 0 };
#line 3336 "client.ec"
  _sqibind[0].sqldata = (char *) &h_amount;
#line 3336 "client.ec"
  _sqibind[1].sqldata = (char *) &h_amount;
#line 3336 "client.ec"
  _sqibind[2].sqldata = (char *) &c_w_id;
#line 3336 "client.ec"
  _sqibind[3].sqldata = (char *) &c_d_id;
#line 3336 "client.ec"
  _sqibind[4].sqldata = (char *) &c_id;
  sqli_exec(ESQLINTVERSION, sqli_curs_locate(ESQLINTVERSION, _Cn31, 769), &_SD0, (char *)0, (struct value *)0, (ifx_sqlda_t *)0, (char *)0, (struct value *)0, 0);
#line 3336 "client.ec"
  }

    if (sqlca.sqlcode<0)
    {
        /*********ERROR*****************/
        fprintf(ferr, "PAYMENT linea 8\n");
        fprintf(ferr, "ERROR EN TRANSACCION\n");
        fprintf(ferr, "SE HA PRODUCIDO UN ERROR AL ACTUALIZAR CLIENTE\n");
        fprintf(ferr, "TIPO DE ERROR: %d\n", sqlca.sqlcode);
        fprintf(ferr, "      %s\n", sqlca.sqlerrm);
/*
 *         EXEC SQL ROLLBACK WORK;
 */
#line 3346 "client.ec"
  {
#line 3346 "client.ec"
  sqli_trans_rollback();
#line 3346 "client.ec"
  }
        return -1;
    } /* if */

    /* Tratamiento de  C_DATA  */
    if (c_credit[0]=='B')
    {
		// EXEC SQL SELECT c_data
		// INTO :c_data
		// FROM customer
		// WHERE c_id =:c_id
			// AND c_w_id=:c_w_id
			// AND c_d_id=:c_d_id;
/*
 * 		EXEC SQL EXECUTE ps_payment_04
 * 		INTO :c_data
 * 		USING :c_id,:c_w_id,:c_d_id;
 */
#line 3359 "client.ec"
  {
#line 3361 "client.ec"
  static ifx_sqlvar_t _sqibind[] = 
    {
      { 102, sizeof(c_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(c_w_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(c_d_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
#line 3361 "client.ec"
    };
  static ifx_sqlda_t _SD0 = { 3, _sqibind, {0}, 3, 0 };
  static ifx_sqlvar_t _sqobind[] = 
    {
      { 100, 501, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
#line 3361 "client.ec"
    };
  static ifx_sqlda_t _SD1 = { 1, _sqobind, {0}, 1, 0 };
#line 3361 "client.ec"
  _sqibind[0].sqldata = (char *) &c_id;
#line 3361 "client.ec"
  _sqibind[1].sqldata = (char *) &c_w_id;
#line 3361 "client.ec"
  _sqibind[2].sqldata = (char *) &c_d_id;
#line 3361 "client.ec"
  _sqobind[0].sqldata = c_data;
  sqli_exec(ESQLINTVERSION, sqli_curs_locate(ESQLINTVERSION, _Cn32, 769), &_SD0, (char *)0, (struct value *)0, &_SD1, (char *)0, (struct value *)0, 0);
#line 3361 "client.ec"
  }

        if (sqlca.sqlcode<0)
        {
            /*********ERROR*****************/
            fprintf(ferr, "PAYMENT linea 9\n");
            fprintf(ferr, "ERROR EN TRANSACCION\n");
            fprintf(ferr, "SE HA PRODUCIDO UN ERROR AL SELECCIONAR CLIENTE\n");
            fprintf(ferr, "TIPO DE ERROR: %d\n", sqlca.sqlcode);
            fprintf(ferr, "      %s\n", sqlca.sqlerrm);
/*
 *             EXEC SQL ROLLBACK WORK;
 */
#line 3371 "client.ec"
  {
#line 3371 "client.ec"
  sqli_trans_rollback();
#line 3371 "client.ec"
  }
            return -1;
        } /* if */
        /*Se concatenan las cadenas*/
        sprintf(c_new_data,"%4d %2d %4d %2d %4d %7.2fEur %.10s %.24s", c_id, c_d_id, c_w_id, d_id, w_id, h_amount, h_date, h_data);
        strncat(c_new_data, c_data,500-strlen(c_new_data));

/*
 * 		EXEC SQL EXECUTE pu_payment_04
 * 		USING :c_new_data,:c_w_id,:c_d_id,:c_id;
 */
#line 3378 "client.ec"
  {
#line 3379 "client.ec"
  static ifx_sqlvar_t _sqibind[] = 
    {
      { 100, 501, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(c_w_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(c_d_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(c_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
#line 3379 "client.ec"
    };
  static ifx_sqlda_t _SD0 = { 4, _sqibind, {0}, 4, 0 };
#line 3379 "client.ec"
  _sqibind[0].sqldata = c_new_data;
#line 3379 "client.ec"
  _sqibind[1].sqldata = (char *) &c_w_id;
#line 3379 "client.ec"
  _sqibind[2].sqldata = (char *) &c_d_id;
#line 3379 "client.ec"
  _sqibind[3].sqldata = (char *) &c_id;
  sqli_exec(ESQLINTVERSION, sqli_curs_locate(ESQLINTVERSION, _Cn33, 769), &_SD0, (char *)0, (struct value *)0, (ifx_sqlda_t *)0, (char *)0, (struct value *)0, 0);
#line 3379 "client.ec"
  }

        if (sqlca.sqlcode<0)
        {
            /*********ERROR*****************/
            fprintf(ferr, "PAYMENT linea 10\n");
            fprintf(ferr, "ERROR EN TRANSACCION\n");
            fprintf(ferr, "SE HA PRODUCIDO UN ERROR AL ACTUALIZAR CLIENTE\n");
            fprintf(ferr, "TIPO DE ERROR: %d\n", sqlca.sqlcode);
            fprintf(ferr, "      %s\n", sqlca.sqlerrm);
/*
 *             EXEC SQL ROLLBACK WORK;
 */
#line 3389 "client.ec"
  {
#line 3389 "client.ec"
  sqli_trans_rollback();
#line 3389 "client.ec"
  }
            return -1;
        } /* if */
        strcpy(shm->payment.c_data,c_new_data);
    }
    else
        c_new_data[0]='\0';


    /* Tratamiento de h_data*/
    sprintf(h_data,"%s    %s", w_name, d_name);

	// EXEC SQL INSERT INTO  history (h_c_d_id, h_c_w_id, h_c_id, h_d_id, h_w_id, h_date, h_amount, h_data)
	// VALUES (:c_d_id, :c_w_id, :c_id, :d_id,:w_id,:h_date, :h_amount, :h_data);
/*
 * 	EXEC SQL EXECUTE pi_payment_01
 * 	USING :c_d_id, :c_w_id, :c_id, :d_id,:w_id,:h_date, :h_amount, :h_data ;
 */
#line 3403 "client.ec"
  {
#line 3404 "client.ec"
  static ifx_sqlvar_t _sqibind[] = 
    {
      { 102, sizeof(c_d_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(c_w_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(c_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(d_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(w_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 100, 21, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 105, sizeof(h_amount), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 100, 25, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
#line 3404 "client.ec"
    };
  static ifx_sqlda_t _SD0 = { 8, _sqibind, {0}, 8, 0 };
#line 3404 "client.ec"
  _sqibind[0].sqldata = (char *) &c_d_id;
#line 3404 "client.ec"
  _sqibind[1].sqldata = (char *) &c_w_id;
#line 3404 "client.ec"
  _sqibind[2].sqldata = (char *) &c_id;
#line 3404 "client.ec"
  _sqibind[3].sqldata = (char *) &d_id;
#line 3404 "client.ec"
  _sqibind[4].sqldata = (char *) &w_id;
#line 3404 "client.ec"
  _sqibind[5].sqldata = h_date;
#line 3404 "client.ec"
  _sqibind[6].sqldata = (char *) &h_amount;
#line 3404 "client.ec"
  _sqibind[7].sqldata = h_data;
  sqli_exec(ESQLINTVERSION, sqli_curs_locate(ESQLINTVERSION, _Cn34, 769), &_SD0, (char *)0, (struct value *)0, (ifx_sqlda_t *)0, (char *)0, (struct value *)0, 0);
#line 3404 "client.ec"
  }

    if (sqlca.sqlcode<0)
    {
        /*********ERROR*****************/
        fprintf(ferr, "PAYMENT linea 11\n");
        fprintf(ferr, "ERROR EN TRANSACCION\n");
        fprintf(ferr, "SE HA PRODUCIDO UN ERROR AL INSERTAR EN HISTORY\n");
        fprintf(ferr, "TIPO DE ERROR: %d\n", sqlca.sqlcode);
        fprintf(ferr, "      %s\n", sqlca.sqlerrm);
/*
 *         EXEC SQL ROLLBACK;
 */
#line 3414 "client.ec"
  {
#line 3414 "client.ec"
  sqli_trans_rollback();
#line 3414 "client.ec"
  }
        return -1;
    } /* if */

    /*SE CONFIRMA LA TRANSACCIÓN*/
/*
 *     EXEC SQL COMMIT WORK;
 */
#line 3419 "client.ec"
  {
#line 3419 "client.ec"
  sqli_trans_commit();
#line 3419 "client.ec"
  }

    if (sqlca.sqlcode<0)
    {
        /*********ERROR*****************/
        fprintf(ferr, "PAYMENT linea 12\n");
        fprintf(ferr, "SE HA PRODUCIDO UN ERROR EN EL COMMIT\n");
        fprintf(ferr, "TIPO DE ERROR: %d\n", sqlca.sqlcode);
        fprintf(ferr, "      %s\n", sqlca.sqlerrm);
/*
 *         EXEC SQL ROLLBACK WORK;
 */
#line 3428 "client.ec"
  {
#line 3428 "client.ec"
  sqli_trans_rollback();
#line 3428 "client.ec"
  }
        return -1;
    } /* if */

    return(0);
} /* de trans_payment */

int trans_ostatus(struct torder_status_men *ostatus, union tshm *shm)
{

    /* ---------------------------------------------------------------- *\
    |* Función que implementa el perfil de transacción Order-Status     *|
    |* según la cláusula 2.6 del TPC-C.                                 *|
    |*------------------------------------------------------------------*|
    |* Parámetro ostatus: puntero a la estructura de mensaje recibida.  *|
    |* Parámetro shm: Puntero a la memoria compartida donde se escriben.*|
    |* losresultados.                                                   *|
    \* ---------------------------------------------------------------- */

    int i;
    int art;
    /*             Variable compartida									*/
/*
 *     EXEC SQL BEGIN DECLARE SECTION;
 */
#line 3450 "client.ec"
#line 3451 "client.ec"
int cont;
/*
 *     EXEC SQL END DECLARE SECTION;
 */
#line 3452 "client.ec"


    /*Se extraen los datos del mensaje de transacción*/
    c_id = ostatus->c_id;
    d_id = ostatus->d_id;
    w_id = ostatus->w_id;
    strcpy(c_last, ostatus->c_last);

/*
 *     EXEC SQL BEGIN; **Se comienza la transacción**
 */
#line 3460 "client.ec"
  {
#line 3460 "client.ec"
  sqli_trans_begin2((mint)1);
#line 3460 "client.ec"
  }
    if (c_id != 0)   /*CLIENTE SELECCIONADO POR C_ID */
    {
/*
 * 		  EXEC SQL EXECUTE ps_tostat_01
 * 			INTO : c_balance, : c_first, : c_middle, : c_last
 * 			USING :w_id,:d_id,:c_id;
 */
#line 3463 "client.ec"
  {
#line 3465 "client.ec"
  static ifx_sqlvar_t _sqibind[] = 
    {
      { 102, sizeof(w_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(d_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(c_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
#line 3465 "client.ec"
    };
  static ifx_sqlda_t _SD0 = { 3, _sqibind, {0}, 3, 0 };
  static ifx_sqlvar_t _sqobind[] = 
    {
      { 105, sizeof(c_balance), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 100, 17, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 100, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 100, 17, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
#line 3465 "client.ec"
    };
  static ifx_sqlda_t _SD1 = { 4, _sqobind, {0}, 4, 0 };
#line 3465 "client.ec"
  _sqibind[0].sqldata = (char *) &w_id;
#line 3465 "client.ec"
  _sqibind[1].sqldata = (char *) &d_id;
#line 3465 "client.ec"
  _sqibind[2].sqldata = (char *) &c_id;
#line 3465 "client.ec"
  _sqobind[0].sqldata = (char *) &c_balance;
#line 3465 "client.ec"
  _sqobind[1].sqldata = c_first;
#line 3465 "client.ec"
  _sqobind[2].sqldata = c_middle;
#line 3465 "client.ec"
  _sqobind[3].sqldata = c_last;
  sqli_exec(ESQLINTVERSION, sqli_curs_locate(ESQLINTVERSION, _Cn16, 769), &_SD0, (char *)0, (struct value *)0, &_SD1, (char *)0, (struct value *)0, 0);
#line 3465 "client.ec"
  }

        if (sqlca.sqlcode<0)
        {
            fprintf(ferr,"TRANSACCION ORDER-STATUS linea 1\n");
            fprintf(ferr,"SE HA PRODUCIDO UN ERROR AL ps_totsta_01\n");
            fprintf(ferr,"TIPO DE ERROR: %d\n", sqlca.sqlcode);
            fprintf(ferr,"      %s\n", sqlca.sqlerrm);
/*
 *             EXEC SQL ROLLBACK;
 */
#line 3473 "client.ec"
  {
#line 3473 "client.ec"
  sqli_trans_rollback();
#line 3473 "client.ec"
  }
            return -1;
        } /* if */

    }
    else     /*CLIENTE SELECCIONADO POR C_LAST*/
    {


        cont = 0;
        /*Se cuenta el número de filas coincidentes*/
/*
 * 			EXEC SQL EXECUTE ps_tostat_02 INTO :cont
 * 			USING :c_last,:w_id,:d_id;
 */
#line 3484 "client.ec"
  {
#line 3485 "client.ec"
  static ifx_sqlvar_t _sqibind[] = 
    {
      { 100, 17, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(w_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(d_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
#line 3485 "client.ec"
    };
  static ifx_sqlda_t _SD0 = { 3, _sqibind, {0}, 3, 0 };
  static ifx_sqlvar_t _sqobind[] = 
    {
      { 102, sizeof(cont), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
#line 3485 "client.ec"
    };
  static ifx_sqlda_t _SD1 = { 1, _sqobind, {0}, 1, 0 };
#line 3485 "client.ec"
  _sqibind[0].sqldata = c_last;
#line 3485 "client.ec"
  _sqibind[1].sqldata = (char *) &w_id;
#line 3485 "client.ec"
  _sqibind[2].sqldata = (char *) &d_id;
#line 3485 "client.ec"
  _sqobind[0].sqldata = (char *) &cont;
  sqli_exec(ESQLINTVERSION, sqli_curs_locate(ESQLINTVERSION, _Cn22, 769), &_SD0, (char *)0, (struct value *)0, &_SD1, (char *)0, (struct value *)0, 0);
#line 3485 "client.ec"
  }
        if (sqlca.sqlcode<0)
        {
            /*********ERROR*****************/
            fprintf(ferr,"TRANSACCION ORDER-STATUS linea 3\n");
            fprintf(ferr, "SE HA PRODUCIDO UN ERROR AL CONTAR EN CUSTOMER\n");
            fprintf(ferr, "TIPO DE ERROR: %d\n", sqlca.sqlcode);
            fprintf(ferr, "      %s\n", sqlca.sqlerrm);
/*
 *             EXEC SQL ROLLBACK;
 */
#line 3493 "client.ec"
  {
#line 3493 "client.ec"
  sqli_trans_rollback();
#line 3493 "client.ec"
  }
            return -1;
        } /* if */

        if ((cont%2) != 0) cont++;

/*
 *         EXEC SQL open  c_porlast2 USING :w_id, :d_id, :c_last ;
 */
#line 3499 "client.ec"
  {
#line 3499 "client.ec"
  static ifx_sqlvar_t _sqibind[] = 
    {
      { 102, sizeof(w_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(d_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 100, 17, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
#line 3499 "client.ec"
    };
  static ifx_sqlda_t _SD0 = { 3, _sqibind, {0}, 3, 0 };
#line 3499 "client.ec"
  _sqibind[0].sqldata = (char *) &w_id;
#line 3499 "client.ec"
  _sqibind[1].sqldata = (char *) &d_id;
#line 3499 "client.ec"
  _sqibind[2].sqldata = c_last;
  sqli_curs_open(ESQLINTVERSION, sqli_curs_locate(ESQLINTVERSION, _Cn20, 768), &_SD0, (char *)0, (struct value *)0, 1, 0);
#line 3499 "client.ec"
  }
        if (sqlca.sqlcode<0)
        {
            /*********ERROR*****************/
            fprintf(ferr,"TRANSACCION ORDER-STATUS linea 2\n");
            fprintf(ferr, "SE HA PRODUCIDO UN ERROR AL ABRIR EL CURSOR c_porlast2\n");
            fprintf(ferr, "TIPO DE ERROR: %d\n", sqlca.sqlcode);
            fprintf(ferr, "      %s\n", sqlca.sqlerrm);
/*
 *             EXEC SQL ROLLBACK;
 */
#line 3507 "client.ec"
  {
#line 3507 "client.ec"
  sqli_trans_rollback();
#line 3507 "client.ec"
  }
            return -1;
        } /* if */

        /*Se captura la fila coincidente de la posición intermedia*/
        for (i = 0; i < cont/2; i++)
        {
/*
 *             EXEC SQL FETCH c_porlast2
 * 				INTO : c_id, : c_first, : c_middle, : c_balance;
 */
#line 3514 "client.ec"
  {
#line 3515 "client.ec"
  static ifx_sqlvar_t _sqobind[] = 
    {
      { 102, sizeof(c_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 100, 17, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 100, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 105, sizeof(c_balance), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
#line 3515 "client.ec"
    };
  static ifx_sqlda_t _SD0 = { 4, _sqobind, {0}, 4, 0 };
  static _FetchSpec _FS1 = { 0, 1, 0 };
#line 3515 "client.ec"
  _sqobind[0].sqldata = (char *) &c_id;
#line 3515 "client.ec"
  _sqobind[1].sqldata = c_first;
#line 3515 "client.ec"
  _sqobind[2].sqldata = c_middle;
#line 3515 "client.ec"
  _sqobind[3].sqldata = (char *) &c_balance;
  sqli_curs_fetch(ESQLINTVERSION, sqli_curs_locate(ESQLINTVERSION, _Cn20, 768), (ifx_sqlda_t *)0, &_SD0, (char *)0, &_FS1);
#line 3515 "client.ec"
  }
            if (sqlca.sqlcode<0)
            {
                /*********ERROR*****************/
                fprintf(ferr,"TRANSACCION ORDER-STATUS linea 4\n");
                fprintf(ferr, "SE HA PRODUCIDO UN ERROR AL CAPTURAR CON EL CURSOR c_porlast2\n");
                fprintf(ferr, "TIPO DE ERROR: %d\n", sqlca.sqlcode);
                fprintf(ferr, "      %s\n", sqlca.sqlerrm);
/*
 *                 EXEC SQL ROLLBACK;
 */
#line 3523 "client.ec"
  {
#line 3523 "client.ec"
  sqli_trans_rollback();
#line 3523 "client.ec"
  }
                return -1;
            } /* if */

        }/*de for*/
        /* en este punto tenemos la llave primaria del cliente seleccionado*/
/*
 *         EXEC SQL CLOSE c_porlast2;
 */
#line 3529 "client.ec"
  {
#line 3529 "client.ec"
  sqli_curs_close(ESQLINTVERSION, sqli_curs_locate(ESQLINTVERSION, _Cn20, 768));
#line 3529 "client.ec"
  }
    }

    /**RESPUESTA**/
    shm->ostatus.c_id=c_id;
    strcpy(shm->ostatus.c_middle,c_middle);
    strcpy(shm->ostatus.c_last,c_last);
    strcpy(shm->ostatus.c_first,c_first);
    shm->ostatus.c_balance=c_balance;
    /*************/

/*
 *     EXEC SQL OPEN cur_ordenes USING :w_id,:d_id,:c_id ;
 */
#line 3540 "client.ec"
  {
#line 3540 "client.ec"
  static ifx_sqlvar_t _sqibind[] = 
    {
      { 102, sizeof(w_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(d_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(c_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
#line 3540 "client.ec"
    };
  static ifx_sqlda_t _SD0 = { 3, _sqibind, {0}, 3, 0 };
#line 3540 "client.ec"
  _sqibind[0].sqldata = (char *) &w_id;
#line 3540 "client.ec"
  _sqibind[1].sqldata = (char *) &d_id;
#line 3540 "client.ec"
  _sqibind[2].sqldata = (char *) &c_id;
  sqli_curs_open(ESQLINTVERSION, sqli_curs_locate(ESQLINTVERSION, _Cn24, 768), &_SD0, (char *)0, (struct value *)0, 1, 0);
#line 3540 "client.ec"
  }
    if (sqlca.sqlcode<0)
    {
        /*********ERROR*****************/
        fprintf(ferr,"TRANSACCION ORDER-STATUS linea 6\n");
        fprintf(ferr, "SE HA PRODUCIDO UN ERROR AL ABRIR EL CURSOR cur_ordenes\n");
        fprintf(ferr, "TIPO DE ERROR: %d\n", sqlca.sqlcode);
        fprintf(ferr, "      %s\n", sqlca.sqlerrm);
/*
 *         EXEC SQL ROLLBACK;
 */
#line 3548 "client.ec"
  {
#line 3548 "client.ec"
  sqli_trans_rollback();
#line 3548 "client.ec"
  }
        return -1;
    } /* if */

    /*se captura la orden con mayor o_id*/
/*
 *     EXEC SQL FETCH cur_ordenes
 * 	INTO :o_id, :o_entry_d, :o_carrier_id;
 */
#line 3553 "client.ec"
  {
#line 3554 "client.ec"
  static ifx_sqlvar_t _sqobind[] = 
    {
      { 102, sizeof(o_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 100, 21, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(o_carrier_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
#line 3554 "client.ec"
    };
  static ifx_sqlda_t _SD0 = { 3, _sqobind, {0}, 3, 0 };
  static _FetchSpec _FS1 = { 0, 1, 0 };
#line 3554 "client.ec"
  _sqobind[0].sqldata = (char *) &o_id;
#line 3554 "client.ec"
  _sqobind[1].sqldata = o_entry_d;
#line 3554 "client.ec"
  _sqobind[2].sqldata = (char *) &o_carrier_id;
  sqli_curs_fetch(ESQLINTVERSION, sqli_curs_locate(ESQLINTVERSION, _Cn24, 768), (ifx_sqlda_t *)0, &_SD0, (char *)0, &_FS1);
#line 3554 "client.ec"
  }
    if (sqlca.sqlcode<0)
    {
        /*********ERROR*****************/
        fprintf(ferr,"TRANSACCION ORDER-STATUS linea 7\n");
        fprintf(ferr, "SE HA PRODUCIDO UN ERROR AL CAPTURAR DEL CURSOR\n");
        fprintf(ferr, "TIPO DE ERROR: %d\n", sqlca.sqlcode);
        fprintf(ferr, "      %s\n", sqlca.sqlerrm);
/*
 *         EXEC SQL ROLLBACK;
 */
#line 3562 "client.ec"
  {
#line 3562 "client.ec"
  sqli_trans_rollback();
#line 3562 "client.ec"
  }
        return -1;
    } /* if */

/*
 *     EXEC SQL CLOSE cur_ordenes;
 */
#line 3566 "client.ec"
  {
#line 3566 "client.ec"
  sqli_curs_close(ESQLINTVERSION, sqli_curs_locate(ESQLINTVERSION, _Cn24, 768));
#line 3566 "client.ec"
  }

    if (sqlca.sqlcode<0)
    {
        /*********ERROR*****************/
        fprintf(ferr,"TRANSACCION ORDER-STATUS linea 8\n");
        fprintf(ferr, "SE HA PRODUCIDO UN ERROR AL CERRAR EL CURSOR\n");
        fprintf(ferr, "TIPO DE ERROR: %d\n", sqlca.sqlcode);
        fprintf(ferr, "      %s\n", sqlca.sqlerrm);
/*
 *         EXEC SQL ROLLBACK;
 */
#line 3575 "client.ec"
  {
#line 3575 "client.ec"
  sqli_trans_rollback();
#line 3575 "client.ec"
  }
        return -1;
    } /* if */

    /**RESPUESTA**/
    shm->ostatus.o_id=o_id;
    strcpy(shm->ostatus.o_entry_d,o_entry_d);
    shm->ostatus.o_carrier_id=o_carrier_id;
    /*************/

    /*Se declara uncursor para las fils de la tabla order_line que porteneccan a ese almacén*/
    /*distrito, cliente, y la orden seleccinada anteriormente								*/

/*
 *     EXEC SQL OPEN cur_ord_lines USING :w_id,:d_id,:o_id;
 */
#line 3588 "client.ec"
  {
#line 3588 "client.ec"
  static ifx_sqlvar_t _sqibind[] = 
    {
      { 102, sizeof(w_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(d_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(o_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
#line 3588 "client.ec"
    };
  static ifx_sqlda_t _SD0 = { 3, _sqibind, {0}, 3, 0 };
#line 3588 "client.ec"
  _sqibind[0].sqldata = (char *) &w_id;
#line 3588 "client.ec"
  _sqibind[1].sqldata = (char *) &d_id;
#line 3588 "client.ec"
  _sqibind[2].sqldata = (char *) &o_id;
  sqli_curs_open(ESQLINTVERSION, sqli_curs_locate(ESQLINTVERSION, _Cn26, 768), &_SD0, (char *)0, (struct value *)0, 1, 0);
#line 3588 "client.ec"
  }

    if (sqlca.sqlcode<0) {
        /*********ERROR*****************/
        fprintf(ferr,"TRANSACCION ORDER-STATUS linea 10\n");
        fprintf(ferr, "SE HA PRODUCIDO UN ERROR AL ABRIR EL CURSOR\n");
        fprintf(ferr, "TIPO DE ERROR: %d\n", sqlca.sqlcode);
        fprintf(ferr, "      %s\n", sqlca.sqlerrm);
/*
 *         EXEC SQL ROLLBACK;
 */
#line 3596 "client.ec"
  {
#line 3596 "client.ec"
  sqli_trans_rollback();
#line 3596 "client.ec"
  }
        return -1;
    } /* if */

    art=0;
    while (1)
    {
        /*Se capturan las filas hasta que no haya mas*/
/*
 *         EXEC SQL FETCH cur_ord_lines
 * 			INTO : ol_i_id, : ol_supply_w_id, : ol_quantity, : ol_amount, : ol_delivery_d;
 */
#line 3604 "client.ec"
  {
#line 3605 "client.ec"
  static ifx_sqlvar_t _sqobind[] = 
    {
      { 102, sizeof(ol_i_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(ol_supply_w_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(ol_quantity), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 104, sizeof(ol_amount), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 100, 21, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
#line 3605 "client.ec"
    };
  static ifx_sqlda_t _SD0 = { 5, _sqobind, {0}, 5, 0 };
  static _FetchSpec _FS1 = { 0, 1, 0 };
#line 3605 "client.ec"
  _sqobind[0].sqldata = (char *) &ol_i_id;
#line 3605 "client.ec"
  _sqobind[1].sqldata = (char *) &ol_supply_w_id;
#line 3605 "client.ec"
  _sqobind[2].sqldata = (char *) &ol_quantity;
#line 3605 "client.ec"
  _sqobind[3].sqldata = (char *) &ol_amount;
#line 3605 "client.ec"
  _sqobind[4].sqldata = ol_delivery_d;
  sqli_curs_fetch(ESQLINTVERSION, sqli_curs_locate(ESQLINTVERSION, _Cn26, 768), (ifx_sqlda_t *)0, &_SD0, (char *)0, &_FS1);
#line 3605 "client.ec"
  }

        /*si ya no hay mas filas salimos del while*/
        if (sqlca.sqlcode!=0)
        {
            if (sqlca.sqlcode != NO_HAY_LINEAS)
            {
                /*********ERROR*****************/
                fprintf(ferr,"TRANSACCION ORDER-STATUS linea 8\n");
                fprintf(ferr, "SE HA PRODUCIDO UN ERROR AL LEER EL CURSOR c_ord_lines\n");
                fprintf(ferr, "TIPO DE ERROR: %d\n", sqlca.sqlcode);
                fprintf(ferr, "      %s\n", sqlca.sqlerrm);
/*
 *                 EXEC SQL ROLLBACK;
 */
#line 3617 "client.ec"
  {
#line 3617 "client.ec"
  sqli_trans_rollback();
#line 3617 "client.ec"
  }
                return -1;
            }
            else
                break;

        }  /*if */

        /***RESPUESTA***/
        shm->ostatus.item[art].ol_i_id=ol_i_id;
        shm->ostatus.item[art].ol_supply_w_id=ol_supply_w_id;
        shm->ostatus.item[art].ol_quantity=ol_quantity;
        shm->ostatus.item[art].ol_amount=ol_amount;
        strcpy(shm->ostatus.item[art].ol_delivery_d,ol_delivery_d);
        /**********************/
        art++;
    }/*de while*/

    shm->ostatus.num_art=art;
/*
 *     EXEC SQL CLOSE cur_ord_lines;
 */
#line 3636 "client.ec"
  {
#line 3636 "client.ec"
  sqli_curs_close(ESQLINTVERSION, sqli_curs_locate(ESQLINTVERSION, _Cn26, 768));
#line 3636 "client.ec"
  }

    if (sqlca.sqlcode<0)
    {
        /*********ERROR*****************/
        fprintf(ferr,"TRANSACCION ORDER-STATUS linea 11\n");
        fprintf(ferr, "SE HA PRODUCIDO UN ERROR AL CERRAR EL CURSOR\n");
        fprintf(ferr, "TIPO DE ERROR: %d\n", sqlca.sqlcode);
        fprintf(ferr, "      %s\n", sqlca.sqlerrm);
/*
 *         EXEC SQL ROLLBACK;
 */
#line 3645 "client.ec"
  {
#line 3645 "client.ec"
  sqli_trans_rollback();
#line 3645 "client.ec"
  }
        return -1;
    } /* if */

    /*SE CONFIRMA LA TRANSACCIÓN*/
/*
 *     EXEC SQL COMMIT WORK;
 */
#line 3650 "client.ec"
  {
#line 3650 "client.ec"
  sqli_trans_commit();
#line 3650 "client.ec"
  }

    if (sqlca.sqlcode<0)
    {
        /*********ERROR*****************/
        fprintf(ferr,"TRANSACCION ORDER-STATUS linea 12\n");
        fprintf(ferr, "SE HA PRODUCIDO UN ERROR EN EL COMMIT\n");
        fprintf(ferr, "TIPO DE ERROR: %d\n", sqlca.sqlcode);
        fprintf(ferr, "      %s\n", sqlca.sqlerrm);
/*
 *         EXEC SQL ROLLBACK;
 */
#line 3659 "client.ec"
  {
#line 3659 "client.ec"
  sqli_trans_rollback();
#line 3659 "client.ec"
  }
        return -1;
    } /* if */
	return 0 ;
} /* de trans_order_status */

int trans_stock_level(struct tstock_level_men *stock_level, union tshm *shm)
{

    /* ---------------------------------------------------------------- *\
    |* Función que implementa el perfíl de transacción Stock-Level según*|
    |* la cláusula 2.8 del TPC-C.                                       *|
    |*------------------------------------------------------------------*|
    |* Parámetro stock_level: puntero a la estructura de mensaje        *|
    |* recibida.                                                        *|
    |* Parámetro shm: Puntero a la memoria compartida donde se escriben.*|
    |* los resultados.                                                  *|
    \* ---------------------------------------------------------------- */

    /**************** EXTRACCIÓN DE DATOS *****************/
    w_id = stock_level->w_id;
    d_id = stock_level->d_id;
    threshold = stock_level->threshold;

/*
 *     EXEC SQL BEGIN; **Se comienza la transacción**
 */
#line 3683 "client.ec"
  {
#line 3683 "client.ec"
  sqli_trans_begin2((mint)1);
#line 3683 "client.ec"
  }
/*
 *     EXEC SQL SELECT d_next_o_id
 * 	INTO :d_next_o_id
 *     FROM district
 * 	WHERE d_id = :d_id
 * 		AND d_w_id = :w_id;
 */
#line 3684 "client.ec"
  {
#line 3688 "client.ec"
  static const char *sqlcmdtxt[] =
#line 3688 "client.ec"
    {
#line 3688 "client.ec"
    "SELECT d_next_o_id FROM district WHERE d_id = ? AND d_w_id = ?",
    0
    };
#line 3688 "client.ec"
static ifx_cursor_t _SQ0 = {0};
  static ifx_sqlvar_t _sqibind[] = 
    {
      { 102, sizeof(d_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(w_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
#line 3688 "client.ec"
    };
  static ifx_sqlvar_t _sqobind[] = 
    {
      { 102, sizeof(d_next_o_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
#line 3688 "client.ec"
    };
#line 3688 "client.ec"
  _sqibind[0].sqldata = (char *) &d_id;
#line 3688 "client.ec"
  _sqibind[1].sqldata = (char *) &w_id;
#line 3688 "client.ec"
  _sqobind[0].sqldata = (char *) &d_next_o_id;
#line 3688 "client.ec"
  sqli_slct(ESQLINTVERSION, &_SQ0,sqlcmdtxt,2,_sqibind,1,_sqobind,0,(ifx_literal_t *)0,(ifx_namelist_t *)0,0);
#line 3688 "client.ec"
  }

    if (sqlca.sqlcode<0)
    {
        /*********ERROR*****************/
        fprintf(ferr,"TRANSACCION  STOCK-LEVEL linea 1\n");
        fprintf(ferr, "SE HA PRODUCIDO UN ERROR EN EL SELECT\n");
        fprintf(ferr, "TIPO DE ERROR: %d\n", sqlca.sqlcode);
        fprintf(ferr, "      %s\n", sqlca.sqlerrm);
/*
 *         EXEC SQL ROLLBACK;
 */
#line 3697 "client.ec"
  {
#line 3697 "client.ec"
  sqli_trans_rollback();
#line 3697 "client.ec"
  }
        return -1;
    } /* if */

/*
 *     EXEC SQL SELECT COUNT(DISTINCT (s_i_id))
 * 	INTO :lowstock
 *     FROM stock, order_line
 *     WHERE ol_w_id = :w_id
 * 		AND ol_d_id = :d_id
 * 		AND ol_o_id < :d_next_o_id
 * 		AND ol_o_id >= :d_next_o_id -20
 * 		AND s_w_id = :w_id
 * 		AND s_i_id = ol_i_id
 * 		AND s_quantity < :threshold;
 */
#line 3701 "client.ec"
  {
#line 3710 "client.ec"
  static const char *sqlcmdtxt[] =
#line 3710 "client.ec"
    {
#line 3710 "client.ec"
    "SELECT COUNT ( DISTINCT ( s_i_id ) ) FROM stock , order_line WHERE ol_w_id = ? AND ol_d_id = ? AND ol_o_id < ? AND ol_o_id >= ? - 20 AND s_w_id = ? AND s_i_id = ol_i_id AND s_quantity < ?",
    0
    };
#line 3710 "client.ec"
static ifx_cursor_t _SQ0 = {0};
  static ifx_sqlvar_t _sqibind[] = 
    {
      { 102, sizeof(w_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(d_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(d_next_o_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(d_next_o_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(w_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(threshold), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
#line 3710 "client.ec"
    };
  static ifx_sqlvar_t _sqobind[] = 
    {
      { 102, sizeof(lowstock), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
#line 3710 "client.ec"
    };
#line 3710 "client.ec"
  _sqibind[0].sqldata = (char *) &w_id;
#line 3710 "client.ec"
  _sqibind[1].sqldata = (char *) &d_id;
#line 3710 "client.ec"
  _sqibind[2].sqldata = (char *) &d_next_o_id;
#line 3710 "client.ec"
  _sqibind[3].sqldata = (char *) &d_next_o_id;
#line 3710 "client.ec"
  _sqibind[4].sqldata = (char *) &w_id;
#line 3710 "client.ec"
  _sqibind[5].sqldata = (char *) &threshold;
#line 3710 "client.ec"
  _sqobind[0].sqldata = (char *) &lowstock;
#line 3710 "client.ec"
  sqli_slct(ESQLINTVERSION, &_SQ0,sqlcmdtxt,6,_sqibind,1,_sqobind,0,(ifx_literal_t *)0,(ifx_namelist_t *)0,0);
#line 3710 "client.ec"
  }

    if (sqlca.sqlcode<0)
    {
        /*********ERROR*****************/
        fprintf(ferr, "SE HA PRODUCIDO UN ERROR EN EL SELECT\n");
        fprintf(ferr, "TIPO DE ERROR: %d\n", sqlca.sqlcode);
        fprintf(ferr, "      %s\n", sqlca.sqlerrm);
/*
 *         EXEC SQL ROLLBACK;
 */
#line 3718 "client.ec"
  {
#line 3718 "client.ec"
  sqli_trans_rollback();
#line 3718 "client.ec"
  }
        return -1;
    } /* if */

    shm->stock_level.lowstock=lowstock;
/*
 *     EXEC SQL COMMIT WORK;
 */
#line 3723 "client.ec"
  {
#line 3723 "client.ec"
  sqli_trans_commit();
#line 3723 "client.ec"
  }
	return 0 ;

} /* de trans_stock_level */


int trans_delivery(struct tdelivery_men *delivery)
{
    /* ---------------------------------------------------------------- *\
    |* Función que implementa el perfil de transacción Delivery según   *|
    |* la cláusula 2.7 del TPC-C.                                       *|
    |*------------------------------------------------------------------*|
    |* Parámetro delivery: puntero a la estructura de mensaje recibida. *|
    \* ---------------------------------------------------------------- */

    /**************** EXTRACCIÓN DE DATOS ***************/
    w_id = delivery->w_id;
    o_carrier_id = delivery->o_carrier_id;

    /*Se indica en el fichero de resultados el comienzo de la transacción*/
    fprintf(f_res_deli, "Inicio Transaccion. Fecha Encolado: %d %d, Almacen %d, Repartidor %d\n", delivery->seg, delivery->mseg, delivery->w_id, delivery->o_carrier_id);

/*
 *     EXEC SQL BEGIN; **se comienza la transacción**
 */
#line 3745 "client.ec"
  {
#line 3745 "client.ec"
  sqli_trans_begin2((mint)1);
#line 3745 "client.ec"
  }
    for (no_d_id = 1; no_d_id <= 10; no_d_id++)
    {
/*
 *         EXEC SQL SELECT min(no_o_id)
 * 		INTO :no_o_id
 *         FROM new_order
 * 		WHERE no_w_id = :w_id
 * 			AND no_d_id = :no_d_id;
 */
#line 3748 "client.ec"
  {
#line 3752 "client.ec"
  static const char *sqlcmdtxt[] =
#line 3752 "client.ec"
    {
#line 3752 "client.ec"
    "SELECT min ( no_o_id ) FROM new_order WHERE no_w_id = ? AND no_d_id = ?",
    0
    };
#line 3752 "client.ec"
static ifx_cursor_t _SQ0 = {0};
  static ifx_sqlvar_t _sqibind[] = 
    {
      { 102, sizeof(w_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(no_d_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
#line 3752 "client.ec"
    };
  static ifx_sqlvar_t _sqobind[] = 
    {
      { 102, sizeof(no_o_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
#line 3752 "client.ec"
    };
#line 3752 "client.ec"
  _sqibind[0].sqldata = (char *) &w_id;
#line 3752 "client.ec"
  _sqibind[1].sqldata = (char *) &no_d_id;
#line 3752 "client.ec"
  _sqobind[0].sqldata = (char *) &no_o_id;
#line 3752 "client.ec"
  sqli_slct(ESQLINTVERSION, &_SQ0,sqlcmdtxt,2,_sqibind,1,_sqobind,0,(ifx_literal_t *)0,(ifx_namelist_t *)0,0);
#line 3752 "client.ec"
  }


        if (sqlca.sqlcode<0)
        {
            /*********ERROR*****************/
            fprintf(ferr,"TRANSACCION  DELIVERY linea 1\n");
            fprintf(ferr, "SE HA PRODUCIDO UN ERROR EN EL SELECT\n");
            fprintf(ferr, "TIPO DE ERROR: %d\n", sqlca.sqlcode);
            fprintf(ferr, "      %s\n", sqlca.sqlerrm);
/*
 *             EXEC SQL ROLLBACK;
 */
#line 3762 "client.ec"
  {
#line 3762 "client.ec"
  sqli_trans_rollback();
#line 3762 "client.ec"
  }
            return -1;
        } /* if */

        if (sqlca.sqlcode == NO_HAY_LINEAS)
        {
            /*Si no hay ninguna orden pendiente para ese distrito se indica en el fichero de*/
            /*resultados y se salta al siguiente distrito*/
            fprintf(f_res_deli, "	* %d\n",no_d_id);
        }
        else
        {
            /*Se elimina la orden pendiente de la tabla new_order*/
/*
 *             EXEC SQL DELETE FROM new_order
 * 			WHERE no_o_id = :no_o_id
 *                 AND no_w_id = :w_id
 *                 AND no_d_id = :no_d_id;
 */
#line 3775 "client.ec"
  {
#line 3778 "client.ec"
  static const char *sqlcmdtxt[] =
#line 3778 "client.ec"
    {
#line 3778 "client.ec"
    "DELETE FROM new_order WHERE no_o_id = ? AND no_w_id = ? AND no_d_id = ?",
    0
    };
#line 3778 "client.ec"
  static ifx_statement_t _SQ0 = {0};
  static ifx_sqlvar_t _sqibind[] = 
    {
      { 102, sizeof(no_o_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(w_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(no_d_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
#line 3778 "client.ec"
    };
#line 3778 "client.ec"
#line 3778 "client.ec"
  _sqibind[0].sqldata = (char *) &no_o_id;
#line 3778 "client.ec"
  _sqibind[1].sqldata = (char *) &w_id;
#line 3778 "client.ec"
  _sqibind[2].sqldata = (char *) &no_d_id;
  sqli_stmt(ESQLINTVERSION, &_SQ0, sqlcmdtxt, 3, _sqibind, (struct value *)0, (ifx_literal_t *)0, (ifx_namelist_t *)0, (ifx_cursor_t *)0, 32, 0, 0);
#line 3778 "client.ec"
  }

            if (sqlca.sqlcode<0)
            {
                /*********ERROR*****************/
                fprintf(ferr,"TRANSACCION  DELIVERY linea 2\n");
                fprintf(ferr, "SE HA PRODUCIDO UN ERROR AL ELIMINAR NEW_ORDER \n");
                fprintf(ferr, "TIPO DE ERROR: %d\n", sqlca.sqlcode);
                fprintf(ferr, "      %s\n", sqlca.sqlerrm);
/*
 *                 EXEC SQL ROLLBACK;
 */
#line 3787 "client.ec"
  {
#line 3787 "client.ec"
  sqli_trans_rollback();
#line 3787 "client.ec"
  }
                return -1;
            } /* if */

/*
 *             EXEC SQL SELECT o_c_id INTO :o_c_id
 *             FROM oorder
 * 				WHERE o_w_id = :w_id
 *                AND o_d_id = :no_d_id
 *                AND o_id = :no_o_id;
 */
#line 3791 "client.ec"
  {
#line 3795 "client.ec"
  static const char *sqlcmdtxt[] =
#line 3795 "client.ec"
    {
#line 3795 "client.ec"
    "SELECT o_c_id FROM oorder WHERE o_w_id = ? AND o_d_id = ? AND o_id = ?",
    0
    };
#line 3795 "client.ec"
static ifx_cursor_t _SQ0 = {0};
  static ifx_sqlvar_t _sqibind[] = 
    {
      { 102, sizeof(w_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(no_d_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(no_o_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
#line 3795 "client.ec"
    };
  static ifx_sqlvar_t _sqobind[] = 
    {
      { 102, sizeof(o_c_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
#line 3795 "client.ec"
    };
#line 3795 "client.ec"
  _sqibind[0].sqldata = (char *) &w_id;
#line 3795 "client.ec"
  _sqibind[1].sqldata = (char *) &no_d_id;
#line 3795 "client.ec"
  _sqibind[2].sqldata = (char *) &no_o_id;
#line 3795 "client.ec"
  _sqobind[0].sqldata = (char *) &o_c_id;
#line 3795 "client.ec"
  sqli_slct(ESQLINTVERSION, &_SQ0,sqlcmdtxt,3,_sqibind,1,_sqobind,0,(ifx_literal_t *)0,(ifx_namelist_t *)0,0);
#line 3795 "client.ec"
  }

            if (sqlca.sqlcode<0)
            {
                /*********ERROR*****************/
                fprintf(ferr,"TRANSACCION  DELIVERY linea 3\n");
                fprintf(ferr, "SE HA PRODUCIDO UN ERROR AL SELECCIONAR o_c_id \n");
                fprintf(ferr, "TIPO DE ERROR: %d\n", sqlca.sqlcode);
                fprintf(ferr, "      %s\n", sqlca.sqlerrm);
/*
 *                 EXEC SQL ROLLBACK;
 */
#line 3804 "client.ec"
  {
#line 3804 "client.ec"
  sqli_trans_rollback();
#line 3804 "client.ec"
  }
                return -1;
            } /* if */
            /*Se actualiza en la orden correspondiente el número de transportista*/
/*
 *             EXEC SQL UPDATE oorder
 * 			SET o_carrier_id = :o_carrier_id
 * 			WHERE o_w_id = :w_id
 * 				AND o_d_id = :no_d_id
 * 				AND o_id = :no_o_id;
 */
#line 3808 "client.ec"
  {
#line 3812 "client.ec"
  static const char *sqlcmdtxt[] =
#line 3812 "client.ec"
    {
#line 3812 "client.ec"
    "UPDATE oorder SET o_carrier_id = ? WHERE o_w_id = ? AND o_d_id = ? AND o_id = ?",
    0
    };
#line 3812 "client.ec"
  static ifx_statement_t _SQ0 = {0};
  static ifx_sqlvar_t _sqibind[] = 
    {
      { 102, sizeof(o_carrier_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(w_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(no_d_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(no_o_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
#line 3812 "client.ec"
    };
#line 3812 "client.ec"
#line 3812 "client.ec"
  _sqibind[0].sqldata = (char *) &o_carrier_id;
#line 3812 "client.ec"
  _sqibind[1].sqldata = (char *) &w_id;
#line 3812 "client.ec"
  _sqibind[2].sqldata = (char *) &no_d_id;
#line 3812 "client.ec"
  _sqibind[3].sqldata = (char *) &no_o_id;
  sqli_stmt(ESQLINTVERSION, &_SQ0, sqlcmdtxt, 4, _sqibind, (struct value *)0, (ifx_literal_t *)0, (ifx_namelist_t *)0, (ifx_cursor_t *)0, 4, 0, 0);
#line 3812 "client.ec"
  }

            if (sqlca.sqlcode<0)
            {
                /*********ERROR*****************/
                fprintf(ferr,"TRANSACCION  DELIVERY linea 4\n");
                fprintf(ferr, "SE HA PRODUCIDO UN ERROR AL ACTUALIZAR o_carrier_id \n");
                fprintf(ferr, "TIPO DE ERROR: %d\n", sqlca.sqlcode);
                fprintf(ferr, "      %s\n", sqlca.sqlerrm);
/*
 *                 EXEC SQL ROLLBACK;
 */
#line 3821 "client.ec"
  {
#line 3821 "client.ec"
  sqli_trans_rollback();
#line 3821 "client.ec"
  }
                return -1;
            } /* if */

            getfechahora(ol_delivery_d); /*Se toma la fecha de reparto de la orden*/
            /*Se escribe en las filas de order_line la fecha de reparto*/
/*
 *             EXEC SQL UPDATE order_line
 * 			SET ol_delivery_d = :ol_delivery_d
 * 			WHERE ol_o_id = :no_o_id
 * 				AND ol_w_id = :w_id
 * 				AND ol_d_id = :no_d_id;
 */
#line 3827 "client.ec"
  {
#line 3831 "client.ec"
  static const char *sqlcmdtxt[] =
#line 3831 "client.ec"
    {
#line 3831 "client.ec"
    "UPDATE order_line SET ol_delivery_d = ? WHERE ol_o_id = ? AND ol_w_id = ? AND ol_d_id = ?",
    0
    };
#line 3831 "client.ec"
  static ifx_statement_t _SQ0 = {0};
  static ifx_sqlvar_t _sqibind[] = 
    {
      { 100, 21, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(no_o_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(w_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(no_d_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
#line 3831 "client.ec"
    };
#line 3831 "client.ec"
#line 3831 "client.ec"
  _sqibind[0].sqldata = ol_delivery_d;
#line 3831 "client.ec"
  _sqibind[1].sqldata = (char *) &no_o_id;
#line 3831 "client.ec"
  _sqibind[2].sqldata = (char *) &w_id;
#line 3831 "client.ec"
  _sqibind[3].sqldata = (char *) &no_d_id;
  sqli_stmt(ESQLINTVERSION, &_SQ0, sqlcmdtxt, 4, _sqibind, (struct value *)0, (ifx_literal_t *)0, (ifx_namelist_t *)0, (ifx_cursor_t *)0, 4, 0, 0);
#line 3831 "client.ec"
  }

            if (sqlca.sqlcode<0)
            {
                /*********ERROR*****************/
                fprintf(ferr,"TRANSACCION  DELIVERY linea 5\n");
                fprintf(ferr, "SE HA PRODUCIDO UN ERROR AL ACTUALIZAR ol_delivery_d \n");
                fprintf(ferr, "TIPO DE ERROR: %d\n", sqlca.sqlcode);
                fprintf(ferr, "      %s\n", sqlca.sqlerrm);
/*
 *                 EXEC SQL ROLLBACK;
 */
#line 3840 "client.ec"
  {
#line 3840 "client.ec"
  sqli_trans_rollback();
#line 3840 "client.ec"
  }
                return -1;
            } /* if */

/*
 *             EXEC SQL SELECT sum(ol_amount)
 * 			INTO :c_balance
 *             FROM order_line
 * 			WHERE ol_o_id = :no_o_id
 * 			AND ol_w_id = :w_id
 * 			AND ol_d_id = :no_d_id;
 */
#line 3844 "client.ec"
  {
#line 3849 "client.ec"
  static const char *sqlcmdtxt[] =
#line 3849 "client.ec"
    {
#line 3849 "client.ec"
    "SELECT sum ( ol_amount ) FROM order_line WHERE ol_o_id = ? AND ol_w_id = ? AND ol_d_id = ?",
    0
    };
#line 3849 "client.ec"
static ifx_cursor_t _SQ0 = {0};
  static ifx_sqlvar_t _sqibind[] = 
    {
      { 102, sizeof(no_o_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(w_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(no_d_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
#line 3849 "client.ec"
    };
  static ifx_sqlvar_t _sqobind[] = 
    {
      { 105, sizeof(c_balance), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
#line 3849 "client.ec"
    };
#line 3849 "client.ec"
  _sqibind[0].sqldata = (char *) &no_o_id;
#line 3849 "client.ec"
  _sqibind[1].sqldata = (char *) &w_id;
#line 3849 "client.ec"
  _sqibind[2].sqldata = (char *) &no_d_id;
#line 3849 "client.ec"
  _sqobind[0].sqldata = (char *) &c_balance;
#line 3849 "client.ec"
  sqli_slct(ESQLINTVERSION, &_SQ0,sqlcmdtxt,3,_sqibind,1,_sqobind,0,(ifx_literal_t *)0,(ifx_namelist_t *)0,0);
#line 3849 "client.ec"
  }

            if (sqlca.sqlcode<0)
            {
                /*********ERROR*****************/
                fprintf(ferr,"TRANSACCION  DELIVERY linea 6\n");
                fprintf(ferr, "SE HA PRODUCIDO AL CONTAR ol_amount\n");
                fprintf(ferr, "TIPO DE ERROR: %d\n", sqlca.sqlcode);
                fprintf(ferr, "      %s\n", sqlca.sqlerrm);
/*
 *                 EXEC SQL ROLLBACK;
 */
#line 3858 "client.ec"
  {
#line 3858 "client.ec"
  sqli_trans_rollback();
#line 3858 "client.ec"
  }
                return -1;
            } /* if */

            /*Se actualiza el balance del cliente, y su número de repartos*/
/*
 *             EXEC SQL UPDATE customer
 * 			SET c_balance = c_balance + :c_balance, c_delivery_cnt = c_delivery_cnt + 1
 * 			WHERE c_w_id = :w_id
 * 				AND c_d_id = :no_d_id
 * 				AND c_id = :o_c_id;
 */
#line 3863 "client.ec"
  {
#line 3867 "client.ec"
  static const char *sqlcmdtxt[] =
#line 3867 "client.ec"
    {
#line 3867 "client.ec"
    "UPDATE customer SET c_balance = c_balance + ? , c_delivery_cnt = c_delivery_cnt + 1 WHERE c_w_id = ? AND c_d_id = ? AND c_id = ?",
    0
    };
#line 3867 "client.ec"
  static ifx_statement_t _SQ0 = {0};
  static ifx_sqlvar_t _sqibind[] = 
    {
      { 105, sizeof(c_balance), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(w_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(no_d_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
      { 102, sizeof(o_c_id), 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
#line 3867 "client.ec"
    };
#line 3867 "client.ec"
#line 3867 "client.ec"
  _sqibind[0].sqldata = (char *) &c_balance;
#line 3867 "client.ec"
  _sqibind[1].sqldata = (char *) &w_id;
#line 3867 "client.ec"
  _sqibind[2].sqldata = (char *) &no_d_id;
#line 3867 "client.ec"
  _sqibind[3].sqldata = (char *) &o_c_id;
  sqli_stmt(ESQLINTVERSION, &_SQ0, sqlcmdtxt, 4, _sqibind, (struct value *)0, (ifx_literal_t *)0, (ifx_namelist_t *)0, (ifx_cursor_t *)0, 4, 0, 0);
#line 3867 "client.ec"
  }

            if (sqlca.sqlcode<0)
            {
                /*********ERROR*****************/
                fprintf(ferr,"TRANSACCION  DELIVERY linea 7\n");
                fprintf(ferr, "SE HA PRODUCIDO UN ERROR AL ACTUALIZAR c_balance y c_delivery_cnt\n");
                fprintf(ferr, "TIPO DE ERROR: %d\n", sqlca.sqlcode);
                fprintf(ferr, "      %s\n", sqlca.sqlerrm);
/*
 *                 EXEC SQL ROLLBACK;
 */
#line 3876 "client.ec"
  {
#line 3876 "client.ec"
  sqli_trans_rollback();
#line 3876 "client.ec"
  }
                return -1;
            } /* if */
            /*Se refleja el reparto de esa orden en el fichero de resultados*/
            fprintf(f_res_deli, "\t#%d %d\n",no_d_id, no_o_id);
        } /* if */
    } /* for */

    /*Se confirma la transacción*/
/*
 *     EXEC SQL COMMIT WORK;
 */
#line 3885 "client.ec"
  {
#line 3885 "client.ec"
  sqli_trans_commit();
#line 3885 "client.ec"
  }

    if (sqlca.sqlcode<0)
    {
        /*********ERROR*****************/
        fprintf(ferr,"TRANSACCION  DELIVERY linea 8\n");
        fprintf(ferr, "SE HA PRODUCIDO UN ERROR EN EL COMMIT\n");
        fprintf(ferr, "TIPO DE ERROR: %d\n", sqlca.sqlcode);
        fprintf(ferr, "      %s\n", sqlca.sqlerrm);
/*
 *         EXEC SQL ROLLBACK;
 */
#line 3894 "client.ec"
  {
#line 3894 "client.ec"
  sqli_trans_rollback();
#line 3894 "client.ec"
  }
        return -1;
    } /* if */
	return 0 ;
} /* de trans_delivery */



#line 3900 "client.ec"
