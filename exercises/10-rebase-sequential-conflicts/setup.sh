#!/bin/bash
set -e

echo "=============================================="
echo "  Exercise 10: Rebase with Sequential Conflicts"
echo "=============================================="
echo ""

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORKSPACE="$SCRIPT_DIR/../../workspace/exercise-10"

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

# Create task/task.go -- base version with Validate function
cat > task/task.go << 'GOFILE'
package task

import (
	"fmt"
	"strings"
)

// Task represents a to-do item.
type Task struct {
	ID       int
	Title    string
	Done     bool
	Priority int
}

// NewTask creates a task with default priority.
func NewTask(id int, title string) Task {
	return Task{
		ID:       id,
		Title:    strings.TrimSpace(title),
		Done:     false,
		Priority: 2,
	}
}

// Validate checks if a task meets all requirements.
func (t Task) Validate() error {
	if t.Title == "" {
		return fmt.Errorf("title is required")
	}
	return nil
}

// String formats the task.
func (t Task) String() string {
	status := "TODO"
	if t.Done {
		status = "DONE"
	}
	return fmt.Sprintf("[%s] #%d: %s", status, t.ID, t.Title)
}
GOFILE

# Create main.go
cat > main.go << 'GOFILE'
package main

import (
	"fmt"
	"taskmanager/task"
)

func main() {
	t := task.NewTask(1, "Example task")
	if err := t.Validate(); err != nil {
		fmt.Printf("Invalid: %v\n", err)
		return
	}
	fmt.Println(t)
}
GOFILE

# Initial commit
git add .
git commit -m "initial commit: task with basic validation"

# Create feature branch from this point
git checkout -b feature/enhanced-validation

# Now go back to main and make a change to the same Validate function
git checkout main

cat > task/task.go << 'GOFILE'
package task

import (
	"fmt"
	"strings"
)

// Task represents a to-do item.
type Task struct {
	ID       int
	Title    string
	Done     bool
	Priority int
}

// NewTask creates a task with default priority.
func NewTask(id int, title string) Task {
	return Task{
		ID:       id,
		Title:    strings.TrimSpace(title),
		Done:     false,
		Priority: 2,
	}
}

// Validate checks if a task meets all requirements.
func (t Task) Validate() error {
	// Title validation
	title := strings.TrimSpace(t.Title)
	if title == "" {
		return fmt.Errorf("title is required")
	}
	if len(title) < 3 {
		return fmt.Errorf("title must be at least 3 characters")
	}

	// ID validation
	if t.ID <= 0 {
		return fmt.Errorf("task ID must be positive")
	}

	return nil
}

// String formats the task.
func (t Task) String() string {
	status := "TODO"
	if t.Done {
		status = "DONE"
	}
	return fmt.Sprintf("[%s] #%d: %s", status, t.ID, t.Title)
}
GOFILE

git add .
git commit -m "enhance validation with minimum title length and ID check"

# Now switch to feature branch and make 3 commits that each build on the Validate function
git checkout feature/enhanced-validation

# Feature commit 1: Add title length max and character check
cat > task/task.go << 'GOFILE'
package task

import (
	"fmt"
	"strings"
	"unicode"
)

// Task represents a to-do item.
type Task struct {
	ID       int
	Title    string
	Done     bool
	Priority int
}

// NewTask creates a task with default priority.
func NewTask(id int, title string) Task {
	return Task{
		ID:       id,
		Title:    strings.TrimSpace(title),
		Done:     false,
		Priority: 2,
	}
}

// Validate checks if a task meets all requirements.
func (t Task) Validate() error {
	if t.Title == "" {
		return fmt.Errorf("title is required")
	}
	if len(t.Title) > 100 {
		return fmt.Errorf("title must be 100 characters or less (got %d)", len(t.Title))
	}
	if !startsWithAlpha(t.Title) {
		return fmt.Errorf("title must start with a letter")
	}
	return nil
}

// startsWithAlpha checks if the first character is a letter.
func startsWithAlpha(s string) bool {
	for _, r := range s {
		return unicode.IsLetter(r)
	}
	return false
}

// String formats the task.
func (t Task) String() string {
	status := "TODO"
	if t.Done {
		status = "DONE"
	}
	return fmt.Sprintf("[%s] #%d: %s", status, t.ID, t.Title)
}
GOFILE

git add .
git commit -m "add title max length and alpha-start validation"

# Feature commit 2: Add priority validation (builds on commit 1's Validate)
cat > task/task.go << 'GOFILE'
package task

import (
	"fmt"
	"strings"
	"unicode"
)

// Priority range constants.
const (
	MinPriority = 1
	MaxPriority = 5
)

// Task represents a to-do item.
type Task struct {
	ID       int
	Title    string
	Done     bool
	Priority int
}

// NewTask creates a task with default priority.
func NewTask(id int, title string) Task {
	return Task{
		ID:       id,
		Title:    strings.TrimSpace(title),
		Done:     false,
		Priority: 2,
	}
}

// Validate checks if a task meets all requirements.
func (t Task) Validate() error {
	// Title checks
	if t.Title == "" {
		return fmt.Errorf("title is required")
	}
	if len(t.Title) > 100 {
		return fmt.Errorf("title must be 100 characters or less (got %d)", len(t.Title))
	}
	if !startsWithAlpha(t.Title) {
		return fmt.Errorf("title must start with a letter")
	}

	// Priority checks
	if t.Priority < MinPriority || t.Priority > MaxPriority {
		return fmt.Errorf("priority must be between %d and %d (got %d)", MinPriority, MaxPriority, t.Priority)
	}

	return nil
}

// startsWithAlpha checks if the first character is a letter.
func startsWithAlpha(s string) bool {
	for _, r := range s {
		return unicode.IsLetter(r)
	}
	return false
}

// String formats the task.
func (t Task) String() string {
	status := "TODO"
	if t.Done {
		status = "DONE"
	}
	return fmt.Sprintf("[%s] #%d (p%d): %s", status, t.ID, t.Priority, t.Title)
}
GOFILE

git add .
git commit -m "add priority range validation"

# Feature commit 3: Add custom ValidationError type (builds on commits 1+2's Validate)
cat > task/task.go << 'GOFILE'
package task

import (
	"fmt"
	"strings"
	"unicode"
)

// Priority range constants.
const (
	MinPriority = 1
	MaxPriority = 5
)

// ValidationError provides structured validation failure information.
type ValidationError struct {
	Field   string
	Value   interface{}
	Message string
}

func (e *ValidationError) Error() string {
	return fmt.Sprintf("invalid %s (%v): %s", e.Field, e.Value, e.Message)
}

// Task represents a to-do item.
type Task struct {
	ID       int
	Title    string
	Done     bool
	Priority int
}

// NewTask creates a task with default priority.
func NewTask(id int, title string) Task {
	return Task{
		ID:       id,
		Title:    strings.TrimSpace(title),
		Done:     false,
		Priority: 2,
	}
}

// Validate checks if a task meets all requirements.
// Returns a *ValidationError with details about the first failing check.
func (t Task) Validate() error {
	// Title checks
	if t.Title == "" {
		return &ValidationError{Field: "title", Value: t.Title, Message: "cannot be empty"}
	}
	if len(t.Title) > 100 {
		return &ValidationError{Field: "title", Value: len(t.Title), Message: "must be 100 characters or less"}
	}
	if !startsWithAlpha(t.Title) {
		return &ValidationError{Field: "title", Value: string([]rune(t.Title)[:1]), Message: "must start with a letter"}
	}

	// Priority checks
	if t.Priority < MinPriority || t.Priority > MaxPriority {
		return &ValidationError{Field: "priority", Value: t.Priority, Message: fmt.Sprintf("must be between %d and %d", MinPriority, MaxPriority)}
	}

	// ID checks
	if t.ID <= 0 {
		return &ValidationError{Field: "id", Value: t.ID, Message: "must be a positive integer"}
	}

	return nil
}

// startsWithAlpha checks if the first character is a letter.
func startsWithAlpha(s string) bool {
	for _, r := range s {
		return unicode.IsLetter(r)
	}
	return false
}

// String formats the task.
func (t Task) String() string {
	status := "TODO"
	if t.Done {
		status = "DONE"
	}
	return fmt.Sprintf("[%s] #%d (p%d): %s", status, t.ID, t.Priority, t.Title)
}
GOFILE

git add .
git commit -m "use custom ValidationError type for structured errors"

# Now attempt to rebase feature branch onto main
git rebase main || true

echo ""
echo "=============================================="
echo "  Setup Complete!"
echo "=============================================="
echo ""
echo "A rebase is in progress with a conflict at the FIRST of 3 commits."
echo ""
echo "Main modified the Validate() function, and your feature branch has"
echo "3 commits that EACH modify the same Validate() function."
echo ""
echo "You will need to resolve a conflict at EACH of the 3 commit replays:"
echo "  1. Conflict when replaying commit 1 (title max + alpha check)"
echo "  2. Conflict when replaying commit 2 (priority validation)"
echo "  3. Conflict when replaying commit 3 (ValidationError type)"
echo ""
echo "After resolving each conflict, use 'git rebase --continue'"
echo "to replay the next commit."
echo ""
echo "REMEMBER: During rebase, ours=main, theirs=your commit!"
echo ""
echo "Next steps:"
echo "  1. Open this directory in GoLand:"
echo "     $WORKSPACE"
echo "  2. Follow the exercise README at:"
echo "     $SCRIPT_DIR/README.md"
echo ""
