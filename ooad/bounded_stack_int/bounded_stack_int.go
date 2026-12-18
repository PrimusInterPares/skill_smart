// Package boundedstack implements BoundedStack ADT
package boundedstack

import "errors"

var (
	ErrNonPositiveCapacity = errors.New("stack capacity must be positive")
	ErrTooManyCapacities   = errors.New("one stack capacity is expected")
)

const (
	defaultCapacity = 32
	PeekNil         = 0 // Peek() has not been called yet
	PeekOk          = 1 // last Peek() succeeded
	PeekErr         = 2 // stack is empty
	PopNil          = 0 // Pop() has not been called yet
	PopOk           = 1 // last Pop() succeeded
	PopErr          = 2 // stack is empty
	PushNil         = 0 // Push() has not been called yet
	PushOk          = 1 // last Push() succeeded
	PushErr         = 2 // stack is full
)

// BoundedStack represents a bounded LIFO stack with fixed maximum capacity.
type BoundedStack[T any] struct {
	stack      []T
	capacity   int
	peekStatus int
	popStatus  int
	pushStatus int
}

// NewBoundedStack creates and returns a new empty bounded stack with given positive capacity (default 32)
func NewBoundedStack[T any](capacities ...int) (*BoundedStack[T], error) {
	if len(capacities) > 1 {
		return nil, ErrTooManyCapacities
	}

	var capacity int
	switch len(capacities) {
	case 0:
		capacity = defaultCapacity
	case 1:
		capacity = capacities[0]
	}

	if capacity <= 0 {
		return nil, ErrNonPositiveCapacity
	}

	bs := &BoundedStack[T]{}
	bs.capacity = capacity
	bs.Clear()

	return bs, nil
}

// Size returns the amount of values in the stack.
func (bs *BoundedStack[T]) Size() int {
	return len(bs.stack)
}

// Peek returns the value of the top element of the stack.
//
// Precondition: the stack is not empty.
// Postconditions: top value of the stack is returned, PeekOk is set;
// if the precondition is violated, the value is not returned, PeekErr is set.
func (bs *BoundedStack[T]) Peek() T {
	var result T

	if bs.Size() > 0 {
		result = bs.stack[len(bs.stack)-1]
		bs.peekStatus = PeekOk
	} else {
		bs.peekStatus = PeekErr
	}

	return result
}

// Push adds a new value to the top of the stack.
//
// Precondition: stack is not full (Size() < capacity).
// Postcondition: val is added to the top of the stack and PushOk is set;
// if the precondition is violated, the stack is unchanged and PushErr is set.
func (bs *BoundedStack[T]) Push(val T) {
	if bs.Size() < bs.capacity {
		bs.stack = append(bs.stack, val)
		bs.pushStatus = PushOk
	} else {
		bs.pushStatus = PushErr
	}
}

// Pop deletes the top element of the stack.
//
// Precondition: the stack is not empty (Size() > 0).
// Postcondition: size is decreased, top element of the stack is deleted, PopOk is set;
// if the precondition is violated, the stack is unchanged and PopErr is set.
func (bs *BoundedStack[T]) Pop() {
	if bs.Size() > 0 {
		var zero T

		bs.stack[len(bs.stack)-1] = zero
		bs.stack = bs.stack[:len(bs.stack)-1]
		bs.popStatus = PopOk
	} else {
		bs.popStatus = PopErr
	}
}

// Clear deletes all values and clears peekStatus, popStatus and pushStatus.
func (bs *BoundedStack[T]) Clear() {
	stack := make([]T, 0, bs.capacity)

	bs.stack = stack
	bs.peekStatus = PeekNil
	bs.popStatus = PopNil
	bs.pushStatus = PushNil
}

// GetPeekStatus returns the status of the last Peek().
func (bs *BoundedStack[T]) GetPeekStatus() int {
	return bs.peekStatus
}

// GetPopStatus returns the status of the last Pop().
func (bs *BoundedStack[T]) GetPopStatus() int {
	return bs.popStatus
}

// GetPushStatus returns the status of the last Push().
func (bs *BoundedStack[T]) GetPushStatus() int {
	return bs.pushStatus
}
