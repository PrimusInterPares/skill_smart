// Package service defines ...
package service

import (
	"context"
	"errors"
	"strings"

	"shop-api/internal/domain"
	"shop-api/internal/repository"

	"github.com/google/uuid"
)

var ErrInvalidInput = errors.New("invalid input")

type ShopService struct {
	users  repository.UserRepository
	orders repository.OrderRepository
}

func NewShopService(users repository.UserRepository, orders repository.OrderRepository) *ShopService {
	return &ShopService{users: users, orders: orders}
}

func (s *ShopService) CreateUser(ctx context.Context, email, name string, initialBalance int64) (*domain.User, error) {
	if strings.TrimSpace(email) == "" || strings.TrimSpace(name) == "" || initialBalance < 0 {
		return nil, ErrInvalidInput
	}

	user := &domain.User{
		Email:   strings.TrimSpace(email),
		Name:    strings.TrimSpace(name),
		Balance: initialBalance,
	}

	if err := s.users.Create(ctx, user); err != nil {
		return nil, err
	}

	return user, nil
}

func (s *ShopService) Deposit(ctx context.Context, userID uuid.UUID, amount int64) (*domain.User, error) {
	if amount <= 0 {
		return nil, ErrInvalidInput
	}

	user, err := s.users.Deposit(ctx, userID, amount)

	return user, err
}

func (s *ShopService) GetUser(ctx context.Context, id uuid.UUID) (*domain.User, error) {
	return s.users.GetByID(ctx, id)
}

func (s *ShopService) CreateOrder(ctx context.Context, userID uuid.UUID, amount int64) (*domain.Order, error) {
	if amount <= 0 {
		return nil, ErrInvalidInput
	}

	order := &domain.Order{
		UserID: userID,
		Amount: amount,
		Status: "paid",
	}

	if err := s.orders.CreateWithBalanceDeduction(ctx, order); err != nil {
		return nil, err
	}

	return order, nil
}

func (s *ShopService) GetUserOrders(ctx context.Context, userID uuid.UUID) ([]domain.Order, error) {
	return s.orders.ListByUserID(ctx, userID)
}
