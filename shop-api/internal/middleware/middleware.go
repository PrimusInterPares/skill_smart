// Package middleware provides HTTP middlewares for logging and panic recovery.
package middleware

import (
	"crypto/subtle"
	"log/slog"
	"net/http"
	"runtime/debug"
	"time"
)

// responseWriter — обёртка над стандартным http.ResponseWriter,
// чтобы перехватить HTTP-статус ответа для логирования.
type responseWriter struct {
	http.ResponseWriter
	status int
}

func (rw *responseWriter) WriteHeader(code int) {
	rw.status = code
	rw.ResponseWriter.WriteHeader(code)
}

// Logger логирует каждый входящий HTTP-запрос в структурном формате (slog).
func Logger(log *slog.Logger) func(http.Handler) http.Handler {
	return func(next http.Handler) http.Handler {
		return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
			start := time.Now()
			wrapped := &responseWriter{ResponseWriter: w, status: http.StatusOK}

			next.ServeHTTP(wrapped, r)

			log.Info("http request",
				slog.String("method", r.Method),
				slog.String("path", r.URL.Path),
				slog.Int("status", wrapped.status),
				slog.Duration("duration", time.Since(start)),
			)
		})
	}
}

// Recoverer перехватывает любую панику внутри хендлеров, логирует стектрейс
// и отдает клиенту 500 вместо падения всего сервера.
func Recoverer(log *slog.Logger) func(http.Handler) http.Handler {
	return func(next http.Handler) http.Handler {
		return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
			defer func() {
				if rec := recover(); rec != nil {
					log.Error("panic recovered",
						slog.Any("panic", rec),
						slog.String("stack", string(debug.Stack())),
					)
					http.Error(w, `{"error":"internal server error"}`, http.StatusInternalServerError)
				}
			}()

			next.ServeHTTP(w, r)
		})
	}
}

// APIKeyAuth проверяет заголовок X-API-Key из входящего запроса в постоянном времени,
// возвращает 401, если ключ пустой или не совпадает с secretKey.
func APIKeyAuth(secretKey string) func(http.Handler) http.Handler {
	// конвертация строки в байты делается один раз при старте сервера,
	// а не на каждый входящий HTTP-запрос.
	secretBytes := []byte(secretKey)

	return func(next http.Handler) http.Handler {
		return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
			apiKey := r.Header.Get("X-API-Key")

			// len(secretBytes) == 0 гарантирует, что если сервер запустили с пустым секретным ключом,
			// никто не сможет пройти авторизацию.
			if len(secretBytes) == 0 || subtle.ConstantTimeCompare([]byte(apiKey), secretBytes) != 1 {
				w.Header().Set("Content-Type", "application/json")
				w.WriteHeader(http.StatusUnauthorized)
				_, _ = w.Write([]byte(`{"error":"unauthorized"}`))

				return
			}

			next.ServeHTTP(w, r)
		})
	}
}
