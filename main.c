/* main.c - Punto de entrada: abre el archivo y lanza el analisis */
#include <stdio.h>
#include <stdlib.h>
#include "symtab.h"

extern FILE *yyin;     /* de donde lee Flex (por defecto stdin?) */
int yyparse(void); /* la genera Bison; llama a yylex() internamente */

int main(int argc, char *argv[]) {
    if (argc != 2) {
        fprintf(stderr, "Uso: %s <archivo.go>\n", argv[0]);
        return 1;
    }

    yyin = fopen(argv[1], "r"); /* Abre el archivo en modo lectura. */
    if (yyin == NULL) {
        perror(argv[1]); /* imprime el motivo (ej: no existe el archivo) */
        return 1;
    }

    atexit(ts_liberar);  /* libera la tabla al terminar, incluso si hay exit(1) */

    int resultado = yyparse();  /* 0 = ok. Los errores ya hacen exit(1) antes */
    fclose(yyin);

    if (resultado != 0)
        return 1;

    printf("El archivo '%s' es valido\n", argv[1]);
    return 0;
}
