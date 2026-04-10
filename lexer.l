%{
#include "parser.tab.h"
#include <stdlib.h>
#include <string.h>
%}

%%

[ \t\r\n]+          { }
"//".*              { }

"if"                { return IF; }
"else"              { return ELSE; }
"while"             { return WHILE; }
"for"               { return FOR; }
"do"                { return DO; }
"switch"            { return SWITCH; }
"case"              { return CASE; }
"default"           { return DEFAULT; }
"break"             { return BREAK; }
"print"             { return PRINT; }
"sin"               { return SIN; }
"cos"               { return COS; }
"tan"               { return TAN; }
"sqrt"              { return SQRT; }
"log"               { return LOG; }
"abs"               { return ABS; }

[0-9]+\.[0-9]+      { yylval.dval = atof(yytext); return NUMBER; }
[0-9]+              { yylval.dval = atof(yytext); return NUMBER; }

[a-zA-Z_][a-zA-Z0-9_]*  { yylval.sval = strdup(yytext); return ID; }

"+"                 { return PLUS; }
"-"                 { return MINUS; }
"*"                 { return TIMES; }
"/"                 { return DIVIDE; }
"^"                 { return POWER; }
"%"                 { return MOD; }
"=="                { return EQ; }
"!="                { return NEQ; }
">="                { return GEQ; }
"<="                { return LEQ; }
">"                 { return GT; }
"<"                 { return LT; }
"&&"                { return AND; }
"||"                { return OR; }
"!"                 { return NOT; }
"="                 { return ASSIGN; }
";"                 { return SEMICOLON; }
":"                 { return COLON; }
","                 { return COMMA; }
"("                 { return LPAREN; }
")"                 { return RPAREN; }
"{"                 { return LBRACE; }
"}"                 { return RBRACE; }

.                   { printf("Unknown: %s\n", yytext); }

%%

int yywrap() { return 1; }
