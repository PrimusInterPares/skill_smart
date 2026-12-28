// Package nativedictionary implements NativeDictionary ADT.
package nativedictionary

import "hash/maphash"

type Status int

const (
	StatusNil Status = 0 // operation has not been called yet
	StatusOk  Status = 1 // last operation succeeded
	StatusErr Status = 2 // operation precondition violate
)

// NativeDictionary represents a key-value dictionary ADT with string keys.
type NativeDictionary[T any] struct {
	storage      dictStorage[T]
	getStatus    Status
	putStatus    Status
	removeStatus Status
}

// NewNativeDictionary creates and returns a new empty dictionary.
//
// Postcondition: a new empty dictionary is created, size is 0, all statuses are StatusNil.
func NewNativeDictionary[T any]() *NativeDictionary[T] {
	return &NativeDictionary[T]{
		storage:      newHashStorage[T](),
		getStatus:    StatusNil,
		putStatus:    StatusNil,
		removeStatus: StatusNil,
	}
}

// Put adds a new (key, val) pair or updates the value for an existing key.
//
// Precondition: none.
// Postcondition: (key, val) pair is stored in the dictionary, StatusOk is set.
func (nd *NativeDictionary[T]) Put(key string, val T) {
	nd.ensureStorage()
	nd.putStatus = nd.storage.Put(key, val)
}

// Remove deletes the value associated with the given key.
//
// Precondition: key exists in the dictionary.
// Postcondition: the entry is removed, size is decremented, StatusOk is set;
// if the precondition is violated, the dictionary is unchanged, StatusErr is set.
func (nd *NativeDictionary[T]) Remove(key string) {
	nd.ensureStorage()
	nd.removeStatus = nd.storage.Remove(key)
}

// Clear removes all entries and resets all statuses.
//
// Postcondition: all entries are removed, size is 0, all statuses are set to StatusNil.
func (nd *NativeDictionary[T]) Clear() {
	nd.ensureStorage()
	nd.storage.Clear()
	nd.getStatus = StatusNil
	nd.putStatus = StatusNil
	nd.removeStatus = StatusNil
}

// Get returns the value associated with the given key.
//
// Precondition: key exists in the dictionary.
// Postcondition: the value for key is returned, StatusOk is set;
// if the precondition is violated, zero value of T is returned, StatusErr is set.
func (nd *NativeDictionary[T]) Get(key string) T {
	nd.ensureStorage()
	result, status := nd.storage.Get(key)
	nd.getStatus = status

	return result
}

// IsKey reports whether the given key exists in the dictionary.
func (nd *NativeDictionary[T]) IsKey(key string) bool {
	nd.ensureStorage()
	return nd.storage.IsKey(key)
}

// Size returns the number of entries in the dictionary.
func (nd *NativeDictionary[T]) Size() int {
	nd.ensureStorage()
	return nd.storage.Size()
}

// GetGetStatus returns the status of the last Get() call.
func (nd *NativeDictionary[T]) GetGetStatus() Status {
	return nd.getStatus
}

// GetPutStatus returns the status of the last Put() call.
func (nd *NativeDictionary[T]) GetPutStatus() Status {
	return nd.putStatus
}

// GetRemoveStatus returns the status of the last Remove() call.
func (nd *NativeDictionary[T]) GetRemoveStatus() Status {
	return nd.removeStatus
}

func (nd *NativeDictionary[T]) ensureStorage() {
	if nd.storage == nil {
		nd.storage = newHashStorage[T]()
	}
}

// ---

type dictStorage[T any] interface {
	Get(key string) (T, Status)
	Put(key string, val T) Status
	Remove(key string) Status
	IsKey(key string) bool
	Size() int
	Clear()
}

// ---

type slotStatus byte

const (
	minimalCapacity int        = 16
	statusEmpty     slotStatus = 0
	statusOccupied  slotStatus = 1
	statusDeleted   slotStatus = 2
)

type entry[T any] struct {
	key    string
	value  T
	status slotStatus
}

func (e *entry[T]) occupy(key string, val T) {
	e.key = key
	e.value = val
	e.status = statusOccupied
}

func (e *entry[T]) delete() {
	var zero T
	e.key = ""
	e.value = zero
	e.status = statusDeleted
}

func (e *entry[T]) isOccupied() bool {
	return e.status == statusOccupied
}

func (e *entry[T]) isEmpty() bool {
	return e.status == statusEmpty
}

func (e *entry[T]) isDeleted() bool {
	return e.status == statusDeleted
}

// ---

type hashStorage[T any] struct {
	entries      []entry[T]
	capacity     int
	count        int
	deletedCount int
	probe        probingFunc
	seed         maphash.Seed
}

func newHashStorage[T any]() *hashStorage[T] {
	return &hashStorage[T]{
		entries:      make([]entry[T], minimalCapacity),
		capacity:     minimalCapacity,
		count:        0,
		deletedCount: 0,
		probe:        newLinearProbing(minimalCapacity),
		seed:         maphash.MakeSeed(),
	}
}

func (hs *hashStorage[T]) Put(key string, val T) Status {
	if hs.rehashRequired() {
		hs.rehash()
	}

	index := hs.seekSlot(key)
	if hs.entries[index].isDeleted() {
		hs.deletedCount--
	}
	if !hs.entries[index].isOccupied() {
		hs.count++
	}
	hs.entries[index].occupy(key, val)

	return StatusOk
}

func (hs *hashStorage[T]) Get(key string) (T, Status) {
	var zero T
	index := hs.seekSlot(key)
	if !hs.entries[index].isOccupied() {
		return zero, StatusErr
	}

	return hs.entries[index].value, StatusOk
}

func (hs *hashStorage[T]) Remove(key string) Status {
	index := hs.seekSlot(key)
	if !hs.entries[index].isOccupied() {
		return StatusErr
	}

	hs.entries[index].delete()
	hs.count--
	hs.deletedCount++

	return StatusOk
}

func (hs *hashStorage[T]) IsKey(key string) bool {
	index := hs.seekSlot(key)
	return hs.entries[index].isOccupied()
}

func (hs *hashStorage[T]) Size() int {
	return hs.count
}

func (hs *hashStorage[T]) Clear() {
	hs.entries = make([]entry[T], minimalCapacity)
	hs.capacity = minimalCapacity
	hs.count = 0
	hs.deletedCount = 0
	hs.probe = newLinearProbing(minimalCapacity)
	hs.seed = maphash.MakeSeed()
}

func (hs *hashStorage[T]) hashFun(key string) int {
	h := maphash.String(hs.seed, key)
	return int(h&0x7FFFFFFF) % hs.capacity
}

func (hs *hashStorage[T]) seekSlot(key string) int {
	baseHash := hs.hashFun(key)
	firstTombstone := -1

	for attempt := range hs.capacity {
		index := hs.probe(baseHash, attempt, hs.capacity)
		el := hs.entries[index]

		if el.isEmpty() && firstTombstone != -1 {
			return firstTombstone
		}
		if el.isEmpty() {
			return index
		}
		if el.isOccupied() && el.key == key {
			return index
		}
		if el.isDeleted() && firstTombstone == -1 {
			firstTombstone = index
		}
	}

	return firstTombstone
}

func (hs *hashStorage[T]) rehashRequired() bool {
	return (hs.count+hs.deletedCount)*4 >= hs.capacity*3
}

func (hs *hashStorage[T]) rehash() {
	oldEntries := hs.entries
	newCapacity := hs.capacity

	if hs.count*4 >= hs.capacity {
		newCapacity = hs.capacity * 2
	}

	hs.entries = make([]entry[T], newCapacity)
	hs.capacity = newCapacity
	hs.count = 0
	hs.deletedCount = 0
	hs.probe = newLinearProbing(newCapacity)

	for _, el := range oldEntries {
		if el.isOccupied() {
			hs.Put(el.key, el.value)
		}
	}
}

// ---

type probingFunc func(hash, attempt, capacity int) int

func newLinearProbing(maxSize int) probingFunc {
	step := findCoprimeStep(maxSize)

	return func(hash, attempt, capacity int) int {
		return (hash + (attempt%capacity)*step) % capacity
	}
}

func findCoprimeStep(maxSize int) int {
	for step := 2; ; step++ {
		if gcd(maxSize, step) == 1 {
			return step
		}
	}
}

func gcd(a, b int) int {
	for b != 0 {
		a, b = b, a%b
	}

	return a
}
