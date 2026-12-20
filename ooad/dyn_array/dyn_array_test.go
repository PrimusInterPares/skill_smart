package dynarray_test

import (
	"testing"

	dynarray "ooad/dyn_array"

	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

func TestNewDynArray_InitialState(t *testing.T) {
	da := dynarray.NewDynArray[int]()
	require.NotNil(t, da)

	assert.Equal(t, 0, da.Size())
	assert.Equal(t, dynarray.StatusNil, da.GetGetItemStatus())
	assert.Equal(t, dynarray.StatusNil, da.GetInsertStatus())
	assert.Equal(t, dynarray.StatusNil, da.GetRemoveStatus())
	assert.Equal(t, dynarray.StatusNil, da.GetReplaceStatus())
}

func TestDynArray_ZeroValueStruct(t *testing.T) {
	var da dynarray.DynArray[int]

	da.Insert(0, 77)
	assert.Equal(t, dynarray.StatusOk, da.GetInsertStatus())
	assert.Equal(t, 1, da.Size())
	assert.Equal(t, 77, da.GetItem(0))
}

func TestDynArray_EmptyPreconditions(t *testing.T) {
	da := dynarray.NewDynArray[int]()

	assert.Equal(t, 0, da.GetItem(0))
	assert.Equal(t, dynarray.StatusErr, da.GetGetItemStatus())

	assert.Equal(t, 0, da.GetItem(-1))
	assert.Equal(t, dynarray.StatusErr, da.GetGetItemStatus())

	da.Remove(0)
	assert.Equal(t, dynarray.StatusErr, da.GetRemoveStatus())

	da.Remove(-1)
	assert.Equal(t, dynarray.StatusErr, da.GetRemoveStatus())

	da.Replace(0, 10)
	assert.Equal(t, dynarray.StatusErr, da.GetReplaceStatus())

	da.Insert(-1, 10)
	assert.Equal(t, dynarray.StatusErr, da.GetInsertStatus())

	da.Insert(1, 10)
	assert.Equal(t, dynarray.StatusErr, da.GetInsertStatus())
}

func TestDynArray_InsertAndOrder(t *testing.T) {
	da := dynarray.NewDynArray[int]()

	da.Insert(0, 20)
	require.Equal(t, dynarray.StatusOk, da.GetInsertStatus())

	da.Insert(0, 10)
	require.Equal(t, dynarray.StatusOk, da.GetInsertStatus())

	da.Insert(2, 40)
	require.Equal(t, dynarray.StatusOk, da.GetInsertStatus())

	da.Insert(2, 30)
	require.Equal(t, dynarray.StatusOk, da.GetInsertStatus())

	assert.Equal(t, 4, da.Size())
	expected := []int{10, 20, 30, 40}
	for i, exp := range expected {
		assert.Equal(t, exp, da.GetItem(i))
		assert.Equal(t, dynarray.StatusOk, da.GetGetItemStatus())
	}

	assert.Equal(t, 0, da.GetItem(4))
	assert.Equal(t, dynarray.StatusErr, da.GetGetItemStatus())
}

func TestDynArray_BufferExpansionAndShrink(t *testing.T) {
	da := dynarray.NewDynArray[int]()

	for i := range 33 {
		da.Insert(i, i*10)
		require.Equal(t, dynarray.StatusOk, da.GetInsertStatus())
	}
	assert.Equal(t, 33, da.Size())

	for i := range 33 {
		assert.Equal(t, i*10, da.GetItem(i))
		assert.Equal(t, dynarray.StatusOk, da.GetGetItemStatus())
	}

	for da.Size() > 1 {
		da.Remove(0)
		require.Equal(t, dynarray.StatusOk, da.GetRemoveStatus())
	}
	assert.Equal(t, 1, da.Size())
	assert.Equal(t, 320, da.GetItem(0))

	da.Remove(0)
	assert.Equal(t, dynarray.StatusOk, da.GetRemoveStatus())
	assert.Equal(t, 0, da.Size())
}

func TestDynArray_RemoveBoundaryAndMiddle(t *testing.T) {
	da := dynarray.NewDynArray[string]()
	da.Insert(0, "a")
	da.Insert(1, "b")
	da.Insert(2, "c")
	da.Insert(3, "d")

	da.Remove(4)
	assert.Equal(t, dynarray.StatusErr, da.GetRemoveStatus())

	da.Remove(-1)
	assert.Equal(t, dynarray.StatusErr, da.GetRemoveStatus())

	da.Remove(1)
	assert.Equal(t, dynarray.StatusOk, da.GetRemoveStatus())
	assert.Equal(t, 3, da.Size())
	assert.Equal(t, "a", da.GetItem(0))
	assert.Equal(t, "c", da.GetItem(1))
	assert.Equal(t, "d", da.GetItem(2))

	da.Remove(2)
	assert.Equal(t, dynarray.StatusOk, da.GetRemoveStatus())
	assert.Equal(t, 2, da.Size())
	assert.Equal(t, "c", da.GetItem(1))
}

func TestDynArray_Replace(t *testing.T) {
	da := dynarray.NewDynArray[int]()
	da.Insert(0, 100)
	da.Insert(1, 200)

	da.Replace(1, 999)
	assert.Equal(t, dynarray.StatusOk, da.GetReplaceStatus())
	assert.Equal(t, 999, da.GetItem(1))

	da.Replace(2, 500)
	assert.Equal(t, dynarray.StatusErr, da.GetReplaceStatus())

	da.Replace(-1, 500)
	assert.Equal(t, dynarray.StatusErr, da.GetReplaceStatus())
}

func TestDynArray_Clear(t *testing.T) {
	da := dynarray.NewDynArray[int]()
	for i := range 20 {
		da.Insert(i, i)
	}
	_ = da.GetItem(99)
	da.Remove(99)
	da.Replace(99, 1)

	da.Clear()

	assert.Equal(t, 0, da.Size())
	assert.Equal(t, dynarray.StatusNil, da.GetGetItemStatus())
	assert.Equal(t, dynarray.StatusNil, da.GetInsertStatus())
	assert.Equal(t, dynarray.StatusNil, da.GetRemoveStatus())
	assert.Equal(t, dynarray.StatusNil, da.GetReplaceStatus())

	da.Insert(0, 42)
	assert.Equal(t, dynarray.StatusOk, da.GetInsertStatus())
	assert.Equal(t, 1, da.Size())
	assert.Equal(t, 42, da.GetItem(0))
}
