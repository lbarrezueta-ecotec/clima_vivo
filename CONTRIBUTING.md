# Como contribuir a Clima Vivo

Este repositorio recibe mejoras de los companeros del equipo por Pull Request.
La rama `main` esta protegida y no acepta pushes directos.

## Flujo en 6 pasos

1. Abre un issue con la plantilla **Mejora propuesta**. Ahi queda el problema y
   los criterios de aceptacion.
2. Crea una rama desde `main` con el formato
   `feature/<usuario>-<mejora>` o `fix/<usuario>-<mejora>`.
   Ejemplo: `feature/jprada-filtro-temperatura`.
3. Haz commits pequenos con Conventional Commits
   (`feat:`, `fix:`, `refactor:`, `docs:`, `test:`, `chore:`).
4. Abre el Pull Request hacia `main` usando la plantilla. Enlaza el issue con
   `Closes #<numero>` y adjunta capturas antes/despues.
5. El dueno del repositorio deja al menos dos comentarios de revision con
   sugerencias concretas. Si pide cambios, se corrigen en la misma rama.
6. Cuando la revision aprueba, el dueno hace el merge. Nadie fusiona su propio
   PR.

## Reglas de calidad

- `flutter analyze` debe terminar sin advertencias.
- `flutter test` debe quedar en verde.
- Ningun archivo de `lib/screens/` pasa de 250 lineas.
- Los widgets repetidos se mueven a `lib/widgets/`.

## Proteccion de la rama main

En GitHub, la rama `main` tiene esta regla:

- Require a pull request before merging.
- Require approvals: 1.
- Require status checks to pass: `Flutter / build`.
- Do not allow bypassing the above settings.

Asi, aunque alguien tenga permisos de escritura, no puede subir cambios
directos a `main`.
