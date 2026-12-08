%{
#include <cstdlib>
#define YYSTYPE long long
#include "calc.tab.hh"
extern int srcMask;
#define NUM(v, i) { yylval = (v); srcMask |= 1 << (i); return NUMBER; }
%}
%option noyywrap
%%
0[xX][0-9A-Fa-f]+   NUM(strtoll(yytext, 0, 16), 3)
0[bB][01]+          NUM(strtoll(yytext + 2, 0, 2), 1)
0[oO][0-7]+         NUM(strtoll(yytext + 2, 0, 8), 2)
[0-9]+              NUM(atoll(yytext), 0)
"bin"               { return BIN; }
"oct"               { return OCT; }
"hex"               { return HEX; }
"dec"               { return DEC; }
[ \t]+              ;
\n                  { return 0; }
"+"                 { return PLUS; }
"-"                 { return MINUS; }
"*"                 { return MUL; }
"/"                 { return DIV; }
"("                 { return LPAREN; }
")"                 { return RPAREN; }
.                   { return yytext[0]; }
%%
