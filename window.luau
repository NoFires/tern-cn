-- ============================================================================
-- Tern 简体中文汉化插件 v0.4.0（深度汉化 + Windows/macOS 双平台兼容 / 适配 Tern 0.9.39）
-- ============================================================================
--
-- 设计原则（避免 Tern 更新后失效）：
-- 1. 全量命令动态发现：运行时读取 cx.actions:list() 建立 id/label 双索引；
--    - 仅在当前版本存在且当前上下文可用（available）时才显示命令；
--    - 若未来版本移除某命令，自动静默隐藏，绝不报错；
--    - 若未来版本修改命令 ID 但保留英文标题，自动按原英文标题回退定位。
-- 2. 容错注册与执行：所有 tern.command / cx:action 调用均经 pcall 保护，
--    若图标在未来版本被移除则自动降级为无图标注册。
-- ============================================================================

local action_index_ready = false
local action_ids: { [string]: boolean } = {}
local action_by_label: { [string]: string } = {}

local function refresh_action_index(cx: WindowCx)
	local ok, list = pcall(function()
		return cx.actions:list()
	end)
	if not ok or type(list) ~= "table" then
		return
	end
	action_ids = {}
	action_by_label = {}
	for _, a in ipairs(list) do
		if type(a.id) == "string" then
			action_ids[a.id] = true
			if type(a.label) == "string" and action_by_label[a.label] == nil then
				action_by_label[a.label] = a.id
			end
		end
	end
	action_index_ready = true
end

local function resolve_target(cx: WindowCx, target: string, fallback_label: string?): string?
	if not action_index_ready then
		refresh_action_index(cx)
	end
	if action_ids[target] then
		return target
	end
	if fallback_label and action_by_label[fallback_label] then
		return action_by_label[fallback_label]
	end
	local ok, desc = pcall(function()
		return cx.actions:describe(target)
	end)
	if ok and desc then
		action_ids[target] = true
		return target
	end
	return nil
end

local function is_target_available(cx: WindowCx, target: string, fallback_label: string?): boolean
	local resolved = resolve_target(cx, target, fallback_label)
	if not resolved then
		return false
	end
	local ok, desc = pcall(function()
		return cx.actions:describe(resolved)
	end)
	if ok and desc ~= nil then
		return desc.available == true
	end
	return true
end

local function run_target(cx: WindowCx, target: string, fallback_label: string?)
	local resolved = resolve_target(cx, target, fallback_label)
	if not resolved then
		cx:toast("info", "当前 Tern 版本不包含该命令", target)
		return
	end
	local ok, err = pcall(function()
		cx:action(resolved)
	end)
	if not ok then
		local ok2 = pcall(function()
			cx:command(resolved)
		end)
		if not ok2 then
			cx:toast("error", "执行命令失败", tostring(err))
		end
	end
end

local function safe_register_command(def: CommandDef)
	local ok = pcall(tern.command, def)
	if not ok and def.icon ~= nil then
		pcall(tern.command, {
			id = def.id,
			title = def.title,
			group = def.group,
			keys = def.keys,
			available = def.available,
			run = def.run,
		})
	end
end

-- ============================================================================
-- 全量内置命令中文映射（覆盖 Tern 0.9.39 全部 244 条内置命令，兼容旧版 245 条）
-- ============================================================================

local current_os = (tern.runtime and tern.runtime.os) or "macos"
local reveal_file_label = if current_os == "windows"
	then "Reveal file in File Explorer"
	elseif current_os == "macos" then "Reveal file in Finder"
	else "Reveal file in file manager"
local reveal_file_title = if current_os == "windows"
	then "在文件资源管理器中显示"
	elseif current_os == "macos" then "在访达（Finder）中显示"
	else "在文件管理器中显示"

type CmdEntry = {
	id: string,
	target: string?,
	label: string,
	title: string,
	group: string,
	icon: string?,
}

local builtin_commands: { CmdEntry } = {
	-- ── 标签页与窗口 ──
	{ id = "new_tab", label = "New tab", title = "新建标签页", group = "标签页与窗口" },
	{ id = "new_window", label = "New window", title = "新建窗口", group = "标签页与窗口" },
	{ id = "keep_quick", label = "Keep as a tab in the main window", title = "在主窗口中保留为标签页", group = "标签页与窗口" },
	{ id = "close_tab", label = "Close tab", title = "关闭标签页", group = "标签页与窗口" },
	{ id = "reopen_closed_tab", label = "Reopen closed tab", title = "重新打开已关闭的标签页", group = "标签页与窗口" },
	{ id = "next_tab", label = "Next tab", title = "下一个标签页", group = "标签页与窗口" },
	{ id = "previous_tab", label = "Previous tab", title = "上一个标签页", group = "标签页与窗口" },
	{ id = "next_tab_across_sessions", label = "Next tab across sessions", title = "跨会话下一个标签页", group = "标签页与窗口" },
	{ id = "previous_tab_across_sessions", label = "Previous tab across sessions", title = "跨会话上一个标签页", group = "标签页与窗口" },
	{ id = "show_previous_tab", label = "Show previous tab", title = "切换到上次访问的标签页", group = "标签页与窗口" },
	{ id = "rename_tab", label = "Rename tab…", title = "重命名标签页…", group = "标签页与窗口" },
	{ id = "tidy_tab_title", label = "Tidy tab title", title = "整理标签页标题", group = "标签页与窗口" },
	{ id = "move_tab_right", label = "Move tab right", title = "标签页右移", group = "标签页与窗口" },
	{ id = "move_tab_left", label = "Move tab left", title = "标签页左移", group = "标签页与窗口" },
	{ id = "move_tab_to_window", label = "Move tab to window…", title = "移动标签页到其他窗口…", group = "标签页与窗口" },
	{ id = "focus_tabs", label = "Focus tab list", title = "聚焦标签页列表", group = "标签页与窗口" },
	{ id = "peek", label = "Peek at tabs", title = "速览全部标签页", group = "标签页与窗口" },
	{ id = "mission_control", label = "Mission Control", title = "调度中心（多标签总览）", group = "标签页与窗口" },
	{ id = "quit", label = "Quit Tern", title = "退出 Tern", group = "标签页与窗口" },
	{ id = "restart_tern", label = "Restart Tern", title = "重启 Tern", group = "标签页与窗口" },

	-- ── 会话 ──
	{ id = "switch_session", label = "Switch session…", title = "切换会话…", group = "会话" },
	{ id = "new_session", label = "New session", title = "新建会话", group = "会话" },
	{ id = "rename_session", label = "Rename session…", title = "重命名会话…", group = "会话" },
	{ id = "lock_session", label = "Lock session", title = "锁定/解锁当前会话", group = "会话" },
	{ id = "close_session", label = "Close session", title = "关闭会话", group = "会话" },
	{ id = "move_session_up", label = "Move session up", title = "会话上移", group = "会话" },
	{ id = "move_session_down", label = "Move session down", title = "会话下移", group = "会话" },
	{ id = "collapse_all_sessions", label = "Collapse all sessions", title = "折叠全部会话", group = "会话" },
	{ id = "expand_all_sessions", label = "Expand all sessions", title = "展开全部会话", group = "会话" },
	{ id = "copy_session_link", label = "Copy link to session", title = "复制会话链接", group = "会话" },

	-- ── 分屏与块 ──
	{ id = "split_right", label = "Split right", title = "向右拆分", group = "分屏与块" },
	{ id = "split_down", label = "Split down", title = "向下拆分", group = "分屏与块" },
	{ id = "close_pane", label = "Close block", title = "关闭当前块", group = "分屏与块" },
	{ id = "zoom", label = "Zoom block", title = "放大/还原当前块", group = "分屏与块" },
	{ id = "equalize", label = "Even out splits", title = "均分所有分屏", group = "分屏与块" },
	{ id = "next_pane", label = "Next block", title = "下一个块", group = "分屏与块" },
	{ id = "previous_pane", label = "Previous block", title = "上一个块", group = "分屏与块" },
	{ id = "move_pane_left", target = "move_pane:left", label = "Move pane left", title = "块向左移", group = "分屏与块" },
	{ id = "move_pane_right", target = "move_pane:right", label = "Move pane right", title = "块向右移", group = "分屏与块" },
	{ id = "move_pane_up", target = "move_pane:up", label = "Move pane up", title = "块向上移", group = "分屏与块" },
	{ id = "move_pane_down", target = "move_pane:down", label = "Move pane down", title = "块向下移", group = "分屏与块" },
	{ id = "move_pane_to_tab", label = "Move pane to tab…", title = "将块移动到标签页…", group = "分屏与块" },
	{ id = "move_pane_to_session", label = "Move pane to session…", title = "将块移动到会话…", group = "分屏与块" },
	{ id = "move_pane_to_window", label = "Move pane to window…", title = "将块移动到窗口…", group = "分屏与块" },
	{ id = "park_pane", label = "Park pane", title = "暂存当前块（后台保活）", group = "分屏与块" },
	{ id = "parked_panes", label = "Parked panes", title = "查看暂存的块", group = "分屏与块" },
	{ id = "new_shell_block", label = "New shell block", title = "新建 Shell 块", group = "分屏与块", icon = "terminal" },
	{ id = "new_agent_block", label = "New agent block", title = "新建智能体块", group = "分屏与块", icon = "sparkle" },
	{ id = "new_task_manager_block", label = "New task-manager block", title = "新建任务管理器块", group = "分屏与块" },
	{ id = "profile_process", label = "Profile process", title = "性能采样当前进程", group = "分屏与块" },
	{ id = "new_screen_block", label = "New screen block", title = "新建屏幕共享块", group = "分屏与块" },
	{ id = "release_screen", label = "Stop controlling the screen", title = "停止远程控制屏幕", group = "分屏与块" },
	{ id = "record_pane", label = "Record pane", title = "录制当前块", group = "分屏与块" },

	-- ── 终端 ──
	{ id = "copy", label = "Copy", title = "复制", group = "终端" },
	{ id = "select_all", label = "Select all", title = "全选", group = "终端" },
	{ id = "paste", label = "Paste", title = "粘贴", group = "终端" },
	{ id = "paste_selection", label = "Paste selection", title = "粘贴选区", group = "终端" },
	{ id = "find", label = "Find in scrollback", title = "在滚动缓冲区中查找", group = "终端" },
	{ id = "previous_prompt", label = "Jump to previous prompt", title = "跳转到上一条命令提示符", group = "终端" },
	{ id = "next_prompt", label = "Jump to next prompt", title = "跳转到下一条命令提示符", group = "终端" },
	{ id = "reply_start", label = "Jump to start of reply", title = "跳转到回复开头", group = "终端" },
	{ id = "edit_draft", label = "Edit Draft in Editor", title = "在编辑器中编辑草稿", group = "终端" },
	{ id = "scroll_line_up", label = "Scroll up a line", title = "向上滚动一行", group = "终端" },
	{ id = "scroll_line_down", label = "Scroll down a line", title = "向下滚动一行", group = "终端" },
	{ id = "scroll_page_up", label = "Scroll up a page", title = "向上翻一页", group = "终端" },
	{ id = "scroll_page_down", label = "Scroll down a page", title = "向下翻一页", group = "终端" },
	{ id = "scroll_top", label = "Scroll to top", title = "滚动到顶部", group = "终端" },
	{ id = "scroll_bottom", label = "Scroll to bottom", title = "滚动到底部", group = "终端" },
	{ id = "open_scrollback", label = "Open scrollback in editor", title = "在编辑器中打开滚动记录", group = "终端" },
	{ id = "toggle_output_fold", label = "Fold or unfold long output", title = "折叠/展开长输出", group = "终端" },
	{ id = "clear", label = "Clear screen and scrollback", title = "清屏并清空滚动记录", group = "终端" },
	{ id = "restart", label = "Restart shell", title = "重启 Shell", group = "终端" },
	{ id = "goto_directory", label = "Go to directory…", title = "跳转到目录…", group = "终端" },
	{ id = "insert_path", label = "Insert path…", title = "插入文件/目录路径…", group = "终端" },
	{ id = "copy_on_select", label = "Copy on select", title = "切换：选中即复制", group = "终端" },
	{ id = "contrast", label = "Automatic contrast correction", title = "切换：自动对比度校正", group = "终端" },
	{ id = "native_surfaces", label = "Native program surfaces", title = "切换：原生程序界面（Surface）", group = "终端" },
	{ id = "send_selection_to_agent", label = "Send selection to agent", title = "将选中内容发送给智能体", group = "终端" },

	-- ── 文件与编辑 ──
	{ id = "files", label = "Show/hide files", title = "显示/隐藏文件面板", group = "文件与编辑", icon = "file" },
	{ id = "focus_files", label = "Focus Files", title = "聚焦文件面板", group = "文件与编辑", icon = "file" },
	{ id = "open_file", label = "Open file…", title = "打开文件…", group = "文件与编辑", icon = "file" },
	{ id = "search_project", label = "Search in project…", title = "在项目中搜索…", group = "文件与编辑", icon = "file" },
	{ id = "open_folder", label = "Files: Open folder…", title = "文件：打开文件夹…", group = "文件与编辑", icon = "file" },
	{ id = "browse_folder", label = "Browse folder…", title = "浏览文件夹…", group = "文件与编辑", icon = "file" },
	{ id = "reveal_active_file", label = "Files: Reveal active file", title = "文件：定位当前文件", group = "文件与编辑", icon = "file" },
	{ id = "reveal_cwd", label = "Files: Reveal directory", title = "文件：定位当前目录", group = "文件与编辑", icon = "file" },
	{ id = "files_pin", label = "Files: Pin folder / Follow block", title = "文件：固定目录 / 跟随当前块", group = "文件与编辑", icon = "file" },
	{ id = "files_upload", label = "Files: Upload files to remote folder…", title = "文件：上传到远程目录…", group = "文件与编辑", icon = "file" },
	{ id = "files_download", label = "Files: Download to this machine", title = "文件：下载到本机", group = "文件与编辑", icon = "file" },
	{ id = "files_filter", label = "Files: Filter…", title = "文件：筛选文件…", group = "文件与编辑", icon = "file" },
	{ id = "files_collapse_all", label = "Files: Collapse all", title = "文件：折叠全部目录", group = "文件与编辑", icon = "file" },
	{ id = "files_toggle_hidden", label = "Files: Show/hide hidden files", title = "文件：显示/隐藏隐藏文件", group = "文件与编辑", icon = "file" },
	{ id = "new_note", label = "New note", title = "新建笔记", group = "文件与编辑", icon = "file" },
	{ id = "session_note", label = "Session note", title = "打开会话笔记", group = "文件与编辑", icon = "file" },
	{ id = "pane_note", label = "Block note", title = "打开块笔记", group = "文件与编辑", icon = "file" },
	{ id = "reopen_note", label = "Reopen closed note", title = "重新打开已关闭的笔记", group = "文件与编辑", icon = "file" },
	{ id = "save", label = "Save", title = "保存文件", group = "文件与编辑", icon = "file" },
	{ id = "save_as", label = "Save as…", title = "另存为…", group = "文件与编辑", icon = "file" },
	{ id = "revert", label = "Revert to saved", title = "恢复到已保存版本", group = "文件与编辑", icon = "file" },
	{ id = "toggle_source", label = "Toggle Markdown source", title = "切换 Markdown 源码/预览", group = "文件与编辑", icon = "file" },
	{ id = "go_to_line", label = "Go to line…", title = "跳转到指定行…", group = "文件与编辑", icon = "file" },
	{ id = "toggle_wrap", label = "Wrap lines", title = "切换自动换行", group = "文件与编辑", icon = "file" },
	{ id = "next_change", label = "Next change", title = "下一处改动", group = "文件与编辑", icon = "file" },
	{ id = "previous_change", label = "Previous change", title = "上一处改动", group = "文件与编辑", icon = "file" },
	{ id = "fold_all", label = "Fold all", title = "全部折叠", group = "文件与编辑", icon = "file" },
	{ id = "unfold_all", label = "Unfold all", title = "全部展开", group = "文件与编辑", icon = "file" },
	{ id = "reopen_with_encoding", label = "Reopen with encoding…", title = "使用指定编码重新打开…", group = "文件与编辑", icon = "file" },
	{ id = "line_endings", label = "Convert line endings…", title = "转换换行符（LF/CRLF）…", group = "文件与编辑", icon = "file" },
	{ id = "reveal_file", label = reveal_file_label, title = reveal_file_title, group = "文件与编辑", icon = "file" },
	{ id = "open_file_outside", label = "Open file in default app", title = "使用默认应用打开文件", group = "文件与编辑", icon = "file" },
	{ id = "copy_file_path", label = "Copy file path", title = "复制文件路径", group = "文件与编辑", icon = "file" },

	-- ── Git ──
	{ id = "new_git_block", label = "New git block", title = "新建 Git 块", group = "Git", icon = "branch" },
	{ id = "review_changes", label = "Review changes", title = "审阅代码改动", group = "Git", icon = "branch" },

	-- ── 数据库 ──
	{ id = "new_database", label = "New database…", title = "新建数据库…", group = "数据库" },
	{ id = "new_memory_database", label = "New in-memory database", title = "新建内存数据库", group = "数据库" },
	{ id = "open_database", label = "Open database…", title = "打开数据库…", group = "数据库" },
	{ id = "open_database_read_only", label = "Open database read-only…", title = "以只读方式打开数据库…", group = "数据库" },
	{ id = "open_recent_database", label = "Open recent database", title = "打开最近使用的数据库", group = "数据库" },

	-- ── 笔记本与白板 ──
	{ id = "new_notebook", label = "New notebook", title = "新建 Jupyter 笔记本", group = "笔记本与白板" },
	{ id = "open_notebook", label = "Open notebook…", title = "打开 Jupyter 笔记本…", group = "笔记本与白板" },
	{ id = "new_board_block", label = "New board block", title = "新建任务看板块", group = "笔记本与白板" },
	{ id = "open_board", label = "Open board…", title = "打开任务看板…", group = "笔记本与白板" },
	{ id = "open_as_board", label = "Open as board", title = "以看板视图打开当前文档", group = "笔记本与白板" },
	{ id = "new_canvas_block", label = "New canvas block", title = "新建白板画布块", group = "笔记本与白板" },
	{ id = "open_canvas", label = "Open canvas file…", title = "打开白板文件…", group = "笔记本与白板" },

	-- ── 浏览器与画中画 ──
	{ id = "new_browser_block", label = "New browser block…", title = "新建浏览器块…", group = "浏览器与画中画" },
	{ id = "open_url_in_split", label = "Open URL in split", title = "在分屏中打开链接", group = "浏览器与画中画" },
	{ id = "new_browser_pip", label = "New browser picture in picture", title = "新建画中画浏览器", group = "浏览器与画中画" },
	{ id = "open_url_in_pip", label = "Open URL in picture in picture", title = "在画中画中打开链接", group = "浏览器与画中画" },
	{ id = "focus_address", label = "Focus address field", title = "聚焦浏览器地址栏", group = "浏览器与画中画" },
	{ id = "inspect_page", label = "Inspect page", title = "检查网页元素", group = "浏览器与画中画" },
	{ id = "pip", label = "Picture in picture", title = "切换画中画悬浮", group = "浏览器与画中画" },
	{ id = "pip_over", label = "Picture in picture over…", title = "悬浮画中画到指定块上方…", group = "浏览器与画中画" },
	{ id = "pip_stash_all", label = "Hide pictures in picture", title = "隐藏/恢复全部画中画", group = "浏览器与画中画" },
	{ id = "pip_dock_left", target = "pip_dock:left", label = "Dock picture in picture left", title = "将画中画停靠到左侧", group = "浏览器与画中画" },
	{ id = "pip_dock_right", target = "pip_dock:right", label = "Dock picture in picture right", title = "将画中画停靠到右侧", group = "浏览器与画中画" },
	{ id = "pip_dock_up", target = "pip_dock:up", label = "Dock picture in picture up", title = "将画中画停靠到上方", group = "浏览器与画中画" },
	{ id = "pip_dock_down", target = "pip_dock:down", label = "Dock picture in picture down", title = "将画中画停靠到下方", group = "浏览器与画中画" },
	{ id = "pip_corner_tl", target = "pip_corner:top_left", label = "Move picture in picture to top left", title = "将画中画移至左上角", group = "浏览器与画中画" },
	{ id = "pip_corner_tr", target = "pip_corner:top_right", label = "Move picture in picture to top right", title = "将画中画移至右上角", group = "浏览器与画中画" },
	{ id = "pip_corner_bl", target = "pip_corner:bottom_left", label = "Move picture in picture to bottom left", title = "将画中画移至左下角", group = "浏览器与画中画" },
	{ id = "pip_corner_br", target = "pip_corner:bottom_right", label = "Move picture in picture to bottom right", title = "将画中画移至右下角", group = "浏览器与画中画" },

	-- ── 外观与布局 ──
	{ id = "theme", label = "Change theme…", title = "更改配色主题…", group = "外观与布局" },
	{ id = "interface_style", label = "Change interface style…", title = "更改界面风格（布局/材质/密度）…", group = "外观与布局" },
	{ id = "appearance_system", target = "appearance:system", label = "System appearance", title = "外观：跟随系统", group = "外观与布局" },
	{ id = "appearance_light", target = "appearance:light", label = "Light appearance", title = "外观：浅色模式", group = "外观与布局" },
	{ id = "appearance_dark", target = "appearance:dark", label = "Dark appearance", title = "外观：深色模式", group = "外观与布局" },
	{ id = "opacity", label = "Change opacity…", title = "调整窗口不透明度…", group = "外观与布局" },
	{ id = "blur", label = "Change blur…", title = "调整背景模糊度…", group = "外观与布局" },
	{ id = "increase_font_size", label = "Increase font size", title = "增大字号", group = "外观与布局" },
	{ id = "decrease_font_size", label = "Decrease font size", title = "减小字号", group = "外观与布局" },
	{ id = "reset_font_size", label = "Reset font size", title = "重置默认字号", group = "外观与布局" },
	{ id = "next_layout", label = "Next layout", title = "切换到下一个布局", group = "外观与布局" },
	{ id = "layout_rail", target = "layout:rail", label = "Layout: Rail", title = "布局：左侧边栏（Rail）", group = "外观与布局" },
	{ id = "layout_float", target = "layout:float", label = "Layout: Float", title = "布局：悬浮胶囊（Float）", group = "外观与布局" },
	{ id = "layout_tiles", target = "layout:tiles", label = "Layout: Tiles", title = "布局：卡片平铺（Tiles）", group = "外观与布局" },
	{ id = "layout_studio", target = "layout:studio", label = "Layout: Studio", title = "布局：工作室（Studio）", group = "外观与布局" },
	{ id = "layout_dock", target = "layout:dock", label = "Layout: Dock", title = "布局：底部停靠（Dock）", group = "外观与布局" },
	{ id = "toggle_tab_orientation", label = "Toggle tab orientation", title = "切换横向/纵向标签栏", group = "外观与布局" },
	{ id = "tabs_horizontal", target = "tabs:horizontal", label = "Horizontal tabs", title = "标签栏：顶部横向", group = "外观与布局" },
	{ id = "tabs_vertical", target = "tabs:vertical", label = "Vertical tabs", title = "标签栏：左侧纵向", group = "外观与布局" },
	{ id = "toggle_sidebar", label = "Show/hide sidebar", title = "显示/隐藏侧边栏", group = "外观与布局" },
	{ id = "pane_headers_never", target = "pane_headers:never", label = "Pane headers: Never", title = "块标题栏：从不显示", group = "外观与布局" },
	{ id = "pane_headers_split", target = "pane_headers:split", label = "Pane headers: When split", title = "块标题栏：分屏时显示", group = "外观与布局" },
	{ id = "pane_headers_always", target = "pane_headers:always", label = "Pane headers: Always", title = "块标题栏：始终显示", group = "外观与布局" },

	-- ── 小组件与提示符 ──
	{ id = "toggle_widget_bar", label = "Show/hide widget bar", title = "显示/隐藏小组件栏", group = "小组件与提示符" },
	{ id = "edit_widgets", label = "Edit widgets…", title = "编辑小组件…", group = "小组件与提示符" },
	{ id = "widget_look_plain", target = "widget_look:plain", label = "Widget bar style: Plain", title = "小组件栏样式：简洁（Plain）", group = "小组件与提示符" },
	{ id = "widget_look_pills", target = "widget_look:pills", label = "Widget bar style: Pills", title = "小组件栏样式：胶囊（Pills）", group = "小组件与提示符" },
	{ id = "widget_look_outline", target = "widget_look:outline", label = "Widget bar style: Outline", title = "小组件栏样式：描边（Outline）", group = "小组件与提示符" },
	{ id = "widget_look_divided", target = "widget_look:divided", label = "Widget bar style: Divided", title = "小组件栏样式：分隔线（Divided）", group = "小组件与提示符" },
	{ id = "native_prompt", label = "Native prompt", title = "切换：原生命令提示符", group = "小组件与提示符" },
	{ id = "prompt_style", label = "Prompt style…", title = "更改提示符样式…", group = "小组件与提示符" },
	{ id = "prompt_segments", label = "Prompt segments…", title = "配置提示符分段…", group = "小组件与提示符" },
	{ id = "prompt_collapse", label = "Collapse past prompts", title = "切换：折叠历史提示符", group = "小组件与提示符" },
	{ id = "prompt_part_palette", target = "prompt_part:palette", label = "Prompt: next colors", title = "提示符：切换配色", group = "小组件与提示符" },
	{ id = "prompt_part_fill", target = "prompt_part:fill", label = "Prompt: next fill", title = "提示符：切换填充样式", group = "小组件与提示符" },
	{ id = "prompt_part_shape", target = "prompt_part:shape", label = "Prompt: next shape", title = "提示符：切换外形", group = "小组件与提示符" },
	{ id = "prompt_part_frame", target = "prompt_part:frame", label = "Prompt: next frame", title = "提示符：切换边框", group = "小组件与提示符" },
	{ id = "prompt_part_line_end", target = "prompt_part:line_end", label = "Prompt: frame line end on or off", title = "提示符：开关行尾边框", group = "小组件与提示符" },
	{ id = "prompt_part_gap", target = "prompt_part:gap", label = "Prompt: next gap", title = "提示符：切换间距", group = "小组件与提示符" },
	{ id = "prompt_part_char", target = "prompt_part:char", label = "Prompt: next prompt character", title = "提示符：切换引导符号", group = "小组件与提示符" },
	{ id = "prompt_part_separator", target = "prompt_part:separator", label = "Prompt: next separators", title = "提示符：切换分隔符", group = "小组件与提示符" },
	{ id = "prompt_part_git", target = "prompt_part:git", label = "Prompt: next git format", title = "提示符：切换 Git 显示格式", group = "小组件与提示符" },
	{ id = "prompt_part_dir", target = "prompt_part:dir", label = "Prompt: next directory format", title = "提示符：切换目录显示格式", group = "小组件与提示符" },
	{ id = "prompt_part_icons", target = "prompt_part:icons", label = "Prompt: icons on or off", title = "提示符：开关图标", group = "小组件与提示符" },
	{ id = "prompt_part_clock", target = "prompt_part:clock", label = "Prompt: next clock", title = "提示符：切换时钟格式", group = "小组件与提示符" },

	-- ── 智能体与 Carly ──
	{ id = "carly", label = "Ask Carly…", title = "询问 Carly 助手…", group = "智能体与 Carly", icon = "sparkle" },
	{ id = "carly_new_conversation", label = "Carly: New conversation", title = "Carly：新建对话", group = "智能体与 Carly", icon = "sparkle" },
	{ id = "carly_tasks", label = "Carly: Scheduled tasks", title = "Carly：定时任务", group = "智能体与 Carly", icon = "sparkle" },
	{ id = "new_carly_block", label = "New Carly block", title = "新建 Carly 块", group = "智能体与 Carly", icon = "sparkle" },
	{ id = "surface_headings_auto", target = "surface_headings:auto", label = "Markdown headings: Automatic", title = "Markdown 标题样式：自动", group = "智能体与 Carly" },
	{ id = "surface_headings_annotated", target = "surface_headings:annotated", label = "Markdown headings: Annotated", title = "Markdown 标题样式：带标注", group = "智能体与 Carly" },
	{ id = "surface_headings_sized", target = "surface_headings:sized", label = "Markdown headings: Sized", title = "Markdown 标题样式：分级字号", group = "智能体与 Carly" },
	{ id = "surface_diffs", label = "Edits: inline or split", title = "切换编辑差异视图：行内/并排", group = "智能体与 Carly" },
	{ id = "surface_fold", label = "Fold tool calls", title = "切换：折叠工具调用", group = "智能体与 Carly" },
	{ id = "expand_thoughts", label = "Expand thoughts", title = "切换：展开思考过程", group = "智能体与 Carly" },
	{ id = "composer_text", label = "Composer: plain text or Markdown", title = "切换输入框模式：纯文本/Markdown", group = "智能体与 Carly" },
	{ id = "chat_reader", target = "chat:reader", label = "Chat style: Reader", title = "对话样式：阅读器（Reader）", group = "智能体与 Carly" },
	{ id = "chat_spine", target = "chat:spine", label = "Chat style: Spine", title = "对话样式：时间轴（Spine）", group = "智能体与 Carly" },
	{ id = "chat_console", target = "chat:console", label = "Chat style: Console", title = "对话样式：控制台（Console）", group = "智能体与 Carly" },
	{ id = "inbox", label = "Show needs-attention inbox", title = "打开待关注通知中心", group = "智能体与 Carly" },
	{ id = "clear_inbox", label = "Clear needs-attention inbox", title = "清空待关注通知", group = "智能体与 Carly" },
	{ id = "clawdi", label = "Desktop pet (Clawdi)", title = "切换桌面宠物（Clawdi）", group = "智能体与 Carly" },

	-- ── 远程主机与云 ──
	{ id = "switch_host", label = "Switch host…", title = "切换主机…", group = "远程主机与云" },
	{ id = "switch_host_window", label = "Switch host window…", title = "切换主机窗口…", group = "远程主机与云" },
	{ id = "add_remote_host", label = "Add remote host…", title = "添加远程主机…", group = "远程主机与云" },
	{ id = "connect_mobile", label = "Connect from mobile…", title = "从手机端连接…", group = "远程主机与云" },
	{ id = "new_session_on_host", label = "New session on host…", title = "在指定主机上新建会话…", group = "远程主机与云" },
	{ id = "disconnect_host", label = "Disconnect from host…", title = "断开远程主机连接…", group = "远程主机与云" },
	{ id = "forget_host", label = "Forget saved host…", title = "移除已保存主机…", group = "远程主机与云" },
	{ id = "update_remote_host", label = "Update remote host…", title = "更新远程主机服务…", group = "远程主机与云" },
	{ id = "send_to_cloud", label = "Send to cloud", title = "发送到云端", group = "远程主机与云" },
	{ id = "bring_back_from_cloud", label = "Bring back from cloud", title = "从云端拉回本地", group = "远程主机与云" },
	{ id = "cloud_environment", label = "Cloud environment…", title = "云端环境设置…", group = "远程主机与云" },
	{ id = "set_up_cloud_environment", label = "Set up cloud environment…", title = "配置云端环境…", group = "远程主机与云" },

	-- ── 设置、账号与工具管理 ──
	{ id = "preferences", label = "Settings…", title = "设置…", group = "设置与插件" },
	{ id = "open_config", label = "Open settings.json", title = "打开配置文件（settings.json）", group = "设置与插件" },
	{ id = "reload_config", label = "Reload settings", title = "重新加载设置", group = "设置与插件" },
	{ id = "reload_plugins", label = "Reload plugins", title = "重新加载插件", group = "设置与插件" },
	{ id = "open_logs", label = "Open logs and app state", title = "打开日志与应用状态目录", group = "设置与插件" },
	{ id = "open_app_data", label = "Open app data folder", title = "打开应用数据目录", group = "设置与插件" },
	{ id = "macos_permissions", label = "Set up macOS permissions", title = "配置 macOS 系统权限", group = "设置与插件" },
	{ id = "sign_in", label = "Sign in to Stencil", title = "登录 Stencil 账号", group = "设置与插件" },
	{ id = "sign_out", label = "Sign out of Stencil", title = "退出 Stencil 账号", group = "设置与插件" },
	{ id = "check_for_updates", label = "Check for updates", title = "检查 Tern 更新", group = "设置与插件" },
	{ id = "restart_to_update", label = "Restart to update", title = "重启并安装更新", group = "设置与插件" },
	{ id = "restart_session_daemon", label = "Restart session daemon", title = "重启会话守护进程", group = "设置与插件" },
	{ id = "install_omp", label = "Install omp", title = "安装 omp", group = "设置与插件" },
	{ id = "check_omp_updates", label = "Check for omp updates", title = "检查 omp 更新", group = "设置与插件" },
	{ id = "stop_managing_omp", label = "Stop managing omp", title = "停止托管 omp", group = "设置与插件" },
	{ id = "install_ovnfs", label = "Install ovnfs", title = "安装 ovnfs", group = "设置与插件" },
	{ id = "check_ovnfs_updates", label = "Check for ovnfs updates", title = "检查 ovnfs 更新", group = "设置与插件" },
	{ id = "stop_managing_ovnfs", label = "Stop managing ovnfs", title = "停止托管 ovnfs", group = "设置与插件" },
	{ id = "install_abkit", label = "Install ABKit", title = "安装 ABKit", group = "设置与插件" },
	{ id = "check_abkit_updates", label = "Check for ABKit updates", title = "检查 ABKit 更新", group = "设置与插件" },
	{ id = "stop_managing_abkit", label = "Stop managing ABKit", title = "停止托管 ABKit", group = "设置与插件" },

	-- ── 调试与帮助 ──
	{ id = "show_commands", label = "Show all commands", title = "显示全部命令", group = "调试与帮助" },
	{ id = "screenshot", label = "Screenshot", title = "窗口截图", group = "调试与帮助" },
	{ id = "fps", label = "Debug: Show FPS", title = "调试：显示帧率（FPS）", group = "调试与帮助" },
	{ id = "devtools", label = "Toggle developer tools", title = "打开/关闭开发者工具", group = "调试与帮助" },
	{ id = "release_notes", label = "What's new: release notes", title = "查看更新日志", group = "调试与帮助" },
	{ id = "help", label = "Help & documentation", title = "帮助与文档", group = "调试与帮助" },
	{ id = "report_performance", label = "Report performance issue", title = "反馈性能问题", group = "调试与帮助" },
	{ id = "report_issue", label = "Report issue or feature request…", title = "提交问题反馈或功能建议…", group = "调试与帮助" },
}

for _, c in ipairs(builtin_commands) do
	local target = c.target or c.id
	local fallback_label = c.label
	safe_register_command({
		id = c.id,
		title = c.title,
		group = c.group,
		icon = c.icon,
		available = function(cx)
			return is_target_available(cx, target, fallback_label)
		end,
		run = function(cx)
			run_target(cx, target, fallback_label)
		end,
	})
end

tern.on("window_start", function(cx)
	refresh_action_index(cx)
end)
