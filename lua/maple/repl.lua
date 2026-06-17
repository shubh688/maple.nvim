local M = {}

local config = require('maple.config')

local state = {
  bufnr = nil,
  winid = nil,
  chan = nil,
}

local function notify(msg, level)
  vim.notify(msg, level or vim.log.levels.INFO, { title = 'maple.nvim' })
end

local function is_buf_valid()
  return state.bufnr ~= nil and vim.api.nvim_buf_is_valid(state.bufnr)
end

local function is_win_valid()
  return state.winid ~= nil and vim.api.nvim_win_is_valid(state.winid)
end

local function job_is_running(job_id)
  if not job_id then
    return false
  end
  local ok, result = pcall(vim.fn.jobwait, { job_id }, 0)
  return ok and result and result[1] == -1
end

function M.is_running()
  return state.chan ~= nil and is_buf_valid() and job_is_running(state.chan)
end

local function calc_size(direction, size)
  if direction == 'vertical' then
    return math.max(1, math.floor(vim.o.columns * size))
  elseif direction == 'horizontal' then
    return math.max(1, math.floor(vim.o.lines * size))
  end
  return nil
end

local function open_window(direction, size, bufnr)
  local opts = config.get()
  local win_size = calc_size(direction, size)

  if direction == 'vertical' then
    vim.cmd('rightbelow vsplit')
    if bufnr then
      vim.api.nvim_win_set_buf(0, bufnr)
    else
      vim.cmd('enew')
      bufnr = vim.api.nvim_get_current_buf()
    end
    if win_size then
      vim.cmd('vertical resize ' .. win_size)
    end
    return vim.api.nvim_get_current_win(), bufnr
  elseif direction == 'horizontal' then
    vim.cmd('rightbelow split')
    if bufnr then
      vim.api.nvim_win_set_buf(0, bufnr)
    else
      vim.cmd('enew')
      bufnr = vim.api.nvim_get_current_buf()
    end
    if win_size then
      vim.cmd('resize ' .. win_size)
    end
    return vim.api.nvim_get_current_win(), bufnr
  elseif direction == 'tab' then
    vim.cmd('tabnew')
    if bufnr then
      vim.api.nvim_win_set_buf(0, bufnr)
    else
      bufnr = vim.api.nvim_get_current_buf()
    end
    return vim.api.nvim_get_current_win(), bufnr
  elseif direction == 'float' then
    local float_opts = opts.repl.float_opts
    local width = math.max(1, math.floor(vim.o.columns * float_opts.width))
    local height = math.max(1, math.floor(vim.o.lines * float_opts.height))
    local row = math.floor((vim.o.lines - height) / 2)
    local col = math.floor((vim.o.columns - width) / 2)

    bufnr = bufnr or vim.api.nvim_create_buf(false, true)
    local winid = vim.api.nvim_open_win(bufnr, true, {
      relative = 'editor',
      width = width,
      height = height,
      row = row,
      col = col,
      style = 'minimal',
      border = float_opts.border,
    })
    vim.wo[winid].number = false
    vim.wo[winid].relativenumber = false
    return winid, bufnr
  end

  notify('Unknown Maple REPL direction: ' .. tostring(direction) .. '; using vertical split', vim.log.levels.WARN)
  return open_window('vertical', size, bufnr)
end

local function build_command(opts)
  local cmd = { opts.repl.cmd }
  vim.list_extend(cmd, opts.repl.args or {})
  return cmd
end

local function set_repl_buffer_options(bufnr)
  pcall(vim.api.nvim_buf_set_name, bufnr, config.get().repl.buffer_name)
  vim.bo[bufnr].buflisted = false
  vim.bo[bufnr].bufhidden = 'hide'
  vim.bo[bufnr].filetype = 'maple-repl'
end

function M.start()
  if M.is_running() then
    M.show()
    return
  end

  local opts = config.get()
  if vim.fn.executable(opts.repl.cmd) == 0 then
    notify(
      'Maple executable not found: ' .. opts.repl.cmd ..
      "\nConfigure it with require('maple').setup({ repl = { cmd = '/path/to/maple' } })",
      vim.log.levels.ERROR
    )
    return
  end

  local current_win = vim.api.nvim_get_current_win()
  local winid, bufnr = open_window(opts.repl.direction, opts.repl.size)
  state.winid = winid
  state.bufnr = bufnr

  local chan = vim.fn.termopen(build_command(opts), {
    on_exit = function(_, code, _)
      state.chan = nil
      if code and code ~= 0 then
        vim.schedule(function()
          notify('Maple REPL exited with code ' .. tostring(code), vim.log.levels.INFO)
        end)
      end
    end,
  })

  if not chan or chan <= 0 then
    notify('Failed to start Maple REPL', vim.log.levels.ERROR)
    state.chan = nil
    if vim.api.nvim_win_is_valid(current_win) then
      vim.api.nvim_set_current_win(current_win)
    end
    return
  end

  state.chan = chan
  set_repl_buffer_options(state.bufnr)

  if vim.api.nvim_win_is_valid(current_win) then
    vim.api.nvim_set_current_win(current_win)
  end
end

function M.show()
  if not is_buf_valid() then
    M.start()
    return
  end

  if is_win_valid() then
    return
  end

  local opts = config.get()
  local current_win = vim.api.nvim_get_current_win()
  state.winid = select(1, open_window(opts.repl.direction, opts.repl.size, state.bufnr))

  if vim.api.nvim_win_is_valid(current_win) then
    vim.api.nvim_set_current_win(current_win)
  end
end

function M.hide()
  if is_win_valid() then
    vim.api.nvim_win_close(state.winid, false)
    state.winid = nil
  end
end

function M.toggle()
  if is_win_valid() then
    M.hide()
  else
    M.show()
  end
end

function M.stop()
  if state.chan then
    pcall(vim.fn.jobstop, state.chan)
  end
  if is_win_valid() then
    pcall(vim.api.nvim_win_close, state.winid, true)
  end
  if is_buf_valid() then
    pcall(vim.api.nvim_buf_delete, state.bufnr, { force = true })
  end
  state.bufnr = nil
  state.winid = nil
  state.chan = nil
end

local function scroll_repl_to_bottom()
  if not config.get().repl.auto_scroll or not is_win_valid() then
    return
  end
  local current_win = vim.api.nvim_get_current_win()
  vim.api.nvim_set_current_win(state.winid)
  pcall(vim.cmd, 'normal! G')
  if vim.api.nvim_win_is_valid(current_win) then
    vim.api.nvim_set_current_win(current_win)
  end
end

function M.send(text)
  if text == nil or text == '' then
    return
  end
  text = tostring(text)

  if not M.is_running() then
    if config.get().repl.auto_start then
      M.start()
    else
      notify('Maple REPL is not running', vim.log.levels.WARN)
      return
    end
  end

  if not M.is_running() then
    return
  end

  if not text:match('\n$') then
    text = text .. '\n'
  end

  vim.api.nvim_chan_send(state.chan, text)
  scroll_repl_to_bottom()
end

function M.send_line()
  M.send(vim.api.nvim_get_current_line())

  local win = vim.api.nvim_get_current_win()
  local row, col = unpack(vim.api.nvim_win_get_cursor(win))
  local line_count = vim.api.nvim_buf_line_count(0)
  if row < line_count then
    vim.api.nvim_win_set_cursor(win, { row + 1, col })
  end
end

local function get_visual_selection_text()
  local start_pos = vim.fn.getpos("'<")
  local end_pos = vim.fn.getpos("'>")
  local start_line, start_col = start_pos[2], start_pos[3]
  local end_line, end_col = end_pos[2], end_pos[3]

  if start_line > end_line or (start_line == end_line and start_col > end_col) then
    start_line, end_line = end_line, start_line
    start_col, end_col = end_col, start_col
  end

  local lines = vim.api.nvim_buf_get_lines(0, start_line - 1, end_line, false)
  if #lines == 0 then
    return ''
  end

  local mode = vim.fn.visualmode()
  if mode == 'v' then
    if #lines == 1 then
      lines[1] = lines[1]:sub(start_col, end_col)
    else
      lines[1] = lines[1]:sub(start_col)
      lines[#lines] = lines[#lines]:sub(1, end_col)
    end
  elseif mode == '\22' then
    for i, line in ipairs(lines) do
      lines[i] = line:sub(start_col, end_col)
    end
  end

  return table.concat(lines, '\n')
end

function M.send_selection()
  M.send(get_visual_selection_text())
end

function M.send_buffer()
  local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
  M.send(table.concat(lines, '\n'))
end

local function maple_string(str)
  str = vim.fn.fnamemodify(str, ':p')
  str = str:gsub('\\', '\\\\'):gsub('"', '\\"')
  return '"' .. str .. '"'
end

function M.read_file(path)
  path = path or vim.api.nvim_buf_get_name(0)
  if path == '' then
    notify('No file name for current buffer', vim.log.levels.WARN)
    return
  end

  if config.get().repl.autosave_before_read and path == vim.api.nvim_buf_get_name(0) and vim.bo.modified then
    vim.cmd('write')
  end

  M.send('read ' .. maple_string(path) .. ';')
end

function M.restart()
  M.send('restart;')
end

local function normalize_help_topic(topic)
  topic = vim.trim(topic or '')
  -- Maple help usually accepts package members as ?Package,member.
  topic = topic:gsub(':%-', ',')
  return topic
end

function M.help(topic, prefix)
  topic = normalize_help_topic(topic or vim.fn.expand('<cword>'))
  if topic == '' then
    notify('No Maple help topic provided', vim.log.levels.WARN)
    return
  end
  M.send((prefix or '?') .. topic)
end

function M.help_cursor()
  M.help(vim.fn.expand('<cword>'), '?')
end

function M.usage_cursor()
  M.help(vim.fn.expand('<cword>'), '??')
end

function M.examples_cursor()
  M.help(vim.fn.expand('<cword>'), '???')
end

function M.focus()
  if is_win_valid() then
    vim.api.nvim_set_current_win(state.winid)
  elseif M.is_running() then
    M.show()
    if is_win_valid() then
      vim.api.nvim_set_current_win(state.winid)
    end
  else
    M.start()
  end
end

function M.get_state()
  return {
    bufnr = state.bufnr,
    winid = state.winid,
    chan = state.chan,
    is_running = M.is_running(),
  }
end

return M
