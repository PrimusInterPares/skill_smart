package gorm

import (
	"context"
	"errors"
	"fmt"
	"time"

	"shop-api/internal/domain"

	"github.com/google/uuid"
	"gorm.io/gorm"
	"gorm.io/gorm/clause"
)

type orderModel struct {
	ID        uuid.UUID `gorm:"type:uuid;default:uuidv7();primaryKey"`
	UserID    uuid.UUID `gorm:"type:uuid;not null"`
	Amount    int64     `gorm:"not null"`
	Status    string    `gorm:"not null"`
	CreatedAt time.Time `gorm:"autoCreateTime"`
}

func (orderModel) TableName() string {
	return "orders"
}

type OrderRepo struct {
	db *gorm.DB
}

func NewOrderRepo(db *gorm.DB) *OrderRepo {
	return &OrderRepo{db: db}
}

func (r *OrderRepo) CreateWithBalanceDeduction(ctx context.Context, order *domain.Order) error {
	return r.db.WithContext(ctx).Transaction(func(tx *gorm.DB) error {
		return r.createOrderInTx(tx, order)
	})
}

func (r *OrderRepo) createOrderInTx(tx *gorm.DB, order *domain.Order) error {
	var u userModel
	err := tx.Clauses(clause.Locking{Strength: "UPDATE"}).
		First(&u, "id = ?", order.UserID).Error

	if errors.Is(err, gorm.ErrRecordNotFound) {
		return domain.ErrNotFound
	}
	if err != nil {
		return fmt.Errorf("gorm lock user: %w", err)
	}
	if u.Balance < order.Amount {
		return domain.ErrInsufficientFunds
	}

	err = tx.Model(&userModel{}).
		Where("id = ?", order.UserID).
		Update("balance", gorm.Expr("balance - ?", order.Amount)).Error
	if err != nil {
		return fmt.Errorf("gorm update balance: %w", err)
	}

	m := orderModel{
		UserID: order.UserID,
		Amount: order.Amount,
		Status: order.Status,
	}
	if err := tx.Create(&m).Error; err != nil {
		return fmt.Errorf("gorm create order: %w", err)
	}

	order.ID = m.ID
	order.CreatedAt = m.CreatedAt
	return nil
}

func (r *OrderRepo) ListByUserID(ctx context.Context, userID uuid.UUID) ([]domain.Order, error) {
	var models []orderModel
	err := r.db.WithContext(ctx).
		Where("user_id = ?", userID).
		Order("id DESC").
		Find(&models).Error
	if err != nil {
		return nil, fmt.Errorf("gorm list orders: %w", err)
	}

	orders := make([]domain.Order, len(models))
	for i, m := range models {
		orders[i] = domain.Order{
			ID:        m.ID,
			UserID:    m.UserID,
			Amount:    m.Amount,
			Status:    m.Status,
			CreatedAt: m.CreatedAt,
		}
	}
	return orders, nil
}
