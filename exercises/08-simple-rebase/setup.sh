#!/bin/bash
set -e

echo "=============================================="
echo "  Exercise 08: Simple Rebase Conflict"
echo "=============================================="
echo ""

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORKSPACE="$SCRIPT_DIR/../../workspace/exercise-08"

# Clean up any existing workspace
if [ -d "$WORKSPACE" ]; then
    echo "Removing existing workspace..."
    rm -rf "$WORKSPACE"
fi

# Create workspace directory
mkdir -p "$WORKSPACE/task"
cd "$WORKSPACE"

# Initialize git repo
git init
git config user.email "learner@example.com"
git config user.name "Git Learner"

# Create go.mod
cat > go.mod << 'GOMOD'
module taskmanager

go 1.21
GOMOD

# Create initial task/task.go
cat > task/task.go << 'GOFILE'
package task

import "fmt"

// Task represents a to-do item.
type Task struct {
	ID       int
	Title    string
	Done     bool
	Priority int
}

// NewTask creates a new task.
func NewTask(id int, title string) Task {
	return Task{ID: id, Title: title, Priority: 2}
}

// String returns a formatted string.
func (t Task) String() string {
	status := "[ ]"
	if t.Done {
		status = "[x]"
	}
	return fmt.Sprintf("%s #%d: %s", status, t.ID, t.Title)
}

// MarkDone marks the task as completed.
func (t *Task) MarkDone() {
	t.Done = true
}
GOFILE

# Create initial task/store.go
cat > task/store.go << 'GOFILE'
package task

import "fmt"

// TaskStore holds a collection of tasks.
type TaskStore struct {
	tasks  []Task
	nextID int
}

// NewStore creates an empty task store.
func NewStore() *TaskStore {
	return &TaskStore{
		tasks:  []Task{},
		nextID: 1,
	}
}

// Add creates a new task and adds it to the store.
func (s *TaskStore) Add(title string) Task {
	t := NewTask(s.nextID, title)
	s.tasks = append(s.tasks, t)
	s.nextID++
	return t
}

// List returns all tasks.
func (s *TaskStore) List() []Task {
	return s.tasks
}

// Complete marks the task with the given ID as done.
func (s *TaskStore) Complete(id int) error {
	for i := range s.tasks {
		if s.tasks[i].ID == id {
			s.tasks[i].MarkDone()
			return nil
		}
	}
	return fmt.Errorf("task %d not found", id)
}
GOFILE

# Create main.go
cat > main.go << 'GOFILE'
package main

import (
	"fmt"
	"os"

	"taskmanager/task"
)

func main() {
	store := task.NewStore()

	store.Add("Write documentation")
	store.Add("Fix login bug")
	store.Add("Update dependencies")

	if len(os.Args) > 1 && os.Args[1] == "list" {
		for _, t := range store.List() {
			fmt.Println(t)
		}
	}
}
GOFILE

# Initial commit
git add .
git commit -m "initial commit: task store with basic operations"

# Create the feature branch from this point
git checkout -b feature/filter-tasks

# Go back to main and add search functionality
git checkout main

# Main branch: add search functionality
cat > task/store.go << 'GOFILE'
package task

import (
	"fmt"
	"strings"
)

// TaskStore holds a collection of tasks.
type TaskStore struct {
	tasks  []Task
	nextID int
}

// NewStore creates an empty task store.
func NewStore() *TaskStore {
	return &TaskStore{
		tasks:  []Task{},
		nextID: 1,
	}
}

// Add creates a new task and adds it to the store.
func (s *TaskStore) Add(title string) Task {
	t := NewTask(s.nextID, title)
	s.tasks = append(s.tasks, t)
	s.nextID++
	return t
}

// List returns all tasks.
func (s *TaskStore) List() []Task {
	return s.tasks
}

// Search returns tasks whose title contains the query string.
// The search is case-insensitive.
func (s *TaskStore) Search(query string) []Task {
	query = strings.ToLower(query)
	var results []Task
	for _, t := range s.tasks {
		if strings.Contains(strings.ToLower(t.Title), query) {
			results = append(results, t)
		}
	}
	return results
}

// Complete marks the task with the given ID as done.
func (s *TaskStore) Complete(id int) error {
	for i := range s.tasks {
		if s.tasks[i].ID == id {
			s.tasks[i].MarkDone()
			return nil
		}
	}
	return fmt.Errorf("task %d not found", id)
}

// Count returns the total number of tasks and the number of completed tasks.
func (s *TaskStore) Count() (total int, done int) {
	total = len(s.tasks)
	for _, t := range s.tasks {
		if t.Done {
			done++
		}
	}
	return total, done
}
GOFILE

git add .
git commit -m "add search functionality and task counting to store"

# Now switch to feature branch and add filter functionality (touches same files)
git checkout feature/filter-tasks

cat > task/store.go << 'GOFILE'
package task

import "fmt"

// TaskStore holds a collection of tasks.
type TaskStore struct {
	tasks  []Task
	nextID int
}

// NewStore creates an empty task store.
func NewStore() *TaskStore {
	return &TaskStore{
		tasks:  []Task{},
		nextID: 1,
	}
}

// Add creates a new task and adds it to the store.
func (s *TaskStore) Add(title string) Task {
	t := NewTask(s.nextID, title)
	s.tasks = append(s.tasks, t)
	s.nextID++
	return t
}

// List returns all tasks.
func (s *TaskStore) List() []Task {
	return s.tasks
}

// FilterByPriority returns tasks with the specified priority level.
func (s *TaskStore) FilterByPriority(priority int) []Task {
	var results []Task
	for _, t := range s.tasks {
		if t.Priority == priority {
			results = append(results, t)
		}
	}
	return results
}

// FilterPending returns only incomplete tasks.
func (s *TaskStore) FilterPending() []Task {
	var results []Task
	for _, t := range s.tasks {
		if !t.Done {
			results = append(results, t)
		}
	}
	return results
}

// FilterCompleted returns only completed tasks.
func (s *TaskStore) FilterCompleted() []Task {
	var results []Task
	for _, t := range s.tasks {
		if t.Done {
			results = append(results, t)
		}
	}
	return results
}

// Complete marks the task with the given ID as done.
func (s *TaskStore) Complete(id int) error {
	for i := range s.tasks {
		if s.tasks[i].ID == id {
			s.tasks[i].MarkDone()
			return nil
		}
	}
	return fmt.Errorf("task %d not found", id)
}

// Delete removes the task with the given ID from the store.
func (s *TaskStore) Delete(id int) error {
	for i := range s.tasks {
		if s.tasks[i].ID == id {
			s.tasks = append(s.tasks[:i], s.tasks[i+1:]...)
			return nil
		}
	}
	return fmt.Errorf("task %d not found", id)
}
GOFILE

git add .
git commit -m "add filter functions and delete operation to store"

# Now attempt to rebase feature/filter-tasks onto main
git rebase main || true

echo ""
echo "=============================================="
echo "  Setup Complete!"
echo "=============================================="
echo ""
echo "A REBASE conflict has been created in: task/store.go"
echo ""
echo "IMPORTANT: During rebase, 'ours' and 'theirs' are SWAPPED!"
echo "  - 'Ours' / Left panel  = main (the branch you're rebasing ONTO)"
echo "  - 'Theirs' / Right panel = YOUR commit being replayed"
echo ""
echo "This is counterintuitive! Read the exercise README carefully."
echo ""
echo "Next steps:"
echo "  1. Open this directory in GoLand:"
echo "     $WORKSPACE"
echo "  2. Follow the exercise README at:"
echo "     $SCRIPT_DIR/README.md"
echo ""
