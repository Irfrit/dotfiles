return {
  {
    "kiyoon/jupynium.nvim",
    build = "pip3 install --user .",
    dependencies = {
      "rcarriga/nvim-notify",
      "stevearc/dressing.nvim",
    },
    ft = { "python" },
    config = function()
      require("jupynium").setup({
        python_host = vim.g.python3_host_prog or "python3",
        default_notebook_URL = "localhost:8888/nbclassic",

        auto_attach_to_server = {
          enable = true,
          file_pattern = { "*.ju.py", "*.md" },
        },

        auto_start_sync = {
          enable = false,
          file_pattern = { "*.ju.py" },
        },

        auto_download_ipynb = true,
      })
    end,
  },
}
