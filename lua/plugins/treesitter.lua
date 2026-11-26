return {
  "nvim-treesitter/nvim-treesitter",
  branch = "main",
  lazy = false,            -- main branch doesn't support lazy-loading
  build = ":TSUpdate",
  config = function()
    local ts = require("nvim-treesitter")

    -- replaces ensure_installed
    ts.install({
      "lua", "c", "cpp", "vim", "vimdoc", "query", "bash",
      "python", "javascript", "html", "css", "go", "terraform",
    })

    vim.api.nvim_create_autocmd("FileType", {
      callback = function(args)
        local lang = vim.treesitter.language.get_lang(args.match)
        if not lang then return end

        -- replaces auto_install: install a missing parser if one exists
        if not vim.tbl_contains(ts.get_installed(), lang)
          and vim.tbl_contains(ts.get_available(), lang) then
          ts.install(lang)   -- async; reopen the file (:e) after it finishes
          return
        end

        -- replaces highlight = { enable = true }
        if pcall(vim.treesitter.start, args.buf, lang) then
          -- replaces indent = { enable = true }
          vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end
      end,
    })
  end,
}
