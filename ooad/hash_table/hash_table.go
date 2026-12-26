// Package hashtable implements HashTable ADT.
package hashtable

import (
	"errors"
	"fmt"
	"hash/maphash"
	"reflect"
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

var (
	ErrNonPositiveCapacity = errors.New("hash size must be positive")
)

type HashTable[T any] struct {
	capacity     int // max size
	count        int
	slots        []T
	statuses     []slotStatus
	step         int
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
		step:         findCoprimeStep(maxSize),
		slots:        make([]T, maxSize),
		statuses:     make([]slotStatus, maxSize),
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

	if !ht.isOccupied(ht.statuses[index]) {
		ht.count++
	}
	ht.slots[index] = val
	ht.statuses[index] = statusOccupied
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
	if index == -1 || !ht.isOccupied(ht.statuses[index]) {
		return
	}

	var zero T
	ht.slots[index] = zero
	ht.statuses[index] = statusDeleted
	ht.count--
	ht.removeStatus = StatusOk
}

// Clear removes all elements from the hash table and resets all statuses.
//
// Postcondition: all elements are deleted, size is 0, all statuses are StatusNil.
func (ht *HashTable[T]) Clear() {
	ht.slots = make([]T, ht.capacity)
	ht.statuses = make([]slotStatus, ht.capacity)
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

	return index != -1 && ht.isOccupied(ht.statuses[index])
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
	index := ht.hashFun(val)
	firstTombstone := -1

	for range ht.capacity {
		status := ht.statuses[index]

		if ht.isEmpty(status) && firstTombstone != -1 { // 1. reuse tombstone
			return firstTombstone
		}

		if ht.isEmpty(status) {
			return index // 2. use empty slot
		}

		if ht.isOccupied(status) && ht.isEqual(ht.slots[index], val) {
			return index // 3. value already exists
		}

		if ht.isDeleted(status) && firstTombstone == -1 {
			firstTombstone = index // store first tombstone met for reuse
		}

		index = (index + ht.step) % ht.capacity
	}

	return firstTombstone
}

func (ht *HashTable[T]) isOccupied(status slotStatus) bool {
	return status == statusOccupied
}

func (ht *HashTable[T]) isEmpty(status slotStatus) bool {
	return status == statusEmpty
}

func (ht *HashTable[T]) isDeleted(status slotStatus) bool {
	return status == statusDeleted
}

func findCoprimeStep(maxSize int) int {
	if maxSize == 1 {
		return 1
	}

	step := 2
	for step <= maxSize {
		if areCoprime(maxSize, step) {
			return step
		}

		step++
	}

	return step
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
