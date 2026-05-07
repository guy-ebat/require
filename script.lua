-- Remote Debugger GUI
-- Put this on GitHub, then load with loadstring(game:HttpGet("RAW_URL"))()

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local spamEnabled = false
local spamRate = 5
local selectedRemote = nil

-- GUI Creation
local gui = Instance.new("ScreenGui")
gui.Name = "RemoteDebugger"
gui.ResetOnSpawn = false
gui.Parent = playerGui

-- Styling helper for frames/buttons (no stroke on text)
local function style(frame)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0,8)
	corner.Parent = frame

	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(255,255,255)
	stroke.Thickness = 2
	stroke.Parent = frame
end

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 400, 0, 500)
frame.Position = UDim2.new(0, 100, 0, 100)
frame.BackgroundColor3 = Color3.fromRGB(35,35,35)
frame.Active = true
frame.Draggable = true
frame.Parent = gui
style(frame)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1,0,0,40)
title.BackgroundColor3 = Color3.fromRGB(25,25,25)
title.Text = "Remote Debugger"
title.TextColor3 = Color3.new(1,1,1)
title.Font = Enum.Font.SourceSansBold
title.TextSize = 24
title.Parent = frame
local titleCorner = Instance.new("UICorner")
titleCorner.CornerRadius = UDim.new(0,8)
titleCorner.Parent = title
-- NO UIStroke on text

-- Spam Toggle Button
local spamButton = Instance.new("TextButton")
spamButton.Size = UDim2.new(0,180,0,35)
spamButton.Position = UDim2.new(0,10,0,50)
spamButton.BackgroundColor3 = Color3.fromRGB(80,0,0)
spamButton.TextColor3 = Color3.new(1,1,1)
spamButton.Text = "Spam: OFF"
spamButton.Font = Enum.Font.SourceSansBold
spamButton.TextSize = 20
spamButton.Parent = frame
style(spamButton)

-- Spam Rate Box
local rateBox = Instance.new("TextBox")
rateBox.Size = UDim2.new(0,180,0,35)
rateBox.Position = UDim2.new(0,200,0,50)
rateBox.BackgroundColor3 = Color3.fromRGB(50,50,50)
rateBox.TextColor3 = Color3.new(1,1,1)
rateBox.PlaceholderText = "Spam Rate/sec"
rateBox.Text = tostring(spamRate)
rateBox.Font = Enum.Font.SourceSans
rateBox.TextSize = 20
rateBox.Parent = frame
style(rateBox)

-- Selected Remote Label
local selectedLabel = Instance.new("TextLabel")
selectedLabel.Size = UDim2.new(1,-20,0,30)
selectedLabel.Position = UDim2.new(0,10,0,95)
selectedLabel.BackgroundTransparency = 1
selectedLabel.TextColor3 = Color3.new(1,1,1)
selectedLabel.TextXAlignment = Enum.TextXAlignment.Left
selectedLabel.Text = "Selected: None"
selectedLabel.Font = Enum.Font.SourceSans
selectedLabel.TextSize = 20
selectedLabel.Parent = frame
-- NO UIStroke on text

-- Scrolling Frame
local scrolling = Instance.new("ScrollingFrame")
scrolling.Size = UDim2.new(1,-20,1,-140)
scrolling.Position = UDim2.new(0,10,0,130)
scrolling.CanvasSize = UDim2.new(0,0,0,0)
scrolling.BackgroundColor3 = Color3.fromRGB(40,40,40)
scrolling.BorderSizePixel = 0
scrolling.Parent = frame
style(scrolling)

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0,5)
layout.Parent = scrolling

-- Spam Toggle
spamButton.MouseButton1Click:Connect(function()
	spamEnabled = not spamEnabled
	if spamEnabled then
		spamButton.Text = "Spam: ON"
		spamButton.BackgroundColor3 = Color3.fromRGB(0,100,0)
	else
		spamButton.Text = "Spam: OFF"
		spamButton.BackgroundColor3 = Color3.fromRGB(80,0,0)
	end
end)

-- Update spam rate
rateBox.FocusLost:Connect(function()
	local num = tonumber(rateBox.Text)
	if num and num > 0 then
		spamRate = num
	else
		rateBox.Text = tostring(spamRate)
	end
end)

local function fireRemote(remote)
	if not remote then return end
	if remote:IsA("RemoteEvent") then
		remote:FireServer("test")
	elseif remote:IsA("RemoteFunction") then
		pcall(function() remote:InvokeServer("test") end)
	end
end

local function createRemoteButton(remote)
	local button = Instance.new("TextButton")
	button.Size = UDim2.new(1,-10,0,40)
	button.BackgroundColor3 = Color3.fromRGB(55,55,55)
	button.TextColor3 = Color3.new(1,1,1)
	button.Font = Enum.Font.SourceSans
	button.TextSize = 20
	button.Text = remote.ClassName.." | "..remote.Name
	button.Parent = scrolling
	style(button)

	button.MouseButton1Click:Connect(function()
		selectedRemote = remote
		selectedLabel.Text = "Selected: "..remote.Name
		fireRemote(remote)
	end)
end

for _, obj in ipairs(ReplicatedStorage:GetDescendants()) do
	if obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") then
		createRemoteButton(obj)
	end
end

layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	scrolling.CanvasSize = UDim2.new(0,0,0,layout.AbsoluteContentSize.Y + 10)
end)

-- Spam Loop
task.spawn(function()
	while true do
		if spamEnabled and selectedRemote then
			fireRemote(selectedRemote)
		end
		task.wait(1/spamRate)
	end
end)