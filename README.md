# LOS VENGADORES 2027

Prototipo de juego 3D de combate creado con **Godot 4.3+**.

## Abrir el proyecto

1. Instala Godot 4.3 o una versión 4.x compatible.
2. Descarga este repositorio o clónalo.
3. En Godot, selecciona **Importar** y abre la carpeta del proyecto.
4. Selecciona `project.godot` y ejecuta con F6/F5.

## Controles

- PC: WASD o flechas para moverse.
- Espacio: ataque.
- E: poder especial.
- Tab: cambiar héroe.
- Android: joystick y botones táctiles en pantalla.

## Héroes del prototipo

Iron Man, Capitán América, Thor y Hulk (representados actualmente con modelos geométricos provisionales).

## Exportar a Android

En Godot, instala las plantillas de exportación y configura Android SDK/JDK desde **Editor > Editor Settings > Export**. Después crea un preset Android desde **Proyecto > Exportar**.

## Importante sobre Render

Este repositorio es un proyecto de videojuego Godot, no una aplicación web Node/Docker. Render Web Service no ejecuta directamente el juego ni genera el APK. Para crear el APK se debe exportar desde Godot con el preset Android.

Este prototipo todavía necesita pruebas en Godot y mejoras de jugabilidad, modelos, animaciones, enemigos y sonido antes de considerarse una versión final.
