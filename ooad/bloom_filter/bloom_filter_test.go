package bloomfilter_test

import (
	"testing"

	bloomfilter "ooad/bloom_filter"

	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

func TestNewBloomFilter(t *testing.T) {
	bf, err := bloomfilter.NewBloomFilter[string](64)
	require.NoError(t, err)
	require.NotNil(t, bf)

	bfZero, errZero := bloomfilter.NewBloomFilter[string](0)
	require.ErrorIs(t, errZero, bloomfilter.ErrNonPositiveSize)
	assert.Nil(t, bfZero)

	bfNeg, errNeg := bloomfilter.NewBloomFilter[string](-10)
	require.ErrorIs(t, errNeg, bloomfilter.ErrNonPositiveSize)
	assert.Nil(t, bfNeg)
}

func TestBloomFilter_AddAndIsValue(t *testing.T) {
	bf, err := bloomfilter.NewBloomFilter[string](128)
	require.NoError(t, err)

	assert.False(t, bf.IsValue("alpha"))

	bf.Add("alpha")
	bf.Add("beta")
	bf.Add("gamma")

	assert.True(t, bf.IsValue("alpha"))
	assert.True(t, bf.IsValue("beta"))
	assert.True(t, bf.IsValue("gamma"))
	assert.False(t, bf.IsValue("delta"))
}

func TestBloomFilter_NonComparableSliceType(t *testing.T) {
	bf, err := bloomfilter.NewBloomFilter[[]int](64)
	require.NoError(t, err)

	bf.Add([]int{1, 2, 3})
	assert.True(t, bf.IsValue([]int{1, 2, 3}))
	assert.False(t, bf.IsValue([]int{4, 5, 6}))
}

func TestBloomFilter_SingleBitFalsePositive(t *testing.T) {
	bf, err := bloomfilter.NewBloomFilter[int](1)
	require.NoError(t, err)

	assert.False(t, bf.IsValue(10))

	bf.Add(10)
	assert.True(t, bf.IsValue(10))
	assert.True(t, bf.IsValue(999))
}

func TestBloomFilter_Clear(t *testing.T) {
	bf, err := bloomfilter.NewBloomFilter[string](64)
	require.NoError(t, err)

	bf.Add("hello")
	bf.Add("world")
	require.True(t, bf.IsValue("hello"))

	bf.Clear()

	assert.False(t, bf.IsValue("hello"))
	assert.False(t, bf.IsValue("world"))

	bf.Add("new")
	assert.True(t, bf.IsValue("new"))
}

func TestBloomFilter_ZeroValue(t *testing.T) {
	var bf bloomfilter.BloomFilter[int]

	assert.False(t, bf.IsValue(42))
	bf.Add(42)
	assert.False(t, bf.IsValue(42))

	bf.Clear()
	assert.False(t, bf.IsValue(42))
}
