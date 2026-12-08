;------------------------------------------------------------------------------
; ZONA I: Definicao de constantes
;         Pseudo-instrucao : EQU
;------------------------------------------------------------------------------
WRITE	        		EQU     FFFEh
INITIAL_SP      		EQU     FDFFh
CURSOR		    		EQU     FFFCh
CURSOR_INIT				EQU		FFFFh
FIM_DE_TEXTO    		EQU     '#'
COMPRIMENTO_LINHA   	EQU		81d
COMPRIMENTO_LINHA_SCORE EQU     7d

TIMER_UNIT 				EQU     FFF6H
ACTIVATE_TIMER 			EQU     FFF7H

ON 						EQU		1d
OFF 					EQU		0d

UP 						EQU     0d
DOWN 					EQU     1d
LEFT					EQU     2d
RIGHT					EQU     3d


;------------------------------------------------------------------------------
; ZONA II: definicao de variaveis
;          Pseudo-instrucoes : WORD - palavra (16 bits)
;                              STR  - sequencia de caracteres (cada ocupa 1 palavra: 16 bits).
;          Cada caracter ocupa 1 palavra
;------------------------------------------------------------------------------
ORIG            8000h

ArgColuna           WORD	0d
ArgLinha    	    WORD	0d

ArgString      		WORD	0d

Score               WORD    0d
Character 			WORD	'A'

SnakeHead           WORD	'@'
DirecaoCobra 		WORD	RIGHT



; Buffer para armazenar até 5 dígitos (0 a 65535) + o terminador '@'
ScoreStr        	TAB     6d              ; Reserva 6 palavras na memória

;------------------------------------------------------------------------------
; MAP
;------------------------------------------------------------------------------


linha00         STR        	'|==============================================================================|',FIM_DE_TEXTO
linha01         STR        	'|SCORE:                                                                        |',FIM_DE_TEXTO
linha02			STR        	'|==============================================================================|',FIM_DE_TEXTO
linha03			STR		   	'|                                                                              |',FIM_DE_TEXTO
linha04			STR			'|                                                                              |',FIM_DE_TEXTO
linha05			STR         '|                                                                              |',FIM_DE_TEXTO
linha06			STR         '|                                                                              |',FIM_DE_TEXTO
linha07			STR			'|                                                                              |',FIM_DE_TEXTO
linha08			STR			'|                                                                              |',FIM_DE_TEXTO
linha09			STR			'|                                                                              |',FIM_DE_TEXTO
linha10			STR			'|                                                                              |',FIM_DE_TEXTO
linha11			STR			'|                                                                              |',FIM_DE_TEXTO
linha12			STR			'|                                                                              |',FIM_DE_TEXTO
linha13			STR			'|                                                                              |',FIM_DE_TEXTO
linha14			STR			'|                                                                              |',FIM_DE_TEXTO
linha15			STR			'|                                                                              |',FIM_DE_TEXTO
linha16			STR			'|                                                                              |',FIM_DE_TEXTO
linha17			STR			'|                                                                              |',FIM_DE_TEXTO
linha18			STR			'|                                                                              |',FIM_DE_TEXTO
linha19			STR			'|                                                                              |',FIM_DE_TEXTO
linha20			STR			'|                                                                              |',FIM_DE_TEXTO
linha21			STR			'|                                                                              |',FIM_DE_TEXTO
linha22			STR			'|                                                                              |',FIM_DE_TEXTO
linha23			STR			'|==============================================================================|',FIM_DE_TEXTO






;------------------------------------------------------------------------------
; ZONA III: definicao de tabela de interrupções
;------------------------------------------------------------------------------
 					ORIG    FE0Fh
 INT15  			WORD 	Timer

;------------------------------------------------------------------------------
; Esqueleto de Rotina de Interrupção
;------------------------------------------------------------------------------
RotinaInterrupcao: 		PUSH R1 ; Todas as rotinas devem começar por salvar o
						PUSH R2 ; estados dos registradores que irão ser usados


FimRotinaInterrupcao: 	POP R2 ; Todas as rotinas devem terminar por recuperar
						POP R1 ; o estados dos registradores que foram usados

						RTI
					

;------------------------------------------------------------------------------
; Esqueleto de Rotina Normal (i.e. não interrupcao)
;------------------------------------------------------------------------------
RotinaNormal: 		PUSH R1 
					PUSH R2 


FimRotinaNormal:	POP R2 	
					POP R1  

					RET

;------------------------------------------------------------------------------
; ZONA IV: codigo
;        conjunto de instrucoes Assembly, ordenadas de forma a realizar
;        as funcoes pretendidas
;------------------------------------------------------------------------------
			ORIG    0000h
			JMP     Main

;------------------------------------------------------------------------------
; TIMER FUN
;------------------------------------------------------------------------------

Timer:		PUSH R1
			PUSH R2

			MOV R1, 12d
			MOV R2, 40d
			SHL R1, 8d
			OR  R1, R2
			MOV M[CURSOR], R1
			MOV R1, M[Character]

			MOV M[WRITE], R1
			INC M[Character]

			CALL ConfigureTimer

			POP R2
			POP R1

			RTI


;------------------------------------------------------------------------------
; SnakeMovement
;------------------------------------------------------------------------------
SnakeMov: 				PUSH R1 ; 
						PUSH R2 ; 
						PUSH R3 ;
						PUSH R4 ;
						PUSH R5 ;

						MOV R3, 13d
						MOV M[ArgLinha], R3

						MOV R4, 39d
						MOV M[ArgColuna], R4


						MOV R1, M[DirecaoCobra]

						MOV R5, SnakeHead
						MOV M[ArgString], R5

						CMP R1, 0
						MOV R3 , M[ArgLinha]
						DEC R3
						MOV M[ArgLinha], R3
						
						CMP R1, 1
						MOV R3 , M[ArgLinha]
						INC R3
						MOV M[ArgLinha], R3

						CMP R1, 2
						MOV R4 , M[ArgColuna]
						DEC R4
						MOV M[ArgColuna], R4

						CMP R1, 3
						MOV R4 , M[ArgColuna]
						INC R4
						MOV M[ArgColuna], R4

						CALL Printf


FimSnakeMov: 			POP R5 ;
						POP R4 ;
						POP R3 ;
						POP R2 ; 
						POP R1 ; 

						RET

;------------------------------------------------------------------------------
; Change Direction to Left
;------------------------------------------------------------------------------

ChangeDirectionLeft: 		PUSH R1 ; 
							PUSH R2 ; 

							MOV R1, LEFT
							MOV M[DirecaoCobra], R1




FimChangeDirectionLeft: 	POP R2 ; 
							POP R1 ; 

							RTI


;------------------------------------------------------------------------------
; Change Direction to Right
;------------------------------------------------------------------------------

ChangeDirectionRight:	 		PUSH R1 ; 
								PUSH R2 ; 

								MOV R1, RIGHT
								MOV M[DirecaoCobra], R1


FimChangeDirectionRight: 		POP R2 ; 
								POP R1 ; 

								RTI

;------------------------------------------------------------------------------
; Change Direction to UP
;------------------------------------------------------------------------------

ChangeDirectionUp: 			PUSH R1 ; 
							PUSH R2 ; 

							MOV R1, UP
							MOV M[DirecaoCobra], R1


FimChangeDirectionUp: 		POP R2 ; 
							POP R1 ; 

							RTI

;------------------------------------------------------------------------------
; Change Direction to Down
;------------------------------------------------------------------------------

ChangeDirectionDown: 		PUSH R1 ; 
							PUSH R2 ; 

							MOV R1, DOWN
							MOV M[DirecaoCobra], R1


FimChangeDirectionDown: 		POP R2 ; 
							POP R1 ; 

							RTI





;------------------------------------------------------------------------------
; SCORE TO STRING FUN
;------------------------------------------------------------------------------


ScoreToString: 		PUSH R1 
					PUSH R2 
					PUSH R3 
					PUSH R4
					PUSH R5

					MOV R1, M[Score]
					MOV R2, 10d
					MOV R4, 0d

LoopDivScore:		MOV R3,	R1			;O quociente é guardado no R3 e o Resto no R1
					DIV R3, R2			;divide R1 por R2 e R1 recebe o registradores
					
					ADD R1, '0'			;R1 recebe o ascii relacionado ao numero do resto
					PUSH R1
					INC R4

					MOV R1, R3			;O quociente vai ser o proximo a ser divido, para pegarmos a prox casa
					CMP R1, 0d
					BR.NZ LoopDivScore 	

					MOV R1, ScoreStr

LoopPrintScore:		CMP R4, 0
					BR.Z FimScoreToString

					POP R3
					MOV M[R1], R3
					INC R1
					DEC R4
					BR LoopPrintScore


FimScoreToString:	MOV R3, FIM_DE_TEXTO
					MOV M[R1], R3
					POP R5
					POP R4
					POP R3 
					POP R2 	
					POP R1  

					RET

;------------------------------------------------------------------------------
; PRINT SCORE FUN
;------------------------------------------------------------------------------

PrintScore: 	PUSH R1 
				PUSH R2 

				
				CALL ScoreToString
				; 2. Define a posição onde o número deve aparecer (Linha 1, Arg 8)
				MOV R1, 1d
				MOV R2, 8d
				MOV M[ArgLinha], R1		
				MOV M[ArgColuna], R2

				; 3. Passa o ponteiro da string criada para o Printf
				MOV  R1, ScoreStr
				MOV  M[ArgString], R1

				CALL Printf

				POP R2 	
				POP R1  

				RET

;------------------------------------------------------------------------------
; PRINTMAPA FUN
;------------------------------------------------------------------------------


PrintMapa: 		PUSH R1 
				PUSH R2
				PUSH R3
				PUSH R4

				MOV R1, linha00                 		;R1 recebe o endereço de mem da primeira linha
				MOV M[ArgString], R1					;Indica o endereço de mem do conteudo a ser exibido

				MOV R3, 0d

LoopPrintMapa:	MOV M[ArgColuna], R0
				CALL Printf

				MOV R2, COMPRIMENTO_LINHA
				ADD R1, R2

				ADD R3, 1d
				MOV M[ArgLinha], R3
				MOV M[ArgString], R1


				MOV R4, linha23
				ADD R4, R2

				CMP R1, R4
				JMP.Z 	FimPrintMapa
				JMP 	LoopPrintMapa

FimPrintMapa:	POP R4
				POP R3
				POP R2 	
				POP R1  

				RET


;------------------------------------------------------------------------------
; PRINTF FUN
;------------------------------------------------------------------------------


Printf:			PUSH R1
				PUSH R2
				PUSH R3
				PUSH R4



				MOV R4, M[ArgString] 			; R4 recebe o valor do endereco da string

LoopPrint:		MOV R3, M[R4]                   ; R3 vai receber o primeira caracter da string
				CMP R3, FIM_DE_TEXTO
				JMP.Z 	FimPrint


				MOV R1, M[ArgLinha]
				MOV R2, M[ArgColuna]
				SHL R1, 8d
				OR R1, R2
				MOV M[CURSOR], R1
				MOV M[WRITE], R3

				INC R2
				MOV M[ArgColuna], R2
				INC R4
				JMP LoopPrint

FimPrint:   	POP R4
				POP R3
				POP R2
				POP R1

				RET 

;------------------------------------------------------------------------------
; CONFIGURETIMER FUN
;------------------------------------------------------------------------------

ConfigureTimer: 	PUSH R1 

					MOV R1, 50d
					MOV M[TIMER_UNIT], R1
					MOV R1, ON
					MOV M[ACTIVATE_TIMER], R1

					POP R1  
					RET

;------------------------------------------------------------------------------
; MAIN FUN
;------------------------------------------------------------------------------

Main:			ENI
				MOV		R1, INITIAL_SP
				MOV		SP, R1		 		; We need to initialize the stack
				MOV		R1, CURSOR_INIT		; We need to initialize the cursor 
				MOV		M[ CURSOR ], R1		; with value CURSOR_INIT

CALL 			ConfigureTimer

CALL 			PrintMapa
CALL			PrintScore



;               MOV R1, 10d
;				MOV R2, texto1
;
;				MOV M[ArgLinha],  R1
;				MOV M[ArgString], R2
;
;
;				CALL Printf



Cycle: 			BR		Cycle	
Halt:           BR		Halt









;Ex0
;------------------------------------------------------------------------------
;				MOV		R1, 12 ; Linha 12
;				MOV		R2, 40 ; Arg 40
;				SHL		R1, 8
;				OR		R1, R2 ; R1 vai conter o cursor na posicao
;				MOV		M[ CURSOR ], R1
;				MOV		R3, 'A'
;				MOV		M[ WRITE ], R3
;------------------------------------------------------------------------------