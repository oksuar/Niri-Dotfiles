return {
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = "default",
    },
  },
  {
    "nvim-lualine/lualine.nvim",
    opts = function(_, opts)
      local transparent = {
        normal = {
          a = { bg = "NONE", fg = "NONE", gui = "bold" },
          b = { bg = "NONE", fg = "NONE" },
          c = { bg = "NONE", fg = "NONE" },
        },
        insert = {
          a = { bg = "NONE", fg = "NONE", gui = "bold" },
          b = { bg = "NONE", fg = "NONE" },
          c = { bg = "NONE", fg = "NONE" },
        },
        visual = {
          a = { bg = "NONE", fg = "NONE", gui = "bold" },
          b = { bg = "NONE", fg = "NONE" },
          c = { bg = "NONE", fg = "NONE" },
        },
        replace = {
          a = { bg = "NONE", fg = "NONE", gui = "bold" },
          b = { bg = "NONE", fg = "NONE" },
          c = { bg = "NONE", fg = "NONE" },
        },
        command = {
          a = { bg = "NONE", fg = "NONE", gui = "bold" },
          b = { bg = "NONE", fg = "NONE" },
          c = { bg = "NONE", fg = "NONE" },
        },
        inactive = {
          a = { bg = "NONE", fg = "NONE" },
          b = { bg = "NONE", fg = "NONE" },
          c = { bg = "NONE", fg = "NONE" },
        },
      }
      opts.options = opts.options or {}
      opts.options.theme = transparent
    end,
  },
}
