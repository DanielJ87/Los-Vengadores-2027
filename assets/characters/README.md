# Modelos 3D de personajes

## Modelo humano base

Coloca aquí el archivo GLB humano inspeccionado y nómbralo exactamente:

`hero_base.glb`

Ruta esperada por el juego:

`res://assets/characters/hero_base.glb`

Al estar presente, Godot lo carga como modelo visual del héroe seleccionado y aplica un tinte suave según el héroe. Si el archivo no está, el juego conserva automáticamente el personaje provisional para que el proyecto siga funcionando.

## Estado y limitaciones

El GLB humano base inspeccionado es válido, pero no contiene esqueleto ni animaciones. Por eso esta integración solo permite mostrar el modelo estático y aplicar una variación de color. Todavía hacen falta modelos/armaduras propios para cada héroe, rigging, animaciones de combate y pruebas de escala/orientación dentro de Godot.

Antes de distribuir el juego, verifica que el modelo tenga una licencia que permita su uso y redistribución en un videojuego.
