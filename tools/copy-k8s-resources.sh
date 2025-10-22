#!/bin/bash

if [ -z "$1" ]; then
  echo "Usage: $0 <path_to_gke-ai-workshop_directory> [project_id_to_replace]"
  echo "Example: $0 \$HOME/gke-ai-workshop"
  echo "Example with project ID replacement: $0 \$HOME/gke-ai-workshop my-gcp-project-123"
  exit 1
fi

SOURCE_BASE_PATH="$1"
PROJECT_ID_TO_REPLACE="$2"

SOURCE_MANIFESTS_DIR="${SOURCE_BASE_PATH}/kubernetes-manifests"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
TARGET_MANIFESTS_DIR="${SCRIPT_DIR}/../kubernetes-manifests"

if [ ! -d "$SOURCE_MANIFESTS_DIR" ]; then
  echo "Error: Source directory not found: $SOURCE_MANIFESTS_DIR"
  exit 1
fi

echo "Removing existing ${TARGET_MANIFESTS_DIR} (if any)..."
rm -rf "$TARGET_MANIFESTS_DIR"

echo "Copying .yaml files from ${SOURCE_MANIFESTS_DIR} to ${TARGET_MANIFESTS_DIR} (preserving subdirectory structure)..."
mkdir -p "$TARGET_MANIFESTS_DIR"

find "$SOURCE_MANIFESTS_DIR" -type f -name "*.yaml" -print0 | while IFS= read -r -d $'\0' file; do
  relative_path="${file#$SOURCE_MANIFESTS_DIR/}"
  target_file_path="${TARGET_MANIFESTS_DIR}/${relative_path}"
  mkdir -p "$(dirname "$target_file_path")"
  cp "$file" "$target_file_path"
  
  if [ -n "$PROJECT_ID_TO_REPLACE" ]; then
    echo "  Replacing '$PROJECT_ID_TO_REPLACE' with 'YOUR_PROJECT_ID' in $target_file_path"
    ESCAPED_PROJECT_ID=$(printf '%s\n' "$PROJECT_ID_TO_REPLACE" | sed -e 's/[\/&@]/\\&/g')
    sed -i "s@$ESCAPED_PROJECT_ID@YOUR_PROJECT_ID@g" "$target_file_path"
  fi
done

echo "Copy complete."
if [ -n "$PROJECT_ID_TO_REPLACE" ]; then
  echo "All occurrences of '$PROJECT_ID_TO_REPLACE' have been replaced with 'YOUR_PROJECT_ID' in the copied files."
fi
