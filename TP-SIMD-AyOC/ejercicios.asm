; Hace que los accesos a memoria por defecto se compilen como [rip + offset]
; en lugar de [offset_desde_el_0x0].
;
; Ver https://www.nasm.us/doc/nasmdoc7.html#section-7.2.1 para más información
DEFAULT REL

; El valor a poner en los campos `<ejercicio>_hecho` una vez estén completados
TRUE  EQU 1
; El valor a dejar en los campos `<ejercicio>_hecho` hasta que estén completados
FALSE EQU 0

; Offsets a utilizar durante la resolución del ejercicio.
PARTICLES_COUNT_OFFSET    EQU 56 ; ¡COMPLETAR!
PARTICLES_CAPACITY_OFFSET EQU 64 ; ¡COMPLETAR!
PARTICLES_POS_OFFSET      EQU 72 ; ¡COMPLETAR!
PARTICLES_COLOR_OFFSET    EQU 80 ; ¡COMPLETAR!
PARTICLES_SIZE_OFFSET     EQU 88 ; ¡COMPLETAR!
PARTICLES_VEL_OFFSET      EQU 96 ; ¡COMPLETAR!

section .rodata

; La descripción de lo hecho y lo por completar de la implementación en C del
; TP.
global ej_asm
ej_asm:
  .posiciones_hecho: db TRUE
  .tamanios_hecho:   db TRUE
  .colores_hecho:    db TRUE
  .orbitar_hecho:    db FALSE
  ALIGN 8
  .posiciones: dq ej_posiciones_asm
  .tamanios:   dq ej_tamanios_asm
  .colores:    dq ej_colores_asm
  .orbitar:    dq ej_orbitar_asm

; Máscaras y valores que puede ser útil cargar en registros vectoriales.
;
; ¡Agregá otras que veas necesarias!
ALIGN 16
ceros:      dd  0.0,    0.0,     0.0,    0.0
unos:       dd  1.0,    1.0,     1.0,    1.0

section .text

; Actualiza las posiciones de las partículas de acuerdo a la fuerza de
; gravedad y la velocidad de cada una.
;
; Una partícula con posición `p` y velocidad `v` que se encuentra sujeta a
; una fuerza de gravedad `g` observa lo siguiente:
; ```
; p := (p.x + v.x, p.y + v.y)
; v := (v.x + g.x, v.y + g.y)
; ```
;
; void ej_posiciones(emitter_t* emitter, vec2_t* gravedad);
ej_posiciones_asm:
	push rbp
	mov rbp, rsp

	mov rcx, [rdi + PARTICLES_COUNT_OFFSET]
	mov rdx, [rdi + PARTICLES_POS_OFFSET]
	mov r8,  [rdi + PARTICLES_VEL_OFFSET]

	movups  xmm0, [rsi]
    shufps  xmm0, xmm0, 0b00010001

	xor r9, r9

	.loop:
		cmp r9, rcx
		je .fin

        movups  xmm1, [rdx + 8*r9]
		movups  xmm2, [r8 + 8*r9]

		addps   xmm1, xmm2
   		movups  [rdx + 8*r9], xmm1

		addps   xmm2, xmm0
    	movups  [r8 + 8*r9], xmm2

		add r9, 2

		jmp .loop	
	.fin:

	mov rsp, rbp
	pop rbp
	ret

; Actualiza los tamaños de las partículas de acuerdo a la configuración dada.
;
; Una partícula con tamaño `s` y una configuración `(a, b, c)` observa lo
; siguiente:
; ```
; si c <= s:
;   s := s * a - b
; sino:
;   s := s - b
; ```
;
; void ej_tamanios(emitter_t* emitter, float a, float b, float c);
ej_tamanios_asm:
	push rbp
	mov rbp, rsp

	mov r8, [rdi + PARTICLES_COUNT_OFFSET]
	mov r10, [rdi + PARTICLES_SIZE_OFFSET]

	shufps xmm0, xmm0, 0b00000000

	shufps xmm1, xmm1, 0b00000000

	shufps xmm2, xmm2, 0b00000000



	xor r9, r9
.loop:
	cmp r9, r8
	je .fin

	movups xmm3, [r10 + 4*r9]	
	movaps xmm4, xmm3
	movaps xmm5, xmm3

	mulps xmm4, xmm0
	subps xmm4, xmm1

	subps xmm5, xmm1

	cmpnltps xmm3, xmm2

	vblendvps xmm5, xmm5, xmm4, xmm3
	
	movups [r10 + 4*r9], xmm5

	add r9, 4
	jmp .loop

.fin:
	mov rsp, rbp
	pop rbp
	ret

; Actualiza los colores de las partículas de acuerdo al delta de color
; proporcionado.
;
; Una partícula con color `(R, G, B, A)` ante un delta `(dR, dG, dB, dA)`
; observa el siguiente cambio:
; ```
; R = R - dR
; G = G - dG
; B = B - dB
; A = A - dA
; si R < 0:
;   R = 0
; si G < 0:
;   G = 0
; si B < 0:
;   B = 0
; si A < 0:
;   A = 0
; ```
;
; void ej_colores(emitter_t* emitter, SDL_Color a_restar);
ej_colores_asm:
	push rbp
	mov rbp, rsp

	mov r8, [rdi + PARTICLES_COUNT_OFFSET]
	mov r10, [rdi + PARTICLES_COLOR_OFFSET]

	movd xmm1, esi
	shufps xmm1, xmm1, 0b00000000

	xor r9, r9
.loop:
	cmp r9, r8
	je .fin

	movups xmm0, [r10 + 4*r9]
	psubusb xmm0, xmm1

	movups [r10 + 4*r9], xmm0

	add r9, 4
	jmp .loop

.fin:
	mov rsp, rbp
	pop rbp
	ret

; Calcula un campo de fuerza y lo aplica a cada una de las partículas,
; haciendo que tracen órbitas.
;
; La implementación ya está dada y se tiene en el enunciado una versión más
; "matemática" en caso de que sea de ayuda.
;
; El ejercicio es implementar una versión del código de ejemplo que utilice
; SIMD en lugar de operaciones escalares.
;
; void ej_orbitar(emitter_t* emitter, vec2_t* start, vec2_t* end, float r);
ej_orbitar_asm:
	ret
