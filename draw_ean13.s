	section	.text
	global	draw_ean13
draw_ean13:	; void draw_ean13(void *img, unsigned int stride, unsigned int height, unsigned int modwidth, char *digits)
; prologue
	push	ebp     ; save caller frame pointer
	mov	ebp, esp        ; set frame pointer
	sub	esp, 12  ; allocate memory for the barcode encoding
	push	ebx
	push	esi
	push	edi
; body
; [ebp+8] - dst ptr (file)
; [ebp+12] - stride
; [ebp+16] - height
; [ebp+20] - modwidth
; [ebp+24] - src ptr (digits)
	mov	esi, [ebp+24]	; src ptr (digits)
	lea	edi, [ebp-12]	; dst ptr (local encoding variables)
first_digit:
	cmp	byte [esi], '9'
	je	first9
	cmp	byte [esi], '8'
	je	first8
	cmp	byte [esi], '7'
	je	first7
	cmp	byte [esi], '6'
	je	first6
	cmp	byte [esi], '5'
	je	first5
	cmp	byte [esi], '4'
	je	first4
	cmp	byte [esi], '3'
	je	first3
	cmp	byte [esi], '2'
	je	first2
	cmp	byte [esi], '1'
	je	first1
first0:	; LLLLLL
	inc	esi
	call	L_code
	inc	esi
	inc	edi
	call	L_code
	inc	esi
	inc	edi
	call	L_code
	inc	esi
	inc	edi
	call	L_code
	inc	esi
	inc	edi
	call	L_code
	inc	esi
	inc	edi
	call	L_code
	inc	esi
	inc	edi
	jmp	encode_R
first1:	; LLGLGG
	inc	esi
	call	L_code
	inc	esi
	inc	edi
	call	L_code
	inc	esi
	inc	edi
	call	G_code
	inc	esi
	inc	edi
	call	L_code
	inc	esi
	inc	edi
	call	G_code
	inc	esi
	inc	edi
	call	G_code
	inc	esi
	inc	edi
	jmp	encode_R
first2:	; LLGGLG
	inc	esi
	call	L_code
	inc	esi
	inc	edi
	call	L_code
	inc	esi
	inc	edi
	call	G_code
	inc	esi
	inc	edi
	call	G_code
	inc	esi
	inc	edi
	call	L_code
	inc	esi
	inc	edi
	call	G_code
	inc	esi
	inc	edi
	jmp	encode_R
first3:	; LLGGGL
	inc	esi
	call	L_code
	inc	esi
	inc	edi
	call	L_code
	inc	esi
	inc	edi
	call	G_code
	inc	esi
	inc	edi
	call	G_code
	inc	esi
	inc	edi
	call	G_code
	inc	esi
	inc	edi
	call	L_code
	inc	esi
	inc	edi
	jmp	encode_R
first4:	; LGLLGG
	inc	esi
	call	L_code
	inc	esi
	inc	edi
	call	G_code
	inc	esi
	inc	edi
	call	L_code
	inc	esi
	inc	edi
	call	L_code
	inc	esi
	inc	edi
	call	G_code
	inc	esi
	inc	edi
	call	G_code
	inc	esi
	inc	edi
	jmp	encode_R
first5:	; LGGLLG
	inc	esi
	call	L_code
	inc	esi
	inc	edi
	call	G_code
	inc	esi
	inc	edi
	call	G_code
	inc	esi
	inc	edi
	call	L_code
	inc	esi
	inc	edi
	call	L_code
	inc	esi
	inc	edi
	call	G_code
	inc	esi
	inc	edi
	jmp	encode_R
first6:	; LGGGLL
	inc	esi
	call	L_code
	inc	esi
	inc	edi
	call	G_code
	inc	esi
	inc	edi
	call	G_code
	inc	esi
	inc	edi
	call	G_code
	inc	esi
	inc	edi
	call	L_code
	inc	esi
	inc	edi
	call	L_code
	inc	esi
	inc	edi
	jmp	encode_R
first7:	; LGLGLG
	inc	esi
	call	L_code
	inc	esi
	inc	edi
	call	G_code
	inc	esi
	inc	edi
	call	L_code
	inc	esi
	inc	edi
	call	G_code
	inc	esi
	inc	edi
	call	L_code
	inc	esi
	inc	edi
	call	G_code
	inc	esi
	inc	edi
	jmp	encode_R
first8:	; LGLGGL
	inc	esi
	call	L_code
	inc	esi
	inc	edi
	call	G_code
	inc	esi
	inc	edi
	call	L_code
	inc	esi
	inc	edi
	call	G_code
	inc	esi
	inc	edi
	call	G_code
	inc	esi
	inc	edi
	call	L_code
	inc	esi
	inc	edi
	jmp	encode_R
first9:	; LGGLGL
	inc	esi
	call	L_code
	inc	esi
	inc	edi
	call	G_code
	inc	esi
	inc	edi
	call	G_code
	inc	esi
	inc	edi
	call	L_code
	inc	esi
	inc	edi
	call	G_code
	inc	esi
	inc	edi
	call	L_code
	inc	esi
	inc	edi
encode_R:
	call	R_code
	inc	esi
	inc	edi
	cmp	edi, ebp
	jne	encode_R	; loop while dst != EBP
; the number is now encoded in the local variables' range [EBP-12, EBP-1]

	mov	edi, [ebp+8]	; dst ptr (file contents)
; draw start marker (black, white, black):
	call	black_bar
	add	edi, [ebp+20]
	add	edi, [ebp+20]	; white bar
	call	black_bar
	add	edi, [ebp+20]
	lea	esi, [ebp-12]	; src ptr (encoded digits)
drawL:
	mov	dh, [esi]	; get digit encoding
	mov	ebx, 7	; ctr: read 7 bits
Ldigit_loop:
	mov	dl, dh	; copy digit encoding
	and	dl, 0b1000000	; get first bit
	jz	skipL	; skip if 0 (white bar)
	call	black_bar
skipL:	add	edi, [ebp+20]
	shl	dh, 1	; shift digit encoding by 1 bit to read the next in next iteration
	dec	ebx	; ctr--
	jnz	Ldigit_loop	; get next bit if unread bits remain
; end of digit loop, entire digit encoding drawn
	inc	esi	; src++
	lea	ebx, [ebp-6]
	cmp	esi, ebx
	jnz	drawL	; draw next digit if unread LH digits remain
; end of drawL loop, first 6 digit encodings drawn
; draw center marker (01010):
	add	edi, [ebp+20]	; white bar
	call	black_bar
	add	edi, [ebp+20]
	add	edi, [ebp+20]	; white bar
	call	black_bar
	add	edi, [ebp+20]
	add	edi, [ebp+20]	; white bar
drawR:
	mov	dh, [esi]
	mov	ebx, 7
Rdigit_loop:
	mov	dl, dh
	and	dl, 0b1000000
	jz	skipR
	call	black_bar
skipR:	add	edi, [ebp+20]
	shl	dh, 1
	dec	ebx
	jnz	Rdigit_loop
	inc	esi
	cmp	esi, ebp
	jne	drawR
; all digits drawn, draw end marker (101):
	call	black_bar
	add	edi, [ebp+20]
	add	edi, [ebp+20]	; white bar
	call	black_bar

; epilogue
	pop	edi
	pop	esi
	pop	ebx
	mov	esp, ebp        ; deallocate local data
	pop	ebp     ; restore caller frame pointer
	ret

L_code:
	cmp	byte [esi], '9'
	je	L_9
	cmp	byte [esi], '8'
	je	L_8
	cmp	byte [esi], '7'
	je	L_7
	cmp	byte [esi], '6'
	je	L_6
	cmp	byte [esi], '5'
	je	L_5
	cmp	byte [esi], '4'
	je	L_4
	cmp	byte [esi], '3'
	je	L_3
	cmp	byte [esi], '2'
	je	L_2
	cmp	byte [esi], '1'
	je	L_1
L_0:	mov	byte [edi], 0b0001101
	ret
L_1:	mov	byte [edi], 0b0011001
	ret
L_2:	mov	byte [edi], 0b0010011
	ret
L_3:	mov	byte [edi], 0b0111101
	ret
L_4:	mov	byte [edi], 0b0100011
	ret
L_5:	mov	byte [edi], 0b0110001
	ret
L_6:	mov	byte [edi], 0b0101111
	ret
L_7:	mov	byte [edi], 0b0111011
	ret
L_8:	mov	byte [edi], 0b0110111
	ret
L_9:	mov	byte [edi], 0b0001011
	ret

G_code:
	cmp	byte [esi], '9'
	je	G_9
	cmp	byte [esi], '8'
	je	G_8
	cmp	byte [esi], '7'
	je	G_7
	cmp	byte [esi], '6'
	je	G_6
	cmp	byte [esi], '5'
	je	G_5
	cmp	byte [esi], '4'
	je	G_4
	cmp	byte [esi], '3'
	je	G_3
	cmp	byte [esi], '2'
	je	G_2
	cmp	byte [esi], '1'
	je	G_1
G_0:	mov	byte [edi], 0b0100111
	ret
G_1:	mov	byte [edi], 0b0110011
	ret
G_2:	mov	byte [edi], 0b0011011
	ret
G_3:	mov	byte [edi], 0b0100001
	ret
G_4:	mov	byte [edi], 0b0011101
	ret
G_5:	mov	byte [edi], 0b0111001
	ret
G_6:	mov	byte [edi], 0b0000101
	ret
G_7:	mov	byte [edi], 0b0010001
	ret
G_8:	mov	byte [edi], 0b0001001
	ret
G_9:	mov	byte [edi], 0b0010111
	ret

R_code:
	cmp	byte [esi], '9'
	je	R_9
	cmp	byte [esi], '8'
	je	R_8
	cmp	byte [esi], '7'
	je	R_7
	cmp	byte [esi], '6'
	je	R_6
	cmp	byte [esi], '5'
	je	R_5
	cmp	byte [esi], '4'
	je	R_4
	cmp	byte [esi], '3'
	je	R_3
	cmp	byte [esi], '2'
	je	R_2
	cmp	byte [esi], '1'
	je	R_1
R_0:	mov	byte [edi], 0b1110010
	ret
R_1:	mov	byte [edi], 0b1100110
	ret
R_2:	mov	byte [edi], 0b1101100
	ret
R_3:	mov	byte [edi], 0b1000010
	ret
R_4:	mov	byte [edi], 0b1011100
	ret
R_5:	mov	byte [edi], 0b1001110
	ret
R_6:	mov	byte [edi], 0b1010000
	ret
R_7:	mov	byte [edi], 0b1000100
	ret
R_8:	mov	byte [edi], 0b1001000
	ret
R_9:	mov	byte [edi], 0b1110100
	ret

black_bar:
	push	edi	; save previous dst ptr
	mov	eax, [ebp+20]	; modwidth ctr
width_loop:
	mov	ecx, [ebp+16]	; height ctr
	push	edi	; save dst ptr between vertical line draws
height_loop:
	mov	byte [edi], 0xfc	; put black pixel in [dst]
	add	edi, [ebp+12]	; dst += stride
	dec	ecx	; height ctr--
	jnz	height_loop	; loop if height ctr != 0
; end of height loop, line drawn vertically
	pop	edi	; restore dst ptr before vertical line draw
	inc	edi	; dst++
	dec	eax	; modwidth ctr--
	jnz	width_loop	; loop if width ctr != 0
; end of width loop, line drawn horizontally & vertically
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
