---@module 'lazy'
---@type LazySpec
return {
  {
    'mfussenegger/nvim-lint',
    event = { 'BufReadPost', 'BufWritePost', 'BufNewFile' },
    config = function()
      local lint = require 'lint'

      -- Associa ogni filetype al linter corrispondente
      lint.linters_by_ft = {
        php = { 'phpstan' },
        javascript = { 'eslint_d' },
        css = { 'stylelint' },
        python = { 'ruff' },
      }

      -- Esegui il linter automaticamente dopo il salvataggio
      -- e quando entri in un buffer già esistente
      vim.api.nvim_create_autocmd({ 'BufWritePost', 'BufReadPost' }, {
        callback = function() lint.try_lint() end,
      })
    end,
  },
}
