CC = gcc
CFLAGS = -w

all: compiler

compiler: lex.yy.c parser.tab.c parser.tab.h
	$(CC) $(CFLAGS) -o compiler lex.yy.c parser.tab.c -lm -lfl

parser.tab.c parser.tab.h: parser.y
	bison -d parser.y

lex.yy.c: lexer.l parser.tab.h
	flex lexer.l

clean:
	rm -f lex.yy.c parser.tab.c parser.tab.h compiler

run:
	./compiler < $(FILE)
