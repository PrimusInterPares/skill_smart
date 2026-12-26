// Package hashtable implements HashTable ADT.
package hashtable

import (
	"errors"
	"fmt"
	"hash/maphash"
	"reflect"
)

var (
	ErrNonPositiveCapacity = errors.New("hash size must be positive")
)

type Status int
type slotStatus byte

const (
	// operation statuses
	StatusNil Status = 0 // operation has not been called yet
	StatusOk  Status = 1 // last operation succeeded
	StatusErr Status = 2 // operation precondition violated
	// slot statuses
	statusEmpty    slotStatus = 0 // Slot is free
	statusOccupied slotStatus = 1 // Slot is occupied
	statusDeleted  slotStatus = 2 // Slot is deleted (tombstone)
)

type HashTable[T any] struct {
	capacity     int // max size
	count        int
	elements     []slot[T]
	probe        probingFunc
	seed         maphash.Seed
	addStatus    Status
	removeStatus Status
}

// NewHashTable creates and returns a new empty hash table with the given positive maximum size.
//
// Precondition: maxSize > 0.
// Postcondition: a new empty hash table is created, size is 0, all statuses are StatusNil.
func NewHashTable[T any](maxSize int) (*HashTable[T], error) {
	if maxSize <= 0 {
		return nil, ErrNonPositiveCapacity
	}

	return &HashTable[T]{
		capacity:     maxSize,
		probe:        newLinearProbing(maxSize),
		elements:     make([]slot[T], maxSize),
		seed:         maphash.MakeSeed(),
		addStatus:    StatusNil,
		removeStatus: StatusNil,
	}, nil
}

// Add inserts the given value into the hash table.
//
// Precondition: the hash table has a free slot or already contains val.
// Postcondition: val is present in the hash table, StatusOk is set;
// if the precondition is violated, the hash table is unchanged, StatusErr is set.
func (ht *HashTable[T]) Add(val T) {
	ht.addStatus = StatusErr

	index := ht.seekSlot(val)
	if index == -1 {
		return
	}

	if !ht.elements[index].isOccupied() {
		ht.count++
	}
	ht.elements[index].occupy(val)
	ht.addStatus = StatusOk
}

// Remove deletes the given value from the hash table.
//
// Precondition: val exists in the hash table.
// Postcondition: val is deleted from the hash table, size is decremented, StatusOk is set;
// if the precondition is violated, the hash table is unchanged, StatusErr is set.
func (ht *HashTable[T]) Remove(val T) {
	ht.removeStatus = StatusErr

	index := ht.seekSlot(val)
	if index == -1 || !ht.elements[index].isOccupied() {
		return
	}

	ht.elements[index].delete()
	ht.count--
	ht.removeStatus = StatusOk
}

// Clear removes all elements from the hash table and resets all statuses.
//
// Postcondition: all elements are deleted, size is 0, all statuses are StatusNil.
func (ht *HashTable[T]) Clear() {
	ht.elements = make([]slot[T], ht.capacity)
	ht.count = 0
	ht.addStatus = StatusNil
	ht.removeStatus = StatusNil
}

// Size returns the current number of elements in the hash table.
func (ht *HashTable[T]) Size() int {
	return ht.count
}

// Contains reports whether the given value exists in the hash table.
func (ht *HashTable[T]) Contains(val T) bool {
	index := ht.seekSlot(val)

	return index != -1 && ht.elements[index].isOccupied()
}

// GetAddStatus returns the status of the last Add() call.
func (ht *HashTable[T]) GetAddStatus() Status {
	return ht.addStatus
}

// GetRemoveStatus returns the status of the last Remove() call.
func (ht *HashTable[T]) GetRemoveStatus() Status {
	return ht.removeStatus
}

func (ht *HashTable[T]) isEqual(a, b T) bool {
	return reflect.DeepEqual(a, b)
}

func (ht *HashTable[T]) hashFun(val T) int {
	var h maphash.Hash
	h.SetSeed(ht.seed)
	_, _ = fmt.Fprintf(&h, "%T:%#v", val, val)

	return int(h.Sum64()&0x7FFFFFFF) % ht.capacity
}

func (ht *HashTable[T]) seekSlot(val T) int {
	baseHash := ht.hashFun(val)
	firstTombstone := -1

	for attempt := range ht.capacity {
		index := ht.probe(baseHash, attempt, ht.capacity)
		element := ht.elements[index]

		if element.isEmpty() && firstTombstone != -1 {
			return firstTombstone
		}
		if element.isEmpty() {
			return index
		}
		if element.isOccupied() && ht.isEqual(element.value, val) {
			return index
		}
		if element.isDeleted() && firstTombstone == -1 {
			firstTombstone = index
		}
	}

	return firstTombstone
}

func findCoprimeStep(maxSize int) int {
	if maxSize == 1 {
		return 1
	}

	for step := 2; ; step++ {
		if areCoprime(maxSize, step) {
			return step
		}
	}
}

func areCoprime(a, b int) bool {
	return gcd(a, b) == 1
}

// get common divider
func gcd(a, b int) int {
	for b != 0 {
		a, b = b, a%b
	}

	return a
}

// ---

type slot[T any] struct {
	value  T
	status slotStatus
}

func (s *slot[T]) occupy(val T) {
	s.value = val
	s.status = statusOccupied
}

func (s *slot[T]) delete() {
	var zero T
	s.value = zero
	s.status = statusDeleted
}

func (s *slot[T]) isOccupied() bool {
	return s.status == statusOccupied
}

func (s *slot[T]) isEmpty() bool {
	return s.status == statusEmpty
}

func (s *slot[T]) isDeleted() bool {
	return s.status == statusDeleted
}

// ---

type probingFunc func(hash, attempt, capacity int) int

func newLinearProbing(maxSize int) probingFunc {
	step := findCoprimeStep(maxSize)

	return func(hash, attempt, capacity int) int {
		return (hash + (attempt%capacity)*step) % capacity
	}
}
