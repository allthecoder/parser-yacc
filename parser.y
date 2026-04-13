%{
/*
 * Analisador Sintático para LALG
 * Implementa tratamento de erros com modo pânico
 */

#include <stdio.h>
#include <stdlib.h>

int yylex();
int yyerror(const char *s);

extern int linha;
extern void inicializar_tabela_hash();
%}

%define parse.error verbose

%token ID NUM_INT NUM_REAL
%token PROGRAM VAR BEGIN_T END_T INTEGER REAL
%token IF THEN ELSE WHILE DO READ WRITE FOR TO
%token ATRIBUICAO RELOP ADDOP MULOP
%token PONTO_VIRGULA VIRGULA DOIS_PONTOS PONTO
%token ABRE_PAR FECHA_PAR

%%

programa:
    PROGRAM ID PONTO_VIRGULA corpo PONTO
;

corpo:
    dc BEGIN_T comandos END_T
;

dc:
    dc_v
;

dc_v:
      /* vazio */
    | VAR variaveis DOIS_PONTOS tipo_var PONTO_VIRGULA dc_v
;

tipo_var:
      REAL
    | INTEGER
;

variaveis:
    ID mais_var
;

mais_var:
      /* vazio */
    | VIRGULA variaveis
;

comandos:
      /* vazio */
    | comandos cmd PONTO_VIRGULA
    | comandos cmd error {
          printf("[Erro Sintatico] Linha %d: esperado ';'\n", linha);
          yyerrok;
      }
    | comandos error PONTO_VIRGULA {
          printf("[Erro Sintatico] Linha %d: recuperado ate ';'\n", linha);
          yyerrok;
      }
;

cmd:
      READ ABRE_PAR variaveis FECHA_PAR
    | WRITE ABRE_PAR variaveis FECHA_PAR
    | WHILE ABRE_PAR condicao FECHA_PAR DO cmd
    | IF condicao THEN cmd pfalsa
    | ID ATRIBUICAO expressao
    | BEGIN_T comandos END_T
    | FOR ID ATRIBUICAO expressao TO expressao DO cmd
    | error {
          printf("[Erro Sintatico] Linha %d: comando invalido\n", linha);
          yyerrok;
      }
;

pfalsa:
      /* vazio */
    | ELSE cmd
;

condicao:
      expressao RELOP expressao
    | error {
          printf("[Erro Sintatico] Linha %d: condicao invalida\n", linha);
          yyerrok;
      }
;

expressao:
    termo outros_termos
;

outros_termos:
      /* vazio */
    | ADDOP termo outros_termos
;

termo:
    fator mais_fatores
;

mais_fatores:
      /* vazio */
    | MULOP fator mais_fatores
;

fator:
      ID
    | numero
    | ABRE_PAR expressao FECHA_PAR
    | ABRE_PAR error FECHA_PAR {
          printf("[Erro Sintatico] Linha %d: erro em parenteses\n", linha);
          yyerrok;
      }
;

numero:
      NUM_INT
    | NUM_REAL
;

%%

/* Erros tratados manualmente */
int yyerror(const char *s) {
    return 0;
}

int main() {
    inicializar_tabela_hash();

    printf("=== Analise Sintatica Iniciada ===\n");

    yyparse();

    printf("=== Analise Finalizada ===\n");

    return 0;
}