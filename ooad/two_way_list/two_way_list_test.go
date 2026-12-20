package twowaylist_test

import (
	"testing"

	twowaylist "ooad/two_way_list"

	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

func TestNewLists_InitialState(t *testing.T) {
	pl := twowaylist.NewParentList[int]()
	require.NotNil(t, pl)
	assert.Equal(t, 0, pl.Size())
	assert.False(t, pl.IsValue())

	ll := twowaylist.NewLinkedList[int]()
	require.NotNil(t, ll)
	assert.Equal(t, 0, ll.Size())
	assert.False(t, ll.IsValue())

	twl := twowaylist.NewTwoWayList[int]()
	require.NotNil(t, twl)
	assert.Equal(t, 0, twl.Size())
	assert.False(t, twl.IsValue())
	assert.Equal(t, twowaylist.StatusNil, twl.GetLeftStatus())
}

func TestLinkedList_EmptyPreconditions(t *testing.T) {
	ll := twowaylist.NewLinkedList[int]()

	ll.Head()
	assert.Equal(t, twowaylist.StatusErr, ll.GetHeadStatus())

	ll.Tail()
	assert.Equal(t, twowaylist.StatusErr, ll.GetTailStatus())

	ll.Right()
	assert.Equal(t, twowaylist.StatusErr, ll.GetRightStatus())

	val := ll.Get()
	assert.Equal(t, 0, val)
	assert.Equal(t, twowaylist.StatusErr, ll.GetGetStatus())

	ll.PutRight(10)
	assert.Equal(t, twowaylist.StatusErr, ll.GetPutRightStatus())

	ll.PutLeft(10)
	assert.Equal(t, twowaylist.StatusErr, ll.GetPutLeftStatus())

	ll.Remove()
	assert.Equal(t, twowaylist.StatusErr, ll.GetRemoveStatus())

	ll.Replace(10)
	assert.Equal(t, twowaylist.StatusErr, ll.GetReplaceStatus())

	ll.Find(10)
	assert.Equal(t, twowaylist.StatusErr, ll.GetFindStatus())

	ll.RemoveAll(10)
	assert.Equal(t, 0, ll.Size())
}

func TestLinkedList_AddToEmptyAndAddTail(t *testing.T) {
	t.Run("AddToEmpty works only on empty list", func(t *testing.T) {
		ll := twowaylist.NewLinkedList[string]()

		ll.AddToEmpty("first")
		assert.Equal(t, twowaylist.StatusOk, ll.GetAddToEmptyStatus())
		assert.Equal(t, 1, ll.Size())
		assert.True(t, ll.IsValue())
		assert.True(t, ll.IsHead())
		assert.True(t, ll.IsTail())
		assert.Equal(t, "first", ll.Get())
		assert.Equal(t, twowaylist.StatusOk, ll.GetGetStatus())

		ll.AddToEmpty("second")
		assert.Equal(t, twowaylist.StatusErr, ll.GetAddToEmptyStatus())
		assert.Equal(t, 1, ll.Size())
		assert.Equal(t, "first", ll.Get())
	})

	t.Run("AddTail works on both empty and non-empty list without moving cursor", func(t *testing.T) {
		ll := twowaylist.NewLinkedList[int]()

		ll.AddTail(10)
		assert.Equal(t, 1, ll.Size())
		assert.True(t, ll.IsHead())
		assert.True(t, ll.IsTail())
		assert.Equal(t, 10, ll.Get())

		ll.AddTail(20)
		ll.AddTail(30)
		assert.Equal(t, 3, ll.Size())
		assert.True(t, ll.IsHead())
		assert.False(t, ll.IsTail())
		assert.Equal(t, 10, ll.Get())
	})
}

func TestLinkedList_Navigation(t *testing.T) {
	ll := twowaylist.NewLinkedList[int]()
	ll.AddTail(1)
	ll.AddTail(2)
	ll.AddTail(3)

	assert.True(t, ll.IsHead())
	assert.False(t, ll.IsTail())
	assert.Equal(t, 1, ll.Get())

	ll.Right()
	assert.Equal(t, twowaylist.StatusOk, ll.GetRightStatus())
	assert.False(t, ll.IsHead())
	assert.False(t, ll.IsTail())
	assert.Equal(t, 2, ll.Get())

	ll.Right()
	assert.Equal(t, twowaylist.StatusOk, ll.GetRightStatus())
	assert.False(t, ll.IsHead())
	assert.True(t, ll.IsTail())
	assert.Equal(t, 3, ll.Get())

	ll.Right()
	assert.Equal(t, twowaylist.StatusErr, ll.GetRightStatus())
	assert.Equal(t, 3, ll.Get())

	ll.Head()
	assert.Equal(t, twowaylist.StatusOk, ll.GetHeadStatus())
	assert.True(t, ll.IsHead())
	assert.Equal(t, 1, ll.Get())

	ll.Tail()
	assert.Equal(t, twowaylist.StatusOk, ll.GetTailStatus())
	assert.True(t, ll.IsTail())
	assert.Equal(t, 3, ll.Get())
}

func TestLinkedList_PutRightAndPutLeft(t *testing.T) {
	ll := twowaylist.NewLinkedList[int]()
	ll.AddToEmpty(20)

	ll.PutLeft(10)
	assert.Equal(t, twowaylist.StatusOk, ll.GetPutLeftStatus())
	assert.Equal(t, 2, ll.Size())
	assert.Equal(t, 20, ll.Get())
	assert.False(t, ll.IsHead())
	assert.True(t, ll.IsTail())

	ll.PutRight(40)
	assert.Equal(t, twowaylist.StatusOk, ll.GetPutRightStatus())
	assert.Equal(t, 3, ll.Size())
	assert.Equal(t, 20, ll.Get())
	assert.False(t, ll.IsTail())

	ll.PutRight(30)
	assert.Equal(t, twowaylist.StatusOk, ll.GetPutRightStatus())
	assert.Equal(t, 4, ll.Size())

	ll.PutLeft(15)
	assert.Equal(t, twowaylist.StatusOk, ll.GetPutLeftStatus())
	assert.Equal(t, 5, ll.Size())

	var forward []int
	ll.Head()
	for {
		forward = append(forward, ll.Get())
		ll.Right()
		if ll.GetRightStatus() == twowaylist.StatusErr {
			break
		}
	}
	assert.Equal(t, []int{10, 15, 20, 30, 40}, forward)
}

func TestLinkedList_Remove(t *testing.T) {
	ll := twowaylist.NewLinkedList[int]()
	ll.AddTail(10)
	ll.AddTail(20)
	ll.AddTail(30)
	ll.AddTail(40)

	ll.Head()
	ll.Right()
	ll.Remove()
	assert.Equal(t, twowaylist.StatusOk, ll.GetRemoveStatus())
	assert.Equal(t, 3, ll.Size())
	assert.Equal(t, 30, ll.Get())

	ll.Tail()
	ll.Remove()
	assert.Equal(t, twowaylist.StatusOk, ll.GetRemoveStatus())
	assert.Equal(t, 2, ll.Size())
	assert.Equal(t, 30, ll.Get())
	assert.True(t, ll.IsTail())

	ll.Head()
	ll.Remove()
	assert.Equal(t, twowaylist.StatusOk, ll.GetRemoveStatus())
	assert.Equal(t, 1, ll.Size())
	assert.Equal(t, 30, ll.Get())
	assert.True(t, ll.IsHead())
	assert.True(t, ll.IsTail())

	ll.Remove()
	assert.Equal(t, twowaylist.StatusOk, ll.GetRemoveStatus())
	assert.Equal(t, 0, ll.Size())
	assert.False(t, ll.IsValue())
	assert.False(t, ll.IsHead())
	assert.False(t, ll.IsTail())
}

func TestLinkedList_ReplaceAndFind(t *testing.T) {
	ll := twowaylist.NewLinkedList[int]()
	ll.AddTail(1)
	ll.AddTail(2)
	ll.AddTail(3)
	ll.AddTail(2)
	ll.AddTail(4)

	ll.Replace(99)
	assert.Equal(t, twowaylist.StatusOk, ll.GetReplaceStatus())
	assert.Equal(t, 99, ll.Get())

	ll.Find(2)
	assert.Equal(t, twowaylist.StatusOk, ll.GetFindStatus())
	assert.Equal(t, 2, ll.Get())

	ll.Find(2)
	assert.Equal(t, twowaylist.StatusOk, ll.GetFindStatus())
	assert.Equal(t, 2, ll.Get())

	ll.Find(2)
	assert.Equal(t, twowaylist.StatusErr, ll.GetFindStatus())
	assert.Equal(t, 2, ll.Get())

	ll.Tail()
	ll.Find(4)
	assert.Equal(t, twowaylist.StatusErr, ll.GetFindStatus())
}

func TestLinkedList_RemoveAll(t *testing.T) {
	t.Run("removes all matching nodes including head, tail, consecutive and cursor", func(t *testing.T) {
		ll := twowaylist.NewLinkedList[int]()
		ll.AddTail(5)
		ll.AddTail(5)
		ll.AddTail(10)
		ll.AddTail(5)
		ll.AddTail(20)
		ll.AddTail(5)

		ll.Head()
		ll.Right()
		ll.Right()
		ll.Right()
		require.Equal(t, 5, ll.Get())

		ll.RemoveAll(5)

		assert.Equal(t, 2, ll.Size())
		assert.Equal(t, 20, ll.Get())
		assert.True(t, ll.IsTail())

		ll.Head()
		assert.Equal(t, 10, ll.Get())
		assert.True(t, ll.IsHead())

		assert.Equal(t, twowaylist.StatusNil, ll.GetRemoveStatus())
	})

	t.Run("removes all elements when entire list matches", func(t *testing.T) {
		ll := twowaylist.NewLinkedList[int]()
		ll.AddTail(7)
		ll.AddTail(7)
		ll.AddTail(7)

		ll.RemoveAll(7)

		assert.Equal(t, 0, ll.Size())
		assert.False(t, ll.IsValue())
		assert.False(t, ll.IsHead())
		assert.False(t, ll.IsTail())
	})
}

func TestTwoWayList_LeftAndClear(t *testing.T) {
	twl := twowaylist.NewTwoWayList[int]()

	twl.Left()
	assert.Equal(t, twowaylist.StatusErr, twl.GetLeftStatus())

	twl.AddTail(10)
	twl.AddTail(20)
	twl.AddTail(30)

	twl.Left()
	assert.Equal(t, twowaylist.StatusErr, twl.GetLeftStatus())
	assert.Equal(t, 10, twl.Get())

	twl.Tail()
	assert.Equal(t, 30, twl.Get())

	twl.Left()
	assert.Equal(t, twowaylist.StatusOk, twl.GetLeftStatus())
	assert.Equal(t, 20, twl.Get())

	twl.Left()
	assert.Equal(t, twowaylist.StatusOk, twl.GetLeftStatus())
	assert.Equal(t, 10, twl.Get())
	assert.True(t, twl.IsHead())

	twl.Left()
	assert.Equal(t, twowaylist.StatusErr, twl.GetLeftStatus())
	assert.Equal(t, 10, twl.Get())

	twl.Clear()
	assert.Equal(t, 0, twl.Size())
	assert.False(t, twl.IsValue())
	assert.Equal(t, twowaylist.StatusNil, twl.GetLeftStatus())
	assert.Equal(t, twowaylist.StatusNil, twl.GetTailStatus())
}
