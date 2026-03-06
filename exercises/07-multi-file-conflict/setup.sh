#!/bin/bash
set -e

echo "=============================================="
echo "  Exercise 07: Multi-File Conflict"
echo "=============================================="
echo ""

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORKSPACE="$SCRIPT_DIR/../../workspace/exercise-07"

# Clean up any existing workspace
if [ -d "$WORKSPACE" ]; then
    echo "Removing existing workspace..."
    rm -rf "$WORKSPACE"
fi

# Create workspace directory
mkdir -p "$WORKSPACE/config" "$WORKSPACE/task"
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

# Create config/config.go with base version
cat > config/config.go << 'GOFILE'
package config

import "fmt"

// Config holds application configuration values.
type Config struct {
	StoragePath string
	MaxTasks    int
	DefaultPriority int
}

// DefaultConfig returns the default configuration.
func DefaultConfig() Config {
	return Config{
		StoragePath:     "tasks.dat",
		MaxTasks:        100,
		DefaultPriority: 2,
	}
}

// Load reads configuration from disk. Currently returns defaults.
func Load() (Config, error) {
	cfg := DefaultConfig()
	fmt.Println("Loaded default configuration")
	return cfg, nil
}

// Validate checks if the configuration values are sane.
func Validate(cfg Config) error {
	if cfg.MaxTasks <= 0 {
		return fmt.Errorf("max_tasks must be positive, got %d", cfg.MaxTasks)
	}
	if cfg.DefaultPriority < 1 || cfg.DefaultPriority > 5 {
		return fmt.Errorf("default_priority must be 1-5, got %d", cfg.DefaultPriority)
	}
	return nil
}
GOFILE

# Create task/task.go with base version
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

// NewTask creates a task with default priority.
func NewTask(id int, title string, defaultPriority int) Task {
	return Task{
		ID:       id,
		Title:    title,
		Done:     false,
		Priority: defaultPriority,
	}
}

// Validate checks if a task is valid.
func (t Task) Validate(maxTasks int) error {
	if t.ID < 1 || t.ID > maxTasks {
		return fmt.Errorf("task ID must be between 1 and %d", maxTasks)
	}
	if t.Title == "" {
		return fmt.Errorf("task title cannot be empty")
	}
	return nil
}

// String returns a formatted task string.
func (t Task) String() string {
	status := "[ ]"
	if t.Done {
		status = "[x]"
	}
	return fmt.Sprintf("%s #%d (p%d): %s", status, t.ID, t.Priority, t.Title)
}
GOFILE

# Create main.go with base version
cat > main.go << 'GOFILE'
package main

import (
	"fmt"
	"os"

	"taskmanager/config"
	"taskmanager/task"
)

func main() {
	// Load configuration
	cfg, err := config.Load()
	if err != nil {
		fmt.Fprintf(os.Stderr, "Failed to load config: %v\n", err)
		os.Exit(1)
	}

	if err := config.Validate(cfg); err != nil {
		fmt.Fprintf(os.Stderr, "Invalid config: %v\n", err)
		os.Exit(1)
	}

	// Create a sample task using config defaults
	t := task.NewTask(1, "Sample task", cfg.DefaultPriority)
	if err := t.Validate(cfg.MaxTasks); err != nil {
		fmt.Fprintf(os.Stderr, "Invalid task: %v\n", err)
		os.Exit(1)
	}

	fmt.Println("Configuration loaded successfully")
	fmt.Printf("Storage: %s, Max tasks: %d\n", cfg.StoragePath, cfg.MaxTasks)
	fmt.Println(t)
}
GOFILE

# Initial commit
git add .
git commit -m "initial commit: task manager with config system"

# Branch A: Switch config to YAML format
git checkout -b feature/yaml-config

cat > config/config.go << 'GOFILE'
package config

import (
	"fmt"
	"os"
	"strconv"
	"strings"
)

// Config holds application configuration values.
type Config struct {
	StoragePath     string
	MaxTasks        int
	DefaultPriority int
	Format          string
	YAMLPath        string
}

// DefaultConfig returns the default configuration.
func DefaultConfig() Config {
	return Config{
		StoragePath:     "tasks.dat",
		MaxTasks:        100,
		DefaultPriority: 2,
		Format:          "yaml",
		YAMLPath:        "config.yaml",
	}
}

// Load reads configuration from a YAML file.
// It looks for config.yaml in the current directory.
func Load() (Config, error) {
	cfg := DefaultConfig()

	data, err := os.ReadFile(cfg.YAMLPath)
	if err != nil {
		if os.IsNotExist(err) {
			fmt.Printf("No config file found at %s, using defaults\n", cfg.YAMLPath)
			return cfg, nil
		}
		return cfg, fmt.Errorf("could not read config file: %w", err)
	}

	// Simple YAML-like parser (key: value format)
	lines := strings.Split(string(data), "\n")
	for _, line := range lines {
		line = strings.TrimSpace(line)
		if line == "" || strings.HasPrefix(line, "#") {
			continue
		}

		parts := strings.SplitN(line, ":", 2)
		if len(parts) != 2 {
			continue
		}

		key := strings.TrimSpace(parts[0])
		value := strings.TrimSpace(parts[1])

		switch key {
		case "storage_path":
			cfg.StoragePath = value
		case "max_tasks":
			n, err := strconv.Atoi(value)
			if err == nil {
				cfg.MaxTasks = n
			}
		case "default_priority":
			n, err := strconv.Atoi(value)
			if err == nil {
				cfg.DefaultPriority = n
			}
		case "format":
			cfg.Format = value
		}
	}

	fmt.Printf("Loaded configuration from %s\n", cfg.YAMLPath)
	return cfg, nil
}

// Save writes the configuration to the YAML file.
func Save(cfg Config) error {
	content := fmt.Sprintf(`# TaskManager Configuration
storage_path: %s
max_tasks: %d
default_priority: %d
format: %s
`, cfg.StoragePath, cfg.MaxTasks, cfg.DefaultPriority, cfg.Format)

	if err := os.WriteFile(cfg.YAMLPath, []byte(content), 0644); err != nil {
		return fmt.Errorf("could not write config file: %w", err)
	}

	fmt.Printf("Saved configuration to %s\n", cfg.YAMLPath)
	return nil
}

// Validate checks if the configuration values are sane.
func Validate(cfg Config) error {
	if cfg.MaxTasks <= 0 {
		return fmt.Errorf("max_tasks must be positive, got %d", cfg.MaxTasks)
	}
	if cfg.DefaultPriority < 1 || cfg.DefaultPriority > 5 {
		return fmt.Errorf("default_priority must be 1-5, got %d", cfg.DefaultPriority)
	}
	validFormats := map[string]bool{"yaml": true, "json": true, "text": true}
	if !validFormats[cfg.Format] {
		return fmt.Errorf("format must be yaml, json, or text, got %s", cfg.Format)
	}
	return nil
}
GOFILE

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

// NewTask creates a task with the specified priority.
func NewTask(id int, title string, defaultPriority int) Task {
	return Task{
		ID:       id,
		Title:    title,
		Done:     false,
		Priority: defaultPriority,
	}
}

// Validate checks if a task is valid according to the config limits.
func (t Task) Validate(maxTasks int) error {
	if t.ID < 1 || t.ID > maxTasks {
		return fmt.Errorf("task ID must be between 1 and %d", maxTasks)
	}
	if t.Title == "" {
		return fmt.Errorf("task title cannot be empty")
	}
	if t.Priority < 1 || t.Priority > 5 {
		return fmt.Errorf("task priority must be between 1 and 5")
	}
	return nil
}

// FormatWithConfig formats a task using the specified output format.
func (t Task) FormatWithConfig(format string) string {
	status := "[ ]"
	if t.Done {
		status = "[x]"
	}

	switch format {
	case "yaml":
		return fmt.Sprintf("- id: %d\n  title: %s\n  done: %v\n  priority: %d",
			t.ID, t.Title, t.Done, t.Priority)
	default:
		return fmt.Sprintf("%s #%d (p%d): %s", status, t.ID, t.Priority, t.Title)
	}
}

// String returns a formatted task string.
func (t Task) String() string {
	return t.FormatWithConfig("text")
}
GOFILE

cat > main.go << 'GOFILE'
package main

import (
	"fmt"
	"os"

	"taskmanager/config"
	"taskmanager/task"
)

func main() {
	// Load configuration from YAML
	cfg, err := config.Load()
	if err != nil {
		fmt.Fprintf(os.Stderr, "Failed to load config: %v\n", err)
		os.Exit(1)
	}

	if err := config.Validate(cfg); err != nil {
		fmt.Fprintf(os.Stderr, "Invalid config: %v\n", err)
		os.Exit(1)
	}

	// Handle config save command
	if len(os.Args) > 1 && os.Args[1] == "config-save" {
		if err := config.Save(cfg); err != nil {
			fmt.Fprintf(os.Stderr, "Failed to save config: %v\n", err)
			os.Exit(1)
		}
		return
	}

	// Create a sample task using config defaults
	t := task.NewTask(1, "Sample task", cfg.DefaultPriority)
	if err := t.Validate(cfg.MaxTasks); err != nil {
		fmt.Fprintf(os.Stderr, "Invalid task: %v\n", err)
		os.Exit(1)
	}

	fmt.Printf("Configuration loaded (format: %s, source: %s)\n", cfg.Format, cfg.YAMLPath)
	fmt.Printf("Storage: %s, Max tasks: %d\n", cfg.StoragePath, cfg.MaxTasks)
	fmt.Println(t.FormatWithConfig(cfg.Format))
}
GOFILE

git add .
git commit -m "switch configuration to YAML format with file-based loading"

# Branch B: Switch config to environment variables
git checkout main
git checkout -b feature/env-config

cat > config/config.go << 'GOFILE'
package config

import (
	"fmt"
	"os"
	"strconv"
)

// Environment variable names for configuration.
const (
	EnvStoragePath     = "TASKMANAGER_STORAGE_PATH"
	EnvMaxTasks        = "TASKMANAGER_MAX_TASKS"
	EnvDefaultPriority = "TASKMANAGER_DEFAULT_PRIORITY"
	EnvDebugMode       = "TASKMANAGER_DEBUG"
)

// Config holds application configuration values.
type Config struct {
	StoragePath     string
	MaxTasks        int
	DefaultPriority int
	DebugMode       bool
	Source          string
}

// DefaultConfig returns the default configuration.
func DefaultConfig() Config {
	return Config{
		StoragePath:     "tasks.dat",
		MaxTasks:        100,
		DefaultPriority: 2,
		DebugMode:       false,
		Source:          "defaults",
	}
}

// Load reads configuration from environment variables.
// Falls back to defaults for any unset variable.
func Load() (Config, error) {
	cfg := DefaultConfig()
	cfg.Source = "environment"

	if v := os.Getenv(EnvStoragePath); v != "" {
		cfg.StoragePath = v
	}

	if v := os.Getenv(EnvMaxTasks); v != "" {
		n, err := strconv.Atoi(v)
		if err != nil {
			return cfg, fmt.Errorf("invalid %s value %q: %w", EnvMaxTasks, v, err)
		}
		cfg.MaxTasks = n
	}

	if v := os.Getenv(EnvDefaultPriority); v != "" {
		n, err := strconv.Atoi(v)
		if err != nil {
			return cfg, fmt.Errorf("invalid %s value %q: %w", EnvDefaultPriority, v, err)
		}
		cfg.DefaultPriority = n
	}

	if v := os.Getenv(EnvDebugMode); v == "true" || v == "1" || v == "yes" {
		cfg.DebugMode = true
	}

	fmt.Printf("Loaded configuration from %s\n", cfg.Source)
	return cfg, nil
}

// PrintEnvHelp shows which environment variables can be set.
func PrintEnvHelp() {
	fmt.Println("Environment variables:")
	fmt.Printf("  %-35s Storage file path (default: tasks.dat)\n", EnvStoragePath)
	fmt.Printf("  %-35s Max number of tasks (default: 100)\n", EnvMaxTasks)
	fmt.Printf("  %-35s Default priority 1-5 (default: 2)\n", EnvDefaultPriority)
	fmt.Printf("  %-35s Enable debug mode (default: false)\n", EnvDebugMode)
}

// Validate checks if the configuration values are sane.
func Validate(cfg Config) error {
	if cfg.MaxTasks <= 0 {
		return fmt.Errorf("max_tasks must be positive, got %d", cfg.MaxTasks)
	}
	if cfg.DefaultPriority < 1 || cfg.DefaultPriority > 5 {
		return fmt.Errorf("default_priority must be 1-5, got %d", cfg.DefaultPriority)
	}
	return nil
}
GOFILE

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

// NewTask creates a task with the specified priority.
func NewTask(id int, title string, defaultPriority int) Task {
	return Task{
		ID:       id,
		Title:    title,
		Done:     false,
		Priority: defaultPriority,
	}
}

// Validate checks if a task is valid according to config limits.
func (t Task) Validate(maxTasks int) error {
	if t.ID < 1 || t.ID > maxTasks {
		return fmt.Errorf("task ID must be between 1 and %d", maxTasks)
	}
	if t.Title == "" {
		return fmt.Errorf("task title cannot be empty")
	}
	if t.Priority < 1 || t.Priority > 5 {
		return fmt.Errorf("task priority must be between 1 and 5, got %d", t.Priority)
	}
	return nil
}

// DebugString returns verbose task information when debug mode is on.
func (t Task) DebugString() string {
	return fmt.Sprintf("Task{ID:%d, Title:%q, Done:%v, Priority:%d}",
		t.ID, t.Title, t.Done, t.Priority)
}

// String returns a formatted task string.
func (t Task) String() string {
	status := "[ ]"
	if t.Done {
		status = "[x]"
	}
	return fmt.Sprintf("%s #%d (p%d): %s", status, t.ID, t.Priority, t.Title)
}
GOFILE

cat > main.go << 'GOFILE'
package main

import (
	"fmt"
	"os"

	"taskmanager/config"
	"taskmanager/task"
)

func main() {
	// Load configuration from environment
	cfg, err := config.Load()
	if err != nil {
		fmt.Fprintf(os.Stderr, "Failed to load config: %v\n", err)
		os.Exit(1)
	}

	if err := config.Validate(cfg); err != nil {
		fmt.Fprintf(os.Stderr, "Invalid config: %v\n", err)
		os.Exit(1)
	}

	// Handle env-help command
	if len(os.Args) > 1 && os.Args[1] == "env-help" {
		config.PrintEnvHelp()
		return
	}

	// Create a sample task using config defaults
	t := task.NewTask(1, "Sample task", cfg.DefaultPriority)
	if err := t.Validate(cfg.MaxTasks); err != nil {
		fmt.Fprintf(os.Stderr, "Invalid task: %v\n", err)
		os.Exit(1)
	}

	fmt.Printf("Configuration loaded (source: %s)\n", cfg.Source)
	fmt.Printf("Storage: %s, Max tasks: %d\n", cfg.StoragePath, cfg.MaxTasks)

	if cfg.DebugMode {
		fmt.Println(t.DebugString())
	} else {
		fmt.Println(t)
	}
}
GOFILE

git add .
git commit -m "switch configuration to environment variables"

# Merge: attempt to merge feature/env-config into feature/yaml-config
git checkout feature/yaml-config
git merge feature/env-config || true

echo ""
echo "=============================================="
echo "  Setup Complete!"
echo "=============================================="
echo ""
echo "Merge conflicts have been created in THREE files:"
echo "  1. config/config.go  -- YAML vs environment variable config"
echo "  2. task/task.go      -- different config-dependent features"
echo "  3. main.go           -- different config usage patterns"
echo ""
echo "All three files must be resolved consistently!"
echo ""
echo "Next steps:"
echo "  1. Open this directory in GoLand:"
echo "     $WORKSPACE"
echo "  2. Follow the exercise README at:"
echo "     $SCRIPT_DIR/README.md"
echo ""
