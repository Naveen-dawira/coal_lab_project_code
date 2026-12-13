INCLUDE Irvine32.inc

.data
matA SDWORD 9 DUP(0)
matB SDWORD 9 DUP(0)
matC SDWORD 9 DUP(0)
scalarK SDWORD 0

msgTitle BYTE " 3x3 Matrix Arithmetic Toolkit ",0
msgOpt1 BYTE "1. Addition              (C = A + B)",0
msgOpt2 BYTE "2. Subtraction           (C = A - B)",0
msgOpt3 BYTE "3. Multiplication        (C = A x B)",0
msgOpt4 BYTE "4. Scalar Multiplication (C = k . A)",0
msgOpt5 BYTE "5. Exit",0
msgChoice BYTE "Enter your choice (1-5): ",0
msgInvalid BYTE "Invalid choice. Please enter a number from 1 to 5.",0
msgExit BYTE "Exiting program. Goodbye!",0
msgEnterA BYTE "Enter the elements of matrix A:",0
msgEnterB BYTE "Enter the elements of matrix B:",0
msgElem BYTE "Element [",0
msgMid BYTE "][",0
msgEnd BYTE "] = ",0
msgK BYTE "Enter scalar k: ",0
msgShowK BYTE "Scalar k = ",0
msgA BYTE "Matrix A:",0
msgB BYTE "Matrix B:",0
msgC BYTE "Result matrix C:",0

.code
main PROC
MenuLoop:
    call ShowMenu
    call ReadInt
    cmp eax,1
    je DoAdd
    cmp eax,2
    je DoSub
    cmp eax,3
    je DoMul
    cmp eax,4
    je DoScalar
    cmp eax,5
    je DoExit
    mov edx,OFFSET msgInvalid
    call WriteString
    call Crlf
    jmp MenuLoop

DoAdd:
    call ReadAB
    push OFFSET matC
    push OFFSET matB
    push OFFSET matA
    call MatAdd
    call ShowResult
    jmp MenuLoop

DoSub:
    call ReadAB
    push OFFSET matC
    push OFFSET matB
    push OFFSET matA
    call MatSub
    call ShowResult
    jmp MenuLoop

DoMul:
    call ReadAB
    push OFFSET matC
    push OFFSET matB
    push OFFSET matA
    call MatMul
    call ShowResult
    jmp MenuLoop

DoScalar:
    mov edx,OFFSET msgEnterA
    call WriteString
    call Crlf
    mov esi,OFFSET matA
    call ReadMatrix
    mov edx,OFFSET msgK
    call WriteString
    call ReadInt
    mov scalarK,eax
    push scalarK
    push OFFSET matC
    push OFFSET matA
    call ScalarMul
    call Crlf
    mov edx,OFFSET msgA
    mov esi,OFFSET matA
    call PrintMatrix
    mov edx,OFFSET msgShowK
    call WriteString
    mov eax,scalarK
    call WriteInt
    call Crlf
    call Crlf
    mov edx,OFFSET msgC
    mov esi,OFFSET matC
    call PrintMatrix
    jmp MenuLoop

DoExit:
    mov edx,OFFSET msgExit
    call WriteString
    call Crlf
    exit
main ENDP

ShowMenu PROC USES edx
    call Crlf
    mov edx,OFFSET msgTitle
    call WriteString
    call Crlf
    mov edx,OFFSET msgOpt1
    call WriteString
    call Crlf
    mov edx,OFFSET msgOpt2
    call WriteString
    call Crlf
    mov edx,OFFSET msgOpt3
    call WriteString
    call Crlf
    mov edx,OFFSET msgOpt4
    call WriteString
    call Crlf
    mov edx,OFFSET msgOpt5
    call WriteString
    call Crlf
    mov edx,OFFSET msgChoice
    call WriteString
    ret
ShowMenu ENDP

ReadMatrix PROC USES eax ebx ecx edx esi edi
    mov ebx,0
    mov ecx,3
RowLoop:
    push ecx
    mov edi,0
    mov ecx,3
ColLoop:
    mov edx,OFFSET msgElem
    call WriteString
    mov eax,ebx
    call WriteDec
    mov edx,OFFSET msgMid
    call WriteString
    mov eax,edi
    call WriteDec
    mov edx,OFFSET msgEnd
    call WriteString
    call ReadInt
    mov [esi],eax
    add esi,4
    inc edi
    loop ColLoop
    pop ecx
    inc ebx
    loop RowLoop
    ret
ReadMatrix ENDP

ReadAB PROC USES edx esi
    mov edx,OFFSET msgEnterA
    call WriteString
    call Crlf
    mov esi,OFFSET matA
    call ReadMatrix
    mov edx,OFFSET msgEnterB
    call WriteString
    call Crlf
    mov esi,OFFSET matB
    call ReadMatrix
    ret
ReadAB ENDP

DisplayMatrix PROC USES eax ecx esi
    mov ecx,3
RowLoop:
    push ecx
    mov ecx,3
ColLoop:
    mov eax,[esi]
    cmp eax,0
    jl NegValue
    call WriteDec
    jmp ValueDone
NegValue:
    call WriteInt
ValueDone:
    mov al,9
    call WriteChar
    add esi,4
    loop ColLoop
    call Crlf
    pop ecx
    loop RowLoop
    ret
DisplayMatrix ENDP

PrintMatrix PROC USES edx esi
    call WriteString
    call Crlf
    call DisplayMatrix
    call Crlf
    ret
PrintMatrix ENDP

ShowResult PROC USES edx esi
    call Crlf
    mov edx,OFFSET msgA
    mov esi,OFFSET matA
    call PrintMatrix
    mov edx,OFFSET msgB
    mov esi,OFFSET matB
    call PrintMatrix
    mov edx,OFFSET msgC
    mov esi,OFFSET matC
    call PrintMatrix
    ret
ShowResult ENDP

MatAdd PROC
    mov esi,[esp+4]
    mov edi,[esp+8]
    mov ebx,[esp+12]
    mov ecx,9
L1:
    mov eax,[esi]
    add eax,[edi]
    mov [ebx],eax
    add esi,4
    add edi,4
    add ebx,4
    loop L1
    ret 12
MatAdd ENDP

MatSub PROC
    mov esi,[esp+4]
    mov edi,[esp+8]
    mov ebx,[esp+12]
    mov ecx,9
L1:
    mov eax,[esi]
    sub eax,[edi]
    mov [ebx],eax
    add esi,4
    add edi,4
    add ebx,4
    loop L1
    ret 12
MatSub ENDP

MatMul PROC
    mov esi,[esp+4]
    mov ebx,[esp+12]
    mov ecx,3
RowLoop:
    push ecx
    mov edi,[esp+12]
    mov ecx,3
ColLoop:
    push ecx
    push esi
    push edi
    mov eax,0
    mov [ebx],eax
    mov ecx,3
InnerLoop:
    mov eax,[esi]
    mov edx,[edi]
    mul edx
    add [ebx],eax
    add esi,4
    add edi,12
    loop InnerLoop
    add ebx,4
    pop edi
    pop esi
    add edi,4
    pop ecx
    loop ColLoop
    add esi,12
    pop ecx
    loop RowLoop
    ret 12
MatMul ENDP

ScalarMul PROC
    mov esi,[esp+4]
    mov edi,[esp+8]
    mov ebx,[esp+12]
    mov ecx,9
L1:
    mov eax,[esi]
    mul ebx
    mov [edi],eax
    add esi,4
    add edi,4
    loop L1
    ret 12
ScalarMul ENDP

END main
 
