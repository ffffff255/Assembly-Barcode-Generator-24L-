EXEFILE = draw_ean13_64
OBJECTS = main.o draw_ean13_64.o
CCFMT = -m64 -no-pie
NASMFMT = -f elf64
CCOPT =
NASMOPT = -w+all

.c.o:
	cc $(CCFMT) $(CCOPT) -c $<

.s.o:
	nasm $(NASMFMT) $(NASMOPT) -l $*.lst $<

$(EXEFILE): $(OBJECTS)
	cc $(CCFMT) -o $@ $^
	
clean:
	rm *.o *.lst $(EXEFILE)
