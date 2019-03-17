define i integer,
       val array[20] of char(20),
       str char(100),

let i=1
while (str is not null) and (i<21)
    call get_token(str) returning val[i], str
    let i=i+1
end while

