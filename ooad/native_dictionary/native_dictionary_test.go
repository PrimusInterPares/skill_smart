package nativedictionary_test

import (
	"fmt"
	"testing"

	nativedictionary "ooad/native_dictionary"

	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

func TestNewNativeDictionary_InitialState(t *testing.T) {
	nd := nativedictionary.NewNativeDictionary[int]()
	require.NotNil(t, nd)

	assert.Equal(t, 0, nd.Size())
	assert.False(t, nd.IsKey("any"))
	assert.Equal(t, nativedictionary.StatusNil, nd.GetGetStatus())
	assert.Equal(t, nativedictionary.StatusNil, nd.GetPutStatus())
	assert.Equal(t, nativedictionary.StatusNil, nd.GetRemoveStatus())
}

func TestNativeDictionary_EmptyPreconditions(t *testing.T) {
	nd := nativedictionary.NewNativeDictionary[string]()

	assert.Equal(t, "", nd.Get("missing"))
	assert.Equal(t, nativedictionary.StatusErr, nd.GetGetStatus())

	nd.Remove("missing")
	assert.Equal(t, nativedictionary.StatusErr, nd.GetRemoveStatus())
}

func TestNativeDictionary_PutGetUpdateAndEmptyKey(t *testing.T) {
	nd := nativedictionary.NewNativeDictionary[int]()

	nd.Put("", 100)
	assert.Equal(t, nativedictionary.StatusOk, nd.GetPutStatus())
	assert.Equal(t, 1, nd.Size())
	assert.True(t, nd.IsKey(""))
	assert.Equal(t, 100, nd.Get(""))
	assert.Equal(t, nativedictionary.StatusOk, nd.GetGetStatus())

	nd.Put("alpha", 10)
	assert.Equal(t, nativedictionary.StatusOk, nd.GetPutStatus())
	assert.Equal(t, 2, nd.Size())

	nd.Put("alpha", 20)
	assert.Equal(t, nativedictionary.StatusOk, nd.GetPutStatus())
	assert.Equal(t, 2, nd.Size())
	assert.Equal(t, 20, nd.Get("alpha"))
}

func TestNativeDictionary_RemoveAndTombstoneReuse(t *testing.T) {
	nd := nativedictionary.NewNativeDictionary[int]()

	for i := range 10 {
		nd.Put(fmt.Sprintf("key_%d", i), i)
	}
	assert.Equal(t, 10, nd.Size())

	nd.Remove("key_3")
	assert.Equal(t, nativedictionary.StatusOk, nd.GetRemoveStatus())
	assert.Equal(t, 9, nd.Size())
	assert.False(t, nd.IsKey("key_3"))

	assert.Equal(t, 0, nd.Get("key_3"))
	assert.Equal(t, nativedictionary.StatusErr, nd.GetGetStatus())

	nd.Remove("key_3")
	assert.Equal(t, nativedictionary.StatusErr, nd.GetRemoveStatus())

	nd.Put("key_new", 999)
	assert.Equal(t, nativedictionary.StatusOk, nd.GetPutStatus())
	assert.Equal(t, 10, nd.Size())
	assert.Equal(t, 999, nd.Get("key_new"))
}

func TestNativeDictionary_DynamicRehash(t *testing.T) {
	nd := nativedictionary.NewNativeDictionary[int]()

	for i := range 50 {
		nd.Put(fmt.Sprintf("item_%d", i), i*10)
		require.Equal(t, nativedictionary.StatusOk, nd.GetPutStatus())
	}
	assert.Equal(t, 50, nd.Size())

	for i := range 50 {
		key := fmt.Sprintf("item_%d", i)
		assert.True(t, nd.IsKey(key))
		assert.Equal(t, i*10, nd.Get(key))
		assert.Equal(t, nativedictionary.StatusOk, nd.GetGetStatus())
	}
}

func TestNativeDictionary_ClearAndZeroValue(t *testing.T) {
	nd := nativedictionary.NewNativeDictionary[int]()
	nd.Put("a", 1)
	_ = nd.Get("a")
	nd.Remove("a")

	nd.Clear()

	assert.Equal(t, 0, nd.Size())
	assert.False(t, nd.IsKey("a"))
	assert.Equal(t, nativedictionary.StatusNil, nd.GetGetStatus())
	assert.Equal(t, nativedictionary.StatusNil, nd.GetPutStatus())
	assert.Equal(t, nativedictionary.StatusNil, nd.GetRemoveStatus())

	var zeroND nativedictionary.NativeDictionary[string]
	assert.Equal(t, 0, zeroND.Size())
	zeroND.Put("k", "v")
	assert.Equal(t, "v", zeroND.Get("k"))
	assert.Equal(t, nativedictionary.StatusOk, zeroND.GetGetStatus())
}

func TestNativeDictionary_RehashCompactsTombstonesWithoutGrowing(t *testing.T) {
	nd := nativedictionary.NewNativeDictionary[int]()

	for i := range 20 {
		key := fmt.Sprintf("temp_%d", i)
		nd.Put(key, i)
		nd.Remove(key)
		require.Equal(t, nativedictionary.StatusOk, nd.GetRemoveStatus())
	}

	nd.Put("alive", 42)
	assert.Equal(t, 1, nd.Size())
	assert.Equal(t, 42, nd.Get("alive"))
	assert.Equal(t, nativedictionary.StatusOk, nd.GetGetStatus())
}
