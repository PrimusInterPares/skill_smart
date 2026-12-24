// Package deque implements ParentQueue, Queue and Deque ADTs.
package deque

type Status int

const (
	StatusNil Status = 0 // operation has not been called yet
	StatusOk  Status = 1 // last operation succeeded
	StatusErr Status = 2 // operation precondition violated
)

type dequeStorage[T any] interface {
	Front() T
	Tail() T
	Size() int
	AddFront(val T)
	AddTail(val T)
	RemoveFront()
	RemoveTail()
	Clear()
	GetFrontStatus() Status
	GetTailStatus() Status
	GetRemoveFrontStatus() Status
	GetRemoveTailStatus() Status
}

type ParentQueue[T any] struct {
	elements          dequeStorage[T]
	frontStatus       Status
	removeFrontStatus Status
}

// --- Constructor ---

// NewParentQueue creates and returns a new empty parent queue.
//
// Postcondition: a new empty parent queue is created, size is 0, all statuses are StatusNil.
func NewParentQueue[T any]() *ParentQueue[T] {
	return &ParentQueue[T]{
		elements: newDoublyLinkedList[T](),
	}
}

// AddTail adds a new item to the tail of the parent queue.
//
// Postcondition: a new item as added as a the tail of the parent queue.
func (pd *ParentQueue[T]) AddTail(itm T) {
	pd.ensureStorage()
	pd.elements.AddTail(itm)
}

// RemoveFront removes an item from the head of the parent queue.
//
// Precondition: the parent queue is not empty.
// Postcondition: the head item is deleted from the parent queue, StatusOk is set;
// if the precondition is violated, the parent queue is unchanged, StatusErr is set.
func (pd *ParentQueue[T]) RemoveFront() {
	pd.ensureStorage()
	pd.elements.RemoveFront()
	pd.removeFrontStatus = pd.elements.GetRemoveFrontStatus()
}

// Clear deletes all elements from the parent queue and resets all statuses.
//
// Postcondition: deletes all elements, sets all statuses to StatusNil.
func (pd *ParentQueue[T]) Clear() {
	pd.ensureStorage()
	pd.elements.Clear()
	pd.frontStatus = StatusNil
	pd.removeFrontStatus = StatusNil
}

// Size returns the amount of elements on the parent queue.
func (pd *ParentQueue[T]) Size() int {
	pd.ensureStorage()
	return pd.elements.Size()
}

// Front returns the head element of the parent queue.
//
// Precondition: the parent queue is not empty.
// Postcondition: the head element is returned, StatusOk is set;
// if the precondition is violated, the zero value is returned, StatusErr is set.
func (pd *ParentQueue[T]) Front() T {
	pd.ensureStorage()
	result := pd.elements.Front()
	pd.frontStatus = pd.elements.GetFrontStatus()

	return result
}

// GetRemoveFrontStatus returns the status of the last RemoveFront() call.
func (pd *ParentQueue[T]) GetRemoveFrontStatus() Status {
	return pd.removeFrontStatus
}

// GetFrontStatus returns the status of the last Front() call.
func (pd *ParentQueue[T]) GetFrontStatus() Status {
	return pd.frontStatus
}

func (pd *ParentQueue[T]) ensureStorage() {
	if pd.elements == nil {
		pd.elements = newDoublyLinkedList[T]()
	}
}

// ---

type Queue[T any] struct {
	ParentQueue[T]
}

// NewQueue creates and returns a new empty queue.
//
// Postcondition: a new empty queue is created, size is 0, all statuses are StatusNil.
func NewQueue[T any]() *Queue[T] {
	return &Queue[T]{
		ParentQueue: *NewParentQueue[T](),
	}
}

// ---

type Deque[T any] struct {
	ParentQueue[T]
	tailStatus       Status
	removeTailStatus Status
}

// NewDeque creates and returns a new empty deque.
//
// Postcondition: a new empty deque is created, size is 0, all statuses are StatusNil.
func NewDeque[T any]() *Deque[T] {
	return &Deque[T]{
		ParentQueue: *NewParentQueue[T](),
	}
}

// AddFront adds a new item to the head of the deque.
//
// Postcondition: a new item as added as a the head of the deque.
func (d *Deque[T]) AddFront(val T) {
	d.ensureStorage()
	d.elements.AddFront(val)
}

// RemoveTail removes an item from the tail of the deque.
//
// Precondition: the deque is not empty.
// Postcondition: the tail item is deleted from the deque, StatusOk is set;
// if the precondition is violated, the deque is unchanged, StatusErr is set.
func (d *Deque[T]) RemoveTail() {
	d.ensureStorage()
	d.elements.RemoveTail()
	d.removeTailStatus = d.elements.GetRemoveTailStatus()
}

// Clear deletes all elements from the deque and resets all statuses.
//
// Postcondition: deletes all elements, sets all statuses to StatusNil.
func (d *Deque[T]) Clear() {
	d.ParentQueue.Clear()
	d.tailStatus = StatusNil
	d.removeTailStatus = StatusNil
}

// Tail returns the tail element of the deque.
//
// Precondition: the deque is not empty.
// Postcondition: the tail element is returned, StatusOk is set;
// if the precondition is violated, the zero value is returned, StatusErr is set.
func (d *Deque[T]) Tail() T {
	d.ensureStorage()
	result := d.elements.Tail()
	d.tailStatus = d.elements.GetTailStatus()

	return result
}

// GetTailStatus returns the status of the last Tail() call.
func (d *Deque[T]) GetTailStatus() Status {
	return d.tailStatus
}

// GetRemoveTailStatus returns the status of the last RemoveTail() call.
func (d *Deque[T]) GetRemoveTailStatus() Status {
	return d.removeTailStatus
}

// ---

type node[T any] struct {
	value T
	next  *node[T]
	prev  *node[T]
}

type doublyLinkedList[T any] struct {
	head              *node[T]
	tail              *node[T]
	size              int
	frontStatus       Status
	tailStatus        Status
	removeFrontStatus Status
	removeTailStatus  Status
}

func newDoublyLinkedList[T any]() *doublyLinkedList[T] {
	return &doublyLinkedList[T]{}
}

func (dll *doublyLinkedList[T]) AddFront(val T) {
	newNode := &node[T]{value: val}

	if dll.size == 0 {
		dll.head = newNode
		dll.tail = newNode
	} else {
		newNode.next = dll.head
		dll.head.prev = newNode
		dll.head = newNode
	}

	dll.size++
}

func (dll *doublyLinkedList[T]) AddTail(val T) {
	newNode := &node[T]{value: val}

	if dll.size == 0 {
		dll.head = newNode
		dll.tail = newNode
	} else {
		newNode.prev = dll.tail
		dll.tail.next = newNode
		dll.tail = newNode
	}

	dll.size++
}

func (dll *doublyLinkedList[T]) RemoveFront() {
	if dll.size == 0 {
		dll.removeFrontStatus = StatusErr
		return
	}

	oldHead := dll.head
	dll.head = dll.head.next

	if dll.head != nil {
		dll.head.prev = nil
	} else {
		dll.tail = nil
	}

	oldHead.next = nil
	var zero T
	oldHead.value = zero
	dll.size--
	dll.removeFrontStatus = StatusOk
}

func (dll *doublyLinkedList[T]) RemoveTail() {
	if dll.size == 0 {
		dll.removeTailStatus = StatusErr
		return
	}

	oldTail := dll.tail
	dll.tail = dll.tail.prev

	if dll.tail != nil {
		dll.tail.next = nil
	} else {
		dll.head = nil
	}

	oldTail.prev = nil
	var zero T
	oldTail.value = zero
	dll.size--
	dll.removeTailStatus = StatusOk
}

func (dll *doublyLinkedList[T]) Front() T {
	var result T
	dll.frontStatus = StatusErr

	if dll.size > 0 {
		result = dll.head.value
		dll.frontStatus = StatusOk
	}

	return result
}

func (dll *doublyLinkedList[T]) Tail() T {
	var result T
	dll.tailStatus = StatusErr

	if dll.size > 0 {
		result = dll.tail.value
		dll.tailStatus = StatusOk
	}

	return result
}

func (dll *doublyLinkedList[T]) Size() int {
	return dll.size
}

func (dll *doublyLinkedList[T]) Clear() {
	dll.head = nil
	dll.tail = nil
	dll.size = 0
	dll.frontStatus = StatusNil
	dll.tailStatus = StatusNil
	dll.removeFrontStatus = StatusNil
	dll.removeTailStatus = StatusNil
}

func (dll *doublyLinkedList[T]) GetFrontStatus() Status {
	return dll.frontStatus
}

func (dll *doublyLinkedList[T]) GetTailStatus() Status {
	return dll.tailStatus
}

func (dll *doublyLinkedList[T]) GetRemoveFrontStatus() Status {
	return dll.removeFrontStatus
}

func (dll *doublyLinkedList[T]) GetRemoveTailStatus() Status {
	return dll.removeTailStatus
}
