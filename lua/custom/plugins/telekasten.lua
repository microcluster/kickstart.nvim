---@module 'lazy'
---@type LazySpec
return {
  {
    'renerocksai/telekasten.nvim',
    dependencies = { 'nvim-lua/plenary.nvim' },
    opts = {
      home = vim.fn.expand '~/notes',
      dailies = vim.fn.expand '~/notes/daily',
      templates = vim.fn.expand '~/notes/templates',
      extension = '.md',
      new_note_filename = 'title',
    },
    keys = {
      { '<leader>nf', '<cmd>Telekasten find_notes<CR>',    desc = '[N]ote: [F]ind' },
      { '<leader>nd', '<cmd>Telekasten goto_today<CR>',    desc = '[N]ote: [D]iario oggi' },
      { '<leader>ng', '<cmd>Telekasten search_notes<CR>',  desc = '[N]ote: [G]rep' },
      { '<leader>nl', '<cmd>Telekasten insert_link<CR>',   desc = '[N]ote: [L]ink' },
      { '<leader>nb', '<cmd>Telekasten show_backlinks<CR>', desc = '[N]ote: [B]acklinks' },
      { '<leader>nn', '<cmd>Telekasten new_note<CR>',      desc = '[N]ote: [N]uova' },
    },
  },
}
