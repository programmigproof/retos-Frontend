# Componente de calificación interactiva

Implementación responsive del reto [Interactive rating component de Frontend Mentor](https://www.frontendmentor.io/challenges/interactive-rating-component-koxpeBUmI). La página permite seleccionar una puntuación del 1 al 5 y, al enviarla, reemplaza el formulario por una pantalla de agradecimiento que muestra la opción elegida.

El objetivo del proyecto es practicar la construcción de una interfaz de frontend a partir de un diseño de referencia: estructura semántica, estilos adaptables y una interacción sencilla en el navegador.

![Vista previa del reto](./preview.jpg)

## Funcionalidades

- Diseño adaptable a distintos tamaños de pantalla.
- Estados de interacción y foco para los controles.
- Selección obligatoria de una calificación entre 1 y 5.
- Pantalla de agradecimiento con la calificación seleccionada.

## Tecnologías

- **HTML5:** estructura semántica del formulario, las opciones de puntuación y el estado de agradecimiento.
- **Tailwind CSS v4:** estilos de la interfaz y diseño responsive, compilados con Tailwind CLI.
- **JavaScript (Vanilla):** gestión del envío del formulario y cambio entre estados, sin frameworks.
- **Google Fonts — Overpass:** tipografía del diseño.
- **npm:** instalación de Tailwind CSS y ejecución de los comandos de desarrollo y compilación.

## Reto principal: comportamiento con JavaScript

La parte que más me costó fue controlar el comportamiento de la interfaz después de que la persona elige una puntuación. El script escucha el evento `submit` del formulario y evita que el navegador recargue la página. Después obtiene el valor seleccionado con `FormData`; si no hay una puntuación, no continúa. Cuando sí la hay, la muestra en la pantalla de agradecimiento, oculta el formulario y presenta el nuevo estado.

Las opciones son botones de radio nativos y el formulario requiere seleccionar una antes de enviarse. Así, la validación básica también funciona con el comportamiento propio del navegador, mientras que JavaScript se encarga de actualizar la interfaz.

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

## Enlaces

- Reto: [Frontend Mentor](https://www.frontendmentor.io/challenges/interactive-rating-component-koxpeBUmI)
- Sitio publicado: pendiente de conectar el repositorio a Netlify.

## Autor

Reto realizado por **programmingproof**.
