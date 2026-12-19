-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here
--
-- C++ compile and run
local function compile_and_run(compiler, flags, use_input)
  local source = vim.fn.expand("%:p")

  if source == "" then
    vim.notify("No file to compile", vim.log.levels.ERROR)
    return
  end

  if vim.bo.filetype ~= "cpp" then
    vim.notify("Current file is not C++", vim.log.levels.ERROR)
    return
  end

  -- Save current file
  vim.cmd("write")

  -- Put executable next to source file
  local output = vim.fn.fnamemodify(source, ":r") .. ".out"

  -- Optional input redirection
  local input = use_input and " < inp" or ""

  local command = string.format(
    "%s %s %s -o %s && %s%s",
    compiler,
    flags,
    vim.fn.shellescape(source),
    vim.fn.shellescape(output),
    vim.fn.shellescape(output),
    input
  )

  -- Open integrated terminal and execute
  vim.cmd("botright 12split | terminal " .. command)
end

-- F10: GCC + AddressSanitizer, input from inp
vim.keymap.set("n", "<F10>", function()
  compile_and_run("g++", "-fsanitize=address -std=c++23 -DONPC -O2", true)
end, { desc = "CP: GCC + ASan (inp)" })

-- F11: GCC + AddressSanitizer, interactive input
vim.keymap.set("n", "<F11>", function()
  compile_and_run("g++", "-fsanitize=address -std=c++23 -Wall -Wextra -Wshadow -DONPC -O2", false)
end, { desc = "CP: GCC + ASan (interactive)" })

-- F12: GCC + AddressSanitizer, input from inp
vim.keymap.set("n", "<F12>", function()
  compile_and_run("g++", "-fsanitize=address -std=c++23 -Wall -Wextra -Wshadow -DONPC -O2", true)
end, { desc = "CP: GCC + ASan + warnings (inp)" })

-- Alternative: Clang compiler (uncomment to use)

-- F10: Clang + AddressSanitizer + input file
-- vim.keymap.set("n", "<F10>", function()
--   compile_and_run(
--     "clang++",
--     "-fsanitize=address -std=c++23 -Wall -Wextra -Wshadow -DONPC -O2",
--     true
--   )
-- end, { desc = "C++ Compile and Run (Clang + inp)" })

-- F11: Clang + AddressSanitizer, interactive input
-- vim.keymap.set("n", "<F11>", function()
--   compile_and_run(
--     "clang++",
--     "-fsanitize=address -std=c++23 -Wall -Wextra -Wshadow -DONPC -O2",
--     false
--   )
-- end, { desc = "C++ Compile and Run (Clang)" })

-- F12: Clang + AddressSanitizer + input file
-- vim.keymap.set("n", "<F12>", function()
--   compile_and_run(
--     "clang++",
--     "-fsanitize=address -std=c++23 -Wall -Wextra -Wshadow -DONPC -O2",
--     true
--   )
-- end, { desc = "C++ Compile and Run (Clang + inp)" })
