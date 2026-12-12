// Package postgres defines ...
package postgres

import (
	"context"
	"errors"
	"fmt"

	"shop-api/internal/domain"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgconn"
	"github.com/jackc/pgx/v5/pgxpool"
)

type UserRepo struct {
	pool *pgxpool.Pool
}

func NewUserRepo(pool *pgxpool.Pool) *UserRepo {
	return &UserRepo{pool: pool}
}

func (r *UserRepo) Create(ctx context.Context, user *domain.User) error {
	query := `
		INSERT INTO users (email, name, balance)
		VALUES ($1, $2, $3)
		RETURNING id, created_at
	`
	err := r.pool.QueryRow(ctx, query, user.Email, user.Name, user.Balance).
		Scan(&user.ID, &user.CreatedAt)

	if err == nil {
		return nil
	}

	// Проверяем код ошибки PostgreSQL: 23505 = unique_violation (дубликат email)
	var pgErr *pgconn.PgError
	if errors.As(err, &pgErr) && pgErr.Code == "23505" {
		return domain.ErrAlreadyExists
	}

	return fmt.Errorf("create user: %w", err)
}

func (r *UserRepo) Deposit(ctx context.Context, userID uuid.UUID, amount int64) (*domain.User, error) {
	query := `
		UPDATE users
		SET balance = balance + $1
		WHERE id = $2
		RETURNING id, email, name, balance, created_at
	`

	var user domain.User
	err := r.pool.QueryRow(ctx, query, amount, userID).
		Scan(&user.ID, &user.Email, &user.Name, &user.Balance, &user.CreatedAt)

	if err == nil {
		return &user, nil
	}

	if errors.Is(err, pgx.ErrNoRows) {
		return nil, domain.ErrNotFound
	}

	return nil, fmt.Errorf("deposit: %w", err)
}

func (r *UserRepo) GetByID(ctx context.Context, id uuid.UUID) (*domain.User, error) {
	query := `
		SELECT id, email, name, balance, created_at
		FROM users
		WHERE id = $1
	`
	var user domain.User
	err := r.pool.QueryRow(ctx, query, id).
		Scan(&user.ID, &user.Email, &user.Name, &user.Balance, &user.CreatedAt)

	if err == nil {
		return &user, nil
	}

	if errors.Is(err, pgx.ErrNoRows) {
		return nil, domain.ErrNotFound
	}

	return nil, fmt.Errorf("get user by id: %w", err)
}
