return {
  -- 1. Molten: Jupyter Kernel runner
  {
    "benlubas/molten-nvim",
    version = "^1.0.0", -- Pin to <2.0.0 to avoid breaking API changes
    dependencies = { "3rd/image.nvim" },
    build = ":UpdateRemotePlugins",
    init = function()
      -- Official Molten + image.nvim non-overlapping layout:
      -- render images in the cell's floating output window and pad virtual lines below it
      vim.g.molten_image_provider = "image.nvim"
      vim.g.molten_auto_image_popup = false
      vim.g.molten_image_location = "float"

      -- Jump straight into the output window on the first \os press
      vim.g.molten_enter_output_behavior = "open_and_enter"

      -- Auto-open output when cursor is in a cell, pad buffer so it NEVER covers cells below,
      -- and hide automatically when moving to another cell
      vim.g.molten_output_win_max_height = 24
      vim.g.molten_auto_open_output = true
      vim.g.molten_output_virt_lines = true
      vim.g.molten_wrap_output = true
      vim.g.molten_virt_text_output = false
      vim.g.molten_virt_lines_off_by_1 = true
    end,
    keys = {
      -- Auto-init kernel: reads `name: <kernel>` from jupytext YAML header, else venv/python3
      {
        "<localleader>ip",
        function()
          local ok_run, running = pcall(vim.fn.MoltenRunningKernels)
          if ok_run and type(running) == "table" and #running > 0 then
            vim.notify("Molten: already connected to " .. running[1], vim.log.levels.INFO)
            return
          end

          local ok_avail, kernels = pcall(vim.fn.MoltenAvailableKernels)
          local avail = (ok_avail and type(kernels) == "table") and kernels or {}

          -- 1. Check jupytext YAML frontmatter for kernelspec name (e.g., `name: med-lab`)
          for l = 1, math.min(25, vim.fn.line("$")) do
            local kname = vim.fn.getline(l):match("^%s*name:%s*([%w_%-]+)%s*$")
            if kname and vim.tbl_contains(avail, kname) then
              vim.cmd(("MoltenInit %s"):format(kname))
              return
            end
          end

          -- 2. Fallback to VIRTUAL_ENV / python3
          local venv = os.getenv("VIRTUAL_ENV") or os.getenv("CONDA_PREFIX")
          if venv ~= nil then
            local name = string.match(venv, "/.+/(.+)")
            if name == ".venv" or name == "venv" then
              name = vim.fn.fnamemodify(vim.fn.getcwd(), ":t")
            end
            if vim.tbl_contains(avail, name) then
              vim.cmd(("MoltenInit %s"):format(name))
              return
            end
          end
          vim.cmd("MoltenInit python3")
        end,
        desc = "Molten: Auto-init kernel from notebook header or python3",
        silent = true,
      },
      -- Common execution and navigation keybinds
      { "<localleader>mi", ":MoltenInit<CR>", desc = "Molten: Init kernel selection", silent = true },
      { "<localleader>e", ":MoltenEvaluateOperator<CR>", desc = "Molten: Evaluate operator", silent = true },
      { "<localleader>l", ":MoltenEvaluateLine<CR>", desc = "Molten: Evaluate line", silent = true },
      {
        "<localleader>rr",
        function()
          -- Find fenced code blocks in markdown/quarto or '# %%' cells in python
          -- (Calling MoltenEvaluateRange directly works both for new cells and re-running edited cells)
          local cur_line = vim.fn.line(".")
          local total_lines = vim.fn.line("$")

          if vim.bo.filetype == "markdown" or vim.bo.filetype == "quarto" then
            local in_fence = false
            local fence_start = nil

            for l = 1, total_lines do
              local line = vim.fn.getline(l)
              if not in_fence then
                if line:match("^%s*```") then
                  in_fence = true
                  fence_start = l
                end
              elseif line:match("^%s*```%s*$") then
                if cur_line >= fence_start and cur_line <= l then
                  if fence_start + 1 <= l - 1 then
                    vim.fn.MoltenEvaluateRange(fence_start + 1, l - 1)
                  end
                  return
                end
                in_fence = false
                fence_start = nil
              end
            end

            vim.notify("Move cursor inside a code block to run it", vim.log.levels.INFO)
            return
          end

          local start_line = 1
          for l = cur_line, 1, -1 do
            if vim.fn.getline(l):match("^#%s*%%%%") then
              start_line = l
              break
            end
          end

          local end_line = total_lines
          for l = cur_line + 1, total_lines do
            if vim.fn.getline(l):match("^#%s*%%%%") then
              end_line = l - 1
              break
            end
          end

          if start_line <= end_line then
            vim.fn.MoltenEvaluateRange(start_line, end_line)
          end
        end,
        desc = "Molten: Run or re-eval cell",
        silent = true,
      },
      {
        "<localleader>ra",
        function()
          -- Ensure exactly one kernel is initialized before queuing cells (no per-cell popup!)
          local ok_run, running = pcall(vim.fn.MoltenRunningKernels)
          local kernel_id = (ok_run and type(running) == "table" and running[1]) or nil
          if not kernel_id then
            local ok_avail, kernels = pcall(vim.fn.MoltenAvailableKernels)
            local avail = (ok_avail and type(kernels) == "table") and kernels or {}
            for l = 1, math.min(25, vim.fn.line("$")) do
              local kname = vim.fn.getline(l):match("^%s*name:%s*([%w_%-]+)%s*$")
              if kname and vim.tbl_contains(avail, kname) then
                kernel_id = kname
                break
              end
            end
            kernel_id = kernel_id or "python3"
            vim.cmd(("MoltenInit %s"):format(kernel_id))
          end

          local total_lines = vim.fn.line("$")
          local ran = 0
          if vim.bo.filetype == "markdown" or vim.bo.filetype == "quarto" then
            local in_fence = false
            local fence_start = nil
            for l = 1, total_lines do
              local line = vim.fn.getline(l)
              if not in_fence then
                if line:match("^%s*```%s*python") or line:match("^%s*```%s*{python}") then
                  in_fence = true
                  fence_start = l
                end
              elseif line:match("^%s*```%s*$") then
                if fence_start + 1 <= l - 1 then
                  vim.fn.MoltenEvaluateRange(fence_start + 1, l - 1)
                  ran = ran + 1
                end
                in_fence = false
                fence_start = nil
              end
            end
          else
            vim.cmd("MoltenReevaluateAll")
            return
          end
          vim.notify(("Molten (%s): queued %d code cells"):format(kernel_id, ran), vim.log.levels.INFO)
        end,
        desc = "Molten: Run all code cells",
        silent = true,
      },
      { "<localleader>r", ":<C-u>MoltenEvaluateVisual<CR>gv", mode = "v", desc = "Molten: Eval visual", silent = true },
      { "<localleader>os", ":noautocmd MoltenEnterOutput<CR>", desc = "Molten: Show/enter output", silent = true },
      { "<localleader>oh", ":MoltenHideOutput<CR>", desc = "Molten: Hide output", silent = true },
      { "<localleader>op", ":MoltenImagePopup<CR>", desc = "Molten: Open plot in image viewer", silent = true },
      { "<localleader>md", ":MoltenDelete<CR>", desc = "Molten: Delete cell", silent = true },
      { "<localleader>mx", ":MoltenExportOutput<CR>", desc = "Molten: Export output to .ipynb", silent = true },
      { "<localleader>ms", ":MoltenInterrupt<CR>", desc = "Molten: Interrupt Kernel", silent = true },
      { "<localleader>mR", ":MoltenRestart<CR>", desc = "Molten: Restart Kernel", silent = true },
    },
  },

  -- 2. image.nvim: Image rendering configured strictly as recommended
  {
    "3rd/image.nvim",
    build = false, -- use system ImageMagick CLI without compiling luarocks
    opts = {
      backend = "kitty", -- Ghostty and Kitty both support the Kitty Graphics Protocol
      processor = "magick_cli",
      max_width = 200, -- Essential: prevents terminal crashes from huge images
      max_height = 24, -- Essential: natural height limit recommended by author
      max_height_window_percentage = math.huge, -- Essential: allows Molten to size window correctly
      max_width_window_percentage = math.huge,
      window_overlap_clear_enabled = false, -- Disabled so which-key popup doesn't erase images!
      window_overlap_clear_ft_ignore = {
        "cmp_menu",
        "cmp_docs",
        "snacks_notif",
        "scrollview",
        "whichkey",
        "WhichKey",
        "",
      },
    },
  },

  -- 3. jupytext.nvim: Transparent .ipynb file handling

  {
    "GCBallesteros/jupytext.nvim",
    opts = {
      style = "markdown",
      output_extension = "md",
      force_ft = "markdown",
    },
  },

  -- 4. otter.nvim: Python LSP autocompletion, hover & diagnostics inside markdown code blocks
  {
    "jmbuhr/otter.nvim",
    dependencies = {
      "nvim-treesitter/nvim-treesitter",
    },
    ft = { "markdown", "quarto" },
    opts = {
      verbose = {
        no_code_found = false,
      },
    },
    config = function(_, opts)
      local otter = require("otter")
      local keeper = require("otter.keeper")
      otter.setup(opts)

      local function activate_otter(buf)
        vim.schedule(function()
          if not vim.api.nvim_buf_is_valid(buf) then
            return
          end
          local ft = vim.bo[buf].filetype
          if ft ~= "markdown" and ft ~= "quarto" then
            return
          end
          local raft = keeper.rafts[buf]
          if raft and raft.buffers and raft.buffers["python"] then
            return
          end
          pcall(otter.activate, { "python" }, true, true)
        end)
      end

      -- Activate on every markdown/quarto buffer, and only attach retry autocmds to those buffers
      local group = vim.api.nvim_create_augroup("otter-activate", { clear = true })
      local function attach_otter(buf)
        activate_otter(buf)
        vim.api.nvim_create_autocmd({ "InsertLeave", "BufWritePost" }, {
          group = group,
          buffer = buf,
          callback = function(ev)
            activate_otter(ev.buf)
          end,
        })
      end

      -- Activate immediately on the first markdown/quarto buffer that triggered lazy-loading
      attach_otter(vim.api.nvim_get_current_buf())

      vim.api.nvim_create_autocmd("FileType", {
        pattern = { "markdown", "quarto" },
        group = group,
        callback = function(ev)
          attach_otter(ev.buf)
        end,
      })
    end,
  },

  -- 5. Disable noisy markdownlint-cli2 diagnostics on .ipynb notebook buffers
  {
    "mfussenegger/nvim-lint",
    optional = true,
    opts = {
      linters = {
        ["markdownlint-cli2"] = {
          condition = function(ctx)
            return not ctx.filename:match("%.ipynb$")
          end,
        },
      },
    },
  },

  -- 6. Ensure latex treesitter parser is installed for render-markdown.nvim math rendering
  {
    "nvim-treesitter/nvim-treesitter",
    opts = {
      ensure_installed = { "latex" },
    },
  },
}
