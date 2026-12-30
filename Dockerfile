# Cirrus Labs stopped publishing updated Flutter images in May 2026.
# kwop/flutter is the maintained successor and tracks current stable Flutter.
FROM kwop/flutter:stable AS build
WORKDIR /app

COPY . .

RUN flutter create --project-name momken_quran --platforms=web --no-pub .
RUN dart run sqflite_common_ffi_web:setup
RUN flutter pub get
# Restore the exact QVP 0.8.0 web engine assets before Flutter bundles plugin assets.
RUN bash tool/prepare_qvp_web_engine.sh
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

    # Flutter's WebAssembly bootstrap imports the compiled app as an ES module.
    location ~* \.mjs$ {
        default_type application/javascript;
        expires 7d;
        add_header Cache-Control "public";
        try_files $uri =404;
    }

    # WebAssembly responses must use application/wasm.
    location ~* \.wasm$ {
        default_type application/wasm;
        expires 7d;
        add_header Cache-Control "public";
        try_files $uri =404;
    }

    location ~* \.(js|css|png|jpg|jpeg|gif|svg|woff2?)$ {
        expires 7d;
        add_header Cache-Control "public";
        try_files $uri =404;
    }
}
EOF
RUN nginx -t
EXPOSE 80
