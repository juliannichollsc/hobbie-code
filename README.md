# hobbie-code

Un taller personal. Cada carpeta es un framework que estudié en un curso o una certificación, convertido en una aplicación pequeña pero completa en lugar de quedarse en apuntes.

**[Español](#español) · [English](#english)**

---

<a id="español"></a>

## Español

### Por qué existe este repositorio

Terminar un curso y quedarme con la carpeta de ejercicios nunca me funcionó. Los apuntes envejecen mal, los ejercicios sueltos no se sostienen entre sí, y a los tres meses no queda nada consultable.

Así que cambié el formato: por cada framework que estudio, construyo **un MVP que corre de verdad**. No una app de demo con datos falsos y pantallas a medias, sino algo con arquitectura, tests, manejo de errores y un README que explica las decisiones. La idea es parametrizar lo aprendido — dejarlo en una forma a la que pueda volver y de la que pueda copiar patrones.

El resultado es que cada carpeta responde a dos preguntas: *¿qué sé hacer con este framework?* y *¿cómo lo estructuraría si el proyecto creciera?*

### Proyectos

| Carpeta | Stack | Qué resuelve | Estado |
|---|---|---|---|
| [`flutter/nichollsflut`](flutter/nichollsflut) | Flutter · Dart · go_router · dio | Rastreo de coordenadas, ruta más corta con Dijkstra sobre un grafo local, simulación de navegación, i18n en 4 idiomas con persistencia, acceso a cámara | Funcional |

Cada proyecto tiene su propio README con requisitos, cómo levantarlo y las decisiones técnicas que tomé.

### Cómo está organizado

```
hobbie-code/
├── README.md          este índice
└── <ecosistema>/      una carpeta por lenguaje o framework
    └── <proyecto>/    un MVP autocontenido, con su README y sus tests
```

Los proyectos **no comparten dependencias ni build**. Cada uno se clona, se instala y se ejecuta por separado, porque mezclarlos obligaría a mantener un tooling común que no aporta nada a un repositorio de aprendizaje.

### Criterios que me pongo

No todo lo que estudio termina aquí. Para que una carpeta entre, el proyecto tiene que cumplir:

- **Corre.** Se clona, se instala y arranca sin pasos secretos.
- **Tiene capas.** Dominio separado de infraestructura y de UI, aunque el proyecto sea pequeño. Es justamente lo que quiero practicar.
- **Tiene tests.** Al menos sobre la lógica que no es UI.
- **Explica el porqué.** El README dice qué decidí y qué descarté, no solo cómo instalarlo.
- **Admite sus límites.** Cada README tiene una sección de limitaciones conocidas. Un MVP honesto vale más que una demo que finge estar terminada.

### Licencia

Cada proyecto lleva la suya, indicada en su propia carpeta. `flutter/nichollsflut` es Apache 2.0.

---

<a id="english"></a>

## English

### Why this repository exists

Finishing a course and keeping the exercise folder never worked for me. Notes age badly, isolated exercises do not hold together, and three months later there is nothing left worth consulting.

So I changed the format: for every framework I study, I build **one MVP that actually runs**. Not a demo app with fake data and half-finished screens, but something with an architecture, tests, error handling, and a README that explains the decisions. The goal is to parameterise what I learned — to leave it in a shape I can come back to and copy patterns from.

The result is that each folder answers two questions: *what can I do with this framework?* and *how would I structure it if the project grew?*

### Projects

| Folder | Stack | What it solves | Status |
|---|---|---|---|
| [`flutter/nichollsflut`](flutter/nichollsflut) | Flutter · Dart · go_router · dio | Coordinate tracking, shortest path with Dijkstra over a local graph, navigation simulation, i18n in 4 languages with persistence, camera access | Working |

Every project has its own README with requirements, how to run it, and the technical decisions behind it.

### How it is organised

```
hobbie-code/
├── README.md          this index
└── <ecosystem>/       one folder per language or framework
    └── <project>/     a self-contained MVP, with its own README and tests
```

Projects **share no dependencies and no build**. Each one is cloned, installed and run separately, because tying them together would mean maintaining shared tooling that adds nothing to a learning repository.

### The bar I hold myself to

Not everything I study ends up here. For a folder to make it in, the project has to:

- **Run.** Clone, install, start — no secret steps.
- **Have layers.** Domain separated from infrastructure and from UI, even when the project is small. That separation is precisely what I want to practise.
- **Have tests.** At minimum over the logic that is not UI.
- **Explain the why.** The README states what I decided and what I ruled out, not just how to install it.
- **Admit its limits.** Every README carries a known-limitations section. An honest MVP is worth more than a demo pretending to be finished.

### License

Each project carries its own, stated in its folder. `flutter/nichollsflut` is Apache 2.0.

---

**Julian Nicholls C** — [LinkedIn](https://www.linkedin.com/in/jnichollsc/)
