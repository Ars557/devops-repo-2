# syntax=docker/dockerfile:1
# Контекст сборки — корень репозитория (см. docker-compose.yml), чтобы
# в один образ попали и Go-бинарник, и статичный frontend.

# ---------- Этап 1: сборка ----------
# Тяжёлый образ с компилятором Go нужен только здесь и в финальный образ не попадёт.
FROM golang:1.22-alpine AS builder

WORKDIR /build

# Сначала копируем только файлы зависимостей: пока go.mod/go.sum не меняются,
# слой с go mod download берётся из кэша, и пересборка после правки кода идёт за секунды.
COPY backend/go.mod backend/go.sum ./
RUN go mod download

# Теперь исходники. Изменение main.go инвалидирует кэш только начиная с этого слоя.
COPY backend/ .

# CGO_ENABLED=0 — статический бинарник без зависимости от glibc, поэтому он
# запускается в distroless/static. -s -w убирают отладочную информацию (образ меньше).
RUN CGO_ENABLED=0 GOOS=linux go build -trimpath -ldflags="-s -w" -o /out/app .

# ---------- Этап 2: исполнение ----------
# distroless/static: нет shell, apk/apt и компилятора — минимальная поверхность атаки.
# Тег :nonroot означает, что процесс запускается под непривилегированным пользователем.
FROM gcr.io/distroless/static-debian12:nonroot

WORKDIR /app

# Из этапа сборки забираем только готовый бинарник.
COPY --from=builder /out/app /app/app
# Frontend запекается в образ: образ самодостаточен и не зависит от файлов хоста.
COPY frontend/ /app/static/

ENV HTTP_PORT=8080 \
    STATIC_DIR=/app/static

# Явно фиксируем non-root (UID 65532 = nonroot в distroless), даже если базовый образ сменят.
USER nonroot:nonroot

# EXPOSE только документирует порт; публикация делается через ports в Compose.
EXPOSE 8080

# В образе нет curl/wget, поэтому healthcheck выполняет сам бинарник.
HEALTHCHECK --interval=10s --timeout=3s --start-period=10s --retries=3 \
    CMD ["/app/app", "healthcheck"]

# ENTRYPOINT фиксирует «что запускать», CMD можно переопределить при docker run.
ENTRYPOINT ["/app/app"]
