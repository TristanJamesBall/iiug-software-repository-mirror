#########################################################################################################
# This sample 4GL application demonstrates the C functions for Excel 4.0 file creation.     
# Refer to documentation for details.
#
# Note 1:
# The sequence of calling the functions are important in order to output legitimate Excel 4.0 file. 
# There  are some validations included in the C functions that returns an error code 255 if the calling 
# sequence is not per expected - always validate the error code returned.
#
# Note 2:
# Minus one (-1) was used to designate default values in most of the arguments.
#
# Note 3:
# Writing formulas with fgl_xls4w_wswrite was not extensively tested and likely to have bugs.
#
# WM Thum
# 22-Feb-2015
#
#########################################################################################################

MAIN

DEFINE lsfilename 	CHAR(100)			# Excel file name
{
DEFINE lswksheet  	CHAR(200)   	# Worksheet name
DEFINE lnWBHandler	INTEGER     	# Workbook file handler
DEFINE lnWSHandler	INTEGER     	# Worksheet file handler
DEFINE lnErrCode	INTEGER					# Err code 
DEFINE lnNormalFontIdx	INTEGER		# Index to Font
DEFINE lnNumFormatIdx	INTEGER     # Index to Number Format
DEFINE lnNormalXFIdx	INTEGER     # Index to XF
}
DEFINE wshandle1, wshandle2, wshandle3, wbhandle INTEGER    # Worksheet file handlers
DEFINE errcode, fontindex, formatindex, xfindex1, xfindex2, xfarea INTEGER


{
# Create Excel file.
CALL fgl_xls4w_wbcreate(lsfilename) RETURNING lnErrCode, lnWBHandler
# Create new worksheet
LET lswksheet  = "TEST1"
CALL fgl_xls4w_wsnew(lswksheet  ) RETURNING lnErrCode, lnWSHandler
# Call begin formatting section.
CALL fgl_xls4w_wsfmtbeg(lnWSHandler, -1, -1, -1, 1) RETURNING lnErrCode
# Call add new font.index (optional and repeatable)
CALL fgl_xls4w_wsaddfont(lnWSHandler, -1, -1,-1, "Courier") RETURNING lnErrCode, lnNormalFontIdx
# Call page setting
CALL fgl_xls4w_wspagesetting(lnWSHandler, "L", "C", "R", "", "", "",1, 1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1) RETURNING lnErrCode
# Call add new format setting (optional and repeatable)
CALL fgl_xls4w_wsaddformat(lnWSHandler, "0.0")	RETURNING lnErrCode, lnNumFormatIdx 
# Call window protect
CALL fgl_xls4w_wswindowprotect(lnWSHandler,0) RETURNING lnErrCode
# Call excel format setting (optional and repeatable)
CALL fgl_xls4w_wsaddxf(lnWSHandler, lnNormalFontIdx, -1, -1, -1, -1, -1, -1) RETURNING lnErrCode, lnNormalXFIdx
# Call set default column width
CALL fgl_xls4w_wsdefcolwidth(lnWSHandler,-1) RETURNING lnErrCode
# Call column settting (optional and repeatable)
CALL fgl_xls4w_wsaddcolinfo(lnWSHandler, 1, 10, 20, 1,0,0,0) RETURNING lnErrCode
# Call end formatting section
CALL fgl_xls4w_wsfmtend(lnWSHandler) RETURNING lnErrCode
# Call write cell value (optional and repeatable)
CALL fgl_xls4w_wswrite(lnWSHandler, 1, 1, lnNormalXFIdx, 0, 0, "Test", 2) RETURNING lnErrCode
# Write and close file.
CALL fgl_xls4w_wbclose(lnWBHandler, lnWSHandler) RETURNING  lnErrCode
}

#########################################################################################################
# STEP 1 (MANDATORY) - Create the Excel file (workbook)
# Workbook handle stored in 'wbhandle'
#########################################################################################################

LET lsfilename = "testxls.xls"

CALL fgl_xls4w_wbcreate(lsfilename) RETURNING errcode, wbhandle
IF errcode <> 0 THEN
   DISPLAY "create workbook failed"
   EXIT PROGRAM(1)
END IF

#********************************************************************************************************
#********************************************************************************************************
# TWO WORKSHEETS ARE CREATED IN THIS EXAMPLE
#********************************************************************************************************
#********************************************************************************************************

#########################################################################################################
# STEP 2A (MANDATORY) - Create a new (first) worksheet named "TEST SHEET 1"
# Worksheet 1 handle stored in 'wshandle1'
#########################################################################################################

CALL fgl_xls4w_wsnew("TEST SHEET 1") RETURNING errcode, wshandle1
IF errcode <> 0 THEN
   DISPLAY "new worksheet 'TEST SHEET 1' failed"
   EXIT PROGRAM(1)
END IF

#########################################################################################################
# STEP 2B (OPTIONAL - if require more than 1 worksheet) - Create a new (second) worksheet named "TEST SHEET 2"
# Worksheet 2 handle stored in 'wshandle2'
#########################################################################################################

CALL fgl_xls4w_wsnew("TEST SHEET 2") RETURNING errcode, wshandle2
IF errcode <> 0 THEN
   DISPLAY "new worksheet 'TEST SHEET 2' failed"
   EXIT PROGRAM(1)
END IF

#########################################################################################################
# STEP 2C (OPTIONAL - if require more than 1 worksheet) - Create a new (third) worksheet named "TEST SHEET 3"
# Worksheet 3 handle stored in 'wshandle3'
#########################################################################################################
{
CALL fgl_xls4w_wsnew("TEST SHEET 3") RETURNING errcode, wshandle3
IF errcode <> 0 THEN
   DISPLAY "new worksheet 'TEST SHEET 3' failed"
   EXIT PROGRAM(1)
END IF
}

#***********************************#
#***********************************#
# BEGIN CONSTRUCTION OF WORKSHEET 1 #
#***********************************#
#***********************************#

#########################################################################################################
# STEP 3 (MANDATORY) - Write the format begin section (refer to documentation for usage)
#########################################################################################################

CALL fgl_xls4w_wsfmtbeg(wshandle1, 0, 1, 175, 1) RETURNING errcode
IF errcode <> 0 THEN
   DISPLAY "format begin failed"
   EXIT PROGRAM(1)
END IF

#########################################################################################################
# STEP 4 (OPTIONAL & REPEATABLE) - Add new font definition
# Font definition added to worksheet 1 and referred by 'fontindex'
#########################################################################################################

CALL fgl_xls4w_wsaddfont(wshandle1, (16*13)+8, 3, 2, "Courier") RETURNING errcode, fontindex
IF errcode <> 0 THEN
   DISPLAY "add font failed"
   EXIT PROGRAM(1)
ELSE
#   DISPLAY "Font added - index = ", fontindex
END IF

#########################################################################################################
# STEP 5 (OPTIONAL & REPEATABLE for each worksheet) - Page setting 
# Page setting defined for worksheet 1
#########################################################################################################

CALL fgl_xls4w_wspagesetting(wshandle1, "HEADL", "HEADC", "HEADR", "", "", "",
     1, 1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1) RETURNING errcode
IF errcode <> 0 THEN
   DISPLAY "page setting failed"
   EXIT PROGRAM(1)
END IF

#########################################################################################################
# STEP 6 (OPTIONAL & REPEATABLE) - Add new format definition
# Format definition added to worksheet 1 and referred by 'formatindex'
#########################################################################################################

CALL fgl_xls4w_wsaddformat(wshandle1, "##,##.00") RETURNING errcode, formatindex
IF errcode <> 0 THEN
   DISPLAY "add format failed"
   EXIT PROGRAM(1)
ELSE
#   DISPLAY "Format added - index = ", formatindex
END IF

#########################################################################################################
# STEP 7 (MANDATORY) - Set window protection record to the worksheet
#########################################################################################################

CALL fgl_xls4w_wswindowprotect(wshandle1, 0) RETURNING errcode
IF errcode <> 0 THEN
   DISPLAY "window protect failed"
   EXIT PROGRAM(1)
END IF

#########################################################################################################
# STEP 8 (OPTIONAL) - Add new excel format XF definition to worksheet 
# Require 'fontindex' & 'formatindex' from earlier 'fgl_xls4w_wsaddfont' & 'fgl_xls4w_wsaddformat'.
# FormatIndex stored in 'xfindex'
#########################################################################################################

CALL fgl_xls4w_wsaddxf(wshandle1, fontindex, formatindex, -1, -1, -1, -1, -1) RETURNING errcode, xfindex1
IF errcode <> 0 THEN
   DISPLAY "add xf failed"
   EXIT PROGRAM(1)
ELSE
#	 DISPLAY "XF added - index = ", xfindex1
END IF

#########################################################################################################
# STEP 9 (MANDATORY) - Set default column width (refer to documentation for usage)
#########################################################################################################

CALL fgl_xls4w_wsdefcolwidth(wshandle1, 8) RETURNING errcode
IF errcode <> 0 THEN
   DISPLAY "defcolwidth failed"
   EXIT PROGRAM(1)
END IF

#########################################################################################################
# STEP 10 (OPTIONAL & REPEATABLE) - Column info setting for worksheet (refer to documentation for usage)
#########################################################################################################

CALL fgl_xls4w_wsaddcolinfo(wshandle1, 1, 1, 256*20, -1, 0, 0, 0) RETURNING errcode
IF errcode <> 0 THEN
   DISPLAY "add colinfo failed"
   EXIT PROGRAM(1)
END IF

#########################################################################################################
# STEP 11 (MANDATORY) - Construct end of formatting section 
#########################################################################################################

CALL fgl_xls4w_wsfmtend(wshandle1) RETURNING errcode
IF errcode <> 0 THEN
   DISPLAY "format end failed"
   EXIT PROGRAM(1)
END IF

#***********************************#
#***********************************#
# BEGIN CONSTRUCTION OF WORKSHEET 2 #
#***********************************#
#***********************************#

#########################################################################################################
# STEP 12 (MANDATORY) - Write the format begin section (refer to documentation for usage)
#########################################################################################################

CALL fgl_xls4w_wsfmtbeg(wshandle2, 0, 1, 175, 1) RETURNING errcode
IF errcode <> 0 THEN
   DISPLAY "format begin failed"
   EXIT PROGRAM(1)
END IF

#########################################################################################################
# STEP 13 (OPTIONAL & REPEATABLE) - Add new font definition
# Font definition added to worksheet 2 and referred by 'fontindex'
#########################################################################################################

CALL fgl_xls4w_wsaddfont(wshandle2, (16*13)+8, 3, 2, "Courier") RETURNING errcode, fontindex
IF errcode <> 0 THEN
   DISPLAY "add font failed"
   EXIT PROGRAM(1)
ELSE
#   DISPLAY "Font added - index = ", fontindex
END IF

#########################################################################################################
# STEP 14 (OPTIONAL & REPEATABLE for each worksheet) - Page setting 
# Page setting defined for worksheet 2
#########################################################################################################

CALL fgl_xls4w_wspagesetting(wshandle2, "HEADL", "HEADC", "HEADR", "", "", "",
     1, 1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1) RETURNING errcode
IF errcode <> 0 THEN
   DISPLAY "page setting failed"
   EXIT PROGRAM(1)
END IF

#########################################################################################################
# STEP 15 (OPTIONAL & REPEATABLE) - Add new format definition
# Format definition added to worksheet 2 and referred by 'formatindex'
#########################################################################################################

CALL fgl_xls4w_wsaddformat(wshandle2, "##,##.00") RETURNING errcode, formatindex
IF errcode <> 0 THEN
   DISPLAY "add format failed"
   EXIT PROGRAM(1)
ELSE
#   DISPLAY "Format added - index = ", formatindex
END IF

#########################################################################################################
# STEP 16 (MANDATORY) - Set window protection record to the worksheet
#########################################################################################################

CALL fgl_xls4w_wswindowprotect(wshandle2, 0) RETURNING errcode
IF errcode <> 0 THEN
   DISPLAY "window protect failed"
   EXIT PROGRAM(1)
END IF

#########################################################################################################
# STEP 17 (OPTIONAL) - Add new excel format XF definition to worksheet 
# Require 'fontindex' & 'formatindex' from earlier 'fgl_xls4w_wsaddfont' & 'fgl_xls4w_wsaddformat'.
# FormatIndex stored in 'xfindex'
#########################################################################################################

LET xfarea = (12*16*16*16)+(3*16*16)+(4*16)+1
#DISPLAY "xfarea = ", xfarea
CALL fgl_xls4w_wsaddxf(wshandle2, fontindex, formatindex, -1, -1, -1, xfarea, -1) RETURNING errcode, xfindex2
IF errcode <> 0 THEN
   DISPLAY "add xf failed"
   EXIT PROGRAM(1)
ELSE
#	 DISPLAY "XF added - index = ", xfindex2
END IF

#########################################################################################################
# STEP 18 (MANDATORY) - Set default column width (refer to documentation for usage)
#########################################################################################################

CALL fgl_xls4w_wsdefcolwidth(wshandle2, 8) RETURNING errcode
IF errcode <> 0 THEN
   DISPLAY "defcolwidth failed"
   EXIT PROGRAM(1)
END IF

#########################################################################################################
# STEP 19 (OPTIONAL & REPEATABLE) - Column info setting for worksheet (refer to documentation for usage)
#########################################################################################################

CALL fgl_xls4w_wsaddcolinfo(wshandle2, 1, 1, 256*20, -1, 0, 0, 0) RETURNING errcode
IF errcode <> 0 THEN
   DISPLAY "add colinfo failed"
   EXIT PROGRAM(1)
END IF

#########################################################################################################
# STEP 20 (MANDATORY) - Construct end of formatting section 
#########################################################################################################

CALL fgl_xls4w_wsfmtend(wshandle2) RETURNING errcode
IF errcode <> 0 THEN
   DISPLAY "format end failed"
   EXIT PROGRAM(1)
END IF

#***********************************#
#***********************************#
# BEGIN WRITING DATA TO WORKSHEETS  #
{
*  Syntax  : fgl_xls4w_wswrite(handle, row, col, xfindex, fvalue, fvaluetype, value, valuetype) returning errcode
*            handle     = the file handle to the worksheet stream
*            row        = the row number (0 based)
*            col        = the col number (0 based)
*            xfindex    = the index to the XF format to apply to this cell
*            fvalue     = the result of the formula expression if valuetype = xlsFormula
*                         and value is formula expression
*            fvaluetype = the data type for formula result (1=NUMBER, 2=STRING, 4=DATE, 5=BOOLEAN, 6=FORMULA, 6=ERROR)
*            value      = the actual value to populate to this cell
*            valuetype  = the data type for value (1=NUMBER, 2=STRING, 4=DATE, 5=BOOLEAN, 6=FORMULA, 6=ERROR, 7=NA)
}  
#***********************************#
#***********************************#

#########################################################################################################
# STEP 21 (OPTIONAL) - Write data to worksheet 1
# Write TODAY's DATE to cell R1C2 in WORKSHEET 1 with DEFAULT XF format (ie. default font and number format)
#########################################################################################################
CALL fgl_xls4w_wswrite(wshandle1, 1, 1, -1, 0, 0, "Date value in B1", 2) RETURNING errcode
IF errcode <> 0 THEN
   DISPLAY "write description failed"
   EXIT PROGRAM(1)
END IF

CALL fgl_xls4w_wswrite(wshandle1, 1, 2, -1, 0, 0, TODAY, 4) RETURNING errcode
IF errcode <> 0 THEN
   DISPLAY "write date failed"
   EXIT PROGRAM(1)
END IF

#CALL fgl_xls4w_wswrite(wshandle1, 2, 1, -1, 3, 1, "= SHEET( 1 , 0 , 0 )", 8) RETURNING errcode
#IF errcode <> 0 THEN
#   DISPLAY "write string failed"
#   EXIT PROGRAM(1)
#END IF

#########################################################################################################
# STEP 23 (OPTIONAL) - Write data to worksheet 1
# Write number "1899.2" to cell R2C2 in WORKSHEET 1 with DEFAULT XF format (ie. default font and number format)
#########################################################################################################

CALL fgl_xls4w_wswrite(wshandle1, 2, 1, -1, 0, 0, "Number format in B2", 2) RETURNING errcode
IF errcode <> 0 THEN
   DISPLAY "write description failed"
   EXIT PROGRAM(1)
END IF

CALL fgl_xls4w_wswrite(wshandle1, 2, 2, -1, 0, 0, 1899.2, 1) RETURNING errcode
IF errcode <> 0 THEN
   DISPLAY "write decimal 112.8 failed"
   EXIT PROGRAM(1)
END IF

#########################################################################################################
# STEP 24 (OPTIONAL) - Write data to worksheet 1
# Write number "112.8" to cell R3C2 in WORKSHEET 1 with DEFAULT XF format (ie. default font and number format)
#########################################################################################################

CALL fgl_xls4w_wswrite(wshandle1, 3, 1, -1, 0, 0, "Number format in B3", 2) RETURNING errcode
IF errcode <> 0 THEN
   DISPLAY "write description failed"
   EXIT PROGRAM(1)
END IF

CALL fgl_xls4w_wswrite(wshandle1, 3, 2, -1, 0, 0, 112.8, 1) RETURNING errcode
IF errcode <> 0 THEN
   DISPLAY "write decimal 112.8 failed"
   EXIT PROGRAM(1)
END IF

#########################################################################################################
# STEP 25 (OPTIONAL) - Write data to worksheet 1
# Write number "1000" to cell R4C2 in WORKSHEET 1 with 'xfindex1' format (predefined font and number format)
#########################################################################################################

CALL fgl_xls4w_wswrite(wshandle1, 4, 1, -1, 0, 0, "Font and number format in B4", 2) RETURNING errcode
IF errcode <> 0 THEN
   DISPLAY "write description failed"
   EXIT PROGRAM(1)
END IF

CALL fgl_xls4w_wswrite(wshandle1, 4, 2, xfindex1, 0, 0, 1000, 1) RETURNING errcode
IF errcode <> 0 THEN
   DISPLAY "write integer failed"
   EXIT PROGRAM(1)
END IF

#########################################################################################################
# STEP 26 (OPTIONAL) - Write data to worksheet 1
# Write formula "=$G$10+SUM($F$2:$G$2,3)" to cell R5C2 in WORKSHEET 1 with DEFAULT XF format (ie. default font and number format)
#########################################################################################################

CALL fgl_xls4w_wswrite(wshandle1, 5, 1, -1, 0, 0, "Formula in B5", 2) RETURNING errcode
IF errcode <> 0 THEN
   DISPLAY "write description failed"
   EXIT PROGRAM(1)
END IF

CALL fgl_xls4w_wswrite(wshandle1, 5, 2, -1, 0, 1, "= $R2$C2 + SUM( $R3$C2:$R4$C2 , 3 )", 6) RETURNING errcode
##CALL fgl_xls4w_wswrite(wshandle1, 5, 1, -1, 0, 1, "= SUM( $R2C2 + R3$C2 )", 6) RETURNING errcode
IF errcode <> 0 THEN
   DISPLAY "write formula '=2+1' failed"
   EXIT PROGRAM(1)
END IF

#########################################################################################################
# STEP 27 (OPTIONAL) - Write data to worksheet 1
# Write formula "=IF(F2=10,"OK","NG")" to cell R6C2 in WORKSHEET 1 with DEFAULT XF format (ie. default font and number format)
#########################################################################################################

CALL fgl_xls4w_wswrite(wshandle1, 6, 1, -1, 0, 0, "Formula in B6", 2) RETURNING errcode
IF errcode <> 0 THEN
   DISPLAY "write description failed"
   EXIT PROGRAM(1)
END IF
	
CALL fgl_xls4w_wswrite(wshandle1, 6, 2, -1, "NG", 2, "= IF( R5C2 = 3015 , 'OK' , 'NG' )", 6) RETURNING errcode
#CALL fgl_xls4w_wswrite(wshandle1, 6, 1, -1, 0, 1, "= COUNT( $R2$C6:$R2$C7 , 3 )", 6) RETURNING errcode
#CALL fgl_xls4w_wswrite(wshandle1, 6, 1, -1, 2, 1, "= ROW( R2$C6:R2C7 )", 6) RETURNING errcode
#CALL fgl_xls4w_wswrite(wshandle1, 6, 1, -1, 42, 7, "= NA()", 6) RETURNING errcode
#CALL fgl_xls4w_wswrite(wshandle1, 6, 1, -1, 0, 5, "= ISNA( R1C2 )", 6) RETURNING errcode
IF errcode <> 0 THEN
   DISPLAY "write formula count failed"
   EXIT PROGRAM(1)
END IF

#########################################################################################################
# STEP 28 (OPTIONAL) - Write data to worksheet 1
# Write boolean "TRUE" to cell R7C2 in WORKSHEET 1 with DEFAULT XF format (ie. default font and number format)
#########################################################################################################

CALL fgl_xls4w_wswrite(wshandle1, 7, 1, -1, 0, 0, "Boolean in B7", 2) RETURNING errcode
IF errcode <> 0 THEN
   DISPLAY "write description failed"
   EXIT PROGRAM(1)
END IF

CALL fgl_xls4w_wswrite(wshandle1, 7, 2, -1, 0, 0, 1, 5) RETURNING errcode
IF errcode <> 0 THEN
   DISPLAY "write boolean TRUE failed"
   EXIT PROGRAM(1)
END IF

#########################################################################################################
# STEP 29 (OPTIONAL) - Write data to worksheet 1
# Write error "NA" to cell R8C1 in WORKSHEET 1 with DEFAULT XF format (ie. default font and number format)
#########################################################################################################

CALL fgl_xls4w_wswrite(wshandle1, 8, 1, -1, 0, 0, "Error 'NA' in B8", 2) RETURNING errcode
IF errcode <> 0 THEN
   DISPLAY "write description failed"
   EXIT PROGRAM(1)
END IF

CALL fgl_xls4w_wswrite(wshandle1, 8, 2, -1, 0, 0, 42, 7) RETURNING errcode
IF errcode <> 0 THEN
   DISPLAY "write error NA failed"
   EXIT PROGRAM(1)
END IF

#########################################################################################################
# STEP 30 (OPTIONAL) - Write data to worksheet 1
# Write comments "HELP REMARKS" to cell R9C2 in WORKSHEET 1 
#########################################################################################################

CALL fgl_xls4w_wswrite(wshandle1, 9, 1, -1, 0, 0, "Comment in B9", 2) RETURNING errcode
IF errcode <> 0 THEN
   DISPLAY "write description failed"
   EXIT PROGRAM(1)
END IF

CALL fgl_xls4w_wsaddnote(wshandle1, 9, 2, "COMMENT ADDED") RETURNING errcode
IF errcode <> 0 THEN
   DISPLAY "add note failed"
   EXIT PROGRAM(1)
END IF

#########################################################################################################
# STEP 31 (OPTIONAL) - Write data to worksheet 2
# Write number 999 to cell R1C1 in WORKSHEET 2 
#########################################################################################################

CALL fgl_xls4w_wswrite(wshandle2, 1, 1, -1, 0, 0, 999, 1) RETURNING errcode
#                         |       |  |   |  |  |  |    |
#                         |       |  |   |  |  |  |    > valuetype = NUMBER
#                         |       |  |   |  |  |  +----> actual cell value (INTEGER 999)
#                         |       |  |   |  |  +-------> fvaluetype = INTEGER 
#                         |       |  |   |  +----------> fvalue = 0 (no effect since fvaluetype is not FORMULA) 
#                         |       |  |   +-------------> xfindex = -1; auto assign based on valuetype 
#                         |       |  +-----------------> column = A (1) 
#                         |       +--------------------> row = 1 
#                         +----------------------------> handle to worksheet #2 
IF errcode <> 0 THEN
   DISPLAY "write worksheet 2 failed"
   EXIT PROGRAM(1)
END IF

#########################################################################################################
# STEP 32 (MANDATORY) - Close the workbook and worksheets
#########################################################################################################

#CALL fgl_xls4w_wbclose(wbhandle, wshandle1, wshandle2, wshandle3) RETURNING errcode
CALL fgl_xls4w_wbclose(wbhandle, wshandle1, wshandle2) RETURNING errcode
IF errcode <> 0 THEN
   DISPLAY "close workbook failed"
   EXIT PROGRAM(1)
END IF

DISPLAY "File ", lsfilename CLIPPED, " created successfully."
EXIT PROGRAM(0)

END MAIN