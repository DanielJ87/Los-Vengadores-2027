# Publica la demo web 3D en Render usando el puerto PORT de la plataforma.
FROM nginx:1.27-alpine

ENV PORT=10000

COPY index.html /usr/share/nginx/html/index.html
COPY nginx.conf.template /etc/nginx/templates/default.conf.template

EXPOSE 10000
