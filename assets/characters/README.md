# Modelos 3D de personajes

## Modelo humano base

Coloca aquí el archivo GLB humano inspeccionado y nómbralo exactamente:

`hero_base.glb`

Ruta esperada por el juego:

`res://assets/characters/hero_base.glb`

Si el archivo está presente, Godot lo carga como modelo visual del héroe seleccionado. El cargador de `game.gd` mide las mallas, ajusta la altura visual a aproximadamente 1,9 metros y centra el modelo para apoyar los pies en el suelo. También conserva la cápsula de colisión del jugador. Si el archivo no está, el juego usa automáticamente el personaje provisional para que el proyecto siga funcionando.

**Importante:** el archivo GLB binario todavía debe estar incorporado en esta carpeta del repositorio. La documentación y el cargador por sí solos no incluyen el modelo.

## Estado y limitaciones

El GLB humano base inspeccionado es una malla estática, sin esqueleto ni animaciones. Esta integración permite mostrar el cuerpo humano, pero no caminar, correr ni ejecutar movimientos de combate animados.

Todavía hacen falta:
- Un modelo riggeado con esqueleto y animaciones compatibles con Godot.
- Armaduras, vestuario y accesorios propios para Iron Man, Capitán América, Thor y Hulk.
- Pruebas dentro de Godot para confirmar escala, orientación, materiales y rendimiento en Android.

El tinte de color actual solo distingue provisionalmente a los héroes; no sustituye sus diseños definitivos. Antes de distribuir el juego, verifica que cada recurso tenga licencia que permita su uso y redistribución en un videojuego.
