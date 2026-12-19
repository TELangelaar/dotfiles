local gitsigns = require('gitsigns')

gitsigns.setup({
  on_attach = function(buf)
    local function map(lhs, rhs, desc)
      vim.keymap.set('n', lhs, rhs, { buffer = buf, desc = desc })
    end
    local function jump(key, direction)
      map(key, function()
        if vim.wo.diff then
          vim.cmd.normal({ key, bang = true })
        else
          gitsigns.nav_hunk(direction)
        end
      end, 'Git hunk: ' .. direction)
    end

    jump(']c', 'next')
    jump('[c', 'prev')
    map('<leader>hs', gitsigns.stage_hunk, 'Stage or unstage hunk')
    map('<leader>hr', gitsigns.reset_hunk, 'Reset hunk')
    map('<leader>hp', gitsigns.preview_hunk, 'Preview hunk')
    map('<leader>hb', gitsigns.blame_line, 'Blame line')
    map('<leader>hd', gitsigns.diffthis, 'Diff file')
  end,
})
