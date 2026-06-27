--[[
    PremiumUI - Biblioteca de interface premium para Roblox
    Dark Theme + Neon Blue | Mobile & PC | Drag, Tabs, Notifications, Config Save
]]

local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer

local Library = {}
Library.Flags = {}
Library.ConfigFolder = "PremiumUI_Config"
Library.ConfigFile = "config.json"

----------------------------------------------------------------
-- THEME
----------------------------------------------------------------
local Theme = {
    Background     = Color3.fromRGB(18, 18, 22),
    Secondary      = Color3.fromRGB(26, 26, 32),
    Tertiary       = Color3.fromRGB(34, 34, 42),
    Stroke         = Color3.fromRGB(50, 50, 60),
    Text           = Color3.fromRGB(235, 235, 245),
    SubText        = Color3.fromRGB(150, 150, 165),
    Accent         = Color3.fromRGB(0, 170, 255),
    AccentDark     = Color3.fromRGB(0, 110, 190),
    Success        = Color3.fromRGB(60, 200, 120),
    Error          = Color3.fromRGB(230, 70, 70),
    Warning        = Color3.fromRGB(230, 180, 60),
}
Library.Theme = Theme

----------------------------------------------------------------
-- UTIL
----------------------------------------------------------------
local function create(class, props)
    local inst = Instance.new(class)
    for k, v in pairs(props or {}) do
        if k ~= "Parent" then
            inst[k] = v
        end
    end
    if props and props.Parent then
        inst.Parent = props.Parent
    end
    return inst
end

local function tween(obj, props, time, style, dir)
    time = time or 0.25
    style = style or Enum.EasingStyle.Quad
    dir = dir or Enum.EasingDirection.Out
    local t = TweenService:Create(obj, TweenInfo.new(time, style, dir), props)
    t:Play()
    return t
end

local function corner(parent, radius)
    return create("UICorner", { CornerRadius = UDim.new(0, radius or 8), Parent = parent })
end

local function stroke(parent, color, thickness, transparency)
    return create("UIStroke", {
        Color = color or Theme.Stroke,
        Thickness = thickness or 1,
        Transparency = transparency or 0,
        Parent = parent,
    })
end

local function gradient(parent, rotation, colorSeq)
    return create("UIGradient", {
        Rotation = rotation or 90,
        Color = colorSeq or ColorSequence.new(Theme.Secondary, Theme.Background),
        Parent = parent,
    })
end

local function padding(parent, l, r, t, b)
    return create("UIPadding", {
        PaddingLeft = UDim.new(0, l or 8),
        PaddingRight = UDim.new(0, r or 8),
        PaddingTop = UDim.new(0, t or 8),
        PaddingBottom = UDim.new(0, b or 8),
        Parent = parent,
    })
end

local function makeDraggable(frame, handle)
    handle = handle or frame
    local dragging = false
    local dragStart, startPos

    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = frame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    handle.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            frame.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end)
end

----------------------------------------------------------------
-- CONFIG SAVE / LOAD
----------------------------------------------------------------
local function saveConfig()
    local ok, encoded = pcall(function()
        return HttpService:JSONEncode(Library.Flags)
    end)
    if ok and writefile then
        pcall(function()
            if not isfolder(Library.ConfigFolder) then
                makefolder(Library.ConfigFolder)
            end
            writefile(Library.ConfigFolder .. "/" .. Library.ConfigFile, encoded)
        end)
    end
end

local function loadConfig()
    if readfile and isfile and isfile(Library.ConfigFolder .. "/" .. Library.ConfigFile) then
        local ok, data = pcall(function()
            return HttpService:JSONDecode(readfile(Library.ConfigFolder .. "/" .. Library.ConfigFile))
        end)
        if ok and type(data) == "table" then
            for k, v in pairs(data) do
                Library.Flags[k] = v
            end
        end
    end
end
loadConfig()

----------------------------------------------------------------
-- ROOT GUI
----------------------------------------------------------------
local function createRoot()
    local existing = CoreGui:FindFirstChild("PremiumUI_ScreenGui")
    if existing then existing:Destroy() end

    local screenGui = create("ScreenGui", {
        Name = "PremiumUI_ScreenGui",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        IgnoreGuiInset = true,
        Parent = CoreGui,
    })
    return screenGui
end

----------------------------------------------------------------
-- NOTIFICATIONS
----------------------------------------------------------------
local NotifyHolder

local function setupNotifyHolder(screenGui)
    NotifyHolder = create("Frame", {
        Name = "NotifyHolder",
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -20, 1, -20),
        Size = UDim2.new(0, 300, 1, -40),
        Parent = screenGui,
    })
    create("UIListLayout", {
        Parent = NotifyHolder,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        VerticalAlignment = Enum.VerticalAlignment.Bottom,
        Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
    })
end

function Library:Notify(opts)
    opts = opts or {}
    local title = opts.Title or "NotificaÃ§Ã£o"
    local content = opts.Content or ""
    local duration = opts.Duration or 4
    local kind = opts.Type or "Info"

    local color = Theme.Accent
    if kind == "Success" then color = Theme.Success
    elseif kind == "Error" then color = Theme.Error
    elseif kind == "Warning" then color = Theme.Warning end

    local card = create("Frame", {
        BackgroundColor3 = Theme.Secondary,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        ClipsDescendants = true,
        BackgroundTransparency = 1,
        Parent = NotifyHolder,
    })
    corner(card, 10)
    stroke(card, color, 1, 0.3)
    padding(card, 12, 12, 10, 10)

    create("Frame", {
        BackgroundColor3 = color,
        Size = UDim2.new(0, 4, 1, -4),
        Position = UDim2.new(0, 0, 0, 2),
        Parent = card,
    }).Name = "AccentBar"
    corner(card.AccentBar, 4)

    local titleLbl = create("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, -10, 0, 18),
        Position = UDim2.new(0, 10, 0, 0),
        Font = Enum.Font.GothamBold,
        Text = title,
        TextColor3 = Theme.Text,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = card,
    })

    local contentLbl = create("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, -10, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        Position = UDim2.new(0, 10, 0, 20),
        Font = Enum.Font.Gotham,
        Text = content,
        TextWrapped = true,
        TextColor3 = Theme.SubText,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = card,
    })

    card.Size = UDim2.new(1, 0, 0, 0)
    tween(card, { BackgroundTransparency = 0 }, 0.25)
    task.wait()
    task.delay(duration, function()
        if card and card.Parent then
            local fade = tween(card, { BackgroundTransparency = 1 }, 0.3)
            tween(titleLbl, { TextTransparency = 1 }, 0.3)
            tween(contentLbl, { TextTransparency = 1 }, 0.3)
            fade.Completed:Wait()
            card:Destroy()
        end
    end)
end

----------------------------------------------------------------
-- CREATE WINDOW
----------------------------------------------------------------
function Library:CreateWindow(config)
    config = config or {}
    local windowName = config.Name or "Premium Hub"
    local subtitle = config.Subtitle or "v1.0"

    local screenGui = createRoot()
    setupNotifyHolder(screenGui)

    -- Main container
    local Main = create("Frame", {
        Name = "Main",
        BackgroundColor3 = Theme.Background,
        Position = UDim2.new(0.5, -290, 0.5, -190),
        Size = UDim2.new(0, 580, 0, 380),
        ClipsDescendants = true,
        Parent = screenGui,
    })
    corner(Main, 14)
    stroke(Main, Theme.Stroke, 1, 0.2)

    create("ImageLabel", {
        Name = "Shadow",
        BackgroundTransparency = 1,
        Image = "rbxassetid://1316045217",
        ImageColor3 = Color3.new(0, 0, 0),
        ImageTransparency = 0.4,
        ScaleType = Enum.ScaleType.Slice,
        SliceCenter = Rect.new(10, 10, 118, 118),
        Position = UDim2.new(0, -20, 0, -15),
        Size = UDim2.new(1, 40, 1, 40),
        ZIndex = 0,
        Parent = Main,
    })

    -- Top Bar
    local TopBar = create("Frame", {
        Name = "TopBar",
        BackgroundColor3 = Theme.Secondary,
        Size = UDim2.new(1, 0, 0, 46),
        Parent = Main,
    })
    corner(TopBar, 14)
    create("Frame", { -- masks bottom corners square
        BackgroundColor3 = Theme.Secondary,
        Position = UDim2.new(0, 0, 1, -14),
        Size = UDim2.new(1, 0, 0, 14),
        BorderSizePixel = 0,
        Parent = TopBar,
    })

    create("ImageLabel", {
        BackgroundTransparency = 1,
        Image = "rbxassetid://6034894313",
        ImageColor3 = Theme.Accent,
        Size = UDim2.new(0, 22, 0, 22),
        Position = UDim2.new(0, 14, 0.5, -11),
        Parent = TopBar,
    })

    local titleLbl = create("TextLabel", {
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        Text = windowName,
        TextColor3 = Theme.Text,
        TextSize = 16,
        TextXAlignment = Enum.TextXAlignment.Left,
        Position = UDim2.new(0, 46, 0, 6),
        Size = UDim2.new(0, 300, 0, 18),
        Parent = TopBar,
    })

    create("TextLabel", {
        BackgroundTransparency = 1,
        Font = Enum.Font.Gotham,
        Text = subtitle,
        TextColor3 = Theme.SubText,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        Position = UDim2.new(0, 46, 0, 24),
        Size = UDim2.new(0, 300, 0, 14),
        Parent = TopBar,
    })

    -- Window control buttons
    local function makeCtrlButton(icon, posX, hoverColor, callback)
        local btn = create("ImageButton", {
            BackgroundColor3 = Theme.Tertiary,
            Size = UDim2.new(0, 28, 0, 28),
            Position = UDim2.new(1, posX, 0.5, -14),
            Image = "",
            Parent = TopBar,
        })
        corner(btn, 8)
        create("ImageLabel", {
            BackgroundTransparency = 1,
            Image = icon,
            ImageColor3 = Theme.Text,
            Size = UDim2.new(0, 14, 0, 14),
            Position = UDim2.new(0.5, -7, 0.5, -7),
            Parent = btn,
        })
        btn.MouseEnter:Connect(function() tween(btn, { BackgroundColor3 = hoverColor }, 0.15) end)
        btn.MouseLeave:Connect(function() tween(btn, { BackgroundColor3 = Theme.Tertiary }, 0.15) end)
        btn.MouseButton1Click:Connect(callback)
        return btn
    end

    local minimized = false
    local originalSize = Main.Size

    makeCtrlButton("rbxassetid://6031094678", -40, Theme.Error, function()
        tween(Main, { Size = UDim2.new(0, Main.Size.X.Offset, 0, 0) }, 0.25)
        task.wait(0.25)
        screenGui:Destroy()
    end)

    makeCtrlButton("rbxassetid://6031091004", -76, Theme.AccentDark, function()
        minimized = not minimized
        if minimized then
            tween(Main, { Size = UDim2.new(0, originalSize.X.Offset, 0, 46) }, 0.3)
        else
            tween(Main, { Size = originalSize }, 0.3)
        end
    end)

    makeDraggable(Main, TopBar)

    -- Search bar
    local SearchBar = create("Frame", {
        Name = "SearchBar",
        BackgroundColor3 = Theme.Secondary,
        Position = UDim2.new(0, 12, 0, 56),
        Size = UDim2.new(0, 150, 0, 30),
        Parent = Main,
    })
    corner(SearchBar, 8)
    stroke(SearchBar, Theme.Stroke, 1, 0.3)

    create("ImageLabel", {
        BackgroundTransparency = 1,
        Image = "rbxassetid://6035047409",
        ImageColor3 = Theme.SubText,
        Size = UDim2.new(0, 14, 0, 14),
        Position = UDim2.new(0, 8, 0.5, -7),
        Parent = SearchBar,
    })

    local SearchBox = create("TextBox", {
        BackgroundTransparency = 1,
        PlaceholderText = "Pesquisar...",
        PlaceholderColor3 = Theme.SubText,
        Text = "",
        TextColor3 = Theme.Text,
        Font = Enum.Font.Gotham,
        TextSize = 13,
        Size = UDim2.new(1, -32, 1, 0),
        Position = UDim2.new(0, 28, 0, 0),
        TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false,
        Parent = SearchBar,
    })

    -- Tab list (left column)
    local TabList = create("Frame", {
        Name = "TabList",
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 12, 0, 96),
        Size = UDim2.new(0, 150, 1, -108),
        Parent = Main,
    })
    local TabListLayout = create("UIListLayout", {
        Parent = TabList,
        Padding = UDim.new(0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder,
    })

    -- Divider
    create("Frame", {
        BackgroundColor3 = Theme.Stroke,
        BackgroundTransparency = 0.5,
        Position = UDim2.new(0, 174, 0, 56),
        Size = UDim2.new(0, 1, 1, -68),
        Parent = Main,
    })

    -- Container for tab pages
    local PageContainer = create("Frame", {
        Name = "PageContainer",
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 186, 0, 56),
        Size = UDim2.new(1, -198, 1, -68),
        Parent = Main,
    })

    local Window = {}
    Window.Tabs = {}
    local tabButtons = {}
    local currentTab

    function Window:CreateTab(tabConfig)
        tabConfig = tabConfig or {}
        local tabName = tabConfig.Name or "Tab"
        local tabIcon = tabConfig.Icon or "rbxassetid://6034509993"

        local TabButton = create("TextButton", {
            BackgroundColor3 = Theme.Secondary,
            Size = UDim2.new(1, 0, 0, 36),
            Text = "",
            AutoButtonColor = false,
            Parent = TabList,
        })
        corner(TabButton, 8)

        local activeBar = create("Frame", {
            BackgroundColor3 = Theme.Accent,
            Size = UDim2.new(0, 3, 0, 0),
            Position = UDim2.new(0, 0, 0.5, 0),
            AnchorPoint = Vector2.new(0, 0.5),
            Parent = TabButton,
        })
        corner(activeBar, 2)

        create("ImageLabel", {
            BackgroundTransparency = 1,
            Image = tabIcon,
            ImageColor3 = Theme.SubText,
            Size = UDim2.new(0, 16, 0, 16),
            Position = UDim2.new(0, 12, 0.5, -8),
            Name = "Icon",
            Parent = TabButton,
        })

        create("TextLabel", {
            BackgroundTransparency = 1,
            Font = Enum.Font.GothamMedium,
            Text = tabName,
            TextColor3 = Theme.SubText,
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            Position = UDim2.new(0, 36, 0, 0),
            Size = UDim2.new(1, -42, 1, 0),
            Name = "Label",
            Parent = TabButton,
        })

        local Page = create("ScrollingFrame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 1, 0),
            CanvasSize = UDim2.new(0, 0, 0, 0),
            AutomaticCanvasSize = Enum.AutomaticCanvasSize.Y,
            ScrollBarThickness = 4,
            ScrollBarImageColor3 = Theme.Accent,
            Visible = false,
            Parent = PageContainer,
        })
        create("UIListLayout", {
            Parent = Page,
            Padding = UDim.new(0, 8),
            SortOrder = Enum.SortOrder.LayoutOrder,
        })
        padding(Page, 2, 8, 2, 8)

        local Tab = {}
        Tab.Page = Page
        Tab.Button = TabButton

        local function selectTab()
            if currentTab == Tab then return end
            for _, t in pairs(Window.Tabs) do
                t.Page.Visible = false
                tween(t.Button, { BackgroundColor3 = Theme.Secondary }, 0.2)
                tween(t.Button.Label, { TextColor3 = Theme.SubText }, 0.2)
                tween(t.Button.Icon, { ImageColor3 = Theme.SubText }, 0.2)
                tween(t.Button.ActiveBar or t.Button:FindFirstChildOfClass("Frame"), { Size = UDim2.new(0, 3, 0, 0) }, 0.2)
            end
            currentTab = Tab
            Page.Visible = true
            Page.GroupTransparency = 1
            tween(TabButton, { BackgroundColor3 = Theme.Tertiary }, 0.2)
            tween(TabButton.Label, { TextColor3 = Theme.Text }, 0.2)
            tween(TabButton.Icon, { ImageColor3 = Theme.Accent }, 0.2)
            tween(activeBar, { Size = UDim2.new(0, 3, 0, 20) }, 0.2)
        end

        TabButton.MouseButton1Click:Connect(selectTab)
        Tab.Select = selectTab

        ------------------------------------------------------------
        -- ELEMENT FACTORY HELPERS
        ------------------------------------------------------------
        local function newCard(height)
            local card = create("Frame", {
                BackgroundColor3 = Theme.Secondary,
                Size = UDim2.new(1, 0, 0, height or 40),
                AutomaticSize = height and Enum.AutomaticSize.None or Enum.AutomaticSize.Y,
                Parent = Page,
            })
            corner(card, 8)
            stroke(card, Theme.Stroke, 1, 0.4)
            return card
        end

        function Tab:CreateSection(name)
            local Section = {}
            local Header = create("TextLabel", {
                BackgroundTransparency = 1,
                Font = Enum.Font.GothamBold,
                Text = name or "Section",
                TextColor3 = Theme.Accent,
                TextSize = 13,
                TextXAlignment = Enum.TextXAlignment.Left,
                Size = UDim2.new(1, 0, 0, 22),
                Parent = Page,
            })

            function Section:CreateButton(opts)
                opts = opts or {}
                local card = newCard(38)
                local label = create("TextLabel", {
                    BackgroundTransparency = 1,
                    Font = Enum.Font.GothamMedium,
                    Text = opts.Name or "Button",
                    TextColor3 = Theme.Text,
                    TextSize = 13,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Position = UDim2.new(0, 12, 0, 0),
                    Size = UDim2.new(1, -50, 1, 0),
                    Parent = card,
                })
                local clickArea = create("TextButton", {
                    BackgroundTransparency = 1,
                    Text = "",
                    Size = UDim2.new(1, 0, 1, 0),
                    Parent = card,
                })
                clickArea.MouseButton1Click:Connect(function()
                    tween(card, { BackgroundColor3 = Theme.AccentDark }, 0.1)
                    task.wait(0.1)
                    tween(card, { BackgroundColor3 = Theme.Secondary }, 0.2)
                    if opts.Callback then
                        local ok, err = pcall(opts.Callback)
                        if not ok then warn("[PremiumUI] Button error: " .. tostring(err)) end
                    end
                end)
                return card
            end

            function Section:CreateToggle(opts)
                opts = opts or {}
                local flag = opts.Flag or opts.Name
                local state = Library.Flags[flag]
                if state == nil then state = opts.Default or false end
                Library.Flags[flag] = state

                local card = newCard(38)
                create("TextLabel", {
                    BackgroundTransparency = 1,
                    Font = Enum.Font.GothamMedium,
                    Text = opts.Name or "Toggle",
                    TextColor3 = Theme.Text,
                    TextSize = 13,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Position = UDim2.new(0, 12, 0, 0),
                    Size = UDim2.new(1, -60, 1, 0),
                    Parent = card,
                })

                local switchBg = create("Frame", {
                    BackgroundColor3 = state and Theme.Accent or Theme.Tertiary,
                    Position = UDim2.new(1, -46, 0.5, -11),
                    Size = UDim2.new(0, 36, 0, 22),
                    Parent = card,
                })
                corner(switchBg, 11)

                local knob = create("Frame", {
                    BackgroundColor3 = Color3.new(1, 1, 1),
                    Size = UDim2.new(0, 18, 0, 18),
                    Position = state and UDim2.new(1, -20, 0.5, -9) or UDim2.new(0, 2, 0.5, -9),
                    Parent = switchBg,
                })
                corner(knob, 9)

                local clickArea = create("TextButton", {
                    BackgroundTransparency = 1,
                    Text = "",
                    Size = UDim2.new(1, 0, 1, 0),
                    Parent = card,
                })

                local function setState(newState, fireCallback)
                    state = newState
                    Library.Flags[flag] = state
                    tween(switchBg, { BackgroundColor3 = state and Theme.Accent or Theme.Tertiary }, 0.2)
                    tween(knob, { Position = state and UDim2.new(1, -20, 0.5, -9) or UDim2.new(0, 2, 0.5, -9) }, 0.2)
                    if fireCallback and opts.Callback then
                        local ok, err = pcall(opts.Callback, state)
                        if not ok then warn("[PremiumUI] Toggle error: " .. tostring(err)) end
                    end
                    saveConfig()
                end

                clickArea.MouseButton1Click:Connect(function()
                    setState(not state, true)
                end)

                if opts.Callback and opts.Default ~= nil then
                    pcall(opts.Callback, state)
                end

                return { Set = function(_, v) setState(v, true) end }
            end

            function Section:CreateSlider(opts)
                opts = opts or {}
                local flag = opts.Flag or opts.Name
                local min = opts.Min or 0
                local max = opts.Max or 100
                local value = Library.Flags[flag]
                if value == nil then value = opts.Default or min end
                Library.Flags[flag] = value

                local card = newCard(50)
                create("TextLabel", {
                    BackgroundTransparency = 1,
                    Font = Enum.Font.GothamMedium,
                    Text = opts.Name or "Slider",
                    TextColor3 = Theme.Text,
                    TextSize = 13,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Position = UDim2.new(0, 12, 0, 6),
                    Size = UDim2.new(1, -70, 0, 16),
                    Parent = card,
                })
                local valueLbl = create("TextLabel", {
                    BackgroundTransparency = 1,
                    Font = Enum.Font.GothamBold,
                    Text = tostring(value),
                    TextColor3 = Theme.Accent,
                    TextSize = 13,
                    TextXAlignment = Enum.TextXAlignment.Right,
                    Position = UDim2.new(1, -60, 0, 6),
                    Size = UDim2.new(0, 48, 0, 16),
                    Parent = card,
                })

                local track = create("Frame", {
                    BackgroundColor3 = Theme.Tertiary,
                    Position = UDim2.new(0, 12, 0, 32),
                    Size = UDim2.new(1, -24, 0, 6),
                    Parent = card,
                })
                corner(track, 3)

                local fill = create("Frame", {
                    BackgroundColor3 = Theme.Accent,
                    Size = UDim2.new((value - min) / (max - min), 0, 1, 0),
                    Parent = track,
                })
                corner(fill, 3)

                local dragBtn = create("TextButton", {
                    BackgroundTransparency = 1,
                    Text = "",
                    Size = UDim2.new(1, 0, 1, 20),
                    Position = UDim2.new(0, 0, 0, -10),
                    Parent = track,
                })

                local function setFromAlpha(alpha)
                    alpha = math.clamp(alpha, 0, 1)
                    local newVal = min + (max - min) * alpha
                    if opts.Increment then
                        newVal = math.floor(newVal / opts.Increment + 0.5) * opts.Increment
                    else
                        newVal = math.floor(newVal + 0.5)
                    end
                    newVal = math.clamp(newVal, min, max)
                    value = newVal
                    Library.Flags[flag] = value
                    fill.Size = UDim2.new((value - min) / (max - min), 0, 1, 0)
                    valueLbl.Text = tostring(value)
                    if opts.Callback then
                        local ok, err = pcall(opts.Callback, value)
                        if not ok then warn("[PremiumUI] Slider error: " .. tostring(err)) end
                    end
                    saveConfig()
                end

                local dragging = false
                dragBtn.InputBegan:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1
                        or input.UserInputType == Enum.UserInputType.Touch then
                        dragging = true
                        local rel = (input.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X
                        setFromAlpha(rel)
                    end
                end)
                UserInputService.InputEnded:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1
                        or input.UserInputType == Enum.UserInputType.Touch then
                        dragging = false
                    end
                end)
                UserInputService.InputChanged:Connect(function(input)
                    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
                        or input.UserInputType == Enum.UserInputType.Touch) then
                        local rel = (input.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X
                        setFromAlpha(rel)
                    end
                end)

                return {
                    Set = function(_, v)
                        setFromAlpha((v - min) / (max - min))
                    end,
                }
            end

            function Section:CreateDropdown(opts)
                opts = opts or {}
                local flag = opts.Flag or opts.Name
                local options = opts.Options or {}
                local value = Library.Flags[flag] or opts.Default or options[1]
                Library.Flags[flag] = value

                local card = newCard(38)
                create("TextLabel", {
                    BackgroundTransparency = 1,
                    Font = Enum.Font.GothamMedium,
                    Text = opts.Name or "Dropdown",
                    TextColor3 = Theme.Text,
                    TextSize = 13,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Position = UDim2.new(0, 12, 0, 0),
                    Size = UDim2.new(0, 120, 1, 0),
                    Parent = card,
                })

                local selectorBtn = create("TextButton", {
                    BackgroundColor3 = Theme.Tertiary,
                    Position = UDim2.new(1, -132, 0.5, -13),
                    Size = UDim2.new(0, 120, 0, 26),
                    Text = "",
                    AutoButtonColor = false,
                    Parent = card,
                })
                corner(selectorBtn, 6)
                local selectorLbl = create("TextLabel", {
                    BackgroundTransparency = 1,
                    Font = Enum.Font.Gotham,
                    Text = tostring(value),
                    TextColor3 = Theme.SubText,
                    TextSize = 12,
                    Size = UDim2.new(1, -10, 1, 0),
                    Position = UDim2.new(0, 8, 0, 0),
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = selectorBtn,
                })

                local listFrame = create("Frame", {
                    BackgroundColor3 = Theme.Tertiary,
                    Position = UDim2.new(1, -132, 1, 4),
                    Size = UDim2.new(0, 120, 0, 0),
                    ClipsDescendants = true,
                    ZIndex = 5,
                    Visible = false,
                    Parent = card,
                })
                corner(listFrame, 6)
                stroke(listFrame, Theme.Stroke, 1, 0.3)
                local listLayout = create("UIListLayout", {
                    Parent = listFrame,
                    SortOrder = Enum.SortOrder.LayoutOrder,
                })

                local open = false
                local function closeList()
                    open = false
                    tween(listFrame, { Size = UDim2.new(0, 120, 0, 0) }, 0.15)
                    task.delay(0.15, function() listFrame.Visible = false end)
                end
                local function openList()
                    open = true
                    listFrame.Visible = true
                    local h = math.min(#options * 26, 130)
                    tween(listFrame, { Size = UDim2.new(0, 120, 0, h) }, 0.15)
                end

                selectorBtn.MouseButton1Click:Connect(function()
                    if open then closeList() else openList() end
                end)

                for _, optionVal in ipairs(options) do
                    local optBtn = create("TextButton", {
                        BackgroundColor3 = Theme.Tertiary,
                        Size = UDim2.new(1, 0, 0, 26),
                        Text = "",
                        AutoButtonColor = false,
                        ZIndex = 6,
                        Parent = listFrame,
                    })
                    create("TextLabel", {
                        BackgroundTransparency = 1,
                        Font = Enum.Font.Gotham,
                        Text = tostring(optionVal),
                        TextColor3 = Theme.Text,
                        TextSize = 12,
                        Position = UDim2.new(0, 8, 0, 0),
                        Size = UDim2.new(1, -10, 1, 0),
                        TextXAlignment = Enum.TextXAlignment.Left,
                        ZIndex = 6,
                        Parent = optBtn,
                    })
                    optBtn.MouseEnter:Connect(function() tween(optBtn, { BackgroundColor3 = Theme.AccentDark }, 0.1) end)
                    optBtn.MouseLeave:Connect(function() tween(optBtn, { BackgroundColor3 = Theme.Tertiary }, 0.1) end)
                    optBtn.MouseButton1Click:Connect(function()
                        value = optionVal
                        Library.Flags[flag] = value
                        selectorLbl.Text = tostring(value)
                        closeList()
                        if opts.Callback then
                            local ok, err = pcall(opts.Callback, value)
                            if not ok then warn("[PremiumUI] Dropdown error: " .. tostring(err)) end
                        end
                        saveConfig()
                    end)
                end

                return {
                    Set = function(_, v)
                        value = v
                        Library.Flags[flag] = value
                        selectorLbl.Text = tostring(value)
                    end,
                }
            end

            function Section:CreateColorPicker(opts)
                opts = opts or {}
                local flag = opts.Flag or opts.Name
                local default = opts.Default or Color3.fromRGB(255, 255, 255)
                local stored = Library.Flags[flag]
                local current = stored or default
                Library.Flags[flag] = current

                local card = newCard(38)
                create("TextLabel", {
                    BackgroundTransparency = 1,
                    Font = Enum.Font.GothamMedium,
                    Text = opts.Name or "Color",
                    TextColor3 = Theme.Text,
                    TextSize = 13,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Position = UDim2.new(0, 12, 0, 0),
                    Size = UDim2.new(1, -60, 1, 0),
                    Parent = card,
                })

                local swatch = create("TextButton", {
                    BackgroundColor3 = current,
                    Position = UDim2.new(1, -44, 0.5, -12),
                    Size = UDim2.new(0, 32, 0, 24),
                    Text = "",
                    AutoButtonColor = false,
                    Parent = card,
                })
                corner(swatch, 6)
                stroke(swatch, Theme.Stroke, 1, 0.2)

                local panel = create("Frame", {
                    BackgroundColor3 = Theme.Tertiary,
                    Position = UDim2.new(1, -180, 1, 6),
                    Size = UDim2.new(0, 168, 0, 0),
                    ClipsDescendants = true,
                    ZIndex = 5,
                    Visible = false,
                    Parent = card,
                })
                corner(panel, 8)
                stroke(panel, Theme.Stroke, 1, 0.2)
                padding(panel, 10, 10, 10, 10)

                local function makeChannel(labelText, order, initVal)
                    local row = create("Frame", {
                        BackgroundTransparency = 1,
                        Size = UDim2.new(1, 0, 0, 28),
                        LayoutOrder = order,
                        Parent = panel,
                    })
                    create("TextLabel", {
                        BackgroundTransparency = 1,
                        Font = Enum.Font.Gotham,
                        Text = labelText,
                        TextColor3 = Theme.SubText,
                        TextSize = 11,
                        Size = UDim2.new(0, 16, 1, 0),
                        Parent = row,
                    })
                    local track = create("Frame", {
                        BackgroundColor3 = Theme.Secondary,
                        Position = UDim2.new(0, 20, 0.5, -3),
                        Size = UDim2.new(1, -20, 0, 6),
                        Parent = row,
                    })
                    corner(track, 3)
                    local fill = create("Frame", {
                        BackgroundColor3 = Theme.Accent,
                        Size = UDim2.new(initVal / 255, 0, 1, 0),
                        Parent = track,
                    })
                    corner(fill, 3)
                    local drag = create("TextButton", {
                        BackgroundTransparency = 1,
                        Text = "",
                        Size = UDim2.new(1, 0, 1, 14),
                        Position = UDim2.new(0, 0, 0, -7),
                        Parent = track,
                    })
                    return track, fill, drag
                end

                create("UIListLayout", { Parent = panel, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder })

                local r, g, b = math.floor(current.R * 255), math.floor(current.G * 255), math.floor(current.B * 255)
                local rTrack, rFill, rDrag = makeChannel("R", 1, r)
                local gTrack, gFill, gDrag = makeChannel("G", 2, g)
                local bTrack, bFill, bDrag = makeChannel("B", 3, b)

                local function updateColor()
                    current = Color3.fromRGB(r, g, b)
                    Library.Flags[flag] = current
                    swatch.BackgroundColor3 = current
                    if opts.Callback then
                        local ok, err = pcall(opts.Callback, current)
                        if not ok then warn("[PremiumUI] ColorPicker error: " .. tostring(err)) end
                    end
                    saveConfig()
                end

                local function bindChannel(track, fill, drag, getSet)
                    local dragging = false
                    drag.InputBegan:Connect(function(input)
                        if input.UserInputType == Enum.UserInputType.MouseButton1
                            or input.UserInputType == Enum.UserInputType.Touch then
                            dragging = true
                            local rel = math.clamp((input.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
                            getSet(rel)
                            fill.Size = UDim2.new(rel, 0, 1, 0)
                            updateColor()
                        end
                    end)
                    UserInputService.InputEnded:Connect(function(input)
                        if input.UserInputType == Enum.UserInputType.MouseButton1
                            or input.UserInputType == Enum.UserInputType.Touch then
                            dragging = false
                        end
                    end)
                    UserInputService.InputChanged:Connect(function(input)
                        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
                            or input.UserInputType == Enum.UserInputType.Touch) then
                            local rel = math.clamp((input.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
                            getSet(rel)
                            fill.Size = UDim2.new(rel, 0, 1, 0)
                            updateColor()
                        end
                    end)
                end

                bindChannel(rTrack, rFill, rDrag, function(rel) r = math.floor(rel * 255) end)
                bindChannel(gTrack, gFill, gDrag, function(rel) g = math.floor(rel * 255) end)
                bindChannel(bTrack, bFill, bDrag, function(rel) b = math.floor(rel * 255) end)

                local open = false
                swatch.MouseButton1Click:Connect(function()
                    open = not open
                    panel.Visible = true
                    if open then
                        tween(panel, { Size = UDim2.new(0, 168, 0, 110) }, 0.15)
                    else
                        tween(panel, { Size = UDim2.new(0, 168, 0, 0) }, 0.15)
                        task.delay(0.15, function() if not open then panel.Visible = false end end)
                    end
                end)

                return { Set = function(_, c) current = c; swatch.BackgroundColor3 = c; Library.Flags[flag] = c end }
            end

            function Section:CreateTextbox(opts)
                opts = opts or {}
                local flag = opts.Flag or opts.Name
                local value = Library.Flags[flag] or opts.Default or ""
                Library.Flags[flag] = value

                local card = newCard(38)
                create("TextLabel", {
                    BackgroundTransparency = 1,
                    Font = Enum.Font.GothamMedium,
                    Text = opts.Name or "Textbox",
                    TextColor3 = Theme.Text,
                    TextSize = 13,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Position = UDim2.new(0, 12, 0, 0),
                    Size = UDim2.new(0, 100, 1, 0),
                    Parent = card,
                })
                local box = create("TextBox", {
                    BackgroundColor3 = Theme.Tertiary,
                    Position = UDim2.new(1, -150, 0.5, -13),
                    Size = UDim2.new(0, 138, 0, 26),
                    Text = tostring(value),
                    TextColor3 = Theme.Text,
                    PlaceholderText = opts.Placeholder or "",
                    PlaceholderColor3 = Theme.SubText,
                    Font = Enum.Font.Gotham,
                    TextSize = 12,
                    ClearTextOnFocus = false,
                    Parent = card,
                })
                corner(box, 6)
                padding(box, 8, 8, 0, 0)

                box.FocusLost:Connect(function(enterPressed)
                    value = box.Text
                    Library.Flags[flag] = value
                    if opts.Callback then
                        local ok, err = pcall(opts.Callback, value, enterPressed)
                        if not ok then warn("[PremiumUI] Textbox error: " .. tostring(err)) end
                    end
                    saveConfig()
                end)

                return { Set = function(_, v) box.Text = v; value = v; Library.Flags[flag] = v end }
            end

            function Section:CreateKeybind(opts)
                opts = opts or {}
                local flag = opts.Flag or opts.Name
                local current = Library.Flags[flag] or opts.Default or Enum.KeyCode.Unknown

                local card = newCard(38)
                create("TextLabel", {
                    BackgroundTransparency = 1,
                    Font = Enum.Font.GothamMedium,
                    Text = opts.Name or "Keybind",
                    TextColor3 = Theme.Text,
                    TextSize = 13,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Position = UDim2.new(0, 12, 0, 0),
                    Size = UDim2.new(1, -100, 1, 0),
                    Parent = card,
                })

                local keyBtn = create("TextButton", {
                    BackgroundColor3 = Theme.Tertiary,
                    Position = UDim2.new(1, -84, 0.5, -13),
                    Size = UDim2.new(0, 72, 0, 26),
                    Text = current.Name or "None",
                    TextColor3 = Theme.Accent,
                    Font = Enum.Font.GothamBold,
                    TextSize = 12,
                    AutoButtonColor = false,
                    Parent = card,
                })
                corner(keyBtn, 6)

                local listening = false
                keyBtn.MouseButton1Click:Connect(function()
                    listening = true
                    keyBtn.Text = "..."
                end)

                UserInputService.InputBegan:Connect(function(input, gpe)
                    if listening and input.UserInputType == Enum.UserInputType.Keyboard then
                        listening = false
                        current = input.KeyCode
                        keyBtn.Text = current.Name
                        Library.Flags[flag] = current
                        saveConfig()
                    elseif not gpe and input.KeyCode == current and opts.Callback then
                        local ok, err = pcall(opts.Callback)
                        if not ok then warn("[PremiumUI] Keybind error: " .. tostring(err)) end
                    end
                end)

                return { Set = function(_, k) current = k; keyBtn.Text = k.Name; Library.Flags[flag] = k end }
            end

            function Section:CreateParagraph(opts)
                opts = opts or {}
                local card = newCard(0)
                padding(card, 12, 12, 10, 10)
                create("TextLabel", {
                    BackgroundTransparency = 1,
                    Font = Enum.Font.GothamBold,
                    Text = opts.Title or "Paragraph",
                    TextColor3 = Theme.Text,
                    TextSize = 13,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Size = UDim2.new(1, 0, 0, 18),
                    Parent = card,
                })
                create("TextLabel", {
                    BackgroundTransparency = 1,
                    Font = Enum.Font.Gotham,
                    Text = opts.Content or "",
                    TextColor3 = Theme.SubText,
                    TextSize = 12,
                    TextWrapped = true,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    AutomaticSize = Enum.AutomaticSize.Y,
                    Position = UDim2.new(0, 0, 0, 20),
                    Size = UDim2.new(1, 0, 0, 0),
                    Parent = card,
                })
                return card
            end

            return Section
        end

        Window.Tabs[tabName] = Tab
        table.insert(tabButtons, TabButton)

        if not currentTab then
            selectTab()
        end

        return Tab
    end

    -- Search filtering across all tab pages
    SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
        local query = SearchBox.Text:lower()
        for _, tab in pairs(Window.Tabs) do
            for _, child in ipairs(tab.Page:GetChildren()) do
                if child:IsA("Frame") or child:IsA("TextLabel") then
                    if query == "" then
                        child.Visible = true
                    else
                        local nameLbl = child:FindFirstChildWhichIsA("TextLabel", true)
                        local text = nameLbl and nameLbl.Text:lower() or child.Name:lower()
                        child.Visible = text:find(query, 1, true) ~= nil
                    end
                end
            end
        end
    end)

    Window.Notify = function(_, opts) Library:Notify(opts) end

    return Window
end

----------------------------------------------------------------
-- KEYBIND TO TOGGLE UI VISIBILITY (optional helper)
----------------------------------------------------------------
function Library:SetToggleKey(keyCode, screenGuiRef)
    UserInputService.InputBegan:Connect(function(input, gpe)
        if not gpe and input.KeyCode == keyCode then
            local gui = CoreGui:FindFirstChild("PremiumUI_ScreenGui")
            if gui then
                local main = gui:FindFirstChild("Main")
                if main then
                    main.Visible = not main.Visible
                end
            end
        end
    end)
end

return Library
