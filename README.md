# LOS VENGADORES 2027

Prototipo de juego 3D de combate creado con **Godot 4.3+**, acompañado de una demo web 3D.

## Demo web en Render (Docker)

El repositorio incluye un `Dockerfile` para publicar la demo web `index.html` con Nginx.

Configuración del servicio en Render:
- **Service type:** Web Service
- **Runtime:** Docker
- **Branch:** `main`
- **Dockerfile Path:** `./Dockerfile`
- **Docker Context Directory:** `.`
- **Build Command / Start Command:** dejar vacíos (los define Docker).
- El contenedor escucha en el puerto `PORT` de Render (por defecto 10000).

No hace falta crear una carpeta `web/`: el archivo `index.html` está en la raíz y el Dockerfile lo copia directamente.

## Abrir el proyecto Godot

1. Instala Godot 4.3 o una versión 4.x compatible.
2. Descarga este repositorio o clónalo.
3. En Godot, selecciona **Importar** y abre la carpeta del proyecto.
4. Selecciona `project.godot` y ejecuta con F6/F5.

La escena principal utiliza el script `res://game.gd`.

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

## Estado del proyecto

La demo web es un prototipo jugable independiente del proyecto Godot. El APK todavía no está exportado. Faltan pruebas dentro de Godot, modelos 3D definitivos, animaciones, sonidos, mejoras de combate y pruebas en dispositivos Android antes de considerarlo una versión final.

Render publica la demo web; no compila ni genera el APK de Godot.
