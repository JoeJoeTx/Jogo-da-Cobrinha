;------------------------------------------------------------------------------
; ZONA I: Definicao de constantes
;         Pseudo-instrucao : EQU
;------------------------------------------------------------------------------
CR              EQU     0Ah
FIM_TEXTO       EQU     '@'
IO_READ         EQU     FFFFh
IO_WRITE        EQU     FFFEh
IO_STATUS       EQU     FFFDh
INITIAL_SP      EQU     FDFFh
CURSOR		    EQU     FFFCh
CURSOR_INIT		EQU		FFFFh
ROW_POSITION	EQU		0d
COL_POSITION	EQU		0d
ROW_SHIFT		EQU		8d
COLUMN_SHIFT	EQU		8d

TIMER_UNITS     EQU     FFF6h
ACTIVATE_TIMER  EQU     FFF7h

ON 				EQU     1d 
OFF 			EQU     0d


;------------------------------------------------------------------------------
; ZONA II: definicao de variaveis
;          Pseudo-instrucoes : WORD - palavra (16 bits)
;                              STR  - sequencia de caracteres (cada ocupa 1 palavra: 16 bits).
;          Cada caracter ocupa 1 palavra
;------------------------------------------------------------------------------

                ORIG    8000h
Character 		WORD    'A'



;------------------------------------------------------------------------------
; ZONA III: definicao de tabela de interrupções
;------------------------------------------------------------------------------
                ORIG    FE0Fh
INT15 			WORD 	Timer

				

;------------------------------------------------------------------------------
; ZONA IV: codigo
;        conjunto de instrucoes Assembly, ordenadas de forma a realizar
;        as funcoes pretendidas
;------------------------------------------------------------------------------
                ORIG    0000h
                JMP     Main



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
RotinaNormal: 		PUSH R1 ; Todas as rotinas devem começar por salvar o
					PUSH R2 ; estados dos registradores que irão ser usados


FimRotinaNormal:	POP R2  ; Todas as rotinas devem terminar por recuperar
					POP R1  ; o estados dos registradores que foram usados

					RET



;------------------------------------------------------------------------------
; Função Timer
;------------------------------------------------------------------------------
Timer: 	PUSH R1
		PUSH R2


		MOV R1, 12d ; row
		MOV R2, 40d ; column

		SHL R1, 8d
		OR  R1, R2
		MOV M[ CURSOR ], R1

		MOV R1, M[ Character ]
		MOV M[ IO_WRITE ], R1

		INC M[ Character ]

		CALL ConfigureTiner


		POP R2
		POP R1

		RTI


ConfigureTiner: PUSH R1

				MOV   	R1, 20d
				MOV 	M[ TIMER_UNITS ], R1

				MOV     R1, ON
				MOV		M[ ACTIVATE_TIMER ], R1

				POP R1

				RET


;------------------------------------------------------------------------------
; Função Main
;------------------------------------------------------------------------------
Main:			ENI


				;----------------------------------------------------------------
				; Inicializacao de registradores / enderecos importantes do P3
				; (este codigo tem que fazer parte de todos os arquivos assembly)
				;----------------------------------------------------------------
				MOV		R1, INITIAL_SP
				MOV		SP, R1		 		; We need to initialize the stack
				MOV		R1, CURSOR_INIT		; We need to initialize the cursor 
				MOV		M[ CURSOR ], R1		; with value CURSOR_INIT



				CALL ConfigureTiner



				;--------------------------------------------------------------
				; Agora o codigo fica em ciclo infinito esperando que uma 
				; interrupcao seja accionada
				;--------------------------------------------------------------
Cycle: 			BR		Cycle	
Halt:           BR		Halt