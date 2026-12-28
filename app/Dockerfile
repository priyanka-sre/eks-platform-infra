FROM nginxinc/nginx-unprivileged:1.29-alpine
COPY index.html /usr/share/nginx/html/index.html
USER 101
HEALTHCHECK CMD wget -q -O /dev/null http://127.0.0.1:8080/ || exit 1
