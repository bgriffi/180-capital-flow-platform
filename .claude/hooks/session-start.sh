#!/bin/bash
set -euo pipefail

# Only run in remote (web) environments
if [ "${CLAUDE_CODE_REMOTE:-}" != "true" ]; then
  exit 0
fi

cd "${CLAUDE_PROJECT_DIR:-.}"

# Node / npm
if [ -f "package.json" ]; then
  echo "Installing npm dependencies..."
  npm install
fi

# Python / pip
if [ -f "requirements.txt" ]; then
  echo "Installing pip dependencies..."
  pip install -r requirements.txt
fi

if [ -f "requirements-dev.txt" ]; then
  pip install -r requirements-dev.txt
fi

# Python / Poetry
if [ -f "pyproject.toml" ] && command -v poetry &>/dev/null; then
  echo "Installing Poetry dependencies..."
  poetry install --no-interaction
elif [ -f "pyproject.toml" ] && [ -f "uv.lock" ] && command -v uv &>/dev/null; then
  echo "Installing uv dependencies..."
  uv sync
fi

# Go
if [ -f "go.mod" ]; then
  echo "Downloading Go modules..."
  go mod download
fi

# Ruby / Bundler
if [ -f "Gemfile" ] && command -v bundle &>/dev/null; then
  echo "Installing Bundler dependencies..."
  bundle install
fi

# Rust / Cargo
if [ -f "Cargo.toml" ] && command -v cargo &>/dev/null; then
  echo "Fetching Cargo dependencies..."
  cargo fetch
fi

echo "Session start complete."
