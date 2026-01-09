-- ESP + Target Lock Head
-- LocalScript

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Camera = workspace.CurrentCamera

local LocalPlayer = Players.LocalPlayer

-- ===== SETTINGS =====
local ESP_COLOR = Color3.fromRGB(0, 255, 0)
local LOCK_COLOR = Color3.fromRGB(255, 255, 0)
local CAMERA_SMOOTHNESS = 0.25
local MAX_CURSOR_DISTANCE = 200
local ESP_ENABLED = true

-- ===== ESP =====
local ESPs = {}

local function createESP(player)
	if player == LocalPlayer then return end

	local function apply(character)
		if ESPs[player] then
			ESPs[player]:Destroy()
		end

		local highlight = Instance.new("Highlight")
		highlight.Adornee = character
		highlight.FillColor = ESP_COLOR
		highlight.OutlineColor = ESP_COLOR
		highlight.FillTransparency = 0.7
		highlight.OutlineTransparency = 0
		highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		highlight.Enabled = ESP_ENABLED
		highlight.Parent = character

		ESPs[player] = highlight
	end

	if player.Character then
		pcall(function()
			apply(player.Character)
		end)
	end
	
	player.CharacterAdded:Connect(function(char)
		pcall(function()
			apply(char)
		end)
	end)
end

for _, p in ipairs(Players:GetPlayers()) do
	createESP(p)
end

Players.PlayerAdded:Connect(createESP)

Players.PlayerRemoving:Connect(function(p)
	if ESPs[p] then
		ESPs[p]:Destroy()
		ESPs[p] = nil
	end
end)

-- ===== TARGET LOCK =====
local LockedPlayer = nil
local LockConn = nil

local function getClosestTarget()
	local myChar = LocalPlayer.Character
	if not myChar then return nil end

	local mousePos = UserInputService:GetMouseLocation()
	local closest, bestDist = nil, math.huge

	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LocalPlayer and p.Character then
			local head = p.Character:FindFirstChild("Head")
			if head then
				local screenPos, onScreen = Camera:WorldToViewportPoint(head.Position)
				if onScreen then
					local dist = (Vector2.new(screenPos.X, screenPos.Y) - mousePos).Magnitude
					if dist < bestDist and dist <= MAX_CURSOR_DISTANCE then
						bestDist = dist
						closest = p
					end
				end
			end
		end
	end
	return closest
end

local function unlockTarget()
	if LockConn then
		LockConn:Disconnect()
		LockConn = nil
	end
	if LockedPlayer and ESPs[LockedPlayer] then
		ESPs[LockedPlayer].FillColor = ESP_COLOR
		ESPs[LockedPlayer].OutlineColor = ESP_COLOR
	end
	LockedPlayer = nil
end

local function lockTarget(player)
	if not player or not player.Character then return end
	unlockTarget()
	LockedPlayer = player

	if ESPs[player] then
		ESPs[player].FillColor = LOCK_COLOR
		ESPs[player].OutlineColor = LOCK_COLOR
	end

	LockConn = RunService.RenderStepped:Connect(function()
		if not LockedPlayer or not LockedPlayer.Character then
			unlockTarget()
			return
		end

		local head = LockedPlayer.Character:FindFirstChild("Head")
		if not head then
			unlockTarget()
			return
		end

		Camera.CFrame = CFrame.new(Camera.CFrame.Position, head.Position)
	end)
end

-- ===== INPUT =====
UserInputService.InputBegan:Connect(function(input, gp)
	if gp then return end
	if input.KeyCode == Enum.KeyCode.LeftAlt then
		if LockedPlayer then
			unlockTarget()
		else
			local target = getClosestTarget()
			if target then
				lockTarget(target)
			end
		end
	elseif input.KeyCode == Enum.KeyCode.F2 then
		ESP_ENABLED = not ESP_ENABLED
		for _, h in pairs(ESPs) do
			h.Enabled = ESP_ENABLED
		end
	elseif input.KeyCode == Enum.KeyCode.F3 then
		UserInputService.MouseIconEnabled = not UserInputService.MouseIconEnabled
	end
end)

print("✅ ESP + Target Lock Loaded")
