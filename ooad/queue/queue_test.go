package queue_test

import (
	"testing"

	"ooad/queue"

	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

func TestNewQueue_InitialState(t *testing.T) {
	q := queue.NewQueue[int]()
	require.NotNil(t, q)

	assert.Equal(t, 0, q.Size())
	assert.Equal(t, queue.StatusNil, q.DequeueStatus())
	assert.Equal(t, queue.StatusNil, q.HeadStatus())
}

func TestQueue_EmptyPreconditions(t *testing.T) {
	q := queue.NewQueue[int]()

	assert.Equal(t, 0, q.Head())
	assert.Equal(t, queue.StatusErr, q.HeadStatus())

	q.Dequeue()
	assert.Equal(t, queue.StatusErr, q.DequeueStatus())
	assert.Equal(t, 0, q.Size())
}

func TestLinkedList_EmptyRemoveHead(t *testing.T) {
	ll := queue.NewLinkedList[int]()

	ll.RemoveHead()
	assert.Equal(t, queue.StatusErr, ll.GetRemoveHeadStatus())
}

func TestQueue_EnqueueHeadAndDequeueFIFO(t *testing.T) {
	q := queue.NewQueue[string]()

	q.Enqueue("first")
	assert.Equal(t, 1, q.Size())
	assert.Equal(t, "first", q.Head())
	assert.Equal(t, queue.StatusOk, q.HeadStatus())

	q.Enqueue("second")
	q.Enqueue("third")
	assert.Equal(t, 3, q.Size())
	assert.Equal(t, "first", q.Head())
	assert.Equal(t, queue.StatusOk, q.HeadStatus())

	q.Dequeue()
	assert.Equal(t, queue.StatusOk, q.DequeueStatus())
	assert.Equal(t, 2, q.Size())
	assert.Equal(t, "second", q.Head())

	q.Dequeue()
	assert.Equal(t, queue.StatusOk, q.DequeueStatus())
	assert.Equal(t, 1, q.Size())
	assert.Equal(t, "third", q.Head())

	q.Dequeue()
	assert.Equal(t, queue.StatusOk, q.DequeueStatus())
	assert.Equal(t, 0, q.Size())

	assert.Equal(t, "", q.Head())
	assert.Equal(t, queue.StatusErr, q.HeadStatus())

	q.Dequeue()
	assert.Equal(t, queue.StatusErr, q.DequeueStatus())
}

func TestQueue_ZeroValueItemDistinguishableFromEmptyError(t *testing.T) {
	q := queue.NewQueue[int]()

	q.Enqueue(0)
	assert.Equal(t, 1, q.Size())
	assert.Equal(t, 0, q.Head())
	assert.Equal(t, queue.StatusOk, q.HeadStatus())

	q.Dequeue()
	assert.Equal(t, queue.StatusOk, q.DequeueStatus())
	assert.Equal(t, 0, q.Size())

	assert.Equal(t, 0, q.Head())
	assert.Equal(t, queue.StatusErr, q.HeadStatus())
}

func TestQueue_Clear(t *testing.T) {
	q := queue.NewQueue[int]()
	q.Enqueue(10)
	q.Enqueue(20)
	_ = q.Head()
	q.Dequeue()

	require.Equal(t, queue.StatusOk, q.HeadStatus())
	require.Equal(t, queue.StatusOk, q.DequeueStatus())

	q.Clear()

	assert.Equal(t, 0, q.Size())
	assert.Equal(t, queue.StatusNil, q.HeadStatus())
	assert.Equal(t, queue.StatusNil, q.DequeueStatus())

	q.Enqueue(99)
	assert.Equal(t, 1, q.Size())
	assert.Equal(t, 99, q.Head())
	assert.Equal(t, queue.StatusOk, q.HeadStatus())
}
