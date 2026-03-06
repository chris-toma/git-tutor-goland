#!/bin/bash
set -e

echo "=============================================="
echo "  Exercise 04: Import Block Conflict"
echo "=============================================="
echo ""

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORKSPACE="$SCRIPT_DIR/../../workspace/exercise-04"

# Clean up any existing workspace
if [ -d "$WORKSPACE" ]; then
    echo "Removing existing workspace..."
    rm -rf "$WORKSPACE"
fi

# Create workspace directory
mkdir -p "$WORKSPACE/utils" "$WORKSPACE/task"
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

# Create task/task.go (shared by both branches, no conflict here)
cat > task/task.go << 'GOFILE'
package task

// Task represents a single to-do item.
type Task struct {
	ID       int
	Title    string
	Done     bool
	Priority int
	Category string
}

// NewTask creates a task with default values.
func NewTask(id int, title string) Task {
	return Task{
		ID:       id,
		Title:    title,
		Done:     false,
		Priority: 2,
		Category: "general",
	}
}
GOFILE

# Create utils/helpers.go with base version
cat > utils/helpers.go << 'GOFILE'
package utils

import "fmt"

// PrintHeader prints a formatted header line for CLI output.
func PrintHeader(title string) {
	fmt.Println("========================================")
	fmt.Printf("  %s\n", title)
	fmt.Println("========================================")
}

// PrintDivider prints a horizontal divider line.
func PrintDivider() {
	fmt.Println("----------------------------------------")
}
GOFILE

# Create main.go
cat > main.go << 'GOFILE'
package main

import (
	"fmt"
	"os"

	"taskmanager/task"
	"taskmanager/utils"
)

func main() {
	if len(os.Args) < 2 {
		fmt.Println("Usage: taskmanager <command>")
		os.Exit(1)
	}

	tasks := []task.Task{
		{ID: 1, Title: "Review pull request", Done: false, Priority: 3, Category: "work"},
		{ID: 2, Title: "Buy groceries", Done: true, Priority: 1, Category: "personal"},
		{ID: 3, Title: "Write unit tests", Done: false, Priority: 2, Category: "work"},
	}

	utils.PrintHeader("Task Manager")
	for _, t := range tasks {
		fmt.Printf("  #%d: %s [done=%v]\n", t.ID, t.Title, t.Done)
	}
	utils.PrintDivider()
}
GOFILE

# Initial commit
git add .
git commit -m "initial commit: task manager with basic utils"

# Branch A: Add JSON export functionality
git checkout -b feature/json-export

cat > utils/helpers.go << 'GOFILE'
package utils

import (
	"encoding/json"
	"fmt"
	"os"

	"taskmanager/task"
)

// PrintHeader prints a formatted header line for CLI output.
func PrintHeader(title string) {
	fmt.Println("========================================")
	fmt.Printf("  %s\n", title)
	fmt.Println("========================================")
}

// PrintDivider prints a horizontal divider line.
func PrintDivider() {
	fmt.Println("----------------------------------------")
}

// ExportJSON writes the given tasks to a JSON file at the specified path.
// It creates the file if it does not exist, or truncates it if it does.
func ExportJSON(tasks []task.Task, filepath string) error {
	data, err := json.MarshalIndent(tasks, "", "  ")
	if err != nil {
		return fmt.Errorf("failed to marshal tasks to JSON: %w", err)
	}

	err = os.WriteFile(filepath, data, 0644)
	if err != nil {
		return fmt.Errorf("failed to write JSON file %s: %w", filepath, err)
	}

	fmt.Printf("Exported %d tasks to %s\n", len(tasks), filepath)
	return nil
}

// ImportJSON reads tasks from a JSON file at the specified path.
func ImportJSON(filepath string) ([]task.Task, error) {
	data, err := os.ReadFile(filepath)
	if err != nil {
		return nil, fmt.Errorf("failed to read JSON file %s: %w", filepath, err)
	}

	var tasks []task.Task
	err = json.Unmarshal(data, &tasks)
	if err != nil {
		return nil, fmt.Errorf("failed to parse JSON from %s: %w", filepath, err)
	}

	fmt.Printf("Imported %d tasks from %s\n", len(tasks), filepath)
	return tasks, nil
}
GOFILE

git add .
git commit -m "add JSON export and import functions to utils"

# Branch B: Add sort and filter functionality
git checkout main
git checkout -b feature/sort-and-filter

cat > utils/helpers.go << 'GOFILE'
package utils

import (
	"fmt"
	"sort"
	"strings"

	"taskmanager/task"
)

// PrintHeader prints a formatted header line for CLI output.
func PrintHeader(title string) {
	fmt.Println("========================================")
	fmt.Printf("  %s\n", title)
	fmt.Println("========================================")
}

// PrintDivider prints a horizontal divider line.
func PrintDivider() {
	fmt.Println("----------------------------------------")
}

// SortByPriority returns a new slice of tasks sorted by priority (highest first).
// It does not modify the original slice.
func SortByPriority(tasks []task.Task) []task.Task {
	sorted := make([]task.Task, len(tasks))
	copy(sorted, tasks)

	sort.Slice(sorted, func(i, j int) bool {
		return sorted[i].Priority > sorted[j].Priority
	})

	return sorted
}

// SortByTitle returns a new slice of tasks sorted alphabetically by title.
func SortByTitle(tasks []task.Task) []task.Task {
	sorted := make([]task.Task, len(tasks))
	copy(sorted, tasks)

	sort.Slice(sorted, func(i, j int) bool {
		return strings.ToLower(sorted[i].Title) < strings.ToLower(sorted[j].Title)
	})

	return sorted
}

// FilterByCategory returns tasks that match the given category (case-insensitive).
func FilterByCategory(tasks []task.Task, category string) []task.Task {
	var result []task.Task
	category = strings.ToLower(category)

	for _, t := range tasks {
		if strings.ToLower(t.Category) == category {
			result = append(result, t)
		}
	}

	return result
}

// FilterByQuery returns tasks whose title contains the query string (case-insensitive).
func FilterByQuery(tasks []task.Task, query string) []task.Task {
	var result []task.Task
	query = strings.ToLower(query)

	for _, t := range tasks {
		if strings.Contains(strings.ToLower(t.Title), query) {
			result = append(result, t)
		}
	}

	if len(result) == 0 {
		fmt.Printf("No tasks matching '%s'\n", query)
	}

	return result
}

// FilterPending returns only tasks that are not yet done.
func FilterPending(tasks []task.Task) []task.Task {
	var result []task.Task
	for _, t := range tasks {
		if !t.Done {
			result = append(result, t)
		}
	}
	return result
}
GOFILE

git add .
git commit -m "add sort and filter functions to utils"

# Merge: attempt to merge feature/sort-and-filter into feature/json-export
git checkout feature/json-export
git merge feature/sort-and-filter || true

echo ""
echo "=============================================="
echo "  Setup Complete!"
echo "=============================================="
echo ""
echo "A merge conflict has been created in: utils/helpers.go"
echo ""
echo "The conflict is primarily in the import block -- both branches"
echo "added different imports. The function additions may also conflict"
echo "if they overlap in line position."
echo ""
echo "Next steps:"
echo "  1. Open this directory in GoLand:"
echo "     $WORKSPACE"
echo "  2. Follow the exercise README at:"
echo "     $SCRIPT_DIR/README.md"
echo ""
echo "Tip: After resolving, use Ctrl+Alt+O (Cmd+Option+O on Mac)"
echo "     to let GoLand optimize your import block."
echo ""
