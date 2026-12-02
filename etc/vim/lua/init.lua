vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

require'barbar'.setup {
  auto_hide = 1,
  animation = false,
  icons = {
    filetype = {
      enabled = false,
    },
  },
}

require'gitsigns'.setup {
  signcolumn = false,
}

require'diffview'.setup {
  keymaps = {
    view = {
      {
        'n',
        'dp',
        function()
          local count = vim.v.count > 0 and vim.v.count or ''

          vim.cmd.normal { count .. 'dp', bang = true }

          local stage = require'diffview.vcs.rev'.RevType.STAGE

          for _, file in ipairs(require'diffview.lib'.get_current_view().cur_layout:files()) do
            if file.rev.type == stage and file:is_valid() and vim.bo[file.bufnr].modified then
              vim.api.nvim_buf_call(file.bufnr, vim.cmd.write)
            end
          end
        end,
      },
    },
  },
}

vim.g.rustaceanvim = {
  server = {
    default_settings = {
      ['rust-analyzer'] = {
        cargo = {
          buildScripts = {
            enable = true,
          },
        },
        checkOnSave = {
          enable = false,
        },
        diagnostics = {
          enable = false,
        },
      },
    },
  },
}

if vim.g.trouble ~= 0 then
  local trouble = require'trouble'

  trouble.setup {
    height = 8,
    multiline = false,
  }

  modes = {
    diagnostics = {
      auto_close = false,
      auto_open = true,
    },
  },

  vim.keymap.set('n', '-',
    function()
      trouble.toggle()
    end
  )

  vim.keymap.set('n', '+',
    function()
      if #vim.diagnostic.get() == 0 then
        return
      end

      if not trouble.is_open() then
        trouble.open()
      else
        trouble.next({skip_groups = true, jump = true});
      end
    end
  )

  vim.keymap.set('n', '_',
    function()
      if #vim.diagnostic.get() == 0 then
        return
      end

      if not trouble.is_open() then
        trouble.open()
      else
        trouble.previous({skip_groups = true, jump = true});
      end
    end
  )
end

vim.diagnostic.config({
  signs = false,
  underline = false,
  update_in_insert = false,
  virtual_text = false,
})

local quickfix = function()
  local len = vim.api.nvim_eval('len(getqflist())')
  if len > 0 then
    return len
  else
    return ''
  end
end

require'catppuccin'.setup {
  custom_highlights = function(colors)
    return {
      BufferChanged = { fg = colors.yellow },
      BufferCurrent = { fg = colors.blue },
      BufferCurrentSign = { fg = colors.blue, bg = colors.grey },
      EndOfBuffer = { fg = colors.blue },
      SignColumn = { bg = colors.mantle },
      htmlLink = { link = 'Normal' },
    }
  end
}

vim.cmd.colorscheme 'catppuccin-mocha'

local colors = require'catppuccin.palettes.mocha'

require'lualine'.setup {
  options = {
    icons_enabled = false,
  },
  sections = {
    lualine_b = {
      'branch',
      require'lsp-progress'.progress,
      { quickfix, color = { fg = colors.red } },
    },
  },
}

vim.lsp.config('clangd', { })

vim.lsp.log.set_level('off')

require'lsp-progress'.setup {
  client_format = function(client_name, spinner, series_messages)
    if #series_messages > 0 then
      return spinner
    end
  end,
}

require'nvim-tree'.setup()

require'nvim-treesitter'.install { 'lua', 'rust', 'vim', 'vimdoc' }

vim.api.nvim_create_autocmd('FileType', {
  pattern = { 'lua', 'rust' },
  callback = function() vim.treesitter.start() end,
})

require'telescope'.setup {
  defaults = {
    layout_config = {
      flex = {
        flip_columns = 180,
      },
    },
  },
  pickers = {
    find_files = {
      layout_strategy = 'flex',
      disable_devicons = true,
    },
  },
}
