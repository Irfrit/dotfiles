return {
  -- Disable OmniSharp from LazyVim's lang.dotnet extra and enable nvim-lspconfig's roslyn_ls
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        omnisharp = { enabled = false },
        roslyn_ls = { enabled = true },
      },
    },
  },

  -- Easy .NET workflow: solution explorer, test runner, NuGet UI, build/run pickers
  {
    "GustavEikaas/easy-dotnet.nvim",
    ft = { "cs", "fs", "vb", "csproj", "fsproj", "sln", "slnx" },
    cmd = "Dotnet",
    dependencies = { "nvim-lua/plenary.nvim" },
    config = function()
      local dotnet_tools = vim.fn.expand("~/.dotnet/tools")
      if not string.find(vim.env.PATH or "", dotnet_tools, 1, true) then
        vim.env.PATH = dotnet_tools .. ":" .. (vim.env.PATH or "")
      end
      require("easy-dotnet").setup({
        lsp = { enabled = false }, -- roslyn_ls handles LSP
      })
    end,
  },
}
