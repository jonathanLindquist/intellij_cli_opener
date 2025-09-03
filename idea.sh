#!/bin/zsh

# IntelliJ launcher with logging and archiving
# Works only for directories containing a .git folder

# Check if a directory was provided
if [ -z "$1" ]; then
    echo "Error: Missing directory argument."
    echo "Usage: idea <directory>"
    exit 1
fi

# Resolve symlinks and get absolute path
target_dir=$(realpath "$1" 2>/dev/null)

if [ -z "$target_dir" ]; then
    echo "Error: Could not resolve path '$1'."
    exit 1
fi

# Ensure the directory exists
if [ ! -d "$target_dir" ]; then
    echo "Error: '$target_dir' is not a directory."
    exit 1
fi

# Ensure it contains a .git folder
if [ ! -d "$target_dir/.git" ]; then
    echo "Error: '$target_dir' does not contain a .git folder."
    exit 1
fi

# Logs directory inside the project
log_dir_name="idea_logs"
log_dir="$target_dir/$log_dir_name"

# Create logs directory only if it doesn't exist
if [ ! -d "$log_dir" ]; then
    mkdir "$log_dir" || {
        echo "Error: Failed to create logs directory at '$log_dir'."
        exit 1
    }
    echo "Created logs directory at '$log_dir'"
fi

# Ensure logs/ is in .gitignore
gitignore_file="$target_dir/.gitignore"
if [ -f "$gitignore_file" ]; then
    if ! grep -qx "$log_dir_name/" "$gitignore_file"; then
        echo "\n$log_dir_name/" >> "$gitignore_file"
        echo "Added '$log_dir_name/' to .gitignore"
    fi
else
    echo "$log_dir_name/" > "$gitignore_file"
    echo "Created .gitignore and added '$log_dir_name/'"
fi

# Enable nullglob so unmatched globs don't error
setopt nullglob

# Archive old logs grouped by date
archive_date=$(date +"%Y-%m-%d")
archive_dir="$log_dir/archive/$archive_date"
mkdir -p "$archive_dir"

# Move existing stdout/error logs into archive
moved_any=false
for f in "$log_dir"/idea_stdout_*.log "$log_dir"/idea_error_*.log; do
    if [ -f "$f" ]; then
        mv "$f" "$archive_dir/"
        moved_any=true
    fi
done
if [ "$moved_any" = true ]; then
    echo "Archived old logs into '$archive_dir'"
fi

# Cleanup archives older than 4 days
if [ -d "$log_dir/archive" ]; then
    old_archives=$(find "$log_dir/archive" -mindepth 1 -maxdepth 1 -type d -mtime +4)
    if [ -n "$old_archives" ]; then
        echo "Deleting archives older than 4 days:"
        echo "$old_archives"
        find "$log_dir/archive" -mindepth 1 -maxdepth 1 -type d -mtime +4 -exec rm -rf {} +
    fi
fi

# Timestamp for log filenames (YYYY-MM-DD_HH-MM-SS)
timestamp=$(date +"%Y-%m-%d_%H-%M-%S")

# Log file paths
stdout_log="$log_dir/idea_stdout_$timestamp.log"
stderr_log="$log_dir/idea_error_$timestamp.log"

# Run IntelliJ in background, redirecting logs
/Applications/IntelliJ\ IDEA.app/Contents/MacOS/idea "$target_dir" \
    > "$stdout_log" \
    2> "$stderr_log" &

# Notify user
echo "Launching IntelliJ for '$target_dir'... & cd'ing into it"
echo "Logs: $stdout_log, $stderr_log"

cd "$target_dir"
