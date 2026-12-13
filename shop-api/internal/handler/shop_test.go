package handler_test

import (
	"bytes"
	"context"
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"testing"

	"shop-api/internal/domain"
	"shop-api/internal/handler"
	"shop-api/internal/service"

	"github.com/google/uuid"
)

type stubUserRepo struct {
	users map[uuid.UUID]*domain.User
}

func (s *stubUserRepo) Create(_ context.Context, u *domain.User) error {
	for _, existing := range s.users {
		if existing.Email == u.Email {
			return domain.ErrAlreadyExists
		}
	}
	u.ID = uuid.New()
	s.users[u.ID] = u
	return nil
}

func (s *stubUserRepo) GetByID(_ context.Context, id uuid.UUID) (*domain.User, error) {
	u, ok := s.users[id]
	if !ok {
		return nil, domain.ErrNotFound
	}
	return u, nil
}

func (s *stubUserRepo) Deposit(_ context.Context, userID uuid.UUID, amount int64) (*domain.User, error) {
	u, ok := s.users[userID]
	if !ok {
		return nil, domain.ErrNotFound
	}
	u.Balance += amount
	return u, nil
}

type stubOrderRepo struct {
	userRepo *stubUserRepo
	orders   []domain.Order
}

func (s *stubOrderRepo) CreateWithBalanceDeduction(_ context.Context, order *domain.Order) error {
	u, ok := s.userRepo.users[order.UserID]
	if !ok {
		return domain.ErrNotFound
	}
	if u.Balance < order.Amount {
		return domain.ErrInsufficientFunds
	}
	u.Balance -= order.Amount
	order.ID = uuid.New()
	s.orders = append(s.orders, *order)
	return nil
}

func (s *stubOrderRepo) ListByUserID(_ context.Context, userID uuid.UUID) ([]domain.Order, error) {
	var res []domain.Order
	for _, o := range s.orders {
		if o.UserID == userID {
			res = append(res, o)
		}
	}
	return res, nil
}

func setupTestMux() *http.ServeMux {
	userRepo := &stubUserRepo{users: make(map[uuid.UUID]*domain.User)}
	orderRepo := &stubOrderRepo{userRepo: userRepo}
	svc := service.NewShopService(userRepo, orderRepo)
	h := handler.NewShopHandler(svc)

	mux := http.NewServeMux()
	h.RegisterRoutes(mux)
	return mux
}

func TestShopHandler_Endpoints(t *testing.T) {
	mux := setupTestMux()

	// 1. Создание пользователя -> 201 Created
	body := bytes.NewBufferString(`{"email":"test@example.com","name":"Test","initial_balance":5000}`)
	req := httptest.NewRequest(http.MethodPost, "/users", body)
	rec := httptest.NewRecorder()
	mux.ServeHTTP(rec, req)

	if rec.Code != http.StatusCreated {
		t.Fatalf("expected 201, got %d: %s", rec.Code, rec.Body.String())
	}

	var createdUser domain.User
	if err := json.Unmarshal(rec.Body.Bytes(), &createdUser); err != nil {
		t.Fatalf("unmarshal user: %v", err)
	}

	// 2. Дубликат email -> 409 Conflict
	dupBody := bytes.NewBufferString(`{"email":"test@example.com","name":"Test2","initial_balance":1000}`)
	req = httptest.NewRequest(http.MethodPost, "/users", dupBody)
	rec = httptest.NewRecorder()
	mux.ServeHTTP(rec, req)

	if rec.Code != http.StatusConflict {
		t.Errorf("expected 409 on duplicate email, got %d", rec.Code)
	}

	// 3. Невалидный UUID в пути -> 400 Bad Request
	req = httptest.NewRequest(http.MethodGet, "/users/not-a-uuid", http.NoBody)
	rec = httptest.NewRecorder()
	mux.ServeHTTP(rec, req)

	if rec.Code != http.StatusBadRequest {
		t.Errorf("expected 400 on invalid uuid, got %d", rec.Code)
	}

	// 4. Несуществующий пользователь -> 404 Not Found
	req = httptest.NewRequest(http.MethodGet, "/users/"+uuid.New().String(), http.NoBody)
	rec = httptest.NewRecorder()
	mux.ServeHTTP(rec, req)

	if rec.Code != http.StatusNotFound {
		t.Errorf("expected 404 on unknown user, got %d", rec.Code)
	}

	// 5. Создание заказа с нехваткой средств -> 409 Conflict
	orderBody := bytes.NewBufferString(`{"amount":9000}`)
	req = httptest.NewRequest(http.MethodPost, "/users/"+createdUser.ID.String()+"/orders", orderBody)
	rec = httptest.NewRecorder()
	mux.ServeHTTP(rec, req)

	if rec.Code != http.StatusConflict {
		t.Errorf("expected 409 on insufficient funds, got %d", rec.Code)
	}

	// 6. Успешный GET /users/{id} -> 200 OK
	req = httptest.NewRequest(http.MethodGet, "/users/"+createdUser.ID.String(), http.NoBody)
	rec = httptest.NewRecorder()
	mux.ServeHTTP(rec, req)
	if rec.Code != http.StatusOK {
		t.Errorf("expected 200 on get user, got %d", rec.Code)
	}

	// 7. Пополнение баланса POST /users/{id}/deposit -> 200 OK
	depBody := bytes.NewBufferString(`{"amount":5000}`)
	req = httptest.NewRequest(http.MethodPost, "/users/"+createdUser.ID.String()+"/deposit", depBody)
	rec = httptest.NewRecorder()
	mux.ServeHTTP(rec, req)
	if rec.Code != http.StatusOK {
		t.Errorf("expected 200 on deposit, got %d", rec.Code)
	}

	// 8. Невалидный JSON на deposit и createUser -> 400 Bad Request
	target := "/users/" + createdUser.ID.String() + "/deposit"
	req = httptest.NewRequest(http.MethodPost, target, bytes.NewBufferString(`{bad json`))
	rec = httptest.NewRecorder()
	mux.ServeHTTP(rec, req)
	if rec.Code != http.StatusBadRequest {
		t.Errorf("expected 400 on bad json deposit, got %d", rec.Code)
	}

	req = httptest.NewRequest(http.MethodPost, "/users", bytes.NewBufferString(`{bad json`))
	rec = httptest.NewRecorder()
	mux.ServeHTTP(rec, req)
	if rec.Code != http.StatusBadRequest {
		t.Errorf("expected 400 on bad json create user, got %d", rec.Code)
	}

	// 9. Успешное создание заказа -> 201 Created (баланс 10000 - 4000 = 6000)
	okOrderBody := bytes.NewBufferString(`{"amount":4000}`)
	req = httptest.NewRequest(http.MethodPost, "/users/"+createdUser.ID.String()+"/orders", okOrderBody)
	rec = httptest.NewRecorder()
	mux.ServeHTTP(rec, req)
	if rec.Code != http.StatusCreated {
		t.Errorf("expected 201 on valid order, got %d", rec.Code)
	}

	// 10. Список заказов GET /users/{id}/orders -> 200 OK
	req = httptest.NewRequest(http.MethodGet, "/users/"+createdUser.ID.String()+"/orders", http.NoBody)
	rec = httptest.NewRecorder()
	mux.ServeHTTP(rec, req)
	if rec.Code != http.StatusOK {
		t.Errorf("expected 200 on list orders, got %d", rec.Code)
	}

	// 11. Пустой список заказов для нового юзера (проверка сериализации [] вместо null)
	emptyUserBody := bytes.NewBufferString(`{"email":"empty@example.com","name":"Empty","initial_balance":0}`)
	req = httptest.NewRequest(http.MethodPost, "/users", emptyUserBody)
	rec = httptest.NewRecorder()
	mux.ServeHTTP(rec, req)
	var emptyUser domain.User
	_ = json.Unmarshal(rec.Body.Bytes(), &emptyUser)

	req = httptest.NewRequest(http.MethodGet, "/users/"+emptyUser.ID.String()+"/orders", http.NoBody)
	rec = httptest.NewRecorder()
	mux.ServeHTTP(rec, req)
	if rec.Body.String() != "[]" {
		t.Errorf("expected empty json array [], got %q", rec.Body.String())
	}
}
