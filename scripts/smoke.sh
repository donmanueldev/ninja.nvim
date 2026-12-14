#!/usr/bin/env bash
# Starts Neovim headless, opens one file per stack and fails on any startup or plugin error.
set -euo pipefail

workdir=$(mktemp -d)
trap 'rm -rf "$workdir"' EXIT
cd "$workdir"
touch a.lua a.ts a.php a.go a.rs a.sql a.md Dockerfile

out=$(nvim --headless \
  -c 'lua for _, f in ipairs({ "a.lua", "a.ts", "a.php", "a.go", "a.rs", "a.sql", "a.md", "Dockerfile" }) do vim.cmd.edit(f) end' \
  -c 'lua vim.defer_fn(function() io.stdout:write(vim.api.nvim_exec2("messages", { output = true }).output) vim.cmd("qa!") end, 3000)' \
  2>&1)

if grep -qE 'E[0-9]+:|[Ee]rror|stack traceback' <<<"$out"; then
  echo "$out"
  exit 1
fi
echo "smoke: ok"
