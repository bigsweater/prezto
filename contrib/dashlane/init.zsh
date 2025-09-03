# Prezto Dashlane module
# Provides integration with Dashlane CLI for secrets management in the shell.
#
# Usage: Add this module to your Prezto config. It will ensure Dashlane CLI is installed and export secrets as env vars.

# Check if Dashlane CLI (dcli) is installed
if ! command -v dcli &>/dev/null; then
  echo "[prezto-dashlane] Dashlane CLI (dcli) not found."
  read -q "REPLY?Would you like to install Dashlane CLI using Homebrew? [y/N] "
  echo
  if [[ $REPLY =~ ^[Yy]$ ]]; then
    if ! command -v brew &>/dev/null; then
      echo "[prezto-dashlane] Homebrew not found. Please install Homebrew and Dashlane CLI manually: https://cli.dashlane.com/"
      return 1
    fi
    echo "[prezto-dashlane] Running: brew tap dashlane/tap && brew install dashlane/tap/dashlane-cli"
    brew tap dashlane/tap
    brew install dashlane/tap/dashlane-cli
  else
    echo "[prezto-dashlane] Skipping Dashlane CLI installation."
    return 1
  fi
fi

# If dcli is still not available, return early (do not export env vars)
if ! command -v dcli &>/dev/null; then
  return 0
fi

# Use ~/.secrets file for environment variables
SECRETS_FILE="$HOME/.secrets"
if [[ -f "$SECRETS_FILE" ]]; then
  # Source the .secrets file, exporting all variables
  set -a
  source "$SECRETS_FILE"
  set +a
else
  echo "[prezto-dashlane] No ~/.secrets file found."
  read -q "REPLY?Would you like to create ~/.secrets? [y/N] "
  echo
  if [[ $REPLY =~ ^[Yy]$ ]]; then
    touch "$SECRETS_FILE"
    chmod 600 "$SECRETS_FILE"
    echo "# Add KEY=VALUE lines here, e.g.:" >> "$SECRETS_FILE"
    echo "# GEMINI_CLI_KEY=your_key_here" >> "$SECRETS_FILE"
    echo "[prezto-dashlane] Created ~/.secrets with owner-only permissions."
  else
    echo "[prezto-dashlane] Not creating ~/.secrets. Exiting."
    return 0
  fi
fi
