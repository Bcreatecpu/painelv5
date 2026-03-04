local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera


local DEFAULT_SPEED = 16
local DEFAULT_JUMP = 50

local speedValue = 40
local jumpValue = 70
local flySpeed = 100
local MAX_FLY_SPEED = 300

local enabled = false
local immortalEnabled = false
local antiRagdollEnabled = false
local invisibleEnabled = false
local flyEnabled = false

local flyConnection
local flyBV
local flyBG
local immortalConnection


local gui = Instance.new("ScreenGui")
gui.Name = "UltraAdminPanel"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame", gui)
frame.Size = UDim2.new(0, 360, 0, 560)
frame.Position = UDim2.new(0.05,0,0.2,0)
frame.BackgroundColor3 = Color3.fromRGB(20,20,35)
frame.Active = true
frame.Draggable = true
Instance.new("UICorner", frame).CornerRadius = UDim.new(0,25)


local stroke = Instance.new("UIStroke", frame)
stroke.Thickness = 2


local gradient = Instance.new("UIGradient", frame)
gradient.Color = ColorSequence.new{
	ColorSequenceKeypoint.new(0, Color3.fromRGB(120,0,255)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(0,200,255))
}

local function rgbColor(time)
	return Color3.fromHSV((time*2)%1,1,1)
end

RunService.RenderStepped:Connect(function()
	local t = tick()
	local color = rgbColor(t)
	stroke.Color = color
	gradient.Color = ColorSequence.new{
		ColorSequenceKeypoint.new(0, color),
		ColorSequenceKeypoint.new(1, rgbColor(t+0.2))
	}
end)


local title = Instance.new("TextLabel", frame)
title.Size = UDim2.new(1,0,0,50)
title.BackgroundTransparency = 1
title.Text = "⚡ ULTRA ADMIN V4 ⚡"
title.Font = Enum.Font.GothamBlack
title.TextSize = 20
title.TextColor3 = Color3.new(1,1,1)

local credits = Instance.new("TextLabel", frame)
credits.Size = UDim2.new(1,0,0,20)
credits.Position = UDim2.new(0,0,0,45)
credits.BackgroundTransparency = 1
credits.Text = "bloodyguloso • Dev Panel"
credits.Font = Enum.Font.Gotham
credits.TextSize = 12
credits.TextColor3 = Color3.fromRGB(200,200,255)


local function createButton(text,y)
	local btn = Instance.new("TextButton", frame)
	btn.Size = UDim2.new(1,-40,0,38)
	btn.Position = UDim2.new(0,20,0,y)
	btn.Text = text
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 14
	btn.TextColor3 = Color3.new(1,1,1)
	btn.BackgroundColor3 = Color3.fromRGB(40,40,60)
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0,15)

	local bStroke = Instance.new("UIStroke", btn)
	bStroke.Color = Color3.fromRGB(90,0,200)

	btn.MouseEnter:Connect(function()
		TweenService:Create(btn,TweenInfo.new(0.2),{BackgroundColor3 = Color3.fromRGB(90,0,200)}):Play()
	end)
	btn.MouseLeave:Connect(function()
		TweenService:Create(btn,TweenInfo.new(0.2),{BackgroundColor3 = Color3.fromRGB(40,40,60)}):Play()
	end)

	return btn
end

local function createBox(text,y)
	local box = Instance.new("TextBox", frame)
	box.Size = UDim2.new(1,-40,0,30)
	box.Position = UDim2.new(0,20,0,y)
	box.Text = text
	box.Font = Enum.Font.Gotham
	box.TextSize = 14
	box.TextColor3 = Color3.new(1,1,1)
	box.BackgroundColor3 = Color3.fromRGB(30,30,50)
	Instance.new("UICorner", box).CornerRadius = UDim.new(0,12)
	return box
end


local toggle = createButton("Ativar Speed/Jump",80)
local immortalButton = createButton("Imortal: OFF",125)
local ragdollButton = createButton("Anti Ragdoll: OFF",170)
local invisibleButton = createButton("Invisível: OFF",215)
local flyButton = createButton("Fly: OFF",260)
local playersButton = createButton("Players",305)

local speedBox = createBox(tostring(speedValue),350)
local jumpBox = createBox(tostring(jumpValue),390)
local flyBox = createBox(tostring(flySpeed),430)


local function getHum()
	if player.Character then
		return player.Character:FindFirstChildOfClass("Humanoid")
	end
end

local function applyMovement()
	local hum = getHum()
	if not hum then return end
	hum.WalkSpeed = enabled and speedValue or DEFAULT_SPEED
	hum.JumpPower = enabled and jumpValue or DEFAULT_JUMP
end

local function applyImmortal()
	local hum = getHum()
	if not hum then return end

	if immortalConnection then
		immortalConnection:Disconnect()
		immortalConnection = nil
	end

	if immortalEnabled then
		hum.MaxHealth = math.huge
		hum.Health = math.huge

		immortalConnection = RunService.RenderStepped:Connect(function()
			if hum and hum.Parent then
				hum.Health = hum.MaxHealth
			end
		end)
	else
		hum.MaxHealth = 100
		hum.Health = hum.MaxHealth
	end
end

local function applyAntiRagdoll()
	local hum = getHum()
	if not hum then return end
	hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, not antiRagdollEnabled)
	hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, not antiRagdollEnabled)
end

local function applyInvisible()
	if not player.Character then return end
	for _,v in pairs(player.Character:GetDescendants()) do
		if v:IsA("BasePart") or v:IsA("Decal") then
			v.Transparency = invisibleEnabled and 1 or 0
		end
	end
end


local function enableFly()
	local char = player.Character
	if not char then return end
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if not hrp then return end

	flyBV = Instance.new("BodyVelocity")
	flyBV.MaxForce = Vector3.new(1e5,1e5,1e5)
	flyBV.Parent = hrp

	flyBG = Instance.new("BodyGyro")
	flyBG.MaxTorque = Vector3.new(1e5,1e5,1e5)
	flyBG.Parent = hrp

	flyConnection = RunService.RenderStepped:Connect(function()
		local dir = Vector3.new()

		if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += camera.CFrame.LookVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= camera.CFrame.LookVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= camera.CFrame.RightVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += camera.CFrame.RightVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.new(0,1,0) end
		if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then dir -= Vector3.new(0,1,0) end

		if dir.Magnitude > 0 then
			flyBV.Velocity = dir.Unit * flySpeed
		else
			flyBV.Velocity = Vector3.zero
		end

		flyBG.CFrame = camera.CFrame
	end)
end

local function disableFly()
	if flyConnection then flyConnection:Disconnect() flyConnection = nil end
	if flyBV then flyBV:Destroy() flyBV = nil end
	if flyBG then flyBG:Destroy() flyBG = nil end
end


local playersFrame = Instance.new("Frame", gui)
playersFrame.Size = UDim2.new(0,280,0,340)
playersFrame.Position = UDim2.new(0.45,0,0.25,0)
playersFrame.BackgroundColor3 = Color3.fromRGB(15,15,25)
playersFrame.Visible = false
playersFrame.Active = true
playersFrame.Draggable = true
Instance.new("UICorner", playersFrame).CornerRadius = UDim.new(0,25)

local pTitle = Instance.new("TextLabel", playersFrame)
pTitle.Size = UDim2.new(1,0,0,40)
pTitle.BackgroundTransparency = 1
pTitle.Text = "👁 PLAYERS"
pTitle.Font = Enum.Font.GothamBlack
pTitle.TextSize = 16
pTitle.TextColor3 = Color3.new(1,1,1)

local scrolling = Instance.new("ScrollingFrame", playersFrame)
scrolling.Size = UDim2.new(1,-20,1,-90)
scrolling.Position = UDim2.new(0,10,0,50)
scrolling.BackgroundTransparency = 1

local layout = Instance.new("UIListLayout", scrolling)
layout.Padding = UDim.new(0,8)

layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	scrolling.CanvasSize = UDim2.new(0,0,0,layout.AbsoluteContentSize.Y+10)
end)

local stopView = Instance.new("TextButton", playersFrame)
stopView.Size = UDim2.new(1,-20,0,35)
stopView.Position = UDim2.new(0,10,1,-40)
stopView.Text = "STOP VIEW"
stopView.Font = Enum.Font.GothamBold
stopView.TextSize = 14
stopView.TextColor3 = Color3.new(1,1,1)
stopView.BackgroundColor3 = Color3.fromRGB(40,40,60)
Instance.new("UICorner", stopView).CornerRadius = UDim.new(0,15)

local function teleportToPlayer(target)
	if target.Character and player.Character then
		local tHRP = target.Character:FindFirstChild("HumanoidRootPart")
		local myHRP = player.Character:FindFirstChild("HumanoidRootPart")
		if tHRP and myHRP then
			myHRP.CFrame = tHRP.CFrame * CFrame.new(0,0,-3)
		end
	end
end

local function refreshPlayers()
	-- limpa apenas os frames de player
	for _, child in ipairs(scrolling:GetChildren()) do
		if child:IsA("Frame") then
			child:Destroy()
		end
	end

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= player then
			local container = Instance.new("Frame")
			container.Size = UDim2.new(1,0,0,45)
			container.BackgroundTransparency = 1
			container.Parent = scrolling

			local viewBtn = Instance.new("TextButton")
			viewBtn.Size = UDim2.new(0.65,-5,1,0)
			viewBtn.Text = plr.Name
			viewBtn.Font = Enum.Font.GothamBold
			viewBtn.TextSize = 13
			viewBtn.TextColor3 = Color3.new(1,1,1)
			viewBtn.BackgroundColor3 = Color3.fromRGB(40,40,60)
			viewBtn.Parent = container
			Instance.new("UICorner", viewBtn).CornerRadius = UDim.new(0,12)

			local tpBtn = Instance.new("TextButton")
			tpBtn.Size = UDim2.new(0.35,-5,1,0)
			tpBtn.Position = UDim2.new(0.65,5,0,0)
			tpBtn.Text = "TP"
			tpBtn.Font = Enum.Font.GothamBlack
			tpBtn.TextSize = 13
			tpBtn.TextColor3 = Color3.new(1,1,1)
			tpBtn.BackgroundColor3 = Color3.fromRGB(0,170,255)
			tpBtn.Parent = container
			Instance.new("UICorner", tpBtn).CornerRadius = UDim.new(0,12)

			viewBtn.MouseButton1Click:Connect(function()
				if plr.Character and plr.Character:FindFirstChild("Humanoid") then
					camera.CameraSubject = plr.Character.Humanoid
				end
			end)

			tpBtn.MouseButton1Click:Connect(function()
				teleportToPlayer(plr)
			end)
		end
	end

	task.wait()
	scrolling.CanvasSize = UDim2.new(0,0,0,layout.AbsoluteContentSize.Y + 10)
end

playersButton.MouseButton1Click:Connect(function()
	playersFrame.Visible = not playersFrame.Visible
	if playersFrame.Visible then
		refreshPlayers()
	end
end)

stopView.MouseButton1Click:Connect(function()
	if player.Character then
		camera.CameraSubject = player.Character:FindFirstChildOfClass("Humanoid")
	end
end)

Players.PlayerAdded:Connect(refreshPlayers)
Players.PlayerRemoving:Connect(refreshPlayers)


toggle.MouseButton1Click:Connect(function()
	enabled = not enabled
	toggle.Text = enabled and "Desativar Speed/Jump" or "Ativar Speed/Jump"
	applyMovement()
end)

immortalButton.MouseButton1Click:Connect(function()
	immortalEnabled = not immortalEnabled
	immortalButton.Text = immortalEnabled and "Imortal: ON" or "Imortal: OFF"
	applyImmortal()
end)

ragdollButton.MouseButton1Click:Connect(function()
	antiRagdollEnabled = not antiRagdollEnabled
	ragdollButton.Text = antiRagdollEnabled and "Anti Ragdoll: ON" or "Anti Ragdoll: OFF"
	applyAntiRagdoll()
end)

invisibleButton.MouseButton1Click:Connect(function()
	invisibleEnabled = not invisibleEnabled
	invisibleButton.Text = invisibleEnabled and "Invisível: ON" or "Invisível: OFF"
	applyInvisible()
end)

flyButton.MouseButton1Click:Connect(function()
	flyEnabled = not flyEnabled
	flyButton.Text = flyEnabled and "Fly: ON" or "Fly: OFF"
	if flyEnabled then enableFly() else disableFly() end
end)

speedBox.FocusLost:Connect(function()
	local n = tonumber(speedBox.Text)
	if n then speedValue = n applyMovement() end
end)

jumpBox.FocusLost:Connect(function()
	local n = tonumber(jumpBox.Text)
	if n then jumpValue = n applyMovement() end
end)

flyBox.FocusLost:Connect(function()
	local n = tonumber(flyBox.Text)
	if n then
		flySpeed = math.clamp(n,20,MAX_FLY_SPEED)
		flyBox.Text = tostring(flySpeed)
	end
end)

player.CharacterAdded:Connect(function()
	task.wait(1)
	applyMovement()
	applyImmortal()
	applyAntiRagdoll()
	applyInvisible()
end)
