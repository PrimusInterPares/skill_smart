package linkedlist_test

import (
	"testing"

	linkedlist "ooad/linked_list"

	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

func TestNewLinkedList_InitialState(t *testing.T) {
	ll := linkedlist.NewLinkedList[int]()
	require.NotNil(t, ll)

	assert.Equal(t, 0, ll.Size())
	assert.False(t, ll.IsValue())
	assert.False(t, ll.IsHead())
	assert.False(t, ll.IsTail())

	assert.Equal(t, linkedlist.StatusNil, ll.GetHeadStatus())
	assert.Equal(t, linkedlist.StatusNil, ll.GetTailStatus())
	assert.Equal(t, linkedlist.StatusNil, ll.GetRightStatus())
	assert.Equal(t, linkedlist.StatusNil, ll.GetGetStatus())
	assert.Equal(t, linkedlist.StatusNil, ll.GetPutRightStatus())
	assert.Equal(t, linkedlist.StatusNil, ll.GetPutLeftStatus())
	assert.Equal(t, linkedlist.StatusNil, ll.GetRemoveStatus())
	assert.Equal(t, linkedlist.StatusNil, ll.GetAddToEmptyStatus())
	assert.Equal(t, linkedlist.StatusNil, ll.GetReplaceStatus())
	assert.Equal(t, linkedlist.StatusNil, ll.GetFindStatus())
}

func TestLinkedList_EmptyPreconditions(t *testing.T) {
	ll := linkedlist.NewLinkedList[int]()

	ll.Head()
	assert.Equal(t, linkedlist.StatusErr, ll.GetHeadStatus())

	ll.Tail()
	assert.Equal(t, linkedlist.StatusErr, ll.GetTailStatus())

	ll.Right()
	assert.Equal(t, linkedlist.StatusErr, ll.GetRightStatus())

	val := ll.Get()
	assert.Equal(t, 0, val)
	assert.Equal(t, linkedlist.StatusErr, ll.GetGetStatus())

	ll.PutRight(10)
	assert.Equal(t, linkedlist.StatusErr, ll.GetPutRightStatus())

	ll.PutLeft(10)
	assert.Equal(t, linkedlist.StatusErr, ll.GetPutLeftStatus())

	ll.Remove()
	assert.Equal(t, linkedlist.StatusErr, ll.GetRemoveStatus())

	ll.Replace(10)
	assert.Equal(t, linkedlist.StatusErr, ll.GetReplaceStatus())

	ll.Find(10)
	assert.Equal(t, linkedlist.StatusErr, ll.GetFindStatus())

	ll.RemoveAll(10)
	assert.Equal(t, 0, ll.Size())
}

func TestLinkedList_AddToEmptyAndAddTail(t *testing.T) {
	t.Run("AddToEmpty works only on empty list", func(t *testing.T) {
		ll := linkedlist.NewLinkedList[string]()

		ll.AddToEmpty("first")
		assert.Equal(t, linkedlist.StatusOk, ll.GetAddToEmptyStatus())
		assert.Equal(t, 1, ll.Size())
		assert.True(t, ll.IsValue())
		assert.True(t, ll.IsHead())
		assert.True(t, ll.IsTail())
		assert.Equal(t, "first", ll.Get())
		assert.Equal(t, linkedlist.StatusOk, ll.GetGetStatus())

		ll.AddToEmpty("second")
		assert.Equal(t, linkedlist.StatusErr, ll.GetAddToEmptyStatus())
		assert.Equal(t, 1, ll.Size())
		assert.Equal(t, "first", ll.Get())
	})

	t.Run("AddTail works on both empty and non-empty list without moving cursor", func(t *testing.T) {
		ll := linkedlist.NewLinkedList[int]()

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
	ll := linkedlist.NewLinkedList[int]()
	ll.AddTail(1)
	ll.AddTail(2)
	ll.AddTail(3)

	assert.True(t, ll.IsHead())
	assert.False(t, ll.IsTail())
	assert.Equal(t, 1, ll.Get())

	ll.Right()
	assert.Equal(t, linkedlist.StatusOk, ll.GetRightStatus())
	assert.False(t, ll.IsHead())
	assert.False(t, ll.IsTail())
	assert.Equal(t, 2, ll.Get())

	ll.Right()
	assert.Equal(t, linkedlist.StatusOk, ll.GetRightStatus())
	assert.False(t, ll.IsHead())
	assert.True(t, ll.IsTail())
	assert.Equal(t, 3, ll.Get())

	ll.Right()
	assert.Equal(t, linkedlist.StatusErr, ll.GetRightStatus())
	assert.Equal(t, 3, ll.Get())

	ll.Head()
	assert.Equal(t, linkedlist.StatusOk, ll.GetHeadStatus())
	assert.True(t, ll.IsHead())
	assert.Equal(t, 1, ll.Get())

	ll.Tail()
	assert.Equal(t, linkedlist.StatusOk, ll.GetTailStatus())
	assert.True(t, ll.IsTail())
	assert.Equal(t, 3, ll.Get())
}

func TestLinkedList_PutRightAndPutLeft(t *testing.T) {
	ll := linkedlist.NewLinkedList[int]()
	ll.AddToEmpty(20)

	ll.PutLeft(10)
	assert.Equal(t, linkedlist.StatusOk, ll.GetPutLeftStatus())
	assert.Equal(t, 2, ll.Size())
	assert.Equal(t, 20, ll.Get())
	assert.False(t, ll.IsHead())
	assert.True(t, ll.IsTail())

	ll.PutRight(40)
	assert.Equal(t, linkedlist.StatusOk, ll.GetPutRightStatus())
	assert.Equal(t, 3, ll.Size())
	assert.Equal(t, 20, ll.Get())
	assert.False(t, ll.IsTail())

	ll.PutRight(30)
	assert.Equal(t, linkedlist.StatusOk, ll.GetPutRightStatus())
	assert.Equal(t, 4, ll.Size())

	ll.PutLeft(15)
	assert.Equal(t, linkedlist.StatusOk, ll.GetPutLeftStatus())
	assert.Equal(t, 5, ll.Size())

	var forward []int
	ll.Head()
	for {
		forward = append(forward, ll.Get())
		ll.Right()
		if ll.GetRightStatus() == linkedlist.StatusErr {
			break
		}
	}
	assert.Equal(t, []int{10, 15, 20, 30, 40}, forward)
}

func TestLinkedList_Remove(t *testing.T) {
	ll := linkedlist.NewLinkedList[int]()
	ll.AddTail(10)
	ll.AddTail(20)
	ll.AddTail(30)
	ll.AddTail(40)

	ll.Head()
	ll.Right()
	ll.Remove()
	assert.Equal(t, linkedlist.StatusOk, ll.GetRemoveStatus())
	assert.Equal(t, 3, ll.Size())
	assert.Equal(t, 30, ll.Get())

	ll.Tail()
	ll.Remove()
	assert.Equal(t, linkedlist.StatusOk, ll.GetRemoveStatus())
	assert.Equal(t, 2, ll.Size())
	assert.Equal(t, 30, ll.Get())
	assert.True(t, ll.IsTail())

	ll.Head()
	ll.Remove()
	assert.Equal(t, linkedlist.StatusOk, ll.GetRemoveStatus())
	assert.Equal(t, 1, ll.Size())
	assert.Equal(t, 30, ll.Get())
	assert.True(t, ll.IsHead())
	assert.True(t, ll.IsTail())

	ll.Remove()
	assert.Equal(t, linkedlist.StatusOk, ll.GetRemoveStatus())
	assert.Equal(t, 0, ll.Size())
	assert.False(t, ll.IsValue())
	assert.False(t, ll.IsHead())
	assert.False(t, ll.IsTail())
}

func TestLinkedList_ReplaceAndFind(t *testing.T) {
	ll := linkedlist.NewLinkedList[int]()
	ll.AddTail(1)
	ll.AddTail(2)
	ll.AddTail(3)
	ll.AddTail(2)
	ll.AddTail(4)

	ll.Replace(99)
	assert.Equal(t, linkedlist.StatusOk, ll.GetReplaceStatus())
	assert.Equal(t, 99, ll.Get())

	ll.Find(2)
	assert.Equal(t, linkedlist.StatusOk, ll.GetFindStatus())
	assert.Equal(t, 2, ll.Get())

	ll.Find(2)
	assert.Equal(t, linkedlist.StatusOk, ll.GetFindStatus())
	assert.Equal(t, 2, ll.Get())

	ll.Find(2)
	assert.Equal(t, linkedlist.StatusErr, ll.GetFindStatus())
	assert.Equal(t, 2, ll.Get())

	ll.Tail()
	ll.Find(4)
	assert.Equal(t, linkedlist.StatusErr, ll.GetFindStatus())
}

func TestLinkedList_RemoveAll(t *testing.T) {
	t.Run("removes all matching nodes including head, tail, consecutive and cursor", func(t *testing.T) {
		ll := linkedlist.NewLinkedList[int]()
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

		assert.Equal(t, linkedlist.StatusNil, ll.GetRemoveStatus())
	})

	t.Run("removes all elements when entire list matches", func(t *testing.T) {
		ll := linkedlist.NewLinkedList[int]()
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

func TestLinkedList_Clear(t *testing.T) {
	ll := linkedlist.NewLinkedList[int]()
	ll.AddTail(1)
	ll.AddTail(2)
	ll.Right()
	_ = ll.Get()
	ll.Find(999)

	ll.Clear()

	assert.Equal(t, 0, ll.Size())
	assert.False(t, ll.IsValue())
	assert.False(t, ll.IsHead())
	assert.False(t, ll.IsTail())
	assert.Equal(t, linkedlist.StatusNil, ll.GetRightStatus())
	assert.Equal(t, linkedlist.StatusNil, ll.GetGetStatus())
	assert.Equal(t, linkedlist.StatusNil, ll.GetFindStatus())

	ll.AddToEmpty(100)
	assert.Equal(t, linkedlist.StatusOk, ll.GetAddToEmptyStatus())
	assert.Equal(t, 1, ll.Size())
	assert.Equal(t, 100, ll.Get())
}
