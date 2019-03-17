{
	@(#)spiw.4gl	7.1 90/08/23
	@(#)Built by: FGLBLD Version 6.08 (01/12/1989)
	@(#)Window functions for SPI on Spi
}

{ Manipulate I/O portion of screen }
FUNCTION wio_spi(cmd)

    DEFINE
		cmd		INTEGER

    CASE cmd
	WHEN 0     { display the border }
		OPEN WINDOW w_io_spi AT 5,3 WITH 18 ROWS, 76 COLUMNS
			ATTRIBUTE (FORM LINE FIRST)
	WHEN 1     { close the screen }
		CLOSE WINDOW w_io_spi
	WHEN 2     { make form window current }
		CURRENT WINDOW IS w_io_spi
	WHEN 3		{ Clear window }
		CLEAR WINDOW w_io_spi
	OTHERWISE
		CALL fatal_error("Invalid command passed to wio_spi")
	END CASE

END FUNCTION {wio_spi}

{ Manipulate border portion of screen }
FUNCTION wbd_spi(cmd)

    DEFINE
		cmd		INTEGER

    CASE cmd
	WHEN 0     { display the border }
		OPEN WINDOW w_bd_spi AT 2,2 WITH 21 ROWS, 78 COLUMNS
			ATTRIBUTES ( BORDER )
	WHEN 1     { close the screen }
		CLOSE WINDOW w_bd_spi
	WHEN 2     { make form window current }
		CURRENT WINDOW IS w_bd_spi
	WHEN 3		{ Clear window }
		CLEAR WINDOW w_bd_spi
	OTHERWISE
		CALL fatal_error("Invalid command passed to wio_spi")
	END CASE

END FUNCTION {wbd_spi}

{ Manipulate menu portion of screen }
FUNCTION wmn_spi(cmd)

    DEFINE
		cmd		INTEGER

    CASE cmd
	WHEN 0
		OPEN WINDOW w_mn_spi AT 2,2 WITH 2 ROWS, 78 COLUMNS
			ATTRIBUTES ( BORDER )
	WHEN 1
		CLOSE WINDOW w_mn_spi
	WHEN 2
		CURRENT WINDOW IS w_mn_spi
	WHEN 3		{ Clear window }
		CLEAR WINDOW w_mn_spi
	OTHERWISE
		CALL fatal_error("Invalid command passed to wmn_spi")
    END CASE

END FUNCTION {wmn_spi}
