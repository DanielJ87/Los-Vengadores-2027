# Modelos 3D de personajes

## Recurso que ya está en el repositorio

El archivo actualmente presente en esta carpeta es:

`man_base_character(2).glb`

El juego lo conserva como respaldo visual temporal. Según la documentación del recurso, es una malla estática: no contiene esqueleto ni animaciones. Por eso no puede ofrecer por sí solo ciclos reales de caminar, correr o combate.

## Modelos individuales previstos

El cargador de `game.gd` ya contempla estas rutas independientes:

- `iron_man.glb`
- `captain_america.glb`
- `thor.glb`
- `hulk.glb`

Cuando cada archivo esté presente, el juego priorizará el modelo correspondiente al héroe seleccionado. Si todavía falta, utilizará el GLB humano base como respaldo temporal; eso no significa que el héroe esté terminado.

## Requisitos para dar por terminado cada héroe

- Modelo 3D con diseño y vestuario propios, no solo un cambio de color.
- Esqueleto compatible y animaciones de reposo, caminar, correr, ataque y reacción.
- Materiales y texturas correctamente importados.
- Pruebas de escala, orientación, rendimiento y controles en Godot para PC y Android.
- Licencia comprobada para el uso previsto y créditos del autor cuando correspondan.

**Estado actual:** el modelo base está incorporado. Los cuatro modelos individuales riggeados y sus animaciones todavía están pendientes. No se considera terminado el apartado de personajes hasta integrarlos y probarlos.
