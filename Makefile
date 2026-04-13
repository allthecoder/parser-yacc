all: parser

parser: lex.yy.c parser.tab.c
	cc lex.yy.c parser.tab.c -o parser

lex.yy.c: lalg.lex parser.tab.h
	flex lalg.lex

parser.tab.c parser.tab.h: parser.y
	bison -d parser.y

clean:
	rm -f lex.yy.c parser.tab.c parser.tab.h parser