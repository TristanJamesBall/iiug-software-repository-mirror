#	@(#)$Id: Install.mk,v 1.2 1997/05/12 09:46:35 johnl Exp $
#
#	@(#)JLSS Informix Administration Tools Version 2 (1997-05-12)
#
#######################
# Distribution System #
#######################

BASENAME = ixadm

FILES.nmd = \
	${BASENAME}.nmd \
	mknmd \
	mkpath \
	mkversion

FILES.bod = \
	${BASENAME}.bod \
	${BASENAME}.ins \
	${BASENAME}.lst \
	instfile \
	jlss \
	mkbod \
	mkpath

NMD:	${FILES.nmd} .FORCE
	mknmd . $@ ${BASENAME}.nmd

BOD:	${FILES.bod} .FORCE
	mkbod . $@ ${BASENAME}.bod

######################################
# Non-preferred distribution targets #
######################################
#nmd:	${FILES.nmd} .FORCE
#	mknmd . . ${BASENAME}.nmd
#
#bod:	${FILES.bod} .FORCE
#	mkbod . . ${BASENAME}.bod
######################################

mkversion:	mkversion.sh
	rm -f $@
	sh $? $? >$@
	chmod 555 $@
