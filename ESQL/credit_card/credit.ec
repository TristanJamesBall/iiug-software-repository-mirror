/**  credit.ec  program Guy St-Amant July 1994  **/

#include "ctools.h"
#include <stdio.h>
#include <string.h>
#include <sys/signal.h>
#include <setjmp.h>
$include sqlca;
#define ERROR (-1)


/* Program Created by Guy St-Amant February 94 */
int FROMTIMEOUT = 1, MAXTRIES = 15,tries,loop;
FILE    *ap,*hp,*rp,*fopen();
int	abort_p();
int	oldint,oldquit,oldhup,oldterm,oldalarm;
static jmp_buf jmp;
int credit_chk()
{
   char creditcard[ 20 ];
   char exp[ 5 ];
   char sh_exp[ 5 ];
   char sh_creditcard[ 20 ];
   char trans_type[ 2 ];
   char apv_code[ 7 ];
   char seq_no[ 7 ];
   char sh_seq_no[ 7 ];
   char ref_no[ 9 ];
   char ref_noap[ 9 ];
   char sh_ref_no[ 9 ];
   char sh_apv_code[ 7 ];
   char capt_msgap[ 50 ];
   char capt_msgapp[ 50 ];
   char sh_capt_msg[ 16 ];
   char tmp_capt_msg[ 16 ];
   dec_t totalrec;
   dec_t p_trans;
   dec_t p_tot;
   char camt1[ 38 ];
   char lname[ 16 ];
   char notes[ 66 ];
   char sh_notes[ 66 ];
   char ic_msg[ 71 ];
   int ret_code;
	 char ext[80];
	 char ext1[80];
	 char icver_ida[4];
        int  cnt,i,k,c_cnt;
        char *lognm;
        char *getlogin();
	char *getenv();
	char *icver_id = icver_ida;
	char trans_short;
	char trans_proc[3];
	char afile[34];
	char rfile[34];
	char hfile[34];
	char msg[60];
        char cmd[81];
	char comment[21];
	char messag[190];
	char ret_msg[161];
	char *pdest;
	char *trans_msg = ic_msg;
	char *apv_no;
	char *ref_nop = ref_no;
	char *ref_nopp = ref_noap;
	char *capt_msg = capt_msgap;
	char *capt_msgp = capt_msgapp;
	char *ref_id;
	char *seq_nop = seq_no;
	char *apv_codep = apv_code;

        lognm = getlogin();
	icver_id=getenv("ICVER_ID");
        strcpy(ic_msg,"");
	if (stcmpr(icver_id,"") == 0)  /* If not set then use 008 */
		strcpy(icver_id,"008");
	popdec(&totalrec);
	popquote(notes,66);
	popquote(ref_no,9);
	popquote(seq_no,7);
	popquote(apv_code,7);
	popquote(trans_type,2);
	popquote(exp,5);
	popquote(creditcard,20);
/**	printf("\n\r %s %s %s %s ",creditcard,exp,trans_type,notes);  **/
/**     pf_getval("card", creditcard, CCHARTYPE, 20);   **/
/**     pf_getval("exp", exp, CCHARTYPE, 5);            **/
/**	pf_getval("t0",trans_type, CCHARTYPE, 2);            **/
/**	pf_getval("apvc",apv_code, CCHARTYPE, 7);            **/
/**	pf_getval("seq_no",seq_no, CCHARTYPE, 7);            **/
/**	pf_getval("ref_no",ref_no, CCHARTYPE, 9);            **/
/**	pf_getval("f067",notes, CCHARTYPE, 66);           **/
/**      pf_getval("f066", &totalrec, CDECIMALTYPE, 0);            **/

        stchar(exp,sh_exp,5);
        c_cnt=byleng(sh_exp,5);
        ldchar(exp,c_cnt,sh_exp);

        stchar(creditcard,sh_creditcard,20);
        c_cnt=byleng(sh_creditcard,20);
        ldchar(creditcard,c_cnt,sh_creditcard);

        stchar(apv_code,sh_apv_code,7);
        c_cnt=byleng(sh_apv_code,7);
        ldchar(apv_code,c_cnt,sh_apv_code);

        stchar(ref_no,sh_ref_no,9);
        c_cnt=byleng(sh_ref_no,9);
        ldchar(ref_no,c_cnt,sh_ref_no);

        stchar(seq_no,sh_seq_no,7);
        c_cnt=byleng(sh_seq_no,7);
        ldchar(seq_no,c_cnt,sh_seq_no);

        stchar(notes,sh_notes,66);
        c_cnt=byleng(sh_notes,66);
        ldchar(notes,c_cnt,sh_notes);

        dectoasc(&totalrec, camt1, 11, 2);
        ldchar(camt1,11,camt1);

/**printf(" %s %s %s %s %s %s\r\n",sh_creditcard,sh_exp,sh_apv_code,sh_seq_no,sh_ref_no,trans_type);  **/
	strcpy(ext,",\"\",\"\",\"\",\"\",\"\",\"\",\"\",\"\",\"\",\"\",\"\",\"\",\"\",\"\",\"\",\"\"");
	strcpy(ext1,",\"\",\"\",\"\",\"\",\"\",\"\",\"\",\"\",\"\",\"\",\"\",\"\",\"\",\"\",\"\"");
        trans_short =  trans_type[0];

        switch(trans_short) {
          case 'S':
		strcpy(trans_proc,"C1");
	        sprintf(messag,"\"%s\",\"%s,\",\"%s\",\"%s\",\"%s\",\"%s\"%s\n",
		    trans_proc,lognm,sh_notes,sh_creditcard,sh_exp,camt1,ext);
	        break;
          case 'V':
                deccvint(0,&p_trans);
		if (deccmp(&totalrec,&p_trans) == -1) {  /** Check for -amt **/
                   decsub(&p_trans,&totalrec,&p_tot);  /** then convert to + **/
                   dectoasc(&p_tot, camt1, 11, 2);
                   ldchar(camt1,11,camt1);
							}
		strcpy(trans_proc,"C2");
	        sprintf(messag,"\"%s\",\"%s,\",\"%s\",\"%s\",\"%s\",\"%s\"\
,\"%s\"%s\n", trans_proc,lognm,sh_notes,sh_creditcard,sh_exp,camt1,
		sh_ref_no,ext1);
	        break;
          case 'R':
                deccvint(0,&p_trans);
                decsub(&p_trans,&totalrec,&p_tot);
                dectoasc(&p_tot, camt1, 11, 2);
                ldchar(camt1,11,camt1);
		strcpy(trans_proc,"C3");
	        sprintf(messag,"\"%s\",\"%s,\",\"%s\",\"%s\",\"%s\",\"%s\"%s\n",
		    trans_proc,lognm,sh_notes,sh_creditcard,sh_exp,camt1,ext);
	        break;
          case 'F':
		strcpy(trans_proc,"C5");
	        sprintf(messag,"\"%s\",\"%s,\",\"%s\",\"%s\",\"%s\",\"%s\"\
,\"%s\"%s\n", trans_proc,lognm,sh_notes,sh_creditcard,sh_exp,camt1,
		sh_apv_code,ext1);
	        break;
			      }


	strcpy(rfile,"/v/usr/icverify/multi/ICVER");
	strcat(rfile,icver_id);
	strcat(rfile,".REQ");
	strcpy(afile,"/v/usr/icverify/multi/ICVER");
	strcat(afile,icver_id);
	strcat(afile,".ANS");
	strcpy(hfile,"/v/usr/icverify/multi/ICVER");
	strcat(hfile,icver_id);
	strcat(hfile,".HLD");

	sprintf(cmd,"rm %s 2>1 > /dev/null",afile);
	system(cmd);   /* Remove old answer  code file */

        if ((rp=fopen(rfile,"w")) == NULL) {
		msg_prog(0,"chk","Could not prepare file for ICverify");
					  }
/**	printf("\r\n%s",messag);  **/
	fprintf(rp,"%s",messag);
        fclose(rp);


        if ((oldint = signal(SIGINT, abort_p)) == ERROR ||
	    (oldquit = signal(SIGQUIT,abort_p)) ==  ERROR ||
	    (oldhup = signal(SIGHUP,abort_p)) ==  ERROR ||
	    (oldterm = signal(SIGTERM,abort_p)) ==  ERROR ||
	    (oldalarm = signal(SIGALRM,abort_p)) == ERROR)  {
	    printf("Error while setting signals\n");
	    ret_code = 1;
		}

	while(1) {
	  loop = 0;
	  tries = MAXTRIES;
	 if (setjmp(jmp) == FROMTIMEOUT && --tries == 0) {
		msg_prog(1,"chk","Quitting the credit card approval process                 ");
        	signal(SIGINT, oldint);
		signal(SIGQUIT,oldquit);
		signal(SIGHUP,oldhup);
		signal(SIGTERM,oldterm);
		signal(SIGALRM,oldalarm);
		strcpy(apv_code,"Quit");
		ret_code = 1;
                retquote(apv_code);
                retquote(seq_no);
                retquote(ref_no);
                retquote(ic_msg);
		retint(ret_code);
      /**  	pf_putval(apv_code, CCHARTYPE, "apvc");  **/
	/**	pf_putval(seq_no, CCHARTYPE, "seq_no");  **/
	/**	pf_putval(ref_no, CCHARTYPE, "ref_no");   **/
	/**	pf_putval(ic_msg, CCHARTYPE, "f168");  **/
	  	fclose(hp);
		fclose(ap);
		/**break;**/
		return(5);
					}

	  alarm(5);
	  sprintf(msg,"WAITING FOR %s",hfile);
	  while (((hp=fopen(hfile,"r")) == NULL) && (loop == 0))
	    {
	   	 loop=0;
		 msg_prog(tries,"chk",msg);
		 sleep(1);
	    }
	  fclose(hp);

	  sprintf(msg,"WAITING FOR %s",afile);
	  while ((ap=fopen(afile,"r")) == NULL)
	    {
	   	 loop=1;
		 msg_prog(tries,"chk",msg);
		 sleep(1);
	    }
	  break;
	  }


        signal(SIGINT, oldint);
	signal(SIGQUIT,oldquit);
	signal(SIGHUP,oldhup);
	signal(SIGTERM,oldterm);
	signal(SIGALRM,oldalarm);
	alarm(0);
	msg_prog(0,"chk","OK processed                                              ");

      while (fgets(ret_msg,160,ap) != NULL)
	{ cnt = 0;
	}
    /*printf("\n\r%s",ret_msg); */

     cnt = 0;
     pdest = strtok(ret_msg,"'\",\"',");  /* Find first token */
     while ( pdest !=NULL) {
	switch(cnt) {
	  case 0:
		break;
	  case 1:
		break;
	  case 2:
		trans_msg = pdest;
		break;
	  case 3:
		break;
	  case 4:
		seq_nop = pdest;
		break;
                     }
	/*	printf("\r\nToken %d: %s\n",cnt,pdest);  */
		cnt++;
	pdest = strtok (NULL,"'\",\"',");  /* Find next token */
                           }
	strncpy(ic_msg,trans_msg,71);
	strncpy(seq_no,seq_nop,7);

     cnt = 0;
     pdest = strtok(trans_msg,"\>");  /* Find first token */
     while ( pdest !=NULL) {
	switch(cnt) {
	  case 0:
		capt_msg = pdest;
		break;
	  case 1:
		break;
	  case 2:
		ref_nop = pdest;
		break;
	  case 3:
		break;
                     }
	/*	printf("Capt_msg %d: %s\n",cnt,pdest);   */
		cnt++;
	pdest = strtok (NULL,"\>");  /* Find next token */
                           }

/*     printf("\n\rcapt_msg =XX%sXX\n\r",capt_msg);   */
     strcpy(tmp_capt_msg,capt_msg);
     cnt = 0;
     pdest = strtok(capt_msg," ");  /* Find first token */
     while ( pdest !=NULL) {
	switch(cnt) {
	  case 0:
		capt_msgp = pdest;
		break;
	  case 1:
		apv_codep = pdest;
		break;
                     }
/*		printf("Apv_cd %d: %s\n",cnt,pdest); */
		cnt++;
	pdest = strtok (NULL," ");  /* Find next token */
                           }
	
   /**     printf("\n\rtmp_capt_msg =XX%sXX",tmp_capt_msg);  **/
	strncpy(apv_code,apv_codep,7);
	ret_code = 0;

	if (stcmpr(tmp_capt_msg,"DUPLICATE TRANS") == 0)  {
		ret_code = 1;
		strncpy(apv_code,capt_msgp,7);        }
	if (stcmpr(tmp_capt_msg,"CAPTURE COMPLET") == 0)  {
		strncpy(apv_code,sh_apv_code,7);
		ret_code = 0; }
	if (stcmpr(tmp_capt_msg,"VOID COMPLETE  ") == 0)  {
		ret_code = 2;
		strncpy(apv_code,capt_msgp,7);        }
	if (stcmpr(tmp_capt_msg,"NO DATA MATCH  ") == 0)  {
		ret_code = 1;
		strncpy(apv_code,"NODATA",7);        }
	if (stcmpr(tmp_capt_msg,"    REDO        ") == 0)  {
		ret_code = 1;
		strncpy(apv_code,"REDO  ",7);        }
	if (stcmpr(tmp_capt_msg,"TIME OUT") == 0)  {
		ret_code = 1;
		strncpy(apv_code,"REDO  ",7);        }
	if (stcmpr(tmp_capt_msg,"INVALID ACCOUNT NUMBER") == 0)  {
		ret_code = 1;
		strncpy(apv_code,"REDO  ",7);        }
		
		
     cnt = 0;
     pdest = strtok(ref_nop," ");  /* Find first token */
     while ( pdest !=NULL) {
	switch(cnt) {
	  case 0:
		break;
	  case 1:
		break;
	  case 2:
		ref_nopp = pdest;
		break;
                     }
/*		printf("ref_no %d: %s\n",cnt,pdest); */
		cnt++;
	pdest = strtok (NULL," ");  /* Find next token */
                           }
	
	strncpy(ref_no,ref_nopp,9);
	
                retquote(apv_code);
                retquote(seq_no);
                retquote(ref_no);
                retquote(ic_msg);
		retint(ret_code);
      /**  	pf_putval(apv_code, CCHARTYPE, "apvc");  **/
	/**	pf_putval(seq_no, CCHARTYPE, "seq_no");  **/
	/**	pf_putval(ref_no, CCHARTYPE, "ref_no");   **/
	/**	pf_putval(ic_msg, CCHARTYPE, "f168");  **/
	fclose(hp);
	fclose(ap);

	if (ret_code == 1) {
	msg_prog(0,"chk","Error this transaction is not processed                   ");
			   }
	return(5);
        /**        return(ret_code);  **/
}

int
abort_p(signo)
int signo;
{
char ch;
	fflush(stdout);
	if (signo == SIGALRM) {
	 if (tries == 1) {
	    msg_prog(0,"chk","Do you want to continue (w)aiting or (A)bort");
       	    scanf("%c",ch);
            if ((stcmpr(ch,"W") == 0 ) || (stcmpr(ch,"w") == 0)) {
			 loop = 1;
                	 tries = MAXTRIES;
			 fclose(ap);
                                      }
            if ((stcmpr(ch,"A") == 0 ) || (stcmpr(ch,"a") == 0)) {
			 	/**  Quitting  (Alarm is already at 0) **/
			 	tries = 1;
				      }
	                  }
	 	 signal(SIGALRM,abort_p);
	 	 longjmp(jmp,FROMTIMEOUT);
	} else
	    /** Quitting   (Reset alarm to 0) **/
		alarm(0);
		tries = 1;

	longjmp(jmp,FROMTIMEOUT);
}


msg_prog(err_no1,stat_typ1,stat_name1)
int err_no1;
char stat_typ1[4];
char stat_name1[60];
{
char errstr[80];
        sprintf(errstr,"msg-no %2d in %s  %s",err_no1,
		stat_typ1,stat_name1);
                printf(" \r%s",errstr);

}
