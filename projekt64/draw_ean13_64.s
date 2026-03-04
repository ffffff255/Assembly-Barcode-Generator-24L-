	USE64
	default rel
	section	.text
	global	draw_ean13
draw_ean13:	; void draw_ean13(void *img, unsigned int stride, unsigned int height, unsigned int modwidth, char *digits)
; prologue:
	push	rbx
	push	r12
	push	r13
	push	r14
; body:
; rdi - dst ptr (file pixel data array) [64 bits]
; rsi - stride [32 bits]
; rdx - height [32 bits]
; rcx - modwidth [32 bits]
; r8 - src ptr (digits) [64 bits]
; initial register setting:
	xor	ebx, ebx	; set ebx to 0
; draw start marker (101):
	call	black
	lea	rdi, [rdi+2*rcx]	; white bar
	call	black
	add	rdi, rcx
; determine encoding sequence of digits 2-7 based on the first digit:
	mov	bl, [r8]	; get first digit
	inc	r8	; src++
	add	bl, -'0'	; char to int (ebx is now equal to the appropriate data offset)
	mov	r9b, [f_dig+ebx]	; r9b - L/G encoding sequence (padding: 0b......11)
; digit encoding loop (first half):
encode1:
	mov	bl, [r8]	; get digit
	inc	r8	; src++
	add	bl, -'0'	; char to int
	shl	bl, 1	; bl *= 2
	shl	r9b, 1	; get L/G sequence value in carry and shift for the next one
	jc	G_skip	; keep G encoding if carry==1
	inc	bl	; offset to L encoding
G_skip:	mov	r10b, [code+ebx]	; r10b - digit encoding
; inner digit-drawing loop:
draw1:
	shl	r10b, 1	; get encoding module in carry, shift for next
	jnc	white1	; skip drawing black pixels if carry==0
	call	black
white1:	add	rdi, rcx	; dst += modwidth
	cmp	r10b, 0b10000000
	jne	draw1	; loop if end of encoding (padding) not reached
; end of inner loop
	cmp	r9b, 0b11000000
	jne	encode1	; loop if end of sequence not reached
; end of first encoding loop
; draw center marker (01010):
	add	rdi, rcx	; white bar
	call	black
	lea	rdi, [rdi+2*rcx]	; white bar
	call	black
	lea	rdi, [rdi+2*rcx]	; white bar
; digit encoding loop (second half):
	mov	r9b, 6	; r9b - counter
encode2:
	mov	bl, [r8]
	inc	r8
	add	bl, -'0'
	mov	r10b, [R_code+ebx]	; r10b - R digit encoding
; inner digit-drawing loop:
draw2:
	shl	r10b, 1
	jnc	white2
	call	black
white2:	add	rdi, rcx
	cmp	r10b, 0b10000000
	jne	draw2
; end of inner loop
	dec	r9b
	jnz	encode2	; loop if remaining digits
; end of second encoding loop
; draw end marker (101):
	call	black
	lea	rdi, [rdi+2*rcx]	; white bar
	call	black
	xor	eax, eax	; return 0
; epilogue:
	pop	r14
	pop	r13
	pop	r12
	pop	rbx
	ret

black:	; draw black bar
; stride in rsi
	mov	r11d, edx	; height counter
	mov	r12, rdi	; vertically incremented dst ptr
height_loop:
	mov	r13d, ecx	; modwidth ctr
	mov	r14, r12	; horizontally incremented dst ptr
width_loop:
	mov	byte [r14], 0xfc	; put black pixel in [dst]
	inc	r14	; dst++
	dec	r13d	; width ctr--
	jnz	width_loop	; loop if width ctr!=0
; end of width loop
	add	r12, rsi	; dst += stride
	dec	r11d	; height ctr--
	jnz	height_loop	; loop if height ctr!=0
; end of height loop
	ret

section	.rodata	align=1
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
