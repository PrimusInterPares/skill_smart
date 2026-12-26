package hashtable_test

import (
	"testing"

	hashtable "ooad/hash_table"

	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

func TestNewHashTable(t *testing.T) {
	t.Run("creates empty table with positive capacity", func(t *testing.T) {
		ht, err := hashtable.NewHashTable[string](10)
		require.NoError(t, err)
		require.NotNil(t, ht)

		assert.Equal(t, 0, ht.Size())
		assert.Equal(t, hashtable.StatusNil, ht.GetAddStatus())
		assert.Equal(t, hashtable.StatusNil, ht.GetRemoveStatus())
	})

	t.Run("capacity of 1 works properly", func(t *testing.T) {
		ht, err := hashtable.NewHashTable[int](1)
		require.NoError(t, err)

		ht.Add(42)
		assert.Equal(t, hashtable.StatusOk, ht.GetAddStatus())
		assert.Equal(t, 1, ht.Size())
		assert.True(t, ht.Contains(42))

		ht.Add(99)
		assert.Equal(t, hashtable.StatusErr, ht.GetAddStatus())
		assert.Equal(t, 1, ht.Size())
	})

	t.Run("returns error on non-positive capacity", func(t *testing.T) {
		htZero, errZero := hashtable.NewHashTable[int](0)
		require.ErrorIs(t, errZero, hashtable.ErrNonPositiveCapacity)
		assert.Nil(t, htZero)

		htNeg, errNeg := hashtable.NewHashTable[int](-5)
		require.ErrorIs(t, errNeg, hashtable.ErrNonPositiveCapacity)
		assert.Nil(t, htNeg)
	})
}

func TestHashTable_AddContainsAndCollisions(t *testing.T) {
	ht, err := hashtable.NewHashTable[int](6)
	require.NoError(t, err)

	for i := range 6 {
		ht.Add(i * 100)
		require.Equal(t, hashtable.StatusOk, ht.GetAddStatus())
	}
	assert.Equal(t, 6, ht.Size())

	for i := range 6 {
		assert.True(t, ht.Contains(i*100))
	}
	assert.False(t, ht.Contains(999))

	ht.Add(999)
	assert.Equal(t, hashtable.StatusErr, ht.GetAddStatus())
	assert.Equal(t, 6, ht.Size())

	ht.Add(0)
	assert.Equal(t, hashtable.StatusOk, ht.GetAddStatus())
	assert.Equal(t, 6, ht.Size())
}

func TestHashTable_RemoveAndTombstoneReuse(t *testing.T) {
	ht, err := hashtable.NewHashTable[string](5)
	require.NoError(t, err)

	ht.Remove("missing")
	assert.Equal(t, hashtable.StatusErr, ht.GetRemoveStatus())

	items := []string{"alpha", "beta", "gamma", "delta", "epsilon"}
	for _, item := range items {
		ht.Add(item)
		require.Equal(t, hashtable.StatusOk, ht.GetAddStatus())
	}
	assert.Equal(t, 5, ht.Size())

	ht.Remove("beta")
	assert.Equal(t, hashtable.StatusOk, ht.GetRemoveStatus())
	assert.Equal(t, 4, ht.Size())
	assert.False(t, ht.Contains("beta"))

	assert.True(t, ht.Contains("alpha"))
	assert.True(t, ht.Contains("gamma"))
	assert.True(t, ht.Contains("delta"))
	assert.True(t, ht.Contains("epsilon"))

	ht.Remove("beta")
	assert.Equal(t, hashtable.StatusErr, ht.GetRemoveStatus())

	ht.Add("zeta")
	assert.Equal(t, hashtable.StatusOk, ht.GetAddStatus())
	assert.Equal(t, 5, ht.Size())
	assert.True(t, ht.Contains("zeta"))

	ht.Remove("zeta")
	assert.Equal(t, hashtable.StatusOk, ht.GetRemoveStatus())
	assert.False(t, ht.Contains("zeta"))
	assert.Equal(t, 4, ht.Size())

	ht.Add("omega")
	assert.Equal(t, hashtable.StatusOk, ht.GetAddStatus())
	assert.True(t, ht.Contains("omega"))
	assert.Equal(t, 5, ht.Size())
}

func TestHashTable_NonComparableSliceType(t *testing.T) {
	ht, err := hashtable.NewHashTable[[]int](4)
	require.NoError(t, err)

	ht.Add([]int{1, 2})
	ht.Add([]int{3, 4})
	assert.Equal(t, 2, ht.Size())
	assert.True(t, ht.Contains([]int{1, 2}))
	assert.False(t, ht.Contains([]int{5, 6}))

	ht.Remove([]int{1, 2})
	assert.Equal(t, hashtable.StatusOk, ht.GetRemoveStatus())
	assert.False(t, ht.Contains([]int{1, 2}))
	assert.Equal(t, 1, ht.Size())
}

func TestHashTable_Clear(t *testing.T) {
	ht, err := hashtable.NewHashTable[int](4)
	require.NoError(t, err)

	ht.Add(1)
	ht.Add(2)
	ht.Remove(1)

	require.Equal(t, hashtable.StatusOk, ht.GetAddStatus())
	require.Equal(t, hashtable.StatusOk, ht.GetRemoveStatus())

	ht.Clear()

	assert.Equal(t, 0, ht.Size())
	assert.False(t, ht.Contains(2))
	assert.Equal(t, hashtable.StatusNil, ht.GetAddStatus())
	assert.Equal(t, hashtable.StatusNil, ht.GetRemoveStatus())

	ht.Add(10)
	assert.Equal(t, hashtable.StatusOk, ht.GetAddStatus())
	assert.True(t, ht.Contains(10))
}
