#!/bin/zsh

# IntelliJ launcher with logging

# Check if a directory was provided
if [ -z "$1" ]; then
    echo "Error: Missing directory argument."
    echo "Usage: idea <directory>"
    return 1
fi

# Resolve symlinks and get absolute path
local target_dir
target_dir=$(realpath "$1" 2>/dev/null)

if [ -z "$target_dir" ]; then
    echo "Error: Could not resolve path '$1'."
    return 1
fi

# Ensure the directory exists
if [ ! -d "$target_dir" ]; then
    echo "Error: '$target_dir' is not a directory."
    return 1
fi

# Ensure it contains a .idea folder
if [ ! -d "$target_dir/.idea" ]; then
    echo "Error: '$target_dir' does not contain a .idea folder."
    return 1
fi

# Logs directory inside the project
local log_dir="$target_dir/logs"

# Create logs directory only if it doesn't exist
if [ ! -d "$log_dir" ]; then
    mkdir "$log_dir" || {
        echo "Error: Failed to create logs directory at '$log_dir'."
    }
fi

# Timestamp for log filenames (YYYY-MM-DD_HH-MM-SS)
local timestamp
timestamp=$(date +"%Y-%m-%d_%H-%M-%S")

# Log file paths
local stdout_log="$log_dir/stdout_$timestamp.log"
local stderr_log="$log_dir/error_$timestamp.log"

# Run IntelliJ in background, redirecting logs
/Applications/IntelliJ\ IDEA.app/Contents/MacOS/idea "$target_dir" \
    > "$stdout_log" \
    2> "$stderr_log" &

# Notify user
echo "Launching IntelliJ for '$target_dir'..."
echo "Logs: $stdout_log, $stderr_log"
