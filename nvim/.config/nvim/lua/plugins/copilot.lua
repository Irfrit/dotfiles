return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        copilot = {
          root_dir = function(bufnr, on_dir)
            local bufname = vim.api.nvim_buf_get_name(bufnr)
            local raw = bufname ~= "" and vim.fn.fnamemodify(bufname, ":p") or vim.fn.getcwd()
            local path = vim.fs.normalize(raw)
            local path_real = vim.uv.fs_realpath(raw)

            local blocked = vim.fs.normalize(vim.fn.expand("~/Projects/whitebox"))
            local blocked_real = vim.uv.fs_realpath(blocked)

            local function is_blocked(p)
              if not p then
                return false
              end
              return p == blocked
                or vim.startswith(p, blocked .. "/")
                or (blocked_real ~= nil and (p == blocked_real or vim.startswith(p, blocked_real .. "/")))
            end

            if is_blocked(path) or is_blocked(path_real) then
              return
            end

            on_dir(vim.fs.root(bufnr, { ".git" }) or vim.fn.getcwd())
          end,
        },
      },
    },
  },
}
