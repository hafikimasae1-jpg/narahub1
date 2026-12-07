--[[
  NARA HUB | MURDER MYSTERY 2
  Theme: Green / Black   |   UI: drag the bottom-right corner grip to resize
]]
-- Services
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

-- Global Fling Variables
getgenv().OldPos = nil
getgenv().FPDH = workspace.FallenPartsDestroyHeight

-- Global Variables & Toggles
local esp3DEnabled = false
local boxESPEnabled = false
local tracersESPEnabled = false
local nameEspEnabled = false
local autoGunEnabled = false
local antiFlingEnabled = false
local isFlinging = false

-- Player Variables
local noclipEnabled = false
local speedEnabled = false
local infJumpEnabled = false

-- TP & Fling Variables
local selectedTargetPlayer = nil
local selectedFlingTargetPlayer = nil
local autoTpEnabled = false

local floatGunBtnEnabled = false
local floatTpGunBtnEnabled = false
local floatBringKillBtnEnabled = false
local floatTpKillerBtnEnabled = false
local floatTpSheriffBtnEnabled = false
local floatLocked = false
local isBringKilling = false

local highlights = {}
local boxFrames = {}
local lineFrames = {}
local nameTags = {}
local playerRoles = {}

-- 1. Color Helper
local function getRoleColors(role)
    if role == "Murderer" then
        return Color3.fromRGB(255, 30, 30), Color3.fromRGB(130, 0, 0)
    elseif role == "Sheriff" then
        return Color3.fromRGB(0, 160, 255), Color3.fromRGB(0, 50, 160)
    else
        return Color3.fromRGB(30, 255, 100), Color3.fromRGB(0, 120, 35)
    end
end

-- 2. ScreenGui Creation
for _, root in ipairs({game:GetService("CoreGui"), LocalPlayer:FindFirstChildOfClass("PlayerGui")}) do
    pcall(function()
        local old = root and root:FindFirstChild("NARA_HUB_MM2_Gui")
        if old then old:Destroy() end
    end)
end
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "NARA_HUB_MM2_Gui"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true

local success, _ = pcall(function()
    screenGui.Parent = game:GetService("CoreGui")
end)
if not success then
    screenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

local espContainer = Instance.new("Folder")
espContainer.Name = "ESPContainer"
espContainer.Parent = screenGui

-- 3. Cleanup System
local function cleanupPlayerESP(player)
    if highlights[player] then
        pcall(function() highlights[player]:Destroy() end)
        highlights[player] = nil
    end
    if boxFrames[player] then
        pcall(function() boxFrames[player]:Destroy() end)
        boxFrames[player] = nil
    end
    if lineFrames[player] then
        pcall(function() lineFrames[player]:Destroy() end)
        lineFrames[player] = nil
    end
    if nameTags[player] then
        pcall(function() nameTags[player]:Destroy() end)
        nameTags[player] = nil
    end
end

-- Draggable Function
local function makeDraggable(frame, handle, checkLock)
    handle = handle or frame
    local dragging, dragInput, dragStart, startPos

    local function update(input)
        if checkLock and floatLocked then return end
        local delta = input.Position - dragStart
        frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end

    handle.InputBegan:Connect(function(input)
        if checkLock and floatLocked then return end
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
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
        if checkLock and floatLocked then return end
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if checkLock and floatLocked then return end
        if input == dragInput and dragging then
            update(input)
        end
    end)
end

-- 4. Main Frame Design
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 360, 0, 260)
mainFrame.Position = UDim2.new(0.5, -180, 0.5, -130)
mainFrame.BackgroundColor3 = Color3.fromRGB(7, 12, 9)
mainFrame.BorderSizePixel = 0
mainFrame.Parent = screenGui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 8)
mainCorner.Parent = mainFrame

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = Color3.fromRGB(0, 230, 118)
mainStroke.Thickness = 1.5
mainStroke.Parent = mainFrame

local mainBgGradient = Instance.new("UIGradient")
mainBgGradient.Color = ColorSequence.new(Color3.fromRGB(12, 22, 16), Color3.fromRGB(5, 8, 6))
mainBgGradient.Rotation = 90
mainBgGradient.Parent = mainFrame

local strokeGradient = Instance.new("UIGradient")
strokeGradient.Color = ColorSequence.new(Color3.fromRGB(0, 255, 135), Color3.fromRGB(0, 70, 40))
strokeGradient.Rotation = 45
strokeGradient.Parent = mainStroke

-- Title Bar
local titleBar = Instance.new("Frame")
titleBar.Name = "TitleBar"
titleBar.Size = UDim2.new(1, 0, 0, 32)
titleBar.BackgroundTransparency = 1
titleBar.Parent = mainFrame

local titleLabel = Instance.new("TextLabel")
titleLabel.Name = "Title"
titleLabel.Size = UDim2.new(1, -60, 1, 0)
titleLabel.Position = UDim2.new(0, 24, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "NARA HUB | MURDER MYSTERY 2"
titleLabel.TextColor3 = Color3.fromRGB(0, 230, 118)
titleLabel.TextSize = 12
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = titleBar

local statusDot = Instance.new("Frame")
statusDot.Name = "StatusDot"
statusDot.Size = UDim2.new(0, 7, 0, 7)
statusDot.Position = UDim2.new(0, 10, 0.5, -3)
statusDot.BackgroundColor3 = Color3.fromRGB(0, 255, 135)
statusDot.BorderSizePixel = 0
statusDot.Parent = titleBar
local dotCorner = Instance.new("UICorner")
dotCorner.CornerRadius = UDim.new(1, 0)
dotCorner.Parent = statusDot

local closeBtn = Instance.new("TextButton")
closeBtn.Name = "CloseBtn"
closeBtn.Size = UDim2.new(0, 20, 0, 20)
closeBtn.Position = UDim2.new(1, -25, 0.5, -10)
closeBtn.BackgroundColor3 = Color3.fromRGB(200, 40, 40)
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.TextSize = 12
closeBtn.Font = Enum.Font.SourceSansBold
closeBtn.Parent = titleBar

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 4)
closeCorner.Parent = closeBtn

makeDraggable(mainFrame, titleBar, false)

-- Resize system: drag the bottom-right corner grip
local BASE_W, BASE_H = 360, 260
local MIN_SCALE, MAX_SCALE = 0.7, 2.6

local mainScale = Instance.new("UIScale")
mainScale.Name = "MainScale"
mainScale.Scale = 1
mainScale.Parent = mainFrame

local resizeGrip = Instance.new("TextButton")
resizeGrip.Name = "ResizeGrip"
resizeGrip.AnchorPoint = Vector2.new(1, 1)
resizeGrip.Size = UDim2.new(0, 24, 0, 24)
resizeGrip.Position = UDim2.new(1, -2, 1, -2)
resizeGrip.BackgroundTransparency = 1
resizeGrip.Text = ""
resizeGrip.AutoButtonColor = false
resizeGrip.ZIndex = 50
resizeGrip.Parent = mainFrame

local gripDots = {}
for _, p in ipairs({{0, 0}, {6, 0}, {12, 0}, {0, 6}, {6, 6}, {0, 12}}) do
    local dot = Instance.new("Frame")
    dot.Size = UDim2.new(0, 3, 0, 3)
    dot.AnchorPoint = Vector2.new(1, 1)
    dot.Position = UDim2.new(1, -4 - p[1], 1, -4 - p[2])
    dot.BackgroundColor3 = Color3.fromRGB(0, 170, 85)
    dot.BorderSizePixel = 0
    dot.ZIndex = 51
    dot.Parent = resizeGrip
    local dc = Instance.new("UICorner")
    dc.CornerRadius = UDim.new(1, 0)
    dc.Parent = dot
    table.insert(gripDots, dot)
end

local function setGripColor(c)
    for _, d in ipairs(gripDots) do d.BackgroundColor3 = c end
end

local function getMaxScale()
    local vp = Camera.ViewportSize
    return math.max(MIN_SCALE, math.min(MAX_SCALE, vp.X * 0.98 / BASE_W, vp.Y * 0.98 / BASE_H))
end

local resizing = false
local resizeStart, startScale

resizeGrip.MouseEnter:Connect(function() setGripColor(Color3.fromRGB(0, 255, 135)) end)
resizeGrip.MouseLeave:Connect(function()
    if not resizing then setGripColor(Color3.fromRGB(0, 170, 85)) end
end)

resizeGrip.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        resizing = true
        resizeStart = input.Position
        startScale = mainScale.Scale
        setGripColor(Color3.fromRGB(0, 255, 135))
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                resizing = false
                setGripColor(Color3.fromRGB(0, 170, 85))
            end
        end)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if not resizing then return end
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        local d = input.Position - resizeStart
        local sx = (BASE_W * startScale + d.X) / BASE_W
        local sy = (BASE_H * startScale + d.Y) / BASE_H
        mainScale.Scale = math.clamp((sx + sy) / 2, MIN_SCALE, getMaxScale())
    end
end)

local topDivider = Instance.new("Frame")
topDivider.Name = "TopDivider"
topDivider.Size = UDim2.new(1, 0, 0, 1)
topDivider.Position = UDim2.new(0, 0, 0, 32)
topDivider.BackgroundColor3 = Color3.fromRGB(0, 230, 118)
topDivider.BorderSizePixel = 0
topDivider.Parent = mainFrame

local sidebar = Instance.new("Frame")
sidebar.Name = "Sidebar"
sidebar.Size = UDim2.new(0, 95, 1, -33)
sidebar.Position = UDim2.new(0, 0, 0, 33)
sidebar.BackgroundTransparency = 1
sidebar.Parent = mainFrame

local sideDivider = Instance.new("Frame")
sideDivider.Name = "SideDivider"
sideDivider.Size = UDim2.new(0, 1, 1, -33)
sideDivider.Position = UDim2.new(0, 95, 0, 33)
sideDivider.BackgroundColor3 = Color3.fromRGB(0, 230, 118)
sideDivider.BorderSizePixel = 0
sideDivider.Parent = mainFrame

local contentContainer = Instance.new("Frame")
contentContainer.Name = "ContentContainer"
contentContainer.Size = UDim2.new(1, -96, 1, -33)
contentContainer.Position = UDim2.new(0, 96, 0, 33)
contentContainer.BackgroundTransparency = 1
contentContainer.Parent = mainFrame

-- Open Button
local openBtn = Instance.new("TextButton")
openBtn.Name = "OpenBtn"
openBtn.Size = UDim2.new(0, 96, 0, 30)
openBtn.Position = UDim2.new(0.02, 0, 0.4, 0)
openBtn.BackgroundColor3 = Color3.fromRGB(7, 12, 9)
openBtn.Text = "NARA HUB"
openBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
openBtn.TextSize = 11
openBtn.Font = Enum.Font.GothamBold
openBtn.Visible = false
openBtn.Parent = screenGui

local openCorner = Instance.new("UICorner")
openCorner.CornerRadius = UDim.new(0, 6)
openCorner.Parent = openBtn

local openStroke = Instance.new("UIStroke")
openStroke.Color = Color3.fromRGB(0, 230, 118)
openStroke.Thickness = 1.2
openStroke.Parent = openBtn

makeDraggable(openBtn, nil, false)

closeBtn.MouseButton1Click:Connect(function()
    mainFrame.Visible = false
    openBtn.Visible = true
end)

openBtn.MouseButton1Click:Connect(function()
    mainFrame.Visible = true
    openBtn.Visible = false
end)

-- UI Element Helpers
local function createToggle(parent, titleText, yPos, callback)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, -20, 0, 32)
    frame.Position = UDim2.new(0, 10, 0, yPos)
    frame.BackgroundColor3 = Color3.fromRGB(13, 22, 17)
    frame.Parent = parent

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = frame

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(18, 90, 56)
    stroke.Thickness = 1
    stroke.Parent = frame

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -50, 1, 0)
    label.Position = UDim2.new(0, 8, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = titleText
    label.TextColor3 = Color3.fromRGB(225, 255, 236)
    label.TextSize = 12
    label.Font = Enum.Font.SourceSansBold
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = frame

    local switchBG = Instance.new("Frame")
    switchBG.Name = "SwitchBG"
    switchBG.Size = UDim2.new(0, 36, 0, 18)
    switchBG.Position = UDim2.new(1, -42, 0.5, -9)
    switchBG.BackgroundColor3 = Color3.fromRGB(20, 34, 26)
    switchBG.Parent = frame

    local switchCorner = Instance.new("UICorner")
    switchCorner.CornerRadius = UDim.new(0, 9)
    switchCorner.Parent = switchBG

    local switchKnob = Instance.new("Frame")
    switchKnob.Name = "Knob"
    switchKnob.Size = UDim2.new(0, 12, 0, 12)
    switchKnob.Position = UDim2.new(0, 3, 0.5, -6)
    switchKnob.BackgroundColor3 = Color3.fromRGB(140, 190, 160)
    switchKnob.Parent = switchBG

    local knobCorner = Instance.new("UICorner")
    knobCorner.CornerRadius = UDim.new(0, 6)
    knobCorner.Parent = switchKnob

    local state = false

    local clickBtn = Instance.new("TextButton")
    clickBtn.Size = UDim2.new(1, 0, 1, 0)
    clickBtn.BackgroundTransparency = 1
    clickBtn.Text = ""
    clickBtn.Parent = frame

    clickBtn.MouseButton1Click:Connect(function()
        state = not state
        
        local targetPos = state and UDim2.new(1, -15, 0.5, -6) or UDim2.new(0, 3, 0.5, -6)
        local targetBGColor = state and Color3.fromRGB(0, 200, 100) or Color3.fromRGB(20, 34, 26)
        local targetKnobColor = state and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(140, 190, 160)

        TweenService:Create(switchKnob, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Position = targetPos,
            BackgroundColor3 = targetKnobColor
        }):Play()
        TweenService:Create(switchBG, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            BackgroundColor3 = targetBGColor
        }):Play()

        callback(state)
    end)

    return frame
end

local function createActionButton(parent, titleText, yPos, btnColor, callback)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, -20, 0, 32)
    frame.Position = UDim2.new(0, 10, 0, yPos)
    frame.BackgroundColor3 = btnColor or Color3.fromRGB(15, 27, 20)
    frame.Parent = parent

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = frame

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(18, 90, 56)
    stroke.Thickness = 1
    stroke.Parent = frame

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 1, 0)
    btn.BackgroundTransparency = 1
    btn.Text = titleText
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.TextSize = 12
    btn.Font = Enum.Font.SourceSansBold
    btn.Parent = frame

    btn.MouseButton1Click:Connect(function()
        TweenService:Create(frame, TweenInfo.new(0.1), {BackgroundTransparency = 0.4}):Play()
        task.delay(0.1, function()
            TweenService:Create(frame, TweenInfo.new(0.1), {BackgroundTransparency = 0}):Play()
        end)
        callback()
    end)

    return frame
end

-- 6. Tabs & Pages Creation
local mainPage = Instance.new("Frame")
mainPage.Name = "MainPage"
mainPage.Size = UDim2.new(1, 0, 1, 0)
mainPage.BackgroundTransparency = 1
mainPage.Visible = true
mainPage.Parent = contentContainer

local playerPage = Instance.new("Frame")
playerPage.Name = "PlayerPage"
playerPage.Size = UDim2.new(1, 0, 1, 0)
playerPage.BackgroundTransparency = 1
playerPage.Visible = false
playerPage.Parent = contentContainer

local espPage = Instance.new("Frame")
espPage.Name = "ESPPage"
espPage.Size = UDim2.new(1, 0, 1, 0)
espPage.BackgroundTransparency = 1
espPage.Visible = false
espPage.Parent = contentContainer

local floatPage = Instance.new("ScrollingFrame")
floatPage.Name = "FloatPage"
floatPage.Size = UDim2.new(1, 0, 1, 0)
floatPage.BackgroundTransparency = 1
floatPage.BorderSizePixel = 0
floatPage.ScrollBarThickness = 3
floatPage.CanvasSize = UDim2.new(0, 0, 0, 235)
floatPage.Visible = false
floatPage.Parent = contentContainer

local tpPage = Instance.new("ScrollingFrame")
tpPage.Name = "TPPage"
tpPage.Size = UDim2.new(1, 0, 1, 0)
tpPage.BackgroundTransparency = 1
tpPage.Visible = false
tpPage.BorderSizePixel = 0
tpPage.ScrollBarThickness = 3
tpPage.CanvasSize = UDim2.new(0, 0, 0, 320)
tpPage.Parent = contentContainer

local flingPage = Instance.new("ScrollingFrame")
flingPage.Name = "FlingPage"
flingPage.Size = UDim2.new(1, 0, 1, 0)
flingPage.BackgroundTransparency = 1
flingPage.Visible = false
flingPage.BorderSizePixel = 0
flingPage.ScrollBarThickness = 3
flingPage.CanvasSize = UDim2.new(0, 0, 0, 320)
flingPage.Parent = contentContainer

-- Sidebar Buttons
local function createTabBtn(name, text, yPos)
    local btn = Instance.new("TextButton")
    btn.Name = name
    btn.Size = UDim2.new(1, -12, 0, 24)
    btn.Position = UDim2.new(0, 6, 0, yPos)
    btn.BackgroundColor3 = Color3.fromRGB(13, 22, 17)
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(140, 190, 160)
    btn.TextSize = 11
    btn.Font = Enum.Font.SourceSansBold
    btn.Parent = sidebar

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 5)
    corner.Parent = btn

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(18, 90, 56)
    stroke.Thickness = 1
    stroke.Parent = btn

    return btn, stroke
end

local tabMainBtn, tabMainStroke = createTabBtn("TabMain", "ฟังก์ชันหลัก", 4)
local tabPlayerBtn, tabPlayerStroke = createTabBtn("TabPlayer", "ผู้เล่น", 32)
local tabESPBtn, tabESPStroke = createTabBtn("TabESP", "ESP", 60)
local tabFloatBtn, tabFloatStroke = createTabBtn("TabFloat", "ปุ่มลอย", 88)
local tabTPBtn, tabTPStroke = createTabBtn("TabTP", "TP", 116)
local tabFlingBtn, tabFlingStroke = createTabBtn("TabFling", "Fling", 144)

-- Set Active Tab
tabMainBtn.BackgroundColor3 = Color3.fromRGB(8, 62, 36)
tabMainBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
tabMainStroke.Color = Color3.fromRGB(0, 230, 118)

local function resetTabStyles()
    local btns = {tabMainBtn, tabPlayerBtn, tabESPBtn, tabFloatBtn, tabTPBtn, tabFlingBtn}
    local strokes = {tabMainStroke, tabPlayerStroke, tabESPStroke, tabFloatStroke, tabTPStroke, tabFlingStroke}
    local pages = {mainPage, playerPage, espPage, floatPage, tpPage, flingPage}

    for i, b in ipairs(btns) do
        b.BackgroundColor3 = Color3.fromRGB(13, 22, 17)
        b.TextColor3 = Color3.fromRGB(140, 190, 160)
        strokes[i].Color = Color3.fromRGB(18, 90, 56)
        pages[i].Visible = false
    end
end

local function selectTab(btn, stroke, page)
    resetTabStyles()
    page.Visible = true
    btn.BackgroundColor3 = Color3.fromRGB(8, 62, 36)
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    stroke.Color = Color3.fromRGB(0, 230, 118)
end

tabMainBtn.MouseButton1Click:Connect(function() selectTab(tabMainBtn, tabMainStroke, mainPage) end)
tabPlayerBtn.MouseButton1Click:Connect(function() selectTab(tabPlayerBtn, tabPlayerStroke, playerPage) end)
tabESPBtn.MouseButton1Click:Connect(function() selectTab(tabESPBtn, tabESPStroke, espPage) end)
tabFloatBtn.MouseButton1Click:Connect(function() selectTab(tabFloatBtn, tabFloatStroke, floatPage) end)
tabTPBtn.MouseButton1Click:Connect(function() selectTab(tabTPBtn, tabTPStroke, tpPage) end)
tabFlingBtn.MouseButton1Click:Connect(function() selectTab(tabFlingBtn, tabFlingStroke, flingPage) end)

-- 7. Floating Buttons
local floatGunBtnFrame = Instance.new("Frame")
floatGunBtnFrame.Name = "FloatGunBtnFrame"
floatGunBtnFrame.Size = UDim2.new(0, 45, 0, 45)
floatGunBtnFrame.Position = UDim2.new(0.85, 0, 0.22, 0)
floatGunBtnFrame.BackgroundColor3 = Color3.fromRGB(0, 170, 85)
floatGunBtnFrame.Visible = false
floatGunBtnFrame.ZIndex = 100
floatGunBtnFrame.Parent = screenGui

local floatGunCorner = Instance.new("UICorner")
floatGunCorner.CornerRadius = UDim.new(1, 0)
floatGunCorner.Parent = floatGunBtnFrame

local floatGunStroke = Instance.new("UIStroke")
floatGunStroke.Color = Color3.fromRGB(0, 230, 118)
floatGunStroke.Thickness = 1.5
floatGunStroke.Parent = floatGunBtnFrame

local floatGunActionBtn = Instance.new("TextButton")
floatGunActionBtn.Name = "ActionBtn"
floatGunActionBtn.Size = UDim2.new(1, 0, 1, 0)
floatGunActionBtn.BackgroundTransparency = 1
floatGunActionBtn.Text = "🔫"
floatGunActionBtn.TextSize = 22
floatGunActionBtn.ZIndex = 101
floatGunActionBtn.Parent = floatGunBtnFrame

makeDraggable(floatGunBtnFrame, floatGunActionBtn, true)

local floatTpGunFrame = Instance.new("Frame")
floatTpGunFrame.Name = "FloatTpGunFrame"
floatTpGunFrame.Size = UDim2.new(0, 45, 0, 45)
floatTpGunFrame.Position = UDim2.new(0.85, 0, 0.35, 0)
floatTpGunFrame.BackgroundColor3 = Color3.fromRGB(240, 130, 20)
floatTpGunFrame.Visible = false
floatTpGunFrame.ZIndex = 100
floatTpGunFrame.Parent = screenGui

local floatTpCorner = Instance.new("UICorner")
floatTpCorner.CornerRadius = UDim.new(1, 0)
floatTpCorner.Parent = floatTpGunFrame

local floatTpStroke = Instance.new("UIStroke")
floatTpStroke.Color = Color3.fromRGB(0, 230, 118)
floatTpStroke.Thickness = 1.5
floatTpStroke.Parent = floatTpGunFrame

local floatTpActionBtn = Instance.new("TextButton")
floatTpActionBtn.Name = "ActionBtn"
floatTpActionBtn.Size = UDim2.new(1, 0, 1, 0)
floatTpActionBtn.BackgroundTransparency = 1
floatTpActionBtn.Text = "⏳"
floatTpActionBtn.TextSize = 22
floatTpActionBtn.ZIndex = 101
floatTpActionBtn.Parent = floatTpGunFrame

makeDraggable(floatTpGunFrame, floatTpActionBtn, true)

local floatBringKillFrame = Instance.new("Frame")
floatBringKillFrame.Name = "FloatBringKillFrame"
floatBringKillFrame.Size = UDim2.new(0, 45, 0, 45)
floatBringKillFrame.Position = UDim2.new(0.85, 0, 0.48, 0)
floatBringKillFrame.BackgroundColor3 = Color3.fromRGB(220, 30, 30)
floatBringKillFrame.Visible = false
floatBringKillFrame.ZIndex = 100
floatBringKillFrame.Parent = screenGui

local floatBringCorner = Instance.new("UICorner")
floatBringCorner.CornerRadius = UDim.new(1, 0)
floatBringCorner.Parent = floatBringKillFrame

local floatBringStroke = Instance.new("UIStroke")
floatBringStroke.Color = Color3.fromRGB(0, 230, 118)
floatBringStroke.Thickness = 1.5
floatBringStroke.Parent = floatBringKillFrame

local floatBringActionBtn = Instance.new("TextButton")
floatBringActionBtn.Name = "ActionBtn"
floatBringActionBtn.Size = UDim2.new(1, 0, 1, 0)
floatBringActionBtn.BackgroundTransparency = 1
floatBringActionBtn.Text = "🔪"
floatBringActionBtn.TextSize = 22
floatBringActionBtn.ZIndex = 101
floatBringActionBtn.Parent = floatBringKillFrame

makeDraggable(floatBringKillFrame, floatBringActionBtn, true)

-- Floating Button: TP Murderer (สีแดง)
local floatTpKillerFrame = Instance.new("Frame")
floatTpKillerFrame.Name = "FloatTpKillerFrame"
floatTpKillerFrame.Size = UDim2.new(0, 45, 0, 45)
floatTpKillerFrame.Position = UDim2.new(0.85, 0, 0.61, 0)
floatTpKillerFrame.BackgroundColor3 = Color3.fromRGB(220, 30, 30)
floatTpKillerFrame.Visible = false
floatTpKillerFrame.ZIndex = 100
floatTpKillerFrame.Parent = screenGui

local floatTpKillerCorner = Instance.new("UICorner")
floatTpKillerCorner.CornerRadius = UDim.new(1, 0)
floatTpKillerCorner.Parent = floatTpKillerFrame

local floatTpKillerStroke = Instance.new("UIStroke")
floatTpKillerStroke.Color = Color3.fromRGB(0, 230, 118)
floatTpKillerStroke.Thickness = 1.5
floatTpKillerStroke.Parent = floatTpKillerFrame

local floatTpKillerActionBtn = Instance.new("TextButton")
floatTpKillerActionBtn.Name = "ActionBtn"
floatTpKillerActionBtn.Size = UDim2.new(1, 0, 1, 0)
floatTpKillerActionBtn.BackgroundTransparency = 1
floatTpKillerActionBtn.Text = "💀"
floatTpKillerActionBtn.TextSize = 22
floatTpKillerActionBtn.ZIndex = 101
floatTpKillerActionBtn.Parent = floatTpKillerFrame

makeDraggable(floatTpKillerFrame, floatTpKillerActionBtn, true)

-- Floating Button: TP Sheriff (สีฟ้า)
local floatTpSheriffFrame = Instance.new("Frame")
floatTpSheriffFrame.Name = "FloatTpSheriffFrame"
floatTpSheriffFrame.Size = UDim2.new(0, 45, 0, 45)
floatTpSheriffFrame.Position = UDim2.new(0.85, 0, 0.74, 0)
floatTpSheriffFrame.BackgroundColor3 = Color3.fromRGB(0, 170, 85)
floatTpSheriffFrame.Visible = false
floatTpSheriffFrame.ZIndex = 100
floatTpSheriffFrame.Parent = screenGui

local floatTpSheriffCorner = Instance.new("UICorner")
floatTpSheriffCorner.CornerRadius = UDim.new(1, 0)
floatTpSheriffCorner.Parent = floatTpSheriffFrame

local floatTpSheriffStroke = Instance.new("UIStroke")
floatTpSheriffStroke.Color = Color3.fromRGB(0, 230, 118)
floatTpSheriffStroke.Thickness = 1.5
floatTpSheriffStroke.Parent = floatTpSheriffFrame

local floatTpSheriffActionBtn = Instance.new("TextButton")
floatTpSheriffActionBtn.Name = "ActionBtn"
floatTpSheriffActionBtn.Size = UDim2.new(1, 0, 1, 0)
floatTpSheriffActionBtn.BackgroundTransparency = 1
floatTpSheriffActionBtn.Text = "👮"
floatTpSheriffActionBtn.TextSize = 22
floatTpSheriffActionBtn.ZIndex = 101
floatTpSheriffActionBtn.Parent = floatTpSheriffFrame

makeDraggable(floatTpSheriffFrame, floatTpSheriffActionBtn, true)

-- 8. Helper Functions
local function getDroppedGunPart()
    local gunDrop = workspace:FindFirstChild("GunDrop", true)
    if not gunDrop then
        for _, desc in pairs(workspace:GetDescendants()) do
            if desc.Name == "GunDrop" then
                gunDrop = desc
                break
            end
        end
    end

    if gunDrop then
        if gunDrop:IsA("BasePart") then
            return gunDrop
        elseif gunDrop:IsA("Model") or gunDrop:IsA("Tool") or gunDrop:IsA("Folder") then
            return gunDrop.PrimaryPart 
                or gunDrop:FindFirstChild("Handle") 
                or gunDrop:FindFirstChildWhichIsA("BasePart", true)
        end
    end
    return nil
end

local function playerHasGun()
    local char = LocalPlayer.Character
    local backpack = LocalPlayer:FindFirstChild("Backpack")
    
    if char then
        for _, item in pairs(char:GetChildren()) do
            if item:IsA("Tool") and (item.Name == "Gun" or item.Name:lower():find("gun") or item.Name:lower():find("revolver")) then
                return true
            end
        end
    end
    if backpack then
        for _, item in pairs(backpack:GetChildren()) do
            if item:IsA("Tool") and (item.Name == "Gun" or item.Name:lower():find("gun") or item.Name:lower():find("revolver")) then
                return true
            end
        end
    end
    return false
end

local function isLocalPlayerMurderer()
    if playerRoles[LocalPlayer] == "Murderer" then
        return true
    end
    local char = LocalPlayer.Character
    local backpack = LocalPlayer:FindFirstChild("Backpack")
    if char then
        for _, item in pairs(char:GetChildren()) do
            if item:IsA("Tool") and (item.Name == "Knife" or item.Name:lower():find("knife") or item.Name:lower():find("มีด")) then
                return true
            end
        end
    end
    if backpack then
        for _, item in pairs(backpack:GetChildren()) do
            if item:IsA("Tool") and (item.Name == "Knife" or item.Name:lower():find("knife") or item.Name:lower():find("มีด")) then
                return true
            end
        end
    end
    return false
end

local function getPlayerByRole(targetRole)
    for player, role in pairs(playerRoles) do
        if role == targetRole and player ~= LocalPlayer then
            if player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
                return player
            end
        end
    end
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local backpack = player:FindFirstChild("Backpack")
            local char = player.Character
            if targetRole == "Murderer" then
                if char:FindFirstChild("Knife") or (backpack and backpack:FindFirstChild("Knife")) then
                    return player
                end
                for _, item in pairs(char:GetChildren()) do
                    if item:IsA("Tool") and (item.Name:lower():find("knife") or item.Name:lower():find("มีด")) then
                        return player
                    end
                end
                if backpack then
                    for _, item in pairs(backpack:GetChildren()) do
                        if item:IsA("Tool") and (item.Name:lower():find("knife") or item.Name:lower():find("มีด")) then
                            return player
                        end
                    end
                end
            elseif targetRole == "Sheriff" then
                if char:FindFirstChild("Gun") or (backpack and backpack:FindFirstChild("Gun")) then
                    return player
                end
                for _, item in pairs(char:GetChildren()) do
                    if item:IsA("Tool") and (item.Name:lower():find("gun") or item.Name:lower():find("revolver") or item.Name:lower():find("ปืน")) then
                        return player
                    end
                end
                if backpack then
                    for _, item in pairs(backpack:GetChildren()) do
                        if item:IsA("Tool") and (item.Name:lower():find("gun") or item.Name:lower():find("revolver") or item.Name:lower():find("ปืน")) then
                            return player
                        end
                    end
                end
            end
        end
    end
    return nil
end

local function shootMurdererTarget()
    local char = LocalPlayer.Character
    if not char then return end
    
    local gun = char:FindFirstChild("Gun") or char:FindFirstChildWhichIsA("Tool")
    if not gun or not gun:FindFirstChild("Shoot") then
        local backpack = LocalPlayer:FindFirstChild("Backpack")
        if backpack then
            local backpackGun = backpack:FindFirstChild("Gun") or backpack:FindFirstChildWhichIsA("Tool")
            if backpackGun and backpackGun:FindFirstChild("Shoot") then
                backpackGun.Parent = char
                gun = backpackGun
            end
        end
    end

    local murderer = getPlayerByRole("Murderer")
    if murderer and murderer.Character and murderer.Character:FindFirstChild("HumanoidRootPart") then
        local murdererHRP = murderer.Character.HumanoidRootPart
        local myHRP = char:FindFirstChild("HumanoidRootPart")
        
        if gun and gun:FindFirstChild("Shoot") and myHRP then
            local originCFrame = myHRP.CFrame
            local targetCFrame = murdererHRP.CFrame

            local args = {
                originCFrame,
                targetCFrame
            }
            gun.Shoot:FireServer(unpack(args))
        end
    end
end

-- ระบบวาร์ปไปเก็บปืนความเร็วสูง 0.01 วินาที
local isTpPicking = false
local function teleportToPickGun()
    if isTpPicking then return end
    local char = LocalPlayer.Character
    if not char then return end

    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")

    if hrp and hum and hum.Health > 0 and not playerHasGun() then
        local gunPart = getDroppedGunPart()
        if gunPart and gunPart:IsA("BasePart") then
            isTpPicking = true
            local savedCFrame = hrp.CFrame

            -- 1. วาร์ปไปหาตำแหน่งปืนทันที
            hrp.CFrame = gunPart.CFrame

            -- 2. ยิง Event แตะปืนในเสี้ยววินาที
            pcall(function()
                if firetouchinterest then
                    firetouchinterest(hrp, gunPart, 0)
                    firetouchinterest(hrp, gunPart, 1)
                end
            end)

            -- 3. หน่วงเวลาเพียง 0.01 วินาทีแล้ววาร์ปกลับจุดเดิมทันที
            task.wait(0.01)

            if hrp and hum and hum.Health > 0 then
                hrp.CFrame = savedCFrame
            end

            isTpPicking = false
        end
    end
end

local function bringAllToKill()
    if isBringKilling then return end
    if not isLocalPlayerMurderer() then return end

    local char = LocalPlayer.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return end

    isBringKilling = true
    local myHRP = char.HumanoidRootPart
    local savedPositions = {}

    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local hrp = player.Character:FindFirstChild("HumanoidRootPart")
            local hum = player.Character:FindFirstChildOfClass("Humanoid")
            if hrp and hum and hum.Health > 0 then
                savedPositions[player] = hrp.CFrame
            end
        end
    end

    local startTime = tick()
    while tick() - startTime < 5 do
        if char and char:FindFirstChild("HumanoidRootPart") then
            myHRP = char.HumanoidRootPart
            for player, _ in pairs(savedPositions) do
                if player and player.Character then
                    local hrp = player.Character:FindFirstChild("HumanoidRootPart")
                    local hum = player.Character:FindFirstChildOfClass("Humanoid")
                    if hrp and hum and hum.Health > 0 then
                        hrp.CFrame = myHRP.CFrame * CFrame.new(0, 0, -2.5)
                    end
                end
            end
        end
        task.wait(0.03)
    end

    for player, oldCFrame in pairs(savedPositions) do
        if player and player.Character then
            local hrp = player.Character:FindFirstChild("HumanoidRootPart")
            local hum = player.Character:FindFirstChildOfClass("Humanoid")
            if hrp and hum and hum.Health > 0 then
                hrp.CFrame = oldCFrame
            end
        end
    end

    isBringKilling = false
end

-- Teleport Helper Function
local function teleportBehind(targetPlayer)
    if not targetPlayer or not targetPlayer.Character then return end
    local myChar = LocalPlayer.Character
    local targetHRP = targetPlayer.Character:FindFirstChild("HumanoidRootPart")
    if myChar and myChar:FindFirstChild("HumanoidRootPart") and targetHRP then
        myChar.HumanoidRootPart.CFrame = targetHRP.CFrame * CFrame.new(0, 0, 3)
    end
end

floatGunActionBtn.MouseButton1Click:Connect(function()
    shootMurdererTarget()
end)

floatTpActionBtn.MouseButton1Click:Connect(function()
    teleportToPickGun()
end)

floatBringActionBtn.MouseButton1Click:Connect(function()
    task.spawn(bringAllToKill)
end)

floatTpKillerActionBtn.MouseButton1Click:Connect(function()
    local murderer = getPlayerByRole("Murderer")
    if murderer then
        teleportBehind(murderer)
    end
end)

floatTpSheriffActionBtn.MouseButton1Click:Connect(function()
    local sheriff = getPlayerByRole("Sheriff")
    if sheriff then
        teleportBehind(sheriff)
    end
end)

-- 9. Fling Physics Function
local function SkidFling(TargetPlayer)
    if not TargetPlayer then return end
    local Character = LocalPlayer.Character
    local Humanoid = Character and Character:FindFirstChildOfClass("Humanoid")
    local RootPart = Humanoid and Humanoid.RootPart
    local TCharacter = TargetPlayer.Character
    if not TCharacter then return end
    
    local THumanoid = TCharacter:FindFirstChildOfClass("Humanoid")
    local TRootPart = THumanoid and THumanoid.RootPart
    local THead = TCharacter:FindFirstChild("Head")
    local Accessory = TCharacter:FindFirstChildOfClass("Accessory")
    local Handle = Accessory and Accessory:FindFirstChild("Handle")
    
    if Character and Humanoid and RootPart then
        isFlinging = true
        if RootPart.Velocity.Magnitude < 50 then
            getgenv().OldPos = RootPart.CFrame
        end
        
        if THumanoid and THumanoid.Sit then
            isFlinging = false
            return
        end
        
        if THead then
            workspace.CurrentCamera.CameraSubject = THead
        elseif Handle then
            workspace.CurrentCamera.CameraSubject = Handle
        elseif THumanoid and TRootPart then
            workspace.CurrentCamera.CameraSubject = THumanoid
        end
        
        if not TCharacter:FindFirstChildWhichIsA("BasePart") then
            isFlinging = false
            return
        end
        
        local FPos = function(BasePart, Pos, Ang)
            RootPart.CFrame = CFrame.new(BasePart.Position) * Pos * Ang
            Character:SetPrimaryPartCFrame(CFrame.new(BasePart.Position) * Pos * Ang)
            RootPart.Velocity = Vector3.new(9e7, 9e7 * 10, 9e7)
            RootPart.RotVelocity = Vector3.new(9e8, 9e8, 9e8)
        end
        
        local SFBasePart = function(BasePart)
            local TimeToWait = 2
            local Time = tick()
            local Angle = 0
            repeat
                if RootPart and THumanoid then
                    if BasePart.Velocity.Magnitude < 50 then
                        Angle = Angle + 100
                        FPos(BasePart, CFrame.new(0, 1.5, 0) + THumanoid.MoveDirection * BasePart.Velocity.Magnitude / 1.25, CFrame.Angles(math.rad(Angle),0 ,0))
                        task.wait()
                        FPos(BasePart, CFrame.new(0, -1.5, 0) + THumanoid.MoveDirection * BasePart.Velocity.Magnitude / 1.25, CFrame.Angles(math.rad(Angle), 0, 0))
                        task.wait()
                        FPos(BasePart, CFrame.new(0, 1.5, 0) + THumanoid.MoveDirection * BasePart.Velocity.Magnitude / 1.25, CFrame.Angles(math.rad(Angle),0 ,0))
                        task.wait()
                        FPos(BasePart, CFrame.new(0, -1.5, 0) + THumanoid.MoveDirection * BasePart.Velocity.Magnitude / 1.25, CFrame.Angles(math.rad(Angle), 0, 0))
                        task.wait()
                        FPos(BasePart, CFrame.new(0, 1.5, 0) + THumanoid.MoveDirection, CFrame.Angles(math.rad(Angle),0 ,0))
                        task.wait()
                        FPos(BasePart, CFrame.new(0, -1.5, 0) + THumanoid.MoveDirection, CFrame.Angles(math.rad(Angle), 0, 0))
                        task.wait()
                    else
                        FPos(BasePart, CFrame.new(0, 1.5, THumanoid.WalkSpeed), CFrame.Angles(math.rad(90), 0, 0))
                        task.wait()
                        FPos(BasePart, CFrame.new(0, -1.5, -THumanoid.WalkSpeed), CFrame.Angles(0, 0, 0))
                        task.wait()
                        FPos(BasePart, CFrame.new(0, 1.5, THumanoid.WalkSpeed), CFrame.Angles(math.rad(90), 0, 0))
                        task.wait()
                        
                        FPos(BasePart, CFrame.new(0, -1.5, 0), CFrame.Angles(math.rad(90), 0, 0))
                        task.wait()
                        FPos(BasePart, CFrame.new(0, -1.5, 0), CFrame.Angles(0, 0, 0))
                        task.wait()
                        FPos(BasePart, CFrame.new(0, -1.5, 0), CFrame.Angles(math.rad(90), 0, 0))
                        task.wait()
                        FPos(BasePart, CFrame.new(0, -1.5, 0), CFrame.Angles(0, 0, 0))
                        task.wait()
                    end
                end
            until Time + TimeToWait < tick()
        end
        
        pcall(function() workspace.FallenPartsDestroyHeight = 0/0 end)
        
        local BV = Instance.new("BodyVelocity")
        BV.Parent = RootPart
        BV.Velocity = Vector3.new(0, 0, 0)
        BV.MaxForce = Vector3.new(9e9, 9e9, 9e9)
        
        Humanoid:SetStateEnabled(Enum.HumanoidStateType.Seated, false)
        
        if TRootPart then
            SFBasePart(TRootPart)
        elseif THead then
            SFBasePart(THead)
        elseif Handle then
            SFBasePart(Handle)
        else
            BV:Destroy()
            Humanoid:SetStateEnabled(Enum.HumanoidStateType.Seated, true)
            isFlinging = false
            return
        end
        
        BV:Destroy()
        Humanoid:SetStateEnabled(Enum.HumanoidStateType.Seated, true)
        workspace.CurrentCamera.CameraSubject = Humanoid
        
        if getgenv().OldPos then
            repeat
                RootPart.CFrame = getgenv().OldPos * CFrame.new(0, .5, 0)
                Character:SetPrimaryPartCFrame(getgenv().OldPos * CFrame.new(0, .5, 0))
                Humanoid:ChangeState("GettingUp")
                for _, part in pairs(Character:GetChildren()) do
                    if part:IsA("BasePart") then
                        part.Velocity, part.RotVelocity = Vector3.new(), Vector3.new()
                    end
                end
                task.wait()
            until (RootPart.Position - getgenv().OldPos.p).Magnitude < 25
            pcall(function() workspace.FallenPartsDestroyHeight = getgenv().FPDH or -500 end)
        end
        isFlinging = false
    end
end

-- 10. Anti-Fling & Loops
RunService.Stepped:Connect(function()
    if antiFlingEnabled then
        for _, player in pairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character then
                for _, part in pairs(player.Character:GetChildren()) do
                    if part:IsA("BasePart") then
                        part.CanCollide = false
                    end
                end
            end
        end

        if not isFlinging then
            local char = LocalPlayer.Character
            if char then
                local hrp = char:FindFirstChild("HumanoidRootPart")
                if hrp then
                    if hrp.Velocity.Magnitude > 100 then
                        hrp.Velocity = Vector3.new(0, 0, 0)
                    end
                    if hrp.RotVelocity.Magnitude > 100 then
                        hrp.RotVelocity = Vector3.new(0, 0, 0)
                    end
                end
            end
        end
    end

    if noclipEnabled then
        local char = LocalPlayer.Character
        if char then
            for _, part in pairs(char:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.CanCollide = false
                end
            end
        end
    end

    -- Auto TP Loop
    if autoTpEnabled and selectedTargetPlayer then
        teleportBehind(selectedTargetPlayer)
    end
end)

-- Speed Loop & Infinite Jump Listener
RunService.RenderStepped:Connect(function()
    if speedEnabled then
        local char = LocalPlayer.Character
        if char then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then
                hum.WalkSpeed = 35
            end
        end
    end
end)

UserInputService.JumpRequest:Connect(function()
    if infJumpEnabled then
        local char = LocalPlayer.Character
        if char then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then
                hum:ChangeState(Enum.HumanoidStateType.Jumping)
            end
        end
    end
end)

-- Controls In "ฟังก์ชันหลัก" Page
createToggle(mainPage, "เก็บปืนอัตโนมัติ", 8, function(val)
    autoGunEnabled = val
end)

createActionButton(mainPage, "ปลิวฆาตกร", 46, Color3.fromRGB(150, 30, 30), function()
    task.spawn(function()
        local murderer = getPlayerByRole("Murderer")
        if murderer then
            SkidFling(murderer)
        end
    end)
end)

createActionButton(mainPage, "ปลิวนายอำเภอ", 84, Color3.fromRGB(20, 120, 72), function()
    task.spawn(function()
        local sheriff = getPlayerByRole("Sheriff")
        if sheriff then
            SkidFling(sheriff)
        end
    end)
end)

createToggle(mainPage, "กันปลิว", 122, function(val)
    antiFlingEnabled = val
end)

-- Controls In "ผู้เล่น" Page
createToggle(playerPage, "เดินทะลุ", 8, function(val)
    noclipEnabled = val
end)

createToggle(playerPage, "ความเร็ว 25", 46, function(val)
    speedEnabled = val
    local char = LocalPlayer.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then
            hum.WalkSpeed = val and 25 or 16
        end
    end
end)

createToggle(playerPage, "กระโดดไม่จำกัด", 84, function(val)
    infJumpEnabled = val
end)

-- Controls In "ESP" Page
createToggle(espPage, "มองทะลุบทบาท", 8, function(val)
    esp3DEnabled = val
    if not val then
        for _, h in pairs(highlights) do
            if h then h:Destroy() end
        end
        table.clear(highlights)
    end
end)

createToggle(espPage, "มองทะลุแบบ 2D", 46, function(val)
    boxESPEnabled = val
    if not val then
        for _, b in pairs(boxFrames) do
            if b then b.Visible = false end
        end
    end
end)

createToggle(espPage, "มองทะลุแบบเส้น", 84, function(val)
    tracersESPEnabled = val
    if not val then
        for _, l in pairs(lineFrames) do
            if l then l.Visible = false end
        end
    end
end)

createToggle(espPage, "มองทะลุชื่อบทบาท", 122, function(val)
    nameEspEnabled = val
    if not val then
        for _, tag in pairs(nameTags) do
            if tag then tag:Destroy() end
        end
        table.clear(nameTags)
    end
end)

-- Controls In "ปุ่มลอย" Page
createToggle(floatPage, "ยิงฆาตกร", 8, function(val)
    floatGunBtnEnabled = val
    floatGunBtnFrame.Visible = val
end)

createToggle(floatPage, "วาร์ปไปเก็บปืน", 44, function(val)
    floatTpGunBtnEnabled = val
    floatTpGunFrame.Visible = val
end)

createToggle(floatPage, "ล็อกปุ่มลอย", 80, function(val)
    floatLocked = val
end)

createToggle(floatPage, "ดึงทุกคนมาฆ่า", 116, function(val)
    floatBringKillBtnEnabled = val
    floatBringKillFrame.Visible = val
end)

createToggle(floatPage, "วาร์ปไปหาฆาตกร", 152, function(val)
    floatTpKillerBtnEnabled = val
    floatTpKillerFrame.Visible = val
end)

createToggle(floatPage, "วาร์ปไปหานายอำเภอ", 188, function(val)
    floatTpSheriffBtnEnabled = val
    floatTpSheriffFrame.Visible = val
end)

----------------------------------------------------
-- Controls In "TP" Page
----------------------------------------------------
local tpSectionFrame = Instance.new("Frame")
tpSectionFrame.Name = "TPSectionFrame"
tpSectionFrame.Size = UDim2.new(1, -20, 0, 32)
tpSectionFrame.Position = UDim2.new(0, 10, 0, 8)
tpSectionFrame.BackgroundColor3 = Color3.fromRGB(13, 22, 17)
tpSectionFrame.ClipsDescendants = true
tpSectionFrame.Parent = tpPage

local tpSectionCorner = Instance.new("UICorner")
tpSectionCorner.CornerRadius = UDim.new(0, 6)
tpSectionCorner.Parent = tpSectionFrame

local tpSectionStroke = Instance.new("UIStroke")
tpSectionStroke.Color = Color3.fromRGB(18, 90, 56)
tpSectionStroke.Thickness = 1
tpSectionStroke.Parent = tpSectionFrame

local tpHeader = Instance.new("Frame")
tpHeader.Name = "Header"
tpHeader.Size = UDim2.new(1, 0, 0, 32)
tpHeader.BackgroundTransparency = 1
tpHeader.Parent = tpSectionFrame

local tpTitleLabel = Instance.new("TextLabel")
tpTitleLabel.Size = UDim2.new(1, -85, 1, 0)
tpTitleLabel.Position = UDim2.new(0, 10, 0, 0)
tpTitleLabel.BackgroundTransparency = 1
tpTitleLabel.Text = "TP"
tpTitleLabel.TextColor3 = Color3.fromRGB(225, 255, 236)
tpTitleLabel.TextSize = 13
tpTitleLabel.Font = Enum.Font.SourceSansBold
tpTitleLabel.TextXAlignment = Enum.TextXAlignment.Left
tpTitleLabel.Parent = tpHeader

local toggleExpandBtn = Instance.new("TextButton")
toggleExpandBtn.Name = "ExpandBtn"
toggleExpandBtn.Size = UDim2.new(0, 22, 0, 22)
toggleExpandBtn.Position = UDim2.new(1, -72, 0.5, -11)
toggleExpandBtn.BackgroundColor3 = Color3.fromRGB(20, 34, 26)
toggleExpandBtn.Text = "-"
toggleExpandBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleExpandBtn.TextSize = 14
toggleExpandBtn.Font = Enum.Font.SourceSansBold
toggleExpandBtn.Parent = tpHeader

local toggleExpandCorner = Instance.new("UICorner")
toggleExpandCorner.CornerRadius = UDim.new(0, 4)
toggleExpandCorner.Parent = toggleExpandBtn

local actionTpBtn = Instance.new("TextButton")
actionTpBtn.Name = "ActionTpBtn"
actionTpBtn.Size = UDim2.new(0, 42, 0, 22)
actionTpBtn.Position = UDim2.new(1, -47, 0.5, -11)
actionTpBtn.BackgroundColor3 = Color3.fromRGB(0, 170, 85)
actionTpBtn.Text = "TP"
actionTpBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
actionTpBtn.TextSize = 11
actionTpBtn.Font = Enum.Font.SourceSansBold
actionTpBtn.Parent = tpHeader

local actionTpCorner = Instance.new("UICorner")
actionTpCorner.CornerRadius = UDim.new(0, 4)
actionTpCorner.Parent = actionTpBtn

local playerListScroll = Instance.new("ScrollingFrame")
playerListScroll.Name = "PlayerListScroll"
playerListScroll.Size = UDim2.new(1, -12, 0, 130)
playerListScroll.Position = UDim2.new(0, 6, 0, 36)
playerListScroll.BackgroundTransparency = 1
playerListScroll.BorderSizePixel = 0
playerListScroll.ScrollBarThickness = 3
playerListScroll.Parent = tpSectionFrame

local listLayout = Instance.new("UIListLayout")
listLayout.SortOrder = Enum.SortOrder.LayoutOrder
listLayout.Padding = UDim.new(0, 4)
listLayout.Parent = playerListScroll

local otherControlsGroup = Instance.new("Frame")
otherControlsGroup.Name = "OtherControlsGroup"
otherControlsGroup.Size = UDim2.new(1, 0, 0, 120)
otherControlsGroup.Position = UDim2.new(0, 0, 0, 48)
otherControlsGroup.BackgroundTransparency = 1
otherControlsGroup.Parent = tpPage

local isExpanded = false

local function updateTpLayoutPositions()
    local sectionHeight = isExpanded and 175 or 32
    tpSectionFrame.Size = UDim2.new(1, -20, 0, sectionHeight)
    otherControlsGroup.Position = UDim2.new(0, 0, 0, sectionHeight + 16)
    tpPage.CanvasSize = UDim2.new(0, 0, 0, sectionHeight + 170)
end

toggleExpandBtn.MouseButton1Click:Connect(function()
    isExpanded = not isExpanded
    toggleExpandBtn.Text = isExpanded and "+" or "-"
    updateTpLayoutPositions()
end)

local function refreshPlayerList()
    for _, child in pairs(playerListScroll:GetChildren()) do
        if child:IsA("Frame") then
            child:Destroy()
        end
    end

    local totalHeight = 0

    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            local card = Instance.new("Frame")
            card.Size = UDim2.new(1, -6, 0, 38)
            card.BackgroundColor3 = (selectedTargetPlayer == player) and Color3.fromRGB(0, 120, 60) or Color3.fromRGB(15, 27, 20)
            card.Parent = playerListScroll

            local cCorner = Instance.new("UICorner")
            cCorner.CornerRadius = UDim.new(0, 5)
            cCorner.Parent = card

            local cStroke = Instance.new("UIStroke")
            cStroke.Color = Color3.fromRGB(18, 90, 56)
            cStroke.Thickness = 1
            cStroke.Parent = card

            local avatarImage = Instance.new("ImageLabel")
            avatarImage.Size = UDim2.new(0, 30, 0, 30)
            avatarImage.Position = UDim2.new(0, 4, 0.5, -15)
            avatarImage.BackgroundColor3 = Color3.fromRGB(9, 15, 11)
            avatarImage.Image = "rbxthumb://type=AvatarHeadShot&id=" .. player.UserId .. "&w=150&h=150"
            avatarImage.Parent = card

            local aCorner = Instance.new("UICorner")
            aCorner.CornerRadius = UDim.new(1, 0)
            aCorner.Parent = avatarImage

            local nameLabel = Instance.new("TextLabel")
            nameLabel.Size = UDim2.new(1, -42, 0.5, 0)
            nameLabel.Position = UDim2.new(0, 38, 0, 3)
            nameLabel.BackgroundTransparency = 1
            nameLabel.Text = player.DisplayName
            nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
            nameLabel.TextSize = 11
            nameLabel.Font = Enum.Font.SourceSansBold
            nameLabel.TextXAlignment = Enum.TextXAlignment.Left
            nameLabel.Parent = card

            local usernameLabel = Instance.new("TextLabel")
            usernameLabel.Size = UDim2.new(1, -42, 0.5, -3)
            usernameLabel.Position = UDim2.new(0, 38, 0.5, 0)
            usernameLabel.BackgroundTransparency = 1
            usernameLabel.Text = "@" .. player.Name
            usernameLabel.TextColor3 = Color3.fromRGB(110, 170, 136)
            usernameLabel.TextSize = 10
            usernameLabel.Font = Enum.Font.SourceSans
            usernameLabel.TextXAlignment = Enum.TextXAlignment.Left
            usernameLabel.Parent = card

            local selectBtn = Instance.new("TextButton")
            selectBtn.Size = UDim2.new(1, 0, 1, 0)
            selectBtn.BackgroundTransparency = 1
            selectBtn.Text = ""
            selectBtn.Parent = card

            selectBtn.MouseButton1Click:Connect(function()
                selectedTargetPlayer = player
                tpTitleLabel.Text = "TP : " .. player.DisplayName

                for _, c in pairs(playerListScroll:GetChildren()) do
                    if c:IsA("Frame") then
                        c.BackgroundColor3 = Color3.fromRGB(15, 27, 20)
                    end
                end
                card.BackgroundColor3 = Color3.fromRGB(0, 120, 60)
            end)

            totalHeight = totalHeight + 42
        end
    end

    playerListScroll.CanvasSize = UDim2.new(0, 0, 0, totalHeight)
end

actionTpBtn.MouseButton1Click:Connect(function()
    if selectedTargetPlayer then
        teleportBehind(selectedTargetPlayer)
    end
end)

createToggle(otherControlsGroup, "TP อัตโนมัติ", 0, function(val)
    autoTpEnabled = val
end)

createActionButton(otherControlsGroup, "TP ไปหานายอำเภอ", 38, Color3.fromRGB(0, 145, 72), function()
    local sheriff = getPlayerByRole("Sheriff")
    if sheriff then
        teleportBehind(sheriff)
    end
end)

createActionButton(otherControlsGroup, "TP ไปหาฆาตกร", 76, Color3.fromRGB(180, 30, 30), function()
    local murderer = getPlayerByRole("Murderer")
    if murderer then
        teleportBehind(murderer)
    end
end)

----------------------------------------------------
-- Controls In "Fling" Page
----------------------------------------------------
local flingSectionFrame = Instance.new("Frame")
flingSectionFrame.Name = "FlingSectionFrame"
flingSectionFrame.Size = UDim2.new(1, -20, 0, 32)
flingSectionFrame.Position = UDim2.new(0, 10, 0, 8)
flingSectionFrame.BackgroundColor3 = Color3.fromRGB(13, 22, 17)
flingSectionFrame.ClipsDescendants = true
flingSectionFrame.Parent = flingPage

local flingSectionCorner = Instance.new("UICorner")
flingSectionCorner.CornerRadius = UDim.new(0, 6)
flingSectionCorner.Parent = flingSectionFrame

local flingSectionStroke = Instance.new("UIStroke")
flingSectionStroke.Color = Color3.fromRGB(18, 90, 56)
flingSectionStroke.Thickness = 1
flingSectionStroke.Parent = flingSectionFrame

local flingHeader = Instance.new("Frame")
flingHeader.Name = "Header"
flingHeader.Size = UDim2.new(1, 0, 0, 32)
flingHeader.BackgroundTransparency = 1
flingHeader.Parent = flingSectionFrame

local flingTitleLabel = Instance.new("TextLabel")
flingTitleLabel.Size = UDim2.new(1, -95, 1, 0)
flingTitleLabel.Position = UDim2.new(0, 10, 0, 0)
flingTitleLabel.BackgroundTransparency = 1
flingTitleLabel.Text = "Fling"
flingTitleLabel.TextColor3 = Color3.fromRGB(225, 255, 236)
flingTitleLabel.TextSize = 13
flingTitleLabel.Font = Enum.Font.SourceSansBold
flingTitleLabel.TextXAlignment = Enum.TextXAlignment.Left
flingTitleLabel.Parent = flingHeader

local toggleFlingExpandBtn = Instance.new("TextButton")
toggleFlingExpandBtn.Name = "ExpandBtn"
toggleFlingExpandBtn.Size = UDim2.new(0, 22, 0, 22)
toggleFlingExpandBtn.Position = UDim2.new(1, -82, 0.5, -11)
toggleFlingExpandBtn.BackgroundColor3 = Color3.fromRGB(20, 34, 26)
toggleFlingExpandBtn.Text = "-"
toggleFlingExpandBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleFlingExpandBtn.TextSize = 14
toggleFlingExpandBtn.Font = Enum.Font.SourceSansBold
toggleFlingExpandBtn.Parent = flingHeader

local toggleFlingExpandCorner = Instance.new("UICorner")
toggleFlingExpandCorner.CornerRadius = UDim.new(0, 4)
toggleFlingExpandCorner.Parent = toggleFlingExpandBtn

local actionFlingBtn = Instance.new("TextButton")
actionFlingBtn.Name = "ActionFlingBtn"
actionFlingBtn.Size = UDim2.new(0, 52, 0, 22)
actionFlingBtn.Position = UDim2.new(1, -57, 0.5, -11)
actionFlingBtn.BackgroundColor3 = Color3.fromRGB(200, 40, 40)
actionFlingBtn.Text = "Fling"
actionFlingBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
actionFlingBtn.TextSize = 11
actionFlingBtn.Font = Enum.Font.SourceSansBold
actionFlingBtn.Parent = flingHeader

local actionFlingCorner = Instance.new("UICorner")
actionFlingCorner.CornerRadius = UDim.new(0, 4)
actionFlingCorner.Parent = actionFlingBtn

local flingPlayerListScroll = Instance.new("ScrollingFrame")
flingPlayerListScroll.Name = "FlingPlayerListScroll"
flingPlayerListScroll.Size = UDim2.new(1, -12, 0, 130)
flingPlayerListScroll.Position = UDim2.new(0, 6, 0, 36)
flingPlayerListScroll.BackgroundTransparency = 1
flingPlayerListScroll.BorderSizePixel = 0
flingPlayerListScroll.ScrollBarThickness = 3
flingPlayerListScroll.Parent = flingSectionFrame

local flingListLayout = Instance.new("UIListLayout")
flingListLayout.SortOrder = Enum.SortOrder.LayoutOrder
flingListLayout.Padding = UDim.new(0, 4)
flingListLayout.Parent = flingPlayerListScroll

local isFlingExpanded = false

local function updateFlingLayoutPositions()
    local sectionHeight = isFlingExpanded and 175 or 32
    flingSectionFrame.Size = UDim2.new(1, -20, 0, sectionHeight)
    flingPage.CanvasSize = UDim2.new(0, 0, 0, sectionHeight + 20)
end

toggleFlingExpandBtn.MouseButton1Click:Connect(function()
    isFlingExpanded = not isFlingExpanded
    toggleFlingExpandBtn.Text = isFlingExpanded and "+" or "-"
    updateFlingLayoutPositions()
end)

local function refreshFlingPlayerList()
    for _, child in pairs(flingPlayerListScroll:GetChildren()) do
        if child:IsA("Frame") then
            child:Destroy()
        end
    end

    local totalHeight = 0

    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            local card = Instance.new("Frame")
            card.Size = UDim2.new(1, -6, 0, 38)
            card.BackgroundColor3 = (selectedFlingTargetPlayer == player) and Color3.fromRGB(180, 40, 40) or Color3.fromRGB(15, 27, 20)
            card.Parent = flingPlayerListScroll

            local cCorner = Instance.new("UICorner")
            cCorner.CornerRadius = UDim.new(0, 5)
            cCorner.Parent = card

            local cStroke = Instance.new("UIStroke")
            cStroke.Color = Color3.fromRGB(18, 90, 56)
            cStroke.Thickness = 1
            cStroke.Parent = card

            local avatarImage = Instance.new("ImageLabel")
            avatarImage.Size = UDim2.new(0, 30, 0, 30)
            avatarImage.Position = UDim2.new(0, 4, 0.5, -15)
            avatarImage.BackgroundColor3 = Color3.fromRGB(9, 15, 11)
            avatarImage.Image = "rbxthumb://type=AvatarHeadShot&id=" .. player.UserId .. "&w=150&h=150"
            avatarImage.Parent = card

            local aCorner = Instance.new("UICorner")
            aCorner.CornerRadius = UDim.new(1, 0)
            aCorner.Parent = avatarImage

            local nameLabel = Instance.new("TextLabel")
            nameLabel.Size = UDim2.new(1, -42, 0.5, 0)
            nameLabel.Position = UDim2.new(0, 38, 0, 3)
            nameLabel.BackgroundTransparency = 1
            nameLabel.Text = player.DisplayName
            nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
            nameLabel.TextSize = 11
            nameLabel.Font = Enum.Font.SourceSansBold
            nameLabel.TextXAlignment = Enum.TextXAlignment.Left
            nameLabel.Parent = card

            local usernameLabel = Instance.new("TextLabel")
            usernameLabel.Size = UDim2.new(1, -42, 0.5, -3)
            usernameLabel.Position = UDim2.new(0, 38, 0.5, 0)
            usernameLabel.BackgroundTransparency = 1
            usernameLabel.Text = "@" .. player.Name
            usernameLabel.TextColor3 = Color3.fromRGB(110, 170, 136)
            usernameLabel.TextSize = 10
            usernameLabel.Font = Enum.Font.SourceSans
            usernameLabel.TextXAlignment = Enum.TextXAlignment.Left
            usernameLabel.Parent = card

            local selectBtn = Instance.new("TextButton")
            selectBtn.Size = UDim2.new(1, 0, 1, 0)
            selectBtn.BackgroundTransparency = 1
            selectBtn.Text = ""
            selectBtn.Parent = card

            selectBtn.MouseButton1Click:Connect(function()
                selectedFlingTargetPlayer = player
                flingTitleLabel.Text = "Fling : " .. player.DisplayName

                for _, c in pairs(flingPlayerListScroll:GetChildren()) do
                    if c:IsA("Frame") then
                        c.BackgroundColor3 = Color3.fromRGB(15, 27, 20)
                    end
                end
                card.BackgroundColor3 = Color3.fromRGB(180, 40, 40)
            end)

            totalHeight = totalHeight + 42
        end
    end

    flingPlayerListScroll.CanvasSize = UDim2.new(0, 0, 0, totalHeight)
end

actionFlingBtn.MouseButton1Click:Connect(function()
    if selectedFlingTargetPlayer then
        task.spawn(function()
            SkidFling(selectedFlingTargetPlayer)
        end)
    end
end)

-- Listener การอัปเดตรายชื่อผู้เล่นสำหรับ TP และ Fling
local function refreshAllPlayerLists()
    refreshPlayerList()
    refreshFlingPlayerList()
end

Players.PlayerAdded:Connect(refreshAllPlayerLists)
Players.PlayerRemoving:Connect(function(player)
    if selectedTargetPlayer == player then
        selectedTargetPlayer = nil
        tpTitleLabel.Text = "TP"
    end
    if selectedFlingTargetPlayer == player then
        selectedFlingTargetPlayer = nil
        flingTitleLabel.Text = "Fling"
    end
    refreshAllPlayerLists()
end)

task.spawn(refreshAllPlayerLists)

-- 11. Auto Pick Gun Logic (วนลูปตรวจสอบทุก 0.01 วินาที)
task.spawn(function()
    while true do
        task.wait(0.01)
        if autoGunEnabled and not isTpPicking then
            teleportToPickGun()
        end
    end
end)

-- 12. Role Detector Logic
local function updateRolesFromData()
    pcall(function()
        local getPlayerData = ReplicatedStorage:FindFirstChild("GetPlayerData", true)
        if getPlayerData and getPlayerData:IsA("RemoteFunction") then
            local data = getPlayerData:InvokeServer()
            if data and type(data) == "table" then
                for playerName, playerData in pairs(data) do
                    local player = Players:FindFirstChild(playerName)
                    if player and playerData.Role then
                        if playerData.Role == "Murderer" then
                            playerRoles[player] = "Murderer"
                        elseif playerData.Role == "Sheriff" or playerData.Role == "Hero" then
                            playerRoles[player] = "Sheriff"
                        elseif playerData.Role == "Innocent" then
                            playerRoles[player] = "Innocent"
                        end
                    end
                end
            end
        end
    end)
end

local function checkItem(item, player)
    if not item or not item:IsA("Tool") then return end
    local name = item.Name:lower()

    if name:find("knife") or name:find("มีด") or item:FindFirstChild("KnifeServer") or item:FindFirstChild("KnifeLocal") or item:FindFirstChild("Blade") then
        playerRoles[player] = "Murderer"
    elseif name:find("gun") or name:find("revolver") or name:find("ปืน") or item:FindFirstChild("GunServer") or item:FindFirstChild("GunLocal") or item:FindFirstChild("Shoot") then
        playerRoles[player] = "Sheriff"
    end
end

local function setupPlayerListener(player)
    local function onCharacterAdded(char)
        playerRoles[player] = "Innocent"
        cleanupPlayerESP(player)

        local backpack = player:WaitForChild("Backpack", 5)
        if backpack then
            for _, item in pairs(backpack:GetChildren()) do
                checkItem(item, player)
            end
            backpack.ChildAdded:Connect(function(item)
                checkItem(item, player)
            end)
        end

        for _, item in pairs(char:GetChildren()) do
            checkItem(item, player)
        end
        char.ChildAdded:Connect(function(item)
            checkItem(item, player)
        end)
    end

    if player.Character then
        task.spawn(onCharacterAdded, player.Character)
    end
    player.CharacterAdded:Connect(onCharacterAdded)
end

for _, p in pairs(Players:GetPlayers()) do
    setupPlayerListener(p)
end
Players.PlayerAdded:Connect(setupPlayerListener)

Players.PlayerRemoving:Connect(function(player)
    cleanupPlayerESP(player)
    playerRoles[player] = nil
end)

task.spawn(function()
    while true do
        updateRolesFromData()
        task.wait(0.5)
    end
end)

-- 13. ESP Render Loop
local function update3DESP()
    if not esp3DEnabled then return end

    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
            local char = player.Character
            local role = playerRoles[player] or "Innocent"
            local fillColor, outlineColor = getRoleColors(role)

            local highlight = highlights[player]
            if not highlight or highlight.Parent ~= char then
                if highlight then highlight:Destroy() end
                highlight = Instance.new("Highlight")
                highlight.Name = "RoleHighlight3D"
                highlight.FillTransparency = 0.45
                highlight.OutlineTransparency = 0
                highlight.Parent = char
                highlights[player] = highlight
            end

            highlight.FillColor = fillColor
            highlight.OutlineColor = outlineColor
        else
            if highlights[player] then
                highlights[player]:Destroy()
                highlights[player] = nil
            end
        end
    end
end

local function update2DBoxes()
    for _, player in pairs(Players:GetPlayers()) do
        local boxFrame = boxFrames[player]

        if boxESPEnabled and player ~= LocalPlayer and player.Character then
            local char = player.Character
            local hrp = char:FindFirstChild("HumanoidRootPart")
            local head = char:FindFirstChild("Head")
            local hum = char:FindFirstChildOfClass("Humanoid")

            if hrp and head and hum and hum.Health > 0 then
                local hrpPos, onScreen = Camera:WorldToViewportPoint(hrp.Position)

                if onScreen and hrpPos.Z > 0 then
                    local headPos = Camera:WorldToViewportPoint(head.Position + Vector3.new(0, 0.5, 0))
                    local legPos = Camera:WorldToViewportPoint(hrp.Position - Vector3.new(0, 3, 0))

                    local height = math.abs(headPos.Y - legPos.Y)
                    local width = height * 0.65

                    if not boxFrame or not boxFrame.Parent then
                        boxFrame = Instance.new("Frame")
                        boxFrame.Name = "Box_" .. player.Name
                        boxFrame.BackgroundTransparency = 1
                        boxFrame.BorderSizePixel = 0
                        boxFrame.Parent = espContainer

                        local stroke = Instance.new("UIStroke")
                        stroke.Name = "BoxStroke"
                        stroke.Thickness = 1.8
                        stroke.LineJoinMode = Enum.LineJoinMode.Miter
                        stroke.Parent = boxFrame

                        boxFrames[player] = boxFrame
                    end

                    local role = playerRoles[player] or "Innocent"
                    local color, _ = getRoleColors(role)

                    boxFrame.Size = UDim2.new(0, width, 0, height)
                    boxFrame.Position = UDim2.new(0, hrpPos.X - width / 2, 0, headPos.Y)
                    
                    local stroke = boxFrame:FindFirstChild("BoxStroke")
                    if stroke then
                        stroke.Color = color
                    end
                    boxFrame.Visible = true
                else
                    if boxFrame then boxFrame.Visible = false end
                end
            else
                if boxFrame then boxFrame.Visible = false end
            end
        else
            if boxFrame then boxFrame.Visible = false end
        end
    end
end

local function updateTracers()
    local topCenter = Vector2.new(Camera.ViewportSize.X / 2, 0)

    for _, player in pairs(Players:GetPlayers()) do
        local lineFrame = lineFrames[player]

        if tracersESPEnabled and player ~= LocalPlayer and player.Character then
            local char = player.Character
            local hrp = char:FindFirstChild("HumanoidRootPart")
            local hum = char:FindFirstChildOfClass("Humanoid")

            if hrp and hum and hum.Health > 0 then
                local hrpPos, onScreen = Camera:WorldToViewportPoint(hrp.Position)

                if onScreen and hrpPos.Z > 0 then
                    if not lineFrame or not lineFrame.Parent then
                        lineFrame = Instance.new("Frame")
                        lineFrame.Name = "Tracer_" .. player.Name
                        lineFrame.BorderSizePixel = 0
                        lineFrame.AnchorPoint = Vector2.new(0.5, 0.5)
                        lineFrame.Parent = espContainer
                        lineFrames[player] = lineFrame
                    end

                    local targetPos = Vector2.new(hrpPos.X, hrpPos.Y)
                    local distance = (targetPos - topCenter).Magnitude
                    local center = (topCenter + targetPos) / 2
                    local angle = math.deg(math.atan2(targetPos.Y - topCenter.Y, targetPos.X - topCenter.X))

                    local role = playerRoles[player] or "Innocent"
                    local color, _ = getRoleColors(role)

                    lineFrame.Size = UDim2.new(0, distance, 0, 1.5)
                    lineFrame.Position = UDim2.new(0, center.X, 0, center.Y)
                    lineFrame.Rotation = angle
                    lineFrame.BackgroundColor3 = color
                    lineFrame.Visible = true
                else
                    if lineFrame then lineFrame.Visible = false end
                end
            else
                if lineFrame then lineFrame.Visible = false end
            end
        else
            if lineFrame then lineFrame.Visible = false end
        end
    end
end

local function updateNameTags()
    for _, player in pairs(Players:GetPlayers()) do
        local billboard = nameTags[player]

        if nameEspEnabled and player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("Head") then
            local char = player.Character
            local head = char.Head
            local hum = char:FindFirstChildOfClass("Humanoid")

            if hum and hum.Health > 0 then
                local role = playerRoles[player] or "Innocent"
                local fillColor, _ = getRoleColors(role)

                local roleText = "ผู้บริสุทธิ์"
                if role == "Murderer" then
                    roleText = "ฆาตกร"
                elseif role == "Sheriff" then
                    roleText = "นายอำเภอ"
                end

                if not billboard or billboard.Parent ~= head then
                    if billboard then billboard:Destroy() end
                    billboard = Instance.new("BillboardGui")
                    billboard.Name = "RoleNameTag"
                    billboard.Adornee = head
                    billboard.Size = UDim2.new(0, 200, 0, 40)
                    billboard.StudsOffset = Vector3.new(0, 2.5, 0)
                    billboard.AlwaysOnTop = true
                    billboard.Parent = head

                    local textLabel = Instance.new("TextLabel")
                    textLabel.Name = "TagText"
                    textLabel.Size = UDim2.new(1, 0, 1, 0)
                    textLabel.BackgroundTransparency = 1
                    textLabel.TextSize = 13
                    textLabel.Font = Enum.Font.SourceSansBold
                    textLabel.TextStrokeTransparency = 0.2
                    textLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
                    textLabel.Parent = billboard

                    nameTags[player] = billboard
                end

                local textLabel = billboard:FindFirstChild("TagText")
                if textLabel then
                    textLabel.Text = player.DisplayName .. " [" .. roleText .. "]"
                    textLabel.TextColor3 = fillColor
                end
                billboard.Enabled = true
            else
                if billboard then billboard.Enabled = false end
            end
        else
            if billboard then billboard.Enabled = false end
        end
    end
end

-- Render Stepped Connection
RunService.RenderStepped:Connect(function()
    pcall(function()
        update3DESP()
        update2DBoxes()
        updateTracers()
        updateNameTags()
    end)
end)
