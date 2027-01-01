-- 6502 assembly for the NES, in the ca65 dialect.
--
-- A .s or .inc file counts as ca65 only if a folder above it holds .asm-lsp.toml,
-- so assembly for other machines keeps the normal 'asm' type.
-- The language server (asm_lsp) is set up in lsp.lua.

local function in_ca65_project(path)
  if vim.fs.root(path, '.asm-lsp.toml') then return 'ca65' end
end

return {
  {
    'MatthiasQuintern/vim-ca65', -- colors, and :help for each instruction (:help lda)
    ft = 'ca65',
    init = function()
      vim.filetype.add({
        extension = { s65 = 'ca65', h65 = 'ca65' },
        pattern = {
          ['.*%.s'] = { in_ca65_project, { priority = 10 } },
          ['.*%.inc'] = { in_ca65_project, { priority = 10 } },
        },
      })
      vim.api.nvim_create_autocmd('FileType', {
        pattern = 'ca65',
        group = vim.api.nvim_create_augroup('ca65', { clear = true }),
        callback = function()
          vim.opt_local.commentstring = '; %s'
          vim.opt_local.expandtab = true
          vim.opt_local.shiftwidth = 4
          vim.opt_local.softtabstop = 4
        end,
      })
    end,
  },
}
