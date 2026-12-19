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
  local dir = vim.fn.fnamemodify(source, ":h")
  local output = vim.fn.fnamemodify(source, ":r") .. ".out"

  -- Optional input redirection (check next to source file first, then cwd)
  local input = ""
  if use_input then
    local local_inp = dir .. "/inp"
    local inp_path = vim.fn.filereadable(local_inp) == 1 and local_inp or "inp"
    input = " < " .. vim.fn.shellescape(inp_path)
  end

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

-- F10: GCC + ASan/UBSan, input from inp
vim.keymap.set("n", "<F10>", function()
  compile_and_run("g++", "-fsanitize=address,undefined -std=c++23 -DONPC -O2", true)
end, { desc = "CP: GCC + ASan/UBSan (inp)" })

-- F11: GCC + ASan/UBSan + warnings, interactive input
vim.keymap.set("n", "<F11>", function()
  compile_and_run("g++", "-fsanitize=address,undefined -std=c++23 -Wall -Wextra -Wshadow -DONPC -O2", false)
end, { desc = "CP: GCC + ASan/UBSan (interactive)" })

-- F12: GCC + ASan/UBSan + warnings, input from inp
vim.keymap.set("n", "<F12>", function()
  compile_and_run("g++", "-fsanitize=address,undefined -std=c++23 -Wall -Wextra -Wshadow -DONPC -O2", true)
end, { desc = "CP: GCC + ASan/UBSan + warnings (inp)" })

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
