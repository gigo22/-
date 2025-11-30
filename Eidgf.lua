-- Xeno Injector Script
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")

-- GUI Creation
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "XenoMenu"
ScreenGui.Parent = game.CoreGui

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 450, 0, 300)
MainFrame.Position = UDim2.new(0.5, -225, 0.5, -150)
MainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true

local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 12)
UICorner.Parent = MainFrame

local LeftPanel = Instance.new("Frame")
LeftPanel.Name = "LeftPanel"
LeftPanel.Size = UDim2.new(0, 120, 1, 0)
LeftPanel.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
LeftPanel.BorderSizePixel = 0
LeftPanel.Parent = MainFrame

local LeftPanelCorner = Instance.new("UICorner")
LeftPanelCorner.CornerRadius = UDim.new(0, 12)
LeftPanelCorner.Parent = LeftPanel

local CategoryContainer = Instance.new("ScrollingFrame")
CategoryContainer.Name = "CategoryContainer"
CategoryContainer.Size = UDim2.new(1, 0, 1, -40)
CategoryContainer.Position = UDim2.new(0, 0, 0, 40)
CategoryContainer.BackgroundTransparency = 1
CategoryContainer.BorderSizePixel = 0
CategoryContainer.ScrollBarThickness = 0
CategoryContainer.Parent = LeftPanel

local UIListLayout = Instance.new("UIListLayout")
UIListLayout.Parent = CategoryContainer
UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
UIListLayout.Padding = UDim.new(0, 5)

local Title = Instance.new("TextLabel")
Title.Name = "Title"
Title.Size = UDim2.new(1, 0, 0, 40)
Title.BackgroundTransparency = 1
Title.Text = "XENO"
Title.TextColor3 = Color3.fromRGB(0, 255, 170)
Title.TextSize = 20
Title.Font = Enum.Font.GothamBold
Title.Parent = LeftPanel

local ContentFrame = Instance.new("Frame")
ContentFrame.Name = "ContentFrame"
ContentFrame.Size = UDim2.new(1, -120, 1, 0)
ContentFrame.Position = UDim2.new(0, 120, 0, 0)
ContentFrame.BackgroundTransparency = 1
ContentFrame.BorderSizePixel = 0
ContentFrame.Parent = MainFrame

-- Variables
local currentCategory = ""
local connections = {}
local walkSpeedEnabled = false
local originalWalkSpeed = 16
local infinityJumpEnabled = false
local spiderEnabled = false
local glowEnabled = false
local gradientEnabled = false

-- Category Buttons
local categories = {
    "Movement",
    "Visual"
}

local categoryFrames = {}

for i, categoryName in ipairs(categories) do
    local CategoryButton = Instance.new("TextButton")
    CategoryButton.Name = categoryName
    CategoryButton.Size = UDim2.new(0.9, 0, 0, 35)
    CategoryButton.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
    CategoryButton.BorderSizePixel = 0
    CategoryButton.Text = categoryName
    CategoryButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    CategoryButton.TextSize = 14
    CategoryButton.Font = Enum.Font.Gotham
    CategoryButton.Parent = CategoryContainer
    
    local ButtonCorner = Instance.new("UICorner")
    ButtonCorner.CornerRadius = UDim.new(0, 8)
    ButtonCorner.Parent = CategoryButton
    
    local CategoryContent = Instance.new("ScrollingFrame")
    CategoryContent.Name = categoryName
    CategoryContent.Size = UDim2.new(1, 0, 1, 0)
    CategoryContent.BackgroundTransparency = 1
    CategoryContent.BorderSizePixel = 0
    CategoryContent.ScrollBarThickness = 3
    CategoryContent.Visible = false
    CategoryContent.Parent = ContentFrame
    
    local ContentLayout = Instance.new("UIListLayout")
    ContentLayout.Parent = CategoryContent
    ContentLayout.Padding = UDim.new(0, 10)
    
    categoryFrames[categoryName] = CategoryContent
    
    CategoryButton.MouseButton1Click:Connect(function()
        for _, frame in pairs(categoryFrames) do
            frame.Visible = false
        end
        CategoryContent.Visible = true
        currentCategory = categoryName
    end)
end

-- Movement Functions
local function createSlider(parent, name, min, max, default, callback)
    local SliderFrame = Instance.new("Frame")
    SliderFrame.Size = UDim2.new(0.9, 0, 0, 60)
    SliderFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
    SliderFrame.BorderSizePixel = 0
    SliderFrame.Parent = parent
    
    local SliderCorner = Instance.new("UICorner")
    SliderCorner.CornerRadius = UDim.new(0, 8)
    SliderCorner.Parent = SliderFrame
    
    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(1, 0, 0, 20)
    Label.Position = UDim2.new(0, 10, 0, 5)
    Label.BackgroundTransparency = 1
    Label.Text = name
    Label.TextColor3 = Color3.fromRGB(255, 255, 255)
    Label.TextSize = 14
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Font = Enum.Font.Gotham
    Label.Parent = SliderFrame
    
    local ValueLabel = Instance.new("TextLabel")
    ValueLabel.Size = UDim2.new(0, 50, 0, 20)
    ValueLabel.Position = UDim2.new(1, -60, 0, 5)
    ValueLabel.BackgroundTransparency = 1
    ValueLabel.Text = tostring(default)
    ValueLabel.TextColor3 = Color3.fromRGB(0, 255, 170)
    ValueLabel.TextSize = 14
    ValueLabel.Font = Enum.Font.GothamBold
    ValueLabel.Parent = SliderFrame
    
    local SliderTrack = Instance.new("Frame")
    SliderTrack.Size = UDim2.new(0.9, 0, 0, 4)
    SliderTrack.Position = UDim2.new(0.05, 0, 0, 35)
    SliderTrack.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
    SliderTrack.BorderSizePixel = 0
    SliderTrack.Parent = SliderFrame
    
    local TrackCorner = Instance.new("UICorner")
    TrackCorner.CornerRadius = UDim.new(1, 0)
    TrackCorner.Parent = SliderTrack
    
    local SliderThumb = Instance.new("Frame")
    SliderThumb.Size = UDim2.new(0, 16, 0, 16)
    SliderThumb.Position = UDim2.new((default - min) / (max - min), -8, 0, 30)
    SliderThumb.BackgroundColor3 = Color3.fromRGB(0, 255, 170)
    SliderThumb.BorderSizePixel = 0
    SliderThumb.Parent = SliderFrame
    
    local ThumbCorner = Instance.new("UICorner")
    ThumbCorner.CornerRadius = UDim.new(1, 0)
    ThumbCorner.Parent = SliderThumb
    
    local dragging = false
    
    local function updateValue(x)
        local relativeX = math.clamp((x - SliderTrack.AbsolutePosition.X) / SliderTrack.AbsoluteSize.X, 0, 1)
        local value = math.floor(min + (max - min) * relativeX)
        SliderThumb.Position = UDim2.new(relativeX, -8, 0, 30)
        ValueLabel.Text = tostring(value)
        callback(value)
    end
    
    SliderThumb.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
        end
    end)
    
    SliderThumb.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
    
    UIS.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            updateValue(input.Position.X)
        end
    end)
end

local function createToggle(parent, name, callback)
    local ToggleFrame = Instance.new("Frame")
    ToggleFrame.Size = UDim2.new(0.9, 0, 0, 40)
    ToggleFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
    ToggleFrame.BorderSizePixel = 0
    ToggleFrame.Parent = parent
    
    local ToggleCorner = Instance.new("UICorner")
    ToggleCorner.CornerRadius = UDim.new(0, 8)
    ToggleCorner.Parent = ToggleFrame
    
    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(0.7, 0, 1, 0)
    Label.BackgroundTransparency = 1
    Label.Text = name
    Label.TextColor3 = Color3.fromRGB(255, 255, 255)
    Label.TextSize = 14
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Font = Enum.Font.Gotham
    Label.Parent = ToggleFrame
    
    local ToggleButton = Instance.new("TextButton")
    ToggleButton.Size = UDim2.new(0, 50, 0, 25)
    ToggleButton.Position = UDim2.new(1, -60, 0.5, -12)
    ToggleButton.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
    ToggleButton.BorderSizePixel = 0
    ToggleButton.Text = ""
    ToggleButton.Parent = ToggleFrame
    
    local ToggleCorner2 = Instance.new("UICorner")
    ToggleCorner2.CornerRadius = UDim.new(1, 0)
    ToggleCorner2.Parent = ToggleButton
    
    local ToggleDot = Instance.new("Frame")
    ToggleDot.Size = UDim2.new(0, 19, 0, 19)
    ToggleDot.Position = UDim2.new(0, 3, 0, 3)
    ToggleDot.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    ToggleDot.BorderSizePixel = 0
    ToggleDot.Parent = ToggleButton
    
    local DotCorner = Instance.new("UICorner")
    DotCorner.CornerRadius = UDim.new(1, 0)
    DotCorner.Parent = ToggleDot
    
    local enabled = false
    
    local function toggle()
        enabled = not enabled
        if enabled then
            ToggleDot.Position = UDim2.new(1, -22, 0, 3)
            ToggleButton.BackgroundColor3 = Color3.fromRGB(0, 255, 170)
        else
            ToggleDot.Position = UDim2.new(0, 3, 0, 3)
            ToggleButton.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
        end
        callback(enabled)
    end
    
    ToggleButton.MouseButton1Click:Connect(toggle)
    
    return {
        toggle = toggle
    }
end

-- Movement Section
local movementFrame = categoryFrames["Movement"]

-- WalkSpeed
createSlider(movementFrame, "WalkSpeed", 16, 200, 16, function(value)
    if walkSpeedEnabled then
        humanoid.WalkSpeed = value
    end
end)

local walkSpeedToggle = createToggle(movementFrame, "WalkSpeed", function(enabled)
    walkSpeedEnabled = enabled
    if enabled then
        humanoid.WalkSpeed = 50
    else
        humanoid.WalkSpeed = originalWalkSpeed
    end
end)

-- Infinity Jump
local infinityJumpToggle = createToggle(movementFrame, "Infinity Jump", function(enabled)
    infinityJumpEnabled = enabled
    if connections["InfinityJump"] then
        connections["InfinityJump"]:Disconnect()
    end
    if enabled then
        connections["InfinityJump"] = UIS.JumpRequest:Connect(function()
            humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
        end)
    end
end)

-- Spider
local spiderToggle = createToggle(movementFrame, "Spider", function(enabled)
    spiderEnabled = enabled
    if connections["Spider"] then
        connections["Spider"]:Disconnect()
    end
    if enabled then
        connections["Spider"] = RunService.Heartbeat:Connect(function()
            if character and humanoid then
                local ray = Ray.new(character.HumanoidRootPart.Position, character.HumanoidRootPart.CFrame.RightVector * 3)
                local part = workspace:FindPartOnRayWithIgnoreList(ray, {character})
                if part then
                    humanoid:ChangeState(Enum.HumanoidStateType.Climbing)
                end
            end
        end)
    end
end)

-- Visual Section
local visualFrame = categoryFrames["Visual"]

-- Glow Player
local glowToggle = createToggle(visualFrame, "Glow Player", function(enabled)
    glowEnabled = enabled
    if character then
        for _, part in pairs(character:GetChildren()) do
            if part:IsA("BasePart") then
                if enabled then
                    local pointLight = Instance.new("PointLight")
                    pointLight.Brightness = 5
                    pointLight.Range = 10
                    pointLight.Color = Color3.fromRGB(0, 255, 170)
                    pointLight.Parent = part
                else
                    for _, child in pairs(part:GetChildren()) do
                        if child:IsA("PointLight") then
                            child:Destroy()
                        end
                    end
                end
            end
        end
    end
end)

-- Gradient Player
local gradientToggle = createToggle(visualFrame, "Gradient Player", function(enabled)
    gradientEnabled = enabled
    if character then
        for _, part in pairs(character:GetChildren()) do
            if part:IsA("BasePart") and part:FindFirstChildOfClass("SurfaceAppearance") == nil then
                if enabled then
                    local surfaceGui = Instance.new("SurfaceGui")
                    surfaceGui.Face = Enum.NormalId.Front
                    surfaceGui.AlwaysOnTop = true
                    surfaceGui.Parent = part
                    
                    local frame = Instance.new("Frame")
                    frame.Size = UDim2.new(1, 0, 1, 0)
                    frame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                    frame.BorderSizePixel = 0
                    frame.Parent = surfaceGui
                    
                    local uigradient = Instance.new("UIGradient")
                    uigradient.Color = ColorSequence.new({
                        ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 255, 170)),
                        ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 170, 255))
                    })
                    uigradient.Rotation = 45
                    uigradient.Parent = frame
                else
                    for _, child in pairs(part:GetChildren()) do
                        if child:IsA("SurfaceGui") then
                            child:Destroy()
                        end
                    end
                end
            end
        end
    end
end)

-- Show first category by default
if movementFrame then
    movementFrame.Visible = true
    currentCategory = "Movement"
end

-- Make GUI draggable
local dragging
local dragInput
local dragStart
local startPos

local function update(input)
    local delta = input.Position - dragStart
    MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
end

MainFrame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = MainFrame.Position
        
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

MainFrame.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement then
        dragInput = input
    end
end)

UIS.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        update(input)
    end
end)

-- Toggle GUI with key (Insert)
UIS.InputBegan:Connect(function(input, gameProcessed)
    if not gameProcessed then
        if input.KeyCode == Enum.KeyCode.Insert then
            MainFrame.Visible = not MainFrame.Visible
        end
    end
end)
