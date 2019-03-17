#####################################################################e
#	@(#) lib_std_glb.4gl 1.1.1.2 98/02/12
#	NAME 	:	lib_std.4gl
#	PURPOSE : 	Non-database specific data control functions:
#				- record locking
#				- error trapping
#	Created:	29-08-91
#	Authors	: 	 JH
#####################################################################e

globals
define	_online				smallint							#416


	# Error classification "constants"
define  _ok					smallint
define  _duplicate			smallint
define  _locked				smallint
define  _no_perm			smallint
define  _unknown			smallint

define	_lock_cond			char(256)
define	_lock_tab			char(26)
define	_lock_col			char(26)
end globals
