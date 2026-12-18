# Servidor web para una exportación HTML5 de Godot.
# Antes de construir la imagen, exportá el proyecto desde Godot a la carpeta web/.
FROM nginx:1.27-alpine
COPY web/ /usr/share/nginx/html/
EXPOSE 80
