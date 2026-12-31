-- Rex configuration (~/.config/rex/init.lua)
-- Keybindings modeled after ~/.tmux.conf (prefix: Ctrl+])

local prefix = "ctrl+]"

-- Prefix utilities
rex.bind(prefix .. ">" .. prefix, "client.navigate.back")
rex.bind(prefix .. ">e", "pane.send_key", { key = prefix })
rex.bind(prefix .. ">shift+/", "client.key_hints.show")
rex.bind(prefix .. ">shift+r", "client.config.reload")

-- Tabs (tmux windows)
rex.bind(prefix .. ">ctrl+c", "client.tab.new")
rex.bind(prefix .. ">c", "client.tab.new")
rex.bind(prefix .. ">ctrl+m", "client.tab.next")
rex.bind(prefix .. ">n", "client.tab.next")
rex.bind(prefix .. ">ctrl+p", "client.tab.previous")
rex.bind(prefix .. ">p", "client.tab.previous")
rex.bind(prefix .. ">,", "client.tab.rename")
rex.bind(prefix .. ">shift+7", "client.tab.close")

for i = 1, 9 do
  rex.bind(prefix .. ">" .. tostring(i), "client.tab.goto", { index = i })
end

-- Sessions
rex.bind(prefix .. ">s", "session.switch")

-- Pane splits (\ = right, - = down)
rex.bind(prefix .. ">\\", "pane.split", { direction = "right" })
rex.bind(prefix .. ">-", "pane.split", { direction = "down" })

-- Pane navigation (h/j/k/l and Ctrl+h/j/k/l)
rex.bind(prefix .. ">h", "pane.focus.left")
rex.bind(prefix .. ">j", "pane.focus.down")
rex.bind(prefix .. ">k", "pane.focus.up")
rex.bind(prefix .. ">l", "pane.focus.right")
rex.bind(prefix .. ">ctrl+h", "pane.focus.left")
rex.bind(prefix .. ">ctrl+j", "pane.focus.down")
rex.bind(prefix .. ">ctrl+k", "pane.focus.up")
rex.bind(prefix .. ">ctrl+l", "pane.focus.right")

-- Pane resize (single step with Shift+H/J/K/L, matching tmux H/J/K/L)
rex.bind(prefix .. ">shift+h", "pane.resize", { direction = "left", amount = 5 })
rex.bind(prefix .. ">shift+j", "pane.resize", { direction = "down", amount = 5 })
rex.bind(prefix .. ">shift+k", "pane.resize", { direction = "up", amount = 5 })
rex.bind(prefix .. ">shift+l", "pane.resize", { direction = "right", amount = 5 })

-- Repeatable resize mode (like tmux `bind -r`): Ctrl+] r, then h/j/k/l or H/J/K/L, Esc/Enter to exit
rex.mode("resize", { exclusive = true })
rex.bind(prefix .. ">r", "client.mode.enter", { name = "resize" })
rex.bind("resize/h", "pane.resize", { direction = "left", amount = 5 })
rex.bind("resize/j", "pane.resize", { direction = "down", amount = 5 })
rex.bind("resize/k", "pane.resize", { direction = "up", amount = 5 })
rex.bind("resize/l", "pane.resize", { direction = "right", amount = 5 })
rex.bind("resize/shift+h", "pane.resize", { direction = "left", amount = 10 })
rex.bind("resize/shift+j", "pane.resize", { direction = "down", amount = 10 })
rex.bind("resize/shift+k", "pane.resize", { direction = "up", amount = 10 })
rex.bind("resize/shift+l", "pane.resize", { direction = "right", amount = 10 })
rex.bind("resize/=", "pane.balance")
rex.bind("resize/enter", "client.mode.exit")
rex.bind("resize/q", "client.mode.exit")

-- Pane zoom, close, and vi copy mode
rex.bind(prefix .. ">z", "pane.zoom")
rex.bind(prefix .. ">x", "pane.close")
rex.bind(prefix .. ">[", "pane.copy_mode.enter")
