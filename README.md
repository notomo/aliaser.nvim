# aliaser.nvim

A plugin to put command/function without mapping.
Mainly use as a finder plugin's source.

## Requirements

- Neovim (uses `vim.list_extend` and `vim.startswith`)

## Installation

No `setup()` and no user commands: the plugin is a Lua API.

```lua
-- lazy.nvim
{ "notomo/aliaser.nvim" }
```

## Notes

- aliaser.list() walks the module table with pairs(), so the order of the
  returned aliases is unspecified. Do not index the result, filter it by
  {name} instead.
- Only function values of the module table are collected. A nested table is not
  walked.
- The module has to be loadable by require(). Any error raised by require()
  is propagated to the caller.
- {file_path} is nil when the function has no Lua source file, for example a
  C function.
- {start_row} is the line the function was defined on, as reported by
  debug.getinfo().
- alias.call is the function value itself, so it is called as alias.call(...).
- aliaser.to_string() builds a require("module").name(nil, ...) expression with
  one nil per declared parameter, so the result is a template to edit.
- The plugin defines no user commands and no setup() function. It is a Lua API.

## Example

### ./lua/aliaser/test/example.lua

```lua
local M = {}

function M.clear_messages()
  vim.cmd.message("clear")
end

return M
```

### usage

```lua
local aliaser = require("aliaser")

local alias = aliaser.list({ "aliaser.test.example" })[1]
alias.call()
```