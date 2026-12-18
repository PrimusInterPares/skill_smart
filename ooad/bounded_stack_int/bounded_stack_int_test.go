package boundedstack_test

import (
	"testing"

	boundedstack "ooad/bounded_stack_int"

	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

func TestNewBoundedStack(t *testing.T) {
	t.Run("default capacity is 32 when no arguments provided", func(t *testing.T) {
		s, err := boundedstack.NewBoundedStack[int]()
		require.NoError(t, err)
		require.NotNil(t, s)

		assert.Equal(t, 0, s.Size())
		assert.Equal(t, boundedstack.PeekNil, s.GetPeekStatus())
		assert.Equal(t, boundedstack.PopNil, s.GetPopStatus())
		assert.Equal(t, boundedstack.PushNil, s.GetPushStatus())

		for i := range 32 {
			s.Push(i)
			require.Equal(t, boundedstack.PushOk, s.GetPushStatus())
		}
		assert.Equal(t, 32, s.Size())

		// 33-й элемент не должен поместиться
		s.Push(999)
		assert.Equal(t, boundedstack.PushErr, s.GetPushStatus())
		assert.Equal(t, 32, s.Size())
	})

	t.Run("custom positive capacity", func(t *testing.T) {
		s, err := boundedstack.NewBoundedStack[string](5)
		require.NoError(t, err)
		require.NotNil(t, s)

		assert.Equal(t, 0, s.Size())
	})

	t.Run("invalid capacities return errors", func(t *testing.T) {
		testCases := []struct {
			name        string
			args        []int
			expectedErr error
		}{
			{
				name:        "zero capacity",
				args:        []int{0},
				expectedErr: boundedstack.ErrNonPositiveCapacity,
			},
			{
				name:        "negative capacity",
				args:        []int{-10},
				expectedErr: boundedstack.ErrNonPositiveCapacity,
			},
			{
				name:        "more than one argument",
				args:        []int{10, 20},
				expectedErr: boundedstack.ErrTooManyCapacities,
			},
		}

		for _, tc := range testCases {
			t.Run(tc.name, func(t *testing.T) {
				s, err := boundedstack.NewBoundedStack[int](tc.args...)
				require.ErrorIs(t, err, tc.expectedErr)
				assert.Nil(t, s)
			})
		}
	})
}

func TestBoundedStack_PushAndCapacityLimit(t *testing.T) {
	s, err := boundedstack.NewBoundedStack[int](3)
	require.NoError(t, err)

	s.Push(10)
	assert.Equal(t, boundedstack.PushOk, s.GetPushStatus())
	assert.Equal(t, 1, s.Size())

	s.Push(20)
	assert.Equal(t, boundedstack.PushOk, s.GetPushStatus())
	assert.Equal(t, 2, s.Size())

	s.Push(30)
	assert.Equal(t, boundedstack.PushOk, s.GetPushStatus())
	assert.Equal(t, 3, s.Size())

	// Попытка добавить в переполненный стек
	s.Push(40)
	assert.Equal(t, boundedstack.PushErr, s.GetPushStatus())
	assert.Equal(t, 3, s.Size())
	assert.Equal(t, 30, s.Peek())
}

func TestBoundedStack_Peek(t *testing.T) {
	s, err := boundedstack.NewBoundedStack[string](2)
	require.NoError(t, err)

	// Peek на пустом стеке возвращает zero-value и выставляет PeekErr
	val := s.Peek()
	assert.Equal(t, "", val)
	assert.Equal(t, boundedstack.PeekErr, s.GetPeekStatus())

	s.Push("first")
	s.Push("second")

	// Peek не удаляет элемент из стека
	assert.Equal(t, "second", s.Peek())
	assert.Equal(t, boundedstack.PeekOk, s.GetPeekStatus())
	assert.Equal(t, 2, s.Size())
}

func TestBoundedStack_PopAndLIFOOrder(t *testing.T) {
	s, err := boundedstack.NewBoundedStack[int](3)
	require.NoError(t, err)

	// Pop на пустом стеке выставляет PopErr
	s.Pop()
	assert.Equal(t, boundedstack.PopErr, s.GetPopStatus())
	assert.Equal(t, 0, s.Size())

	s.Push(100)
	s.Push(200)
	s.Push(300)

	// Проверяем строгий порядок LIFO
	assert.Equal(t, 300, s.Peek())
	s.Pop()
	assert.Equal(t, boundedstack.PopOk, s.GetPopStatus())
	assert.Equal(t, 2, s.Size())

	assert.Equal(t, 200, s.Peek())
	s.Pop()
	assert.Equal(t, boundedstack.PopOk, s.GetPopStatus())
	assert.Equal(t, 1, s.Size())

	assert.Equal(t, 100, s.Peek())
	s.Pop()
	assert.Equal(t, boundedstack.PopOk, s.GetPopStatus())
	assert.Equal(t, 0, s.Size())

	// Стек снова пуст — повторный Pop и Peek дают Err
	s.Pop()
	assert.Equal(t, boundedstack.PopErr, s.GetPopStatus())

	val := s.Peek()
	assert.Equal(t, 0, val)
	assert.Equal(t, boundedstack.PeekErr, s.GetPeekStatus())
}

func TestBoundedStack_Clear(t *testing.T) {
	s, err := boundedstack.NewBoundedStack[int](2)
	require.NoError(t, err)

	s.Push(1)
	s.Push(2)
	s.Push(3) // Переводим PushStatus в PushErr
	_ = s.Peek()
	s.Pop()

	require.Equal(t, boundedstack.PushErr, s.GetPushStatus())
	require.Equal(t, boundedstack.PeekOk, s.GetPeekStatus())
	require.Equal(t, boundedstack.PopOk, s.GetPopStatus())

	// Очистка должна удалить элементы и сбросить все статусы в Nil
	s.Clear()

	assert.Equal(t, 0, s.Size())
	assert.Equal(t, boundedstack.PeekNil, s.GetPeekStatus())
	assert.Equal(t, boundedstack.PopNil, s.GetPopStatus())
	assert.Equal(t, boundedstack.PushNil, s.GetPushStatus())

	// Проверяем, что после Clear стек снова готов к заполнению на всю вместимость
	s.Push(42)
	assert.Equal(t, boundedstack.PushOk, s.GetPushStatus())
	assert.Equal(t, 42, s.Peek())
}

func TestBoundedStack_EdgeCases(t *testing.T) {
	t.Run("capacity of 1 boundary", func(t *testing.T) {
		s, err := boundedstack.NewBoundedStack[int](1)
		require.NoError(t, err)

		s.Push(42)
		assert.Equal(t, boundedstack.PushOk, s.GetPushStatus())
		assert.Equal(t, 1, s.Size())

		s.Push(99)
		assert.Equal(t, boundedstack.PushErr, s.GetPushStatus())
		assert.Equal(t, 1, s.Size())
		assert.Equal(t, 42, s.Peek())

		s.Pop()
		assert.Equal(t, boundedstack.PopOk, s.GetPopStatus())
		assert.Equal(t, 0, s.Size())
	})

	t.Run("push succeeds after pop from full stack", func(t *testing.T) {
		s, err := boundedstack.NewBoundedStack[int](2)
		require.NoError(t, err)

		s.Push(1)
		s.Push(2)
		s.Push(3)
		require.Equal(t, boundedstack.PushErr, s.GetPushStatus())

		s.Pop()
		require.Equal(t, boundedstack.PopOk, s.GetPopStatus())

		s.Push(3)
		assert.Equal(t, boundedstack.PushOk, s.GetPushStatus())
		assert.Equal(t, 2, s.Size())
		assert.Equal(t, 3, s.Peek())
	})

	t.Run("storing zero value is distinguishable from empty stack error", func(t *testing.T) {
		s, err := boundedstack.NewBoundedStack[int](2)
		require.NoError(t, err)

		s.Push(0)
		assert.Equal(t, boundedstack.PushOk, s.GetPushStatus())

		val := s.Peek()
		assert.Equal(t, 0, val)
		assert.Equal(t, boundedstack.PeekOk, s.GetPeekStatus())

		s.Pop()
		assert.Equal(t, boundedstack.PopOk, s.GetPopStatus())

		valAfterPop := s.Peek()
		assert.Equal(t, 0, valAfterPop)
		assert.Equal(t, boundedstack.PeekErr, s.GetPeekStatus())
	})
}
