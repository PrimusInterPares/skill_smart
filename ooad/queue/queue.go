// Package queue implements Queue ADT.
package queue

type Status int

const (
	StatusNil Status = 0 // operation has not been called yet
	StatusOk  Status = 1 // last operation succeeded
	StatusErr Status = 2 // operation precondition violated
)

type fifoStorage[T any] interface {
	AddTail(val T)
	RemoveHead()
	GetRemoveHeadStatus() Status
	Head() T
	GetHeadStatus() Status
	Size() int
	Clear()
}

type Queue[T any] struct {
	elements      fifoStorage[T]
	dequeueStatus Status
	headStatus    Status
}

// --- Constructor ---

// NewQueue creates and returns a new empty queue.
//
// Postcondition: a new empty queue is created, size is 0, all statuses are StatusNil.
func NewQueue[T any]() *Queue[T] {
	return &Queue[T]{
		elements: NewLinkedList[T](),
	}
}

// Enqueue adds a new item to the tail of the queue.
//
// Postcondition: a new item as added as a the tail of the queue, StatusOk is set.
func (q *Queue[T]) Enqueue(itm T) {
	q.elements.AddTail(itm)
}

// Dequeue removes an item from the head of the queue.
//
// Precondition: the queue is not empty.
// Postcondition: the head item is deleted from the queue, StatusOk is set;
// if the precondition is violated, the tail item remains, StatusErr is set.
func (q *Queue[T]) Dequeue() {
	q.elements.RemoveHead()
	q.dequeueStatus = q.elements.GetRemoveHeadStatus()
}

// Clear deletes all elements from the queue and resets all statuses.
//
// Postcondition: deletes all elements, sets all statuses to StatusNil.
func (q *Queue[T]) Clear() {
	q.elements.Clear()
	q.dequeueStatus = StatusNil
	q.headStatus = StatusNil
}

// Size returns the amount of elements on the queue.
func (q *Queue[T]) Size() int {
	return q.elements.Size()
}

// Head returns the head element of the queue.
//
// Precondition: the queue is not empty.
// Postcondition: the head element is returned, StatusOk is set;
// if the precondition is violated, the zero value is returned, StatusErr is set.
func (q *Queue[T]) Head() T {
	result := q.elements.Head()
	q.headStatus = q.elements.GetHeadStatus()

	return result
}

// DequeueStatus returns the status of the last Dequeue() call.
func (q *Queue[T]) DequeueStatus() Status {
	return q.dequeueStatus
}

// HeadStatus returns the status of the last Head() call.
func (q *Queue[T]) HeadStatus() Status {
	return q.headStatus
}

type node[T any] struct {
	value T
	next  *node[T]
}

// LinkedList represents a minimal singly linked list for FIFO operations.
type LinkedList[T any] struct {
	head             *node[T]
	tail             *node[T]
	size             int
	headStatus       Status
	removeHeadStatus Status
}

// NewLinkedList creates and returns a new empty linked list.
func NewLinkedList[T any]() *LinkedList[T] {
	return &LinkedList[T]{}
}

// AddTail appends a new element with the given value to the tail of the list.
func (ll *LinkedList[T]) AddTail(val T) {
	newNode := &node[T]{value: val}

	if ll.size == 0 {
		ll.head = newNode
		ll.tail = newNode
	} else {
		ll.tail.next = newNode
		ll.tail = newNode
	}

	ll.size++
}

// RemoveHead deletes the first element of the list.
//
// Precondition: the list is not empty.
// Postcondition: the head element is removed and StatusOk is set;
// if the precondition is violated, the list is unchanged and StatusErr is set.
func (ll *LinkedList[T]) RemoveHead() {
	if ll.size == 0 {
		ll.removeHeadStatus = StatusErr
		return
	}

	oldHead := ll.head
	ll.head = ll.head.next
	oldHead.next = nil
	var zero T
	oldHead.value = zero
	ll.size--

	if ll.size == 0 {
		ll.tail = nil
	}

	ll.removeHeadStatus = StatusOk
}

// Clear deletes all elements from the list and resets all statuses to StatusNil.
func (ll *LinkedList[T]) Clear() {
	ll.head = nil
	ll.tail = nil
	ll.size = 0
	ll.headStatus = StatusNil
	ll.removeHeadStatus = StatusNil
}

// Head returns the value of the first element without removing it.
//
// Precondition: the list is not empty.
// Postcondition: the head element value is returned and StatusOk is set;
// if the precondition is violated, zero value of T is returned and StatusErr is set.
func (ll *LinkedList[T]) Head() T {
	var result T
	ll.headStatus = StatusErr

	if ll.size > 0 {
		result = ll.head.value
		ll.headStatus = StatusOk
	}

	return result
}

// Size returns the number of elements in the list.
func (ll *LinkedList[T]) Size() int {
	return ll.size
}

// GetHeadStatus returns the status of the last Head() call.
func (ll *LinkedList[T]) GetHeadStatus() Status {
	return ll.headStatus
}

// GetRemoveHeadStatus returns the status of the last RemoveHead() call.
func (ll *LinkedList[T]) GetRemoveHeadStatus() Status {
	return ll.removeHeadStatus
}
