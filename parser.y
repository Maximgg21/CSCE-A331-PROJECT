%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>

#define TABLE_SIZE 100

typedef struct {
    char   name[64];
    double value;
} Symbol;

Symbol symtable[TABLE_SIZE];
int    sym_count = 0;

double get_var(const char *name) {
    int i;
    for (i = 0; i < sym_count; i++)
        if (strcmp(symtable[i].name, name) == 0)
            return symtable[i].value;
    printf("Error: variable '%s' not found\n", name);
    return 0;
}

void set_var(const char *name, double val) {
    int i;
    for (i = 0; i < sym_count; i++) {
        if (strcmp(symtable[i].name, name) == 0) {
            symtable[i].value = val;
            return;
        }
    }
    strncpy(symtable[sym_count].name, name, 63);
    symtable[sym_count].value = val;
    sym_count++;
}

void yyerror(const char *s) { fprintf(stderr, "Error: %s\n", s); }
int  yylex(void);
%}

%union {
    double  dval;
    char   *sval;
}

%token <dval> NUMBER
%token <sval> ID
%token PLUS MINUS TIMES DIVIDE POWER MOD
%token EQ NEQ GEQ LEQ GT LT
%token AND OR NOT
%token ASSIGN SEMICOLON COLON COMMA
%token LPAREN RPAREN LBRACE RBRACE
%token IF ELSE WHILE FOR DO
%token SWITCH CASE DEFAULT BREAK PRINT
%token SIN COS TAN SQRT LOG ABS

%type <dval> expr condition

%left OR
%left AND
%right NOT
%left LT GT LEQ GEQ EQ NEQ
%left PLUS MINUS
%left TIMES DIVIDE MOD
%right POWER
%right UMINUS

%%

program
    : /* empty */
    | program statement
    ;

statement
    : assignment    SEMICOLON
    | print_stmt    SEMICOLON
    | if_stmt
    | while_stmt
    | do_while_stmt SEMICOLON
    | for_stmt
    | switch_stmt
    | SEMICOLON
    ;

block
    : LBRACE program RBRACE
    | statement
    ;

assignment
    : ID ASSIGN expr        { set_var($1, $3); free($1); }
    ;

print_stmt
    : PRINT LPAREN expr RPAREN  { printf("%.6g\n", $3); }
    ;

expr
    : expr PLUS   expr          { $$ = $1 + $3; }
    | expr MINUS  expr          { $$ = $1 - $3; }
    | expr TIMES  expr          { $$ = $1 * $3; }
    | expr DIVIDE expr          { if ($3 == 0) { printf("Error: division by zero\n"); $$ = 0; }
                                  else $$ = $1 / $3; }
    | expr MOD    expr          { $$ = fmod($1, $3); }
    | expr POWER  expr          { $$ = pow($1, $3); }
    | MINUS expr %prec UMINUS   { $$ = -$2; }
    | LPAREN expr RPAREN        { $$ = $2; }
    | NUMBER                    { $$ = $1; }
    | ID                        { $$ = get_var($1); free($1); }
    | SIN  LPAREN expr RPAREN   { $$ = sin($3); }
    | COS  LPAREN expr RPAREN   { $$ = cos($3); }
    | TAN  LPAREN expr RPAREN   { $$ = tan($3); }
    | SQRT LPAREN expr RPAREN   { if ($3 < 0) { printf("Error: sqrt of negative\n"); $$ = 0; }
                                  else $$ = sqrt($3); }
    | LOG  LPAREN expr RPAREN   { if ($3 <= 0) { printf("Error: log of non-positive\n"); $$ = 0; }
                                  else $$ = log($3); }
    | ABS  LPAREN expr RPAREN   { $$ = fabs($3); }
    ;

condition
    : expr EQ  expr             { $$ = ($1 == $3); }
    | expr NEQ expr             { $$ = ($1 != $3); }
    | expr GT  expr             { $$ = ($1 >  $3); }
    | expr LT  expr             { $$ = ($1 <  $3); }
    | expr GEQ expr             { $$ = ($1 >= $3); }
    | expr LEQ expr             { $$ = ($1 <= $3); }
    | condition AND condition   { $$ = ($1 && $3); }
    | condition OR  condition   { $$ = ($1 || $3); }
    | NOT condition             { $$ = !$2; }
    | LPAREN condition RPAREN   { $$ = $2; }
    ;

if_stmt
    : IF LPAREN condition RPAREN block
    | IF LPAREN condition RPAREN block ELSE block
    ;

while_stmt
    : WHILE LPAREN condition RPAREN block
    ;

do_while_stmt
    : DO block WHILE LPAREN condition RPAREN
    ;

for_stmt
    : FOR LPAREN assignment SEMICOLON condition SEMICOLON assignment RPAREN block
    ;

switch_stmt
    : SWITCH LPAREN expr RPAREN LBRACE case_list RBRACE
    ;

case_list
    : /* empty */
    | case_list case_item
    ;

case_item
    : CASE NUMBER COLON program BREAK SEMICOLON
    | DEFAULT     COLON program
    ;

%%

int main(void) {
    printf("Mini Compiler ready.\n");
    yyparse();
    return 0;
}
