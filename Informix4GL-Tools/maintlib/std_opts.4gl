{*	4gp source *}
{******************************************************************************
*
*	$Author: oasis $
*
*	$Date: 95/09/21 11:32:40 $
*
*	$Revision: 1.2 $
*
*	Doc Refs:	OASIS Common Library functions
*
*	Purpose:	General purpose of the functions defined in this file.
*
*	Usage:		Description of each function in file and return values
*
*	Library		Names of any functions used that are NOT a part of the sources
*	Functions:	for this program.
*
*
*	Modification Log
*===============================================================================
*
*	$Log:	std_opts.4gp,v $
*	Revision 1.2  95/09/21  11:32:40  11:32:40  oasis (OASIS Source Administrator)
*	Commented out the DISPLAY/INPUT ATTIBUTES since they cause RDS to override
*	the DISPLAY attributes used in BEFORE/AFTER field statements.
*	M. Denham 210995
*	
*	Revision 1.1  95/09/01  13:30:15  13:30:15  oasis (OASIS Source Administrator)
*	Initial revision
*	
*
*******************************************************************************}
{*

*}

{******************************************************************************
*																			  *
*	FUNCTION NAME: set_std_options
*																			  *
*	AUTHOR:			Mark Denham								DATE: 16/01/92	  *
*																			  *
*	PURPOSE:		Set options for application ie form line, message line etc*
*					This function makes it possible for screens that are	  *
*					handled in a different manner (ie forced to use non-std	  *
*					settings to reset them for the rest of the application	  *
*					afterwards. The options chosen are picked to minimise the *
*					differences between 'common' keys from one third party	  *
*					product (ie Informix/Wordperfect) to another, for example *
*					Wordperfect uses F1 for help, so do we.					  *
*																			  *
*	PARAMETERS:
*																			  *
*	RETURNS:
*																			  *
*	MODIFICATION LOG														  *
*	NAME			DATE		DESCRIPTION OF CHANGE						  *
*	Mark Denham		17-2-92		Change whenever error continue to whenever	  *
*								error fatal_err() as per isd5 program standard*
*	Mark Denham		26-2-92		Remove whenever error statement.			  *
******************************************************************************}


FUNCTION dummy_std_opts()

	DEFINE rcsfileid CHAR(100)

--	******************** CHANGE THIS AS REQUIRED ***************************

	WHENEVER ANY ERROR CALL fatal_err

	LET rcsfileid = "$@(#)$Header: std_opts.4gp,v 1.2 95/09/21 11:32:40 oasis Exp $";

END FUNCTION

function set_std_options()

	if( log_started() = FALSE ) then
		call setup_errorlog()
	end if

	{ Some notes on why these settings have been used: }
	{	1) next/previous key are set to ambiguose codes because PC keyboards }
	{		are being used, these have PGUP/PGDN keys.						 }
	{	2) The colours chosen are largely only for demos and development, in }
	{		reality the user terminals don't have them.						 }
	{	3) Input wrap was chosen so that the user has time to ensure that	 }
	{		they are happy with what they have got on the screen and are	 }
	{		required to press a key to take any action.						 }
	{	4) Prompt, message and comment lines are the same because bordered	 }
	{		windows are used and the number of lines available is assumed to }
	{		be a maximum of 24 (allowing for small screens).				 }
	{	5) The delete key is disabled, any input array that allows delete	 }
	{		must handle it specifically. This allows for confirmed deletion/ }
	{		undeletion of rows in the list.									 }
	{	6) The accept key is set specifically so that changes to its default }
	{		value do not permiate through the application (ie this function  }
	{		resets ALL default options.										 }
	
	options
{
			display attribute(normal),
			input attribute(normal),
}
			input wrap,
			error line 24,
			prompt line last - 1, 
			comment line last - 1,
			message line last - 1,
			form line 3,
			accept key ESC,						{ Set accept explicitly }
			help key F1,
{
			help file HELPPATHNAME,
}
			insert key   F4,
			next key     F35,					{ Hopefully user won't press }
			previous key F34,					{ Hopefully user won't press }
			delete key   F36					{ Hopefully user won't press }

end function

