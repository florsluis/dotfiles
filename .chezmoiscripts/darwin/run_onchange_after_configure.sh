#!/bin/bash
# The get.chezmoi.io installer leaves a copy here; Homebrew's is the one kept up to date.
rm -f "$HOME/bin/chezmoi"
rmdir "$HOME/bin" 2>/dev/null || true
