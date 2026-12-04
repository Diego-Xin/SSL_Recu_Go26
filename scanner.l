/* scanner.l - Analizador lexico (Flex) */

%{
#include <stdio.h>
#include <stdlib.h>
#include "symtab.h"
#include "parser.tab.h"   /* generado por Bison: define VAR, TIPO_INT, ID, NUM, yylval, yylloc */

/* Posicion actual dentro del archivo, para poder informar errores. */
static int linea_actual = 1;
static int columna_actual = 1;

/* Flex ejecuta YY_USER_ACTION ANTES de la accion de cada regla.
   Aca guardo donde empieza el token (para Bison, via yylloc) y avanzo la columna
   tantos caracteres como mida el texto reconocido (yyleng). */
#define YY_USER_ACTION \
    yylloc.first_line = linea_actual; \
    yylloc.first_column = columna_actual; \
    columna_actual += yyleng;
%}
/* La barra al final de cada línea sirve para que la macro siga en la línea siguiente. */
%option noyywrap nounput noinput
/* noyywrap le dice a Flex que no pida "otro archivo" al terminar el primero. Es obligatorio? */
/* Definiciones con nombre para que las reglas sean legibles */
LETRA     [a-zA-Z_]
DIGITO    [0-9]
DECIMAL   0|[1-9]{DIGITO}*

/* Ahora las REGLAS. Cada regla tiene la forma patrón { acción }. */
%%

"var"                          { return VAR; }
"int"                          { return TIPO_INT; }
"="                            { return '='; }

{DECIMAL}                      { yylval.numero = atoi(yytext); return NUM; }

{LETRA}({LETRA}|{DIGITO})*     { yylval.texto = duplicar_cadena(yytext); return ID; }

[ \t\r]+                       { /* espacios: se ignoran */ }
\n                             { linea_actual++; columna_actual = 1; }

 /* Error lexico: empieza con digito pero NO es un decimal valido (123abc, 007).
    Gana a {DECIMAL} cuando es mas larga (Flex elige el match mas largo). */
{DIGITO}({LETRA}|{DIGITO})*    {
    fprintf(stderr, "Error lexico en %d:%d: constante o identificador mal formado '%s'\n",
            yylloc.first_line, yylloc.first_column, yytext);
    exit(1);
}

 /* Cualquier otro caracter no reconocido. Por último, '.' matchea cualquier caracter. */
.                              {
    fprintf(stderr, "Error lexico en %d:%d: caracter no reconocido '%s'\n",
            yylloc.first_line, yylloc.first_column, yytext);
    exit(1);
}

%%
