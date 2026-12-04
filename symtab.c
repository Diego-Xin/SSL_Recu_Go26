/* symtab.c - Implementacion de la tabla de simbolos */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "symtab.h"

/* Puntero al primer nodo de la lista. NULL = tabla vacia.
   'static' = solo visible dentro de este archivo. */
static Simbolo *cabeza = NULL;

char *duplicar_cadena(const char *origen) {
    /* +1 por el '\0' que termina toda cadena en C */
    char *copia = malloc(strlen(origen) + 1);
    if (copia == NULL) {
        fprintf(stderr, "Error: sin memoria\n");
        exit(1);
    }
    strcpy(copia, origen);
    return copia;
}

Simbolo *ts_buscar(const char *nombre) {
    Simbolo *actual = cabeza;
    while (actual != NULL) {     /* recorro nodo por nodo */
        if (strcmp(actual->nombre, nombre) == 0) /* strcmp devuelve 0 si son iguales */
            return actual;
        actual = actual->siguiente;
    }
    return NULL;   /* llegue al final sin encontrarlo */
}

void ts_insertar(const char *nombre, int linea, int columna) {
    Simbolo *nuevo = malloc(sizeof(Simbolo));   /* reservo memoria para el nodo */
    if (nuevo == NULL) {
        fprintf(stderr, "Error: sin memoria\n");
        exit(1);
    }
    nuevo->nombre = duplicar_cadena(nombre);    /* copia propia del nombre */
    nuevo->linea = linea;
    nuevo->columna = columna;
    nuevo->siguiente = cabeza;  /* el nuevo apunta al que era primero */
    cabeza = nuevo;   /* ahora el nuevo es el primero */
}

void ts_liberar(void) {
    Simbolo *actual = cabeza;
    while (actual != NULL) {
        Simbolo *proximo = actual->siguiente;   /* guardo el proximo ANTES de liberar */
        free(actual->nombre);
        free(actual);
        actual = proximo;
    }
    cabeza = NULL;
}
