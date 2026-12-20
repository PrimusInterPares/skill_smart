// Package dynarray implements DynArray ADT.
package dynarray

type Status int

const (
	decreaseBufferRatio float64 = 1.5
	increaseBufferRatio int     = 2
	minimalBufferSize   int     = 16
	StatusNil           Status  = 0 // operation has not been called yet
	StatusOk            Status  = 1 // last operation succeeded
	StatusErr           Status  = 2 // operation precondition violated
)

type DynArray[T any] struct {
	array         []T
	capacity      int
	count         int
	getItemStatus Status
	insertStatus  Status
	removeStatus  Status
	replaceStatus Status
}

// --- Constructor ---

// NewDynArray creates and returns a new empty dynamic array.
//
// Postcondition: a new empty dynamic array created, all statuses are StatusNil.
func NewDynArray[T any]() *DynArray[T] {
	da := &DynArray[T]{}
	da.Clear()

	return da
}

func (da *DynArray[T]) makeArray(capacity int) {
	newArr := make([]T, capacity)
	copy(newArr, da.array)
	da.array = newArr
	da.capacity = capacity
}

// --- Commands ---

// Insert adds an element with `val` value into dynamic array at `index` position moving forward next elements.
//
// Precondition: 0 <= index <= Size().
// Postcondition: a new element is inserted at the specified index,
// next elements are moved forward, Size() is incremented, StatusOk is set;
// if precondition is violated, an element is not inserted, StatusErr is set.
func (da *DynArray[T]) Insert(index int, val T) {
	if index < 0 || index > da.Size() {
		da.insertStatus = StatusErr
		return
	}

	if da.count == da.capacity {
		da.increaseBuffer()
	}

	copy(da.array[index+1:da.count+1], da.array[index:da.count])
	da.array[index] = val
	da.count++
	da.insertStatus = StatusOk
}

// Remove deletes value at `index` position.
//
// Precondition: 0 <= index < Size(), there is an element at index position.
// Postcondition: the element at `index` position is deleted, Size() is decremented,
// subsequent elements are shifted left, StatusOk is set;
// if the precondition is violated, the element is not deleted, StatusErr is set.
func (da *DynArray[T]) Remove(index int) {
	if index < 0 || index >= da.Size() {
		da.removeStatus = StatusErr
		return
	}

	copy(da.array[index:da.count-1], da.array[index+1:da.count])
	var dummy T
	da.array[da.count-1] = dummy
	da.count--
	da.removeStatus = StatusOk

	if da.count*2 < da.capacity && da.capacity > minimalBufferSize {
		da.decreaseBuffer()
	}
}

func (da *DynArray[T]) increaseBuffer() {
	newCap := da.capacity * increaseBufferRatio

	if newCap == 0 {
		newCap = minimalBufferSize
	}

	da.makeArray(newCap)
}

func (da *DynArray[T]) decreaseBuffer() {
	newCap := int(float64(da.capacity) / decreaseBufferRatio)

	da.makeArray(max(newCap, minimalBufferSize))
}

// Replace changes the value of the element at `index` position to `val`.
//
// Precondition: index is valid, there is an element at `index` position.
// Postcondition: the value of the element at `index` position is changed to `val`, StatusOk is set;
// if the precondition is violated, the value is not changed, StatusErr is set.
func (da *DynArray[T]) Replace(index int, val T) {
	da.replaceStatus = StatusErr

	if index >= 0 && index < da.Size() {
		da.array[index] = val
		da.replaceStatus = StatusOk
	}
}

// Clear deletes all elements from the dynamic array and sets all statuses to StatusNil.
func (da *DynArray[T]) Clear() {
	da.array = make([]T, minimalBufferSize)
	da.capacity = minimalBufferSize
	da.count = 0
	da.getItemStatus = StatusNil
	da.insertStatus = StatusNil
	da.removeStatus = StatusNil
	da.replaceStatus = StatusNil
}

// --- Queries ---

// Size returns the amount of elements in the dynamic array.
func (da *DynArray[T]) Size() int {
	return da.count
}

// GetItem returns the value of the element at `index` position.
//
// Precondition: index is valid.
// Postcondition: the value at index is returned and StatusOk is set;
// if the precondition is violated, zero value of T is returned and StatusErr is set.
func (da *DynArray[T]) GetItem(index int) T {
	var result T
	da.getItemStatus = StatusErr

	if index >= 0 && index < da.Size() {
		result = da.array[index]
		da.getItemStatus = StatusOk
	}

	return result
}

// GetGetItemStatus returns the status of the last GetItem() call.
func (da *DynArray[T]) GetGetItemStatus() Status {
	return da.getItemStatus
}

// GetInsertStatus returns the status of the last Insert() call.
func (da *DynArray[T]) GetInsertStatus() Status {
	return da.insertStatus
}

// GetRemoveStatus returns the status of the last Remove() call.
func (da *DynArray[T]) GetRemoveStatus() Status {
	return da.removeStatus
}

// GetReplaceStatus returns the status of the last Replace() call.
func (da *DynArray[T]) GetReplaceStatus() Status {
	return da.replaceStatus
}
