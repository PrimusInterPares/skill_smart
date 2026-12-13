package middleware_test

import (
	"io"
	"log/slog"
	"net/http"
	"net/http/httptest"
	"testing"

	"shop-api/internal/middleware"
)

func TestAPIKeyAuth(t *testing.T) {
	dummyHandler := http.HandlerFunc(func(w http.ResponseWriter, _ *http.Request) {
		w.WriteHeader(http.StatusOK)
		_, _ = w.Write([]byte("secret data"))
	})

	tests := []struct {
		name           string
		secretKey      string
		headerKey      string
		expectedStatus int
	}{
		{
			name:           "valid api key",
			secretKey:      "my-secret",
			headerKey:      "my-secret",
			expectedStatus: http.StatusOK,
		},
		{
			name:           "wrong api key",
			secretKey:      "my-secret",
			headerKey:      "wrong-key",
			expectedStatus: http.StatusUnauthorized,
		},
		{
			name:           "missing api key header",
			secretKey:      "my-secret",
			headerKey:      "",
			expectedStatus: http.StatusUnauthorized,
		},
		{
			name:           "empty server secret key blocks access",
			secretKey:      "",
			headerKey:      "",
			expectedStatus: http.StatusUnauthorized,
		},
	}

	for _, tc := range tests {
		t.Run(tc.name, func(t *testing.T) {
			handler := middleware.APIKeyAuth(tc.secretKey)(dummyHandler)

			req := httptest.NewRequest(http.MethodGet, "/test", http.NoBody)
			if tc.headerKey != "" {
				req.Header.Set("X-API-Key", tc.headerKey)
			}
			rec := httptest.NewRecorder()

			handler.ServeHTTP(rec, req)

			if rec.Code != tc.expectedStatus {
				t.Errorf("expected status %d, got %d", tc.expectedStatus, rec.Code)
			}
		})
	}
}

func TestLogger(t *testing.T) {
	discardLogger := slog.New(slog.NewTextHandler(io.Discard, nil))

	okHandler := http.HandlerFunc(func(w http.ResponseWriter, _ *http.Request) {
		w.WriteHeader(http.StatusAccepted)
	})

	handler := middleware.Logger(discardLogger)(okHandler)
	req := httptest.NewRequest(http.MethodGet, "/logged", http.NoBody)
	rec := httptest.NewRecorder()

	handler.ServeHTTP(rec, req)

	if rec.Code != http.StatusAccepted {
		t.Fatalf("expected 202, got %d", rec.Code)
	}
}

func TestRecoverer(t *testing.T) {
	// Отключаем вывод логов в консоль во время теста (пишем в io.Discard)
	discardLogger := slog.New(slog.NewTextHandler(io.Discard, nil))

	panicHandler := http.HandlerFunc(func(_ http.ResponseWriter, _ *http.Request) {
		panic("something went terribly wrong")
	})

	handler := middleware.Recoverer(discardLogger)(panicHandler)

	req := httptest.NewRequest(http.MethodGet, "/panic", http.NoBody)
	rec := httptest.NewRecorder()

	handler.ServeHTTP(rec, req)

	if rec.Code != http.StatusInternalServerError {
		t.Fatalf("expected 500 on panic, got %d", rec.Code)
	}
}
