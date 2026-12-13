# Shop API

Транзакционный REST API сервис управления пользователями, балансами и заказами на **Go 1.26** и **PostgreSQL 18**.

Проект спроектирован по принципам слоистой архитектуры (Clean Architecture) с полным разделением транспорта, бизнес-логики и слоя хранения данных, а также содержит две взаимозаменяемые реализации репозиториев: на чистом SQL (**`pgx/v5`**) и ORM (**`GORM`**).

## Технологический стек

* **Язык:** Go 1.26 (стандартный роутер `net/http` с паттернами методов и параметров пути, Sub-mux)
* **База данных:** PostgreSQL 18 (нативная генерация сортируемых по времени первичных ключей `uuidv7()`, хранение денежных сумм в `BIGINT`)
* **Драйвер БД / ORM:** `jackc/pgx/v5` (`pgxpool`) + альтернативная реализация на `gorm.io/gorm`
* **Наблюдаемость и безопасность:**
  * Структурное JSON-логирование (`log/slog`)
  * Middleware: `Recoverer` (перехват паник со стектрейсом), `Logger`, `APIKeyAuth` (проверка `X-API-Key` в постоянном времени через `crypto/subtle`)
  * `Graceful Shutdown` через `signal.NotifyContext`
* **Инфраструктура и качество кода:** Multi-stage `Dockerfile` (Alpine), `docker-compose`, unit- и интеграционные тесты (`testing`, `httptest`, `-race`), `golangci-lint`

---

## Архитектура проекта

Зависимости направлены строго сверху вниз (`handler` → `service` → `repository` → `domain`):

```text
shop-api/
├── cmd/api/main.go                  # Точка входа, DI-сборка, Sub-mux, Graceful Shutdown
├── migrations/001_init.sql          # SQL-миграции (users, orders, uuidv7, CHECK-ограничения)
├── internal/
│   ├── domain/models.go             # Доменные сущности (User, Order) и sentinel-ошибки
│   ├── middleware/                  # HTTP middleware (Logger, Recoverer, APIKeyAuth) + тесты
│   ├── repository/
│   │   ├── repository.go            # Контракты (интерфейсы) репозиториев
│   │   ├── postgres/                # Реализация на Raw SQL (pgx/v5 + транзакции FOR UPDATE)
│   │   └── gorm/                    # Альтернативная реализация на GORM
│   ├── service/                     # Бизнес-логика и валидация + unit-тесты с моками
│   └── handler/                     # HTTP-хендлеры, DTO, маппинг ошибок + httptest
├── Dockerfile                       # Многоступенчатая сборка минимального образа (~18 МБ)
└── docker-compose.yml               # PostgreSQL 18 + API сервис с healthcheck
```

---

## Быстрый запуск (Docker Compose)

1. Запустите PostgreSQL 18 и API-сервер одной командой:
   ```bash
   docker compose up -d --build
   ```
2. Проверьте статус контейнеров (таблицы создадутся автоматически из `migrations/001_init.sql`):
   ```bash
   docker ps
   ```

### Переменные окружения

| Переменная | По умолчанию | Описание |
| :--- | :--- | :--- |
| `DATABASE_URL` | `postgres://shop_user:shop_password@localhost:54321/shop_db?sslmode=disable` | Строка подключения к PostgreSQL |
| `API_SECRET_KEY` | `super-secret-key` | Секретный ключ для заголовка `X-API-Key` |

---

## API Эндпоинты

Все маршруты, кроме `GET /ping`, защищены проверкой заголовка `X-API-Key`.

### 1. Проверка работоспособности (публичный)
```bash
curl -i http://localhost:8080/ping
```

### 2. Создание пользователя (`POST /users`)
Баланс передается в минимальных единицах (копейках/тыыйынах/центах).
```bash
curl -i -X POST http://localhost:8080/users \
  -H "Content-Type: application/json" \
  -H "X-API-Key: super-secret-key" \
  -d '{"email":"alex@example.com","name":"Alex","initial_balance":10000}'
```

### 3. Получение профиля пользователя (`GET /users/{id}`)
```bash
curl -i http://localhost:8080/users/<USER_ID> \
  -H "X-API-Key: super-secret-key"
```

### 4. Пополнение баланса (`POST /users/{id}/deposit`)
Атомарное пополнение баланса на стороне БД.
```bash
curl -i -X POST http://localhost:8080/users/<USER_ID>/deposit \
  -H "Content-Type: application/json" \
  -H "X-API-Key: super-secret-key" \
  -d '{"amount":5000}'
```

### 5. Создание заказа со списанием средств (`POST /users/{id}/orders`)
Выполняется в транзакции с блокировкой строки пользователя (`SELECT ... FOR UPDATE`), исключая гонку данных при параллельных запросах.
```bash
curl -i -X POST http://localhost:8080/users/<USER_ID>/orders \
  -H "Content-Type: application/json" \
  -H "X-API-Key: super-secret-key" \
  -d '{"amount":3500}'
```

### 6. Список заказов пользователя (`GET /users/{id}/orders`)
Возвращает заказы, отсортированные от новых к старым по `id` (`uuidv7`).
```bash
curl -i http://localhost:8080/users/<USER_ID>/orders \
  -H "X-API-Key: super-secret-key"
```

---

## Тестирование и линтер

Для запуска всех unit- и интеграционных тестов (с детектором гонок `-race` и подсчетом покрытия):
```bash
# Убедитесь, что контейнер shop_postgres запущен для интеграционных тестов репозиториев
go test -v -race -p 1 -cover ./...
```

Запуск линтера:
```bash
golangci-lint run
```

