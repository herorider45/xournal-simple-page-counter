
-- PassivePageCounter 1.1
-- Read-only page counter for Xournal++ 1.3.8
-- Display format: current page / total pages

local PLACEHOLDER_ID = "PAGE_COUNTER"
local POLL_INTERVAL_MS = 500

local last_displayed_value = nil

-- Import LuaGObject and GLib
local LuaGObject = require("LuaGObject")
local GLib = LuaGObject.require("GLib", "2.0")

-- Update the toolbar label
local function update_page_counter()

    local ok, document = pcall(app.getDocumentStructure)

    if not ok or type(document) ~= "table" then
        local display = "— / —"

        if display ~= last_displayed_value then
            app.setPlaceholderValue(PLACEHOLDER_ID, display)
            last_displayed_value = display
        end

        return true
    end

    local pages = document.pages or {}
    local total_pages = #pages
    local current_page = tonumber(document.currentPage) or 0

    local display

    if total_pages > 0
        and current_page >= 1
        and current_page <= total_pages then

        display = string.format(
            "[%d / %d]",
            current_page,
            total_pages
        )
    else
        display = "— / —"
    end

    -- Update only when the displayed value changes
    if display ~= last_displayed_value then
        app.setPlaceholderValue(PLACEHOLDER_ID,display)
        last_displayed_value = display
    end

    return true
end

-- Plugin initialization
function initUi()

    -- Register the read-only toolbar placeholder
    app.registerPlaceholder(
        PLACEHOLDER_ID,
        "Page counter (read-only)"
    )

    app.setPlaceholderValue(PLACEHOLDER_ID, "— / —")

    -- Initial update
    update_page_counter()

    -- Automatic refresh every 500 ms
    GLib.timeout_add(
        GLib.PRIORITY_DEFAULT,
        POLL_INTERVAL_MS,
        update_page_counter
    )
end

