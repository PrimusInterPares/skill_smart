package gorm_test

import (
	"context"
	"errors"
	"os"
	"testing"

	"shop-api/internal/domain"
	gormrepo "shop-api/internal/repository/gorm"

	"github.com/google/uuid"
	"gorm.io/driver/postgres"
	"gorm.io/gorm"
	"gorm.io/gorm/logger"
)

func setupGormDB(t *testing.T) *gorm.DB {
	t.Helper()

	dsn := os.Getenv("TEST_DATABASE_URL")
	if dsn == "" {
		dsn = "postgres://shop_user:shop_password@localhost:54321/shop_db?sslmode=disable"
	}

	db, err := gorm.Open(postgres.Open(dsn), &gorm.Config{
		Logger: logger.Default.LogMode(logger.Silent),
	})
	if err != nil {
		t.Skipf("skipping gorm integration test: %v", err)
	}

	if err := db.Exec("TRUNCATE TABLE orders, users CASCADE").Error; err != nil {
		t.Skipf("postgres is not reachable: %v", err)
	}

	return db
}

func TestGormRepositories(t *testing.T) {
	db := setupGormDB(t)
	ctx := context.Background()

	userRepo := gormrepo.NewUserRepo(db)
	orderRepo := gormrepo.NewOrderRepo(db)

	user := &domain.User{Email: "gorm_test@example.com", Name: "Gorm", Balance: 1000}
	if err := userRepo.Create(ctx, user); err != nil {
		t.Fatalf("create user: %v", err)
	}

	updated, err := userRepo.Deposit(ctx, user.ID, 500)
	if err != nil || updated.Balance != 1500 {
		t.Fatalf("expected 1500, got %d (err: %v)", updated.Balance, err)
	}

	got, err := userRepo.GetByID(ctx, user.ID)
	if err != nil || got.Email != user.Email {
		t.Fatalf("get user failed: %v", err)
	}

	order := &domain.Order{UserID: user.ID, Amount: 600, Status: "paid"}
	if err := orderRepo.CreateWithBalanceDeduction(ctx, order); err != nil {
		t.Fatalf("create order: %v", err)
	}

	err = orderRepo.CreateWithBalanceDeduction(ctx, &domain.Order{UserID: user.ID, Amount: 5000})
	if !errors.Is(err, domain.ErrInsufficientFunds) {
		t.Errorf("expected ErrInsufficientFunds, got %v", err)
	}

	orders, err := orderRepo.ListByUserID(ctx, user.ID)
	if err != nil || len(orders) != 1 {
		t.Errorf("expected 1 order, got %d (err: %v)", len(orders), err)
	}

	if _, err := userRepo.GetByID(ctx, uuid.New()); !errors.Is(err, domain.ErrNotFound) {
		t.Errorf("expected ErrNotFound, got %v", err)
	}
}
