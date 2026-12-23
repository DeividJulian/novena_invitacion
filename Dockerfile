# Dockerfile para Flutter Web en Vercel
FROM cirrusci/flutter:3.19.0 AS build

WORKDIR /app

# Copiar archivos de dependencias primero (para cache)
COPY pubspec.yaml pubspec.lock ./

# Obtener dependencias
RUN flutter pub get

# Copiar resto del código
COPY . .

# Build web release
RUN flutter build web --release --web-renderer canvaskit

# Stage final: nginx para servir archivos estáticos
FROM nginx:alpine

# Copiar build de Flutter
COPY --from=build /app/build/web /usr/share/nginx/html

# Copiar config de nginx para SPA (rewrites)
COPY nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 8080

CMD ["nginx", "-g", "daemon off;"]