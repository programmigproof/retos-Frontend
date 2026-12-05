# FAQ Accordion

## Español

Proyecto de un acordeón de preguntas frecuentes realizado como reto de
[Frontend Mentor](https://www.frontendmentor.io/).

### Hecho con

- HTML semántico (`details` y `summary`) para abrir y cerrar las respuestas.
- Tailwind CSS 4 para los estilos y el diseño adaptable.
- Sin JavaScript para la interacción del acordeón.

### Lo que más me costó

La parte más difícil fue dar estilo a los controles del acordeón: mantener la
pregunta y su icono en la misma línea y cambiar el icono `+` por `−` según si la
respuesta está cerrada o abierta. Lo resolví usando el estado `open` de
`details` junto con las variantes `group-open` de Tailwind.

### Ejecutar el proyecto

Instala las dependencias y arranca el modo de desarrollo:

```bash
npm install
npm run dev
```

Abre `index.html` con un servidor local, por ejemplo Live Server. Para generar
el CSS minificado una sola vez, ejecuta:

```bash
npm run build
```

Tailwind genera `build.css` desde `src/input.css`.

### Capturas del reto

Los diseños de referencia están en la carpeta `design/`.

## English

A frequently asked questions accordion built as a
[Frontend Mentor](https://www.frontendmentor.io/) challenge.

### Built with

- Semantic HTML (`details` and `summary`) to expand and collapse answers.
- Tailwind CSS 4 for styling and responsive layouts.
- No JavaScript for the accordion interaction.

### What I found most challenging

The hardest part was styling the accordion controls: keeping each question and
its icon on the same line, and switching the `+` icon to `−` depending on
whether the answer is collapsed or expanded. I solved this using the `details`
`open` state with Tailwind's `group-open` variants.

### Run the project

Install dependencies and start the development watcher:

```bash
npm install
npm run dev
```

Open `index.html` using a local server, such as Live Server. To generate the
minified CSS once, run:

```bash
npm run build
```

Tailwind generates `build.css` from `src/input.css`.

### Challenge designs

Reference designs are available in the `design/` folder.
