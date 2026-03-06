#!/bin/bash
set -e

echo "=============================================="
echo "  Exercise 11: Cherry-Pick Conflict"
echo "=============================================="
echo ""

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORKSPACE="$SCRIPT_DIR/../../workspace/exercise-11"

# Clean up any existing workspace
if [ -d "$WORKSPACE" ]; then
    echo "Removing existing workspace..."
    rm -rf "$WORKSPACE"
fi

# Create workspace directory
mkdir -p "$WORKSPACE/task" "$WORKSPACE/logging"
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

# Create task/task.go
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

// NewTask creates a task.
func NewTask(id int, title string) Task {
	return Task{ID: id, Title: title, Priority: 2}
}

// String formats the task.
func (t Task) String() string {
	status := "[ ]"
	if t.Done {
		status = "[x]"
	}
	return fmt.Sprintf("%s #%d: %s", status, t.ID, t.Title)
}
GOFILE

# Create logging/logger.go -- minimal base
cat > logging/logger.go << 'GOFILE'
package logging

import (
	"fmt"
	"time"
)

// LogLevel defines the severity of a log message.
type LogLevel int

const (
	LevelDebug LogLevel = iota
	LevelInfo
	LevelWarn
	LevelError
)

// Log writes a log message to stdout with a timestamp.
func Log(level LogLevel, message string) {
	prefix := levelPrefix(level)
	timestamp := time.Now().Format("2006-01-02 15:04:05")
	fmt.Printf("[%s] %s %s\n", timestamp, prefix, message)
}

func levelPrefix(level LogLevel) string {
	switch level {
	case LevelDebug:
		return "DEBUG"
	case LevelInfo:
		return "INFO "
	case LevelWarn:
		return "WARN "
	case LevelError:
		return "ERROR"
	default:
		return "?????"
	}
}
GOFILE

# Create main.go
cat > main.go << 'GOFILE'
package main

import (
	"fmt"
	"os"

	"taskmanager/logging"
	"taskmanager/task"
)

func main() {
	logging.Log(logging.LevelInfo, "TaskManager starting")

	if len(os.Args) < 2 {
		fmt.Println("Usage: taskmanager <command>")
		os.Exit(1)
	}

	t := task.NewTask(1, "Example")
	fmt.Println(t)

	logging.Log(logging.LevelInfo, "TaskManager finished")
}
GOFILE

# Initial commit
git add .
git commit -m "initial commit: task manager with basic logging"

# Create feature/logging branch with 4 progressive commits
git checkout -b feature/logging

# Commit 1: Setup structured logger
cat > logging/logger.go << 'GOFILE'
package logging

import (
	"fmt"
	"io"
	"os"
	"sync"
	"time"
)

// LogLevel defines the severity of a log message.
type LogLevel int

const (
	LevelDebug LogLevel = iota
	LevelInfo
	LevelWarn
	LevelError
)

// Logger is a structured logger with configurable output and minimum level.
type Logger struct {
	output   io.Writer
	minLevel LogLevel
	mu       sync.Mutex
}

// DefaultLogger is the package-level logger instance.
var DefaultLogger = NewLogger(os.Stdout, LevelInfo)

// NewLogger creates a logger writing to the given output at the given level.
func NewLogger(output io.Writer, minLevel LogLevel) *Logger {
	return &Logger{
		output:   output,
		minLevel: minLevel,
	}
}

// Log writes a log message if the level meets the minimum threshold.
func (l *Logger) Log(level LogLevel, message string) {
	if level < l.minLevel {
		return
	}

	l.mu.Lock()
	defer l.mu.Unlock()

	prefix := levelPrefix(level)
	timestamp := time.Now().Format("2006-01-02 15:04:05")
	fmt.Fprintf(l.output, "[%s] %s %s\n", timestamp, prefix, message)
}

// SetLevel changes the minimum log level.
func (l *Logger) SetLevel(level LogLevel) {
	l.mu.Lock()
	defer l.mu.Unlock()
	l.minLevel = level
}

// Log writes to the default logger.
func Log(level LogLevel, message string) {
	DefaultLogger.Log(level, message)
}

func levelPrefix(level LogLevel) string {
	switch level {
	case LevelDebug:
		return "DEBUG"
	case LevelInfo:
		return "INFO "
	case LevelWarn:
		return "WARN "
	case LevelError:
		return "ERROR"
	default:
		return "?????"
	}
}
GOFILE

git add .
git commit -m "setup structured logger with configurable output and level"

# Commit 2: Add request logging (add Logf method)
cat > logging/logger.go << 'GOFILE'
package logging

import (
	"fmt"
	"io"
	"os"
	"sync"
	"time"
)

// LogLevel defines the severity of a log message.
type LogLevel int

const (
	LevelDebug LogLevel = iota
	LevelInfo
	LevelWarn
	LevelError
)

// Logger is a structured logger with configurable output and minimum level.
type Logger struct {
	output   io.Writer
	minLevel LogLevel
	mu       sync.Mutex
}

// DefaultLogger is the package-level logger instance.
var DefaultLogger = NewLogger(os.Stdout, LevelInfo)

// NewLogger creates a logger writing to the given output at the given level.
func NewLogger(output io.Writer, minLevel LogLevel) *Logger {
	return &Logger{
		output:   output,
		minLevel: minLevel,
	}
}

// Log writes a log message if the level meets the minimum threshold.
func (l *Logger) Log(level LogLevel, message string) {
	if level < l.minLevel {
		return
	}

	l.mu.Lock()
	defer l.mu.Unlock()

	prefix := levelPrefix(level)
	timestamp := time.Now().Format("2006-01-02 15:04:05")
	fmt.Fprintf(l.output, "[%s] %s %s\n", timestamp, prefix, message)
}

// Logf writes a formatted log message.
func (l *Logger) Logf(level LogLevel, format string, args ...interface{}) {
	l.Log(level, fmt.Sprintf(format, args...))
}

// SetLevel changes the minimum log level.
func (l *Logger) SetLevel(level LogLevel) {
	l.mu.Lock()
	defer l.mu.Unlock()
	l.minLevel = level
}

// LogCommand logs a command execution.
func (l *Logger) LogCommand(command string, args []string) {
	l.Logf(LevelInfo, "executing command=%s args=%v", command, args)
}

// Log writes to the default logger.
func Log(level LogLevel, message string) {
	DefaultLogger.Log(level, message)
}

// Logf writes a formatted message to the default logger.
func Logf(level LogLevel, format string, args ...interface{}) {
	DefaultLogger.Logf(level, format, args...)
}

func levelPrefix(level LogLevel) string {
	switch level {
	case LevelDebug:
		return "DEBUG"
	case LevelInfo:
		return "INFO "
	case LevelWarn:
		return "WARN "
	case LevelError:
		return "ERROR"
	default:
		return "?????"
	}
}
GOFILE

git add .
git commit -m "add request logging with Logf and LogCommand methods"

# Commit 3: Add error logging (this is the one we'll cherry-pick)
cat > logging/logger.go << 'GOFILE'
package logging

import (
	"fmt"
	"io"
	"os"
	"runtime"
	"sync"
	"time"
)

// LogLevel defines the severity of a log message.
type LogLevel int

const (
	LevelDebug LogLevel = iota
	LevelInfo
	LevelWarn
	LevelError
)

// Logger is a structured logger with configurable output and minimum level.
type Logger struct {
	output   io.Writer
	minLevel LogLevel
	mu       sync.Mutex
}

// DefaultLogger is the package-level logger instance.
var DefaultLogger = NewLogger(os.Stdout, LevelInfo)

// NewLogger creates a logger writing to the given output at the given level.
func NewLogger(output io.Writer, minLevel LogLevel) *Logger {
	return &Logger{
		output:   output,
		minLevel: minLevel,
	}
}

// Log writes a log message if the level meets the minimum threshold.
func (l *Logger) Log(level LogLevel, message string) {
	if level < l.minLevel {
		return
	}

	l.mu.Lock()
	defer l.mu.Unlock()

	prefix := levelPrefix(level)
	timestamp := time.Now().Format("2006-01-02 15:04:05")
	fmt.Fprintf(l.output, "[%s] %s %s\n", timestamp, prefix, message)
}

// Logf writes a formatted log message.
func (l *Logger) Logf(level LogLevel, format string, args ...interface{}) {
	l.Log(level, fmt.Sprintf(format, args...))
}

// LogError logs an error with file and line number information.
func (l *Logger) LogError(err error, context string) {
	if err == nil {
		return
	}

	_, file, line, ok := runtime.Caller(1)
	location := "unknown"
	if ok {
		location = fmt.Sprintf("%s:%d", file, line)
	}

	l.Logf(LevelError, "%s: %v (at %s)", context, err, location)
}

// LogFatal logs an error and exits the application.
func (l *Logger) LogFatal(err error, context string) {
	l.LogError(err, context)
	os.Exit(1)
}

// SetLevel changes the minimum log level.
func (l *Logger) SetLevel(level LogLevel) {
	l.mu.Lock()
	defer l.mu.Unlock()
	l.minLevel = level
}

// LogCommand logs a command execution.
func (l *Logger) LogCommand(command string, args []string) {
	l.Logf(LevelInfo, "executing command=%s args=%v", command, args)
}

// Log writes to the default logger.
func Log(level LogLevel, message string) {
	DefaultLogger.Log(level, message)
}

// Logf writes a formatted message to the default logger.
func Logf(level LogLevel, format string, args ...interface{}) {
	DefaultLogger.Logf(level, format, args...)
}

// LogError logs an error to the default logger.
func LogError(err error, context string) {
	DefaultLogger.LogError(err, context)
}

func levelPrefix(level LogLevel) string {
	switch level {
	case LevelDebug:
		return "DEBUG"
	case LevelInfo:
		return "INFO "
	case LevelWarn:
		return "WARN "
	case LevelError:
		return "ERROR"
	default:
		return "?????"
	}
}
GOFILE

git add .
git commit -m "add error logging with file/line info and LogFatal"

# Save the hash of commit 3 (the error logging commit)
ERROR_LOGGING_COMMIT=$(git rev-parse HEAD)

# Commit 4: Add performance logging
cat > logging/logger.go << 'GOFILE'
package logging

import (
	"fmt"
	"io"
	"os"
	"runtime"
	"sync"
	"time"
)

// LogLevel defines the severity of a log message.
type LogLevel int

const (
	LevelDebug LogLevel = iota
	LevelInfo
	LevelWarn
	LevelError
)

// Logger is a structured logger with configurable output and minimum level.
type Logger struct {
	output   io.Writer
	minLevel LogLevel
	mu       sync.Mutex
}

// DefaultLogger is the package-level logger instance.
var DefaultLogger = NewLogger(os.Stdout, LevelInfo)

// NewLogger creates a logger writing to the given output at the given level.
func NewLogger(output io.Writer, minLevel LogLevel) *Logger {
	return &Logger{
		output:   output,
		minLevel: minLevel,
	}
}

// Log writes a log message if the level meets the minimum threshold.
func (l *Logger) Log(level LogLevel, message string) {
	if level < l.minLevel {
		return
	}

	l.mu.Lock()
	defer l.mu.Unlock()

	prefix := levelPrefix(level)
	timestamp := time.Now().Format("2006-01-02 15:04:05")
	fmt.Fprintf(l.output, "[%s] %s %s\n", timestamp, prefix, message)
}

// Logf writes a formatted log message.
func (l *Logger) Logf(level LogLevel, format string, args ...interface{}) {
	l.Log(level, fmt.Sprintf(format, args...))
}

// LogError logs an error with file and line number information.
func (l *Logger) LogError(err error, context string) {
	if err == nil {
		return
	}

	_, file, line, ok := runtime.Caller(1)
	location := "unknown"
	if ok {
		location = fmt.Sprintf("%s:%d", file, line)
	}

	l.Logf(LevelError, "%s: %v (at %s)", context, err, location)
}

// LogFatal logs an error and exits the application.
func (l *Logger) LogFatal(err error, context string) {
	l.LogError(err, context)
	os.Exit(1)
}

// Timer starts a performance timer and returns a function that logs the elapsed time.
// Usage: defer logger.Timer("operation-name")()
func (l *Logger) Timer(operation string) func() {
	start := time.Now()
	l.Logf(LevelDebug, "starting %s", operation)
	return func() {
		elapsed := time.Since(start)
		l.Logf(LevelInfo, "completed %s in %v", operation, elapsed)
	}
}

// SetLevel changes the minimum log level.
func (l *Logger) SetLevel(level LogLevel) {
	l.mu.Lock()
	defer l.mu.Unlock()
	l.minLevel = level
}

// LogCommand logs a command execution.
func (l *Logger) LogCommand(command string, args []string) {
	l.Logf(LevelInfo, "executing command=%s args=%v", command, args)
}

// Log writes to the default logger.
func Log(level LogLevel, message string) {
	DefaultLogger.Log(level, message)
}

// Logf writes a formatted message to the default logger.
func Logf(level LogLevel, format string, args ...interface{}) {
	DefaultLogger.Logf(level, format, args...)
}

// LogError logs an error to the default logger.
func LogError(err error, context string) {
	DefaultLogger.LogError(err, context)
}

// Timer returns a performance timer using the default logger.
func Timer(operation string) func() {
	return DefaultLogger.Timer(operation)
}

func levelPrefix(level LogLevel) string {
	switch level {
	case LevelDebug:
		return "DEBUG"
	case LevelInfo:
		return "INFO "
	case LevelWarn:
		return "WARN "
	case LevelError:
		return "ERROR"
	default:
		return "?????"
	}
}
GOFILE

git add .
git commit -m "add performance timer logging"

# Now go back to main and create the hotfix branch with simple logging
git checkout main
git checkout -b hotfix/quick-logging

# The hotfix branch has its own simple logging approach
cat > logging/logger.go << 'GOFILE'
package logging

import (
	"fmt"
	"os"
	"time"
)

// LogLevel defines the severity of a log message.
type LogLevel int

const (
	LevelDebug LogLevel = iota
	LevelInfo
	LevelWarn
	LevelError
)

// currentLevel is the global minimum log level.
var currentLevel = LevelInfo

// SetGlobalLevel sets the minimum log level for all output.
func SetGlobalLevel(level LogLevel) {
	currentLevel = level
}

// Log writes a log message to stdout with a timestamp.
func Log(level LogLevel, message string) {
	if level < currentLevel {
		return
	}
	prefix := levelPrefix(level)
	timestamp := time.Now().Format("2006-01-02 15:04:05")
	fmt.Printf("[%s] %s %s\n", timestamp, prefix, message)
}

// Info logs an info-level message.
func Info(message string) {
	Log(LevelInfo, message)
}

// Warn logs a warning-level message.
func Warn(message string) {
	Log(LevelWarn, message)
}

// Error logs an error-level message.
func Error(message string) {
	Log(LevelError, message)
}

// Fatal logs an error and exits.
func Fatal(message string) {
	Log(LevelError, "FATAL: "+message)
	os.Exit(1)
}

func levelPrefix(level LogLevel) string {
	switch level {
	case LevelDebug:
		return "DEBUG"
	case LevelInfo:
		return "INFO "
	case LevelWarn:
		return "WARN "
	case LevelError:
		return "ERROR"
	default:
		return "?????"
	}
}
GOFILE

git add .
git commit -m "add simple convenience logging functions for hotfix"

# Now cherry-pick the error logging commit from feature/logging
git cherry-pick "$ERROR_LOGGING_COMMIT" || true

echo ""
echo "=============================================="
echo "  Setup Complete!"
echo "=============================================="
echo ""
echo "A cherry-pick conflict has been created in: logging/logger.go"
echo ""
echo "Situation:"
echo "  - Branch 'feature/logging' has 4 progressive commits building a"
echo "    full structured logger (Logger struct, Logf, LogError, Timer)"
echo "  - Branch 'hotfix/quick-logging' has its own simple logging"
echo "    (package-level functions: Info, Warn, Error, Fatal)"
echo "  - You cherry-picked the 'error logging' commit (commit 3)"
echo "    from feature/logging into hotfix/quick-logging"
echo ""
echo "The cherry-picked commit assumes the Logger struct and Logf method"
echo "already exist (from commits 1 and 2), but they don't exist on"
echo "the hotfix branch."
echo ""
echo "Cherry-pick commit: $ERROR_LOGGING_COMMIT"
echo ""
echo "Next steps:"
echo "  1. Open this directory in GoLand:"
echo "     $WORKSPACE"
echo "  2. Follow the exercise README at:"
echo "     $SCRIPT_DIR/README.md"
echo ""
