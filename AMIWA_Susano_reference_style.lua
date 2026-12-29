local Menu = {}
Menu.Visible = false
Menu.CurrentCategory = 2
Menu.CurrentPage = 1
Menu.ItemsPerPage = 8
Menu.scrollbarY = nil
Menu.scrollbarHeight = nil
Menu.OpenedCategory = nil
Menu.CurrentItem = 1
Menu.CurrentTab = 1
Menu.ItemScrollOffset = 0
Menu.CategoryScrollOffset = 0
Menu.EditorDragging = false
Menu.EditorDragOffsetX = 0
Menu.EditorDragOffsetY = 0
Menu.EditorMode = false
Menu.ShowSnowflakes = false
Menu.SelectorY = 0
Menu.CategorySelectorY = 0
Menu.TabSelectorX = 0
Menu.TabSelectorWidth = 0
Menu.SmoothFactor = 0.24
Menu.GradientType = 1
Menu.ScrollbarPosition = 2

Menu.LoadingBarAlpha = 0.0
Menu.KeySelectorAlpha = 0.0
Menu.KeybindsInterfaceAlpha = 0.0

Menu.LoadingProgress = 0.0
Menu.IsLoading = true
Menu.LoadingComplete = false
Menu.LoadingStartTime = nil
Menu.LoadingDuration = 3000

Menu.SelectingKey = false
Menu.SelectedKey = nil
Menu.SelectedKeyName = nil

Menu.SelectingBind = false
Menu.BindingItem = nil
Menu.BindingKey = nil
Menu.BindingKeyName = nil

Menu.ShowKeybinds = false


Menu.CurrentTopTab = 1
Menu._usingDefaultCategories = true
Menu.Categories = {
    { name = "Main Menu" },
    { name = "Player",        hasTabs = true, tabs = { { name = "General", items = {} } } },
    { name = "Online",        hasTabs = true, tabs = { { name = "General", items = {} } } },
    { name = "Visual",        hasTabs = true, tabs = { { name = "General", items = {} } } },
    { name = "Combat",        hasTabs = true, tabs = { { name = "General", items = {} } } },
    { name = "Vehicle",       hasTabs = true, tabs = { { name = "General", items = {} } } },
    { name = "Miscellaneous", hasTabs = true, tabs = {
        { name = "General", items = {} },
        { name = "Anti-Cheat", items = {} },
        { name = "Server", items = {} },
    } },
    { name = "Settings",      hasTabs = true, tabs = {
        { name = "General", items = {
            { name = "Menu Position",       type = "selector", options = { "Left", "Right" }, selected = 2 },
            { name = "Vertical Position",   type = "selector", options = { "Auto", "Top", "Middle", "Bottom" }, selected = 1 },
            { name = "Scroll Bar Position", type = "selector", options = { "Right", "Left" }, selected = 2 },
            { name = "Menu Size",           type = "slider",   value = 100, min = 80, max = 150, step = 5 },
            { name = "Smooth Menu",         type = "slider",   value = 24,  min = 5,  max = 50,  step = 1 },
            { name = "Gradient",            type = "selector", options = { "1", "2" }, selected = 1 },
            { name = "Change Menu Keybind", type = "action" },
        } },
    } },
}

function Menu.UpdateCategoriesFromTopTab()
    if not Menu.TopLevelTabs then return end
    local currentTop = Menu.TopLevelTabs[Menu.CurrentTopTab]
    if not currentTop then return end

    Menu._usingDefaultCategories = false
    Menu.Categories = {}
    table.insert(Menu.Categories, { name = currentTop.name })
    for _, cat in ipairs(currentTop.categories) do
        table.insert(Menu.Categories, cat)
    end
    
    Menu.CurrentCategory = 2
    Menu.CategoryScrollOffset = 0
    Menu.OpenedCategory = nil
    
    if currentTop.autoOpen then
        Menu.OpenedCategory = 2
        Menu.CurrentTab = 1
        Menu.ItemScrollOffset = 0
        Menu.CurrentItem = 1
    end
end

Menu.Banner = {
    enabled = true,
    imageUrl = "https://cdn.phototourl.com/anon/2026-12-29-3fe99b26-569f-4797-809e-b93664fbcd5a.png",
    fallbackText = "DONT FUCK WITH AMIWA",
    height = 104
}

Menu.BrandStripHeight = 22
Menu.BrandText = "AMIWA MENU"

Menu.bannerTexture = nil
Menu.bannerWidth = 0
Menu.bannerHeight = 0
Menu._loadingBannerUrl = nil

function Menu.LoadBannerTexture(url)
    if not url or url == "" then return end
    if not Susano or not Susano.HttpGet or not Susano.LoadTextureFromBuffer then return end
    if Menu._loadingBannerUrl == url and Menu.bannerTexture then return end
    Menu._loadingBannerUrl = url

    local function fetchBanner()
        pcall(function()
            local status, body = Susano.HttpGet(url)
            if status == 200 and type(body) == "string" and #body > 0 then
                local textureId, width, height = Susano.LoadTextureFromBuffer(body)
                if textureId and textureId ~= 0 and width and height and width > 0 and height > 0 then
                    if Menu.bannerTexture and Susano.ReleaseTexture then
                        Susano.ReleaseTexture(Menu.bannerTexture)
                    end
                    Menu.bannerTexture = textureId
                    Menu.bannerWidth = width
                    Menu.bannerHeight = height
                end
            end
        end)
    end

    if CreateThread then
        CreateThread(fetchBanner)
    else
        fetchBanner()
    end
end

Menu.Colors = {
    HeaderPink = { r = 155, g = 165, b = 180 },
    SelectedBg = { r = 155, g = 165, b = 180 },
    TextWhite = { r = 255, g = 255, b = 255 },
    BackgroundDark = { r = 0, g = 0, b = 0 },
    FooterBlack = { r = 0, g = 0, b = 0 }
}

Menu.CurrentTheme = "Grxy"

function Menu.ApplyTheme(themeName)
    Menu.CurrentTheme = "Grxy"
    Menu.Colors.HeaderPink = { r = 155, g = 165, b = 180 }
    Menu.Colors.SelectedBg = { r = 155, g = 165, b = 180 }

    if Menu.Banner.enabled and Menu.Banner.imageUrl then
        Menu.LoadBannerTexture(Menu.Banner.imageUrl)
    end
end

Menu.Position = {
    x = 60,
    y = 54,
    width = 380,
    itemHeight = 31,
    mainMenuHeight = 26,
    headerHeight = 104,
    footerHeight = 26,
    footerSpacing = 0,
    mainMenuSpacing = 0,
    listPadX = 3,
    listPadY = 3,
    footerRadius = 0,
    itemRadius = 0,
    scrollbarWidth = 8,
    scrollbarPadding = 7,
    headerRadius = 0
}
Menu.Scale = 1.05
Menu.MenuSide = "Right"
Menu.VerticalPos = "Auto"

function Menu.GetScreenSize()
    if Susano and Susano.GetScreenWidth and Susano.GetScreenHeight then
        local sw = Susano.GetScreenWidth()
        local sh = Susano.GetScreenHeight()
        if sw and sh and sw > 0 and sh > 0 then
            return sw, sh
        end
    end
    if type(GetActiveScreenResolution) == "function" then
        local ok, sw, sh = pcall(GetActiveScreenResolution)
        if ok and sw and sh and sw > 0 and sh > 0 then
            return sw, sh
        end
    end
    return 1920, 1080
end

function Menu.ApplyMenuSide(side)
    local screenW, screenH = Menu.GetScreenSize()
    local scaledPos = Menu.GetScaledPosition()
    local margin = 60
    local sbSpace = scaledPos.scrollbarPadding + scaledPos.scrollbarWidth
    if side == "Right" then
        Menu.MenuSide = "Right"
        if Menu.ScrollbarPosition == 2 then
            Menu.Position.x = math.max(0, screenW - margin - scaledPos.width - sbSpace)
        else
            Menu.Position.x = math.max(0, screenW - margin - scaledPos.width)
        end
    else
        Menu.MenuSide = "Left"
        if Menu.ScrollbarPosition == 1 then
            Menu.Position.x = margin + sbSpace
        else
            Menu.Position.x = margin
        end
    end

    local _, fullHeight = Menu.GetLayoutSegments()
    local panelH = (fullHeight and fullHeight > 0) and fullHeight or 494
    local vMode = Menu.VerticalPos or "Auto"
    if vMode == "Auto" then
        vMode = (Menu.MenuSide == "Right") and "Middle" or "Top"
    end

    if vMode == "Middle" then
        Menu.Position.y = math.max(54, math.floor((screenH - panelH) * 0.48))
    elseif vMode == "Bottom" then
        Menu.Position.y = math.max(54, screenH - margin - panelH)
    else
        Menu.Position.y = 54
    end

    Menu.SelectorY = 0
    Menu.CategorySelectorY = 0
    Menu.scrollbarY = nil
    Menu.TabSelectorX = 0
    Menu.TopTabSelectorX = nil
end

local function applySelectorSetting(item)
    if not (item and item.options) then return end
    local val = item.options[item.selected or 1]
    if not val then return end
    if item.name == "Menu Theme" then
        Menu.ApplyTheme(val)
    elseif item.name == "Gradient" then
        Menu.GradientType = tonumber(val) or 1
    elseif item.name == "Scroll Bar Position" then
        Menu.ScrollbarPosition = (val == "Left") and 1 or 2
        Menu.ApplyMenuSide(Menu.MenuSide)
    elseif item.name == "Menu Position" then
        Menu.ApplyMenuSide(val)
    elseif item.name == "Vertical Position" then
        Menu.VerticalPos = val
        Menu.ApplyMenuSide(Menu.MenuSide)
    end
end

function Menu.GetScaledPosition()
    local scale = Menu.Scale or 1.0
    local function S(v) return math.floor(v * scale + 0.5) end
    return {
        x = Menu.Position.x,
        y = Menu.Position.y,
        width = S(Menu.Position.width),
        itemHeight = S(Menu.Position.itemHeight),
        mainMenuHeight = S(Menu.Position.mainMenuHeight),
        headerHeight = S(Menu.Position.headerHeight),
        footerHeight = S(Menu.Position.footerHeight),
        footerSpacing = S(Menu.Position.footerSpacing),
        mainMenuSpacing = S(Menu.Position.mainMenuSpacing),
        listPadX = math.max(2, S(Menu.Position.listPadX or 3)),
        listPadY = math.max(2, S(Menu.Position.listPadY or 3)),
        footerRadius = Menu.Position.footerRadius * scale,
        itemRadius = Menu.Position.itemRadius * scale,
        scrollbarWidth = math.max(8, S(Menu.Position.scrollbarWidth)),
        scrollbarPadding = S(Menu.Position.scrollbarPadding),
        headerRadius = Menu.Position.headerRadius * scale
    }
end

local function tryLoadFont(paths, sizePx)
    if not (Susano and Susano.LoadFont) then
        return nil
    end
    for _, path in ipairs(paths) do
        local fontId = Susano.LoadFont(path, sizePx)
        if fontId then
            return fontId
        end
    end
    return nil
end

local bannerFont = tryLoadFont({
    "C:/Windows/Fonts/impact.ttf",
    "C:/Windows/Fonts/arialbd.ttf",
}, 32)

local uiFont = tryLoadFont({
    "C:/Windows/Fonts/seguisb.ttf",
    "C:/Windows/Fonts/arialbd.ttf",
    "C:/Windows/Fonts/arial.ttf",
}, 16)

local smallFont = tryLoadFont({
    "C:/Windows/Fonts/seguisb.ttf",
    "C:/Windows/Fonts/arialbd.ttf",
    "C:/Windows/Fonts/arial.ttf",
}, 15)

local textWidthCache = {}
function Menu.GetTextWidth(text, sizePx, fontId)
    text = tostring(text or "")
    sizePx = sizePx or 15
    local activeFont = fontId or uiFont
    local key = text .. "|" .. tostring(math.floor(sizePx + 0.5)) .. "|" .. tostring(activeFont or 0)
    if textWidthCache[key] then
        return textWidthCache[key]
    end
    if Susano and Susano.GetTextWidth then
        if activeFont and Susano.PushFont then
            Susano.PushFont(activeFont)
        end
        local w = Susano.GetTextWidth(text, sizePx)
        if activeFont and Susano.PopFont then
            Susano.PopFont()
        end
        if w and w > 0 then
            textWidthCache[key] = w
            return w
        end
    end
    return #text * (sizePx * 0.54)
end

local function normalizeRGBA(r, g, b, a)
    r = r or 1.0
    g = g or 1.0
    b = b or 1.0
    a = a or 1.0
    if r > 1.0 then r = r / 255.0 end
    if g > 1.0 then g = g / 255.0 end
    if b > 1.0 then b = b / 255.0 end
    if a > 1.0 then a = a / 255.0 end
    return r, g, b, a
end

function Menu.DrawRect(x, y, width, height, r, g, b, a)
    r, g, b, a = normalizeRGBA(r, g, b, a)
    if Susano and Susano.DrawRectFilled then
        Susano.DrawRectFilled(x, y, width, height, r, g, b, a, 0.0)
    elseif Susano and Susano.DrawFilledRect then
        Susano.DrawFilledRect(x, y, width, height, r, g, b, a)
    elseif Susano and Susano.FillRect then
        Susano.FillRect(x, y, width, height, r, g, b, a)
    elseif Susano and Susano.DrawRect then
        Susano.DrawRect(x, y, width, height, r, g, b, a, 1.0, 0.0)
    end
end

function Menu.DrawText(x, y, text, size_px, r, g, b, a, fontId, unscaled)
    local scale = unscaled and 1.0 or (Menu.Scale or 1.0)
    local scaledSize = (size_px or 14) * scale
    r, g, b, a = normalizeRGBA(r, g, b, a)
    local activeFont = fontId or uiFont
    if activeFont then
        Susano.DrawText(x, y, tostring(text or ""), scaledSize, r, g, b, a, activeFont)
    else
        Susano.DrawText(x, y, tostring(text or ""), scaledSize, r, g, b, a)
    end
end

local function drawShadowText(x, y, text, size_px, r, g, b, a, fontId)
    local rN, gN, bN, aN = normalizeRGBA(r, g, b, a)
    Menu.DrawText(x + 1, y + 1, text, size_px, 0.0, 0.0, 0.0, aN * 0.65, fontId)
    Menu.DrawText(x, y, text, size_px, rN, gN, bN, aN, fontId)
end

local function drawSoftShadow(x, y, w, h)
    if not (Susano and Susano.DrawRoundedRectFilled) then return end
    local layers = {
        { pad = 8, alpha = 0.025 },
        { pad = 6, alpha = 0.035 },
        { pad = 4, alpha = 0.055 },
        { pad = 2, alpha = 0.085 },
        { pad = 1, alpha = 0.130 },
    }
    for _, l in ipairs(layers) do
        local p = l.pad
        Susano.DrawRoundedRectFilled(x - p, y - p + 1, w + p * 2, h + p * 2, p + 2.0, 0.0, 0.0, 0.0, l.alpha)
    end
end

local function computeBannerRect(texW, texH, boxX, boxY, boxW, boxH)
    local texAspect = texW / texH
    local dw, dh
    if texAspect >= 2.0 then
        dw = boxW * 0.86
        dh = dw / texAspect
    else
        local s = math.min((boxW * 0.88) / texW, (boxH * 0.88) / texH)
        dw = texW * s
        dh = texH * s
    end
    return boxX + (boxW - dw) * 0.5, boxY + (boxH - dh) * 0.5, dw, dh
end

function Menu.DrawHeader()
    local scaledPos = Menu.GetScaledPosition()
    local scale = Menu.Scale or 1.0
    local x, y, width = scaledPos.x, scaledPos.y, scaledPos.width
    local bannerHeight = Menu.Banner.enabled and math.floor(Menu.Banner.height * scale + 0.5) or scaledPos.headerHeight
    local subH = math.floor((Menu.BrandStripHeight or 24) * scale + 0.5)

    -- 1. Pure black banner + centered banner image (or fallback text)
    Menu.DrawRect(x, y, width, bannerHeight, 0.0, 0.0, 0.0, 0.99)
    if Menu.Banner.enabled and Menu.bannerTexture and Menu.bannerWidth > 0 and Menu.bannerHeight > 0 then
        local drawImage = Susano and (Susano.DrawImage or Susano.DrawTexture)
        if drawImage then
            local dx, dy, dw, dh = computeBannerRect(Menu.bannerWidth, Menu.bannerHeight, x, y, width, bannerHeight)
            if Susano.WithClipRect then
                Susano.WithClipRect(x, y, width, bannerHeight, function()
                    pcall(drawImage, Menu.bannerTexture, dx, dy, dw, dh, 1.0, 1.0, 1.0, 1.0)
                end)
            else
                pcall(drawImage, Menu.bannerTexture, x, y, width, bannerHeight)
            end
        end
    else
        local bannerText = Menu.Banner.fallbackText or "DONT FUCK WITH AMIWA"
        local bannerSize = (bannerFont and 28 or 22) * scale
        if Susano and Susano.DrawTextCentered then
            local textY = y + (bannerHeight - bannerSize) * 0.5
            if bannerFont then
                Susano.DrawTextCentered(x + width * 0.5, textY, bannerText, bannerSize, 0.96, 0.96, 0.96, 1.0, bannerFont)
            else
                Susano.DrawTextCentered(x + width * 0.5, textY, bannerText, bannerSize, 0.96, 0.96, 0.96, 1.0)
            end
        end
    end

    -- 2. "AMIWA MENU" subtitle bar directly beneath the banner
    if subH > 0 then
        local subY = y + bannerHeight
        if Susano and Susano.DrawRectGradient then
            Susano.DrawRectGradient(
                x, subY, width, subH,
                0.04, 0.04, 0.04, 0.97,
                0.04, 0.04, 0.04, 0.97,
                0.09, 0.09, 0.09, 0.97,
                0.09, 0.09, 0.09, 0.97,
                0.0
            )
        else
            Menu.DrawRect(x, subY, width, subH, 0.06, 0.06, 0.06, 0.97)
        end
        if Susano and Susano.DrawLine then
            Susano.DrawLine(x, subY, x + width, subY, 0.16, 0.16, 0.16, 0.95, 1.0)
            Susano.DrawLine(x, subY + subH - 1, x + width, subY + subH - 1, 0.20, 0.20, 0.20, 0.95, 1.0)
        end

        local brandText = Menu.BrandText or "AMIWA MENU"
        local smallSize = 13
        local scaledSmall = smallSize * scale
        local tw = Menu.GetTextWidth(brandText, scaledSmall, smallFont)
        drawShadowText(x + (width - tw) * 0.5, subY + (subH - scaledSmall) * 0.5 - 1, brandText, smallSize, 0.95, 0.95, 0.95, 1.0, smallFont)
    end
end

function Menu.DrawScrollbar(x, startY, visibleHeight, selectedIndex, totalItems, isMainMenu, menuWidth)
    if totalItems < 1 then
        return
    end

    local scaledPos = Menu.GetScaledPosition()
    local scale = Menu.Scale or 1.0
    local scrollbarWidth = scaledPos.scrollbarWidth
    local scrollbarPadding = scaledPos.scrollbarPadding
    local width = menuWidth or scaledPos.width

    local scrollbarX
    if Menu.ScrollbarPosition == 2 then
        scrollbarX = x + width + scrollbarPadding
    else
        scrollbarX = x - scrollbarWidth - scrollbarPadding
    end

    local scrollbarY = startY
    local scrollbarHeight = visibleHeight

    local adjustedIndex = selectedIndex
    if isMainMenu then
        adjustedIndex = selectedIndex - 1
    end
    adjustedIndex = math.max(1, math.min(totalItems, adjustedIndex))

    local pad = 2.0
    local innerH = math.max(4.0, scrollbarHeight - pad * 2)
    local ratio = math.min(1.0, Menu.ItemsPerPage / math.max(1, totalItems))
    local thumbHeight = math.max(math.floor(18 * scale + 0.5), innerH * ratio)
    if thumbHeight > innerH then thumbHeight = innerH end
    local progress = (totalItems > 1) and ((adjustedIndex - 1) / (totalItems - 1)) or 0.0
    local targetThumbY = scrollbarY + pad + (innerH - thumbHeight) * progress

    if not Menu.scrollbarY then
        Menu.scrollbarY = targetThumbY
    end
    if not Menu.scrollbarHeight then
        Menu.scrollbarHeight = thumbHeight
    end

    local smoothSpeed = Menu.SmoothFactor or 0.24
    Menu.scrollbarY = Menu.scrollbarY + (targetThumbY - Menu.scrollbarY) * smoothSpeed
    Menu.scrollbarHeight = Menu.scrollbarHeight + (thumbHeight - Menu.scrollbarHeight) * smoothSpeed
    if math.abs(Menu.scrollbarY - targetThumbY) < 0.25 then Menu.scrollbarY = targetThumbY end
    if math.abs(Menu.scrollbarHeight - thumbHeight) < 0.25 then Menu.scrollbarHeight = thumbHeight end

    if Susano and Susano.DrawRectFilled then
        Susano.DrawRectFilled(scrollbarX, scrollbarY, scrollbarWidth, scrollbarHeight, 0.04, 0.04, 0.04, 0.96, 1.0)
        if Susano.DrawRect then
            Susano.DrawRect(scrollbarX, scrollbarY, scrollbarWidth, scrollbarHeight, 0.18, 0.18, 0.18, 0.95, 1.0, 1.0)
        end
        Susano.DrawRectFilled(scrollbarX + pad, Menu.scrollbarY, scrollbarWidth - pad * 2, Menu.scrollbarHeight, 0.88, 0.88, 0.88, 0.98, 0.5)
    else
        Menu.DrawRect(scrollbarX, scrollbarY, scrollbarWidth, scrollbarHeight, 10, 10, 10, 245)
        Menu.DrawRect(scrollbarX + pad, Menu.scrollbarY, scrollbarWidth - pad * 2, Menu.scrollbarHeight, 224, 224, 224, 250)
    end
end

function Menu.DrawTabs(category, x, startY, width, tabHeight)
    local scale = Menu.Scale or 1.0
    if not category or not category.hasTabs or not category.tabs then
        return
    end

    if Susano and Susano.DrawRectGradient then
        Susano.DrawRectGradient(
            x, startY, width, tabHeight,
            0.09, 0.09, 0.09, 0.96,
            0.09, 0.09, 0.09, 0.96,
            0.04, 0.04, 0.04, 0.96,
            0.04, 0.04, 0.04, 0.96,
            0.0
        )
    else
        Menu.DrawRect(x, startY, width, tabHeight, 0.06, 0.06, 0.06, 0.96)
    end
    if Susano and Susano.DrawLine then
        Susano.DrawLine(x, startY + tabHeight - 1, x + width, startY + tabHeight - 1, 0.18, 0.18, 0.18, 0.95, 1.0)
    end

    local numTabs = #category.tabs
    if numTabs == 0 then return end
    local tabWidth = width / numTabs

    local selectedTabX = x + ((Menu.CurrentTab or 1) - 1) * tabWidth
    if Menu.TabSelectorX == 0 then
        Menu.TabSelectorX = selectedTabX
        Menu.TabSelectorWidth = tabWidth
    end
    local smoothSpeed = Menu.SmoothFactor or 0.24
    Menu.TabSelectorX = Menu.TabSelectorX + (selectedTabX - Menu.TabSelectorX) * smoothSpeed
    Menu.TabSelectorWidth = Menu.TabSelectorWidth + (tabWidth - Menu.TabSelectorWidth) * smoothSpeed
    if math.abs(Menu.TabSelectorX - selectedTabX) < 0.5 then Menu.TabSelectorX = selectedTabX end
    if math.abs(Menu.TabSelectorWidth - tabWidth) < 0.5 then Menu.TabSelectorWidth = tabWidth end

    local drawX = Menu.TabSelectorX
    local drawW = Menu.TabSelectorWidth
    if Susano and Susano.DrawRectGradient then
        Susano.DrawRectGradient(
            drawX, startY, drawW, tabHeight,
            0.24, 0.24, 0.24, 0.98,
            0.24, 0.24, 0.24, 0.98,
            0.14, 0.14, 0.14, 0.98,
            0.14, 0.14, 0.14, 0.98,
            0.0
        )
    else
        Menu.DrawRect(drawX, startY, drawW, tabHeight, 0.20, 0.20, 0.20, 0.98)
    end
    if Susano and Susano.DrawLine then
        Susano.DrawLine(drawX, startY, drawX + drawW, startY, 0.36, 0.36, 0.36, 0.95, 1.0)
        Susano.DrawLine(drawX, startY, drawX, startY + tabHeight, 0.36, 0.36, 0.36, 0.95, 1.0)
        Susano.DrawLine(drawX + drawW, startY, drawX + drawW, startY + tabHeight, 0.36, 0.36, 0.36, 0.95, 1.0)
        Susano.DrawLine(drawX, startY + tabHeight - 1, drawX + drawW, startY + tabHeight - 1, 0.78, 0.78, 0.78, 1.0, 2.0)
    end

    for i, tab in ipairs(category.tabs) do
        local tabX = x + (i - 1) * tabWidth
        local isSelected = (i == Menu.CurrentTab)
        local textSize = 13
        local scaledTextSize = textSize * scale
        local textWidth = Menu.GetTextWidth(tab.name, scaledTextSize, smallFont)
        local textX = tabX + (tabWidth - textWidth) * 0.5
        local textY = startY + (tabHeight - scaledTextSize) * 0.5 - 1
        local shade = isSelected and 0.95 or 0.72
        drawShadowText(textX, textY, tab.name, textSize, shade, shade, shade, 1.0, smallFont)
    end
end

local function findNextNonSeparator(items, startIndex, direction)
    local index = startIndex
    local attempts = 0
    local maxAttempts = #items

    while attempts < maxAttempts do
        index = index + direction
        if index < 1 then
            index = #items
        elseif index > #items then
            index = 1
        end

        if items[index] and not items[index].isSeparator then
            return index
        end

        attempts = attempts + 1
    end

    return startIndex
end

local function drawMetallicSelector(lx, selY, lw, rowH)
    if Susano and Susano.DrawRectGradient then
        if Menu.GradientType == 2 then
            Susano.DrawRectGradient(
                lx, selY, lw, rowH,
                0.34, 0.34, 0.34, 0.97,
                0.12, 0.12, 0.12, 0.70,
                0.08, 0.08, 0.08, 0.70,
                0.20, 0.20, 0.20, 0.97,
                0.0
            )
        else
            Susano.DrawRectGradient(
                lx, selY, lw, rowH,
                0.34, 0.34, 0.34, 0.97,
                0.34, 0.34, 0.34, 0.97,
                0.15, 0.15, 0.15, 0.97,
                0.15, 0.15, 0.15, 0.97,
                0.0
            )
        end
    else
        Menu.DrawRect(lx, selY, lw, rowH, 0.24, 0.24, 0.24, 0.97)
    end
    if Susano and Susano.DrawLine then
        Susano.DrawLine(lx, selY, lx + lw, selY, 0.72, 0.72, 0.72, 0.95, 1.0)
        Susano.DrawLine(lx, selY, lx, selY + rowH, 0.42, 0.42, 0.42, 0.90, 1.0)
        Susano.DrawLine(lx + lw - 1, selY, lx + lw - 1, selY + rowH, 0.42, 0.42, 0.42, 0.90, 1.0)
        Susano.DrawLine(lx, selY + rowH - 1, lx + lw, selY + rowH - 1, 0.28, 0.28, 0.28, 0.90, 1.0)
    end
end

function Menu.DrawItem(x, itemY, width, itemHeight, item, isSelected, skipBg)
    local scale = Menu.Scale or 1.0
    local textPadX = math.floor(12 * scale + 0.5)

    if item.isSeparator then
        if not skipBg then
            Menu.DrawRect(x, itemY, width, itemHeight, 0.02, 0.02, 0.02, 0.96)
        end

        if item.separatorText then
            local textSize = 13
            local scaledSize = textSize * scale
            local textY = itemY + (itemHeight - scaledSize) * 0.5 - 1
            local textWidth = Menu.GetTextWidth(item.separatorText, scaledSize, smallFont)
            local textX = x + (width - textWidth) * 0.5

            drawShadowText(textX, textY, item.separatorText, textSize, 0.85, 0.85, 0.85, 1.0, smallFont)

            local barY = math.floor(itemY + itemHeight * 0.5)
            local barSpacing = 8 * scale
            local barMaxLength = 70 * scale

            local leftBarX = math.max(x + textPadX, textX - barSpacing - barMaxLength)
            local leftBarWidth = (textX - barSpacing) - leftBarX
            if leftBarWidth > 2 then
                Menu.DrawRect(leftBarX, barY, leftBarWidth, 1, 0.35, 0.35, 0.35, 0.75)
            end

            local rightBarX = textX + textWidth + barSpacing
            local rightBarWidth = math.min(barMaxLength, (x + width - textPadX) - rightBarX)
            if rightBarWidth > 2 then
                Menu.DrawRect(rightBarX, barY, rightBarWidth, 1, 0.35, 0.35, 0.35, 0.75)
            end
        end
        return
    end

    if not skipBg then
        Menu.DrawRect(x, itemY, width, itemHeight, 0.02, 0.02, 0.02, 0.96)
        if Susano and Susano.DrawLine then
            Susano.DrawLine(x + 1, itemY + itemHeight - 1, x + width - 1, itemY + itemHeight - 1, 0.12, 0.12, 0.12, 0.50, 1.0)
        end
        if isSelected then
            if Menu.SelectorY == 0 then Menu.SelectorY = itemY end
            Menu.SelectorY = Menu.SelectorY + (itemY - Menu.SelectorY) * (Menu.SmoothFactor or 0.24)
            if math.abs(Menu.SelectorY - itemY) < 0.5 then Menu.SelectorY = itemY end
            drawMetallicSelector(x, Menu.SelectorY, width, itemHeight)
        end
    end

    local textSize = 14
    local scaledTextSize = textSize * scale
    local textX = x + textPadX
    local textY = itemY + (itemHeight - scaledTextSize) * 0.5 - 1
    local textShade = isSelected and 1.0 or 0.88
    if isSelected then
        drawShadowText(textX, textY, item.name, textSize, textShade, textShade, textShade, 1.0, uiFont)
    else
        Menu.DrawText(textX, textY, item.name, textSize, textShade, textShade, textShade, 1.0, uiFont)
    end

    local function drawTogglePill(toggleX, toggleY, toggleWidth, toggleHeight, on)
        local toggleRadius = toggleHeight * 0.5
        if Susano and Susano.DrawRectFilled then
            if on then
                Susano.DrawRectFilled(toggleX, toggleY, toggleWidth, toggleHeight, 0.76, 0.76, 0.80, 0.96, toggleRadius)
            else
                Susano.DrawRectFilled(toggleX, toggleY, toggleWidth, toggleHeight, 0.18, 0.18, 0.18, 0.95, toggleRadius)
            end
            if Susano.DrawRoundedRect then
                Susano.DrawRoundedRect(toggleX, toggleY, toggleWidth, toggleHeight, toggleRadius, 0.42, 0.42, 0.44, 0.75, 1.0)
            end
        else
            Menu.DrawRoundedRect(toggleX, toggleY, toggleWidth, toggleHeight, on and 194 or 46, on and 194 or 46, on and 204 or 46, 245, toggleRadius)
        end

        local circleSize = toggleHeight - 4
        local circleY = toggleY + 2
        local circleX = on and (toggleX + toggleWidth - circleSize - 2) or (toggleX + 2)
        if Susano and Susano.DrawRectFilled then
            Susano.DrawRectFilled(circleX, circleY, circleSize, circleSize, 0.98, 0.98, 0.98, 1.0, circleSize * 0.5)
        else
            Menu.DrawRoundedRect(circleX, circleY, circleSize, circleSize, 250, 250, 250, 255, circleSize * 0.5)
        end
    end

    local function drawSliderBar(sliderX, sliderY, sliderWidth, sliderHeight, percent)
        if Susano and Susano.DrawRectFilled then
            Susano.DrawRectFilled(sliderX, sliderY, sliderWidth, sliderHeight, 0.14, 0.14, 0.14, 0.90, 3.0)
            if percent > 0 then
                Susano.DrawRectFilled(sliderX, sliderY, sliderWidth * percent, sliderHeight, 0.78, 0.78, 0.82, 1.0, 3.0)
            end
        else
            Menu.DrawRoundedRect(sliderX, sliderY, sliderWidth, sliderHeight, 36, 36, 36, 230, 3.0)
            if percent > 0 then
                Menu.DrawRoundedRect(sliderX, sliderY, sliderWidth * percent, sliderHeight, 200, 200, 210, 255, 3.0)
            end
        end
        local thumbSize = 10 * scale
        local thumbX = sliderX + (sliderWidth * percent) - (thumbSize * 0.5)
        local thumbY = sliderY + (sliderHeight * 0.5) - (thumbSize * 0.5)
        if Susano and Susano.DrawRectFilled then
            Susano.DrawRectFilled(thumbX, thumbY, thumbSize, thumbSize, 0.98, 0.98, 0.98, 1.0, thumbSize * 0.5)
        else
            Menu.DrawRoundedRect(thumbX, thumbY, thumbSize, thumbSize, 250, 250, 250, 255, thumbSize * 0.5)
        end
    end

    if item.type == "toggle" then
        local toggleWidth = 34 * scale
        local toggleHeight = 15 * scale
        local toggleX = x + width - toggleWidth - textPadX
        local toggleY = itemY + (itemHeight - toggleHeight) * 0.5
        drawTogglePill(toggleX, toggleY, toggleWidth, toggleHeight, item.value)

        if item.hasSlider then
            local sliderWidth = 80 * scale
            local sliderHeight = 5 * scale
            local valueStr = string.format("%.1f", item.sliderValue or item.sliderMin or 0.0)
            local valW = Menu.GetTextWidth(valueStr, 11 * scale, smallFont)
            local valueX = toggleX - valW - (10 * scale)
            local sliderX = valueX - sliderWidth - (8 * scale)
            local sliderY = itemY + (itemHeight - sliderHeight) * 0.5

            local currentValue = item.sliderValue or item.sliderMin or 0.0
            local minValue = item.sliderMin or 0.0
            local maxValue = item.sliderMax or 100.0
            local percent = math.max(0.0, math.min(1.0, (currentValue - minValue) / math.max(0.0001, maxValue - minValue)))

            drawSliderBar(sliderX, sliderY, sliderWidth, sliderHeight, percent)
            Menu.DrawText(valueX, itemY + (itemHeight - 11 * scale) * 0.5 - 1, valueStr, 11, 0.85, 0.85, 0.85, 0.95, smallFont)
        end
    elseif item.type == "toggle_selector" then
        local toggleWidth = 32 * scale
        local toggleHeight = 14 * scale
        local toggleX = x + width - toggleWidth - textPadX
        local toggleY = itemY + (itemHeight - toggleHeight) * 0.5
        drawTogglePill(toggleX, toggleY, toggleWidth, toggleHeight, item.value)

        if item.options then
            local selectedIndex = item.selected or 1
            local selectedOption = item.options[selectedIndex] or ""
            local selSize = 13
            local scaledSel = selSize * scale
            local fullText = "< " .. selectedOption .. " >"
            local selectorWidth = Menu.GetTextWidth(fullText, scaledSel, smallFont)
            local selectorX = toggleX - selectorWidth - (12 * scale)
            local selY = itemY + (itemHeight - scaledSel) * 0.5 - 1
            drawShadowText(selectorX, selY, fullText, selSize, 0.92, 0.92, 0.92, 1.0, smallFont)
        end
    elseif item.type == "slider" then
        local sliderWidth = 96 * scale
        local sliderHeight = 6 * scale
        local currentValue = item.value or item.min or 0.0
        local minValue = item.min or 0.0
        local maxValue = item.max or 100.0
        local percent = math.max(0.0, math.min(1.0, (currentValue - minValue) / math.max(0.0001, maxValue - minValue)))

        local valueText = string.format("%.0f", currentValue)
        local valW = Menu.GetTextWidth(valueText, 12 * scale, smallFont)
        local valueX = x + width - valW - textPadX
        local sliderX = valueX - sliderWidth - (10 * scale)
        local sliderY = itemY + (itemHeight - sliderHeight) * 0.5

        drawSliderBar(sliderX, sliderY, sliderWidth, sliderHeight, percent)
        Menu.DrawText(valueX, itemY + (itemHeight - 12 * scale) * 0.5 - 1, valueText, 12, 0.88, 0.88, 0.88, 0.95, smallFont)
    elseif item.type == "selector" and item.options then
        local selectedIndex = item.selected or 1
        local selectedOption = item.options[selectedIndex] or ""
        local selSize = 13
        local scaledSel = selSize * scale
        local isWardrobeSelector = false
        for _, name in ipairs({"Hat", "Mask", "Glasses", "Torso", "Tshirt", "Pants", "Shoes"}) do
            if item.name == name then
                isWardrobeSelector = true
                break
            end
        end

        local selectorText = isWardrobeSelector and ("- " .. tostring(selectedIndex) .. " -") or ("< " .. selectedOption .. " >")
        local selectorWidth = Menu.GetTextWidth(selectorText, scaledSel, smallFont)
        local selectorX = x + width - selectorWidth - textPadX
        local selY = itemY + (itemHeight - scaledSel) * 0.5 - 1
        drawShadowText(selectorX, selY, selectorText, selSize, 0.92, 0.92, 0.92, 1.0, smallFont)
    end
end

function Menu.DrawCategories()
    local categories = Menu.Categories or {}
    local scaledPos = Menu.GetScaledPosition()
    local scale = Menu.Scale or 1.0
    local x = scaledPos.x
    local bannerHeight = Menu.Banner.enabled and math.floor(Menu.Banner.height * scale + 0.5) or scaledPos.headerHeight
    local subH = math.floor((Menu.BrandStripHeight or 24) * scale + 0.5)
    local startY = scaledPos.y + bannerHeight + subH
    local width = scaledPos.width
    local itemHeight = scaledPos.itemHeight
    local mainMenuHeight = scaledPos.mainMenuHeight
    local mainMenuSpacing = scaledPos.mainMenuSpacing
    local padX = scaledPos.listPadX
    local padY = scaledPos.listPadY

    if Menu.OpenedCategory then
        local category = categories[Menu.OpenedCategory]
        if not category or not category.hasTabs or not category.tabs then
            Menu.OpenedCategory = nil
            return
        end

        Menu.DrawTabs(category, x, startY, width, mainMenuHeight)

        local currentTab = category.tabs[Menu.CurrentTab]
        if currentTab and currentTab.items then
            local shellY = startY + mainMenuHeight + mainMenuSpacing
            local totalItems = #currentTab.items
            local maxVisible = Menu.ItemsPerPage
            local visibleCount = math.max(1, math.min(maxVisible, totalItems))
            local innerListH = visibleCount * itemHeight
            local shellH = padY + innerListH + padY
            local lx = x + padX
            local ly = shellY + padY
            local lw = width - padX * 2

            local nonSeparatorCount = 0
            for _, item in ipairs(currentTab.items) do
                if not item.isSeparator then
                    nonSeparatorCount = nonSeparatorCount + 1
                end
            end

            if Menu.CurrentItem > Menu.ItemScrollOffset + maxVisible then
                Menu.ItemScrollOffset = Menu.CurrentItem - maxVisible
            elseif Menu.CurrentItem <= Menu.ItemScrollOffset then
                Menu.ItemScrollOffset = math.max(0, Menu.CurrentItem - 1)
            end

            -- Outer 3px shell + inset dark box + faint row dividers
            Menu.DrawRect(x, shellY, width, shellH, 0.05, 0.05, 0.05, 0.96)
            Menu.DrawRect(lx, ly, lw, innerListH, 0.02, 0.02, 0.02, 0.96)
            if Susano and Susano.DrawLine then
                for slot = 1, visibleCount - 1 do
                    local lineY = ly + slot * itemHeight
                    Susano.DrawLine(lx + 1, lineY, lx + lw - 1, lineY, 0.12, 0.12, 0.12, 0.50, 1.0)
                end
            end

            -- Smoothly animate and draw the gliding selector BEFORE row items
            local selectedSlot = nil
            for i = 1, math.min(maxVisible, totalItems) do
                local itemIndex = i + Menu.ItemScrollOffset
                if itemIndex == Menu.CurrentItem then
                    selectedSlot = i - 1
                    break
                end
            end
            if selectedSlot ~= nil then
                local targetY = ly + selectedSlot * itemHeight
                if Menu.SelectorY == 0 then Menu.SelectorY = targetY end
                Menu.SelectorY = Menu.SelectorY + (targetY - Menu.SelectorY) * (Menu.SmoothFactor or 0.24)
                if math.abs(Menu.SelectorY - targetY) < 0.5 then Menu.SelectorY = targetY end

                if Susano and Susano.WithClipRect then
                    Susano.WithClipRect(lx, ly, lw, innerListH, function()
                        drawMetallicSelector(lx, Menu.SelectorY, lw, itemHeight)
                    end)
                else
                    drawMetallicSelector(lx, Menu.SelectorY, lw, itemHeight)
                end
            end

            local actualVisibleCount = 0
            if totalItems == 0 then
                local emptySize = 14
                Menu.DrawText(lx + math.floor(12 * scale + 0.5), ly + (itemHeight - emptySize * scale) * 0.5 - 1, "No items", emptySize, 0.55, 0.55, 0.55, 1.0, uiFont)
            else
                for i = 1, math.min(maxVisible, totalItems) do
                    local itemIndex = i + Menu.ItemScrollOffset
                    if itemIndex <= totalItems then
                        actualVisibleCount = actualVisibleCount + 1
                        local item = currentTab.items[itemIndex]
                        local itemYPos = ly + (i - 1) * itemHeight
                        local isSelected = (itemIndex == Menu.CurrentItem)
                        Menu.DrawItem(lx, itemYPos, lw, itemHeight, item, isSelected, true)
                    end
                end
            end

            -- Inset list border & top highlight
            if Susano and Susano.DrawRect then
                Susano.DrawRect(lx, ly, lw, innerListH, 0.28, 0.28, 0.28, 0.92, 1.0, 0.0)
            end
            if Susano and Susano.DrawLine then
                Susano.DrawLine(lx, ly, lx + lw, ly, 0.56, 0.56, 0.56, 0.90, 1.0)
            end

            if nonSeparatorCount > 0 then
                local sbY = scaledPos.y + bannerHeight
                local sbH = subH + mainMenuHeight + mainMenuSpacing + shellH + scaledPos.footerSpacing + scaledPos.footerHeight
                Menu.DrawScrollbar(x, sbY, sbH, Menu.CurrentItem, nonSeparatorCount, false, width)
            end
        end
        return
    end

    local totalCategories = math.max(0, #categories - 1)
    local maxVisible = Menu.ItemsPerPage

    if Menu.CurrentCategory > Menu.CategoryScrollOffset + maxVisible + 1 then
        Menu.CategoryScrollOffset = Menu.CurrentCategory - maxVisible - 1
    elseif Menu.CurrentCategory <= Menu.CategoryScrollOffset + 1 then
        Menu.CategoryScrollOffset = math.max(0, Menu.CurrentCategory - 2)
    end

    local tabBarY = startY
    if Susano and Susano.DrawRectGradient then
        Susano.DrawRectGradient(
            x, tabBarY, width, mainMenuHeight,
            0.09, 0.09, 0.09, 0.96,
            0.09, 0.09, 0.09, 0.96,
            0.04, 0.04, 0.04, 0.96,
            0.04, 0.04, 0.04, 0.96,
            0.0
        )
    else
        Menu.DrawRect(x, tabBarY, width, mainMenuHeight, 0.06, 0.06, 0.06, 0.96)
    end

    if Menu.TopLevelTabs and #Menu.TopLevelTabs > 0 then
        local tabCount = #Menu.TopLevelTabs
        local tabWidth = width / tabCount
        local selectedTabX = x + ((Menu.CurrentTopTab or 1) - 1) * tabWidth

        if not Menu.TopTabSelectorX then
            Menu.TopTabSelectorX = selectedTabX
            Menu.TopTabSelectorWidth = tabWidth
        end
        local smoothSpeed = Menu.SmoothFactor or 0.24
        Menu.TopTabSelectorX = Menu.TopTabSelectorX + (selectedTabX - Menu.TopTabSelectorX) * smoothSpeed
        Menu.TopTabSelectorWidth = Menu.TopTabSelectorWidth + (tabWidth - Menu.TopTabSelectorWidth) * smoothSpeed
        if math.abs(Menu.TopTabSelectorX - selectedTabX) < 0.5 then Menu.TopTabSelectorX = selectedTabX end
        if math.abs(Menu.TopTabSelectorWidth - tabWidth) < 0.5 then Menu.TopTabSelectorWidth = tabWidth end

        local drawX = Menu.TopTabSelectorX
        local drawW = Menu.TopTabSelectorWidth
        if Susano and Susano.DrawRectGradient then
            Susano.DrawRectGradient(
                drawX, tabBarY, drawW, mainMenuHeight,
                0.24, 0.24, 0.24, 0.98,
                0.24, 0.24, 0.24, 0.98,
                0.14, 0.14, 0.14, 0.98,
                0.14, 0.14, 0.14, 0.98,
                0.0
            )
        else
            Menu.DrawRect(drawX, tabBarY, drawW, mainMenuHeight, 0.20, 0.20, 0.20, 0.98)
        end
        if Susano and Susano.DrawLine then
            Susano.DrawLine(x, tabBarY + mainMenuHeight - 1, x + width, tabBarY + mainMenuHeight - 1, 0.18, 0.18, 0.18, 0.95, 1.0)
            Susano.DrawLine(drawX, tabBarY, drawX + drawW, tabBarY, 0.36, 0.36, 0.36, 0.95, 1.0)
            Susano.DrawLine(drawX + drawW, tabBarY, drawX + drawW, tabBarY + mainMenuHeight, 0.36, 0.36, 0.36, 0.95, 1.0)
            Susano.DrawLine(drawX, tabBarY + mainMenuHeight - 1, drawX + drawW, tabBarY + mainMenuHeight - 1, 0.78, 0.78, 0.78, 1.0, 2.0)
        end

        for i, tab in ipairs(Menu.TopLevelTabs) do
            local tabX = x + (i - 1) * tabWidth
            local isSelected = (i == Menu.CurrentTopTab)
            local textSize = 13
            local scaledSize = textSize * scale
            local textWidth = Menu.GetTextWidth(tab.name, scaledSize, smallFont)
            local textX = tabX + (tabWidth - textWidth) * 0.5
            local textY = tabBarY + (mainMenuHeight - scaledSize) * 0.5 - 1
            local shade = isSelected and 0.95 or 0.72
            drawShadowText(textX, textY, tab.name, textSize, shade, shade, shade, 1.0, smallFont)
        end
    else
        local tabTitle = (categories[1] and categories[1].name) or "Main Menu"
        local textSize = 13
        local scaledSize = textSize * scale
        local tw = Menu.GetTextWidth(tabTitle, scaledSize, smallFont)
        local tabW = math.max(math.floor(96 * scale + 0.5), math.min(width - math.floor(16 * scale + 0.5), tw + math.floor(32 * scale + 0.5)))

        if Susano and Susano.DrawRectGradient then
            Susano.DrawRectGradient(
                x, tabBarY, tabW, mainMenuHeight,
                0.24, 0.24, 0.24, 0.98,
                0.24, 0.24, 0.24, 0.98,
                0.14, 0.14, 0.14, 0.98,
                0.14, 0.14, 0.14, 0.98,
                0.0
            )
        else
            Menu.DrawRect(x, tabBarY, tabW, mainMenuHeight, 0.20, 0.20, 0.20, 0.98)
        end
        if Susano and Susano.DrawLine then
            Susano.DrawLine(x, tabBarY, x + tabW, tabBarY, 0.36, 0.36, 0.36, 0.95, 1.0)
            Susano.DrawLine(x + tabW, tabBarY, x + tabW, tabBarY + mainMenuHeight, 0.36, 0.36, 0.36, 0.95, 1.0)
            Susano.DrawLine(x + tabW, tabBarY + mainMenuHeight - 1, x + width, tabBarY + mainMenuHeight - 1, 0.18, 0.18, 0.18, 0.95, 1.0)
            Susano.DrawLine(x, tabBarY + mainMenuHeight - 1, x + tabW, tabBarY + mainMenuHeight - 1, 0.78, 0.78, 0.78, 1.0, 2.0)
        end

        drawShadowText(x + (tabW - tw) * 0.5, tabBarY + (mainMenuHeight - scaledSize) * 0.5 - 1, tabTitle, textSize, 0.95, 0.95, 0.95, 1.0, smallFont)
    end

    local visibleCount = math.max(1, math.min(maxVisible, totalCategories))
    local shellY = tabBarY + mainMenuHeight + mainMenuSpacing
    local innerListH = visibleCount * itemHeight
    local shellH = padY + innerListH + padY
    local lx = x + padX
    local ly = shellY + padY
    local lw = width - padX * 2

    -- Outer 3px shell + inset dark option container
    Menu.DrawRect(x, shellY, width, shellH, 0.05, 0.05, 0.05, 0.96)
    Menu.DrawRect(lx, ly, lw, innerListH, 0.02, 0.02, 0.02, 0.96)

    if totalCategories > 0 then
        if Susano and Susano.DrawLine then
            for slot = 1, visibleCount - 1 do
                local lineY = ly + slot * itemHeight
                Susano.DrawLine(lx + 1, lineY, lx + lw - 1, lineY, 0.12, 0.12, 0.12, 0.50, 1.0)
            end
        end

        -- Gliding metallic selector bar inside inset frame
        local selectedSlot = nil
        for displayIndex = 1, math.min(maxVisible, totalCategories) do
            local categoryIndex = displayIndex + Menu.CategoryScrollOffset + 1
            if categoryIndex == Menu.CurrentCategory then
                selectedSlot = displayIndex - 1
                break
            end
        end
        if selectedSlot ~= nil then
            local targetY = ly + selectedSlot * itemHeight
            if Menu.CategorySelectorY == 0 then Menu.CategorySelectorY = targetY end
            Menu.CategorySelectorY = Menu.CategorySelectorY + (targetY - Menu.CategorySelectorY) * (Menu.SmoothFactor or 0.24)
            if math.abs(Menu.CategorySelectorY - targetY) < 0.5 then Menu.CategorySelectorY = targetY end

            if Susano and Susano.WithClipRect then
                Susano.WithClipRect(lx, ly, lw, innerListH, function()
                    drawMetallicSelector(lx, Menu.CategorySelectorY, lw, itemHeight)
                end)
            else
                drawMetallicSelector(lx, Menu.CategorySelectorY, lw, itemHeight)
            end
        end

        local textSize = 14
        local scaledText = textSize * scale
        local textPadX = math.floor(12 * scale + 0.5)
        for displayIndex = 1, math.min(maxVisible, totalCategories) do
            local categoryIndex = displayIndex + Menu.CategoryScrollOffset + 1
            if categoryIndex <= #categories then
                local category = categories[categoryIndex]
                local isSelected = (categoryIndex == Menu.CurrentCategory)
                local rowY = ly + (displayIndex - 1) * itemHeight
                local textY = rowY + (itemHeight - scaledText) * 0.5 - 1
                if isSelected then
                    drawShadowText(lx + textPadX, textY, category.name, textSize, 1.0, 1.0, 1.0, 1.0, uiFont)
                else
                    Menu.DrawText(lx + textPadX, textY, category.name, textSize, 0.88, 0.88, 0.88, 1.0, uiFont)
                end
            end
        end
    end

    if Susano and Susano.DrawRect then
        Susano.DrawRect(lx, ly, lw, innerListH, 0.28, 0.28, 0.28, 0.92, 1.0, 0.0)
    end
    if Susano and Susano.DrawLine then
        Susano.DrawLine(lx, ly, lx + lw, ly, 0.56, 0.56, 0.56, 0.90, 1.0)
    end

    if totalCategories > 0 then
        local sbY = scaledPos.y + bannerHeight
        local sbH = subH + mainMenuHeight + mainMenuSpacing + shellH + scaledPos.footerSpacing + scaledPos.footerHeight
        Menu.DrawScrollbar(x, sbY, sbH, Menu.CurrentCategory, totalCategories, true, width)
    end
end

function Menu.DrawTopRoundedRect(x, y, width, height, r, g, b, a, radius)
    Menu.DrawRect(x, y + radius, width, height - radius, r, g, b, a)
    Menu.DrawRect(x + radius, y, width - 2 * radius, radius, r, g, b, a)

    for i = 0, radius - 1 do
        local slice_width = math.ceil(math.sqrt(radius * radius - i * i))
        local y_pos = y + radius - 1 - i

        Menu.DrawRect(x + radius - slice_width, y_pos, slice_width, 1, r, g, b, a)

        Menu.DrawRect(x + width - radius, y_pos, slice_width, 1, r, g, b, a)
    end
end

function Menu.DrawRoundedRect(x, y, width, height, r, g, b, a, radius)
    radius = radius or 0
    if radius <= 0 then
        Menu.DrawRect(x, y, width, height, r, g, b, a)
        return
    end
    
    Menu.DrawRect(x + radius, y, width - 2 * radius, height, r, g, b, a)
    Menu.DrawRect(x, y + radius, radius, height - 2 * radius, r, g, b, a)
    Menu.DrawRect(x + width - radius, y + radius, radius, height - 2 * radius, r, g, b, a)
    
    for i = 0, radius - 1 do
        local slice_width = math.ceil(math.sqrt(radius * radius - i * i))
        
        local top_y = y + radius - 1 - i
        Menu.DrawRect(x + radius - slice_width, top_y, slice_width, 1, r, g, b, a)
        Menu.DrawRect(x + width - radius, top_y, slice_width, 1, r, g, b, a)
        
        local bottom_y = y + height - radius + i
        Menu.DrawRect(x + radius - slice_width, bottom_y, slice_width, 1, r, g, b, a)
        Menu.DrawRect(x + width - radius, bottom_y, slice_width, 1, r, g, b, a)
    end
end

function Menu.DrawLoadingBar(alpha)
    if alpha <= 0 then return end
    
    local screenWidth, screenHeight = Menu.GetScreenSize()

    local centerX = screenWidth / 2
    local centerY = screenHeight - 150
    local radius = 40
    local thickness = 8

    local currentTime = GetGameTimer() or 0
    local elapsedTime = 0
    if Menu.LoadingStartTime then
        elapsedTime = currentTime - Menu.LoadingStartTime
    end

    local loadingText = ""
    if elapsedTime < 1000 then
        loadingText = "Injecting"
    elseif elapsedTime < 2000 then
        loadingText = "Have Fun !"
    else
        loadingText = "Have Fun !"
    end

    if loadingText ~= "" then
        local textSize = 18
        local textWidth = Menu.GetTextWidth(loadingText, textSize)
        local textX = centerX - (textWidth / 2)
        local textY = centerY - radius - 40
        Menu.DrawText(textX, textY, loadingText, textSize, 1.0, 1.0, 1.0, 1.0 * alpha, nil, true)
    end

    local segments = 90
    local step = 360 / segments
    local startAngle = -90

    for i = 0, segments do
        local angle = math.rad(startAngle + (i * step))
        local px = centerX + radius * math.cos(angle)
        local py = centerY + radius * math.sin(angle)
        local outlineSize = thickness + 4
        
        if Susano and Susano.DrawRectFilled then
            Susano.DrawRectFilled(px - outlineSize/2, py - outlineSize/2, outlineSize, outlineSize, 0.0, 0.0, 0.0, 1.0 * alpha, outlineSize/2)
        else
            Menu.DrawRect(px - outlineSize/2, py - outlineSize/2, outlineSize, outlineSize, 0, 0, 0, 255 * alpha)
        end
    end

    for i = 0, segments do
        local angle = math.rad(startAngle + (i * step))
        local px = centerX + radius * math.cos(angle)
        local py = centerY + radius * math.sin(angle)
        
        if Susano and Susano.DrawRectFilled then
            Susano.DrawRectFilled(px - thickness/2, py - thickness/2, thickness, thickness, 0.15, 0.15, 0.15, 1.0 * alpha, thickness/2)
        else
            Menu.DrawRect(px - thickness/2, py - thickness/2, thickness, thickness, 38, 38, 38, 255 * alpha)
        end
    end

    local progressSegments = math.floor(segments * (Menu.LoadingProgress / 100.0))
    local accentR = (Menu.Colors.SelectedBg and Menu.Colors.SelectedBg.r) and (Menu.Colors.SelectedBg.r / 255.0) or 1.0
    local accentG = (Menu.Colors.SelectedBg and Menu.Colors.SelectedBg.g) and (Menu.Colors.SelectedBg.g / 255.0) or 0.0
    local accentB = (Menu.Colors.SelectedBg and Menu.Colors.SelectedBg.b) and (Menu.Colors.SelectedBg.b / 255.0) or 1.0

    for i = 0, progressSegments do
        local angle = math.rad(startAngle + (i * step))
        local px = centerX + radius * math.cos(angle)
        local py = centerY + radius * math.sin(angle)
        
        if Susano and Susano.DrawRectFilled then
            Susano.DrawRectFilled(px - thickness/2, py - thickness/2, thickness + 1, thickness + 1, accentR, accentG, accentB, 1.0 * alpha, (thickness + 1)/2)
        else
            Menu.DrawRect(px - thickness/2, py - thickness/2, thickness + 1, thickness + 1, accentR * 255, accentG * 255, accentB * 255, 255 * alpha)
        end
    end

    local percentText = string.format("%.0f%%", Menu.LoadingProgress)
    local percentTextSize = 16
    local percentTextWidth = Menu.GetTextWidth(percentText, percentTextSize)
    local percentTextX = centerX - (percentTextWidth / 2)
    local percentTextY = centerY - (percentTextSize / 2)
    Menu.DrawText(percentTextX, percentTextY, percentText, percentTextSize, 1.0, 1.0, 1.0, 1.0 * alpha, nil, true)
end

function Menu.DrawFooter()
    local categories = Menu.Categories or {}
    local scaledPos = Menu.GetScaledPosition()
    local scale = Menu.Scale or 1.0
    local x = scaledPos.x
    local bannerHeight = Menu.Banner.enabled and math.floor(Menu.Banner.height * scale + 0.5) or scaledPos.headerHeight
    local subH = math.floor((Menu.BrandStripHeight or 24) * scale + 0.5)
    local padY = scaledPos.listPadY

    local innerListH = 0
    local displayIndex = 1
    local totalItems = 1

    if Menu.OpenedCategory then
        local category = categories[Menu.OpenedCategory]
        if category and category.hasTabs and category.tabs then
            local currentTab = category.tabs[Menu.CurrentTab]
            if currentTab and currentTab.items then
                local visibleItems = math.max(1, math.min(Menu.ItemsPerPage, #currentTab.items))
                innerListH = visibleItems * scaledPos.itemHeight
                totalItems = #currentTab.items
                displayIndex = (totalItems > 0) and Menu.CurrentItem or 0
            end
        end
    else
        local totalCategories = math.max(0, #categories - 1)
        local visibleCategories = math.max(1, math.min(Menu.ItemsPerPage, totalCategories))
        innerListH = visibleCategories * scaledPos.itemHeight
        displayIndex = math.max(1, Menu.CurrentCategory - 1)
        totalItems = math.max(1, totalCategories)
    end

    local shellH = padY + innerListH + padY
    local totalTopHeight = bannerHeight + subH + scaledPos.mainMenuHeight + scaledPos.mainMenuSpacing + shellH
    local footerY = scaledPos.y + totalTopHeight + scaledPos.footerSpacing
    local footerWidth = scaledPos.width
    local footerHeight = scaledPos.footerHeight

    if Susano and Susano.DrawRectGradient then
        Susano.DrawRectGradient(
            x, footerY, footerWidth, footerHeight,
            0.16, 0.16, 0.16, 0.97,
            0.16, 0.16, 0.16, 0.97,
            0.08, 0.08, 0.08, 0.97,
            0.08, 0.08, 0.08, 0.97,
            0.0
        )
    else
        Menu.DrawRect(x, footerY, footerWidth, footerHeight, 0.12, 0.12, 0.12, 0.97)
    end
    if Susano and Susano.DrawLine then
        Susano.DrawLine(x, footerY, x + footerWidth, footerY, 0.36, 0.36, 0.36, 0.95, 1.0)
    end

    local footerPadding = math.floor(10 * scale + 0.5)
    local footerSize = 13
    local scaledFooterSize = footerSize * scale
    local footerTextY = footerY + (footerHeight - scaledFooterSize) * 0.5 - 1

    local footerText = "Build 603573"
    drawShadowText(x + footerPadding, footerTextY, footerText, footerSize, 0.90, 0.90, 0.90, 1.0, smallFont)

    local posText = string.format("%d/%d", displayIndex, totalItems)
    local posWidth = Menu.GetTextWidth(posText, scaledFooterSize, smallFont)
    drawShadowText(x + footerWidth - posWidth - footerPadding, footerTextY, posText, footerSize, 0.92, 0.92, 0.92, 1.0, smallFont)

    local fullPanelH = (footerY + footerHeight) - scaledPos.y
    if Susano and Susano.DrawRect then
        Susano.DrawRect(x, scaledPos.y, footerWidth, fullPanelH, 0.18, 0.18, 0.18, 0.95, 1.0, 0.0)
    end
end

function Menu.DrawKeySelector(alpha)
    if alpha <= 0 then return end

    local screenWidth, screenHeight = Menu.GetScreenSize()

    local padding = 15
    local cornerRadius = 8
    local barHeight = 4
    local lineHeight = 28
    local textSize = 14
    local headerHeight = 42

    local width = 400
    local startX = math.floor((screenWidth - width) / 2)
    local startY = math.floor(screenHeight - 160)

    local itemName = Menu.BindingItem and (Menu.BindingItem.name or "Option") or "Menu Toggle"
    local keyName = Menu.BindingItem and Menu.BindingKeyName or Menu.SelectedKeyName
    if not keyName then keyName = "..." end
    local status = "press a key"
    local rowText = itemName .. " [" .. keyName .. "] - " .. status

    local totalHeight = headerHeight + barHeight + padding + lineHeight + padding

    local menuR = (Menu.Colors.SelectedBg and Menu.Colors.SelectedBg.r) and (Menu.Colors.SelectedBg.r / 255.0) or 0.4
    local menuG = (Menu.Colors.SelectedBg and Menu.Colors.SelectedBg.g) and (Menu.Colors.SelectedBg.g / 255.0) or 0.2
    local menuB = (Menu.Colors.SelectedBg and Menu.Colors.SelectedBg.b) and (Menu.Colors.SelectedBg.b / 255.0) or 0.8

    local bgAlpha = 0.65 * alpha
    if Susano and Susano.DrawRectFilled then
        Susano.DrawRectFilled(startX, startY, width, totalHeight, 0.0, 0.0, 0.0, bgAlpha, cornerRadius)
    else
        Menu.DrawRoundedRect(startX, startY, width, totalHeight, 0, 0, 0, math.floor(255 * bgAlpha), cornerRadius)
    end

    local title = "KEYBIND"
    local titleX = startX + padding
    local titleY = startY + padding - 2
    Menu.DrawText(titleX - 1, titleY - 1, title, textSize, 0.0, 0.0, 0.0, 1.0 * alpha, nil, true)
    Menu.DrawText(titleX + 1, titleY - 1, title, textSize, 0.0, 0.0, 0.0, 1.0 * alpha, nil, true)
    Menu.DrawText(titleX - 1, titleY + 1, title, textSize, 0.0, 0.0, 0.0, 1.0 * alpha, nil, true)
    Menu.DrawText(titleX + 1, titleY + 1, title, textSize, 0.0, 0.0, 0.0, 1.0 * alpha, nil, true)
    Menu.DrawText(titleX, titleY, title, textSize, 1.0, 1.0, 1.0, 1.0 * alpha, nil, true)

    local barY = startY + headerHeight
    local barLabel = "Choose a key"
    local barLabelSize = 12
    local barLabelW = Menu.GetTextWidth(barLabel, barLabelSize)
    local barLabelX = startX + (width / 2) - (barLabelW / 2)
    local barLabelY = barY - barLabelSize - 4
    Menu.DrawText(barLabelX, barLabelY, barLabel, barLabelSize, 0.9, 0.9, 0.9, 1.0 * alpha, nil, true)

    if Susano and Susano.DrawRectFilled then
        Susano.DrawRectFilled(startX + padding, barY, width - 2 * padding, barHeight, menuR, menuG, menuB, 1.0 * alpha, 0)
    else
        Menu.DrawRect(startX + padding, barY, width - 2 * padding, barHeight, math.floor(menuR * 255), math.floor(menuG * 255), math.floor(menuB * 255), math.floor(255 * alpha))
    end

    local rowY = barY + barHeight + padding
    local textX = startX + padding
    local textY = rowY + (lineHeight / 2) - (textSize / 2)

    Menu.DrawText(textX - 1, textY - 1, rowText, textSize, 0.0, 0.0, 0.0, 1.0 * alpha, nil, true)
    Menu.DrawText(textX + 1, textY - 1, rowText, textSize, 0.0, 0.0, 0.0, 1.0 * alpha, nil, true)
    Menu.DrawText(textX - 1, textY + 1, rowText, textSize, 0.0, 0.0, 0.0, 1.0 * alpha, nil, true)
    Menu.DrawText(textX + 1, textY + 1, rowText, textSize, 0.0, 0.0, 0.0, 1.0 * alpha, nil, true)
    Menu.DrawText(textX, textY, rowText, textSize, 1.0, 1.0, 1.0, 1.0 * alpha, nil, true)

    local boxSize = 34
    local boxX = startX + width - padding - boxSize
    local boxY = rowY + (lineHeight / 2) - (boxSize / 2)
    if Susano and Susano.DrawRectFilled then
        Susano.DrawRectFilled(boxX, boxY, boxSize, boxSize, 0.12, 0.12, 0.12, 1.0 * alpha, 6)
    else
        Menu.DrawRect(boxX, boxY, boxSize, boxSize, 30, 30, 30, 255 * alpha)
    end

    local keySize = 18
    local keyW = Menu.GetTextWidth(keyName, keySize)
    Menu.DrawText(math.floor(boxX + (boxSize / 2) - (keyW / 2)), math.floor(boxY + (boxSize / 2) - (keySize / 2)), keyName, keySize, 1.0, 1.0, 1.0, 1.0 * alpha, nil, true)
end

function Menu.DrawKeybindsInterface(alpha)
    if alpha <= 0 then
        return
    end

    local screenWidth, screenHeight = Menu.GetScreenSize()

    local activeBinds = {}
    for _, cat in ipairs(Menu.Categories or {}) do
        if cat.hasTabs and cat.tabs then
            for _, tab in ipairs(cat.tabs) do
                if tab.items then
                    for _, item in ipairs(tab.items) do
                        if item.bindKey and item.bindKeyName and (item.type == "toggle" or item.type == "action") then
                            table.insert(activeBinds, {
                                name = item.name,
                                keyName = item.bindKeyName,
                                isActive = (item.type == "toggle" and (item.value or false)) or nil
                            })
                        end
                    end
                end
            end
        end
    end

    if #activeBinds == 0 then
        return
    end

    local padding = 15
    local cornerRadius = 8
    local barHeight = 2
    local lineHeight = 25
    local textSize = 14
    local headerHeight = 40
    
    local maxWidth = 0
    for _, bind in ipairs(activeBinds) do
        local status = bind.isActive and "on" or "off"
        local text = bind.name .. " (" .. bind.keyName .. ") [" .. status .. "]"
        local textWidth = Menu.GetTextWidth(text, textSize)
        if textWidth > maxWidth then
            maxWidth = textWidth
        end
    end
    
    local width = math.max(200, maxWidth + (padding * 2))
    local startX = screenWidth - width - 20
    local startY = 20

    local contentHeight = #activeBinds * lineHeight
    local totalHeight = headerHeight + barHeight + padding + contentHeight + padding

    local menuR = (Menu.Colors.SelectedBg and Menu.Colors.SelectedBg.r) and (Menu.Colors.SelectedBg.r / 255.0) or 0.4
    local menuG = (Menu.Colors.SelectedBg and Menu.Colors.SelectedBg.g) and (Menu.Colors.SelectedBg.g / 255.0) or 0.2
    local menuB = (Menu.Colors.SelectedBg and Menu.Colors.SelectedBg.b) and (Menu.Colors.SelectedBg.b / 255.0) or 0.8

    local bgAlpha = 0.6 * alpha
    if Susano and Susano.DrawRectFilled then
        Susano.DrawRectFilled(startX, startY, width, totalHeight, 0.0, 0.0, 0.0, bgAlpha, cornerRadius)
    else
        Menu.DrawRoundedRect(startX, startY, width, totalHeight, 0, 0, 0, math.floor(255 * bgAlpha), cornerRadius)
    end

    local textX = startX + padding
    local textY = startY + padding
    Menu.DrawText(textX - 1, textY - 1, "keybind", textSize, 0.0, 0.0, 0.0, 1.0 * alpha, nil, true)
    Menu.DrawText(textX + 1, textY - 1, "keybind", textSize, 0.0, 0.0, 0.0, 1.0 * alpha, nil, true)
    Menu.DrawText(textX - 1, textY + 1, "keybind", textSize, 0.0, 0.0, 0.0, 1.0 * alpha, nil, true)
    Menu.DrawText(textX + 1, textY + 1, "keybind", textSize, 0.0, 0.0, 0.0, 1.0 * alpha, nil, true)
    Menu.DrawText(textX, textY, "keybind", textSize, 1.0, 1.0, 1.0, 1.0 * alpha, nil, true)

    local barY = startY + headerHeight
    if Susano and Susano.DrawRectFilled then
        Susano.DrawRectFilled(startX + padding, barY, width - 2 * padding, barHeight, menuR, menuG, menuB, 1.0 * alpha, 0)
    else
        Menu.DrawRect(startX + padding, barY, width - 2 * padding, barHeight, math.floor(menuR * 255), math.floor(menuG * 255), math.floor(menuB * 255), math.floor(255 * alpha))
    end

    local currentY = barY + barHeight + padding
    for i, bind in ipairs(activeBinds) do
        local text
        if bind.isActive ~= nil then
            local status = bind.isActive and "on" or "off"
            text = bind.name .. " (" .. bind.keyName .. ") [" .. status .. "]"
        else
            text = bind.name .. " (" .. bind.keyName .. ")"
        end
        local bindTextX = startX + padding
        local bindTextY = currentY + (i - 1) * lineHeight

        Menu.DrawText(bindTextX - 1, bindTextY - 1, text, textSize, 0.0, 0.0, 0.0, 1.0 * alpha, nil, true)
        Menu.DrawText(bindTextX + 1, bindTextY - 1, text, textSize, 0.0, 0.0, 0.0, 1.0 * alpha, nil, true)
        Menu.DrawText(bindTextX - 1, bindTextY + 1, text, textSize, 0.0, 0.0, 0.0, 1.0 * alpha, nil, true)
        Menu.DrawText(bindTextX + 1, bindTextY + 1, text, textSize, 0.0, 0.0, 0.0, 1.0 * alpha, nil, true)
        Menu.DrawText(bindTextX, bindTextY, text, textSize, 1.0, 1.0, 1.0, 1.0 * alpha, nil, true)
    end
end

Menu.Particles = {}
for i = 1, 80 do
    table.insert(Menu.Particles, {
        x = math.random(0, 100) / 100,
        y = math.random(0, 100) / 100,
        speedY = math.random(20, 100) / 10000,
        speedX = math.random(-20, 20) / 10000,
        size = math.random(1, 2),
        life = math.random(10, 50)
    })
end

function Menu.GetLayoutSegments()
    local categories = Menu.Categories or {}
    local segments = {}
    local scaledPos = Menu.GetScaledPosition()
    local scale = Menu.Scale or 1.0
    local startY = scaledPos.y

    local bannerHeight = Menu.Banner.enabled and math.floor(Menu.Banner.height * scale + 0.5) or scaledPos.headerHeight
    local subH = math.floor((Menu.BrandStripHeight or 24) * scale + 0.5)
    local menuBarH = scaledPos.mainMenuHeight
    local spacing = scaledPos.mainMenuSpacing
    local itemH = scaledPos.itemHeight
    local padY = scaledPos.listPadY
    local footerSpacing = scaledPos.footerSpacing
    local footerH = scaledPos.footerHeight

    local menuBarY = startY + bannerHeight + subH
    table.insert(segments, { y = menuBarY, h = menuBarH })

    local shellY = menuBarY + menuBarH + spacing
    local itemsH = 0

    if Menu.OpenedCategory then
        local category = categories[Menu.OpenedCategory]
        if category and category.hasTabs and category.tabs then
            local currentTab = category.tabs[Menu.CurrentTab]
            if currentTab and currentTab.items then
                local visibleItems = math.max(1, math.min(Menu.ItemsPerPage, #currentTab.items))
                itemsH = visibleItems * itemH
            end
        end
    else
        local totalCategories = math.max(0, #categories - 1)
        local visibleCategories = math.max(1, math.min(Menu.ItemsPerPage, totalCategories))
        itemsH = visibleCategories * itemH
    end

    local shellH = padY + itemsH + padY
    table.insert(segments, { y = shellY + padY, h = itemsH })

    local footerY = shellY + shellH + footerSpacing
    table.insert(segments, { y = footerY, h = footerH })

    local fullHeight = (footerY + footerH) - startY
    return segments, fullHeight
end

function Menu.DrawBackground()
    local scaledPos = Menu.GetScaledPosition()
    local scale = Menu.Scale or 1.0
    local x = scaledPos.x
    local y = scaledPos.y
    local width = scaledPos.width

    local segments, fullHeight = Menu.GetLayoutSegments()
    local bannerHeight = Menu.Banner.enabled and math.floor(Menu.Banner.height * scale + 0.5) or scaledPos.headerHeight

    -- Soft ambient drop shadow behind the main menu and scrollbar
    drawSoftShadow(x, y, width, fullHeight)

    local sbX = (Menu.ScrollbarPosition == 2) and (x + width + scaledPos.scrollbarPadding) or (x - scaledPos.scrollbarWidth - scaledPos.scrollbarPadding)
    local sbY = y + bannerHeight
    local sbH = fullHeight - bannerHeight
    if sbH > 0 then
        drawSoftShadow(sbX, sbY, scaledPos.scrollbarWidth, sbH)
    end

    if Menu.ShowSnowflakes then
        for _, p in ipairs(Menu.Particles) do
            p.y = p.y + p.speedY
            p.x = p.x + p.speedX
            if p.y > 1.0 then
                p.y = 0
                p.x = math.random(0, 100) / 100
                p.speedY = math.random(20, 100) / 10000
                p.speedX = math.random(-20, 20) / 10000
            end
            local pX = x + (p.x * width)
            local pY = y + (p.y * fullHeight)
            for i, seg in ipairs(segments) do
                if i < #segments and pY >= seg.y and pY <= seg.y + seg.h then
                    local alpha = math.random(100, 200) / 255.0
                    Menu.DrawRect(pX, pY, p.size, p.size, 1.0, 1.0, 1.0, alpha)
                    break
                end
            end
        end
    end
end


-- Toast notification system (matching dark pill card + bell badge + bottom progress bar)
Menu.Notifications = {}
Menu.NotifyPosition = "TopCenter"

local function drawBellIcon(cx, cy, a)
    if Susano and Susano.DrawCircle then
        Susano.DrawCircle(cx, cy - 8.5, 1.8, true, 0.96, 0.96, 0.98, a, 1.0, 16)
        Susano.DrawCircle(cx, cy - 2.0, 5.8, true, 0.96, 0.96, 0.98, a, 1.0, 24)
        Susano.DrawCircle(cx, cy + 8.5, 2.0, true, 0.96, 0.96, 0.98, a, 1.0, 16)
    end
    if Susano and Susano.DrawRectFilled then
        Susano.DrawRectFilled(cx - 5.8, cy - 2.0, 11.6, 6.6, 0.96, 0.96, 0.98, a, 0.5)
    else
        Menu.DrawRect(cx - 5.8, cy - 2.0, 11.6, 6.6, 245, 245, 250, math.floor(255 * a))
    end
    if Susano and Susano.DrawRoundedRectFilled then
        Susano.DrawRoundedRectFilled(cx - 8.0, cy + 3.8, 16.0, 3.0, 1.5, 0.96, 0.96, 0.98, a)
    else
        Menu.DrawRect(cx - 8.0, cy + 3.8, 16.0, 3.0, 245, 245, 250, math.floor(255 * a))
    end
end

function Menu.Notify(notifType, title, desc, duration)
    -- Support both (type, title, desc, duration) and (title, desc, duration)
    local actualTitle, actualDesc, actualDur
    local knownTypes = { info = true, success = true, error = true, warning = true }
    if type(notifType) == "string" and knownTypes[string.lower(notifType)] and title ~= nil then
        actualTitle = tostring(title)
        actualDesc = tostring(desc or "")
        actualDur = tonumber(duration) or 3500
    else
        actualTitle = tostring(notifType or "AMIWA")
        if type(title) == "number" and desc == nil then
            actualDesc = ""
            actualDur = title
        else
            actualDesc = tostring(title or "")
            actualDur = tonumber(desc) or 3500
        end
    end

    if actualDur > 0 and actualDur <= 30 then
        actualDur = actualDur * 1000
    end
    actualDur = math.max(800, actualDur)

    table.insert(Menu.Notifications, {
        title = actualTitle,
        desc = actualDesc,
        duration = actualDur,
        elapsed = 0.0,
        animY = nil,
    })
    while #Menu.Notifications > 5 do
        table.remove(Menu.Notifications, 1)
    end
end

function Menu.DrawNotifications(dt)
    if not Menu.Notifications or #Menu.Notifications == 0 then
        return
    end

    local dtMs = (dt or 0.016) * 1000.0
    local screenW, screenH = Menu.GetScreenSize()
    local cardH = 54
    local gap = 8
    local topMargin = 22
    local sideMargin = 24
    local iconBoxSize = 36
    local iconPad = 9
    local titleSize = 14
    local descSize = 13

    local idx = 1
    local stackOffset = 0
    while idx <= #Menu.Notifications do
        local n = Menu.Notifications[idx]
        n.elapsed = n.elapsed + dtMs
        if n.elapsed >= n.duration then
            table.remove(Menu.Notifications, idx)
        else
            local fadeIn = math.min(1.0, n.elapsed / 180.0)
            local remaining = n.duration - n.elapsed
            local fadeOut = math.min(1.0, remaining / 240.0)
            local a = math.max(0.0, math.min(fadeIn, fadeOut))
            local progress = math.max(0.0, math.min(1.0, remaining / n.duration))

            local titleW = Menu.GetTextWidth(n.title, titleSize, smallFont)
            local descW = (n.desc ~= "") and Menu.GetTextWidth(n.desc, descSize, uiFont) or 0
            local textW = math.max(titleW, descW)
            local cardW = math.max(320, math.min(480, iconPad + iconBoxSize + 12 + textW + 22))

            local targetX, targetY
            if Menu.NotifyPosition == "TopRight" then
                targetX = screenW - sideMargin - cardW
                targetY = topMargin + stackOffset
            elseif Menu.NotifyPosition == "BottomRight" then
                targetX = screenW - sideMargin - cardW
                targetY = screenH - topMargin - cardH - stackOffset
            else
                targetX = math.floor((screenW - cardW) * 0.5)
                targetY = topMargin + stackOffset
            end

            if n.animY == nil then
                n.animY = targetY - 10
            end
            n.animY = n.animY + (targetY - n.animY) * 0.25
            if math.abs(n.animY - targetY) < 0.3 then n.animY = targetY end

            local nx = targetX
            local ny = n.animY

            -- Soft ambient shadow
            if Susano and Susano.DrawRoundedRectFilled then
                for _, l in ipairs({ { p = 5, al = 0.04 }, { p = 2, al = 0.10 } }) do
                    Susano.DrawRoundedRectFilled(nx - l.p, ny - l.p + 1, cardW + l.p * 2, cardH + l.p * 2, 7.0 + l.p, 0.0, 0.0, 0.0, l.al * a)
                end
            end

            -- Dark card body + rounded border
            if Susano and Susano.DrawRoundedRectFilled then
                Susano.DrawRoundedRectFilled(nx, ny, cardW, cardH, 7.0, 0.04, 0.04, 0.05, 0.95 * a)
            else
                Menu.DrawRect(nx, ny, cardW, cardH, 0.04, 0.04, 0.05, 0.95 * a)
            end
            if Susano and Susano.DrawRoundedRect then
                Susano.DrawRoundedRect(nx, ny, cardW, cardH, 7.0, 0.24, 0.24, 0.28, 0.85 * a, 1.0)
            end

            -- Bottom progress bar clipped cleanly inside card corners
            local barH = 2.5
            local barY = ny + cardH - barH
            local drawProgress = function()
                if Susano and Susano.DrawRectFilled then
                    Susano.DrawRectFilled(nx, barY, cardW, barH, 0.16, 0.16, 0.18, 0.85 * a, 0.0)
                    if progress > 0 then
                        Susano.DrawRectFilled(nx, barY, cardW * progress, barH, 0.88, 0.88, 0.92, a, 0.0)
                    end
                else
                    Menu.DrawRect(nx, barY, cardW * progress, barH, 0.88, 0.88, 0.92, a)
                end
            end
            if Susano and Susano.WithClipRect then
                Susano.WithClipRect(nx + 1, ny, cardW - 2, cardH, drawProgress)
            else
                drawProgress()
            end

            -- Left icon square badge + white bell icon
            local ix = nx + iconPad
            local iy = ny + (cardH - iconBoxSize) * 0.5
            if Susano and Susano.DrawRoundedRectFilled then
                Susano.DrawRoundedRectFilled(ix, iy, iconBoxSize, iconBoxSize, 7.0, 0.11, 0.11, 0.13, 0.96 * a)
            else
                Menu.DrawRect(ix, iy, iconBoxSize, iconBoxSize, 0.11, 0.11, 0.13, 0.96 * a)
            end
            if Susano and Susano.DrawRoundedRect then
                Susano.DrawRoundedRect(ix, iy, iconBoxSize, iconBoxSize, 7.0, 0.30, 0.30, 0.34, 0.90 * a, 1.0)
            end
            drawBellIcon(ix + iconBoxSize * 0.5, iy + iconBoxSize * 0.5, a)

            -- Title & message text
            local tx = ix + iconBoxSize + 12
            if n.desc ~= "" then
                Menu.DrawText(tx + 1, ny + 10, n.title, titleSize, 0.0, 0.0, 0.0, 0.65 * a, smallFont, true)
                Menu.DrawText(tx,     ny + 9,  n.title, titleSize, 0.98, 0.98, 0.98, a, smallFont, true)
                Menu.DrawText(tx,     ny + 28, n.desc,  descSize,  0.74, 0.74, 0.78, a, uiFont, true)
            else
                Menu.DrawText(tx + 1, ny + (cardH - titleSize) * 0.5,     n.title, titleSize, 0.0, 0.0, 0.0, 0.65 * a, smallFont, true)
                Menu.DrawText(tx,     ny + (cardH - titleSize) * 0.5 - 1, n.title, titleSize, 0.98, 0.98, 0.98, a, smallFont, true)
            end

            stackOffset = stackOffset + cardH + gap
            idx = idx + 1
        end
    end
end

function Menu.Render()
    if Menu.TopLevelTabs and (not Menu.Categories or Menu._usingDefaultCategories) then
        Menu.UpdateCategoriesFromTopTab()
    end

    if not (Susano and Susano.BeginFrame) then
        return
    end

    local dt = 0.016
    if GetFrameTime then
        dt = GetFrameTime()
    end
    local animSpeed = 5.0 * dt

    if Menu.IsLoading then
        Menu.LoadingBarAlpha = math.min(1.0, Menu.LoadingBarAlpha + animSpeed)
    else
        Menu.LoadingBarAlpha = math.max(0.0, Menu.LoadingBarAlpha - animSpeed)
    end

    if Menu.SelectingKey or Menu.SelectingBind then
        Menu.KeySelectorAlpha = math.min(1.0, Menu.KeySelectorAlpha + animSpeed)
    else
        Menu.KeySelectorAlpha = math.max(0.0, Menu.KeySelectorAlpha - animSpeed)
    end

    if Menu.ShowKeybinds then
        Menu.KeybindsInterfaceAlpha = math.min(1.0, Menu.KeybindsInterfaceAlpha + animSpeed)
    else
        Menu.KeybindsInterfaceAlpha = math.max(0.0, Menu.KeybindsInterfaceAlpha - animSpeed)
    end

    Susano.BeginFrame()

    if Menu.KeybindsInterfaceAlpha > 0 then
        Menu.DrawKeybindsInterface(Menu.KeybindsInterfaceAlpha)
    end

    if Menu.Visible then
        if Menu.EditorMode and Susano and Susano.EnableOverlay then
            Susano.EnableOverlay(true)
        elseif not Menu.EditorMode and Susano and Susano.EnableOverlay then
            Susano.EnableOverlay(false)
        end
        
        Menu.DrawBackground()
        Menu.DrawHeader()
        Menu.DrawCategories()
        Menu.DrawFooter()
    end

    if Menu.InputOpen then
        Menu.DrawInputWindow()
    end

    if Menu.LoadingBarAlpha > 0 then
        Menu.DrawLoadingBar(Menu.LoadingBarAlpha)
    end

    if Menu.KeySelectorAlpha > 0 then
        Menu.DrawKeySelector(Menu.KeySelectorAlpha)
    end

    if Menu.Notifications and #Menu.Notifications > 0 then
        Menu.DrawNotifications(dt)
    end

    if Menu.OnRender then
        local success, err = pcall(Menu.OnRender)
        if not success then
        end
    end

    if Susano.SubmitFrame then
        Susano.SubmitFrame()
    end

    local anyActive = Menu.Visible or Menu.ShowKeybinds or Menu.LoadingBarAlpha > 0 or Menu.KeySelectorAlpha > 0 or Menu.InputOpen or (Menu.Notifications and #Menu.Notifications > 0)
    if anyActive then
        Menu._hadActiveFrame = true
    elseif Menu._hadActiveFrame then
        if Susano.ResetFrame then
            Susano.ResetFrame()
        end
        Menu._hadActiveFrame = false
    end
end

Menu.KeyStates = {}

function Menu.IsKeyJustPressed(keyCode)
    if not (Susano and Susano.GetAsyncKeyState) then
        return false
    end

    local down, pressed = Susano.GetAsyncKeyState(keyCode)
    local wasDown = Menu.KeyStates[keyCode] or false

    if down == true then
        Menu.KeyStates[keyCode] = true
    else
        Menu.KeyStates[keyCode] = false
    end

    if pressed == true then
        return true
    end

    if down == true and not wasDown then
        return true
    end

    return false
end


Menu.KeyNames = {
    [0x08] = "Backspace", [0x09] = "Tab", [0x0D] = "Enter", [0x10] = "Shift",
    [0x11] = "Ctrl", [0x12] = "Alt", [0x13] = "Pause", [0x14] = "Caps Lock",
    [0x1B] = "ESC", [0x20] = "Space", [0x21] = "Page Up", [0x22] = "Page Down",
    [0x23] = "End", [0x24] = "Home", [0x25] = "Left", [0x26] = "Up",
    [0x27] = "Right", [0x28] = "Down", [0x2D] = "Insert", [0x2E] = "Delete",
    [0x30] = "0", [0x31] = "1", [0x32] = "2", [0x33] = "3", [0x34] = "4",
    [0x35] = "5", [0x36] = "6", [0x37] = "7", [0x38] = "8", [0x39] = "9",
    [0x41] = "A", [0x42] = "B", [0x43] = "C", [0x44] = "D", [0x45] = "E",
    [0x46] = "F", [0x47] = "G", [0x48] = "H", [0x49] = "I", [0x4A] = "J",
    [0x4B] = "K", [0x4C] = "L", [0x4D] = "M", [0x4E] = "N", [0x4F] = "O",
    [0x50] = "P", [0x51] = "Q", [0x52] = "R", [0x53] = "S", [0x54] = "T",
    [0x55] = "U", [0x56] = "V", [0x57] = "W", [0x58] = "X", [0x59] = "Y",
    [0x5A] = "Z", [0x60] = "Numpad 0", [0x61] = "Numpad 1", [0x62] = "Numpad 2",
    [0x63] = "Numpad 3", [0x64] = "Numpad 4", [0x65] = "Numpad 5", [0x66] = "Numpad 6",
    [0x67] = "Numpad 7", [0x68] = "Numpad 8", [0x69] = "Numpad 9",
    [0x6A] = "Multiply", [0x6B] = "Add", [0x6D] = "Subtract", [0x6E] = "Decimal",
    [0x6F] = "Divide", [0x70] = "F1", [0x71] = "F2", [0x72] = "F3", [0x73] = "F4",
    [0x74] = "F5", [0x75] = "F6", [0x76] = "F7", [0x77] = "F8", [0x78] = "F9",
    [0x79] = "F10", [0x7A] = "F11", [0x7B] = "F12",
    [0x90] = "Num Lock", [0x91] = "Scroll Lock",
    [0xA0] = "Left Shift", [0xA1] = "Right Shift", [0xA2] = "Left Ctrl",
    [0xA3] = "Right Ctrl", [0xA4] = "Left Alt", [0xA5] = "Right Alt"
}

function Menu.GetKeyName(keyCode)
    return Menu.KeyNames[keyCode] or ("Key 0x" .. string.format("%02X", keyCode))
end

function Menu.HandleInput()
    if Menu.IsLoading or not Menu.LoadingComplete then
        return
    end

    if Menu.InputOpen then
        return
    end

    if Menu.SelectingBind then
        if not (Susano and Susano.GetAsyncKeyState) then
            return
        end

        if Menu.IsKeyJustPressed(0x0D) then
            if Menu.BindingKey and Menu.BindingItem then
                Menu.BindingItem.bindKey = Menu.BindingKey
                Menu.BindingItem.bindKeyName = Menu.BindingKeyName
                local itemName = Menu.BindingItem.name or "option"
                local savedKeyName = Menu.BindingKeyName
                Menu.SelectingBind = false
                Menu.BindingItem = nil
                Menu.BindingKey = nil
                Menu.BindingKeyName = nil
                print("Bind set for " .. itemName .. ": " .. tostring(savedKeyName))
            end
            return
        end

        local keysToCheck = {
            0x41, 0x42, 0x43, 0x44, 0x45, 0x46, 0x47, 0x48, 0x49, 0x4A, 0x4B, 0x4C, 0x4D,
            0x4E, 0x4F, 0x50, 0x51, 0x52, 0x53, 0x54, 0x55, 0x56, 0x57, 0x58, 0x59, 0x5A,
            0x30, 0x31, 0x32, 0x33, 0x34, 0x35, 0x36, 0x37, 0x38, 0x39,
            0x20, 0x1B, 0x08, 0x09, 0x10, 0x11, 0x12,
            0x25, 0x26, 0x27, 0x28,
            0x70, 0x71, 0x72, 0x73, 0x74, 0x75, 0x76, 0x77, 0x78, 0x79, 0x7A, 0x7B
        }

        for _, keyCode in ipairs(keysToCheck) do
            if keyCode ~= 0x0D then
                local down, pressed = Susano.GetAsyncKeyState(keyCode)
                if down == true or pressed == true then
                    local wasDown = Menu.KeyStates[keyCode] or false
                    if (pressed == true) or (down == true and not wasDown) then
                        Menu.BindingKey = keyCode
                        Menu.BindingKeyName = Menu.GetKeyName(keyCode)
                        Menu.KeyStates[keyCode] = true
                        break
                    end
                    if down == true then
                        Menu.KeyStates[keyCode] = true
                    else
                        Menu.KeyStates[keyCode] = false
                    end
                end
            end
        end
        return
    end

    if Menu.SelectingKey then
        if not (Susano and Susano.GetAsyncKeyState) then
            return
        end

        if Menu.IsKeyJustPressed(0x0D) then
            if Menu.SelectedKey then
                Menu.SelectingKey = false
            end
            return
        end

        local keysToCheck = {
            0x41, 0x42, 0x43, 0x44, 0x45, 0x46, 0x47, 0x48, 0x49, 0x4A, 0x4B, 0x4C, 0x4D,
            0x4E, 0x4F, 0x50, 0x51, 0x52, 0x53, 0x54, 0x55, 0x56, 0x57, 0x58, 0x59, 0x5A,
            0x30, 0x31, 0x32, 0x33, 0x34, 0x35, 0x36, 0x37, 0x38, 0x39,
            0x20, 0x1B, 0x08, 0x09, 0x10, 0x11, 0x12,
            0x25, 0x26, 0x27, 0x28,
            0x70, 0x71, 0x72, 0x73, 0x74, 0x75, 0x76, 0x77, 0x78, 0x79, 0x7A, 0x7B
        }

        for _, keyCode in ipairs(keysToCheck) do
            if keyCode ~= 0x0D then
                local down, pressed = Susano.GetAsyncKeyState(keyCode)
                if down == true or pressed == true then
                    local wasDown = Menu.KeyStates[keyCode] or false
                    if (pressed == true) or (down == true and not wasDown) then
                        Menu.SelectedKey = keyCode
                        Menu.SelectedKeyName = Menu.GetKeyName(keyCode)
                        Menu.KeyStates[keyCode] = true
                        break
                    end
                    if down == true then
                        Menu.KeyStates[keyCode] = true
                    else
                        Menu.KeyStates[keyCode] = false
                    end
                end
            end
        end
        return
    end

    if Susano and Susano.GetAsyncKeyState then
        if Menu.Categories then
            for _, category in ipairs(Menu.Categories) do
                if category and category.hasTabs and category.tabs then
                    for _, tab in ipairs(category.tabs) do
                        if tab and tab.items then
                            for _, item in ipairs(tab.items) do
                                if item and item.bindKey and (item.type == "toggle" or item.type == "action") then
                                    local down, pressed = Susano.GetAsyncKeyState(item.bindKey)
                                    local wasDown = Menu.KeyStates[item.bindKey] or false

                                    if down == true then
                                        Menu.KeyStates[item.bindKey] = true
                                    else
                                        Menu.KeyStates[item.bindKey] = false
                                    end

                                    if (pressed == true) or (down == true and not wasDown) then
                                        if item.type == "toggle" then
                                            item.value = not item.value
                                            if item.name == "Editor Mode" then
                                                Menu.EditorMode = item.value
                                            end
                                            if item.onClick then
                                                item.onClick(item.value)
                                            end
                                            print("Toggled " .. (item.name or "option") .. " to " .. tostring(item.value))
                                        elseif item.type == "action" then
                                            if item.onClick then
                                                item.onClick()
                                            end
                                            print("Executed action: " .. (item.name or "option"))
                                        end
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
    end

    local toggleKeyCode = Menu.SelectedKey or 0x31
    if Susano and Susano.GetAsyncKeyState then
        local down, pressed = Susano.GetAsyncKeyState(toggleKeyCode)

        local wasDown = Menu.KeyStates[toggleKeyCode] or false
        local keyPressed = false

        if pressed == true then
            keyPressed = true
        elseif down == true and not wasDown then
            keyPressed = true
        end

        if down == true then
            Menu.KeyStates[toggleKeyCode] = true
        else
            Menu.KeyStates[toggleKeyCode] = false
        end

        if keyPressed then
            local wasVisible = Menu.Visible
            Menu.Visible = not Menu.Visible

            if wasVisible and not Menu.Visible and not Menu.ShowKeybinds then
                if Susano and Susano.ResetFrame then
                    Susano.ResetFrame()
                end
            end
        end
    end

    if not Menu.Visible then
        return
    end

    if Menu.EditorMode then
        -- Q moves the menu left; E moves it right. No mouse or arrow-key movement.
        local screenW = Menu.GetScreenSize()

        local moveSpeed = 8.0
        if Menu.IsKeyJustPressed(0x51) then
            Menu.Position.x = math.max(0, Menu.Position.x - moveSpeed)
        end
        if Menu.IsKeyJustPressed(0x45) then
            Menu.Position.x = math.min(screenW - Menu.GetScaledPosition().width, Menu.Position.x + moveSpeed)
        end
        return
    end

    if Menu.OpenedCategory then
        local category = Menu.Categories[Menu.OpenedCategory]
        if not category or not category.hasTabs or not category.tabs then
            Menu.OpenedCategory = nil
            return
        end

        local currentTab = category.tabs[Menu.CurrentTab]
        if currentTab and currentTab.items then
            if Susano and Susano.GetAsyncKeyState then
                local upDown, upPressed = Susano.GetAsyncKeyState(0x26)
                local downDown, downPressed = Susano.GetAsyncKeyState(0x28)
                local eDown, ePressed = Susano.GetAsyncKeyState(0x45)
                local qDown, qPressed = Susano.GetAsyncKeyState(0x51)  -- toegevoegd voor Q
                local backDown, backPressed = Susano.GetAsyncKeyState(0x08)
                local leftDown, leftPressed = Susano.GetAsyncKeyState(0x25)
                local rightDown, rightPressed = Susano.GetAsyncKeyState(0x27)
                local f9Down, f9Pressed = Susano.GetAsyncKeyState(0x78)

                local upWasDown = Menu.KeyStates[0x26] or false
                local downWasDown = Menu.KeyStates[0x28] or false
                local eWasDown = Menu.KeyStates[0x45] or false
                local qWasDown = Menu.KeyStates[0x51] or false  -- voor Q
                local backWasDown = Menu.KeyStates[0x08] or false
                local leftWasDown = Menu.KeyStates[0x25] or false
                local rightWasDown = Menu.KeyStates[0x27] or false
                local f9WasDown = Menu.KeyStates[0x78] or false

                if upDown == true then Menu.KeyStates[0x26] = true else Menu.KeyStates[0x26] = false end
                if downDown == true then Menu.KeyStates[0x28] = true else Menu.KeyStates[0x28] = false end
                if eDown == true then Menu.KeyStates[0x45] = true else Menu.KeyStates[0x45] = false end
                if qDown == true then Menu.KeyStates[0x51] = true else Menu.KeyStates[0x51] = false end
                if backDown == true then Menu.KeyStates[0x08] = true else Menu.KeyStates[0x08] = false end
                if leftDown == true then Menu.KeyStates[0x25] = true else Menu.KeyStates[0x25] = false end
                if rightDown == true then Menu.KeyStates[0x27] = true else Menu.KeyStates[0x27] = false end
                if f9Down == true then Menu.KeyStates[0x78] = true else Menu.KeyStates[0x78] = false end

                if (f9Pressed == true) or (f9Down == true and not f9WasDown) then
                    if Menu.CurrentItem > 0 and Menu.CurrentItem <= #currentTab.items then
                        local selectedItem = currentTab.items[Menu.CurrentItem]
                        if selectedItem and not selectedItem.isSeparator then
                            Menu.SelectingBind = true
                            Menu.BindingItem = selectedItem
                            Menu.BindingKey = nil
                            Menu.BindingKeyName = nil
                            if not selectedItem.bindKey then
                                selectedItem.bindKey = nil
                                selectedItem.bindKeyName = nil
                            else
                                Menu.BindingKey = selectedItem.bindKey
                                Menu.BindingKeyName = selectedItem.bindKeyName
                            end
                        end
                    end
                end

                if (upPressed == true) or (upDown == true and not upWasDown) then
                    Menu.CurrentItem = findNextNonSeparator(currentTab.items, Menu.CurrentItem, -1)
                elseif (downPressed == true) or (downDown == true and not downWasDown) then
                    Menu.CurrentItem = findNextNonSeparator(currentTab.items, Menu.CurrentItem, 1)
                elseif (qPressed == true) or (qDown == true and not qWasDown) then
                    -- Zelfde als A: naar links
                    if Menu.CurrentTab > 1 then
                        Menu.CurrentTab = Menu.CurrentTab - 1
                        local newTab = category.tabs[Menu.CurrentTab]
                        if newTab and newTab.items then
                            Menu.CurrentItem = findNextNonSeparator(newTab.items, 0, 1)
                        else
                            Menu.CurrentItem = 1
                        end
                        Menu.ItemScrollOffset = 0
                    elseif Menu.TopLevelTabs then
                        Menu.CurrentTopTab = Menu.CurrentTopTab - 1
                        if Menu.CurrentTopTab < 1 then Menu.CurrentTopTab = #Menu.TopLevelTabs end
                        Menu.UpdateCategoriesFromTopTab()
                    end
                elseif (ePressed == true) or (eDown == true and not eWasDown) then
                    if Menu.CurrentTab < #category.tabs then
                        Menu.CurrentTab = Menu.CurrentTab + 1
                        local newTab = category.tabs[Menu.CurrentTab]
                        if newTab and newTab.items then
                            Menu.CurrentItem = findNextNonSeparator(newTab.items, 0, 1)
                        else
                            Menu.CurrentItem = 1
                        end
                        Menu.ItemScrollOffset = 0
                    elseif Menu.TopLevelTabs then
                         Menu.CurrentTopTab = Menu.CurrentTopTab + 1
                         if Menu.CurrentTopTab > #Menu.TopLevelTabs then Menu.CurrentTopTab = 1 end
                         Menu.UpdateCategoriesFromTopTab()
                    end
                elseif (backPressed == true) or (backDown == true and not backWasDown) then
                    if Menu.TopLevelTabs and Menu.TopLevelTabs[Menu.CurrentTopTab].autoOpen then
                         if Menu.CurrentTopTab > 1 then
                             Menu.CurrentTopTab = 1
                             Menu.UpdateCategoriesFromTopTab()
                         else
                             Menu.Visible = false
                         end
                    else
                        Menu.OpenedCategory = nil
                        Menu.CurrentItem = 1
                        Menu.CurrentTab = 1
                        Menu.ItemScrollOffset = 0
                    end
                elseif (leftPressed == true) or (leftDown == true and not leftWasDown) then
                    if Menu.CurrentItem > 0 and Menu.CurrentItem <= #currentTab.items then
                        local selectedItem = currentTab.items[Menu.CurrentItem]
                        if selectedItem then
                            if selectedItem.type == "slider" then
                                local step = 1.0
                                if selectedItem.step then
                                    step = selectedItem.step
                                end
                                selectedItem.value = math.max(selectedItem.min or 0.0, (selectedItem.value or selectedItem.min or 0.0) - step)
                                if selectedItem.name == "Smooth Menu" then
                                    Menu.SmoothFactor = selectedItem.value / 100.0
                                elseif selectedItem.name == "Menu Size" then
                                    Menu.Scale = selectedItem.value / 100.0
                                    Menu.ApplyMenuSide(Menu.MenuSide)
                                end
                                if selectedItem.onClick then selectedItem.onClick(selectedItem.value) end
                            elseif selectedItem.type == "toggle" and selectedItem.hasSlider then
                                local step = selectedItem.sliderStep or 0.1
                                selectedItem.sliderValue = math.max(selectedItem.sliderMin or 0.0, (selectedItem.sliderValue or selectedItem.sliderMin or 0.0) - step)
                            elseif selectedItem.type == "toggle_selector" then
                                local currentIndex = selectedItem.selected or 1
                                if selectedItem.options and #selectedItem.options > 0 then
                                    currentIndex = currentIndex - 1
                                    if currentIndex < 1 then
                                        currentIndex = #selectedItem.options
                                    end
                                end
                                selectedItem.selected = currentIndex
                            elseif selectedItem.type == "selector" then
                                local currentIndex = selectedItem.selected or 1

                                local isWardrobeSelector = false
                                local wardrobeItemNames = {"Hat", "Mask", "Glasses", "Torso", "Tshirt", "Pants", "Shoes"}
                                for _, name in ipairs(wardrobeItemNames) do
                                    if selectedItem.name == name then
                                        isWardrobeSelector = true
                                        break
                                    end
                                end

                                if isWardrobeSelector then
                                    currentIndex = math.max(1, currentIndex - 1)
                                else
                                    if selectedItem.options and #selectedItem.options > 0 then
                                        currentIndex = currentIndex - 1
                                        if currentIndex < 1 then
                                            currentIndex = #selectedItem.options
                                        end
                                    end
                                end
                                selectedItem.selected = currentIndex
                                applySelectorSetting(selectedItem)

                            end
                        end
                    end
                elseif (rightPressed == true) or (rightDown == true and not rightWasDown) then
                    if Menu.CurrentItem > 0 and Menu.CurrentItem <= #currentTab.items then
                        local selectedItem = currentTab.items[Menu.CurrentItem]
                        if selectedItem then
                            if selectedItem.type == "slider" then
                                local step = 1.0
                                if selectedItem.step then
                                    step = selectedItem.step
                                end
                                selectedItem.value = math.min(selectedItem.max or 100.0, (selectedItem.value or selectedItem.min or 0.0) + step)
                                if selectedItem.name == "Smooth Menu" then
                                    Menu.SmoothFactor = selectedItem.value / 100.0
                                elseif selectedItem.name == "Menu Size" then
                                    Menu.Scale = selectedItem.value / 100.0
                                    Menu.ApplyMenuSide(Menu.MenuSide)
                                end
                                if selectedItem.onClick then selectedItem.onClick(selectedItem.value) end
                            elseif selectedItem.type == "toggle" and selectedItem.hasSlider then
                                local step = selectedItem.sliderStep or 0.1
                                selectedItem.sliderValue = math.min(selectedItem.sliderMax or 100.0, (selectedItem.sliderValue or selectedItem.sliderMin or 0.0) + step)
                            elseif selectedItem.type == "toggle_selector" then
                                local currentIndex = selectedItem.selected or 1
                                if selectedItem.options and #selectedItem.options > 0 then
                                    currentIndex = currentIndex + 1
                                    if currentIndex > #selectedItem.options then
                                        currentIndex = 1
                                    end
                                end
                                selectedItem.selected = currentIndex
                            elseif selectedItem.type == "selector" then
                                local currentIndex = selectedItem.selected or 1

                                local isWardrobeSelector = false
                                local wardrobeItemNames = {"Hat", "Mask", "Glasses", "Torso", "Tshirt", "Pants", "Shoes"}
                                for _, name in ipairs(wardrobeItemNames) do
                                    if selectedItem.name == name then
                                        isWardrobeSelector = true
                                        break
                                    end
                                end

                                if isWardrobeSelector then
                                    currentIndex = currentIndex + 1
                                else
                                    if selectedItem.options and #selectedItem.options > 0 then
                                        currentIndex = currentIndex + 1
                                        if currentIndex > #selectedItem.options then
                                            currentIndex = 1
                                        end
                                    end
                                end
                                selectedItem.selected = currentIndex
                                applySelectorSetting(selectedItem)

                            end
                        end
                    end
                end
            end

            if Menu.IsKeyJustPressed(0x0D) then
                local item = currentTab.items[Menu.CurrentItem]
                if item and not item.isSeparator then
                    if item.type == "toggle" or item.type == "toggle_selector" then
                        item.value = not item.value
                        if item.name == "Show Menu Keybinds" then
                            Menu.ShowKeybinds = item.value
                        elseif item.name == "Editor Mode" then
                            Menu.EditorMode = item.value
                        elseif item.name == "Flakes" then
                            Menu.ShowSnowflakes = item.value
                        end
                        if item.onClick then item.onClick(item.value) end
                    elseif item.type == "action" then
                        if item.name == "Change Menu Keybind" then
                            Menu.SelectingKey = true
                            Menu.SelectedKey = Menu.SelectedKey
                            Menu.SelectedKeyName = Menu.SelectedKeyName
                            print("Changing menu keybind...")
                        end
                        if item.onClick then item.onClick() end
                    elseif item.type == "selector" then
                        if (item.name == "Menu Position" or item.name == "Vertical Position" or item.name == "Scroll Bar Position") and item.options and #item.options > 0 then
                            item.selected = ((item.selected or 1) % #item.options) + 1
                            applySelectorSetting(item)
                        end
                        if item.onClick then
                             local option = (item.options and item.options[item.selected]) or nil
                             item.onClick(item.selected, option)
                        end
                    end
                end
            end
        end
    else
        if not Menu.Categories or #Menu.Categories < 2 then
            return
        end
        if Susano and Susano.GetAsyncKeyState then
            local upDown, upPressed = Susano.GetAsyncKeyState(0x26)
            local downDown, downPressed = Susano.GetAsyncKeyState(0x28)
            local qDown, qPressed = Susano.GetAsyncKeyState(0x51)
            local eDown, ePressed = Susano.GetAsyncKeyState(0x45)

            local upWasDown = Menu.KeyStates[0x26] or false
            local downWasDown = Menu.KeyStates[0x28] or false
            local qWasDown = Menu.KeyStates[0x51] or false
            local eWasDown = Menu.KeyStates[0x45] or false

            if upDown == true then Menu.KeyStates[0x26] = true else Menu.KeyStates[0x26] = false end
            if downDown == true then Menu.KeyStates[0x28] = true else Menu.KeyStates[0x28] = false end
            if qDown == true then Menu.KeyStates[0x51] = true else Menu.KeyStates[0x51] = false end
            if eDown == true then Menu.KeyStates[0x45] = true else Menu.KeyStates[0x45] = false end

            if (upPressed == true) or (upDown == true and not upWasDown) then
                Menu.CurrentCategory = Menu.CurrentCategory - 1
                if Menu.CurrentCategory < 2 then
                    Menu.CurrentCategory = #Menu.Categories
                end
            elseif (downPressed == true) or (downDown == true and not downWasDown) then
                Menu.CurrentCategory = Menu.CurrentCategory + 1
                if Menu.CurrentCategory > #Menu.Categories then
                    Menu.CurrentCategory = 2
                end
            elseif (qPressed == true) or (qDown == true and not qWasDown) then
                if Menu.TopLevelTabs then
                    Menu.CurrentTopTab = Menu.CurrentTopTab - 1
                    if Menu.CurrentTopTab < 1 then Menu.CurrentTopTab = #Menu.TopLevelTabs end
                    Menu.UpdateCategoriesFromTopTab()
                end
            elseif (ePressed == true) or (eDown == true and not eWasDown) then
                if Menu.TopLevelTabs then
                    Menu.CurrentTopTab = Menu.CurrentTopTab + 1
                    if Menu.CurrentTopTab > #Menu.TopLevelTabs then Menu.CurrentTopTab = 1 end
                    Menu.UpdateCategoriesFromTopTab()
                end
            end
        end

        if Menu.IsKeyJustPressed(0x0D) then
            local category = Menu.Categories[Menu.CurrentCategory]
            if category and category.hasTabs and category.tabs then
                Menu.OpenedCategory = Menu.CurrentCategory
                Menu.CurrentTab = 1
                if category.tabs[1] and category.tabs[1].items then
                    Menu.CurrentItem = findNextNonSeparator(category.tabs[1].items, 0, 1)
                else
                    Menu.CurrentItem = 1
                end
                Menu.ItemScrollOffset = 0
            end
        end
    end
end


CreateThread(function()
    Menu.LoadingStartTime = GetGameTimer() or 0

    while Menu.IsLoading do
        local currentTime = GetGameTimer() or Menu.LoadingStartTime
        local elapsedTime = currentTime - Menu.LoadingStartTime

        Menu.LoadingProgress = (elapsedTime / Menu.LoadingDuration) * 100.0

        if Menu.LoadingProgress >= 100.0 then
            Menu.LoadingProgress = 100.0
            Menu.IsLoading = false
            Menu.LoadingComplete = true
            Menu.SelectingKey = true
            if Menu.Notify then
                Menu.Notify("info", "AMIWA", "UI Ready", 3500)
            end
            break
        end

        Wait(0)
    end
end)

CreateThread(function()
    -- Apply the requested right-side layout once, after all layout helpers exist.
    Menu.ApplyMenuSide("Right")

    while true do
        Menu.Render()

        if Menu.LoadingComplete then
            Menu.HandleInput()
        end

        Wait(0)
    end
end)


function Menu.OpenInput(title, subtitle, callback)
    if type(subtitle) == "function" then
        callback = subtitle
        subtitle = "Enter text below"
    end
    Menu.InputTitle = title
    Menu.InputSubtitle = subtitle
    Menu.InputText = ""
    Menu.InputCallback = callback
    Menu.InputOpen = true
    Menu.SelectingKey = false
    Menu.SelectingBind = false
end

function Menu.DrawInputWindow()
    if not Menu.InputOpen then return end
    
    local screenWidth, screenHeight = Menu.GetScreenSize()
    
    if Susano and Susano.DrawRectFilled then
        Susano.DrawRectFilled(0, 0, screenWidth, screenHeight, 0, 0, 0, 0.6, 0)
    else
        Menu.DrawRect(0, 0, screenWidth, screenHeight, 0, 0, 0, 150)
    end
    
    local width = 350
    local height = 130
    local x = (screenWidth / 2) - (width / 2)
    local y = (screenHeight / 2) - (height / 2)
    
    if Susano and Susano.DrawRectFilled then
        Susano.DrawRectFilled(x, y, width, height, 0.08, 0.08, 0.08, 1.0, 6)
    else
        Menu.DrawRect(x, y, width, height, 20, 20, 20, 255)
    end
    
    local r = (Menu.Colors.SelectedBg and Menu.Colors.SelectedBg.r) and (Menu.Colors.SelectedBg.r / 255.0) or 1.0
    local g = (Menu.Colors.SelectedBg and Menu.Colors.SelectedBg.g) and (Menu.Colors.SelectedBg.g / 255.0) or 0.0
    local b = (Menu.Colors.SelectedBg and Menu.Colors.SelectedBg.b) and (Menu.Colors.SelectedBg.b / 255.0) or 1.0
    
    if Susano and Susano.DrawRectFilled then
        Susano.DrawRectFilled(x, y, width, 2, r, g, b, 1.0, 0)
    else
        Menu.DrawRect(x, y, width, 2, math.floor(r*255), math.floor(g*255), math.floor(b*255), 255)
    end
    
    local titleText = Menu.InputTitle or "Input"
    local titleSize = 20
    local titleWidth = Menu.GetTextWidth(titleText, titleSize)
    local titleX = x + (width / 2) - (titleWidth / 2)
    Menu.DrawText(titleX, y + 15, titleText, titleSize, 1.0, 1.0, 1.0, 1.0, nil, true)
    
    local subText = Menu.InputSubtitle or "Enter text below:"
    Menu.DrawText(x + 20, y + 45, subText, 14, 0.7, 0.7, 0.7, 1.0, nil, true)
    
    local boxW = width - 40
    local boxH = 30
    local boxX = x + 20
    local boxY = y + 70
    
    if Susano and Susano.DrawRectFilled then
        Susano.DrawRectFilled(boxX - 1, boxY - 1, boxW + 2, boxH + 2, 1.0, 1.0, 1.0, 0.8, 4)
        Susano.DrawRectFilled(boxX, boxY, boxW, boxH, 0.15, 0.15, 0.15, 1.0, 4)
    else
        Menu.DrawRect(boxX, boxY, boxW, boxH, 40, 40, 40, 255)
    end
    
    local displayText = Menu.InputText or ""
    if math.floor(GetGameTimer() / 500) % 2 == 0 then
        displayText = displayText .. "|"
    end
    
    local maxDisplayChars = 30
    if string.len(displayText) > maxDisplayChars then
        displayText = "..." .. string.sub(displayText, -maxDisplayChars)
    end
    
    Menu.DrawText(boxX + 10, boxY + 5, displayText, 16, 1.0, 1.0, 1.0, 1.0, nil, true)
    
    if Susano and Susano.GetAsyncKeyState then
         if Menu.IsKeyJustPressed(0x0D) then
             Menu.InputOpen = false
             if Menu.InputCallback then
                 Menu.InputCallback(Menu.InputText)
             end
         end
         
         if Menu.IsKeyJustPressed(0x08) then
             if string.len(Menu.InputText) > 0 then
                 Menu.InputText = string.sub(Menu.InputText, 1, -2)
             end
         end
         
         if Menu.IsKeyJustPressed(0x1B) then
             Menu.InputOpen = false
         end
         
         local shiftPressed = false
         if Susano.GetAsyncKeyState(0x10) or Susano.GetAsyncKeyState(0xA0) or Susano.GetAsyncKeyState(0xA1) then
             shiftPressed = true
         end
         
         for i = 0x41, 0x5A do
             if Menu.IsKeyJustPressed(i) then
                 local char = string.char(i)
                 if not shiftPressed then
                     char = string.lower(char)
                 end
                 Menu.InputText = Menu.InputText .. char
             end
         end
         for i = 0x30, 0x39 do
             if Menu.IsKeyJustPressed(i) then
                 Menu.InputText = Menu.InputText .. string.char(i)
             end
         end
         if Menu.IsKeyJustPressed(0x20) then
             Menu.InputText = Menu.InputText .. " "
         end
         if Menu.IsKeyJustPressed(0xBD) then
             if shiftPressed then Menu.InputText = Menu.InputText .. "_" else Menu.InputText = Menu.InputText .. "-" end
         end
    end
end

if Menu.Banner.enabled and Menu.Banner.imageUrl then
    Menu.LoadBannerTexture(Menu.Banner.imageUrl)
end


return Menu
