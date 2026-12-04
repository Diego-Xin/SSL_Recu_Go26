# Analizador de declaraciones de variables en Go (TP Recuperatorio SSL)

Analizador lexico, sintactico y semantico (Flex + Bison, en C) para un subconjunto
minimo de Go: declaraciones de variables enteras, con o sin asignacion de una
constante entera decimal.

```go
var x int = 25
var abc int
```

## Requisitos
`gcc`, `make`, `flex` y `bison`. En Windows: MinGW o MSYS2 (se usa una terminal con `sh`, ej. MSYS2 o Git Bash).

## Construir el ejecutable
```
make
```
Genera `analizador` (Linux/Mac) o `analizador.exe` (Windows).

## Testear
```
make test
```
Corre los archivos de `tests/` y muestra el resultado esperado de cada uno.

Para correr un archivo puntual:
```
./analizador tests/test01.go        # Linux/Mac
./analizador.exe tests/test01.go    # Windows
```

## Limpiar
```
make clean
```

## Tests
| Archivo | Caso | Resultado esperado |
|---|---|---|
| test01.go | definiciones varias | valido |
| test02.go | doble declaracion de `x` | error semantico (3:5) |
| test03.go | caracter `$` | error lexico (2:15) |
| test04.go | `var z = 5` (falta tipo) | error sintactico (2:7) |
| test05.go | `12abc` | error lexico (2:13) |
| test06.go | archivo vacio | valido |
| test07.go | varias declaraciones validas (con `0`, `_b2`, espacios y tabs) | valido |
| test08.go | `var x int =` (falta el numero) | error sintactico (fin de archivo) |
| test09.go | `var int int` | error sintactico (1:5) |
| test10.go | `x int = 5` (falta `var`) | error sintactico (1:1) |

## Estructura
- `scanner.l`: analizador lexico (Flex).
- `parser.y`: gramatica, validacion semantica y manejo de errores sintacticos (Bison).
- `symtab.c/.h`: tabla de simbolos (lista enlazada).
- `main.c`: lee el parametro, abre el archivo y llama a `yyparse()`.

## Manejo de errores
Ante el primer error (lexico, sintactico o semantico) se imprime un mensaje con
linea:columna por `stderr` y el programa termina con codigo 1.
Si no hay errores se imprime que el archivo es valido y se termina con codigo 0.
