#!/bin/bash
set -e

echo "=============================================="
echo "  Exercise 05: Delete vs Modify Conflict"
echo "=============================================="
echo ""

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORKSPACE="$SCRIPT_DIR/../../workspace/exercise-05"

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

# Create task/task.go (shared, no conflict)
cat > task/task.go << 'GOFILE'
package task

// Task represents a single to-do item.
type Task struct {
	ID       int
	Title    string
	Done     bool
	Priority int
}

// NewTask creates a task with default values.
func NewTask(id int, title string) Task {
	return Task{ID: id, Title: title, Priority: 2}
}
GOFILE

# Create task/store.go with base SaveToFile function
cat > task/store.go << 'GOFILE'
package task

import (
	"fmt"
	"os"
	"strings"
)

// SaveToFile writes tasks to a plain text file, one task per line.
// Each line contains the task ID, title, and completion status.
func SaveToFile(tasks []Task, filename string) error {
	file, err := os.Create(filename)
	if err != nil {
		return fmt.Errorf("could not create file %s: %w", filename, err)
	}
	defer file.Close()

	for _, t := range tasks {
		status := "pending"
		if t.Done {
			status = "done"
		}
		line := fmt.Sprintf("%d|%s|%s\n", t.ID, t.Title, status)
		_, err := file.WriteString(line)
		if err != nil {
			return fmt.Errorf("could not write task %d: %w", t.ID, err)
		}
	}

	fmt.Printf("Saved %d tasks to %s\n", len(tasks), filename)
	return nil
}

// LoadFromFile reads tasks from a plain text file.
func LoadFromFile(filename string) ([]Task, error) {
	data, err := os.ReadFile(filename)
	if err != nil {
		return nil, fmt.Errorf("could not read file %s: %w", filename, err)
	}

	var tasks []Task
	lines := strings.Split(string(data), "\n")

	for _, line := range lines {
		line = strings.TrimSpace(line)
		if line == "" {
			continue
		}

		parts := strings.SplitN(line, "|", 3)
		if len(parts) != 3 {
			continue
		}

		id := 0
		fmt.Sscanf(parts[0], "%d", &id)
		t := Task{
			ID:    id,
			Title: parts[1],
			Done:  parts[2] == "done",
		}
		tasks = append(tasks, t)
	}

	return tasks, nil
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

	tasks := []task.Task{
		{ID: 1, Title: "Write documentation", Done: false, Priority: 3},
		{ID: 2, Title: "Fix login bug", Done: true, Priority: 3},
	}

	switch os.Args[1] {
	case "save":
		filename := "tasks.txt"
		if len(os.Args) > 2 {
			filename = os.Args[2]
		}
		if err := task.SaveToFile(tasks, filename); err != nil {
			fmt.Fprintf(os.Stderr, "Error: %v\n", err)
			os.Exit(1)
		}
	case "load":
		filename := "tasks.txt"
		if len(os.Args) > 2 {
			filename = os.Args[2]
		}
		loaded, err := task.LoadFromFile(filename)
		if err != nil {
			fmt.Fprintf(os.Stderr, "Error: %v\n", err)
			os.Exit(1)
		}
		for _, t := range loaded {
			fmt.Printf("#%d: %s (done=%v)\n", t.ID, t.Title, t.Done)
		}
	default:
		fmt.Fprintf(os.Stderr, "Unknown command: %s\n", os.Args[1])
		os.Exit(1)
	}
}
GOFILE

# Initial commit
git add .
git commit -m "initial commit: task manager with file-based storage"

# Branch A: Delete SaveToFile, replace with database storage
git checkout -b feature/database-storage

# Update main.go to use database storage instead of file storage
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

	tasks := []task.Task{
		{ID: 1, Title: "Write documentation", Done: false, Priority: 3},
		{ID: 2, Title: "Fix login bug", Done: true, Priority: 3},
	}

	switch os.Args[1] {
	case "save":
		fmt.Println("Database storage enabled. Use 'taskmanager db-save' instead.")
		fmt.Println("(Database connection not configured in this example)")
	case "db-info":
		fmt.Printf("Would save %d tasks to database\n", len(tasks))
		for _, t := range tasks {
			fmt.Printf("  #%d: %s (done=%v, priority=%d)\n", t.ID, t.Title, t.Done, t.Priority)
		}
	case "load":
		filename := "tasks.txt"
		if len(os.Args) > 2 {
			filename = os.Args[2]
		}
		loaded, err := task.LoadFromFile(filename)
		if err != nil {
			fmt.Fprintf(os.Stderr, "Error: %v\n", err)
			os.Exit(1)
		}
		for _, t := range loaded {
			fmt.Printf("#%d: %s (done=%v)\n", t.ID, t.Title, t.Done)
		}
	default:
		fmt.Fprintf(os.Stderr, "Unknown command: %s\n", os.Args[1])
		os.Exit(1)
	}
}
GOFILE

cat > task/store.go << 'GOFILE'
package task

import (
	"database/sql"
	"fmt"
	"os"
	"strings"
)

// SaveToDatabase inserts or updates tasks in a SQL database.
// It uses an upsert strategy: insert if new, update if the ID already exists.
func SaveToDatabase(tasks []Task, db *sql.DB) error {
	tx, err := db.Begin()
	if err != nil {
		return fmt.Errorf("could not begin transaction: %w", err)
	}
	defer tx.Rollback()

	stmt, err := tx.Prepare(`
		INSERT INTO tasks (id, title, done, priority)
		VALUES (?, ?, ?, ?)
		ON CONFLICT(id) DO UPDATE SET
			title = excluded.title,
			done = excluded.done,
			priority = excluded.priority
	`)
	if err != nil {
		return fmt.Errorf("could not prepare statement: %w", err)
	}
	defer stmt.Close()

	for _, t := range tasks {
		_, err := stmt.Exec(t.ID, t.Title, t.Done, t.Priority)
		if err != nil {
			return fmt.Errorf("could not save task %d: %w", t.ID, err)
		}
	}

	if err := tx.Commit(); err != nil {
		return fmt.Errorf("could not commit transaction: %w", err)
	}

	fmt.Printf("Saved %d tasks to database\n", len(tasks))
	return nil
}

// LoadFromDatabase retrieves all tasks from a SQL database.
func LoadFromDatabase(db *sql.DB) ([]Task, error) {
	rows, err := db.Query("SELECT id, title, done, priority FROM tasks ORDER BY id")
	if err != nil {
		return nil, fmt.Errorf("could not query tasks: %w", err)
	}
	defer rows.Close()

	var tasks []Task
	for rows.Next() {
		var t Task
		if err := rows.Scan(&t.ID, &t.Title, &t.Done, &t.Priority); err != nil {
			return nil, fmt.Errorf("could not scan task row: %w", err)
		}
		tasks = append(tasks, t)
	}

	if err := rows.Err(); err != nil {
		return nil, fmt.Errorf("error iterating task rows: %w", err)
	}

	return tasks, nil
}

// InitDatabase creates the tasks table if it doesn't exist.
func InitDatabase(db *sql.DB) error {
	_, err := db.Exec(`
		CREATE TABLE IF NOT EXISTS tasks (
			id INTEGER PRIMARY KEY,
			title TEXT NOT NULL,
			done BOOLEAN NOT NULL DEFAULT 0,
			priority INTEGER NOT NULL DEFAULT 2
		)
	`)
	if err != nil {
		return fmt.Errorf("could not create tasks table: %w", err)
	}
	return nil
}

// LoadFromFile reads tasks from a plain text file.
func LoadFromFile(filename string) ([]Task, error) {
	data, err := os.ReadFile(filename)
	if err != nil {
		return nil, fmt.Errorf("could not read file %s: %w", filename, err)
	}

	var tasks []Task
	lines := strings.Split(string(data), "\n")

	for _, line := range lines {
		line = strings.TrimSpace(line)
		if line == "" {
			continue
		}

		parts := strings.SplitN(line, "|", 3)
		if len(parts) != 3 {
			continue
		}

		id := 0
		fmt.Sscanf(parts[0], "%d", &id)
		t := Task{
			ID:    id,
			Title: parts[1],
			Done:  parts[2] == "done",
		}
		tasks = append(tasks, t)
	}

	return tasks, nil
}
GOFILE

git add .
git commit -m "replace SaveToFile with database storage functions"

# Branch B: Enhance SaveToFile to support JSON and CSV formats
git checkout main
git checkout -b feature/multi-format-export

# Update main.go to use the new format parameter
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

	tasks := []task.Task{
		{ID: 1, Title: "Write documentation", Done: false, Priority: 3},
		{ID: 2, Title: "Fix login bug", Done: true, Priority: 3},
	}

	switch os.Args[1] {
	case "save":
		filename := "tasks.txt"
		format := task.FormatText
		if len(os.Args) > 2 {
			filename = os.Args[2]
		}
		if len(os.Args) > 3 {
			switch os.Args[3] {
			case "json":
				format = task.FormatJSON
			case "csv":
				format = task.FormatCSV
			}
		}
		if err := task.SaveToFile(tasks, filename, format); err != nil {
			fmt.Fprintf(os.Stderr, "Error: %v\n", err)
			os.Exit(1)
		}
	case "load":
		filename := "tasks.txt"
		if len(os.Args) > 2 {
			filename = os.Args[2]
		}
		loaded, err := task.LoadFromFile(filename)
		if err != nil {
			fmt.Fprintf(os.Stderr, "Error: %v\n", err)
			os.Exit(1)
		}
		for _, t := range loaded {
			fmt.Printf("#%d: %s (done=%v)\n", t.ID, t.Title, t.Done)
		}
	default:
		fmt.Fprintf(os.Stderr, "Unknown command: %s\n", os.Args[1])
		os.Exit(1)
	}
}
GOFILE

cat > task/store.go << 'GOFILE'
package task

import (
	"encoding/csv"
	"encoding/json"
	"fmt"
	"os"
	"strconv"
	"strings"
)

// FileFormat specifies the output format for saving tasks.
type FileFormat string

const (
	FormatText FileFormat = "text"
	FormatJSON FileFormat = "json"
	FormatCSV  FileFormat = "csv"
)

// SaveToFile writes tasks to a file in the specified format.
// Supported formats: text (pipe-delimited), json, csv.
func SaveToFile(tasks []Task, filename string, format FileFormat) error {
	switch format {
	case FormatJSON:
		return saveJSON(tasks, filename)
	case FormatCSV:
		return saveCSV(tasks, filename)
	case FormatText:
		return saveText(tasks, filename)
	default:
		return fmt.Errorf("unsupported format: %s", format)
	}
}

// saveText writes tasks in the original pipe-delimited text format.
func saveText(tasks []Task, filename string) error {
	file, err := os.Create(filename)
	if err != nil {
		return fmt.Errorf("could not create file %s: %w", filename, err)
	}
	defer file.Close()

	for _, t := range tasks {
		status := "pending"
		if t.Done {
			status = "done"
		}
		line := fmt.Sprintf("%d|%s|%s|%d\n", t.ID, t.Title, status, t.Priority)
		if _, err := file.WriteString(line); err != nil {
			return fmt.Errorf("could not write task %d: %w", t.ID, err)
		}
	}

	fmt.Printf("Saved %d tasks to %s (text format)\n", len(tasks), filename)
	return nil
}

// saveJSON writes tasks as a formatted JSON array.
func saveJSON(tasks []Task, filename string) error {
	data, err := json.MarshalIndent(tasks, "", "  ")
	if err != nil {
		return fmt.Errorf("could not marshal tasks: %w", err)
	}

	if err := os.WriteFile(filename, data, 0644); err != nil {
		return fmt.Errorf("could not write file %s: %w", filename, err)
	}

	fmt.Printf("Saved %d tasks to %s (JSON format)\n", len(tasks), filename)
	return nil
}

// saveCSV writes tasks as a CSV file with a header row.
func saveCSV(tasks []Task, filename string) error {
	file, err := os.Create(filename)
	if err != nil {
		return fmt.Errorf("could not create file %s: %w", filename, err)
	}
	defer file.Close()

	writer := csv.NewWriter(file)
	defer writer.Flush()

	// Write header
	if err := writer.Write([]string{"ID", "Title", "Done", "Priority"}); err != nil {
		return fmt.Errorf("could not write CSV header: %w", err)
	}

	// Write rows
	for _, t := range tasks {
		record := []string{
			strconv.Itoa(t.ID),
			t.Title,
			strconv.FormatBool(t.Done),
			strconv.Itoa(t.Priority),
		}
		if err := writer.Write(record); err != nil {
			return fmt.Errorf("could not write task %d: %w", t.ID, err)
		}
	}

	fmt.Printf("Saved %d tasks to %s (CSV format)\n", len(tasks), filename)
	return nil
}

// LoadFromFile reads tasks from a plain text file.
func LoadFromFile(filename string) ([]Task, error) {
	data, err := os.ReadFile(filename)
	if err != nil {
		return nil, fmt.Errorf("could not read file %s: %w", filename, err)
	}

	var tasks []Task
	lines := strings.Split(string(data), "\n")

	for _, line := range lines {
		line = strings.TrimSpace(line)
		if line == "" {
			continue
		}

		parts := strings.SplitN(line, "|", 4)
		if len(parts) < 3 {
			continue
		}

		id := 0
		fmt.Sscanf(parts[0], "%d", &id)
		t := Task{
			ID:    id,
			Title: parts[1],
			Done:  parts[2] == "done",
		}
		if len(parts) == 4 {
			fmt.Sscanf(parts[3], "%d", &t.Priority)
		}
		tasks = append(tasks, t)
	}

	return tasks, nil
}
GOFILE

git add .
git commit -m "enhance SaveToFile to support JSON and CSV formats"

# Merge: attempt to merge feature/multi-format-export into feature/database-storage
git checkout feature/database-storage
git merge feature/multi-format-export || true

echo ""
echo "=============================================="
echo "  Setup Complete!"
echo "=============================================="
echo ""
echo "A merge conflict has been created in: task/store.go"
echo ""
echo "This is an edit/delete conflict:"
echo "  - Branch A DELETED SaveToFile and replaced it with SaveToDatabase"
echo "  - Branch B ENHANCED SaveToFile with multi-format support (JSON, CSV)"
echo ""
echo "You need to decide: keep the database approach, keep the file approach,"
echo "or include both."
echo ""
echo "Next steps:"
echo "  1. Open this directory in GoLand:"
echo "     $WORKSPACE"
echo "  2. Follow the exercise README at:"
echo "     $SCRIPT_DIR/README.md"
echo ""
