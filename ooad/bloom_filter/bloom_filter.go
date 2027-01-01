// Package bloomfilter implements BloomFilter ADT.
package bloomfilter

import (
	"errors"
	"fmt"
	"hash/maphash"
)

var (
	ErrNonPositiveSize = errors.New("filter length must be positive")
)

// BloomFilter represents a probabilistic set ADT for fast membership testing.
type BloomFilter[T any] struct {
	bits  bitSet
	seed1 maphash.Seed
	seed2 maphash.Seed
}

// NewBloomFilter creates and returns a new empty Bloom filter with the given positive bit length.
//
// Precondition: flen > 0.
// Postcondition: a new empty Bloom filter is created.
func NewBloomFilter[T any](flen int) (*BloomFilter[T], error) {
	if flen <= 0 {
		return nil, ErrNonPositiveSize
	}

	return &BloomFilter[T]{
		bits:  newBitSet(flen),
		seed1: maphash.MakeSeed(),
		seed2: maphash.MakeSeed(),
	}, nil
}

// Add inserts the given value into the Bloom filter.
//
// Postcondition: bits corresponding to hashes of val are set to 1.
func (bf *BloomFilter[T]) Add(val T) {
	if bf.bits.bitLength() == 0 {
		return
	}

	h1, h2 := bf.hash1(val), bf.hash2(val)

	bf.bits.set(uint(h1))
	bf.bits.set(uint(h2))
}

// Clear resets all bits in the Bloom filter to 0.
//
// Postcondition: all bits are cleared.
func (bf *BloomFilter[T]) Clear() {
	bf.bits.clear()
	bf.seed1 = maphash.MakeSeed()
	bf.seed2 = maphash.MakeSeed()
}

// IsValue reports whether the given value might be present in the Bloom filter.
// Returns false if the value is definitely absent, or true if it is probably present.
func (bf *BloomFilter[T]) IsValue(val T) bool {
	if bf.bits.bitLength() == 0 {
		return false
	}

	h1, h2 := bf.hash1(val), bf.hash2(val)

	return bf.bits.test(uint(h1)) && bf.bits.test(uint(h2))
}

func (bf *BloomFilter[T]) hash1(val T) int {
	return bf.hashFun(val, bf.seed1)
}

func (bf *BloomFilter[T]) hash2(val T) int {
	return bf.hashFun(val, bf.seed2)
}

func (bf *BloomFilter[T]) hashFun(val T, seed maphash.Seed) int {
	var h maphash.Hash
	h.SetSeed(seed)
	_, _ = fmt.Fprintf(&h, "%T:%#v", val, val)

	return int(h.Sum64()&0x7FFFFFFF) % bf.bits.bitLength()
}

type bitSet struct {
	length int
	words  []uint32
}

func newBitSet(length int) bitSet {
	return bitSet{
		length: length,
		words:  initWords((length + 31) >> 5),
	}
}

func (bs *bitSet) set(idx uint) {
	bs.words[idx>>5] |= uint32(1) << (idx & 31)
}

func (bs *bitSet) test(idx uint) bool {
	return (bs.words[idx>>5] & (uint32(1) << (idx & 31))) != 0
}

func (bs *bitSet) clear() {
	bs.words = initWords((bs.bitLength() + 31) >> 5)
}

func (bs *bitSet) bitLength() int {
	return bs.length
}

func initWords(size int) []uint32 {
	return make([]uint32, size)
}
