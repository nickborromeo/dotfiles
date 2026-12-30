-- Rex config, installed by ~/.dotfiles/rex/install.sh. Bindings carried over from ../tmux/tmux.conf.symlink.
local terminal = "com.superlogical.terminal"
local prefix = "`>"
local copy_mode = "tmux-copy"

local function process_info(ctx)
  if ctx.block_id then
    return rex.block.call(terminal, "process", { block_id = ctx.block_id })
  end
end

local function opens_in_current_directory(direction)
  return function(ctx)
    local process = process_info(ctx) or {}
    local cwd = (process.foreground or {}).cwd or (process.child or {}).cwd
    local layout = rex.layout.block{
      flavor = terminal .. ".shell",
      options = cwd and { cwd = cwd } or nil,
    }
    if direction then
      assert(rex.session.new_split{
        anchor_id = ctx.block_id,
        direction = direction,
        side = "after",
        focus = true,
        layout = layout,
      })
    else
      assert(rex.session.new_window{ layout = layout })
    end
    return true
  end
end

local function is_vim_or_fzf(process)
  if not process then return false end
  for _, key in ipairs{ "name", "argv0" } do
    local name = (process[key] or ""):match("[^/]+$") or ""
    name = name:lower():gsub("^g", ""):gsub("diff$", "")
    if name == "fzf" or name == "view" or name:match("^l?n?vim?x?$") then
      return true
    end
  end
  return false
end

local function wants_navigation_key(ctx)
  local process = process_info(ctx) or {}
  if is_vim_or_fzf(process.foreground) then return true end
  for _, ancestor in ipairs(process.ancestors or {}) do
    if is_vim_or_fzf(ancestor) then return true end
  end
  return false
end

local function last_focused(ctx, across_tabs)
  local view = assert(rex.session.view{})
  if not view.active_window_id then return end
  local filter = { session_id = ctx.session_id }
  filter[across_tabs and "not_window_id" or "window_id"] = view.active_window_id
  assert(rex.call("focus_history.reverse", filter))
end

rex.action{
  name = "tmux_copy_mode",
  title = "Enter tmux-style Copy Mode",
  run = function()
    rex.client.queue("pane.copy_mode.enter")
    rex.client.queue("client.mode.enter", { name = copy_mode })
  end,
}

rex.action{
  name = "tmux_copy_finish",
  title = "Finish tmux-style Copy Mode",
  args = { method = "string" },
  run = function(_, args)
    rex.client.queue("client.mode.exit")
    rex.client.queue("pane.copy_mode." .. args.method)
  end,
}

rex.action{
  name = "tmux_copy_focus",
  title = "Focus a Rex Pane from Copy Mode",
  args = { direction = "string?" },
  run = function(ctx, args)
    rex.client.queue("client.mode.exit")
    rex.client.queue("pane.copy_mode.exit")
    if args.direction then
      rex.client.queue("pane.focus", { direction = args.direction, wrap = true })
    else
      last_focused(ctx, false)
    end
  end,
}

rex.action{
  name = "tmux_close_pane",
  title = "Kill Pane",
  run = function(ctx)
    if not ctx.block_id then return end
    assert(rex.call("block.close", {
      session_id = ctx.session_id,
      block_id = ctx.block_id,
      undoable = true,
    }))
  end,
}

rex.bind(prefix .. "`", "pane.send_key", { key = "`" })
rex.bind(prefix .. "r", "client.config.reload")
rex.bind(prefix .. "x", "tmux_close_pane")
rex.bind(prefix .. "c", opens_in_current_directory())
rex.bind(prefix .. "shift+\\", opens_in_current_directory("horizontal"))
rex.bind(prefix .. "shift+-", opens_in_current_directory("vertical"))
rex.bind(prefix .. "[", "tmux_copy_mode")
rex.bind(prefix .. "shift+l", function(ctx)
  last_focused(ctx, true)
  return true
end)
rex.bind("shift+left", "client.tab.previous")
rex.bind("shift+right", "client.tab.next")

-- Copy mode navigates Rex panes even when the underlying process is Vim.
for key, method in pairs{
  escape = "exit", q = "exit", y = "yank", enter = "yank", ["shift+d"] = "copy_to_line_end",
} do
  rex.bind(copy_mode .. "/" .. key, "tmux_copy_finish", { method = method })
end

for _, binding in ipairs{
  { "h", "left" }, { "j", "down" }, { "k", "up" }, { "l", "right" },
} do
  local key, direction = binding[1], binding[2]
  rex.bind(prefix .. key, "pane.resize", { direction = direction, amount = 5 })
  rex.bind(copy_mode .. "/ctrl+" .. key, "tmux_copy_focus", { direction = direction })
  rex.bind("ctrl+" .. key, function(ctx)
    if wants_navigation_key(ctx) then return false end
    assert(rex.session.focus_direction{ direction = direction, wrap = true })
    return true
  end)
end

rex.bind(copy_mode .. "/ctrl+\\", "tmux_copy_focus")
rex.bind("ctrl+\\", function(ctx)
  if wants_navigation_key(ctx) then return false end
  last_focused(ctx, false)
  return true
end)
