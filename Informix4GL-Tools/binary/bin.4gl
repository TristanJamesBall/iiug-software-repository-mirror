#-----------------------------------------------------------------------------
#
# Complete binary arithmetic in 4GL  ( Dietmar.Bos@Gmx.Net September '02)
#
# due to the nature of the implementation it can't be very fast, but
# is more than sufficient for everyday purposes.
#
# the set contains all common binary arithmetic like AND,OR,XOR
# together with the rotating, shifting, bitset and bitclear functions.
#
# as an example, what to do with it, I've put the function XORString()
# in it, which allows pretty good password encryption/decryption.
#
# The following table gives a brief overview of the usable functions in
# this module.
#
#-----------------------------------------------------------------------------
#Function Word2Binary(iSource)          -> converts integer or smallint
#                                       -> of range WORD
#                                       -> into a binary string
#                                       -> e.g.: Word2Binary(17) ->
#                                       -> "0000000000010001"
#Function Byte2Binary(iSource)          -> converts smallint of range BYTE into binary string
#Function Long2Binary(iSource)          -> converts float of range LONG into binary string
#Function Binary2Byte(cSource)          -> converts a binarystring into a Smallint of Range BYTE
#Function Binary2Word(cSource)          -> converts a binarystring into a Smallint of Range WORD
#Function Binary2Long(cSource)          -> converts a binarystring into a float of Range LONG
#Function BitClearLong(iSource, iBitPos)-> clears a bit in a Long
#Function BitClearWord(iSource, iBitPos)-> clears a bit in a word
#                                       -> e.g.: BitClearWord(17,1) -> 16
#Function BitClearByte(iSource, iBitPos)-> clears a bit in a byte
#Function BitSetLong(iSource, iBitPos)  -> sets a bit in a Long
#Function BitSetWord(iSource, iBitPos)  -> sets a bit in a word
#Function BitSetByte(iSource, iBitPos)  -> sets a bit in a byte value
#Function BitOrLong(iSource1, iSource2) -> binary ORs 2 longs
#Function BitOrWord(iSource1, iSource2) -> binary ORs 2 words
#Function BitOrByte(iSource1, iSource2) -> binary ORs 2 bytes
#Function BitAndLong(iSource1, iSource2)-> binary ANDs 2 longs
#Function BitAndWord(iSource1, iSource2)-> binary ANDs 2 words
#Function BitAndByte(iSource1, iSource2)-> binary ANDs 2 bytes
#Function BitXorLong(iSource1, iSource2)-> binary XORs 2 longs
#Function BitXorWord(iSource1, iSource2)-> binary XORs 2 words
#Function BitXorByte(iSource1, iSource2)-> binary XORs 2 bytes
#
#Function XORString(cText, cCrypt)      -> Encode/Decode cText with key cCrypt
#
#Function BitNotLong(dVal)              -> toggles every bit in long
#Function BitNotWord(lVal)              -> toggles every bit in word
#Function BitNotByte(iVal)              -> toggles every bit in byte
#Function Hex2Dec(cHex  )               -> Hexstring to long value
#Function Dec2Hex(lDec )                -> long value to Hex string
#function RotateLeftLong(iLong,iBits)   -> bitwise rotate left of a Long
#function RotateRightLong(iLong,iBits)  -> bitwise rotate right of a Long
#function ShiftLeftLong(iLong,iBits)    -> bitwise shift left of a Long
#function ShiftRightLong(iLong,iBits)   -> bitwise shift right of a Long
#function RotateLeft(iWord,iBits)       -> bitwise rotate left of a word
#function RotateRight(iWord,iBits)      -> bitwise rotate right of a word
#function ShiftLeft(iWord,iBits)        -> bitwise shift left of a word
#function ShiftRight(iWord,iBits)       -> bitwise shift right of a word
#-----------------------------------------------------------------------------


globals
    #asciitable globals
    define bAsciiTableInit smallint
    define cAsciiTable char(256)
end globals




MAIN         #TEST ROUTINE
#
define cTmp char(32)
define fTmp float
define lTmp integer

    # some examples to get the idea

    let cTmp= long2binary(4294967295.0)
    error cTmp clipped
    sleep 1
    let fTmp=binary2long(cTmp)
    error fTmp clipped
    sleep 1
    let cTmp= long2binary(2863311530.0)
    error cTmp clipped
    sleep 1
    let fTmp=binary2long(cTmp)
    error fTmp clipped
    sleep 1
    let lTmp=BitOrWord(123,456)
    error lTmp clipped
    sleep 1
    let lTmp=BitAndWord(123,456)
    error lTmp clipped
    sleep 1
    let lTmp=BitXOrWord(123,456)
    error lTmp clipped
    sleep 1
    let lTmp=BitNotWord(123)
    error lTmp clipped
    sleep 1


    #crypt and decrypt a string by using XOR
    let cTmp=XORString("This is going to be crypted","")
    error cTmp clipped
    sleep 1
    let cTmp=XORString(cTmp,"")
    error cTmp clipped
    sleep 1

    #convert number to hex and vice versa
    let cTmp=Dec2Hex(123456)
    error cTmp clipped
    sleep 1
    let lTmp=Hex2Dec(cTmp)
    error lTmp clipped
    sleep 1

end main






#-----------------------------------------------------------------------------
function RotateLeftLong(iLong,iBits)
define iLong float
define iBits smallint
define cSrc,cTmp char(32)

    let cTmp=Long2Binary(iLong)
    let cSrc=cTmp[iBits+1,32] clipped,cTmp[1,iBits+1]
    let iLong=Binary2Long(cSrc)

    return iLong

end function

#-----------------------------------------------------------------------------
function RotateRightLong(iLong,iBits)
define iLong float
define iBits smallint
define cSrc,cTmp char(32)

    let cTmp=Long2Binary(iLong)
    let cSrc=cTmp[32-iBits+1,32] clipped,cTmp[1,32-ibits+1]
    let iLong=Binary2Long(cSrc)

    return iLong

end function

#-----------------------------------------------------------------------------
function ShiftLeftLong(iLong,iBits)
define iLong float
define iBits smallint
define cSrc,cTmp,cDummy char(32)

    let cDummy="00000000000000000000000000000000"
    let cTmp=Long2Binary(iLong)
    let cSrc=cTmp[iBits+1,32] clipped,cDummy[1,iBits+1]
    let iLong=Binary2Long(cSrc)

    return iLong

end function

#-----------------------------------------------------------------------------
function ShiftRightLong(iLong,iBits)
define iLong float
define iBits smallint
define cSrc,cTmp,cDummy char(32)

    let cDummy="00000000000000000000000000000000"
    let cTmp=Long2Binary(iLong)
    let cSrc=cDummy[32-iBits+1,32] clipped,cTmp[1,32-ibits+1]
    let iLong=Binary2Long(cSrc)

    return iLong

end function

#-----------------------------------------------------------------------------
function RotateLeft(iWord,iBits)
define iWord integer
define iBits smallint
define cSrc,cTmp char(16)

    let cTmp=Word2Binary(iWord)
    let cSrc=cTmp[iBits+1,16] clipped,cTmp[1,iBits+1]
    let iWord=Binary2Word(cSrc)

    return iWord

end function

#-----------------------------------------------------------------------------
function RotateRight(iWord,iBits)
define iWord integer
define iBits smallint
define cSrc,cTmp char(16)

    let cTmp=Word2Binary(iWord)
    let cSrc=cTmp[16-iBits+1,16] clipped,cTmp[1,16-ibits+1]
    let iWord=Binary2Word(cSrc)

    return iWord

end function

#-----------------------------------------------------------------------------
function ShiftLeft(iWord,iBits)
define iWord integer
define iBits smallint
define cSrc,cTmp,cDummy char(16)

    let cDummy="0000000000000000"
    let cTmp=Word2Binary(iWord)
    let cSrc=cTmp[iBits+1,16] clipped,cDummy[1,iBits+1]
    let iWord=Binary2Word(cSrc)

    return iWord

end function

#-----------------------------------------------------------------------------
function ShiftRight(iWord,iBits)
define iWord integer
define iBits smallint
define cSrc,cTmp,cDummy char(16)

    let cDummy="0000000000000000"
    let cTmp=Word2Binary(iWord)
    let cSrc=cDummy[16-iBits+1,16] clipped,cTmp[1,16-ibits+1]
    let iWord=Binary2Word(cSrc)

    return iWord

end function


#-----------------------------------------------------------------------------
Function Long2Binary(iSource)
define iSource float
define cBinary char(32)

    let cBinary="00000000000000000000000000000000"

    if iSource-2147483648.0>=0 then
        let iSource=iSource-2147483648.0
        let cBinary[1,1]="1"
    end if
    if iSource-1073741824.0>=0 then
        let iSource=iSource-1073741824.0
        let cBinary[2,2]="1"
    end if
    if iSource-536870912.0>=0 then
        let iSource=iSource-536870912.0
        let cBinary[3,3]="1"
    end if
    if iSource-268435456.0>=0 then
        let iSource=iSource-268435456.0
        let cBinary[4,4]="1"
    end if
    if iSource-134217728.0>=0 then
        let iSource=iSource-134217728.0
        let cBinary[5,5]="1"
    end if
    if iSource-67108864.0>=0 then
        let iSource=iSource-67108864.0
        let cBinary[6,6]="1"
    end if
    if iSource-33554432.0>=0 then
        let iSource=iSource-33554432.0
        let cBinary[7,7]="1"
    end if
    if iSource-16777216.0>=0 then
        let iSource=iSource-16777216.0
        let cBinary[8,8]="1"
    end if
    if iSource-8388608.0>=0 then
        let iSource=iSource-8388608.0
        let cBinary[9,9]="1"
    end if
    if iSource-4194304.0>=0 then
        let iSource=iSource-4194304.0
        let cBinary[10,10]="1"
    end if
    if iSource-2097152.0>=0 then
        let iSource=iSource-2097152.0
        let cBinary[11,11]="1"
    end if
    if iSource-1048576.0>=0 then
        let iSource=iSource-1048576.0
        let cBinary[12,12]="1"
    end if
    if iSource-524288.0>=0 then
        let iSource=iSource-524288.0
        let cBinary[13,13]="1"
    end if
    if iSource-262144.0>=0 then
        let iSource=iSource-262144.0
        let cBinary[14,14]="1"
    end if
    if iSource-131072.0>=0 then
        let iSource=iSource-131072.0
        let cBinary[15,15]="1"
    end if
    if iSource-65536.0>=0 then
        let iSource=iSource-65536.0
        let cBinary[16,16]="1"
    end if
    if iSource-32768.0>=0 then
        let iSource=iSource-32768.0
        let cBinary[17,17]="1"
    end if
    if iSource-16384>=0 then
        let iSource=iSource-16384
        let cBinary[18,18]="1"
    end if
    if iSource-8192>=0 then
        let iSource=iSource-8192
        let cBinary[19,19]="1"
    end if
    if iSource-4096>=0 then
        let iSource=iSource-4096
        let cBinary[20,20]="1"
    end if
    if iSource-2048>=0 then
        let iSource=iSource-2048
        let cBinary[21,21]="1"
    end if
    if iSource-1024>=0 then
        let iSource=iSource-1024
        let cBinary[22,22]="1"
    end if
    if iSource-512>=0 then
        let iSource=iSource-512
        let cBinary[23,23]="1"
    end if
    if iSource-256>=0 then
        let iSource=iSource-256
        let cBinary[24,24]="1"
    end if
    if iSource-128>=0 then
        let iSource=iSource-128
        let cBinary[25,25]="1"
    end if
    if iSource-64>=0 then
        let iSource=iSource-64
        let cBinary[26,26]="1"
    end if
    if iSource-32>=0 then
        let iSource=iSource-32
        let cBinary[27,27]="1"
    end if
    if iSource-16>=0 then
        let iSource=iSource-16
        let cBinary[28,28]="1"
    end if
    if iSource-8>=0 then
        let iSource=iSource-8
        let cBinary[29,29]="1"
    end if
    if iSource-4>=0 then
        let iSource=iSource-4
        let cBinary[30,30]="1"
    end if
    if iSource-2>=0 then
        let iSource=iSource-2
        let cBinary[31,31]="1"
    end if
    if iSource-1>=0 then
        let cBinary[32,32]="1"
    end if

    return cBinary

End Function


#-----------------------------------------------------------------------------
Function Word2Binary(iSource)
define iSource integer
define cBinary char(16)

    let cBinary="0000000000000000"

    if iSource-32768>=0 then
        let iSource=iSource-32768
        let cBinary[1,1]="1"
    end if
    if iSource-16384>=0 then
        let iSource=iSource-16384
        let cBinary[2,2]="1"
    end if
    if iSource-8192>=0 then
        let iSource=iSource-8192
        let cBinary[3,3]="1"
    end if
    if iSource-4096>=0 then
        let iSource=iSource-4096
        let cBinary[4,4]="1"
    end if
    if iSource-2048>=0 then
        let iSource=iSource-2048
        let cBinary[5,5]="1"
    end if
    if iSource-1024>=0 then
        let iSource=iSource-1024
        let cBinary[6,6]="1"
    end if
    if iSource-512>=0 then
        let iSource=iSource-512
        let cBinary[7,7]="1"
    end if
    if iSource-256>=0 then
        let iSource=iSource-256
        let cBinary[8,8]="1"
    end if
    if iSource-128>=0 then
        let iSource=iSource-128
        let cBinary[9,9]="1"
    end if
    if iSource-64>=0 then
        let iSource=iSource-64
        let cBinary[10,10]="1"
    end if
    if iSource-32>=0 then
        let iSource=iSource-32
        let cBinary[11,11]="1"
    end if
    if iSource-16>=0 then
        let iSource=iSource-16
        let cBinary[12,12]="1"
    end if
    if iSource-8>=0 then
        let iSource=iSource-8
        let cBinary[13,13]="1"
    end if
    if iSource-4>=0 then
        let iSource=iSource-4
        let cBinary[14,14]="1"
    end if
    if iSource-2>=0 then
        let iSource=iSource-2
        let cBinary[15,15]="1"
    end if
    if iSource-1>=0 then
        let cBinary[16,16]="1"
    end if

    return cBinary

End Function

#-----------------------------------------------------------------------------
Function Byte2Binary(iSource)
define iSource integer
define cBinary char(8)

    let cBinary="00000000"
    if iSource>255 then return "" end if

    if iSource-128>=0 then
        let iSource=iSource-128
        let cBinary[1,1]="1"
    end if
    if iSource-64>=0 then
        let iSource=iSource-64
        let cBinary[2,2]="1"
    end if
    if iSource-32>=0 then
        let iSource=iSource-32
        let cBinary[3,3]="1"
    end if
    if iSource-16>=0 then
        let iSource=iSource-16
        let cBinary[4,4]="1"
    end if
    if iSource-8>=0 then
        let iSource=iSource-8
        let cBinary[5,5]="1"
    end if
    if iSource-4>=0 then
        let iSource=iSource-4
        let cBinary[6,6]="1"
    end if
    if iSource-2>=0 then
        let iSource=iSource-2
        let cBinary[7,7]="1"
    end if
    if iSource-1>=0 then
        let cBinary[8,8]="1"
    end if

    return cBinary

End Function

#-----------------------------------------------------------------------------
Function Binary2Byte(cSource)
define cSource char(8)
define iBinary integer

    let cSource=cSource[1,8]
    let iBinary=0

    if cSource[1,1]="1" then let iBinary=iBinary+128 end if
    if cSource[2,2]="1" then let iBinary=iBinary+64 end if
    if cSource[3,3]="1" then let iBinary=iBinary+32 end if
    if cSource[4,4]="1" then let iBinary=iBinary+16 end if
    if cSource[5,5]="1" then let iBinary=iBinary+8 end if
    if cSource[6,6]="1" then let iBinary=iBinary+4 end if
    if cSource[7,7]="1" then let iBinary=iBinary+2 end if
    if cSource[8,8]="1" then let iBinary=iBinary+1 end if

    return iBinary

End Function

#-----------------------------------------------------------------------------
Function Binary2Word(cSource)
define cSource char(16)
define iBinary integer

    let cSource=cSource[1,16]
    let iBinary=0

    #if cSource[1,1]="1" then let iBinary=iBinary+65536 end if
    if cSource[1,1]="1" then let iBinary=iBinary+32768 end if
    if cSource[2,2]="1" then let iBinary=iBinary+16384 end if
    if cSource[3,3]="1" then let iBinary=iBinary+8192 end if
    if cSource[4,4]="1" then let iBinary=iBinary+4096 end if
    if cSource[5,5]="1" then let iBinary=iBinary+2048 end if
    if cSource[6,6]="1" then let iBinary=iBinary+1024 end if
    if cSource[7,7]="1" then let iBinary=iBinary+512 end if
    if cSource[8,8]="1" then let iBinary=iBinary+256 end if
    if cSource[9,9]="1" then let iBinary=iBinary+128 end if
    if cSource[10,10]="1" then let iBinary=iBinary+64 end if
    if cSource[11,11]="1" then let iBinary=iBinary+32 end if
    if cSource[12,12]="1" then let iBinary=iBinary+16 end if
    if cSource[13,13]="1" then let iBinary=iBinary+8 end if
    if cSource[14,14]="1" then let iBinary=iBinary+4 end if
    if cSource[15,15]="1" then let iBinary=iBinary+2 end if
    if cSource[16,16]="1" then let iBinary=iBinary+1 end if

    return iBinary

End Function

#-----------------------------------------------------------------------------
Function Binary2Long(cSource)
define cSource char(32)
define iBinary float

    let cSource=cSource[1,32]
    let iBinary=0

    if cSource[1,1]="1" then let iBinary=iBinary+2147483648.0 end if
    if cSource[2,2]="1" then let iBinary=iBinary+1073741824.0 end if
    if cSource[3,3]="1" then let iBinary=iBinary+536870912.0 end if
    if cSource[4,4]="1" then let iBinary=iBinary+268435456.0 end if
    if cSource[5,5]="1" then let iBinary=iBinary+134217728.0 end if
    if cSource[6,6]="1" then let iBinary=iBinary+67108864.0 end if
    if cSource[7,7]="1" then let iBinary=iBinary+33554432.0 end if
    if cSource[8,8]="1" then let iBinary=iBinary+16777216.0 end if
    if cSource[9,9]="1" then let iBinary=iBinary+8388608.0 end if
    if cSource[10,10]="1" then let iBinary=iBinary+4194304.0 end if
    if cSource[11,11]="1" then let iBinary=iBinary+2097152.0 end if
    if cSource[12,12]="1" then let iBinary=iBinary+1048576.0 end if
    if cSource[13,13]="1" then let iBinary=iBinary+524288.0 end if
    if cSource[14,14]="1" then let iBinary=iBinary+262144.0 end if
    if cSource[15,15]="1" then let iBinary=iBinary+131072.0 end if
    if cSource[16,16]="1" then let iBinary=iBinary+65536.0 end if
    if cSource[17,17]="1" then let iBinary=iBinary+32768.0 end if
    if cSource[18,18]="1" then let iBinary=iBinary+16384 end if
    if cSource[19,19]="1" then let iBinary=iBinary+8192 end if
    if cSource[20,20]="1" then let iBinary=iBinary+4096 end if
    if cSource[21,21]="1" then let iBinary=iBinary+2048 end if
    if cSource[22,22]="1" then let iBinary=iBinary+1024 end if
    if cSource[23,23]="1" then let iBinary=iBinary+512 end if
    if cSource[24,24]="1" then let iBinary=iBinary+256 end if
    if cSource[25,25]="1" then let iBinary=iBinary+128 end if
    if cSource[26,26]="1" then let iBinary=iBinary+64 end if
    if cSource[27,27]="1" then let iBinary=iBinary+32 end if
    if cSource[28,28]="1" then let iBinary=iBinary+16 end if
    if cSource[29,29]="1" then let iBinary=iBinary+8 end if
    if cSource[30,30]="1" then let iBinary=iBinary+4 end if
    if cSource[31,31]="1" then let iBinary=iBinary+2 end if
    if cSource[32,32]="1" then let iBinary=iBinary+1 end if
    return iBinary

End Function

#-----------------------------------------------------------------------------
Function BitClearLong(iSource, iBitPos)
define iSource float
define iBitPos smallint
define cBits char(32)

    let cBits=Long2Binary(iSource)
    let cBits[33-iBitPos]="0"
    let iSource=Binary2Long(cBits)
    return iSource

end function

#-----------------------------------------------------------------------------
Function BitClearWord(iSource, iBitPos)
define iSource integer
define iBitPos smallint
define cBits char(16)

    let cBits=Word2Binary(iSource)
    let cBits[17-iBitPos]="0"
    let iSource=Binary2Word(cBits)
    return iSource

end function

#-----------------------------------------------------------------------------
Function BitClearByte(iSource, iBitPos)
define iSource integer
define iBitPos smallint
define cBits char(8)

    let cBits=Byte2Binary(iSource)
    let cBits[9-iBitPos]="0"
    let iSource=Binary2Byte(cBits)
    return iSource

end function

#-----------------------------------------------------------------------------
Function BitSetLong(iSource, iBitPos)
define iSource float
define iBitPos smallint
define cBits char(16)

    let cBits=Long2Binary(iSource)
    let cBits[33-iBitPos]="1"
    let iSource=Binary2Long(cBits)
    return iSource

end function

#-----------------------------------------------------------------------------
Function BitSetWord(iSource, iBitPos)
define iSource integer
define iBitPos smallint
define cBits char(16)

    let cBits=Word2Binary(iSource)
    let cBits[17-iBitPos]="1"
    let iSource=Binary2Word(cBits)
    return iSource

end function

#-----------------------------------------------------------------------------
Function BitSetByte(iSource, iBitPos)
define iSource integer
define iBitPos smallint
define cBits char(8)

    let cBits=Byte2Binary(iSource)
    let cBits[9-iBitPos]="1"
    let iSource=Binary2Byte(cBits)
    return iSource

end function


#-----------------------------------------------------------------------------
Function BitOrLong(iSource1, iSource2)
define iSource1,iSource2,iResult float
define cBits1,cBits2,cBitsRes char(32)
define i smallint

    let cBitsRes="00000000000000000000000000000000"
    let cBits1=Long2Binary(iSource1)
    let cBits2=Long2Binary(iSource2)

    for i=1 to 32

        if cBits1[i,i]="1" or cBits2[i,i]="1" then

            let cBitsRes[i,i]="1"

        end if

    end for

    let iResult=Binary2Long(cBitsRes)
    return iResult

end function

#-----------------------------------------------------------------------------
Function BitOrWord(iSource1, iSource2)
define iSource1,iSource2,iResult integer
define cBits1,cBits2,cBitsRes char(16)
define i smallint

    let cBitsRes="0000000000000000"
    let cBits1=Word2Binary(iSource1)
    let cBits2=Word2Binary(iSource2)

    for i=1 to 16

        if cBits1[i,i]="1" or cBits2[i,i]="1" then

            let cBitsRes[i,i]="1"

        end if

    end for

    let iResult=Binary2Word(cBitsRes)
    return iResult

end function

#-----------------------------------------------------------------------------
Function BitOrByte(iSource1, iSource2)
define iSource1,iSource2,iResult integer
define cBits1,cBits2,cBitsRes char(8)
define i smallint

    let cBitsRes="00000000"
    let cBits1=Byte2Binary(iSource1)
    let cBits2=Byte2Binary(iSource2)

    for i=1 to 8

        if cBits1[i,i]="1" or cBits2[i,i]="1" then

            let cBitsRes[i,i]="1"

        end if

    end for

    let iResult=Binary2Byte(cBitsRes)
    return iResult

end function

#-----------------------------------------------------------------------------
Function BitAndLong(iSource1, iSource2)
define iSource1,iSource2,iResult float
define cBits1,cBits2,cBitsRes char(32)
define i smallint

    let cBitsRes="00000000000000000000000000000000"
    let cBits1=Long2Binary(iSource1)
    let cBits2=Long2Binary(iSource2)

    for i=1 to 32

        if cBits1[i,i]="1" AND cBits2[i,i]="1" then

            let cBitsRes[i,i]="1"

        end if

    end for

    let iResult=Binary2Long(cBitsRes)
    return iResult

end function

#-----------------------------------------------------------------------------
Function BitAndWord(iSource1, iSource2)
define iSource1,iSource2,iResult integer
define cBits1,cBits2,cBitsRes char(16)
define i smallint

    let cBitsRes="0000000000000000"
    let cBits1=Word2Binary(iSource1)
    let cBits2=Word2Binary(iSource2)

    for i=1 to 16

        if cBits1[i,i]="1" AND cBits2[i,i]="1" then

            let cBitsRes[i,i]="1"

        end if

    end for

    let iResult=Binary2Word(cBitsRes)
    return iResult

end function

#-----------------------------------------------------------------------------
Function BitAndByte(iSource1, iSource2)
define iSource1,iSource2,iResult integer
define cBits1,cBits2,cBitsRes char(8)
define i smallint

    let cBitsRes="00000000"
    let cBits1=Byte2Binary(iSource1)
    let cBits2=Byte2Binary(iSource2)

    for i=1 to 8

        if cBits1[i,i]="1" AND cBits2[i,i]="1" then

            let cBitsRes[i,i]="1"

        end if

    end for

    let iResult=Binary2Byte(cBitsRes)
    return iResult

end function

#-----------------------------------------------------------------------------
Function BitXorWord(iSource1, iSource2)
define iSource1,iSource2,iResult integer
define cBits1,cBits2,cBitsRes char(16)
define i smallint

    let cBitsRes="0000000000000000"
    let cBits1=Word2Binary(iSource1)
    let cBits2=Word2Binary(iSource2)

    for i=1 to 16

        if cBits1[i,i]="1" or cBits2[i,i]="1" then

            let cBitsRes[i,i]="1"

        end if

        if (cBits1[i,i]="1" and cBits2[i,i]="1") or (cBits1[i,i]="0" and cBits2[i,i]="0") then

            let cBitsRes[i,i]="0"

        end if

    end for

    let iResult=Binary2Word(cBitsRes)
    return iResult

end function

#-----------------------------------------------------------------------------
Function BitXorLong(iSource1, iSource2)
define iSource1,iSource2,iResult float
define cBits1,cBits2,cBitsRes char(32)
define i smallint

    let cBitsRes="00000000000000000000000000000000"
    let cBits1=Long2Binary(iSource1)
    let cBits2=Long2Binary(iSource2)

    for i=1 to 32

        if cBits1[i,i]="1" or cBits2[i,i]="1" then

            let cBitsRes[i,i]="1"

        end if

        if (cBits1[i,i]="1" and cBits2[i,i]="1") or (cBits1[i,i]="0" and cBits2[i,i]="0") then

            let cBitsRes[i,i]="0"

        end if

    end for

    let iResult=Binary2Long(cBitsRes)
    return iResult

end function


#-----------------------------------------------------------------------------
Function BitXorByte(iSource1, iSource2)
define iSource1,iSource2,iResult integer
define cBits1,cBits2,cBitsRes char(8)
define i smallint

    let cBitsRes="00000000"
    let cBits1=Byte2Binary(iSource1)
    let cBits2=Byte2Binary(iSource2)

    for i=1 to 8

        if cBits1[i,i]="1" or cBits2[i,i]="1" then

            let cBitsRes[i,i]="1"

        end if

        if (cBits1[i,i]="1" and cBits2[i,i]="1") or (cBits1[i,i]="0" and cBits2[i,i]="0") then

            let cBitsRes[i,i]="0"

        end if

    end for

    let iResult=Binary2Byte(cBitsRes)
    return iResult

end function

#-----------------------------------------------------------------------------
# Encrypt/Decrypt a string
#
# The major advantage of XORString is, that two identical calls of this function,
# where the result of the first call is passed as an argument to the second call,
# gives the original input as the result.
#
# The disadvantage is, if your encryption key has the same characters at the same
# position than the string to encrypt, we receive some 0 characters (n xor n -> 0)
# 0 charaters are hard to handle in 4GL, so take care that, if you must, your
# own encryption key consists of characters, that do not appear in the string to encrypt.
# basically you're save to not pass an encryption key anyway. The code takes
# care of it on its own then and ensures no 0-clashes if the string to encrypt is
# plain ascii.
#
# e.G.
# let cc=XORSTRING("dietmar.bos@gmx.net","§$%&()=?") -> ""&$/(&§!"§§$$%/&%/("
# let cc=XORSTRING(cc,"§$%&()=?")                    -> "dietmar.bos@gmx.net"
#-----------------------------------------------------------------------------
Function XORString(cText, cCrypt)
define cText char(1024)
define cTmp char(1024)
define cCrypt char(1024)
define cResult char(1024)
define i,iLen smallint

    let cResult=""
    let cTmp=""
    if length(cCrypt)<=0 then let cCrypt="~#'´`)(&%%$§²³[]!?}{" end if

    while length(cCrypt clipped)<1024

        let cCrypt=cCrypt clipped,cCrypt

    end while

    let iLen=length(cText clipped)

    for i=1 to iLen

        let cResult[i,i]=chr( BitXorByte(asc(cText[i,i]),asc(cCrypt[i,i])) )

    end for

    return cResult[1,iLen]

end function


#---------------------------------------------------------------------
#
# Num2BCD converts the long lNum to an EBCDIC string
# this might be useful for data transformation in migration projects on
# older IBM midrange like system /36
#
#---------------------------------------------------------------------
Function Num2BCD(lNum  )
define lNum integer
define i,iLen smallint
define cNum,cBCDStr char(64)

    let cBCDStr=""
    let cNum= LeftTrim(lNum)

    If Length(cNum clipped) mod 2 <> 0 then
        let cNum="0",cNum
    End If

    let iLen=Length(cNum clipped)

    For i=0 To (iLen / 2) - 1

        let cBCDStr=cBCDStr clipped,Chr(substr(cNum, (i * 2) + 1, 2)) clipped

    end for

    return cBCDStr clipped

end function

#---------------------------------------------------------------------
#
# BCD2Num converts the EBCDIC string cBCDStr to a numeric value
# this might be useful for data transformation in migration projects on
# older IBM midrange like system /36
#
#---------------------------------------------------------------------
Function BCD2Num(cBCDStr)
define i,iLen smallint
define cNum,cBCDStr,cCopy char(64)
define iNum integer

    let cNum=""
    let cCopy=cBCDStr
    let iLen=Length(cCopy clipped)

    For i=1 To iLen

        let cNum=cNum clipped, LeftTrim(Asc(substr(cCopy, i, 1))) clipped

    end for

    let iNum=cNum

    return iNum

end function

#---------------------------------------------------------------------
#convert hexstring to decimal long
#---------------------------------------------------------------------
Function Hex2Dec(cHex  )
define cHex,strChar char(32)
define lngValue float
define intCharValue,i,iLen smallint

    let cHex=upshift(cHex)
    let lngValue=0

    If Length(cHex) > 8 then

        let cHex= SubStr(cHex, 1, 8)

    End If

    let iLen=Length(cHex)

    For i=0 To iLen - 1

        let strChar=substr(cHex, Length(cHex) - i, 1)
        let intCharValue=0

        Case strChar
            when "0"
                let intCharValue=strChar
            when "1"
                let intCharValue=strChar
            when "2"
                let intCharValue=strChar
            when "3"
                let intCharValue=strChar
            when "4"
                let intCharValue=strChar
            when "5"
                let intCharValue=strChar
            when "6"
                let intCharValue=strChar
            when "7"
                let intCharValue=strChar
            when "8"
                let intCharValue=strChar
            when "9"
                let intCharValue=strChar
            when "A"
                let intCharValue=10
            when "B"
                let intCharValue=11
            when "C"
                let intCharValue=12
            when "D"
                let intCharValue=13
            when "E"
                let intCharValue=14
            when "F"
                let intCharValue=15
        End case

        let lngValue=lngValue + (intCharValue * (16 ** i))

    end for

    return lngValue

end function

#---------------------------------------------------------------------
#convert decimal long to heystring
#---------------------------------------------------------------------
Function Dec2Hex(lDec )
define lDec float
define cTable char(16)
define lMod,lOld smallint
define sHex char(64)

    let cTable="0123456789ABCDEF"
    let sHex=""

    While lDec > 0

        let lMod=lDec mod 16

        If lDec - lMod <= 0 then

            let sHex=sHex clipped, cTable[lMod+1,lMod+1]
            let lDec=0

        Else

            let lDec=lDec - lMod
            let lOld=lDec
            let lDec=lDec / 16
            let sHex=sHex clipped,cTable[lMod+1,lMod+1]

        End If

    end while

    If Length(sHex) mod 2 <> 0 then

        let sHex=sHex clipped,"0"

    End If

    return StrReverse(sHex clipped)

end function

#---------------------------------------------------------------------
#reverse a string from back to front
#---------------------------------------------------------------------
function StrReverse(cText)
define cText char(1024)
define cCopy char(1024)
define i,iLen smallint

    let iLen=length(cText clipped)

    let cCopy=cText

    for i=1 to iLen

        let cText[i,i]=cCopy[(iLen-i)+1,(iLen-i)+1]

    end for

    return cText clipped

end function


#-----------------------------------------------
# complementary functions
# bits are toggled thru the whole value
# for instance:
# a bitvalue of 01010111 will result in:
#               10101000
#-----------------------------------------------
Function BitNotLong(dVal)
define dVal float
    return 4294967295.0 - dVal # 4294967295=0x00ffffff
End Function

#-----------------------------------------------
Function BitNotWord(lVal)
define lVal integer
    return 65535 - lVal # 65535=0xffff
End Function

#-----------------------------------------------
Function BitNotByte(iVal)
define iVal smallint
    return 255 - iVal # 255=0xff  or 0b11111111
End Function


#-----------------------------------------------
# returns the ascii value of a character
# ASC("@")  -> 64
#-----------------------------------------------
function Asc(cString)
define cString char(1)
define i,iRet smallint

    # init table if not done already
    if not bAsciiTableInit then

        let bAsciiTableInit=1

        for i=1 to 256

            let cAsciiTable[i,i]= ASCII i

        end for

    end if

    for i=1 to 256

        if cString[1,1]= cAsciiTable[i] then

            return i
            exit for

        end if

    end for

    # still nothing found, return 0 as an error
    return 0

end function

#-----------------------------------------------
# returns the character of an ascii value (1-255)
# CHR(64)  -> "@"
#-----------------------------------------------
function Chr(iChar)
define iChar smallint
define cRes char(1)
define i,iRet smallint

    # init table if not done already
    if not bAsciiTableInit then

        let bAsciiTableInit=1

        for i=1 to 256

            let cAsciiTable[i,i]= ASCII i

        end for

    end if

    if iChar>0 and iChar<257 then

        return cAsciiTable[iChar]

    else

        return 0

    end if

end function

#-----------------------------------------------------------------------------
FUNCTION LeftTrim(TrmChar)
DEFINE trmchar      CHAR(80)
define i,charpos,lt INTEGER

    IF trmchar IS NULL THEN

        let trmchar = " "

    END IF

    let lt = LENGTH(trmchar)

    IF trmchar <> " " THEN

        FOR i = 1 TO lt


            IF trmchar[i] <> " " THEN
                EXIT FOR

            ELSE

                let charpos = i

            END IF

        END FOR

    END IF

    IF lt > 0 THEN

        let trmchar = trmchar[charpos+1,lt]

    ELSE

        let trmchar = " "

    END IF

    RETURN trmchar CLIPPED

END FUNCTION

#-----------------------------------------------
# returns a substring of cString from iStart with
# length=iLen
# not really necessary in 4GL, just there for completeness
#-----------------------------------------------
function SubStr(cString,iStart,iLen)
define cString char(1024)
define iStart,iLen smallint

    return cString[iStart,(iStart+iLen)-1]

end function

