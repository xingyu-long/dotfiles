-- Seamless ctrl+h/j/k/l between nvim splits and terminal panes.
-- In tmux: vim-tmux-navigator. In Rex (no $TMUX, $REX_BLOCK set): move between
-- nvim windows, and at the edge ask Rex to focus the neighbouring pane.
-- The Rex half lives in rex/init.lua (navigate_* actions).

local in_rex = vim.env.REX_BLOCK ~= nil and vim.env.TMUX == nil

if in_rex then
  local dirs = { h = "left", j = "down", k = "up", l = "right" }

  local function navigate(key)
    local win = vim.api.nvim_get_current_win()
    vim.cmd("wincmd " .. key)
    if vim.api.nvim_get_current_win() == win then
      vim.system({ "rex", "focus", dirs[key] }, { detach = true })
    end
  end

  return {
    {
      "LazyVim/LazyVim",
      keys = {
        { "<c-h>", function() navigate("h") end, mode = { "n", "t" }, desc = "Go to left window/pane" },
        { "<c-j>", function() navigate("j") end, mode = { "n", "t" }, desc = "Go to lower window/pane" },
        { "<c-k>", function() navigate("k") end, mode = { "n", "t" }, desc = "Go to upper window/pane" },
        { "<c-l>", function() navigate("l") end, mode = { "n", "t" }, desc = "Go to right window/pane" },
      },
    },
  }
end

return {
  "christoomey/vim-tmux-navigator",
  cmd = {
    "TmuxNavigateLeft",
    "TmuxNavigateDown",
    "TmuxNavigateUp",
    "TmuxNavigateRight",
    "TmuxNavigatePrevious",
  },
  keys = {
    { "<c-h>", "<cmd><C-U>TmuxNavigateLeft<cr>" },
    { "<c-j>", "<cmd><C-U>TmuxNavigateDown<cr>" },
    { "<c-k>", "<cmd><C-U>TmuxNavigateUp<cr>" },
    { "<c-l>", "<cmd><C-U>TmuxNavigateRight<cr>" },
    { "<c-\\>", "<cmd><C-U>TmuxNavigatePrevious<cr>" },
  },
}
