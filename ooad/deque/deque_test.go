package deque_test

import (
	"testing"

	"ooad/deque"

	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

func TestNewQueues_InitialState(t *testing.T) {
	pq := deque.NewParentQueue[int]()
	require.NotNil(t, pq)
	assert.Equal(t, 0, pq.Size())
	assert.Equal(t, deque.StatusNil, pq.GetFrontStatus())
	assert.Equal(t, deque.StatusNil, pq.GetRemoveFrontStatus())

	q := deque.NewQueue[int]()
	require.NotNil(t, q)
	assert.Equal(t, 0, q.Size())
	assert.Equal(t, deque.StatusNil, q.GetFrontStatus())
	assert.Equal(t, deque.StatusNil, q.GetRemoveFrontStatus())

	d := deque.NewDeque[int]()
	require.NotNil(t, d)
	assert.Equal(t, 0, d.Size())
	assert.Equal(t, deque.StatusNil, d.GetFrontStatus())
	assert.Equal(t, deque.StatusNil, d.GetRemoveFrontStatus())
	assert.Equal(t, deque.StatusNil, d.GetTailStatus())
	assert.Equal(t, deque.StatusNil, d.GetRemoveTailStatus())
}

func TestZeroValueQueues(t *testing.T) {
	var q deque.Queue[int]
	assert.Equal(t, 0, q.Size())
	q.AddTail(10)
	assert.Equal(t, 1, q.Size())
	assert.Equal(t, 10, q.Front())
	assert.Equal(t, deque.StatusOk, q.GetFrontStatus())

	var d deque.Deque[int]
	assert.Equal(t, 0, d.Size())
	d.AddFront(20)
	assert.Equal(t, 1, d.Size())
	assert.Equal(t, 20, d.Tail())
	assert.Equal(t, deque.StatusOk, d.GetTailStatus())
}

func TestQueue_EmptyPreconditionsAndFIFO(t *testing.T) {
	q := deque.NewQueue[string]()

	assert.Equal(t, "", q.Front())
	assert.Equal(t, deque.StatusErr, q.GetFrontStatus())

	q.RemoveFront()
	assert.Equal(t, deque.StatusErr, q.GetRemoveFrontStatus())

	q.AddTail("first")
	q.AddTail("second")
	assert.Equal(t, 2, q.Size())

	assert.Equal(t, "first", q.Front())
	assert.Equal(t, deque.StatusOk, q.GetFrontStatus())

	q.RemoveFront()
	assert.Equal(t, deque.StatusOk, q.GetRemoveFrontStatus())
	assert.Equal(t, 1, q.Size())
	assert.Equal(t, "second", q.Front())

	q.RemoveFront()
	assert.Equal(t, deque.StatusOk, q.GetRemoveFrontStatus())
	assert.Equal(t, 0, q.Size())

	assert.Equal(t, "", q.Front())
	assert.Equal(t, deque.StatusErr, q.GetFrontStatus())
}

func TestDeque_EmptyPreconditions(t *testing.T) {
	d := deque.NewDeque[int]()

	assert.Equal(t, 0, d.Front())
	assert.Equal(t, deque.StatusErr, d.GetFrontStatus())

	assert.Equal(t, 0, d.Tail())
	assert.Equal(t, deque.StatusErr, d.GetTailStatus())

	d.RemoveFront()
	assert.Equal(t, deque.StatusErr, d.GetRemoveFrontStatus())

	d.RemoveTail()
	assert.Equal(t, deque.StatusErr, d.GetRemoveTailStatus())
}

func TestDeque_AddFrontAddTailAndBothEndsRemoval(t *testing.T) {
	d := deque.NewDeque[int]()

	d.AddFront(20)
	assert.Equal(t, 1, d.Size())
	assert.Equal(t, 20, d.Front())
	assert.Equal(t, deque.StatusOk, d.GetFrontStatus())
	assert.Equal(t, 20, d.Tail())
	assert.Equal(t, deque.StatusOk, d.GetTailStatus())

	d.AddFront(10)
	d.AddTail(30)
	d.AddTail(40)
	assert.Equal(t, 4, d.Size())
	assert.Equal(t, 10, d.Front())
	assert.Equal(t, 40, d.Tail())

	d.RemoveTail()
	assert.Equal(t, deque.StatusOk, d.GetRemoveTailStatus())
	assert.Equal(t, 3, d.Size())
	assert.Equal(t, 30, d.Tail())
	assert.Equal(t, 10, d.Front())

	d.RemoveFront()
	assert.Equal(t, deque.StatusOk, d.GetRemoveFrontStatus())
	assert.Equal(t, 2, d.Size())
	assert.Equal(t, 20, d.Front())
	assert.Equal(t, 30, d.Tail())

	d.RemoveTail()
	assert.Equal(t, deque.StatusOk, d.GetRemoveTailStatus())
	assert.Equal(t, 1, d.Size())
	assert.Equal(t, 20, d.Front())
	assert.Equal(t, 20, d.Tail())

	d.RemoveTail()
	assert.Equal(t, deque.StatusOk, d.GetRemoveTailStatus())
	assert.Equal(t, 0, d.Size())
	assert.Equal(t, 0, d.Front())
	assert.Equal(t, deque.StatusErr, d.GetFrontStatus())
	assert.Equal(t, 0, d.Tail())
	assert.Equal(t, deque.StatusErr, d.GetTailStatus())
}

func TestDeque_Clear(t *testing.T) {
	d := deque.NewDeque[int]()
	d.AddFront(1)
	d.AddTail(2)
	_ = d.Front()
	_ = d.Tail()
	d.RemoveFront()
	d.RemoveTail()

	require.Equal(t, deque.StatusOk, d.GetFrontStatus())
	require.Equal(t, deque.StatusOk, d.GetTailStatus())
	require.Equal(t, deque.StatusOk, d.GetRemoveFrontStatus())
	require.Equal(t, deque.StatusOk, d.GetRemoveTailStatus())

	d.Clear()

	assert.Equal(t, 0, d.Size())
	assert.Equal(t, deque.StatusNil, d.GetFrontStatus())
	assert.Equal(t, deque.StatusNil, d.GetTailStatus())
	assert.Equal(t, deque.StatusNil, d.GetRemoveFrontStatus())
	assert.Equal(t, deque.StatusNil, d.GetRemoveTailStatus())

	d.AddFront(99)
	assert.Equal(t, 1, d.Size())
	assert.Equal(t, 99, d.Front())
	assert.Equal(t, 99, d.Tail())
}
