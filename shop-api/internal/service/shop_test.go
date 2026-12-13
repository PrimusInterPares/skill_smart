package service_test

import (
	"context"
	"errors"
	"testing"

	"shop-api/internal/domain"
	"shop-api/internal/service"

	"github.com/google/uuid"
)

type mockUserRepo struct {
	users map[uuid.UUID]*domain.User
}

func (m *mockUserRepo) Create(_ context.Context, u *domain.User) error {
	for _, existing := range m.users {
		if existing.Email == u.Email {
			return domain.ErrAlreadyExists
		}
	}

	u.ID = uuid.New()
	m.users[u.ID] = u

	return nil
}

func (m *mockUserRepo) GetByID(_ context.Context, id uuid.UUID) (*domain.User, error) {
	u, ok := m.users[id]
	if !ok {
		return nil, domain.ErrNotFound
	}

	return u, nil
}

func (m *mockUserRepo) Deposit(_ context.Context, userID uuid.UUID, amount int64) (*domain.User, error) {
	u, ok := m.users[userID]
	if !ok {
		return nil, domain.ErrNotFound
	}

	u.Balance += amount

	return u, nil
}

type mockOrderRepo struct {
	userRepo *mockUserRepo
}

func (m *mockOrderRepo) CreateWithBalanceDeduction(_ context.Context, order *domain.Order) error {
	u, ok := m.userRepo.users[order.UserID]
	if !ok {
		return domain.ErrNotFound
	}

	if u.Balance < order.Amount {
		return domain.ErrInsufficientFunds
	}

	u.Balance -= order.Amount
	order.ID = uuid.New()

	return nil
}

func (m *mockOrderRepo) ListByUserID(_ context.Context, _ uuid.UUID) ([]domain.Order, error) {
	return nil, nil
}

func TestShopService(t *testing.T) {
	ctx := context.Background()
	userRepo := &mockUserRepo{users: make(map[uuid.UUID]*domain.User)}
	orderRepo := &mockOrderRepo{userRepo: userRepo}
	svc := service.NewShopService(userRepo, orderRepo)

	t.Run("happy path: create, deposit and order", func(t *testing.T) {
		user, err := svc.CreateUser(ctx, "alex@example.com", "Alex", 1000)
		if err != nil {
			t.Fatalf("unexpected error: %v", err)
		}

		updated, err := svc.Deposit(ctx, user.ID, 500)
		if err != nil || updated.Balance != 1500 {
			t.Fatalf("expected balance 1500, got %d (err: %v)", updated.Balance, err)
		}

		order, err := svc.CreateOrder(ctx, user.ID, 1200)
		if err != nil || order.ID == uuid.Nil {
			t.Fatalf("expected order created, got err: %v", err)
		}
		if user.Balance != 300 {
			t.Fatalf("expected remaining balance 300, got %d", user.Balance)
		}
	})

	t.Run("insufficient funds", func(t *testing.T) {
		user, _ := svc.CreateUser(ctx, "poor@example.com", "Poor", 100)
		_, err := svc.CreateOrder(ctx, user.ID, 500)
		if !errors.Is(err, domain.ErrInsufficientFunds) {
			t.Fatalf("expected ErrInsufficientFunds, got %v", err)
		}
	})

	t.Run("invalid input validation", func(t *testing.T) {
		_, err := svc.CreateUser(ctx, "   ", "Name", 100)
		if !errors.Is(err, service.ErrInvalidInput) {
			t.Fatalf("expected ErrInvalidInput on empty email, got %v", err)
		}
	})

	t.Run("edge cases and getters", func(t *testing.T) {
		user, _ := svc.CreateUser(ctx, "edge@example.com", "Edge", 500)

		gotUser, err := svc.GetUser(ctx, user.ID)
		if err != nil || gotUser.Email != "edge@example.com" {
			t.Fatalf("expected user edge@example.com, got %v (err: %v)", gotUser, err)
		}

		if _, err := svc.Deposit(ctx, user.ID, -100); !errors.Is(err, service.ErrInvalidInput) {
			t.Errorf("expected ErrInvalidInput on negative deposit, got %v", err)
		}

		if _, err := svc.CreateOrder(ctx, user.ID, 0); !errors.Is(err, service.ErrInvalidInput) {
			t.Errorf("expected ErrInvalidInput on zero order, got %v", err)
		}

		orders, err := svc.GetUserOrders(ctx, user.ID)
		if err != nil || len(orders) != 0 {
			t.Errorf("expected 0 orders, got %d (err: %v)", len(orders), err)
		}
	})
}
