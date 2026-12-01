# Componente de calificación interactiva

Proyecto responsive basado en el reto [Interactive rating component de Frontend Mentor](https://www.frontendmentor.io/challenges/interactive-rating-component-koxpeBUmI). Permite elegir una calificación del 1 al 5 y muestra una pantalla de agradecimiento al enviarla.

![Vista previa del reto](./preview.jpg)

## Funcionalidad

- Diseño adaptable a distintos tamaños de pantalla.
- Estados hover y de foco para los elementos interactivos.
- Selección obligatoria de una calificación del 1 al 5.
- Pantalla de agradecimiento que muestra la calificación seleccionada.

## Tecnologías

- HTML semántico
- Tailwind CSS v4
- JavaScript
- Fuente Overpass

## Ejecutar el proyecto

### Preparación

1. Abre en VS Code la carpeta raíz del proyecto (la que contiene `package.json`).
2. Abre una terminal en VS Code con **Terminal → Nueva terminal**.
3. Instala las dependencias. Este paso se hace una vez, o cuando cambien las dependencias:

   ```bash
   npm install
   ```

### Generar los estilos

Para compilar y minificar el CSS una vez:

```bash
npm run build
```

El comando compila `src/input.css` y genera `build.css`, que está enlazado desde `index.html`.

Mientras editas los estilos, puedes dejar Tailwind observando los cambios:

```bash
npm run dev
```

Este comando solo compila CSS y queda activo observando cambios. Para ver la página, abre `index.html` en el navegador o utiliza un servidor local, como Live Server en VS Code. Detén el modo de vigilancia con `Ctrl+C`.

## Sincronizar el proyecto con retos-Frontend

Estos pasos publican los archivos de este proyecto en una carpeta con el mismo nombre dentro de la rama `main` del repositorio [retos-Frontend](https://github.com/programmigproof/retos-Frontend). No hace falta clonar ese repositorio manualmente: el script prepara y reutiliza su propia copia local.

### Antes de empezar

- Usa Windows con PowerShell.
- Comprueba que tienes instalados Git y Node.js (que incluye `npm`).
- Asegúrate de tener acceso de escritura al repositorio `retos-Frontend` y de haber iniciado sesión en GitHub desde Git o VS Code.
- Ejecuta los comandos desde la carpeta raíz del proyecto, donde están `package.json` y `auto-subir-a-retos.ps1`.

### Opción 1: sincronizar una sola vez

1. Abre **Terminal → Nueva terminal** en VS Code y confirma que la terminal está en la carpeta del proyecto.
2. Ejecuta:

   ```bash
   npm run sync:retos
   ```

3. Espera a que termine. La primera ejecución puede tardar un poco más porque el script prepara una copia local de `retos-Frontend`.
4. Comprueba el mensaje final en la terminal y revisa la carpeta del proyecto en la rama `main` de GitHub.

Vuelve a ejecutar `npm run sync:retos` cada vez que quieras publicar manualmente los cambios.

### Opción 2: sincronizar automáticamente mientras trabajas

1. Abre una terminal en la raíz del proyecto.
2. Ejecuta:

   ```bash
   npm run watch:retos
   ```

3. Déjala abierta mientras trabajas. El script hace una sincronización inicial y vuelve a publicar los cambios cuando han pasado unos segundos sin modificaciones.
4. Cuando termines, vuelve a esa terminal y pulsa `Ctrl+C` para detener la vigilancia.

No cierres esa terminal si quieres que la sincronización automática siga activa. No necesitas ejecutar también `npm run sync:retos` mientras el modo automático está funcionando.

### Qué sincroniza el script

- Publica el proyecto en `retos-Frontend/main/<nombre-de-esta-carpeta>/`.
- Crea un commit y lo sube a GitHub cuando encuentra cambios.
- Refleja también los archivos que hayas borrado localmente, pero solo dentro de la carpeta de este proyecto en el repositorio. No borra los archivos de tu carpeta de trabajo ni los de otros proyectos.
- Omite `.git`, `.vscode`, `.idea` y `node_modules`.
- Guarda su copia local de trabajo en una carpeta auxiliar llamada `.retos-frontend-sync`, junto al proyecto. No trabajes ni edites archivos dentro de esa carpeta.

### Si aparece un error

- **No ejecutes `npx .\auto-subir-a-retos.ps1`:** `npx` busca comandos de paquetes npm, no ejecuta scripts de PowerShell. Para sincronizar, usa `npm run sync:retos`.
- **PowerShell dice que el archivo `.ps1` no existe:** asegúrate de estar en la raíz del proyecto y comprueba que `auto-subir-a-retos.ps1` aparece en esa carpeta. El comando `npm run sync:retos` ya llama al script correcto.
- **`npm` no se reconoce:** instala Node.js y vuelve a abrir la terminal.
- **`git` no se reconoce:** instala Git y vuelve a abrir la terminal.
- **Acceso denegado o fallo al subir:** comprueba tu conexión y que tu cuenta de GitHub tenga permiso para escribir en `retos-Frontend`.
- **La carpeta de sincronización indica que tiene cambios locales:** no borres esa carpeta a ciegas; revisa el mensaje de error antes de continuar.

## Enlaces

- Reto: [Frontend Mentor](https://www.frontendmentor.io/challenges/interactive-rating-component-koxpeBUmI)
- Sitio publicado: pendiente de conectar el repositorio a Netlify.

## Autor

Reto realizado por **programmingproof**.
