-- Rex keybindings migrated from tmux/.tmux.conf
-- Docs: https://www.superlogical.com/rex/docs/customize/keyboard-shortcuts
-- Apply changes with: rex config reload

local P = "ctrl+a>" -- tmux prefix (set -g prefix C-a)

-- Press the prefix twice to send ctrl+a to the terminal (bind-key C-a send-prefix)
rex.bind(P .. "ctrl+a", "pane.send_key", { key = "ctrl+a" })

-- Splits: | side by side, - stacked (bind | split-window -h / bind - split-window -v)
rex.bind(P .. "shift+\\", "pane.split", { direction = "right" })
rex.bind(P .. "-", "pane.split", { direction = "down" })

-- Reload config (bind r source-file ~/.tmux.conf)
rex.bind(P .. "r", "client.config.reload")

-- Zoom (bind -r m resize-pane -Z)
rex.bind(P .. "m", "pane.zoom")

-- Resize (bind -r h/j/k/l resize-pane). tmux's -r lets you repeat the key;
-- here prefix+h/j/k/l resizes once and stays in a resize mode where
-- h/j/k/l keep resizing. Escape or Enter leaves it.
rex.mode("resize", { exclusive = true })
local resize = { h = "left", j = "down", k = "up", l = "right" }
for key, dir in pairs(resize) do
  rex.action{
    name = "resize_" .. dir,
    title = "Resize Pane " .. dir .. " (then stay in resize mode)",
    run = function()
      rex.client.queue("pane.resize", { direction = dir })
      rex.client.queue("client.mode.enter", { name = "resize" })
    end,
  }
  rex.bind(P .. key, "resize_" .. dir)
  rex.bind("resize/" .. key, "pane.resize", { direction = dir })
end
rex.bind("resize/m", "pane.zoom")
rex.bind("resize/=", "pane.balance")
rex.bind("resize/enter", "client.mode.exit")

-- vim-tmux-navigator: ctrl+h/j/k/l move between panes, but pass the key
-- through when (n)vim is in the foreground so the nvim plugin handles it.
local function in_vim(ctx)
  if not ctx.block_id then return false end
  local ok, p = pcall(rex.block.call, "com.superlogical.terminal", "process",
    { block_id = ctx.block_id })
  if not ok or type(p) ~= "table" or not p.foreground then return false end
  local name = p.foreground.name or ""
  return name:match("^g?n?vim?x?$") ~= nil or name == "view" or name == "fzf"
end

local nav = { h = "left", j = "down", k = "up", l = "right" }
for key, dir in pairs(nav) do
  rex.action{
    name = "navigate_" .. dir,
    title = "Navigate " .. dir .. " (vim-aware)",
    run = function(ctx)
      if in_vim(ctx) then
        -- nvim handles it; at its edge it calls `rex focus` (lazyvim tmux-navigator.lua)
        rex.client.queue("pane.send_key", { key = "ctrl+" .. key })
      else
        rex.client.queue("pane.focus", { direction = dir, wrap = false })
      end
    end,
  }
  rex.bind("ctrl+" .. key, "navigate_" .. dir)
end

-- Copy mode: Rex's copy mode is vi-style by default (v selects, y / Enter yank
-- to the system clipboard), matching mode-keys vi + the copy-pipe bindings.
-- tmux default prefix+[ enters it.
rex.bind(P .. "[", "pane.copy_mode.enter")

-- tmux defaults you get for free with the prefix
rex.bind(P .. "c", "client.tab.new")
rex.bind(P .. "n", "client.tab.next")
rex.bind(P .. "p", "client.tab.previous")
rex.bind(P .. ",", "client.tab.rename")
rex.bind(P .. "x", "pane.close")
rex.bind(P .. "z", "pane.zoom")
rex.bind(P .. "o", "pane.focus_next")
rex.bind(P .. "s", "session.switch")
for i = 1, 9 do -- base-index 1
  rex.bind(P .. tostring(i), "client.tab.goto", { index = i })
end
for _, dir in ipairs({ "left", "right", "up", "down" }) do
  rex.bind(P .. dir, "pane.focus", { direction = dir })
end
