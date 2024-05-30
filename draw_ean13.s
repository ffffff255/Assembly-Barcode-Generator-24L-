	section	.rodata
f_dig:	db	0b00000011	; first '0': LLLLLL (last 2 bits are padding)
	db	0b00101111	; first '1': LLGLGG
	db	0b00110111	; first '2': LLGGLG
	db	0b00111011	; first '3': LLGGGL
	db	0b01001111	; first '4': LGLLGG
	db	0b01100111	; first '5': LGGLLG
	db	0b01110011	; first '6': LGGGLL
	db	0b01010111	; first '7': LGLGLG
	db	0b01011011	; first '8': LGLGGL
	db	0b01101011	; first '9': LGGLGL
code:	db	0b01001111	; G0 encoding (last bit is padding)
	db	0b00011011	; L0
	db	0b01100111	; G1
	db	0b00110011	; L1
	db	0b00110111	; G2
	db	0b00100111	; L2
	db	0b01000011	; G3
	db	0b01111011	; L3
	db	0b00111011	; G4
	db	0b01000111	; L4
	db	0b01110011	; G5
	db	0b01100011	; L5
	db	0b00001011	; G6
	db	0b01011111	; L6
	db	0b00100011	; G7
	db	0b01110111	; L7
	db	0b00010011	; G8
	db	0b01101111	; L8
	db	0b00101111	; G9
	db	0b00010111	; L9
R_code:	db	0b11100101	; R0
	db	0b11001101	; R1
	db	0b11011001	; R2
	db	0b10000101	; R3
	db	0b10111001	; R4
	db	0b10011101	; R5
	db	0b10100001	; R6
	db	0b10001001	; R7
	db	0b10010001	; R8
	db	0b11101001	; R9

	section	.text
	global	draw_ean13
draw_ean13:	; void draw_ean13(void *img, unsigned int stride, unsigned int height, unsigned int modwidth, char *digits)
; prologue
	push	ebp     ; save caller frame pointer
	mov	ebp, esp        ; set frame pointer
;	sub	esp, 30+2  ; allocate memory for the tables of encoding sequences and code values
	push	ebx
	push	esi
	push	edi
; body
; [ebp+8] - dst ptr (file pixel data array)
; [ebp+12] - stride
; [ebp+16] - height
; [ebp+20] - modwidth
; [ebp+24] - src ptr (digits)
; initial register setting:
	mov	esi, [ebp+24]	; src ptr (digits)
	mov	edi, [ebp+8]	; dst ptr (pixel array)
	mov	eax, [ebp+20]	; modwidth
	xor	ebx, ebx	; set ebx to 0
; draw start marker (101):
	call	black
	add	edi, eax
	add	edi, eax	; white bar
	call	black
	add	edi, eax
; determine encoding sequence of digits 2-7 based on the first digit:
	mov	bl, [esi]	; get first digit
	inc	esi	; src++
	add	bl, -'0'	; char to int (ebx is now equal to the appropriate data offset)
	mov	dh, [f_dig+ebx]	; dh - L/G encoding sequence (padding: 0b......11)
; digit encoding loop (first half):
encode1:
	mov	bl, [esi]	; get digit
	inc	esi	; src++
	add	bl, -'0'	; char to int
	shl	bl, 1	; bl *= 2
	test	dh, dh
	js	G_skip	; keep G encoding if MSb==1
	inc	bl	; offset to L encoding
G_skip:	mov	dl, [code+ebx]	; dl - digit encoding
; inner digit-drawing loop:
draw1:
	test	dl, dl
	jns	white1	; skip drawing black pixels if MSb==0
	call	black
white1:	add	edi, eax	; dst += modwidth
	shl	dl, 1	; get next encoding module
	cmp	dl, 0b10000000
	jne	draw1	; loop if end of encoding (padding) not reached
; end of inner loop
	shl	dh, 1	; get next L/G sequence value
	cmp	dh, 0b11000000
	jne	encode1	; loop if end of sequence not reached
; end of first encoding loop
; draw center marker (01010):
	add	edi, eax	; white bar
	call	black
	add	edi, eax
	add	edi, eax	; white bar
	call	black
	add	edi, eax
	add	edi, eax	; white bar
; digit encoding loop (second half):
	mov	dh, 6	; dh - counter
encode2:
	mov	bl, [esi]
	inc	esi
	add	bl, -'0'
	mov	dl, [R_code+ebx]	; dl - R digit encoding
; inner digit-drawing loop:
draw2:
	test	dl, dl
	jns	white2
	call	black
white2:	add	edi, eax
	shl	dl, 1
	cmp	dl, 0b10000000
	jne	draw2
; end of inner loop
	dec	dh
	jnz	encode2	; loop if remaining digits
; end of second encoding loop
; draw end marker (101):
	call	black
	add	edi, eax
	add	edi, eax	; white bar
	call	black

; epilogue
	pop	edi
	pop	esi
	pop	ebx
	mov	esp, ebp        ; deallocate local data
	pop	ebp     ; restore caller frame pointer
	ret

black:	; draw black bar
	push	edi	; save previous dst ptr
	push	ebx	; save ebx
	push	edx	; save edx
	mov	ebx, [ebp+12]	; stride
	mov	edx, [ebp+16]	; height counter
height_loop:
	push	edi	; save dst ptr before horizontal bar draw
	mov	ecx, eax	; modwidth ctr
width_loop:
	mov	byte [edi], 0xfc	; put black pixel in [dst]
	inc	edi	; dst++
	dec	ecx	; width ctr--
	jnz	width_loop	; loop if width ctr!=0
; end of width loop
	pop	edi	; restore dst ptr from before the width loop
	add	edi, ebx	; dst += stride
	dec	edx	; height ctr--
	jnz	height_loop	; loop if height ctr!=0
; end of height loop
	pop	edx	; restore edx
	pop	ebx	; restore ebx
	pop	edi	; restore previous dst ptr
	ret
	
; wartość funkcji jest zwracana w EAX

; rejestry "bezpieczne": EAX, ECX, EDX
; rejestry zachowywane: EBX, ESI, EDI
; rejestry specjalne: ESP, EBP

; argumenty funkcji są przekazywane w [EBP+8], [EBP+12], [EBP+16], etc.
; zmienne lokalne są zapisywane z wyrównaniem 1-4 (większe niż 4B są wyrównywane do 4)
; alokacja miejsca na zmienne lokalne to najmniejsza możliwa wielokrotność 4

; inclusive upper bound: <=
; exclusive upper bound: <
; wartość X jest w przedziale [a, b) jeśli (unsigned)(X-a) < b-a -- w assembly oznacza to X-a below b-a
; wartość Y nie jest w przedziale [a, c] jesli Y-a above c-a
