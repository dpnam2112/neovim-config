return {
  "catppuccin/nvim",
  name = "catppuccin",
  priority = 1000,
  config = function()
    require("catppuccin").setup({
      background = {      -- :h background
        light = "latte",
        dark = "macchiato",
      },
      transparent_background = true,
      custom_highlights = {
        NormalFloat = { bg = "none" },
        -- TelescopeBorder = { bg = "none" }.
        FzfLuaBorder = { bg = "none" },
        FzfLuaTitle = { bg = "none" },
      },
      show_end_of_buffer = false,
      term_colors = true,
      dim_inactive = {
        enabled = false,
        shade = "dark",
        percentage = 0.15,
      },
      styles = {
        comments = { "italic" },
        conditionals = { "italic" },
        loops = {},
        functions = { "bold" },
        keywords = { "italic" },
        strings = {},
        variables = {},
        numbers = {},
        booleans = { "bold" },
        properties = {},
        types = { "italic", "bold" },
        operators = {},
      },
      integrations = {
        cmp = true,
        gitsigns = true,
        nvimtree = true,
        treesitter = true,
        notify = true,
        mini = true,
        fzf = true
      },
    })
    vim.cmd.colorscheme("catppuccin")
  end,
}
