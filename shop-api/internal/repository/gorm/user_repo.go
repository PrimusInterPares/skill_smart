// Package gorm implements repository interfaces using GORM ORM.
package gorm

import (
	"context"
	"errors"
	"fmt"
	"time"

	"shop-api/internal/domain"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5/pgconn"

	"gorm.io/gorm"
	"gorm.io/gorm/clause"
)

// userModel — отдельная модель для ORM, чтобы не тащить GORM-теги в чистый domain.
type userModel struct {
	ID        uuid.UUID `gorm:"type:uuid;default:uuidv7();primaryKey"`
	Email     string    `gorm:"uniqueIndex;not null"`
	Name      string    `gorm:"not null"`
	Balance   int64     `gorm:"not null"`
	CreatedAt time.Time `gorm:"autoCreateTime"`
}

func (userModel) TableName() string {
	return "users"
}

type UserRepo struct {
	db *gorm.DB
}

func NewUserRepo(db *gorm.DB) *UserRepo {
	return &UserRepo{db: db}
}

func (r *UserRepo) Create(ctx context.Context, user *domain.User) error {
	m := userModel{
		Email:   user.Email,
		Name:    user.Name,
		Balance: user.Balance,
	}

	err := r.db.WithContext(ctx).Create(&m).Error

	if err == nil {
		user.ID = m.ID
		user.CreatedAt = m.CreatedAt
		return nil
	}

	var pgErr *pgconn.PgError
	if errors.As(err, &pgErr) && pgErr.Code == "23505" {
		return domain.ErrAlreadyExists
	}

	return fmt.Errorf("gorm create user: %w", err)
}

func (r *UserRepo) Deposit(ctx context.Context, userID uuid.UUID, amount int64) (*domain.User, error) {
	var m userModel
	res := r.db.WithContext(ctx).
		Model(&m).
		Clauses(clause.Returning{}).
		Where("id = ?", userID).
		Update("balance", gorm.Expr("balance + ?", amount))

	if res.Error != nil {
		return nil, fmt.Errorf("gorm deposit: %w", res.Error)
	}

	if res.RowsAffected == 0 {
		return nil, domain.ErrNotFound
	}

	return &domain.User{
		ID:        m.ID,
		Email:     m.Email,
		Name:      m.Name,
		Balance:   m.Balance,
		CreatedAt: m.CreatedAt,
	}, nil
}

func (r *UserRepo) GetByID(ctx context.Context, id uuid.UUID) (*domain.User, error) {
	var m userModel
	err := r.db.WithContext(ctx).First(&m, "id = ?", id).Error

	if err == nil {
		return &domain.User{
			ID:        m.ID,
			Email:     m.Email,
			Name:      m.Name,
			Balance:   m.Balance,
			CreatedAt: m.CreatedAt,
		}, nil
	}

	if errors.Is(err, gorm.ErrRecordNotFound) {
		return nil, domain.ErrNotFound
	}

	return nil, fmt.Errorf("gorm get user: %w", err)
}
