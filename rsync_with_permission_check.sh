#!/bin/bash

set -uo pipefail

if [ $# -ne 2 ]; then
    echo "Usage: $0 <source_directory> <target_directory>" >&2
    exit 1
fi

source_dir="$1"
target_dir="$2"

if [ ! -d "$source_dir" ]; then
    echo "Error: Source directory '$source_dir' does not exist or is not a directory" >&2
    exit 1
fi

if [ ! -d "$target_dir" ]; then
    echo "Error: Target directory '$target_dir' does not exist or is not a directory" >&2
    exit 1
fi

permission_log="permission_errors.log"
rsync_log="rsync_output.log"

> "$permission_log"
> "$rsync_log"

has_errors=false

check_file_permissions() {
    local path="$1"
    local is_dir="$2"
    
    local can_read=false
    local can_write=false
    
    if [ "$is_dir" = true ]; then
        if [ -x "$path" ]; then
            can_read=true
        fi
        if [ -w "$path" ]; then
            can_write=true
        fi
    else
        if [ -r "$path" ]; then
            can_read=true
        fi
        if [ -w "$path" ]; then
            can_write=true
        fi
    fi
    
    if [ "$can_read" = false ] || [ "$can_write" = false ]; then
        has_errors=true
        if [ "$can_read" = false ] && [ "$can_write" = false ]; then
            echo "$path: missing read, missing write" >> "$permission_log"
        elif [ "$can_read" = false ]; then
            echo "$path: missing read" >> "$permission_log"
        else
            echo "$path: missing write" >> "$permission_log"
        fi
    fi
}

echo "Checking permissions for source directory: $source_dir"
while IFS= read -r -d '' path; do
    if [ -d "$path" ]; then
        check_file_permissions "$path" true
    else
        check_file_permissions "$path" false
    fi
done < <(find "$source_dir" -print0)

echo "Checking permissions for target directory: $target_dir"
check_file_permissions "$target_dir" true

if [ "$has_errors" = true ]; then
    echo "Permission check failed. See $permission_log for details." >&2
    exit 1
fi

echo "All permission checks passed. Running rsync..."
rsync -avP --remove-source-files "$source_dir" "$target_dir" > "$rsync_log" 2>&1
echo "Rsync completed. Output logged to $rsync_log"

