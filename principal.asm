.386
.model flat,stdcall
option casemap:none

include \masm32\include\windows.inc
include \masm32\include\user32.inc
include \masm32\include\kernel32.inc
include \masm32\include\msvcrt.inc
include \masm32\include\gdi32.inc

.Data?
	hLabel1 HWND ?
    hLabel2 HWND ?    
    hEtq1 HWND ?
    hEtq2 HWND ?
	arreglo sdword 20 dup(?)
	buffer dd 512 dup(?)
	seed sdword ?   
	x1 sdword ?
	y1 sdword ?
	x2 sdword ?
	y2 sdword ?
	sig sdword ?
	actual sdword ?
	i sdword ?
	j sdword ?
	n sdword ?
	temp sdword ?
	swaped sdword ?	
	
.Data
	counter sdword 0
	ban sdword 0
	cambio sdword 0
	formato byte "%d", 0
	msgText db 'Mensaje rápido de ejemplo', 0
    msgTitle db 'Título del Mensaje', 0
   	range sdword 100
    posX sdword 80, 144, 208, 272, 336, 400, 464, 528, 592, 656,
			    80, 144, 208, 272, 336, 400, 464, 528, 592, 656    
 	posY sdword 136, 136, 136, 136, 136, 136, 136, 136, 136, 136,
	 			304, 304, 304, 304, 304, 304, 304, 304, 304, 304
	arregloL DWORD Label1, Label2, Label3, Label4, Label5, Label6, Label7,
	 Label8, Label9, Label10, Label11, Label12, Label13, Label14, Label15,
	  Label16, Label17, Label18, Label19, Label20
.Const
	Label1 equ 1000
	Label2 equ 1001
	Label3 equ 1002
	Label4 equ 1003
	Label5 equ 1004
	Label6 equ 1005
	Label7 equ 1006
	Label8 equ 1007
	Label9 equ 1008
	Label10 equ 1009
	Label11 equ 1010
	Label12 equ 1011
	Label13 equ 1012
	Label14 equ 1013
	Label15 equ 1014
	Label16 equ 1015
	Label17 equ 1016
	Label18 equ 1017
	Label19 equ 1018
	Label20 equ 1019
	Button1 equ 1020
	Button2 equ 1021
	ID_TIMER1 equ 1
				   
.Code

obtenerHandles proc hWnd:DWORD

	mov i, 0
	.while i<20
		mov ebx, i
		imul ebx, 4
		mov eax, [arregloL + ebx ] 
		invoke GetDlgItem, hWnd, eax 
		push eax
		mov ebx, i
		imul ebx, 4
		mov eax, arreglo[ebx]
		invoke wsprintf, addr buffer, addr formato, eax
		pop eax
		invoke SetWindowText,eax, addr buffer
     	inc i
	.endw

	ret
obtenerHandles endp

LlenarArreglo proc

	mov i, 0
	
	invoke GetTickCount
 	mov [seed], eax
	.while i<20

		mov eax, [seed]
		imul eax, 1103515245
		add eax, 12345
	    mov ebx, 2147483648
	    div ebx
	    
	    mov ecx, [range]
	    xor edx, edx
	    div ecx

		mov ebx, i
        mov arreglo[ebx*4], edx
		add edx, 123
        mov [seed], edx
	    inc i

    .endw
	ret
LlenarArreglo endp

animacion proc hWnd:DWORD, etq1:DWORD, etq2:DWORD

		
	invoke GetDlgItem, hWnd, etq1
	mov hEtq1, eax
	invoke GetDlgItem, hWnd, etq2
	mov hEtq2, eax
	
	.IF counter < 3
        sub y1, 10
        add y2, 10
	.ELSEIF counter < 9
		add x1, 10
		sub x2, 10
	.ELSEIF counter < 11
		add y1, 10
		sub y2, 10
	.ELSE
		mov counter, 0		
	.ENDIF

	invoke SetWindowPos, hEtq1, NULL, x1, y1, 0, 0,
	 SWP_NOSIZE or SWP_NOZORDER
	invoke SetWindowPos, hEtq2, NULL, x2, y2, 0, 0,
	 SWP_NOSIZE or SWP_NOZORDER
	ret
animacion endp

WndProc proc hWnd:DWORD, uMsg:DWORD, wParam:DWORD, lParam:DWORD
	.IF uMsg==WM_DESTROY
		invoke PostQuitMessage,NULL
	.ELSEIF uMsg==WM_COMMAND
		mov eax,wParam
		.IF lParam==0
			; Process messages, else...
			invoke DestroyWindow,hWnd
		.ELSE
			mov edx,wParam
			shr edx,16
			.IF edx == BN_CLICKED
				.IF eax == Button1
					call LlenarArreglo
					invoke obtenerHandles, hWnd
				.ELSEIF eax == Button2
					mov ban, 1
					mov j, 0
					mov i, 19
					mov n, 20
					mov cambio, 0
					mov swaped, 0
					invoke SetTimer, hWnd, ID_TIMER1, 500, NULL					
				.ENDIF
			.ENDIF
		.ENDIF
	.ELSEIF uMsg==WM_TIMER
		.IF wParam == ID_TIMER1 && ban == 1 
		            
			if01 : 
				cmp counter, 11
				jge else01

				cmp cambio, 1
				jne else01  
;			 	invoke wsprintf, addr buffer, addr formato, cambio
;				invoke MessageBox, hWnd, addr buffer, addr msgTitle, MB_OK

													
				mov ebx, actual
				mov eax, arregloL[ebx]    
				invoke GetDlgItem, hWnd, eax
				mov hEtq1, eax
				mov ebx, sig
				mov eax, arregloL[ebx]
				invoke GetDlgItem, hWnd, eax
				mov hEtq2, eax
				
				.IF counter < 3
			        sub y1, 10
			        add y2, 10
				.ELSEIF counter < 9
					add x1, 10
					sub x2, 10
				.ELSEIF counter < 11
					add y1, 10
					sub y2, 10		
				.ENDIF
			
				invoke SetWindowPos, hEtq1, NULL, x1, y1, 0, 0,
				 SWP_NOSIZE or SWP_NOZORDER
				invoke SetWindowPos, hEtq2, NULL, x2, y2, 0, 0,
				 SWP_NOSIZE or SWP_NOZORDER
		 	  
				inc counter
				jmp endif01
			else01:
				mov counter, 0
				mov cambio, 0				
				cmp i, 0 ;ciclo i>0
				je finBurbuja
				
				mov eax, j
				cmp eax, i ;ciclo j<i
				jl comparacion ; se realiza el if mas interno
				mov j, 0
				jmp sig_paso
				
		        comparacion:
      			
		        	mov ebx, j
		        	imul ebx, 4
		        	mov actual, ebx
		        	add ebx, 4
		        	mov sig, ebx
		        	mov eax, arreglo[ebx] ;este es el valor de arreglo[j+1]
		        	mov ebx, actual
		        	cmp arreglo[ebx], eax ;if arreglo[j] > arreglo [j+1]
		        	jle continuar
		        	
		        	;el intercambio
		        	mov eax, arreglo[ebx]
					mov temp, eax ;temp = arreglo[j]			
					
					mov ebx, sig			
					mov eax, arreglo[ebx]
					mov ebx, actual
					mov arreglo[ebx], eax ;arreglo[j] = arreglo [j+1]
					
					mov eax, temp
					mov ebx, sig
					mov arreglo[ebx], eax ;arreglo[j+1] = temp
					mov ebx, actual
					mov eax, posX[ebx]
					mov x1, eax
					mov eax, posY[ebx]
					mov y1, eax
					mov ebx, sig
					mov eax, posX[ebx]
					mov x2, eax
					mov eax, posY[ebx]
					mov y2, eax
					mov swaped, 1   
					mov cambio, 1
				 ;	invoke wsprintf, addr buffer, addr formato, cambio
;					invoke MessageBox, hWnd, addr buffer, addr msgTitle, MB_OK


					jmp continuar

				sig_paso:
					dec i
					cmp swaped, 1
					je reset   	
		  			mov ban, 0
		     		
		        	invoke KillTimer, hWnd, ID_TIMER1  	
					jmp endif01		
				reset:
					mov swaped, 0
					jmp endif01
				continuar:
					inc j
			endif01:nop
			
	        finBurbuja: 
	        	mov ban, 0
	        	invoke KillTimer, hWnd, ID_TIMER1
	        	
       	.ENDIF
	.ELSE
		invoke DefWindowProc,hWnd,uMsg,wParam,lParam
		ret
	.ENDIF
	xor	eax,eax
	ret
WndProc endp

end
