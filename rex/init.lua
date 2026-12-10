-- Rex config. Tabs: cmd+1-9 (default), ctrl+shift+n/p for next/previous.
-- Import util functions
local util = require("util")

-- Panes
rex.bind("ctrl+shift+\\", "pane.split", { direction = "right" })
rex.bind("ctrl+shift+-", "pane.split", { direction = "down" })
rex.bind("ctrl+shift+m", "pane.zoom")
-- rex.bind("alt+w", "pane.close")
rex.bind("ctrl+shift+h", "pane.focus", { direction = "left" })
rex.bind("ctrl+shift+l", "pane.focus", { direction = "right" })
rex.bind("ctrl+shift+k", "pane.focus", { direction = "up" })
rex.bind("ctrl+shift+j", "pane.focus", { direction = "down" })

-- Tabs
rex.bind("ctrl+shift+n", "client.tab.next")
rex.bind("ctrl+shift+p", "client.tab.previous")

-- App
rex.bind("cmd+b", "client.sidebar.toggle")

-- Custom Actions

-- cmd+w: close pane/tab/window as usual, but if this is the last pane in the
-- last window, open a fresh default window first and then close the old one,
-- effectively resetting the session.
rex.action {
    name  = "smart_close",
    title = "Close (Reset Session if Last Pane)",
    run   = function(ctx, args)
        local view, err = rex.session.view {}
        if err ~= nil then error(err, 0) end

        local windows = view.windows or {}
        local blocks = 0
        for _, w in ipairs(windows) do
            for _, layer in ipairs(w.layers or {}) do
                blocks = blocks + #(layer.blocks or {})
            end
        end

        if #windows == 1 and blocks <= 1 then
            -- Last pane in the last window: create the replacement first so the
            -- session never ends up empty, then close the old window.
            local old_id = windows[1].window_id
            local _, nerr = rex.session.new_window {
                layout = rex.layout.block { flavor = "com.superlogical.terminal.shell" }
            }
            if nerr ~= nil then error(nerr, 0) end
            local _, cerr = rex.session.close_window { window_id = old_id }
            if cerr ~= nil then error(cerr, 0) end
            return
        end

        -- Otherwise behave like the default cmd+w.
        rex.client.queue("client.close")
    end,
}
rex.bind("cmd+w", "smart_close")

-- cmd+t: new tab that starts in $HOME. Splits are untouched, so they keep the
-- default behavior of starting in the directory of the pane they split from.
-- The Mac app tracks its selected tab itself and ignores the server's `focus`,
-- so after creating the window we ask the client directly (client.perform) to
-- switch to it, falling back to a queued goto if the client can't answer.
rex.action {
    name  = "new_home_tab",
    title = "New Tab in Home Directory",
    run   = function(ctx, args)
        local before, verr = rex.session.view {}
        if verr ~= nil then error(verr, 0) end
        local existing = {}
        for _, w in ipairs(before.windows or {}) do existing[w.window_id] = true end

        local _, nerr = rex.session.new_window {
            layout = rex.layout.block {
                flavor  = "com.superlogical.terminal.shell",
                options = { cwd = os.getenv("HOME") },
            },
        }
        if nerr ~= nil then error(nerr, 0) end

        -- Find the new window's tab index (1-based) by diffing window IDs.
        local after, aerr = rex.session.view {}
        if aerr ~= nil then error(aerr, 0) end
        local index = -1
        for i, w in ipairs(after.windows or {}) do
            if not existing[w.window_id] then
                index = i
                break
            end
        end

        -- Your Rex build doesn't expose the rex.client.<method> sugar, so call
        -- the server method client.perform directly via rex.call. pcall keeps
        -- any failure from surfacing as an error popup; we just fall back.
        local ok, res, perr = pcall(rex.call, "client.perform", {
            client_id  = ctx.client_id,
            action     = "client.tab.goto",
            args       = { index = index },
            timeout_ms = 1500,
        })
        if not ok or res == nil or perr ~= nil then
            rex.client.queue("client.tab.goto", { index = index })
        end
    end,
}
rex.bind("cmd+t", "new_home_tab")

-- ctrl+shift+r: open the built-in rename tab/window popup.
rex.bind("ctrl+shift+r", "client.tab.rename")
