{
	@(#)incdec.4gl	7.1 90/08/23
	@(#)Built by: FGLBLD Version 6.08 (01/12/1989)
	@(#)Modular arithmetic functions
}

FUNCTION inc_modulo(i, n)

	DEFINE
		i		INTEGER,
		n		INTEGER

	{ i unconstrained }
	LET i = (i + 1) MOD n
	{ i in range -n:n-1 }
	IF i <= 0 THEN
		LET i = i + n
	END IF
	{ i in range 1:n }

	RETURN i

END FUNCTION {inc_modulo}

FUNCTION dec_modulo(i, n)

	DEFINE
		i		INTEGER,
		n		INTEGER

	{ i unconstrained }
	LET i = (i - 1) MOD n
	{ i in range -n:n-1 }
	IF i <= 0 THEN
		LET i = i + n
	END IF
	{ i in range 1:n }

	RETURN i

END FUNCTION {dec_modulo}
