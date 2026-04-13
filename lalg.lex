%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "parser.tab.h"

int linha = 1;
int coluna = 1;

/* ===== TABELA HASH ===== */
#define TAM_TABELA 53

typedef struct nodo {
    char* palavra;
    struct nodo* prox;
} nodo;

nodo* tabela[TAM_TABELA];

unsigned int hash(const char* str) {
    unsigned int h = 0;
    while (*str)
        h = (h * 31 + *str++) % TAM_TABELA;
    return h;
}

void inserir(const char* palavra) {
    unsigned int h = hash(palavra);
    nodo* novo = (nodo*) malloc(sizeof(nodo));
    novo->palavra = strdup(palavra);
    novo->prox = tabela[h];
    tabela[h] = novo;
}

void inicializar_tabela_hash() {
    for (int i = 0; i < TAM_TABELA; i++)
        tabela[i] = NULL;

    inserir("program");
    inserir("var");
    inserir("begin");
    inserir("end");
    inserir("integer");
    inserir("real");
    inserir("if");
    inserir("then");
    inserir("else");
    inserir("while");
    inserir("do");
    inserir("read");
    inserir("write");
    inserir("for");
    inserir("to");
}

void erro(const char* msg) {
    printf("Erro lexico (linha %d, coluna %d): %s -> %s\n", linha, coluna, yytext, msg);
}
%}

%x COMENTARIO

DIGITO  [0-9]
LETRA   [a-zA-Z]
ID      {LETRA}({LETRA}|{DIGITO}|_)*
INT     {DIGITO}+
REAL    {DIGITO}+"."{DIGITO}+

%%

\n              { linha++; coluna = 1; }
[ \t\r]+        { coluna += yyleng; }

"{"             { BEGIN(COMENTARIO); }
<COMENTARIO>"}" { BEGIN(INITIAL); }
<COMENTARIO>\n  { linha++; coluna = 1; }
<COMENTARIO>.   ;
<COMENTARIO><<EOF>> { erro("comentario nao fechado"); }

":="            { coluna += yyleng; return ATRIBUICAO; }
">="|"<="|"<>"|">"|"<"|"=" { coluna += yyleng; return RELOP; }
"+"|"-"         { coluna += yyleng; return ADDOP; }
"*"|"/"         { coluna += yyleng; return MULOP; }

{REAL}          { coluna += yyleng; return NUM_REAL; }
{INT}           { coluna += yyleng; return NUM_INT; }

{ID} {
    coluna += yyleng;

    if (strcmp(yytext, "program") == 0) return PROGRAM;
    if (strcmp(yytext, "var") == 0) return VAR;
    if (strcmp(yytext, "begin") == 0) return BEGIN_T;
    if (strcmp(yytext, "end") == 0) return END_T;
    if (strcmp(yytext, "integer") == 0) return INTEGER;
    if (strcmp(yytext, "real") == 0) return REAL;
    if (strcmp(yytext, "if") == 0) return IF;
    if (strcmp(yytext, "then") == 0) return THEN;
    if (strcmp(yytext, "else") == 0) return ELSE;
    if (strcmp(yytext, "while") == 0) return WHILE;
    if (strcmp(yytext, "do") == 0) return DO;
    if (strcmp(yytext, "read") == 0) return READ;
    if (strcmp(yytext, "write") == 0) return WRITE;
    if (strcmp(yytext, "for") == 0) return FOR;
    if (strcmp(yytext, "to") == 0) return TO;

    return ID;
}

";" { coluna += yyleng; return PONTO_VIRGULA; }
"," { coluna += yyleng; return VIRGULA; }
":" { coluna += yyleng; return DOIS_PONTOS; }
"." { coluna += yyleng; return PONTO; }
"(" { coluna += yyleng; return ABRE_PAR; }
")" { coluna += yyleng; return FECHA_PAR; }

. {
    erro("caractere invalido");
    coluna += yyleng;
}

%%

int yywrap() {
    return 1;
}