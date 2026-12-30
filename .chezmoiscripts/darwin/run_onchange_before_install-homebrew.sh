#!/bin/bash
set -euo pipefail

# Homebrew's installer also installs the Xcode Command Line Tools.
[ -x /opt/homebrew/bin/brew ] ||
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
