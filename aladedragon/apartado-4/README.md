# Introducción al lenguaje de programación Solidity

Solidity es el lenguaje más usado para escribir **smart contracts** (contratos inteligentes) en la blockchain de Ethereum y en otras compatibles con la Máquina Virtual de Ethereum (EVM).

-   **Sintaxis similar a JavaScript/C++**: si alguna vez has visto código en esos lenguajes, reconocerás palabras como `function`, `if`, `require`, y la forma de declarar variables.
-   **Tipado estático**: cada variable tiene un tipo definido (`uint256`, `address`, `bytes32`, etc.) y el compilador verifica que se usen correctamente.
-   **Compilado a bytecode**: el código escrito en Solidity se transforma en un conjunto de instrucciones que la EVM puede ejecutar.

## ¿Qué es un smart contract?

Un **smart contract** es un programa informático que vive de forma permanente en una blockchain.

-   **Autoejecutable**: una vez desplegado, el contrato se ejecuta automáticamente cuando alguien envía una transacción que llama a una de sus funciones.
-   **Inmutable**: el código no puede cambiarse (a menos que el propio contrato haya sido programado para permitir actualizaciones).
-   **Transparente y verificable**: cualquiera puede leer el código y ver su estado, lo que brinda confianza sin necesidad de intermediarios.

En términos simples, un smart contract es como un “acuerdo digital” que se cumple solo cuando se cumplen sus condiciones programadas.

----------

### Proceso de verificación con un árbol de Merkle

1.  **Crear la raíz Merkle**
    
  Imagina que tienes una lista de datos (por ejemplo, los nombres de los usuarios que pueden acceder a un servicio).  Cada dato se transforma en un “hash”, una cadena corta que representa de forma única ese dato.  Se van combinando pares de hashes y se vuelve a hacer hash del resultado, formando niveles hasta llegar a un único hash en la cima: la **raíz Merkle**.  Esa raíz actúa como la “huella digital” de toda la lista; si cualquier dato cambia, la raíz también cambia.
    
2.  **Almacenar la raíz en el contrato**
    
    -   Cuando el contrato se despliega, el creador escribe la raíz Merkle en una variable (`raiz`).
    -   Esa raíz será la referencia contra la que se comprobarán todas las pruebas posteriores.

4.  **Comprobar que un dato está incluido**
    
    -   **Qué necesita quien quiere probar**:
        -   El **hash** del dato que quiere validar (por ejemplo, el hash de su dirección).
        -   La **posición** del dato en la lista (el primer elemento es 0, el segundo 1, etc.).
        -   Una **prueba de Merkle**, que es una pequeña lista de hashes “hermanos” que acompañan al dato en cada nivel del árbol.
    -   **Qué hace el contrato**:
        -   Parte del hash del dato y, usando la lista de hermanos, vuelve a calcular paso a paso el hash que debería aparecer en la cima del árbol.
        -   Compara el resultado con la raíz almacenada.
        -   Si coinciden, devuelve **true** y confirma que el dato pertenece a la lista original.

5.  **Ventajas para usuarios **
    
    -   **Seguridad**: cualquier intento de modificar la lista sin actualizar la raíz será detectado.
    -   **Eficiencia**: la prueba ocupa muy pocos datos, por lo que la verificación es rápida y barata.
    -   **Privacidad**: solo se revelan los hashes necesarios; el resto de la lista permanece oculto.

En resumen, el contrato escrito en Solidity guarda una “huella” (la raíz Merkle) de un conjunto de datos y permite que cualquier persona, con una pequeña pieza de información, demuestre que su dato está incluido sin necesidad de entender programación ni manejar grandes volúmenes de información.

## Código del programa solicitado:

    pragma solidity ^0.8.24;
    
    /// @title Merkle 
    /// @notice Guarda una raíz y permite comprobar una hoja con su prueba.
    contract MerkleMinimo {
        bytes32 public raiz;      // raíz Merkle actual
        address public dueño;    // creador del contrato
    
        constructor(bytes32 _raizInicial) {
            dueño = msg.sender;
            raiz = _raizInicial;
        }
    
        /// @dev Cambia la raíz (solo el creador).
        function setRaiz(bytes32 _nuevaRaiz) external {
            require(msg.sender == dueño, "no es dueño");
            raiz = _nuevaRaiz;
        }
    
        /// @notice Verifica que `hoja` pertenece al árbol cuya raíz está en `raiz`.
        /// @param hoja   hash de la hoja.
        /// @param indice posición de la hoja (base 0).
        /// @param prueba hashes hermanos desde la hoja hasta la raíz.
        function verifica(
            bytes32 hoja,
            uint256 indice,
            bytes32[] calldata prueba
        ) external view returns (bool) {
            bytes32 h = hoja;
            uint256 i = indice;
            for (uint256 p = 0; p < prueba.length; p++) {
                if (i % 2 == 0) {
                    h = keccak256(abi.encodePacked(h, prueba[p]));
                } else {
                    h = keccak256(abi.encodePacked(prueba[p], h));
                }
                i /= 2;
            }
            return h == raiz;
        }
    }

### Explicacion del código

#### 1. Cabecera y versión del compilador


`pragma  solidity  ^0.8.24;` 

-   `pragma solidity ^0.8.24;` le dice al compilador que use la versión 0.8.24 o superior de Solidity.

----------

#### 2. Comentarios de documentación


`/// @title Merkle mínimo  /// @notice Guarda una raíz y permite comprobar una hoja con su prueba.` 

Los comentarios con `///` son _NatSpec_, una convención para generar documentación automática.

-   `@title` da el nombre del contrato.
-   `@notice` describe brevemente qué hace: guarda una raíz Merkle y permite verificar una hoja.

----------


#### 3. Declaración del contrato



`contract  MerkleMinimo  {` 

`contract` es la palabra clave que define un contrato inteligente. Todo lo que está dentro de las llaves pertenece a este contrato.

----------

#### 4. Variables de estado



 `bytes32  public raiz;   address  public dueño;` 

-   `bytes32 raiz` almacena la **raíz Merkle**. `bytes32` es un tipo de dato de 32 bytes (256 bits) que encaja perfectamente con los hashes que produce `keccak256`.
-   `address dueño` guarda la dirección de la cuenta que despliega el contrato (el creador).
-   La palabra `public` genera automáticamente una función de lectura para cada variable, de modo que cualquiera pueda consultar su valor desde fuera del contrato.

----------

#### 5. Constructor

```solidity
    constructor(bytes32 _raizInicial) {
        dueño = msg.sender;
        raiz = _raizInicial;
    }
```

-   El **constructor** se ejecuta una sola vez, cuando el contrato se despliega.
-   `msg.sender` es la cuenta que está enviando la transacción de creación; esa cuenta se guarda como `dueño`.
-   `_raizInicial` es el valor de la raíz Merkle que el creador pasa al desplegar el contrato; se guarda en la variable `raiz`.

----------

#### 6. Función para cambiar la raíz


    function setRaiz(bytes32 _nuevaRaiz) external {
            require(msg.sender == dueño, "no es dueño");
            raiz = _nuevaRaiz;
        }

-   `setRaiz` permite actualizar la raíz Merkle.
-   `require(msg.sender == dueño, "no es dueño");` verifica que quien llama a la función sea el creador; si no lo es, la ejecución se detiene y devuelve el mensaje `"no es dueño"`.
-   Si la verificación pasa, la variable `raiz` se sobrescribe con `_nuevaRaiz`.

----------

#### 7. Función de verificación



    function verifica(
            bytes32 hoja,
            uint256 indice,
            bytes32[] calldata prueba
        ) external view returns (bool) {
            bytes32 h = hoja;
            uint256 i = indice;
            for (uint256 p = 0; p < prueba.length; p++) {
                if (i % 2 == 0) {
                    h = keccak256(abi.encodePacked(h, prueba[p]));
                } else {
                    h = keccak256(abi.encodePacked(prueba[p], h));
                }
                i /= 2;
            }
            return h == raiz;
        }

**Objetivo**: comprobar que un dato (`hoja`) está incluido en el árbol cuya raíz está almacenada.

**Parámetros**

-   `hoja`: el hash del dato que se quiere validar.
-   `indice`: posición del dato dentro del árbol (el primer dato es 0, el segundo 1, etc.).
-   `prueba`: una lista de hashes “hermanos” que acompañan al dato en cada nivel del árbol.

**Cómo funciona paso a paso**

1.  Se parte del hash del dato (`h = hoja`).
2.  Se guarda la posición (`i = indice`) para saber si el nodo es hijo izquierdo o derecho.
3.  Se recorre la lista de hashes hermanos. En cada iteración:
    -   Si la posición actual es par, el nodo es hijo izquierdo y se concatena `h` antes que el hermano.
    -   Si es impar, el nodo es hijo derecho y se concatena el hermano antes que `h`.
    -   Después de cada paso, la posición se divide entre 2 (`i /= 2`) para avanzar al nivel superior del árbol.
4.  Al terminar el bucle, `h` contiene el hash que debería coincidir con la raíz del árbol.
5.  La función devuelve `true` si coincide (`h == raiz`), lo que significa que la prueba es válida; de lo contrario devuelve `false`.
----------

### Resumen rápido

1.  **Al crear el contrato** se guarda una “huella” (raíz Merkle) que representa un conjunto de datos.
2.  **Solo el creador** puede cambiar esa huella cuando el conjunto de datos se actualiza.
3.  **Cualquier persona** puede presentar una prueba (una pequeña lista de valores) para demostrar que su dato está dentro del conjunto original.
4.  El contrato **recalcula** la huella a partir de la prueba y, si coincide con la que tiene guardada, confirma que el dato pertenece al conjunto.

Así, con muy poco código y sin necesidad de descargar toda la lista, se consigue una verificación segura y eficiente.








![Captura3](captura3.png)


