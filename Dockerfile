FROM ghcr.io/cirruslabs/flutter:stable AS build
WORKDIR /app

# Keep the container SDK aligned with the current stable SDK used by CI.
RUN flutter channel stable && flutter upgrade --force

COPY . .

# Generate web scaffolding without triggering dependency resolution too early.
RUN flutter create --project-name momken_quran --platforms=web --no-pub .
RUN dart run sqflite_common_ffi_web:setup
RUN flutter pub get
RUN flutter build web --release --wasm

FROM nginx:alpine
COPY --from=build /app/build/web /usr/share/nginx/html
RUN cat > /etc/nginx/conf.d/default.conf <<'EOF'
server {
    listen 80;
    server_name _;
    root /usr/share/nginx/html;
    index index.html;

    location / {
        try_files $uri $uri/ /index.html;
    }

    location ~* \.(js|css|png|jpg|jpeg|gif|svg|woff2?)$ {
        expires 7d;
        add_header Cache-Control "public";
        try_files $uri =404;
    }
}
EOF
EXPOSE 80
