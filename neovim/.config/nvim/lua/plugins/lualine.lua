return {
  "nvim-lualine/lualine.nvim",
  opts = function(_, opts)
    local branch = ""

    local function read_branch()
      local result = vim.system({ "git", "symbolic-ref", "--quiet", "--short", "HEAD" }, { text = true }):wait()
      if result.code == 1 then
        result = vim.system({ "git", "rev-parse", "--short", "HEAD" }, { text = true }):wait()
      end
      branch = result.code == 0 and vim.trim(result.stdout) or ""
    end

    read_branch()
    vim.api.nvim_create_autocmd({ "DirChanged", "FocusGained", "TermClose" }, {
      group = vim.api.nvim_create_augroup("LualineWorktreeBranch", { clear = true }),
      desc = "Refresh the branch for Neovim's working directory",
      callback = function()
        read_branch()
        require("lualine").refresh({ place = { "statusline" } })
      end,
    })

    opts.sections.lualine_b[1] = {
      function()
        return branch:gsub("%%", "%%%%")
      end,
      icon = "",
    }
  end,
}
