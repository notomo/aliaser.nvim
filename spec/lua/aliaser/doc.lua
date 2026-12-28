local util = require("genvdoc.util")
local plugin_name = vim.env.PLUGIN_NAME
local full_plugin_name = plugin_name .. ".nvim"

local example_target
local example_target_path = "./lua/aliaser/test/example.lua"
do
  local f = io.open(example_target_path, "r")
  assert(f)
  example_target = f:read("a")
end

local example_path = ("./spec/lua/%s/example.lua"):format(plugin_name)

local notes_text = [[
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
- The plugin defines no user commands and no setup() function. It is a Lua API.]]

require("genvdoc").generate(full_plugin_name, {
  source = { patterns = { ("lua/%s/init.lua"):format(plugin_name) } },
  chapters = {
    {
      name = function(group)
        return "Lua module: " .. group
      end,
      group = function(node)
        if node.declaration == nil or node.declaration.type ~= "function" then
          return nil
        end
        return node.declaration.module
      end,
    },
    {
      name = "STRUCTURE",
      group = function(node)
        if node.declaration == nil or node.declaration.type ~= "class" then
          return nil
        end
        return "STRUCTURE"
      end,
    },
    {
      name = "NOTES",
      body = function()
        return notes_text
      end,
    },
    {
      name = "EXAMPLES",
      body = function()
        local target = util.help_code_block_from_file(example_target_path, { language = "lua" })
        local usage = util.help_code_block_from_file(example_path, { language = "lua" })
        return ([[
%s:
%s

usage:
%s]]):format(example_target_path, target, usage)
      end,
    },
  },
})

local gen_readme = function()
  local exmaple = util.read_all(example_path)

  local content = ([[
# %s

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

%s

## Example

### %s

```lua
%s```

### usage

```lua
%s```]]):format(
    full_plugin_name,
    notes_text,
    example_target_path,
    example_target,
    exmaple
  )

  util.write("README.md", content)
end
gen_readme()
