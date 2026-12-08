package airdropchecklist

import (
	"testing"

	"gno.land/p/nt/testutils/v0"
	"gno.land/p/nt/uassert/v0"
)

// Test users. Each test uses its own user (and resets state) so tests
// stay independent no matter what order the runner uses.
var (
	alice   = testutils.TestAddress("alice")
	bob     = testutils.TestAddress("bob")
	charlie = testutils.TestAddress("charlie")
	dave    = testutils.TestAddress("dave")
	eve     = testutils.TestAddress("eve")
)

func reset() {
	tasks = nil
	nextID = nil
}

func TestAddAndGet(cur realm, t *testing.T) {
	reset()
	testing.SetRealm(testing.NewUserRealm(alice))

	id := AddTask(cross(cur), "Claim the faucet")
	uassert.Equal(t, 1, id)
	uassert.Equal(t, "1|Claim the faucet|0\n", GetTasks(alice))
	uassert.Equal(t, 1, TaskCount(alice))
}

func TestToggleAndDelete(cur realm, t *testing.T) {
	reset()
	testing.SetRealm(testing.NewUserRealm(bob))

	AddTask(cross(cur), "Do the quest")
	done := ToggleTask(cross(cur), 1)
	uassert.Equal(t, true, done)
	uassert.Equal(t, "1|Do the quest|1\n", GetTasks(bob))

	done = ToggleTask(cross(cur), 1)
	uassert.Equal(t, false, done)

	removed := DeleteTask(cross(cur), 1)
	uassert.Equal(t, true, removed)
	uassert.Equal(t, "", GetTasks(bob))
	uassert.Equal(t, 0, TaskCount(bob))

	// Toggling or deleting a missing task changes nothing.
	uassert.Equal(t, false, ToggleTask(cross(cur), 99))
	uassert.Equal(t, false, DeleteTask(cross(cur), 99))
}

func TestUsersSeparate(cur realm, t *testing.T) {
	reset()
	testing.SetRealm(testing.NewUserRealm(charlie))
	AddTask(cross(cur), "Charlie task")

	testing.SetRealm(testing.NewUserRealm(dave))
	AddTask(cross(cur), "Dave task")

	uassert.Equal(t, "1|Charlie task|0\n", GetTasks(charlie))
	uassert.Equal(t, "1|Dave task|0\n", GetTasks(dave))
}

func TestEmptyTitleRejected(cur realm, t *testing.T) {
	reset()
	testing.SetRealm(testing.NewUserRealm(eve))

	id := AddTask(cross(cur), "   ")
	uassert.Equal(t, -1, id)
	uassert.Equal(t, "", GetTasks(eve))
	uassert.Equal(t, 0, TaskCount(eve))
}

func TestIDsNeverReused(cur realm, t *testing.T) {
	reset()
	testing.SetRealm(testing.NewUserRealm(alice))

	AddTask(cross(cur), "First")
	AddTask(cross(cur), "Second")
	DeleteTask(cross(cur), 1)
	id := AddTask(cross(cur), "Third")
	uassert.Equal(t, 3, id)
	uassert.Equal(t, "2|Second|0\n3|Third|0\n", GetTasks(alice))
}
