/* symtab.h - Tabla de simbolos minima (lista enlazada) */
#ifndef SYMTAB_H
#define SYMTAB_H

/* representaría una variable declarada? */
typedef struct Simbolo {
    char *nombre;              /* nombre de la variable (memoria dinamica) */
    int linea;                 /* donde se declara (para el mensaje de error) */
    int columna;
    struct Simbolo *siguiente; /* proximo nodo de la lista (NULL si es el ultimo) */
} Simbolo;

/* Devuelve el simbolo con ese nombre, o NULL si no existe. */
Simbolo *ts_buscar(const char *nombre);

/* Agregamos simbolo nuevo al principio de la lista. */
void ts_insertar(const char *nombre, int linea, int columna);

/* Liberamos la memoria de la tabla. */
void ts_liberar(void);

/* Hace una copia de la cadena en memoria nueva (como strdup, pero estandar) 
strdup no forma parte de C80/99 ? */
char *duplicar_cadena(const char *origen);

#endif
