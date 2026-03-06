#!/bin/bash
set -e

echo "=============================================="
echo "  Exercise 03: Struct Definition Conflict"
echo "=============================================="
echo ""

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORKSPACE="$SCRIPT_DIR/../../workspace/exercise-03"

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

# Create task/task.go with base struct
cat > task/task.go << 'GOFILE'
package task

import "fmt"

// Task represents a single to-do item in the task manager.
type Task struct {
	ID    int
	Title string
	Done  bool
}

// String returns a human-readable representation of the task.
func (t Task) String() string {
	status := "[ ]"
	if t.Done {
		status = "[x]"
	}
	return fmt.Sprintf("%s #%d: %s", status, t.ID, t.Title)
}

// NewTask creates a new task with default values.
func NewTask(id int, title string) Task {
	return Task{
		ID:    id,
		Title: title,
		Done:  false,
	}
}

// ToggleDone flips the completion status of a task.
func (t *Task) ToggleDone() {
	t.Done = !t.Done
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
	if len(os.Args) < 2 {
		fmt.Println("Usage: taskmanager <command>")
		os.Exit(1)
	}

	t := task.NewTask(1, "Example task")
	fmt.Println(t)
}
GOFILE

# Initial commit
git add .
git commit -m "initial commit: task struct with basic fields"

# Branch A: Add Priority, Tags, CreatedAt fields
git checkout -b feature/priority-and-tags

cat > task/task.go << 'GOFILE'
package task

import (
	"fmt"
	"strings"
	"time"
)

// Priority constants define urgency levels for tasks.
const (
	PriorityLow    = 1
	PriorityMedium = 2
	PriorityHigh   = 3
)

// Task represents a single to-do item in the task manager.
type Task struct {
	ID        int
	Title     string
	Done      bool
	Priority  int
	Tags      []string
	CreatedAt time.Time
}

// String returns a human-readable representation of the task.
func (t Task) String() string {
	status := "[ ]"
	if t.Done {
		status = "[x]"
	}

	priorityStr := ""
	switch t.Priority {
	case PriorityHigh:
		priorityStr = " [HIGH]"
	case PriorityMedium:
		priorityStr = " [MED]"
	case PriorityLow:
		priorityStr = " [LOW]"
	}

	tagStr := ""
	if len(t.Tags) > 0 {
		tagStr = " {" + strings.Join(t.Tags, ", ") + "}"
	}

	return fmt.Sprintf("%s #%d: %s%s%s (created: %s)",
		status, t.ID, t.Title, priorityStr, tagStr,
		t.CreatedAt.Format("2006-01-02"))
}

// NewTask creates a new task with default values.
func NewTask(id int, title string) Task {
	return Task{
		ID:        id,
		Title:     title,
		Done:      false,
		Priority:  PriorityMedium,
		Tags:      []string{},
		CreatedAt: time.Now(),
	}
}

// ToggleDone flips the completion status of a task.
func (t *Task) ToggleDone() {
	t.Done = !t.Done
}

// AddTag adds a tag to the task if it doesn't already exist.
func (t *Task) AddTag(tag string) {
	for _, existing := range t.Tags {
		if existing == tag {
			return
		}
	}
	t.Tags = append(t.Tags, tag)
}

// HasTag checks if the task has a specific tag.
func (t Task) HasTag(tag string) bool {
	for _, existing := range t.Tags {
		if existing == tag {
			return true
		}
	}
	return false
}
GOFILE

git add .
git commit -m "add Priority, Tags, and CreatedAt fields to Task struct"

# Branch B: Add DueDate, Category, Notes fields
git checkout main
git checkout -b feature/due-date-and-category

cat > task/task.go << 'GOFILE'
package task

import (
	"fmt"
	"time"
)

// Task represents a single to-do item in the task manager.
type Task struct {
	ID       int
	Title    string
	Done     bool
	DueDate  time.Time
	Category string
	Notes    string
}

// String returns a human-readable representation of the task.
func (t Task) String() string {
	status := "[ ]"
	if t.Done {
		status = "[x]"
	}

	categoryStr := ""
	if t.Category != "" {
		categoryStr = fmt.Sprintf(" [%s]", t.Category)
	}

	dueStr := ""
	if !t.DueDate.IsZero() {
		dueStr = fmt.Sprintf(" (due: %s)", t.DueDate.Format("2006-01-02"))
	}

	return fmt.Sprintf("%s #%d: %s%s%s", status, t.ID, t.Title, categoryStr, dueStr)
}

// NewTask creates a new task with default values.
func NewTask(id int, title string) Task {
	return Task{
		ID:       id,
		Title:    title,
		Done:     false,
		Category: "general",
		Notes:    "",
	}
}

// ToggleDone flips the completion status of a task.
func (t *Task) ToggleDone() {
	t.Done = !t.Done
}

// SetDueDate sets the due date for the task.
func (t *Task) SetDueDate(d time.Time) {
	t.DueDate = d
}

// IsOverdue checks if the task is past its due date.
func (t Task) IsOverdue() bool {
	if t.DueDate.IsZero() || t.Done {
		return false
	}
	return time.Now().After(t.DueDate)
}

// AddNote appends a note to the task's notes field.
func (t *Task) AddNote(note string) {
	if t.Notes != "" {
		t.Notes += "\n"
	}
	t.Notes += note
}
GOFILE

git add .
git commit -m "add DueDate, Category, and Notes fields to Task struct"

# Merge: attempt to merge feature/due-date-and-category into feature/priority-and-tags
git checkout feature/priority-and-tags
git merge feature/due-date-and-category || true

echo ""
echo "=============================================="
echo "  Setup Complete!"
echo "=============================================="
echo ""
echo "A merge conflict has been created in: task/task.go"
echo ""
echo "Both branches added new fields to the Task struct."
echo "The correct resolution is to keep ALL fields from both branches."
echo ""
echo "Next steps:"
echo "  1. Open this directory in GoLand:"
echo "     $WORKSPACE"
echo "  2. Follow the exercise README at:"
echo "     $SCRIPT_DIR/README.md"
echo ""
