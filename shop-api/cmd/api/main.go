package main

import (
	"context"
	"errors"
	"log/slog"
	"net/http"
	"os"
	"os/signal"
	"syscall"
	"time"

	"shop-api/internal/handler"
	"shop-api/internal/middleware"
	"shop-api/internal/repository/postgres"
	"shop-api/internal/service"

	"github.com/jackc/pgx/v5/pgxpool"
)

func main() {
	// 1. Структурный JSON-логгер из стандартной библиотеки
	logger := slog.New(slog.NewJSONHandler(os.Stdout, &slog.HandlerOptions{
		Level: slog.LevelInfo,
	}))
	slog.SetDefault(logger)

	// 2. Контекст, который автоматически отменится при получении SIGINT (Ctrl+C) или SIGTERM (Docker stop)
	ctx, stop := signal.NotifyContext(context.Background(), os.Interrupt, syscall.SIGTERM)
	defer stop()

	dsn := "postgres://shop_user:shop_password@localhost:54321/shop_db?sslmode=disable"
	pool, err := pgxpool.New(ctx, dsn)
	if err != nil {
		logger.Error("failed to create db pool", slog.Any("error", err))
		os.Exit(1)
	}
	defer pool.Close()

	if err := pool.Ping(ctx); err != nil {
		logger.Error("failed to ping db", slog.Any("error", err))
		os.Exit(1)
	}

	// 3. Сборка слоев
	userRepo := postgres.NewUserRepo(pool)
	orderRepo := postgres.NewOrderRepo(pool)
	shopService := service.NewShopService(userRepo, orderRepo)
	shopHandler := handler.NewShopHandler(shopService)

	// 3.1. Защищенный роутер для бизнес-эндпоинтов
	apiMux := http.NewServeMux()
	shopHandler.RegisterRoutes(apiMux)

	// Оборачиваем весь apiMux в проверку API-ключа
	protectedAPI := middleware.APIKeyAuth("super-secret-key")(apiMux)

	// 3.2. Публичный корневой роутер
	rootMux := http.NewServeMux()
	rootMux.HandleFunc("GET /ping", func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Content-Type", "application/json")
		_, _ = w.Write([]byte(`{"status":"ok"}`))
	})
	// Все остальные пути ("/") пробрасываем в защищенный sub-mux
	rootMux.Handle("/", protectedAPI)

	// 3.3. Общие middleware (Logger и Recoverer) вешаем поверх корневого роутера,
	// чтобы логировались и 401-е ошибки, и /ping
	var httpHandler http.Handler = rootMux
	httpHandler = middleware.Logger(logger)(httpHandler)
	httpHandler = middleware.Recoverer(logger)(httpHandler)

	// 5. Настройка HTTP-сервера с защитными таймаутами
	srv := &http.Server{
		Addr:         ":8080",
		Handler:      httpHandler,
		ReadTimeout:  5 * time.Second,
		WriteTimeout: 10 * time.Second,
		IdleTimeout:  60 * time.Second,
	}

	// 6. Запускаем сервер в отдельной горутине, чтобы main мог ждать сигнал остановки
	go func() {
		logger.Info("server starting", slog.String("addr", srv.Addr))
		if err := srv.ListenAndServe(); err != nil && !errors.Is(err, http.ErrServerClosed) {
			logger.Error("server failed", slog.Any("error", err))
			os.Exit(1)
		}
	}()

	// Блокируемся здесь, пока не придет SIGINT или SIGTERM
	<-ctx.Done()
	logger.Info("shutting down server gracefully...")

	// Даем активным запросам до 10 секунд на завершение
	shutdownCtx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
	defer cancel()

	if err := srv.Shutdown(shutdownCtx); err != nil {
		logger.Error("graceful shutdown failed", slog.Any("error", err))
	}

	logger.Info("server stopped")
}
