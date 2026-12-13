# 1. Сборка бинарника
FROM golang:1.26-alpine AS builder

WORKDIR /app

# Настраиваем зеркало модулей для стабильной загрузки зависимостей
ENV GOPROXY=https://goproxy.cn,https://goproxy.io,direct

# Сначала копируем только go.mod и go.sum, Docker закеширует этот слой,
# чтобы не качать зависимости заново при каждом изменения .go файлов
COPY go.mod go.sum ./
RUN go mod download

# Теперь копируем весь исходный код и компилируем статический бинарник
COPY . .

# CGO_ENABLED=0 - отключает привязку к системным C-библиотекам (glibc),
# заставляет компилятор вшить всё внутрь бинарника,
# делая бинарник полностью автономным.
#
# -ldflags="-s -w" - удаляет таблицу символов и вырезает отладочную информацию (DWARF) из бинарника,
# уменьшая его размер на ~30%.
#
# -o /app/shop-api ./cmd/api - скомпилировать пакет из ./cmd/api
# и положить итоговый исполняемый файл по пути /app/shop-api.
RUN CGO_ENABLED=0 GOOS=linux go build -ldflags="-s -w" -o /app/shop-api ./cmd/api

# 2. Финальный минимальный образ
FROM alpine:3.21

WORKDIR /app

# Добавляем сертификаты (на случай внешних HTTPS-запросов) и создаём непривелигированного пользователя
RUN apk --no-cache add ca-certificates && \
  adduser -D -g '' appuser

COPY --from=builder /app/shop-api .

USER appuser

EXPOSE 8080

CMD ["./shop-api"]
