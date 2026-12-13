package postgres_test

import (
	"context"
	"errors"
	"os"
	"sync"
	"testing"

	"shop-api/internal/domain"
	"shop-api/internal/repository/postgres"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgxpool"
)

func setupTestDB(t *testing.T) *pgxpool.Pool {
	t.Helper()

	dsn := os.Getenv("TEST_DATABASE_URL")
	if dsn == "" {
		dsn = "postgres://shop_user:shop_password@localhost:54321/shop_db?sslmode=disable"
	}

	ctx := context.Background()
	pool, err := pgxpool.New(ctx, dsn)
	if err != nil {
		t.Skipf("skipping postgres integration test: %v", err)
	}
	if err := pool.Ping(ctx); err != nil {
		pool.Close()
		t.Skipf("postgres is not reachable: %v", err)
	}

	// Очищаем таблицы перед прогоном тестов
	_, err = pool.Exec(ctx, "TRUNCATE TABLE orders, users CASCADE")
	if err != nil {
		pool.Close()
		t.Fatalf("failed to truncate tables: %v", err)
	}

	t.Cleanup(func() {
		pool.Close()
	})

	return pool
}

func TestPostgresRepositories(t *testing.T) {
	pool := setupTestDB(t)
	ctx := context.Background()

	userRepo := postgres.NewUserRepo(pool)
	orderRepo := postgres.NewOrderRepo(pool)

	t.Run("user CRUD and deposit", func(t *testing.T) {
		user := &domain.User{
			Email:   "pg@example.com",
			Name:    "PG User",
			Balance: 1000,
		}
		if err := userRepo.Create(ctx, user); err != nil {
			t.Fatalf("create user: %v", err)
		}
		if user.ID == uuid.Nil {
			t.Fatal("expected generated uuidv7, got Nil")
		}

		// Дубликат email -> ErrAlreadyExists
		dup := &domain.User{Email: "pg@example.com", Name: "Dup", Balance: 0}
		if err := userRepo.Create(ctx, dup); !errors.Is(err, domain.ErrAlreadyExists) {
			t.Errorf("expected ErrAlreadyExists, got %v", err)
		}

		// Пополнение баланса
		updated, err := userRepo.Deposit(ctx, user.ID, 500)
		if err != nil || updated.Balance != 1500 {
			t.Fatalf("expected balance 1500, got %d (err: %v)", updated.Balance, err)
		}

		// Несуществующий юзер
		if _, err := userRepo.GetByID(ctx, uuid.New()); !errors.Is(err, domain.ErrNotFound) {
			t.Errorf("expected ErrNotFound, got %v", err)
		}
	})

	t.Run("concurrent orders race condition protection (FOR UPDATE)", func(t *testing.T) {
		user := &domain.User{
			Email:   "race@example.com",
			Name:    "Racer",
			Balance: 1000,
		}
		if err := userRepo.Create(ctx, user); err != nil {
			t.Fatalf("create user: %v", err)
		}

		var wg sync.WaitGroup
		errs := make([]error, 2)

		// Запускаем 2 параллельных списания по 700 при балансе 1000
		for i := range 2 {
			wg.Add(1)
			go func(idx int) {
				defer wg.Done()
				order := &domain.Order{
					UserID: user.ID,
					Amount: 700,
					Status: "paid",
				}
				errs[idx] = orderRepo.CreateWithBalanceDeduction(ctx, order)
			}(i)
		}
		wg.Wait()

		successCount := 0
		insufficientCount := 0
		for _, err := range errs {
			if err == nil {
				successCount++
				continue
			}

			if errors.Is(err, domain.ErrInsufficientFunds) {
				insufficientCount++
				continue
			}

			t.Fatalf("unexpected error: %v", err)
		}

		if successCount != 1 || insufficientCount != 1 {
			t.Fatalf("expected 1 success and 1 insufficient funds, got success=%d, insufficient=%d",
				successCount,
				insufficientCount)
		}

		// Проверяем список заказов и остаток баланса (должно остаться 300)
		gotUser, _ := userRepo.GetByID(ctx, user.ID)
		if gotUser.Balance != 300 {
			t.Errorf("expected balance 300, got %d", gotUser.Balance)
		}

		orders, err := orderRepo.ListByUserID(ctx, user.ID)
		if err != nil || len(orders) != 1 {
			t.Errorf("expected 1 order, got %d (err: %v)", len(orders), err)
		}
	})
}
