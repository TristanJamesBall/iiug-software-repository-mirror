#include <math.h>
#include <stdio.h>
#include <stdlib.h>_
#include <string.h>_

char param_name[20], value[20];
char informixserver[20] ;
char dbname[20] ;
char uid[20] ;
char uid[20] ;
char pwd[20] ;
char dbs_global[20] ;
char dbs_global[20] ;
char dbs_d_warehouse[20] ;
char dbs_i_warehouse[20] ;
char dbs_d_item[20] ;
char dbs_i_item[20] ;
char dbs_d_stock[20] ;
char dbs_i_stock[20] ;
char dbs_d_district[20] ;
char dbs_i_district[20] ;
char dbs_d_customer[20] ;
char dbs_i_customer[20] ;
char dbs_d_history[20] ;
char dbs_i_history[20] ;
char dbs_d_orderr[20] ;
char dbs_i_orderr[20] ;
char dbs_d_order_line[20] ;
char dbs_i_order_line[20] ;
char dbs_d_new_order[20] ;
char dbs_i_new_order[20] ;

void main()
{
   int status=0;
   status =  read_db_layout() ;
}

int read_db_layout() {
   char fileline[129] ;
   int result=0;
   FILE *lfp ;
   if ((lfp=fopen("ifmx_db_layout.dat","r")) == NULL){
		fprintf (stderr,"Cannot open layout file\n") ;
		exit(1);
	}

	fscanf(lfp,"%s", fileline) ;
	while (!feof(lfp)){	
	   result = sscanf(fileline, "%[^','],%s", param_name, value); 
       printf("param_name %s = %s\n", param_name, value);
       if ( strcmp(param_name,"ifmxserver" ) == 0 ) {
				strcpy(informixserver,value);
		} else if ( strcmp(param_name,"dbname" ) == 0 ) {
				strcpy(dbname,value);
		} else if ( strcmp(param_name,"uid" ) == 0 ) {
				strcpy(uid,value);
		} else if ( strcmp(param_name,"pwd" ) == 0 ) {
				strcpy(pwd,value);
		} else if ( strcmp(param_name,"dbs_global" ) == 0 ) {
				strcpy(dbs_global,value);
				/*  set default value, just in case values are not set in the file */
				strcpy(dbs_d_warehouse,value);
				strcpy(dbs_i_warehouse,value);
				strcpy(dbs_d_item,value);
				strcpy(dbs_i_item,value);
				strcpy(dbs_d_stock,value);
				strcpy(dbs_i_stock,value);
				strcpy(dbs_d_district,value);
				strcpy(dbs_i_district,value);
				strcpy(dbs_d_customer,value);
				strcpy(dbs_i_customer,value);
				strcpy(dbs_d_history,value);
				strcpy(dbs_i_history,value);
				strcpy(dbs_d_orderr,value);
				strcpy(dbs_i_orderr,value);
				strcpy(dbs_d_order_line,value);
				strcpy(dbs_i_order_line,value);
				strcpy(dbs_d_new_order,value);
				strcpy(dbs_i_new_order,value);
		} else if ( strcmp(param_name,"dbs_d_warehouse" ) == 0 ) {
				strcpy(dbs_d_warehouse,value);
		} else if ( strcmp(param_name,"dbs_i_warehouse" ) == 0 ) {
				strcpy(dbs_i_warehouse,value);
		} else if ( strcmp(param_name,"dbs_d_item" ) == 0 ) {
				strcpy(dbs_d_item,value);
		} else if ( strcmp(param_name,"dbs_i_item" ) == 0 ) {
				strcpy(dbs_i_item,value);
		} else if ( strcmp(param_name,"dbs_d_stock" ) == 0 ) {
				strcpy(dbs_d_stock,value);
		} else if ( strcmp(param_name,"dbs_i_stock" ) == 0 ) {
				strcpy(dbs_i_stock,value);
		} else if ( strcmp(param_name,"dbs_d_district" ) == 0 ) {
				strcpy(dbs_d_district,value);
		} else if ( strcmp(param_name,"dbs_i_district" ) == 0 ) {
				strcpy(dbs_i_district,value);
		} else if ( strcmp(param_name,"dbs_d_customer" ) == 0 ) {
				strcpy(dbs_d_customer,value);
		} else if ( strcmp(param_name,"dbs_i_customer" ) == 0 ) {
				strcpy(dbs_i_customer,value);
		} else if ( strcmp(param_name,"dbs_d_history" ) == 0 ) {
				strcpy(dbs_d_history,value);
		} else if ( strcmp(param_name,"dbs_i_history" ) == 0 ) {
				strcpy(dbs_i_history,value);
		} else if ( strcmp(param_name,"dbs_d_orderr" ) == 0 ) {
				strcpy(dbs_d_orderr,value);
		} else if ( strcmp(param_name,"dbs_i_orderr" ) == 0 ) {
				strcpy(dbs_i_orderr,value);
		} else if ( strcmp(param_name,"dbs_d_order_line" ) == 0 ) {
				strcpy(dbs_d_order_line,value);
		} else if ( strcmp(param_name,"dbs_i_order_line" ) == 0 ) {
				strcpy(dbs_i_order_line,value);
		} else if ( strcmp(param_name,"dbs_d_new_order" ) == 0 ) {
				strcpy(dbs_d_new_order,value);
		} else if ( strcmp(param_name,"dbs_i_new_order" ) == 0 ) {
				strcpy(dbs_i_new_order,value);
		} else {
			fprintf(stderr,"Value not accepted\n") ;
			return(1);
		}
	   fscanf(lfp,"%s", fileline);
    }
   return (0) ;
  }
/*
 * dbs_global,data01 o
 * dbs_d_warehouse,data01
 * dbs_i_warehouse,data01
 * dbs_d_item,data01
 * dbs_i_item,data01
 * dbs_d_stock,data03 
 * dbs_i_stock,data01
 * dbs_d_district,data01
 * dbs_i_district,data01
 * dbs_d_customer,rootdbs
 * dbs_i_customer,data01 
 * dbs_d_history,data03
 * dbs_i_history,data01
 * dbs_d_orderr,data02 
 * dbs_i_orderr,data01 
 * dbs_d_order_line,data02
 * dbs_i_order_line,data01
 * dbs_d_new_order,data01
 * dbs_i_new_order,data01
 */
