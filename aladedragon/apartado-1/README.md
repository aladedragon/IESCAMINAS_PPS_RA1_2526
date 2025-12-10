# Apartado 1 – Aplicación Python de criptografía

## Objetivo
Desarrollar una pequeña aplicación que ilustre conceptos básicos de **ciberseguridad** mediante el **cifrado César**, y proporcionar **cuatro pruebas unitarias** que garanticen su correcto funcionamiento.

## Requisitos previos
- Python 3.8 o superior.
- `pip` para la gestión de paquetes.
- Biblioteca de pruebas `pytest`.

## Instalación

### Clonar el repositorio (ya hecho en pasos anteriores)

    git clone https://github.com/TU_USUARIO/IESCAMINAS_PPS_RA1_2526.git


### Crear un entorno virtual (opcional pero recomendado)
    apt install python3.13-venv
    python -m venv venv
    .\venv\Scripts\activate   # Windows
     source venv/bin/activate  # Linux/macOS

### Instalar pytest

    python -m pip install --upgrade pip
    python -m pip install pytest

## Uso de la aplicación python, Cifrado César en Python

Este proyecto muestra, paso a paso, cómo crear una pequeña aplicación de criptografía con Python y cómo comprobar su correcto funcionamiento mediante tests unitarios. Está pensado para personas que están empezando a programar y a usar entornos de desarrollo.

 - Qué vas a conseguir

    Un script caesar_cipher.py que cifra y descifra textos usando el cifrado César.
    Cuatro pruebas automáticas (test_caesar_cipher.py) que verifican que el programa funciona como se espera.
    Instrucciones para instalar Python, ejecutar el programa y lanzar los tests.

 ### Requisitos previos

 - Python 3.8+	Ejecuta el código.	Descárgalo de
   https://www.python.org/downloads/ e instálalo siguiendo el asistente.

 - pip (gestor de paquetes)	Instala pytest.	Viene incluido con Python;
   verifica con `python -m pip --version`.

 - Editor de texto (por ejemplo VS Code, Sublime, Notepad++)	Para crear  y editar los archivos.	Descárgalo e instálalo si no tienes ninguno.


## Crear una carpeta de trabajo

    

Abre el explorador de archivos. Crea una nueva carpeta, por ejemplo cifrado_cesar. Ábrela con tu editor de texto y crea un nuevo fichero, llámalo por ejemplo  caesar_cipher.py.

## Añadir el código del programa
### caesar_cipher.py

Copia el siguiente contenido en un archivo llamado caesar_cipher.py dentro de la carpeta:


    import string
    
    ALPHABET = string.ascii_uppercase
    
    def _shift_char(ch: str, shift: int) -> str:
        """Desplaza un carácter alfabético según *shift* (ciclo 0‑25)."""
        if ch.upper() not in ALPHABET:
            return ch
        idx = ALPHABET.index(ch.upper())
        shifted = (idx + shift) % 26
        result = ALPHABET[shifted]
        return result if ch.isupper() else result.lower()
    
    def encrypt(text: str, shift: int) -> str:
        """Cifra *text* con el desplazamiento *shift*."""
        return "".join(_shift_char(c, shift) for c in text)
    
    def decrypt(text: str, shift: int) -> str:
        """Descifra *text* que fue cifrado con *shift*."""
        return "".join(_shift_char(c, -shift) for c in text)
    
    if __name__ == "__main__":
        # Ejemplo rápido
        msg = "Hello, World!"
        s = 3
        enc = encrypt(msg, s)
        dec = decrypt(enc, s)
        print(f"Original: {msg}")
        print(f"Cifrado : {enc}")
        print(f"Descifrado: {dec}")
    

    
## Desglose del script caesar_cipher.py

A continuación se explica, bloque a bloque, qué hace cada parte del código. Todo el script está escrito en Python y sigue una estructura sencilla para que sea fácil de seguir incluso si eres principiante.

1️⃣ Importaciones y constantes



    import string
    
    ALPHABET = string.ascii_uppercase

import string trae el módulo estándar string, que contiene utilidades relacionadas con texto.
string.ascii_uppercase es la cadena "ABCDEFGHIJKLMNOPQRSTUVWXYZ"; la guardamos en la constante ALPHABET para usarla como referencia al alfabeto completo (26 letras).

2️⃣ Función interna _shift_char



    def _shift_char(ch: str, shift: int) -> str:
        """Desplaza un carácter alfabético según *shift* (ciclo 0‑25)."""
        if ch.upper() not in ALPHABET:
            return ch
        idx = ALPHABET.index(ch.upper())
        shifted = (idx + shift) % 26
        result = ALPHABET[shifted]
        return result if ch.isupper() else result.lower()

Paso	Qué ocurre
1	Se recibe un carácter ch y un número entero shift.
2	if ch.upper() not in ALPHABET: comprueba si el carácter es una letra. Si no lo es (p.ej. espacio, coma, número), se devuelve tal cual, sin modificar.
3	idx = ALPHABET.index(ch.upper()) busca la posición (0‑25) de la letra en el alfabeto.
4	shifted = (idx + shift) % 26 suma el desplazamiento y usa el operador módulo % 26 para “dar la vuelta” al alfabeto cuando se pasa de Z a A.
5	result = ALPHABET[shifted] obtiene la letra resultante en mayúsculas.
6	return result if ch.isupper() else result.lower() devuelve la letra en el mismo caso que la original (mayúscula o minúscula).

Esta función es la unidad básica del cifrado: transforma una sola letra según el desplazamiento indicado.

3️⃣ Función encrypt (cifrado)

    def encrypt(text: str, shift: int) -> str:
        """Cifra *text* con el desplazamiento *shift*."""
        return "".join(_shift_char(c, shift) for c in text)

Recibe el texto completo y el número de posiciones shift.
Usa una comprensión de generador: (_shift_char(c, shift) for c in text) aplica _shift_char a cada carácter c del texto.
''.join(...) concatena todas las letras transformadas en una nueva cadena y la devuelve.

En resumen, encrypt recorre el mensaje y desplaza cada letra según el valor de shift, dejando intactos los símbolos y números.

4️⃣ Función decrypt (descifrado)

    def decrypt(text: str, shift: int) -> str:
        """Descifra *text* que fue cifrado con *shift*."""
        return "".join(_shift_char(c, -shift) for c in text)

    Es idéntica a encrypt, pero invierte el desplazamiento pasando -shift.
    Al restar el mismo número de posiciones que se añadió al cifrar, se recupera el texto original.

5️⃣ Bloque de prueba rápida (if __name__ == "__main__":)

    if __name__ == "__main__":
        # Ejemplo rápido
        msg = "Hello, World!"
        s = 3
        enc = encrypt(msg, s)
        dec = decrypt(enc, s)
        print(f"Original: {msg}")
        print(f"Cifrado : {enc}")
        print(f"Descifrado: {dec}")

if __name__ == "__main__": asegura que este código solo se ejecuta cuando el archivo se ejecuta directamente, no cuando se importa desde otro módulo (por ejemplo, los tests).
Se define un mensaje de ejemplo msg y un desplazamiento s = 3.
enc = encrypt(msg, s) genera el texto cifrado.
dec = decrypt(enc, s) lo vuelve a descifrar.
Las tres print muestran por pantalla el mensaje original, el cifrado y el descifrado, permitiendo comprobar visualmente que el proceso funciona.

6️⃣ Resumen visual del flujo

Code

texto original ──► encrypt(text, shift) ──► texto cifrado
texto cifrado ──► decrypt(text, shift) ──► texto original (recuperado)

Cada carácter pasa por _shift_char, que decide si lo desplaza o lo deja tal cual.
Los tests (en test_caesar_cipher.py) llaman a encrypt y decrypt para validar automáticamente que este flujo es correcto.
    

## Añadir los tests
### test_caesar_cipher.py
Crea otro archivo llamado test_caesar_cipher.py y pega lo siguiente:

    import pytest
    from caesar_cipher import encrypt, decrypt
    
    def test_encrypt_basic():
        assert encrypt("ABC", 3) == "DEF"
    
    def test_decrypt_basic():
        assert decrypt("DEF", 3) == "ABC"
    
    def test_preserve_non_alpha():
        text = "Hello, World! 123"
        shift = 5
        encrypted = encrypt(text, shift)
        # Los caracteres que no son letras deben permanecer iguales
        assert encrypted[5] == "," and encrypted[12] == "!" and encrypted[-3:] == "123"
    
    def test_round_trip():
        original = "SecureMessage2022"
        shift = 7
        encrypted = encrypt(original, shift)
        decrypted = decrypt(encrypted, shift)
        assert decrypted == original
    
    
## Explicación paso a paso de test_caesar_cipher.py

Este archivo contiene cuatro pruebas unitarias que verifican que el script de cifrado César funciona correctamente. Cada prueba está escrita con pytest, un framework de testing muy usado en Python.

1️⃣ Importaciones

    import pytest
    from caesar_cipher import encrypt, decrypt

   

 import pytest trae las utilidades de pytest (aunque en este caso no usamos funciones especiales, la importación permite que pytest reconozca el archivo como conjunto de tests).
from caesar_cipher import encrypt, decrypt importa directamente las dos funciones que queremos probar desde el script principal.

2️⃣ Test 1 – Cifrado básico

    def test_encrypt_basic():
        assert encrypt("ABC", 3) == "DEF"

Objetivo: comprobar que, con un desplazamiento de 3, la cadena "ABC" se transforma en "DEF".
assert verifica que la expresión a la derecha sea verdadera; si no lo es, pytest marcará la prueba como fallida.

3️⃣ Test 2 – Descifrado básico

    python
    
    def test_decrypt_basic():
        assert decrypt("DEF", 3) == "ABC"

Objetivo: asegurar que el mismo desplazamiento usado para cifrar pueda revertir el proceso.
Se parte del texto cifrado "DEF" y se espera recuperar "ABC" al aplicar decrypt con shift = 3.


4️⃣ Test 3 – Preservar caracteres no alfabéticos

    def test_preserve_non_alpha():
        text = "Hello, World! 123"
        shift = 5
        encrypted = encrypt(text, shift)
        # Los caracteres que no son letras deben permanecer iguales
        assert encrypted[5] == "," and encrypted[12] == "!" and encrypted[-3:] == "123"


a	Se define un mensaje que contiene letras, comas, signos de exclamación y números.
b	Se cifra con shift = 5.
c	Con assert se comprueba que los caracteres en las posiciones 5 (,) y 12 (!) y los últimos tres caracteres (123) no hayan cambiado.
Resultado esperado	Sólo las letras se desplazan; los símbolos y números permanecen idénticos.

5️⃣ Test 4 – Ciclo completo (cifrar → descifrar)

    def test_round_trip():
        original = "SecureMessage2022"
        shift = 7
        encrypted = encrypt(original, shift)
        decrypted = decrypt(encrypted, shift)
        assert decrypted == original

Objetivo: validar que, para cualquier cadena y cualquier desplazamiento, el proceso de cifrar y luego descifrar devuelve exactamente el mensaje original.
Se elige la cadena "SecureMessage2022" y un desplazamiento de 7.
Después de cifrar y descifrar, assert verifica que decrypted sea idéntico a original.


6️⃣ Cómo pytest ejecuta estas pruebas


Detección: pytest busca en el proyecto todas las funciones cuyo nombre empiece por test_.
Ejecución: cada función se ejecuta de forma aislada; si alguna assert falla, pytest muestra un reporte indicando la línea y el valor esperado vs. el obtenido.
Resumen: al final, pytest muestra cuántas pruebas pasaron y cuántas fallaron (por ejemplo, 4 passed).

7️⃣ Resumen visual de la lógica de los tests


test_encrypt_basic   →  encrypt("ABC",3)  == "DEF"
test_decrypt_basic   →  decrypt("DEF",3)  == "ABC"
test_preserve_non_alpha →  símbolos y números sin cambios
test_round_trip      →  decrypt(encrypt(msg,7),7) == msg

Cada prueba cubre un aspecto distinto del comportamiento esperado:

Cifrado correcto
Descifrado correcto
Manejo de caracteres no alfabéticos
Integridad del ciclo completo


## Ejecutar el programa 

En la misma terminal escribe:


        

Deberías ver algo como:

    Original: Hello, World!
    Cifrado : Khoor, Zruog!
    Descifrado: Hello, World!

3.6. Ejecutar los tests

Para comprobar que todo funciona, ejecuta en la raiz del proyecto:


    pytest -q

La salida esperada es similar a:

    ....                         [100%]
    4 passed in 0.09s

Si aparecen **4 passed**, el código está correcto.

Los tests verifican:

Cifrado simple (ABC → DEF).
Descifrado simple (DEF → ABC).
Que los símbolos, espacios y números no se modifican.
Que cifrar y luego descifrar devuelve exactamente el mensaje original.


