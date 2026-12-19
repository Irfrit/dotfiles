return {
  {
    "krady21/compiler-explorer.nvim",
    cmd = {
      "CECompile",
      "CECompileLive",
      "CEFormat",
      "CEAddLibrary",
      "CELoadExample",
      "CEOpenWebsite",
      "CEDeleteCache",
      "CEShowTooltip",
      "CEGotoLabel",
    },
    keys = {
      { "<leader>ce", "<cmd>CECompile<cr>", mode = { "n", "v" }, desc = "Compiler Explorer: Compile" },
      { "<leader>cE", "<cmd>CECompileLive<cr>", mode = { "n", "v" }, desc = "Compiler Explorer: Compile Live" },
      { "<leader>cw", "<cmd>CEOpenWebsite<cr>", desc = "Compiler Explorer: Open Website" },
    },
    opts = {
      url = "https://godbolt.org",
      infer_lang = true,
      line_match = {
        highlight = true,
        jump = true,
      },
      open_qflist = true,
      split = "vsplit",
    },
  },
}
