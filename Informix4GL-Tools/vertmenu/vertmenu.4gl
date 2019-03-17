#	vertmenu.4gl - Vertical menu routines
#
#	Marco Greco (marcog@ctonline.it), Catania, Italy
#
#	Initial release: Nov 92
#	Current release: Dec 96
#
#				NOTICE
# 	Permission to use, copy, modify and redistribute this software and
#	its documentation is hereby granted without fee provided that
#
#	- all copies of the software and related documentation contain this
#	  notice and authorship information, UNMODIFIED
#
#	- no fee is charged for the physical act of redistributing this
#	  software or modified copies thereof
#
#	THE SOFTWARE IS PROVIDED "AS-IS" AND WITHOUT WARRANTY OF ANY KIND,
#	EXPRESS, IMPLIED OR OTHERWISE, INCLUDING WITHOUT LIMITATION, ANY
#	WARRANTY OF MERCHANTABILITY OR FITNESS FOR A PARTICULAR PURPOSE.
#
#	IN NO EVENT SHALL THE AUTHOR BE LIABLE FOR ANY SPECIAL, INCIDENTAL,
#	INDIRECT OR CONSEQUENTIAL DAMAGES OF ANY KIND, OR ANY DAMAGES WHATSOEVER
#	RESULTING FROM LOSS OF USE, DATA OR PROFITS, WHETHER OR NOT ADVISED
#	OF THE POSSIBILITY OF DAMAGE, AND ON ANY THEORY OF LIABILITY, ARISING
#	OUT OF OR IN CONNECTION WITH THE USE OR PERFORMANCE OF THIS SOFTWARE.
#
#	ALL RISKS CONNECTED TO THE USE OF THIS SOFTWARE OR IMPOSSIBILITY
#	THEREOF LIE SOLELY ON YOU.
#	USE OF THIS SOFTWARE CONSTITUES AGREEMENT WITH THE ABOVE TERMS
#	AND CONDITIONS.
#

define
    firstcol,
    firstrow,
    maxwidth,
    maxlines,
    help_msg	smallint,
    p_mnv	array[50] of record
		    desc_mnv	char(25),
		    quickkey	char(1),
		    ambigue	integer
		end record

#
#  vertical menu initialization
#
function mnv_start(hm, c, r)
    define hm, c, r	smallint

#
#  please put a whenever error, here
#
    let maxlines=0
    let maxwidth=0
    let firstcol=c
    let firstrow=r
    let help_msg=hm
end function
#
#  insert item in vertical menu
#
function mnv_opt(dm, qk)
    define dm	char(25),
	   qk	char(1),
	   i	smallint

    if maxlines=50
    then
	return false
    end if
    let maxlines=maxlines+1
    let p_mnv[maxlines].desc_mnv=dm
    let p_mnv[maxlines].quickkey=qk
    let p_mnv[maxlines].ambigue=false
    if length(dm)>maxwidth
    then
	let maxwidth=length(dm)
    end if
    for i=1 to maxlines-1
	if (p_mnv[i].quickkey=qk)
	then
	    let p_mnv[i].ambigue=true
	    let p_mnv[maxlines].ambigue=true
	end if
    end for
    return maxlines
end function
#
#  menu display & option selection
#
function mnv_get()
    define i, j, k, l	smallint,
	   linenum,
	   oldline,
	   firstline,
	   pglen,
	   rdwop	smallint,
	   getit	integer,
	   keyhit	char(1)

    let int_flag=false
    let linenum=1
    let firstline=0
    case maxlines
      when 0
	error "No options available, sorry!"
	return ""
      when 1
	return 1
    end case
    let maxwidth=maxwidth+2
    case
      when firstcol<3
	let firstcol=3
      when firstcol>80-maxwidth
	let firstcol=80-maxwidth
    end case
    case
      when firstrow<2
	let firstrow=2
      when firstrow>21
	let firstrow=21
    end case
    if (maxlines>23-firstrow)
    then
	let pglen=23-firstrow
    else
	let pglen=maxlines
    end if
    open window mnv_win at firstrow, firstcol with pglen rows, maxwidth columns
      attribute (border, form line first, comment line last,
		 prompt line last, message line last)
    let rdwop=1
    let getit=true
    while getit
	case
	  when rdwop!=0
	    let l=1
	    let j=firstline+pglen
	    if (j>maxlines)
	    then
		let j=maxlines
	    end if
	    for k=firstline+1 to j
		if (k!=linenum)
		then
		    display " ", p_mnv[k].desc_mnv
		       at l, 1 attribute (normal)
		else
		    display " ", p_mnv[k].desc_mnv at l, 1
		      attribute (reverse)
		end if
		let l=l+1
	    end for
	    if (rdwop<0)
	    then
		for k=l to pglen
		    display ""  at k, 1 attribute (normal)
		end for
	    end if
	  when (oldline!=linenum)
	    if (oldline>0)
	    then
		let l=oldline-firstline
		display " ", p_mnv[oldline].desc_mnv
		  at l, 1 attribute (normal)
	    end if
	    let l=linenum-firstline
	    display " ", p_mnv[linenum].desc_mnv at l, 1
	      attribute (reverse)
	end case
	let rdwop=0
	let oldline=linenum
	let l=linenum-firstline
	display "" at l, maxwidth
	let keyhit=readkey()
	let i=fgl_lastkey()
	case
	  when int_flag
	    let getit=false
	  when i=fgl_keyval("help")
	    if (help_msg is not null)
	    then
		call showhelp(help_msg)
#
#  a word of caution here:
#  4GL sets a global variable named efcode (which can't be used within
#  4GL code) instead of setting status, the result of this being that the
#  poor programmer has no way of knowing about (or trapping, for that matter)
#  a "missing message" error.
#  To make things worse, on entry menus, inputs, etc copy efcode value into
#  status so that the poor programmer gets a "no help message" error miles
#  away from where the error happened!
#  as a workaround help_ok checks & clears efcode
#
		if not help_ok()
		then
		    error "Sorry, no help available"
		end if
	    end if
	    let int_flag=false
	  when i=13
	    let getit=false
	  when i=fgl_keyval("nextpage")
	    case
	      when (linenum+pglen-1<maxlines)
		let linenum=linenum+pglen-1
		let firstline=firstline+pglen-1
		let rdwop=-1
	      when (firstline+pglen-1<maxlines)
		let linenum=maxlines
		let firstline=firstline+pglen-1
		let rdwop=-1
	      when (linenum<maxlines)
		let linenum=maxlines
	    end case
	  when i=fgl_keyval("prevpage")
	    case
	      when (firstline>=pglen-1)
		let linenum=linenum-pglen+1
		let firstline=firstline-pglen+1
		let rdwop=1
	      when (firstline>0) and (linenum>pglen-1)
		let firstline=0
		let linenum=linenum-pglen+1
		let rdwop=-1
	      when (firstline>0)
		let firstline=0
		let linenum=1
		let rdwop=-1
	      when (linenum>1)
		let linenum=1
	    end case
	  when i=fgl_keyval("F1")
	    case
	      when (linenum=1)
	      when (firstline=0)
		let linenum=1
	      otherwise
		let linenum=1
		let firstline=0
		let rdwop=-1
	    end case
	  when i=fgl_keyval("up")
	    case
	      when (linenum-firstline>1)
		let linenum=linenum-1
	      when (linenum>1)
		let rdwop=-1
		let linenum=linenum-1
		let firstline=firstline-1
	      otherwise
		case
		  when (linenum>=maxlines)
		  when (linenum-firstline<pglen) and
		       (maxlines-firstline<=pglen)
		    let linenum=maxlines
		  otherwise
		    let linenum=maxlines
		    let firstline=linenum-pglen
		    let rdwop=-1
		end case
	    end case
	  when i=fgl_keyval("down") or (i=32)
	    case
	      when (linenum>=maxlines)
		case
		  when (linenum=1)
		  when (firstline=0)
		    let linenum=1
		  otherwise
		    let linenum=1
		    let firstline=0
		    let rdwop=-1
		end case
	      when (linenum-firstline<pglen)
		let linenum=linenum+1
	      otherwise
		let rdwop=-1
		let linenum=linenum+1
		let firstline=firstline+1
	    end case
	  when i=fgl_keyval("F4")
	    case
	      when (linenum>=maxlines)
	      when (linenum-firstline<pglen) and (maxlines-firstline<=pglen)
		let linenum=maxlines
	      otherwise
		let linenum=maxlines
		let firstline=linenum-pglen
		let rdwop=-1
	    end case
	  when keyhit is null
	  otherwise
	    let keyhit=upshift(keyhit)
	    let j=maxlines
	    let i=linenum
	    while (j!=0)
		if (i=maxlines)
		then
		    let i=1
		else
		    let i=i+1
		end if
		case
		  when (p_mnv[i].quickkey is null)
		  when (p_mnv[i].quickkey!=keyhit)
		  when (p_mnv[i].ambigue)
		    let linenum=i
		    if (i<firstline) or (i>firstline+pglen)
		    then
			let firstline=linenum-1
			let rdwop=-1
		    end if
		    error "Ambigue key hit. Hit <CR> to choose option"
		    exit while
		  otherwise
		    let linenum=i
		    let getit=false
		    exit while
		end case
		let j=j-1
	    end while
	end case
    end while
    close window mnv_win
    if int_flag
    then
	error "Operation aborted"
	let int_flag=false
	return ""
    else
	return linenum
    end if
end function
