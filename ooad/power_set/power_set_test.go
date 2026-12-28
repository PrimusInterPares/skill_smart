package powerset_test

import (
	"testing"

	powerset "ooad/power_set"

	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

func TestNewPowerSet(t *testing.T) {
	ps, err := powerset.NewPowerSet[int](5)
	require.NoError(t, err)
	assert.Equal(t, 0, ps.Size())

	psInvalid, errInvalid := powerset.NewPowerSet[int](0)
	require.ErrorIs(t, errInvalid, powerset.ErrNonPositiveCapacity)
	assert.Zero(t, psInvalid)
}

func TestPowerSet_AddIdempotencyAndRemove(t *testing.T) {
	ps, err := powerset.NewPowerSet[string](3)
	require.NoError(t, err)

	ps.Add("a")
	assert.Equal(t, powerset.StatusOk, ps.GetAddStatus())
	assert.Equal(t, 1, ps.Size())

	ps.Add("a")
	assert.Equal(t, powerset.StatusOk, ps.GetAddStatus())
	assert.Equal(t, 1, ps.Size())

	ps.Add("b")
	ps.Add("c")
	assert.Equal(t, 3, ps.Size())

	ps.Add("d")
	assert.Equal(t, powerset.StatusErr, ps.GetAddStatus())
	assert.Equal(t, 3, ps.Size())

	ps.Remove("b")
	assert.Equal(t, powerset.StatusOk, ps.GetRemoveStatus())
	assert.Equal(t, 2, ps.Size())
	assert.False(t, ps.Contains("b"))

	ps.Remove("missing")
	assert.Equal(t, powerset.StatusErr, ps.GetRemoveStatus())

	ps.Clear()
	assert.Equal(t, 0, ps.Size())
	assert.Equal(t, powerset.StatusNil, ps.GetAddStatus())
	assert.Equal(t, powerset.StatusNil, ps.GetRemoveStatus())
}

func TestPowerSet_Intersection(t *testing.T) {
	ps1, _ := powerset.NewPowerSet[int](4)
	ps2, _ := powerset.NewPowerSet[int](4)

	ps1.Add(1)
	ps1.Add(2)
	ps1.Add(3)

	ps2.Add(2)
	ps2.Add(3)
	ps2.Add(4)

	inter := ps1.Intersection(ps2)
	assert.Equal(t, 2, inter.Size())
	assert.True(t, inter.Contains(2))
	assert.True(t, inter.Contains(3))
	assert.False(t, inter.Contains(1))
	assert.False(t, inter.Contains(4))

	empty, _ := powerset.NewPowerSet[int](2)
	assert.Equal(t, 0, ps1.Intersection(empty).Size())
}

func TestPowerSet_Union(t *testing.T) {
	ps1, _ := powerset.NewPowerSet[int](2)
	ps2, _ := powerset.NewPowerSet[int](3)

	ps1.Add(1)
	ps1.Add(2)

	ps2.Add(2)
	ps2.Add(3)
	ps2.Add(4)

	union := ps1.Union(ps2)
	assert.Equal(t, 4, union.Size())
	for _, v := range []int{1, 2, 3, 4} {
		assert.True(t, union.Contains(v))
	}

	empty1, _ := powerset.NewPowerSet[int](1)
	empty2, _ := powerset.NewPowerSet[int](1)
	assert.Equal(t, 0, empty1.Union(empty2).Size())
}

func TestPowerSet_Difference(t *testing.T) {
	ps1, _ := powerset.NewPowerSet[int](4)
	ps2, _ := powerset.NewPowerSet[int](4)

	ps1.Add(1)
	ps1.Add(2)
	ps1.Add(3)

	ps2.Add(2)
	ps2.Add(4)

	diff := ps1.Difference(ps2)
	assert.Equal(t, 2, diff.Size())
	assert.True(t, diff.Contains(1))
	assert.True(t, diff.Contains(3))
	assert.False(t, diff.Contains(2))

	assert.Equal(t, 0, ps1.Difference(ps1).Size())
}

func TestPowerSet_IsSubsetAndEquals(t *testing.T) {
	ps1, _ := powerset.NewPowerSet[int](4)
	ps2, _ := powerset.NewPowerSet[int](4)
	ps3, _ := powerset.NewPowerSet[int](4)
	empty, _ := powerset.NewPowerSet[int](2)

	ps1.Add(1)
	ps1.Add(2)
	ps1.Add(3)

	ps2.Add(1)
	ps2.Add(3)

	ps3.Add(1)
	ps3.Add(4)

	assert.True(t, ps1.IsSubset(ps2))
	assert.True(t, ps1.IsSubset(empty))
	assert.True(t, empty.IsSubset(empty))
	assert.False(t, ps2.IsSubset(ps1))
	assert.False(t, ps1.IsSubset(ps3))

	ps1Copy, _ := powerset.NewPowerSet[int](5)
	ps1Copy.Add(3)
	ps1Copy.Add(1)
	ps1Copy.Add(2)

	assert.True(t, ps1.Equals(ps1Copy))
	assert.False(t, ps1.Equals(ps2))
	assert.False(t, empty.Equals(ps1))
}

func TestPowerSet_SingleCapacityAndTombstones(t *testing.T) {
	ps, err := powerset.NewPowerSet[int](1)
	require.NoError(t, err)

	ps.Add(10)
	assert.Equal(t, powerset.StatusOk, ps.GetAddStatus())

	ps.Remove(10)
	assert.Equal(t, powerset.StatusOk, ps.GetRemoveStatus())

	ps.Add(20)
	assert.Equal(t, powerset.StatusOk, ps.GetAddStatus())
	assert.True(t, ps.Contains(20))
}
