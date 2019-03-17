-- Soundex SPL code
-- Designed to return a 5 position soundex code
x--   after being passed a 40 position input string.  
--   If a 'empty' string is passed, the routine
--   returns '*****'.
--   Duplicate (repeating) letters are eliminated.

create procedure soundex(input_str char(40)) returning varchar(10);
define return_str varchar(10);
define old_char char(1);
define new_char char(1);
define code char(1);
define i, out_count, len smallint;

let old_char = " ";
let len = length(input_str);

if len == 0 then  -- make sure they actually passed us something
  return "*****";
end if

while input_str[1,1] == " "  -- shift left to first non-blank character
  let input_str = input_str[2,40];
  let len = len - 1;
end while

let input_str = upper(input_str);  -- convert to upper case
 
 
let old_char = input_str[1,1];  -- load first character
let return_str = old_char;
 
let out_count = 1;  -- keep track of output characters
 
for i = 1 to len
  let input_str = input_str[2,40];
  let new_char = input_str[1,1];  
  
  if new_char == " " or new_char == old_char then  -- bypass spaces and duplicate letters
	continue for;
  end if
 
  let old_char = new_char;

  if new_char matches "[AEIOUY]" then  -- we skip vowels		
    continue for;
  elif new_char matches "[HW]" then 		-- we also skip "WH"		
    continue for;
  elif new_char matches "[BFPV]" then
    let code = 1;
  elif new_char matches "[CGJKQSXZ]" then
    let code = 2;
  elif new_char matches "[DT]" then
    let code = 3;
  elif new_char matches "[L]" then
    let code = 4;
  elif new_char matches "[MN]" then
    let code = 5;
  elif new_char matches "[R]" then
    let code = 6; 
  else
    continue for;  -- non-letters are ignored
  end if
  
  let return_str = return_str || code;  -- this combines the output string

  let out_count = out_count + 1;
  
  if out_count == 5 then  -- no need to go further
    exit for;
  end if

end for

if out_count < 5 then  -- we may be short 
	let return_str = return_str || "0000";  -- pad with "0's"
end if

return return_str[1,5];  -- send back five positions
end procedure;
