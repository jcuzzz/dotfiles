-- Markdown: rendered in the buffer, and previewed in the browser.
--
--   <leader>um   toggle in-buffer rendering
--   <leader>up   toggle the live browser preview

return {
  -- Headings, tables, checkboxes and code blocks drawn in place. The line
  -- under the cursor, and everything in insert mode, shows the raw text.
  {
    "MeanderingProgrammer/render-markdown.nvim",
    ft = "markdown",
    dependencies = {
      "nvim-treesitter/nvim-treesitter",
      { "nvim-tree/nvim-web-devicons", enabled = vim.g.have_nerd_font },
    },
    opts = {
      enabled = vim.g.have_nerd_font, -- the icons need one; <leader>um still works
      latex = { enabled = false }, -- needs an extra parser and converter
    },
    keys = {
      { "<leader>um", "<cmd>RenderMarkdown toggle<CR>", ft = "markdown", desc = "Toggle markdown rendering" },
    },
  },

  -- Opens the file in a browser tab that updates and scrolls as you type.
  -- The build step downloads a prebuilt server, so it needs no npm install.
  {
    "iamcco/markdown-preview.nvim",
    ft = "markdown",
    build = "./app/install.sh",
    keys = {
      { "<leader>up", "<cmd>MarkdownPreviewToggle<CR>", ft = "markdown", desc = "Toggle markdown preview (browser)" },
    },
  },
}
