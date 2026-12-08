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

MAX_SNAKE_SIZE          EQU     5d  ; Quantidade de "casas" livres (1560)

TIMER_UNIT 				EQU     FFF6H
ACTIVATE_TIMER 			EQU     FFF7H

ON 						EQU		1d
OFF 					EQU		0d

UP 						EQU     0d
DOWN 					EQU     1d
LEFT					EQU     2d
RIGHT					EQU     3d

; padrao de bits para geracao de numero aleatorio
RND_MASK				EQU	8016h	; 1000 0000 0001 0110b
LSB_MASK				EQU	0001h	; Mascara para testar o bit menos significativo do RandomVar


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

EmptyChar			STR		' ', FIM_DE_TEXTO

SnakeHead           STR		'@', FIM_DE_TEXTO 
DirecaoCobra 		WORD	RIGHT
DirecaoAtual		WORD	RIGHT

;Tamanho declarado do buffer para suportar a cobra preenchendo toda a area (78 * 20)
SnakeLinha			TAB 	1560d
SnakeColuna			TAB 	1560d 

ProxLinha           WORD    0d
ProxColuna          WORD    0d

SnakeSize			WORD 	3d
SnakeTail			WORD	0d

GameOver			WORD 	0d
StrGameOver			STR 	'GAME OVER', FIM_DE_TEXTO   ;9 char
ResetFlag           WORD    0d

StrWin            	STR     'YOU WIN!', FIM_DE_TEXTO    ; 8 char

FoodLinha 			WORD 	0d
FoodColuna 			WORD 	0d
StrFood				STR		'o', FIM_DE_TEXTO
Comeu               WORD    0d


RandomVar WORD A5A5h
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
 					ORIG    FE00h

 INT0	            WORD    ChangeDirectionUp
 INT1	            WORD    ChangeDirectionDown
 INT2	            WORD    ChangeDirectionLeft
 INT3	            WORD    ChangeDirectionRight

 INT4               WORD    RequestReset

					ORIG    FE0Fh
 INT15	  			WORD 	Timer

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

			CALL SnakeMov
			
			MOV     R1, M[GameOver]
            CMP     R1, 1d
            JMP.Z   FimTimer        ; Pula ConfigureTimer para parar o relogio

			CALL ConfigureTimer

FimTimer:	POP R2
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


						

;----------------------------------------------------
SnakeDirection:			MOV R3, M[DirecaoCobra]
						MOV M[DirecaoAtual], R3
						MOV R1 , M[SnakeLinha]
						MOV R2 , M[SnakeColuna]


						CMP R3, UP
						JMP.Z MovUp

						CMP R3, DOWN
						JMP.Z MovDown
						
						CMP R3, LEFT
						JMP.Z MovLeft

						CMP R3, RIGHT
						JMP.Z MovRight

;----------------------------------------------------

MovUp:					DEC R1
						JMP VerfColision

;----------------------------------------------------

MovDown:				INC R1
						JMP VerfColision
					
;----------------------------------------------------

MovLeft:				DEC R2
						JMP VerfColision

;----------------------------------------------------

MovRight:				INC R2
						JMP VerfColision
					


;----------------------------------------------------
VerfColision:			CMP R1, 2d
						JMP.Z HandleGameOver
						CMP R1, 23d
						JMP.Z HandleGameOver

						CMP R2, 0d
						JMP.Z HandleGameOver
						CMP R2, 79d
						JMP.Z HandleGameOver

						MOV	M[ProxLinha], R1
						MOV M[ProxColuna], R2

						MOV R3, M[SnakeSize]
						SUB R3, 2d

LoopVefItSelf:			CMP R3, 0d
						JMP.Z VerfFood

						MOV R5, SnakeLinha
						MOV R4, SnakeColuna

						ADD R5, R3
						ADD R4, R3

						
						CMP R1, M[R5]
						JMP.NZ LoopSegement
						CMP R2, M[R4]
						JMP.NZ LoopSegement

						JMP HandleGameOver

LoopSegement:			DEC R3
						JMP LoopVefItSelf





VerfFood:				CMP R1, M[FoodLinha]
						JMP.NZ TailDelete
						CMP R2, M[FoodColuna]
						JMP.NZ TailDelete
						

ComeuFood:				MOV R4, M[Score]
						INC R4
						MOV M[Score], R4
						CALL PrintScore

						MOV R4, 1d
						MOV M[Comeu], R4

						MOV R4, M[SnakeSize] 
						MOV M[SnakeTail], R4
						INC R4
						MOV M[SnakeSize], R4

						MOV R1, M[SnakeTail]
						JMP LoopUpdtLocation
						



;--------------------------------------------------------
; EXCLUDING LAST SEGMENT - 1 ;[5] if snake size = 6

TailDelete:				MOV R5, M[SnakeSize]
						DEC R5
						MOV M[SnakeTail], R5


						MOV R5, SnakeLinha
						ADD R5, M[SnakeTail] ; Somando o end. mem com um inteiro para andar no vetor p/ lugar desejado (tail)
						MOV R4, M[R5]
						MOV M[ArgLinha], R4

						MOV R5, SnakeColuna
						ADD R5, M[SnakeTail] ; Somando o end. mem com um inteiro para andar no vetor p/ lugar desejado (tail)
						MOV R4, M[R5]
						MOV M[ArgColuna], R4

						MOV R4, EmptyChar
						MOV M[ArgString], R4

						CALL Printf

						MOV R1, M[SnakeTail]

;----------------------------------------------------------
LoopUpdtLocation:		CMP R1, 0d
						JMP.Z DrawSnake

						MOV R2, SnakeLinha
						ADD R2, R1 			; Ponteiro para o fim da cobra
						MOV R3, R2 			; Copia end. do ponteiro
						DEC R3				;end mem decresce o indice do vetor linha de pos do corpo da cobra, aprox da cbç(i = 0)
						MOV R4, M[R3]		;vetor aux para troca de valor do conteudo da mem
						MOV M[R2], R4		;o indice do vetor mais prox da cabeca recebe o mais longe

						; 2d 1d 0d
						MOV R2, SnakeColuna
						ADD R2, R1 			; Ponteiro para o fim da cobra
						MOV R3, R2 			; Copia end. do ponteiro
						DEC R3				;end mem decresce o indice do vetor linha de pos do corpo da cobra, aprox da cbç(i = 0)
						MOV R4, M[R3]		;vetor aux para troca de valor do conteudo da mem
						MOV M[R2], R4		;o indice do vetor mais longe da cabeca recebe o mais proximo

						DEC R1
						JMP LoopUpdtLocation

;------------------------------------------------------------
DrawSnake:				MOV R1, M[ProxLinha]
						MOV R2, M[ProxColuna]

						MOV M[SnakeLinha], R1
                        MOV M[SnakeColuna], R2		

						MOV M[ArgLinha], R1 
                        MOV M[ArgColuna], R2
						
						MOV R4, SnakeHead
						MOV M[ArgString], R4

						CALL Printf

						MOV R4, M[Comeu]
						CMP R4, 1d
						JMP.NZ FimSnakeMov

						MOV R3, M[SnakeSize]
						CMP R3, MAX_SNAKE_SIZE
						JMP.Z HandleGameWin
						
						MOV M[Comeu], R0
						CALL SpawnFood

						JMP FimSnakeMov

HandleGameWin:			MOV R4, 1d
						MOV M[GameOver], R4

						MOV R3, StrWin
						MOV M[ArgString], R3

						MOV R2, 1d
						MOV M[ArgLinha], R2

						MOV R3, 70d
						MOV M[ArgColuna], R3

						CALL Printf
						JMP FimSnakeMov

;----------------------------------------------------
HandleGameOver:			MOV R4, 1d
						MOV M[GameOver], R4

						MOV R1, StrGameOver
						MOV M[ArgString], R1

						MOV R2, 1d
						MOV M[ArgLinha], R2

						MOV R3, 69d
						MOV M[ArgColuna], R3

						CALL Printf

;----------------------------------------------------
FimSnakeMov:			POP R5 ;
						POP R4 ;
						POP R3 ;
						POP R2 ; 
						POP R1 ; 

						RET

;------------------------------------------------------------------------------
; Preencher Snake = (SnakeSize)
;------------------------------------------------------------------------------
FillBody:			PUSH R1 
					PUSH R2
					PUSH R3 
					PUSH R4
					PUSH R5
					PUSH R6


					MOV R1, 0d
					MOV R2, 13d
					MOV R3, 40d

					MOV R4, SnakeLinha
					MOV R5, SnakeColuna

					MOV R6, SnakeHead
					MOV M[ArgString], R6

LoopFillBody: 		CMP R1, M[SnakeSize]
					JMP.Z EndLoopFillBody

					MOV M[R4], R2   ;LINHA

					MOV M[R5], R3  ;COLUNA

					MOV M[ArgLinha], R2
					MOV M[ArgColuna], R3

					CALL Printf


					INC R4
					INC R5

					DEC R3
					INC R1
					JMP LoopFillBody


EndLoopFillBody:	POP R6
					POP R5
					POP R4
					POP R3 
					POP R2 	
					POP R1  

					RET


;------------------------------------------------------------------------------
; SCORE TO STRING FUN
;------------------------------------------------------------------------------
ScoreToString: 		PUSH R1 
					PUSH R2 
					PUSH R3 
					PUSH R4
					PUSH R5

					MOV R1, M[Score]

					MOV R4, 0d

LoopDivScore:		MOV R3,	R1			;O quociente é guardado no R3 e o Resto no R1
					MOV R2, 10d
					DIV R3, R2			;divide Score atual por R2(10) e R1 recebe o resto (1-9)
					
					ADD R2, '0'			;R2 recebe o ascii relacionado ao numero do resto
					PUSH R2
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
				MOV M[ArgLinha], R3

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
; RandomV1 FUN
;------------------------------------------------------------------------------
RandomV1:	PUSH	R1

			MOV	R1, LSB_MASK
			AND	R1, M[RandomVar] ; R1 = bit menos significativo de M[RandomVar]
			BR.Z	Rnd_Rotate
			MOV	R1, RND_MASK
			XOR	M[RandomVar], R1

Rnd_Rotate:	ROR	M[RandomVar], 1
			
			POP	R1

			RET



;------------------------------------------------------------------------------
; SpawnFood FUN
;------------------------------------------------------------------------------
SpawnFood: 			PUSH R1 
					PUSH R2 
					PUSH R3
					PUSH R4
					PUSH R5

SorteiaFood:			CALL RandomV1
					MOV R1, M[RandomVar]
					MOV R2, 20d 			;Linhas disponiveis p/ spawn (0-19) - 20 totais
					DIV R1, R2				
					ADD R2, 3d				;Com isso passa a ser 3-22 (linhas efetivamente disp.)

					MOV M[FoodLinha], R2
					MOV M[ArgLinha], R2

					CALL RandomV1
					MOV R1, M[RandomVar]
					MOV R2, 78d				;Linhas disponiveis p/ spawn (0-77) - 78 totais
					DIV R1, R2				
					ADD R2, 1d

					MOV M[FoodColuna], R2
					MOV M[ArgColuna], R2

					MOV R1, M[FoodLinha]
					MOV R2, M[FoodColuna]
					MOV R3, M[SnakeSize]

LoopVerfFood:		CMP R3, 0d
					JMP.Z DrawFood

					DEC R3

					MOV R5, SnakeLinha
					ADD R5, R3
					CMP R1, M[R5]
					JMP.NZ LoopVerfFood

					MOV R4, SnakeColuna
					ADD R4, R3
					CMP R2, M[R4]
					JMP.NZ LoopVerfFood

					JMP SorteiaFood

DrawFood:			MOV M[ArgLinha], R1
					MOV M[ArgColuna], R2

					MOV R3, StrFood
					MOV M[ArgString], R3

					CALL Printf

FimSpawnFood:		POP R5
					POP R4
					POP R3
					POP R2 	
					POP R1  

					RET

;------------------------------------------------------------------------------
; Change Direction to Left
;------------------------------------------------------------------------------

ChangeDirectionLeft:	 		PUSH R1 ; 
								PUSH R2 ; 

								MOV R1, M[DirecaoAtual]
								CMP R1, RIGHT
								JMP.Z FimChangeDirectionLeft

								MOV R1, LEFT
								MOV M[DirecaoCobra], R1

FimChangeDirectionLeft: 		POP R2 ; 
								POP R1 ; 

								RTI


;------------------------------------------------------------------------------
; Change Direction to Right
;------------------------------------------------------------------------------

ChangeDirectionRight:	 		PUSH R1 ; 
								PUSH R2 ; 

								MOV R1, M[DirecaoAtual]
								CMP R1, LEFT
								JMP.Z FimChangeDirectionRight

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

							MOV R1, M[DirecaoAtual]
							CMP R1, DOWN
							JMP.Z FimChangeDirectionUp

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

							MOV R1, M[DirecaoAtual]
							CMP R1, UP
							JMP.Z FimChangeDirectionDown

							MOV R1, DOWN
							MOV M[DirecaoCobra], R1


FimChangeDirectionDown: 	POP R2 ; 
							POP R1 ; 

							RTI

;------------------------------------------------------------------------------
; Request Reset (INT4)
;------------------------------------------------------------------------------
RequestReset:       PUSH    R1

                    MOV     R1, 1d
                    MOV     M[ResetFlag], R1

FimRequestReset:    POP     R1
                    RTI

;------------------------------------------------------------------------------
; CONFIGURETIMER FUN
;------------------------------------------------------------------------------

ConfigureTimer: 	PUSH R1 

					MOV R1, 2d
					MOV M[TIMER_UNIT], R1
					MOV R1, ON
					MOV M[ACTIVATE_TIMER], R1

					POP R1  
					RET

;------------------------------------------------------------------------------
; Reset Game FUN
;------------------------------------------------------------------------------
ResetGame:			PUSH R1

					DSI

					MOV R1, OFF
					MOV M[ACTIVATE_TIMER], R1

					MOV     M[ResetFlag], R0
                    MOV     M[GameOver], R0
                    MOV     M[Comeu], R0
                    MOV     M[Score], R0

					MOV     R1, 3d
                    MOV     M[SnakeSize], R1

					MOV     R1, RIGHT
                    MOV     M[DirecaoCobra], R1
                    MOV     M[DirecaoAtual], R1

					; Funções de inicialização que antes estavam na Main
                    CALL    PrintMapa
                    CALL    PrintScore
                    CALL    FillBody
                    CALL    SpawnFood

					CALL    ConfigureTimer
                    ENI

					POP     R1
                    RET

;------------------------------------------------------------------------------
; MAIN FUN
;------------------------------------------------------------------------------

Main:			MOV		R1, INITIAL_SP
				MOV		SP, R1		 		; We need to initialize the stack
				MOV		R1, CURSOR_INIT		; We need to initialize the cursor 
				MOV		M[ CURSOR ], R1		; with value CURSOR_INIT

				CALL ResetGame ; inicia a primeira partida


Cycle:			MOV     R1, M[ResetFlag]
				CMP     R1, 1d
				JMP.NZ ContinueCycle
				CALL ResetGame

ContinueCycle:	DSI									; Disable Interruptions, Isola a funcao RandomV1 para que não seja alterado o valor de RandomVar durante uma possivel interrupcao do Timer
				CALL 	RandomV1
				ENI									;Enable Interruptions pós funcao 
				BR		Cycle	
Halt:           BR		Halt
