package postgres

import (
	"context"
	"errors"
	"fmt"

	"shop-api/internal/domain"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"
)

type OrderRepo struct {
	pool *pgxpool.Pool
}

func NewOrderRepo(pool *pgxpool.Pool) *OrderRepo {
	return &OrderRepo{pool: pool}
}

func (r *OrderRepo) CreateWithBalanceDeduction(ctx context.Context, order *domain.Order) error {
	// 1. Открываем транзакцию
	tx, err := r.pool.Begin(ctx)
	if err != nil {
		return fmt.Errorf("begin tx: %w", err)
	}
	// Гарантируем откат, если выйдем по ошибке или панике (после Commit это no-op)
	defer func() {
		_ = tx.Rollback(ctx)
	}()

	// 2. Блокируем строку пользователя (FOR UPDATE) и читаем его текущий баланс
	var currentBalance int64
	err = tx.QueryRow(ctx, `SELECT balance FROM users WHERE id = $1 FOR UPDATE`, order.UserID).
		Scan(&currentBalance)

	if err == nil {
		return r.createDeductionOrder(ctx, tx, currentBalance, order)
	}

	if errors.Is(err, pgx.ErrNoRows) {
		return domain.ErrNotFound
	}

	return fmt.Errorf("select user for update: %w", err)
}

func (r *OrderRepo) createDeductionOrder(ctx context.Context, tx pgx.Tx, currBalance int64, order *domain.Order) error {
	// 3. Проверяем, хватает ли денег
	if currBalance < order.Amount {
		return domain.ErrInsufficientFunds
	}

	// 4. Списываем средства
	_, err := tx.Exec(ctx, `UPDATE users SET balance = balance - $1 WHERE id = $2`, order.Amount, order.UserID)
	if err != nil {
		return fmt.Errorf("update user balance: %w", err)
	}

	// 5. Создаем заказ и получаем его сгенерированный uuidv7
	err = tx.QueryRow(ctx, `
		INSERT INTO orders (user_id, amount, status)
		VALUES ($1, $2, $3)
		RETURNING id, created_at
	`, order.UserID, order.Amount, order.Status).Scan(&order.ID, &order.CreatedAt)

	if err != nil {
		return fmt.Errorf("insert order: %w", err)
	}

	// 6. Фиксируем транзакцию
	if err := tx.Commit(ctx); err != nil {
		return fmt.Errorf("commit tx: %w", err)
	}

	return nil
}

func (r *OrderRepo) ListByUserID(ctx context.Context, userID uuid.UUID) ([]domain.Order, error) {
	rows, err := r.pool.Query(ctx, `
		SELECT id, user_id, amount, status, created_at
		FROM orders
		WHERE user_id = $1
		ORDER BY id DESC
	`, userID)

	if err != nil {
		return nil, fmt.Errorf("query orders: %w", err)
	}

	defer rows.Close()

	var orders []domain.Order
	for rows.Next() {
		var o domain.Order
		if err := rows.Scan(&o.ID, &o.UserID, &o.Amount, &o.Status, &o.CreatedAt); err != nil {
			return nil, fmt.Errorf("scan order: %w", err)
		}

		orders = append(orders, o)
	}

	if err := rows.Err(); err != nil {
		return nil, fmt.Errorf("rows iteration: %w", err)
	}

	return orders, nil
}
