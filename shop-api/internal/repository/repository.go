// Package repository defines ...
package repository

import (
	"context"

	"shop-api/internal/domain"

	"github.com/google/uuid"
)

type UserRepository interface {
	Create(ctx context.Context, user *domain.User) error
	Deposit(ctx context.Context, userID uuid.UUID, amount int64) (*domain.User, error)
	GetByID(ctx context.Context, id uuid.UUID) (*domain.User, error)
}

type OrderRepository interface {
	CreateWithBalanceDeduction(ctx context.Context, order *domain.Order) error
	ListByUserID(ctx context.Context, userID uuid.UUID) ([]domain.Order, error)
}
