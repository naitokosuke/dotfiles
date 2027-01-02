-- https://www.superlogical.com/rex/docs/customize/config

local function session_labelled(label)
  local listed = rex.call("session.list")
  for _, session in ipairs(listed and listed.sessions or {}) do
    if session.label == label then
      return session.session_id
    end
  end
end

local function open_session(path)
  local label = path:match("[^/]+$")
  local running = session_labelled(label)
  if running then
    return running
  end
  local created, err = rex.call("session.create", {
    label = label,
    initial_windows = {
      {
        layout = rex.layout.block({
          flavor = "com.superlogical.terminal.shell",
          options = { cwd = path },
        }),
      },
    },
  })
  if not created then
    error(err)
  end
  return created.session_id
end

rex.action({
  name = "open_repository",
  title = "Open Repository…",
  description = "Opens a ghq repository or worktree as a session.",
  keywords = "ghq gwq worktree repository project session",
  run = function()
    local listed, err = rex.exec({ "ghq", "list", "--full-path" })
    if not listed or not listed.ok then
      error(err or listed.stderr)
    end
    local items = {}
    for path in listed.stdout:gmatch("[^\n]+") do
      local name = path:match("[^/]+$")
      items[#items + 1] = {
        id = path,
        title = name,
        subtitle = path,
        icon = name:find("---", 1, true) and "branch" or "folder",
      }
    end
    local path = rex.ui.pick({
      title = "Open Repository",
      placeholder = "Filter repositories and worktrees",
      items = items,
    })
    if not path then
      return
    end
    rex.client.queue("session.select", { session_id = open_session(path) })
  end,
})

rex.bind("ctrl+cmd+o", "open_repository")
