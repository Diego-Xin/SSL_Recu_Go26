# Makefile - funciona en Linux/Mac y en Windows (MinGW/MSYS2/Git Bash)

ifeq ($(OS),Windows_NT)
    EXE = .exe
else
    EXE =
endif

CC      = gcc
CFLAGS  = -Wall
TARGET  = analizador$(EXE)

all: $(TARGET)

# Bison genera parser.tab.c y parser.tab.h (-d = generar el .h con los tokens)
parser.tab.h: parser.tab.c
parser.tab.c: parser.y
	bison -d parser.y

# Flex genera lex.yy.c (necesita parser.tab.h para conocer los tokens)
lex.yy.c: scanner.l parser.tab.h
	flex scanner.l

$(TARGET): lex.yy.c parser.tab.c symtab.c main.c
	$(CC) $(CFLAGS) -o $(TARGET) lex.yy.c parser.tab.c symtab.c main.c

# Ejecuta todos los tests. El "-" delante hace que make siga aunque el programa
# termine con error (en los tests de error eso es lo ESPERADO).
test: $(TARGET)
	@echo "=== test01 (esperado: valido) ==="
	-./$(TARGET) tests/test01.go
	@echo "=== test02 (esperado: error semantico, doble declaracion) ==="
	-./$(TARGET) tests/test02.go
	@echo "=== test03 (esperado: error lexico, caracter no reconocido) ==="
	-./$(TARGET) tests/test03.go
	@echo "=== test04 (esperado: error sintactico, falta el tipo) ==="
	-./$(TARGET) tests/test04.go
	@echo "=== test05 (esperado: error lexico, constante mal formada) ==="
	-./$(TARGET) tests/test05.go
	@echo "=== test06 (esperado: valido, archivo vacio) ==="
	-./$(TARGET) tests/test06.go
	@echo "=== test07 (esperado: valido, varias declaraciones) ==="
	-./$(TARGET) tests/test07.go
	@echo "=== test08 (esperado: error sintactico, falta el numero) ==="
	-./$(TARGET) tests/test08.go
	@echo "=== test09 (esperado: error sintactico, palabra reservada como nombre) ==="
	-./$(TARGET) tests/test09.go
	@echo "=== test10 (esperado: error sintactico, falta var) ==="
	-./$(TARGET) tests/test10.go

clean:
	$(RM) lex.yy.c parser.tab.c parser.tab.h $(TARGET)

.PHONY: all test clean
