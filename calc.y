%{
#include <cstdio>
#include <cstdlib>
#define YYSTYPE long long
int yylex(void);
void yyerror(const char *s);

long long result;
int outBase = 0;
int srcMask = 0, opMask = 0;
const char *sysName[] = {"Decimal", "Binary", "Octal", "Hexadecimal"};
int sysIndex(int base) { return base == 2 ? 1 : base == 8 ? 2 : base == 16 ? 3 : 0; }

void printBase(long long n, int base) {
  char s[70]; int i = 0;
  unsigned long long u = n < 0 ? -n : n;
  do { s[i++] = "0123456789ABCDEF"[u % base]; u /= base; } while (u);
  if (n < 0) putchar('-');
  while (i--) putchar(s[i]);
}
%}

%token NUMBER
%token PLUS MINUS MUL DIV LPAREN RPAREN
%token BIN OCT HEX DEC
%left PLUS MINUS
%left MUL DIV
%right UMINUS

%%
program:
    expr       { result = $1; }
  | BIN expr   { result = $2; outBase = 2; }
  | OCT expr   { result = $2; outBase = 8; }
  | HEX expr   { result = $2; outBase = 16; }
  | DEC expr   { result = $2; outBase = 10; }
  ;

expr:
    expr PLUS expr   { opMask |= 1; $$ = $1 + $3; }
  | expr MINUS expr  { opMask |= 2; $$ = $1 - $3; }
  | expr MUL expr    { opMask |= 4; $$ = $1 * $3; }
  | expr DIV expr    { opMask |= 8;
                       if ($3 == 0) { printf("Math Error : division by zero\n"); YYABORT; }
                       $$ = $1 / $3; }
  | MINUS expr %prec UMINUS { opMask |= 16; $$ = -$2; }
  | LPAREN expr RPAREN { $$ = $2; }
  | NUMBER           { $$ = $1; }
  ;
%%
void yyerror(const char *s) {
  printf("Syntax Error : %s\n", s);
}

int main(void) {
  printf("Enter a number or operation :\n");
  if (yyparse() != 0) return 0;

  printf("Syntax Analysis Successful. Result = ");
  if (outBase == 0) printf("%lld\n", result);
  else {
    printBase(result, outBase);
    printf(" (%s)\n", outBase == 2 ? "BIN" : outBase == 8 ? "OCT" : outBase == 16 ? "HEX" : "DEC");
  }

  if (opMask) {
    const char *name[] = {"Addition", "Subtraction", "Multiplication", "Division", "Negation"};
    printf("Arithmetic Operation : ");
    for (int i = 0, first = 1; i < 5; i++)
      if (opMask & (1 << i)) { printf("%s%s", first ? "" : ", ", name[i]); first = 0; }
    printf("\n");
  }

  if (outBase != 0 || (srcMask & ~1)) {
    int n = 0, idx[4];
    for (int i = 0; i < 4; i++) if (srcMask & (1 << i)) idx[n++] = i;
    printf("Number System Operation : ");
    for (int i = 0; i < n; i++)
      printf("%s%s", i == 0 ? "" : (i == n - 1 ? " and " : ", "), sysName[idx[i]]);
    printf(" to %s Conversion\n", sysName[sysIndex(outBase)]);
  }
  return 0;
}
