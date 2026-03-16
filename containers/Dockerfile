# =============================================================================
# Dockerfile — Portfolio Astro + Nginx HTTPS + BasicAuth
# Imagen: <ACR_LOGIN_SERVER>/portfolio-astro:casopractico2
# Compatible con Docker y Podman
# =============================================================================

# ---------------------------------------------------------------------------
# Stage 1: Builder — Node LTS (construye el proyecto Astro)
# ---------------------------------------------------------------------------
FROM node:lts-alpine AS builder

WORKDIR /app

# Copiar manifiestos de dependencias primero (aprovecha caché de capas)
COPY portfolio-astro/package*.json ./

# Instalar dependencias de producción + desarrollo (necesarias para el build)
RUN npm ci

# Copiar el resto del proyecto Astro
COPY portfolio-astro/ ./

# Construir el sitio estático → genera /app/dist
RUN npm run build

# ---------------------------------------------------------------------------
# Stage 2: Runtime — Nginx stable (sirve el dist con HTTPS + BasicAuth)
# ---------------------------------------------------------------------------
FROM nginx:stable-alpine AS runtime

# Instalar openssl (certs) y apache2-utils (htpasswd)
RUN apk add --no-cache openssl apache2-utils

# ---- Argumentos de build (sobrescribibles en tiempo de build) ----
ARG HTPASSWD_USER=admin
ARG HTPASSWD_PASS=changeme
ARG CERT_SUBJ="/C=ES/ST=Spain/L=Madrid/O=Portfolio/OU=DevOps/CN=localhost"

# ---- Certificado x.509 autofirmado ----
RUN mkdir -p /etc/nginx/certs && \
    openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
      -keyout /etc/nginx/certs/tls.key \
      -out    /etc/nginx/certs/tls.crt \
      -subj   "${CERT_SUBJ}"

# ---- Archivo htpasswd con bcrypt (-B) ----
RUN mkdir -p /etc/nginx/auth && \
    htpasswd -cbB /etc/nginx/auth/.htpasswd "${HTPASSWD_USER}" "${HTPASSWD_PASS}"

# ---- Configuración de Nginx ----
COPY nginx.conf /etc/nginx/nginx.conf

# ---- Contenido estático (dist de Astro) ----
COPY --from=builder /app/dist /usr/share/nginx/html

# Permisos correctos para nginx (usuario nginx en alpine)
RUN chown -R nginx:nginx /usr/share/nginx/html && \
    chmod -R 755 /usr/share/nginx/html

EXPOSE 80 443

CMD ["nginx", "-g", "daemon off;"]
