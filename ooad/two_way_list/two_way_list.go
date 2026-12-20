// Package twowaylist implements LinkedList and TwoWayList ADTs.
package twowaylist

type Status int

const (
	StatusNil Status = 0 // operation has not been called yet
	StatusOk  Status = 1 // last operation succeeded
	StatusErr Status = 2 // operation precondition violated
)

type node[T comparable] struct {
	value T
	next  *node[T]
	prev  *node[T]
}

func newNode[T comparable](val T) *node[T] {
	return &node[T]{value: val}
}

func (n *node[T]) getValue() T {
	return n.value
}

func (n *node[T]) setValue(val T) {
	n.value = val
}

func (n *node[T]) getNext() *node[T] {
	return n.next
}

func (n *node[T]) setNext(node *node[T]) {
	n.next = node
}

func (n *node[T]) getPrev() *node[T] {
	return n.prev
}

func (n *node[T]) setPrev(node *node[T]) {
	n.prev = node
}

type ParentList[T comparable] struct {
	head             *node[T]
	tail             *node[T]
	cursor           *node[T]
	size             int
	headStatus       Status
	tailStatus       Status
	rightStatus      Status
	getStatus        Status
	putRightStatus   Status
	putLeftStatus    Status
	removeStatus     Status
	addToEmptyStatus Status
	replaceStatus    Status
	findStatus       Status
}

// --- Constructor ---

// NewParentList creates and returns a new empty parent list.
//
// Postcondition: a new empty parent list is created, cursor is nil, all statuses are StatusNil.
func NewParentList[T comparable]() *ParentList[T] {
	return &ParentList[T]{}
}

// --- Commands ---

// Head sets the cursor to the first element of the parent list.
//
// Precondition: the parent list is not empty.
// Postcondition: the cursor is set to head and StatusOk is set;
// if the precondition is violated, the cursor is unchanged and StatusErr is set.
func (ll *ParentList[T]) Head() {
	if ll.IsValue() {
		ll.cursor = ll.head
		ll.headStatus = StatusOk
	} else {
		ll.headStatus = StatusErr
	}
}

// Tail sets the cursor to the last element of the parent list.
//
// Precondition: the parent list is not empty.
// Postcondition: the cursor is set to tail and StatusOk is set;
// if the precondition is violated, the cursor is unchanged and StatusErr is set.
func (ll *ParentList[T]) Tail() {
	if ll.IsValue() {
		ll.cursor = ll.tail
		ll.tailStatus = StatusOk
	} else {
		ll.tailStatus = StatusErr
	}
}

// Right moves the cursor one node to the right.
//
// Precondition: the cursor is set and there is a node to the right.
// Postcondition: the cursor is moved to the next node and StatusOk is set;
// if the precondition is violated, the cursor is unchanged and StatusErr is set.
func (ll *ParentList[T]) Right() {
	if ll.IsValue() && ll.cursor.getNext() != nil {
		ll.cursor = ll.cursor.getNext()
		ll.rightStatus = StatusOk
	} else {
		ll.rightStatus = StatusErr
	}
}

// PutRight inserts a new node with the given value after the current cursor.
//
// Precondition: the parent list is not empty (cursor is set).
// Postcondition: a new node with val is inserted after the cursor, size is incremented, StatusOk is set;
// if the precondition is violated, the list is unchanged and StatusErr is set.
func (ll *ParentList[T]) PutRight(val T) {
	if !ll.IsValue() {
		ll.putRightStatus = StatusErr
		return
	}

	newNode := newNode(val)
	newNode.setPrev(ll.cursor)
	next := ll.cursor.getNext()
	newNode.setNext(next)
	if next != nil {
		next.setPrev(newNode)
	} else {
		ll.tail = newNode
	}
	ll.cursor.setNext(newNode)
	ll.size++
	ll.putRightStatus = StatusOk
}

// PutLeft inserts a new node with the given value before the current cursor.
//
// Precondition: the parent list is not empty (cursor is set).
// Postcondition: a new node with val is inserted before the cursor, size is incremented, StatusOk is set;
// if the precondition is violated, the list is unchanged and StatusErr is set.
func (ll *ParentList[T]) PutLeft(val T) {
	if !ll.IsValue() {
		ll.putLeftStatus = StatusErr
		return
	}

	newNode := newNode(val)
	newNode.setNext(ll.cursor)
	prev := ll.cursor.getPrev()
	newNode.setPrev(prev)
	if prev != nil {
		prev.setNext(newNode)
	} else {
		ll.head = newNode
	}
	ll.cursor.setPrev(newNode)
	ll.size++
	ll.putLeftStatus = StatusOk
}

// Remove deletes the node at the cursor and shifts the cursor to the right neighbor if it exists,
// otherwise to the left neighbor if it exists.
//
// Precondition: the parent list is not empty (cursor is set).
// Postcondition: the current node is deleted, size is decremented, cursor moves right or left
// (or becomes nil if the list becomes empty), StatusOk is set;
// if the precondition is violated, the list is unchanged and StatusErr is set.
func (ll *ParentList[T]) Remove() {
	if !ll.IsValue() {
		ll.removeStatus = StatusErr
		return
	}

	ll.removeNode(ll.cursor)
	ll.removeStatus = StatusOk
}

// Clear deletes all nodes from the parent list.
//
// Postcondition: all nodes are deleted, size is 0, head/tail/cursor are nil, all statuses are reset to StatusNil.
func (ll *ParentList[T]) Clear() {
	ll.head = nil
	ll.tail = nil
	ll.cursor = nil
	ll.size = 0
	ll.headStatus = StatusNil
	ll.tailStatus = StatusNil
	ll.rightStatus = StatusNil
	ll.getStatus = StatusNil
	ll.putRightStatus = StatusNil
	ll.putLeftStatus = StatusNil
	ll.removeStatus = StatusNil
	ll.addToEmptyStatus = StatusNil
	ll.replaceStatus = StatusNil
	ll.findStatus = StatusNil
}

// AddToEmpty adds a new node with the given value to an empty parent list.
//
// Precondition: the parent list is empty.
// Postcondition: a new node with val becomes head, tail, and cursor, size is 1, StatusOk is set;
// if the precondition is violated, the list is unchanged and StatusErr is set.
func (ll *ParentList[T]) AddToEmpty(val T) {
	if ll.IsValue() {
		ll.addToEmptyStatus = StatusErr
	} else {
		newNode := newNode(val)
		ll.head = newNode
		ll.tail = newNode
		ll.cursor = newNode
		ll.size = 1
		ll.addToEmptyStatus = StatusOk
	}
}

// AddTail adds a new node with the given value to the end of the parent list.
//
// Postcondition: a new node with val is added at the tail (and becomes head/cursor if list was empty),
// size is incremented.
func (ll *ParentList[T]) AddTail(val T) {
	newNode := newNode(val)

	if !ll.IsValue() {
		ll.head = newNode
		ll.tail = newNode
		ll.cursor = newNode
		ll.size = 1
	} else {
		prev := ll.tail
		ll.tail = newNode
		newNode.setPrev(prev)
		prev.setNext(newNode)
		ll.size++
	}
}

// Replace replaces the value of the current node with the given value.
//
// Precondition: the parent list is not empty (cursor is set).
// Postcondition: the current node's value becomes val and StatusOk is set;
// if the precondition is violated, the list is unchanged and StatusErr is set.
func (ll *ParentList[T]) Replace(val T) {
	if !ll.IsValue() {
		ll.replaceStatus = StatusErr
	} else {
		ll.cursor.setValue(val)
		ll.replaceStatus = StatusOk
	}
}

// Find moves the cursor to the next node with the given value (starting after the current cursor).
//
// Precondition: the parent list is not empty.
// Postcondition: if found, cursor is set to the matching node and StatusOk is set;
// otherwise cursor is unchanged and StatusErr is set.
func (ll *ParentList[T]) Find(val T) {
	ll.findStatus = StatusErr

	if !ll.IsValue() {
		return
	}

	for curr := ll.cursor.getNext(); curr != nil; curr = curr.getNext() {
		if curr.getValue() == val {
			ll.cursor = curr
			ll.findStatus = StatusOk
			break
		}
	}
}

// RemoveAll deletes all nodes with the given value from the parent list.
//
// Postcondition: all nodes equal to val are removed, size is decreased accordingly,
// cursor is updated if current node was deleted (or becomes nil if list becomes empty).
func (ll *ParentList[T]) RemoveAll(val T) {
	curr := ll.head

	for curr != nil {
		next := curr.getNext()

		if curr.getValue() == val {
			ll.removeNode(curr)
		}

		curr = next
	}
}

func (ll *ParentList[T]) removeNode(target *node[T]) {
	ll.shiftCursorFrom(target)
	ll.unlinkPrev(target)
	ll.unlinkNext(target)

	target.setNext(nil)
	target.setPrev(nil)
	ll.size--
}

func (ll *ParentList[T]) shiftCursorFrom(target *node[T]) {
	if target != ll.cursor {
		return
	}

	if target.getNext() != nil {
		ll.cursor = target.getNext()
		return
	}

	ll.cursor = target.getPrev()
}

func (ll *ParentList[T]) unlinkPrev(target *node[T]) {
	if target.getPrev() == nil {
		ll.head = target.getNext()
	} else {
		target.getPrev().setNext(target.getNext())
	}
}

func (ll *ParentList[T]) unlinkNext(target *node[T]) {
	if target.getNext() == nil {
		ll.tail = target.getPrev()
	} else {
		target.getNext().setPrev(target.getPrev())
	}
}

// --- Queries ---

// Get returns the value of the node at the cursor.
//
// Precondition: the cursor is set to a node (list is not empty).
// Postcondition: the value of the current node is returned and StatusOk is set;
// if the precondition is violated, zero value of T is returned and StatusErr is set.
func (ll *ParentList[T]) Get() T {
	var result T
	ll.getStatus = StatusErr

	if ll.IsValue() {
		result = ll.cursor.getValue()
		ll.getStatus = StatusOk
	}

	return result
}

// Size returns the number of elements in the parent list.
func (ll *ParentList[T]) Size() int {
	return ll.size
}

// IsHead reports whether the cursor is at the head of the parent list.
func (ll *ParentList[T]) IsHead() bool {
	return ll.IsValue() && ll.cursor == ll.head
}

// IsTail reports whether the cursor is at the tail of the parent list.
func (ll *ParentList[T]) IsTail() bool {
	return ll.IsValue() && ll.cursor == ll.tail
}

// IsValue reports whether the cursor is currently set to a valid node (i.e., list is not empty).
func (ll *ParentList[T]) IsValue() bool {
	return ll.cursor != nil
}

// --- Status Queries ---

// GetHeadStatus returns the status of the last Head() call.
func (ll *ParentList[T]) GetHeadStatus() Status {
	return ll.headStatus
}

// GetTailStatus returns the status of the last Tail() call.
func (ll *ParentList[T]) GetTailStatus() Status {
	return ll.tailStatus
}

// GetRightStatus returns the status of the last Right() call.
func (ll *ParentList[T]) GetRightStatus() Status {
	return ll.rightStatus
}

// GetGetStatus returns the status of the last Get() call.
func (ll *ParentList[T]) GetGetStatus() Status {
	return ll.getStatus
}

// GetPutRightStatus returns the status of the last PutRight() call.
func (ll *ParentList[T]) GetPutRightStatus() Status {
	return ll.putRightStatus
}

// GetPutLeftStatus returns the status of the last PutLeft() call.
func (ll *ParentList[T]) GetPutLeftStatus() Status {
	return ll.putLeftStatus
}

// GetRemoveStatus returns the status of the last Remove() call.
func (ll *ParentList[T]) GetRemoveStatus() Status {
	return ll.removeStatus
}

// GetAddToEmptyStatus returns the status of the last AddToEmpty() call.
func (ll *ParentList[T]) GetAddToEmptyStatus() Status {
	return ll.addToEmptyStatus
}

// GetReplaceStatus returns the status of the last Replace() call.
func (ll *ParentList[T]) GetReplaceStatus() Status {
	return ll.replaceStatus
}

// GetFindStatus returns the status of the last Find() call.
func (ll *ParentList[T]) GetFindStatus() Status {
	return ll.findStatus
}

type LinkedList[T comparable] struct {
	ParentList[T]
}

// NewLinkedList creates and returns a new empty singly-navigated linked list.
//
// Postcondition: a new empty linked list is created, cursor is nil, all statuses are StatusNil.
func NewLinkedList[T comparable]() *LinkedList[T] {
	return &LinkedList[T]{}
}

type TwoWayList[T comparable] struct {
	ParentList[T]
	leftStatus Status
}

// NewTwoWayList creates and returns a new empty two-way linked list.
//
// Postcondition: a new empty two-way list is created, cursor is nil, all statuses are StatusNil.
func NewTwoWayList[T comparable]() *TwoWayList[T] {
	return &TwoWayList[T]{}
}

// Clear deletes all nodes from the two-way list.
//
// Postcondition: all nodes are deleted, size is 0, head/tail/cursor are nil, all statuses are reset to StatusNil.
func (twl *TwoWayList[T]) Clear() {
	twl.ParentList.Clear()
	twl.leftStatus = StatusNil
}

// Left moves the cursor one node to the left.
//
// Precondition: the cursor is set and there is a node to the left.
// Postcondition: the cursor is moved to the previous node and StatusOk is set;
// if the precondition is violated, the cursor is unchanged and StatusErr is set.
func (twl *TwoWayList[T]) Left() {
	if twl.IsValue() && twl.cursor.getPrev() != nil {
		twl.cursor = twl.cursor.getPrev()
		twl.leftStatus = StatusOk
	} else {
		twl.leftStatus = StatusErr
	}
}

// GetLeftStatus returns the status of the last Left() call.
func (twl *TwoWayList[T]) GetLeftStatus() Status {
	return twl.leftStatus
}
