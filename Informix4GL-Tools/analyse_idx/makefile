
i4gl_ver	:	analyse_idx idx_form.frm selector.frm idxhelp.msg 

r4gl_ver	:	analyse_ix.4gi idx_form.frm selector.frm idxhelp.msg 

analyse_idx	:	analyse.4gl
			c4gl analyse.4gl dialg_lib.o -o $@ 
			rm analyse.ec analyse.c

analyse_ix.4gi	:	analyse.4gl dialg_lib.4gl
			fglpc analyse.4gl 
			fglpc dialg_lib.4gl 
			cat analyse.4go dialg_lib.4go >analyse_ix.4gi

dialg_lib.o	:	dialg_lib.4gl
			c4gl -c dialg_lib.4gl
			rm dialg_lib.ec dialg_lib.c

idx_form.frm	:	idx_form.per
			form4gl idx_form.per

selector.frm	:	selector.per
			form4gl selector.per

idxhelp.msg	:	idxhelp.txt
			mkmessage idxhelp.txt idxhelp.msg

sharfile	:	READ.ME analyse.4gl dialg_lib.4gl \
			idx_form.per selector.per idxhelp.txt makefile \
			idx_scansrc 
			shar READ.ME analyse.4gl dialg_lib.4gl \
			idx_form.per selector.per idxhelp.txt makefile \
			idx_scansrc > idx_analyser.sh
