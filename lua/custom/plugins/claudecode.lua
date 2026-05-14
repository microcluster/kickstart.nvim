---@module 'lazy'
---@type LazySpec
return {
  -- ---------------------------------------------------------------------------
  -- Claude Code: integrazione AI nel workflow di sviluppo.
  -- Disabilitato nella window think (CLAUDECODE=0) per evitare conflitti
  -- di porta con l'istanza Neovim della window code.
  -- ---------------------------------------------------------------------------
  {
    'coder/claudecode.nvim',
    enabled = vim.env.CLAUDECODE ~= '0',
    dependencies = { 'folke/snacks.nvim' },
    opts = {
      port_range = { min = 27685, max = 27695 },
    },
    config = true,
  },
}
