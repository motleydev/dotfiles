#!/usr/bin/env bash
# Make all scripts executable

find scripts -name "*.sh" -type f -exec chmod +x {} \;
find shell/zsh/functions -type f -exec chmod +x {} \;

echo "✅ All scripts are now executable"
