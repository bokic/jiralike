# Stage 1: Build C++23 FastCGI Backend
FROM ubuntu:24.04 AS backend-builder
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential cmake git ca-certificates \
    libfcgi-dev libsqlite3-dev libjson-c-dev \
    && rm -rf /var/lib/apt/lists/*

RUN git clone --depth 1 https://github.com/bokic/cpp_ws_backend.git /tmp/cpp_ws_backend \
    && cmake -S /tmp/cpp_ws_backend -B /tmp/cpp_ws_backend/build \
        -DCMAKE_BUILD_TYPE=Release \
        -DCMAKE_INSTALL_PREFIX=/usr/local \
        -DCMAKE_INSTALL_LIBDIR=lib \
        -DBUILD_DEMOS=OFF \
    && cmake --build /tmp/cpp_ws_backend/build -j$(nproc) \
    && cmake --install /tmp/cpp_ws_backend/build \
    && rm -rf /tmp/cpp_ws_backend

WORKDIR /src
COPY CMakeLists.txt main.cpp ./
COPY cmake ./cmake
COPY src ./src
COPY db ./db
RUN cmake -B build -DCMAKE_BUILD_TYPE=Release \
    && cmake --build build --target jiralike -j$(nproc)

# Stage 2: Build Angular SPA Frontend
FROM node:22-alpine AS frontend-builder
WORKDIR /web
COPY web/package*.json ./
RUN npm ci
COPY web/ ./
RUN npm run build

# Stage 3: Runtime Image (Nginx + FastCGI Backend)
FROM ubuntu:24.04
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
    nginx ca-certificates libfcgi0t64 libsqlite3-0 libjson-c5 \
    && rm -rf /var/lib/apt/lists/*

COPY --from=backend-builder /usr/local/lib/libws_backend.so* /usr/local/lib/
RUN ldconfig

WORKDIR /opt/jiralike
COPY --from=backend-builder /src/jiralike /opt/jiralike/jiralike
COPY db/migrations /opt/jiralike/db/migrations
COPY --from=frontend-builder /web/dist/web/browser /opt/jiralike-fe
COPY nginx/000-jiralike.com /etc/nginx/sites-available/default

RUN mkdir -p /var/lib/jiralike/db /var/lib/jiralike/blobs

EXPOSE 80
CMD ["sh", "-c", "/opt/jiralike/jiralike -n 127.0.0.1:9002 -w 4 -d /var/lib/jiralike/db/jiralike.db -u /var/lib/jiralike/blobs & exec nginx -g 'daemon off;'"]
