#!/bin/bash

# Path setup
unset PROMPT_COMMAND
export PATH="$HOME/.local/share/mise/shims:$HOME/AppData/Local/mise/shims:$HOME/.local/bin:$PATH"

# Homebrew environment (Apple Silicon or Intel), the installer doesn't add it to shells
if [ -x /opt/homebrew/bin/brew ]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
elif [ -x /usr/local/bin/brew ]; then
  eval "$(/usr/local/bin/brew shellenv)"
fi

# Shared SSH agent with ~/.ssh keys
export SSH_AUTH_SOCK="${SSH_AUTH_SOCK:-$HOME/.ssh/agent.sock}"
if [ "$(ssh-add -q 2>/dev/null || echo $?)" = 2 ]; then
  mkdir -p ~/.ssh && rm -f "$SSH_AUTH_SOCK" && ssh-agent -a "$SSH_AUTH_SOCK" >/dev/null && ssh-add -q 2>/dev/null
fi

# Load .bashrc when running bash
if [ -n "$BASH_VERSION" ] && [ -f ~/.bashrc ]; then
  . ~/.bashrc
fi
