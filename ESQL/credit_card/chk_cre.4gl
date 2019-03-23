{ chk_cre.4gl  Guy St-Amant }

MAIN
  DEFINE creditcard CHAR(19),
	exp CHAR(4),
	trans_typ,answer CHAR(1),
	apv_code,seq_no CHAR(6),
	ref_no CHAR(8),
	notes,ic_msg CHAR(65),
	totalrec MONEY,
	ret_code INT

    LET answer = "X"
    LET ic_msg = ""
    LET ret_code = 0
    LET creditcard = "Your credit card #"
    LET exp = "9411"
    LET trans_typ = "S"
    LET apv_code = ""
    LET seq_no = ""
    LET ref_no = ""
    LET notes = "This is a test of the credit card system "
    LET totalrec = 1.01

    WHILE (answer NOT MATCHES "[Yy]")
     CALL credit_chk(creditcard,exp,trans_typ,apv_code,seq_no,ref_no,notes,
	totalrec) RETURNING apv_code,seq_no,ref_no,ic_msg,ret_code

     DISPLAY apv_code
     DISPLAY seq_no
     DISPLAY ref_no
     DISPLAY ic_msg
     DISPLAY ret_code
     PROMPT "Press y to quit loop " FOR CHAR answer
    END WHILE
END MAIN
