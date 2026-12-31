-- Rex configuration (~/.config/rex/init.lua)
-- Keybindings modeled after ~/.tmux.conf (prefix: Ctrl+])

local prefix = "ctrl+]"

-- Track last active tab (window) per session for tmux-style `last-window` toggle
local last_window_by_session = {}

local function remember_current_window(ctx)
  local view = rex.session.view{}
  if view and view.active_window_id then
    local sid = ctx.session_id or view.session_id
    if sid then
      last_window_by_session[sid] = view.active_window_id
    end
  end
  return view
end

rex.action{
  name  = "tmux_tab_last",
  title = "Tmux: Last Tab",
  run   = function(ctx)
    local view = rex.session.view{}
    if not view or not view.active_window_id then return end
    local sid = ctx.session_id or view.session_id
    local cur = view.active_window_id
    local prev = sid and last_window_by_session[sid] or nil

    local exists = false
    if prev and prev ~= cur and view.windows then
      for _, w in ipairs(view.windows) do
        if w.window_id == prev then
          exists = true
          break
        end
      end
    end

    if exists then
      last_window_by_session[sid] = cur
      rex.session.focus_window{ window_id = prev }
    else
      rex.client.queue("client.navigate.back")
    end
  end,
}

rex.action{
  name  = "tmux_tab_new",
  title = "Tmux: New Tab",
  run   = function(ctx)
    remember_current_window(ctx)
    rex.client.queue("client.tab.new")
  end,
}

rex.action{
  name  = "tmux_tab_next",
  title = "Tmux: Next Tab",
  run   = function(ctx)
    remember_current_window(ctx)
    rex.session.focus_next_window{ wrap = true }
  end,
}

rex.action{
  name  = "tmux_tab_previous",
  title = "Tmux: Previous Tab",
  run   = function(ctx)
    remember_current_window(ctx)
    rex.session.focus_previous_window{ wrap = true }
  end,
}

rex.action{
  name  = "tmux_tab_goto",
  title = "Tmux: Go to Tab",
  args  = { index = "integer" },
  run   = function(ctx, args)
    remember_current_window(ctx)
    rex.client.queue("client.tab.goto", { index = args.index })
  end,
}

-- Resize once immediately and enter repeatable resize mode (like tmux `bind -r H/J/K/L`)
rex.action{
  name  = "tmux_resize",
  title = "Tmux: Resize Pane (Repeatable)",
  args  = { direction = "string", amount = "number?" },
  run   = function(ctx, args)
    rex.client.queue("pane.resize", {
      direction = args.direction,
      amount    = args.amount or 5,
    })
    rex.client.queue("client.mode.enter", { name = "resize" })
  end,
}

-- Prefix utilities
rex.bind(prefix .. ">" .. prefix, "tmux_tab_last")
rex.bind(prefix .. ">e", "pane.send_key", { key = prefix })
rex.bind(prefix .. ">shift+/", "client.key_hints.show")
rex.bind(prefix .. ">shift+r", "client.config.reload")

-- Tabs (tmux windows)
rex.bind(prefix .. ">ctrl+c", "tmux_tab_new")
rex.bind(prefix .. ">c", "tmux_tab_new")
rex.bind(prefix .. ">ctrl+m", "tmux_tab_next")
rex.bind(prefix .. ">ctrl+n", "tmux_tab_next")
rex.bind(prefix .. ">n", "tmux_tab_next")
rex.bind(prefix .. ">ctrl+p", "tmux_tab_previous")
rex.bind(prefix .. ">p", "tmux_tab_previous")
rex.bind(prefix .. ">,", "client.tab.rename")
rex.bind(prefix .. ">shift+7", "client.tab.close")

for i = 1, 9 do
  rex.bind(prefix .. ">" .. tostring(i), "tmux_tab_goto", { index = i })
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

-- Pane resize: Ctrl+] Shift+H/J/K/L resizes immediately AND enters repeatable resize mode
rex.mode("resize", { exclusive = true })
rex.bind(prefix .. ">shift+h", "tmux_resize", { direction = "left", amount = 5 })
rex.bind(prefix .. ">shift+j", "tmux_resize", { direction = "down", amount = 5 })
rex.bind(prefix .. ">shift+k", "tmux_resize", { direction = "up", amount = 5 })
rex.bind(prefix .. ">shift+l", "tmux_resize", { direction = "right", amount = 5 })
rex.bind(prefix .. ">r", "client.mode.enter", { name = "resize" })

-- While in resize mode, keep pressing H/J/K/L (or h/j/k/l) to resize; Esc / Enter / q to exit
rex.bind("resize/shift+h", "pane.resize", { direction = "left", amount = 5 })
rex.bind("resize/shift+j", "pane.resize", { direction = "down", amount = 5 })
rex.bind("resize/shift+k", "pane.resize", { direction = "up", amount = 5 })
rex.bind("resize/shift+l", "pane.resize", { direction = "right", amount = 5 })
rex.bind("resize/h", "pane.resize", { direction = "left", amount = 5 })
rex.bind("resize/j", "pane.resize", { direction = "down", amount = 5 })
rex.bind("resize/k", "pane.resize", { direction = "up", amount = 5 })
rex.bind("resize/l", "pane.resize", { direction = "right", amount = 5 })
rex.bind("resize/=", "pane.balance")
rex.bind("resize/enter", "client.mode.exit")
rex.bind("resize/q", "client.mode.exit")

-- Pane zoom, close, and vi copy mode
rex.bind(prefix .. ">z", "pane.zoom")
rex.bind(prefix .. ">x", "pane.close")
rex.bind(prefix .. ">[", "pane.copy_mode.enter")
