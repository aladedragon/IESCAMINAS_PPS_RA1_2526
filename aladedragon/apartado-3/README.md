# Apartado 3

## Introducción a Git

**Git** es un sistema de control de versiones distribuido que permite registrar el historial de cambios de un proyecto, colaborar con otros desarrolladores y revertir el código a estados anteriores de forma segura. Cada copia del repositorio contiene todo el historial, lo que lo hace rápido, fiable y apto para trabajar sin conexión.

### Instalación en Windows

1.  **Descarga**
    
    -   Visita [https://git-scm.com/download/win](https://git-scm.com/download/win) y ejecuta el instalador descargado.
2.  **Opciones típicas**
    
    -   Mantén la configuración por defecto:
        -   _Git Bash_ como terminal.
        -   Integración con el Explorador de Windows.
        -   Uso de la línea de comandos de _cmd_ o _PowerShell_ opcional.
3.  **Verificación**
    

bash

1.  `git --version` 
    
    Debería mostrar algo como `git version 2.45.0.windows.1`.
    

### Instalación en Linux


**Ubuntu / Debian**

`sudo apt update && sudo apt install git`

**Fedora**

`sudo dnf install git`

**Arch Linux**

`sudo pacman -S git`

Después de la instalación, confirma la versión:


`git --version` 

### Configuración inicial


`git config --global user.name "Tu Nombre"  git config --global user.email "tu@email.com"` 

Estos valores se guardan en `~/.gitconfig` y se aplican a todos los repositorios del usuario.

### La web _Learn Git Branching_

[Learn Git Branching](https://learngitbranching.js.org/?locale=es_ES) es una herramienta interactiva que enseña los conceptos de ramas, merges, rebases y otras operaciones de Git mediante visualizaciones en tiempo real.

-   **Modo práctico**: ejecutas comandos reales y ves cómo afecta el árbol de commits.
-   **Desafíos**: niveles estructurados que ponen a prueba tu comprensión.
-   **Soporte multilingüe**: la URL incluye `locale=es_ES` para la versión en español.



## Resumen de la secuencia de comandos

1.  **Creación y cambio a ramas**
    
    -   `git branch bugFix` / `git checkout bugFix` → crea la rama _bugFix_ y cambia a ella.
    -   `git checkout -b bugFix` → forma abreviada para crear y cambiar a _bugFix_ en un solo paso.
2.  **Commits en distintas ramas**
    
    -   Se realizaron varios `git commit` tanto en _main_ como en _bugFix_, generando historial divergente.
3.  **Fusión y rebase**
    
    -   `git merge bugFix` → intentó combinar _bugFix_ en _main_.
    -   `git rebase bugFix` y `git rebase main` → reescribió el historial de una rama sobre la otra.
    -   `git rebase -i … --solution-ordering …` → rebase interactivo con orden específico de commits (una característica de la herramienta de práctica).
4.  **Manipulación de referencias**
    
    -   `git branch -f main C6` y `git branch -f bugFix HEAD~1` → forzaron los punteros de _main_ y _bugFix_ a commits concretos.
    -   `git checkout HEAD~1` → volvió al commit anterior del HEAD actual.
5.  **Deshacer y revertir cambios**
    
    -   `git reset HEAD~1` → deshizo el último commit manteniendo los cambios en el área de trabajo.
    -   `git revert HEAD` → creó un nuevo commit que deshace los cambios del último commit.
    -   `git commit --amend` → modificó el último commit (por ejemplo, para añadir cambios o corregir el mensaje).
6.  **Cherry‑pick de commits específicos**
    
    -   `git cherry-pick C3 C4 C7` y posteriores → aplicó commits aislados de otras ramas al HEAD actual.
7.  **Etiquetas**
    
    -   `git tag v1 side~1` y `git tag v0 main~2` → crearon etiquetas _v1_ y _v0_ apuntando a commits específicos.
    -   `git checkout v1` → cambió a la referencia de la etiqueta _v1_.

En conjunto, la serie de comandos muestra cómo crear ramas, hacer commits, mover y forzar punteros de ramas, combinar historial mediante merge y rebase, deshacer cambios, aplicar commits individuales con cherry‑pick y marcar versiones con tags. Todo ello refleja los conceptos clave que la aplicación _Learn Git Branching_ enseña para manejar flujos de trabajo con Git.

![Captura1](./captura.png)

##  segundo bloque

En el segundo bloque de ejercicios la web simula un entorno con **un repositorio remoto** y varios colaboradores.  
Los comandos que aparecen allí reproducen las acciones típicas que harías con Git cuando trabajas en equipo:



### Clonar el proyecto

`git clone`

### Crear y enviar cambios locales

`git commit` → `git push`

### Actualizar tu copia con los cambios del servidor

`git fetch` / `git pull`

### Resolver conflictos o re‑escribir el historial antes de integrar

`git pull --rebase`

### Crear ramas de característica y publicarlas

`git checkout -b …` → `git push origin …`

### Forzar la referencia de la rama principal del remoto

`git branch -f main o/main`

### El comando ficticio **`git fakeTeamwork`** actúa como “otro colaborador” que hace commits directamente en el remoto, de modo que tú debes sincronizar tu copia antes de poder subir tus propios cambios.
![Captura2](./captura2.png)

