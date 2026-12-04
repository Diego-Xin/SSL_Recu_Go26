/* parser.y - Analizador sintactico y semantico (Bison) */
/* Zona 1: definiciones */
%{
#include <stdio.h>
#include <stdlib.h>
#include "symtab.h"

int yylex(void);                       /* la define Flex */
void yyerror(const char *mensaje);     /* la definimos abajo */
static void declarar(char *nombre, int linea, int columna);
%} 
/* Entre %{ y %} va código C que se copia tal cual. */

%locations        /* habilita @1, @2... (linea/columna de cada simbolo) y yylloc */
%error-verbose    /* mensajes de error con "inesperado X, se esperaba Y" (más detalle) */

/* Los tipos de valor que pueden llevar los tokens */
%union {
    int   numero;    /* para NUM */
    char *texto;     /* para ID  */
}

%token VAR TIPO_INT
%token <numero> NUM
%token <texto>  ID

%%

/* Un programa es una secuencia (posiblemente vacia, test 6) de declaraciones. */
programa
    : /* vacio */
    | programa declaracion
    ;

/* var <id> int            o            var <id> int = <numero>
   $2 es el valor del ID, @2 su ubicacion. La accion corre al reconocer TODA la regla. */
declaracion
    : VAR ID TIPO_INT inicializacion
        {
            declarar($2, @2.first_line, @2.first_column);
            free($2);   /* la tabla ya hizo su propia copia del nombre */
        }
    ;

/* Parte opcional: vacia, o "= numero" */
inicializacion
    : /* vacio */
    | '=' NUM
    ;

%%

/* Validacion semantica: no permitir declarar dos veces el mismo nombre. */
static void declarar(char *nombre, int linea, int columna) {
    Simbolo *previo = ts_buscar(nombre);
    if (previo != NULL) {
        fprintf(stderr,
                "Error semantico en %d:%d: la variable '%s' ya fue declarada (primera declaracion en %d:%d)\n",
                linea, columna, nombre, previo->linea, previo->columna);
        exit(1);
    }
    ts_insertar(nombre, linea, columna);
}

/* Bison llama a yyerror cuando los tokens no encajan en la gramatica. */
void yyerror(const char *mensaje) {
    fprintf(stderr, "Error sintactico en %d:%d: %s\n",
            yylloc.first_line, yylloc.first_column, mensaje);
    exit(1);
}
