local startedAt = os.clock()
local logLines = {}
local debugGui, debugFrame, debugLabel
local globalEnv = (getgenv and getgenv()) or _G
local STEAL_CONTROL_KEY = "__CLIPPERHUB_STEAL_CONTROL__"
pcall(function()
	local previous = globalEnv[STEAL_CONTROL_KEY]
	if previous and type(previous.stop) == "function" then
		previous.stop()
	end
	globalEnv[STEAL_CONTROL_KEY] = nil
	local legacy = globalEnv["__STEAL_EGG_CONTROLLER__"]
	if legacy and type(legacy.stop) == "function" then
		legacy.stop()
	end
	globalEnv["__STEAL_EGG_CONTROLLER__"] = nil
end)
local function addLog(message)
	message = tostring(message)
	table.insert(logLines, message)
	while #logLines > 9 do
		table.remove(logLines, 1)
	end
	if debugLabel and debugLabel.Parent then
		debugLabel.Text = table.concat(logLines, "\n")
	end
	print(message)
end
pcall(function()
	local plr = game:GetService("Players").LocalPlayer
	local pg = plr and plr:FindFirstChild("PlayerGui")
	if not pg then return end
	debugGui = Instance.new("ScreenGui")
	debugGui.Name = "ClipperHub_Debug"
	debugGui.IgnoreGuiInset = true
	debugGui.DisplayOrder = 100
	debugGui.Parent = pg
	debugFrame = Instance.new("Frame")
	debugFrame.Size = UDim2.fromOffset(340, 150)
	debugFrame.Position = UDim2.fromOffset(12, 44)
	debugFrame.BackgroundColor3 = Color3.fromRGB(8, 10, 18)
	debugFrame.BackgroundTransparency = 0.1
	debugFrame.BorderSizePixel = 0
	debugFrame.Visible = false
	debugFrame.Parent = debugGui
	local dc = Instance.new("UICorner")
	dc.CornerRadius = UDim.new(0, 8)
	dc.Parent = debugFrame
	local ds = Instance.new("UIStroke")
	ds.Color = Color3.fromRGB(0, 150, 255)
	ds.Thickness = 1
	ds.Transparency = 0.3
	ds.Parent = debugFrame
	debugLabel = Instance.new("TextLabel")
	debugLabel.Size = UDim2.new(1, -16, 1, -16)
	debugLabel.Position = UDim2.fromOffset(8, 8)
	debugLabel.BackgroundTransparency = 1
	debugLabel.Text = ""
	debugLabel.Font = Enum.Font.Code
	debugLabel.TextSize = 10
	debugLabel.TextColor3 = Color3.fromRGB(180, 225, 255)
	debugLabel.TextWrapped = true
	debugLabel.TextXAlignment = Enum.TextXAlignment.Left
	debugLabel.TextYAlignment = Enum.TextYAlignment.Top
	debugLabel.Parent = debugFrame
	local logBtn = Instance.new("TextButton")
	logBtn.Size = UDim2.fromOffset(44, 26)
	logBtn.Position = UDim2.fromOffset(12, 12)
	logBtn.BackgroundColor3 = Color3.fromRGB(17, 23, 38)
	logBtn.BorderSizePixel = 0
	logBtn.Text = "LOG"
	logBtn.Font = Enum.Font.GothamBold
	logBtn.TextSize = 11
	logBtn.TextColor3 = Color3.fromRGB(120, 205, 255)
	logBtn.Parent = debugGui
	local lc = Instance.new("UICorner")
	lc.CornerRadius = UDim.new(0, 6)
	lc.Parent = logBtn
	logBtn.MouseButton1Click:Connect(function()
		debugFrame.Visible = not debugFrame.Visible
	end)
end)
addLog("[ClipperHub] mulai...")
local loaded, loadError = pcall(function()
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer
if not player then error("Players.LocalPlayer tidak ditemukan. Script ini harus jadi LocalScript / dijalankan di client.") end
local playerGui = player:FindFirstChild("PlayerGui") or player:WaitForChild("PlayerGui", 5)
if not playerGui then error("PlayerGui tidak ditemukan pada pemain.") end
local camera = workspace.CurrentCamera
local CONFIG = {
	Name = "ClipperHub",
	Version = "1.4",
	LogoAsset = "rbxassetid://102269948329032",
	ToggleKey = Enum.KeyCode.P,
	Width = 700,
	Height = 440,
}
local C = {
	bg        = Color3.fromRGB(8, 10, 18),
	bgSoft    = Color3.fromRGB(13, 17, 28),
	panel     = Color3.fromRGB(17, 23, 38),
	card      = Color3.fromRGB(23, 31, 50),
	cardHover = Color3.fromRGB(31, 43, 70),
	blue      = Color3.fromRGB(0, 150, 255),
	blueDeep  = Color3.fromRGB(0, 95, 190),
	blueSoft  = Color3.fromRGB(55, 180, 255),
	text      = Color3.fromRGB(238, 245, 255),
	dim       = Color3.fromRGB(145, 160, 195),
	line      = Color3.fromRGB(35, 55, 90),
}
local Tempete = {
	Theme = C,
	Settings = { Animate = true, Duration = 0.18, Hover = true, NotifyDuration = 3 },
}
local ICON = {
	home   = "rbxassetid://7733960981",
	gear   = "rbxassetid://7734053495",
	bolt   = "rbxassetid://7733771628",
	gem    = "rbxassetid://7733942651",
	map    = "rbxassetid://7733992829",
	shield = "rbxassetid://7734056608",
	egg    = "rbxassetid://8997385940",
	box    = "rbxassetid://7734021469",
	inbox  = "rbxassetid://7733964370",
	search = "rbxassetid://7734052925",
	play   = "rbxassetid://7743871480",
	stop   = "rbxassetid://7734068379",
	warn   = "rbxassetid://7733658504",
	palette = "rbxassetid://7734021595",
	dots   = "rbxassetid://7734006080",
	link   = "rbxassetid://7733978098",
	min    = "rbxassetid://7733997941",
	close  = "rbxassetid://7743878857",
}
local function make(className, props, parent)
	local inst = Instance.new(className)
	for key, value in pairs(props) do
		inst[key] = value
	end
	if parent then
		inst.Parent = parent
	end
	return inst
end
local function round(inst, radius)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius or 8)
	corner.Parent = inst
	return corner
end
local function outline(inst, color, thickness, transparency)
	local stroke = Instance.new("UIStroke")
	stroke.Color = color or C.blue
	stroke.Thickness = thickness or 1
	stroke.Transparency = transparency or 0.35
	stroke.Parent = inst
	return stroke
end
local function inset(inst, px)
	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, px)
	pad.PaddingBottom = UDim.new(0, px)
	pad.PaddingLeft = UDim.new(0, px)
	pad.PaddingRight = UDim.new(0, px)
	pad.Parent = inst
	return pad
end
local function stack(inst, gap)
	local list = Instance.new("UIListLayout")
	list.FillDirection = Enum.FillDirection.Vertical
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Padding = UDim.new(0, gap or 8)
	list.Parent = inst
	return list
end
local function tween(inst, goal, duration)
	if Tempete.Settings.Animate then
		local info = TweenInfo.new(duration or Tempete.Settings.Duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		TweenService:Create(inst, info, goal):Play()
	else
		for key, value in pairs(goal) do
			inst[key] = value
		end
	end
end
local function hover(btn, normal, over, isActive)
	btn.MouseEnter:Connect(function()
		if Tempete.Settings.Hover and not (isActive and isActive()) then
			tween(btn, { BackgroundColor3 = over })
		end
	end)
	btn.MouseLeave:Connect(function()
		if Tempete.Settings.Hover then
			tween(btn, { BackgroundColor3 = (isActive and isActive()) and C.blueDeep or normal })
		end
	end)
end

local function safeCall(fn, ...)
	if type(fn) ~= "function" then return end
	local ok, err = pcall(fn, ...)
	if not ok then
		warn("[ClipperHub] " .. tostring(err))
	end
end
local function iconizeButton(button, iconId)
	if not button or not iconId then return end
	local label = button:FindFirstChildOfClass("TextLabel")
	if label then
		label.Position = UDim2.fromOffset(32, 0)
		label.Size = UDim2.new(1, -42, 1, 0)
	end
	make("ImageLabel", {
		Size = UDim2.fromOffset(14, 14),
		Position = UDim2.fromOffset(12, 14),
		BackgroundTransparency = 1,
		Image = iconId,
		ScaleType = Enum.ScaleType.Fit,
	}, button)
end
local function iconizeToggle(frame, iconId)
	if not frame or not iconId then return end
	local label = frame:FindFirstChildOfClass("TextLabel")
	if label then
		label.Position = UDim2.fromOffset(32, 0)
		label.Size = UDim2.new(1, -94, 1, 0)
	end
	make("ImageLabel", {
		Size = UDim2.fromOffset(14, 14),
		Position = UDim2.fromOffset(12, 15),
		BackgroundTransparency = 1,
		Image = iconId,
		ScaleType = Enum.ScaleType.Fit,
	}, frame)
end
local function copyLink(value)
	local fn = (typeof(setclipboard) == "function" and setclipboard)
		or (globalEnv and type(globalEnv.setclipboard) == "function" and globalEnv.setclipboard)
		or (getgenv and type(getgenv().setclipboard) == "function" and getgenv().setclipboard)
	if fn then
		local ok = pcall(fn, value)
		if ok then return true end
	end
	return false
end
local function draggable(handle, target, connections)
	local active = false
	local start, origin
	table.insert(connections, handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			active = true
			start = input.Position
			origin = target.Position
		end
	end))
	table.insert(connections, UserInputService.InputChanged:Connect(function(input)
		if not active then return end
		if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then return end
		local delta = input.Position - start
		target.Position = UDim2.new(origin.X.Scale, origin.X.Offset + delta.X, origin.Y.Scale, origin.Y.Offset + delta.Y)
	end))
	table.insert(connections, UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			active = false
		end
	end))
end
local Steal = {
	running = true,
	autoSteal = false,
	autoHatch = false,
	onlyWhenGuardAsleep = true,
	minBiome = 1,
	rarityFilter = "ALL",
	delay = 0.35,
	statusText = "Idle - Siap dijalankan",
}
local RARITY_OPTIONS = { "ALL", "DIVINE+", "SECRET+", "COSMIC+", "GLITCH/HUGE" }
local BIOME_PRESETS = { 1, 6, 9, 12, 13, 14 }
local rarityIndex = 1
local biomeIndex = 1
local activeWindow
local stealThread
local function setStealStatus(text, iconId)
	text = tostring(text)
	Steal.statusText = text
	if activeWindow and activeWindow.SetStatus then
		activeWindow:SetStatus(text, iconId)
	end
end
local function setButtonText(button, text)
	if not button then return end
	local label = button:FindFirstChildOfClass("TextLabel")
	if label then label.Text = tostring(text) end
end
local NestsFolder = Workspace:FindFirstChild("Nests")
local BasesFolder = Workspace:FindFirstChild("Bases")
local RemotesFolder = ReplicatedStorage:FindFirstChild("Remotes")
local function refreshFolders()
	NestsFolder = Workspace:FindFirstChild("Nests") or NestsFolder
	BasesFolder = Workspace:FindFirstChild("Bases") or BasesFolder
	RemotesFolder = ReplicatedStorage:FindFirstChild("Remotes") or RemotesFolder
end
local function getCharacterRoot()
	local character = player and player.Character
	if not character then return nil end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then return nil end
	return character:FindFirstChild("HumanoidRootPart")
end
local function getMyBase()
	refreshFolders()
	if not BasesFolder or not player then return nil end
	local baseIndex = player:GetAttribute("Base")
	if type(baseIndex) == "number" then
		local byName = BasesFolder:FindFirstChild("Base" .. tostring(baseIndex))
		if byName and byName:IsA("Model") then return byName end
	end
	for _, base in ipairs(BasesFolder:GetChildren()) do
		if base:IsA("Model") then
			if base:GetAttribute("Owner") == player.UserId or base:GetAttribute("OwnerName") == player.Name then
				return base
			end
		end
	end
	return nil
end
local function isCarryingEgg()
	if not player then return false end
	local carrying = player:GetAttribute("Carrying") or player:GetAttribute("CarryEgg")
	if type(carrying) == "string" and carrying ~= "" then return true end
	local character = player.Character
	if character then
		local charCarry = character:GetAttribute("CarryEgg") or character:GetAttribute("Carrying")
		if type(charCarry) == "string" and charCarry ~= "" then return true end
	end
	return false
end
local function triggerPrompt(prompt)
	if not prompt or not prompt.Enabled then return end
	local env = (getfenv and getfenv()) or _G
	local firePrompt = (env and env.fireproximityprompt) or (globalEnv and globalEnv.fireproximityprompt)
	if type(firePrompt) == "function" then
		pcall(firePrompt, prompt)
	else
		pcall(function()
			prompt:InputHoldBegin()
			task.wait(math.max(prompt.HoldDuration + 0.05, 0.1))
			prompt:InputHoldEnd()
		end)
	end
end
local function teleportTo(targetCF)
	local root = getCharacterRoot()
	if not root then return false end
	root.AssemblyLinearVelocity = Vector3.zero
	root.CFrame = targetCF
	return true
end
local function evaluateEggScore(objectText, rollStr, biome)
	local text = string.upper(tostring(objectText) .. " " .. tostring(rollStr))
	local isGlitchOrHuge = string.find(text, "GLITCH") ~= nil
		or string.find(text, "HUGE") ~= nil
		or string.find(text, "GIANT") ~= nil
		or string.find(text, "RAINBOW") ~= nil
		or string.find(text, "ETERNAL") ~= nil
	local isDivine = string.find(text, "DIVINE") ~= nil
	local isSecret = string.find(text, "SECRET") ~= nil
	local isCosmic = string.find(text, "COSMIC") ~= nil
	local isMythic = string.find(text, "MYTHIC") ~= nil
	if Steal.rarityFilter == "GLITCH/HUGE" and not isGlitchOrHuge then return false, 0 end
	if Steal.rarityFilter == "DIVINE+" and not (isDivine or isGlitchOrHuge) then return false, 0 end
	if Steal.rarityFilter == "SECRET+" and not (isSecret or isDivine or isGlitchOrHuge) then return false, 0 end
	if Steal.rarityFilter == "COSMIC+" and not (isCosmic or isSecret or isDivine or isGlitchOrHuge) then return false, 0 end
	local score = biome * 100
	if isGlitchOrHuge then score += 5000 end
	if isDivine then score += 3000 end
	if isSecret then score += 2000 end
	if isCosmic then score += 1000 end
	if isMythic then score += 500 end
	return true, score
end
local function findBestNestEgg()
	refreshFolders()
	if not NestsFolder then return nil, nil, "", 0 end
	local bestSpot, bestPrompt, bestDesc = nil, nil, ""
	local bestScore = -1
	for _, site in ipairs(NestsFolder:GetChildren()) do
		local biome = tonumber(site:GetAttribute("Biome")) or 1
		if biome >= Steal.minBiome then
			local guard = site:FindFirstChild("Guard")
			local guardState = "sleep"
			if guard then guardState = tostring(guard:GetAttribute("State") or "sleep") end
			local guardSafe = (not Steal.onlyWhenGuardAsleep) or guardState == "sleep"
			if guardSafe then
				for _, child in ipairs(site:GetChildren()) do
					if child:IsA("BasePart") and string.sub(child.Name, 1, 4) == "Spot" then
						local roll = tostring(child:GetAttribute("Roll") or "")
						local hasEggModel = child:FindFirstChild("Egg") ~= nil
						local grabPrompt = child:FindFirstChild("Grab")
						if grabPrompt and grabPrompt:IsA("ProximityPrompt") and grabPrompt.Enabled and (roll ~= "" or hasEggModel) then
							local passed, score = evaluateEggScore(grabPrompt.ObjectText, roll, biome)
							if passed and score > bestScore then
								bestScore = score
								bestSpot = child
								bestPrompt = grabPrompt
								bestDesc = string.format("%s [%s] (Site%d)", grabPrompt.ObjectText ~= "" and grabPrompt.ObjectText or "Egg", roll, biome)
							end
						end
					end
				end
			end
		end
	end
	return bestSpot, bestPrompt, bestDesc, bestScore
end
local function findEmptyBaseSlot(myBase)
	local slotsFolder = myBase:FindFirstChild("Slots")
	if not slotsFolder then return nil, nil end
	local bestSlot = nil
	local bestIndex = math.huge
	for _, slot in ipairs(slotsFolder:GetChildren()) do
		if slot:IsA("BasePart") then
			local locked = slot:GetAttribute("Locked")
			local kind = slot:GetAttribute("Kind")
			local index = tonumber(slot:GetAttribute("Index")) or 99
			if locked == false and (kind == nil or kind == "") and index < bestIndex then
				bestIndex = index
				bestSlot = slot
			end
		end
	end
	if bestSlot then return bestSlot, bestIndex end
	return nil, nil
end
local function deliverCarriedEgg()
	local myBase = getMyBase()
	if not myBase then
		setStealStatus("Base milikmu belum ditemukan!", ICON.warn)
		return false
	end
	local emptySlot, slotIndex = findEmptyBaseSlot(myBase)
	local placeRemote = RemotesFolder and RemotesFolder:FindFirstChild("PlaceEgg")
	local storeRemote = RemotesFolder and RemotesFolder:FindFirstChild("StoreEgg")
	if emptySlot and slotIndex then
		setStealStatus(string.format("Mengantar telur ke Base (%s)...", emptySlot.Name), ICON.box)
		teleportTo(emptySlot.CFrame + Vector3.new(0, 3.5, 0))
		task.wait(0.25)
		local slotPrompt = emptySlot:FindFirstChildWhichIsA("ProximityPrompt", true)
		if slotPrompt and slotPrompt.Enabled then
			triggerPrompt(slotPrompt)
		elseif placeRemote and placeRemote:IsA("RemoteFunction") then
			pcall(function() placeRemote:InvokeServer(slotIndex) end)
		end
		task.wait(0.25)
		if isCarryingEgg() and storeRemote and storeRemote:IsA("RemoteFunction") then
			pcall(function() storeRemote:InvokeServer() end)
		end
		return true
	end
	local pen = myBase:FindFirstChild("Pen") or myBase:FindFirstChild("Treadmill")
	if pen then teleportTo(pen:GetPivot() + Vector3.new(0, 4, 0)) end
	if storeRemote and storeRemote:IsA("RemoteFunction") then
		setStealStatus("Slot penuh, menyimpan ke StoredEggs...", ICON.inbox)
		pcall(function() storeRemote:InvokeServer() end)
	end
	task.wait(0.3)
	return true
end
local function hatchReadyEggsAtBase(manual)
	local myBase = getMyBase()
	if not myBase then return end
	local slotsFolder = myBase:FindFirstChild("Slots")
	if not slotsFolder then return end
	for _, slot in ipairs(slotsFolder:GetChildren()) do
		if not manual and (not Steal.running or not Steal.autoHatch) then break end
		if slot:IsA("BasePart") and slot:GetAttribute("Kind") == "egg" then
			local left = tonumber(slot:GetAttribute("Left")) or 0
			local hatchPrompt = slot:FindFirstChild("Hatch")
			if hatchPrompt and hatchPrompt:IsA("ProximityPrompt") and hatchPrompt.Enabled and left <= 0 then
				setStealStatus(string.format("Menetaskan %s di %s...", hatchPrompt.ObjectText, slot.Name), ICON.egg)
				teleportTo(slot.CFrame + Vector3.new(0, 3.5, 0))
				task.wait(0.2)
				triggerPrompt(hatchPrompt)
				task.wait(0.6)
			end
		end
	end
end
local function stealOnce()
	local spot, prompt, desc = findBestNestEgg()
	if not spot or not prompt then
		setStealStatus("Tidak ada telur yang cocok dengan filter saat ini.", ICON.search)
		return false
	end
	setStealStatus("Mencuri: " .. desc, ICON.bolt)
	if not teleportTo(spot.CFrame + Vector3.new(0, 3.2, 0)) then return false end
	task.wait(0.2)
	triggerPrompt(prompt)
	task.wait(0.65)
	if isCarryingEgg() then deliverCarriedEgg() end
	return true
end
local function automationStep()
	if not getCharacterRoot() then
		setStealStatus("Menunggu karakter muncul...", ICON.warn)
		return
	end
	if Steal.autoSteal then
		if isCarryingEgg() then
			deliverCarriedEgg()
		else
			stealOnce()
		end
	end
	if Steal.autoHatch and not isCarryingEgg() then
		hatchReadyEggsAtBase()
	end
end
local function startAutomation()
	if stealThread then return end
	Steal.running = true
	stealThread = task.spawn(function()
		while Steal.running do
			local ok, err = pcall(automationStep)
			if not ok then addLog("[AutoSteal] " .. tostring(err)) end
			task.wait(Steal.delay)
		end
		stealThread = nil
	end)
	setStealStatus("Automation berjalan.", ICON.play)
end
local function stopAutomation()
	Steal.running = false
	Steal.autoSteal = false
	Steal.autoHatch = false
	if stealThread then
		task.cancel(stealThread)
		stealThread = nil
	end
	setStealStatus("Automation dihentikan.", ICON.stop)
end
local TabMT = {}
TabMT.__index = TabMT

local function addCard(tab, height)
	local frame = make("Frame", {
		Size = UDim2.new(1, -4, 0, height),
		BackgroundColor3 = C.card,
		BorderSizePixel = 0,
		LayoutOrder = tab._order,
	}, tab.Frame)
	tab._order += 1
	round(frame, 9)
	local stroke = outline(frame, C.line, 1, 0.35)
	table.insert(tab.Window._strokes, stroke)
	table.insert(tab.Window._cards, frame)
	return frame
end

function TabMT:AddSection(title)
	local frame = make("Frame", {
		Size = UDim2.new(1, -4, 0, 26),
		BackgroundTransparency = 1,
		LayoutOrder = self._order,
	}, self.Frame)
	self._order += 1
	local label = make("TextLabel", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "-- " .. tostring(title) .. " --",
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		TextColor3 = C.blueSoft,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, frame)
	inset(label, 4)
	return frame
end

function TabMT:AddLabel(text, height)
	local frame = addCard(self, height or 36)
	local label = make("TextLabel", {
		Size = UDim2.new(1, -24, 1, 0),
		Position = UDim2.fromOffset(12, 0),
		BackgroundTransparency = 1,
		Text = tostring(text),
		Font = Enum.Font.Gotham,
		TextSize = 12,
		TextColor3 = C.text,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, frame)
	return label
end

function TabMT:AddButton(text, callback)
	local button = make("TextButton", {
		Size = UDim2.new(1, -4, 0, 42),
		BackgroundColor3 = C.card,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		LayoutOrder = self._order,
	}, self.Frame)
	self._order += 1
	round(button, 9)
	local stroke = outline(button, C.line, 1, 0.35)
	table.insert(self.Window._strokes, stroke)
	table.insert(self.Window._cards, button)

	make("Frame", {
		Size = UDim2.fromOffset(3, 20),
		Position = UDim2.fromOffset(0, 11),
		BackgroundColor3 = C.blue,
		BorderSizePixel = 0,
	}, button)
	make("TextLabel", {
		Size = UDim2.new(1, -30, 1, 0),
		Position = UDim2.fromOffset(14, 0),
		BackgroundTransparency = 1,
		Text = tostring(text),
		Font = Enum.Font.GothamSemibold,
		TextSize = 13,
		TextColor3 = C.text,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, button)

	hover(button, C.card, C.cardHover)
	button.MouseButton1Click:Connect(function()
		safeCall(callback)
	end)
	return button
end

function TabMT:AddToggle(text, default, callback)
	local frame = addCard(self, 44)
	make("TextLabel", {
		Size = UDim2.new(1, -70, 1, 0),
		Position = UDim2.fromOffset(12, 0),
		BackgroundTransparency = 1,
		Text = tostring(text),
		Font = Enum.Font.GothamMedium,
		TextSize = 13,
		TextColor3 = C.text,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, frame)

	local state = default == true
	local box = make("TextButton", {
		Size = UDim2.fromOffset(44, 24),
		Position = UDim2.new(1, -56, 0.5, -12),
		BackgroundColor3 = state and C.blue or C.bg,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
	}, frame)
	round(box, 12)
	local knob = make("Frame", {
		Size = UDim2.fromOffset(18, 18),
		Position = state and UDim2.fromOffset(23, 3) or UDim2.fromOffset(3, 3),
		BackgroundColor3 = state and Color3.new(1, 1, 1) or C.dim,
		BorderSizePixel = 0,
	}, box)
	round(knob, 9)

	box.MouseButton1Click:Connect(function()
		state = not state
		tween(box, { BackgroundColor3 = state and C.blue or C.bg })
		tween(knob, {
			Position = state and UDim2.fromOffset(23, 3) or UDim2.fromOffset(3, 3),
			BackgroundColor3 = state and Color3.new(1, 1, 1) or C.dim,
		})
		safeCall(callback, state)
	end)
	return frame
end

function TabMT:AddSlider(text, min, max, default, callback, decimals)
	min = min or 0
	max = max or 100
	decimals = decimals or 0

	local frame = addCard(self, 64)
	make("TextLabel", {
		Size = UDim2.new(1, -90, 0, 20),
		Position = UDim2.fromOffset(12, 7),
		BackgroundTransparency = 1,
		Text = tostring(text),
		Font = Enum.Font.GothamMedium,
		TextSize = 12,
		TextColor3 = C.text,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, frame)
	local valueLabel = make("TextLabel", {
		Size = UDim2.fromOffset(70, 20),
		Position = UDim2.new(1, -80, 0, 7),
		BackgroundTransparency = 1,
		Text = "",
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		TextColor3 = C.blueSoft,
		TextXAlignment = Enum.TextXAlignment.Right,
	}, frame)

	local track = make("Frame", {
		Size = UDim2.new(1, -28, 0, 6),
		Position = UDim2.fromOffset(14, 40),
		BackgroundColor3 = C.bg,
		BorderSizePixel = 0,
	}, frame)
	round(track, 3)
	local fill = make("Frame", {
		Size = UDim2.fromScale(0, 1),
		BackgroundColor3 = C.blue,
		BorderSizePixel = 0,
	}, track)
	local knob = make("Frame", {
		Size = UDim2.fromOffset(14, 14),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
	}, track)
	round(knob, 7)

	local function apply(value, notify)
		value = math.clamp(value, min, max)
		local ratio = (max > min) and ((value - min) / (max - min)) or 0
		fill.Size = UDim2.fromScale(ratio, 1)
		knob.Position = UDim2.fromScale(ratio, 0.5)
		valueLabel.Text = string.format("%." .. decimals .. "f", value)
		if notify then safeCall(callback, value) end
	end

	apply(default or min, false)

	local dragging = false
	local function update(input)
		local pos = track.AbsolutePosition.X
		local size = math.max(1, track.AbsoluteSize.X)
		local ratio = math.clamp((input.Position.X - pos) / size, 0, 1)
		apply(min + ratio * (max - min), true)
	end

	track.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			update(input)
		end
	end)
	table.insert(self.Window._connections, UserInputService.InputChanged:Connect(function(input)
		if not dragging then return end
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			update(input)
		end
	end))
	table.insert(self.Window._connections, UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end))
	return frame
end

function TabMT:AddTextBox(placeholder, callback)
	local frame = addCard(self, 56)
	local box = make("TextBox", {
		Size = UDim2.new(1, -24, 0, 36),
		Position = UDim2.fromOffset(12, 10),
		BackgroundColor3 = C.bg,
		BorderSizePixel = 0,
		Text = "",
		PlaceholderText = tostring(placeholder),
		PlaceholderColor3 = C.dim,
		TextColor3 = C.text,
		Font = Enum.Font.Gotham,
		TextSize = 13,
		ClearTextOnFocus = false,
	}, frame)
	round(box, 8)
	outline(box, C.line, 1, 0.35)
	box.FocusLost:Connect(function(enterPressed)
		if enterPressed then safeCall(callback, box.Text) end
	end)
	return box
end

function Tempete:CreateWindow(opts)
	opts = opts or {}
	local name = opts.Name or CONFIG.Name
	local version = opts.Version or CONFIG.Version
	local logoAsset = opts.Logo or CONFIG.LogoAsset
	local viewport = camera and camera.ViewportSize or Vector2.new(1920, 1080)
	local baseW = math.min(opts.Width or CONFIG.Width, viewport.X - 32)
	local baseH = math.min(opts.Height or CONFIG.Height, viewport.Y - 32)
	local baseSize = UDim2.fromOffset(math.floor(baseW), math.floor(baseH))

	local uiHost = playerGui
	pcall(function()
		local h
		if type(gethui) == "function" then
			h = gethui()
		elseif type(get_hui) == "function" then
			h = get_hui()
		elseif type(syn) == "table" and type(syn.protect_gui) == "function" then
			h = game:GetService("CoreGui")
		end
		if h then uiHost = h end
	end)

	local gui = make("ScreenGui", {
		Name = "ClipperHub_TempeteUI",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 2147483646,
	})
	pcall(function()
		if type(syn) == "table" and type(syn.protect_gui) == "function" then
			syn.protect_gui(gui)
		end
	end)
	pcall(function() gui.Parent = uiHost end)
	if gui.Parent ~= uiHost then
		uiHost = playerGui
		gui.Parent = uiHost
	end
	addLog("[ClipperHub] ScreenGui dibuat di " .. tostring(uiHost.Name))

	local main = make("Frame", {
		Name = "MainWindow",
		Size = baseSize,
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = C.bg,
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, gui)
	round(main, 14)
	local mainStroke = outline(main, C.blue, 1.5, 0.35)

	local topbar = make("Frame", {
		Name = "Topbar",
		Size = UDim2.new(1, 0, 0, 58),
		BackgroundColor3 = C.bgSoft,
		BorderSizePixel = 0,
	}, main)
	make("Frame", {
		Size = UDim2.new(1, 0, 0, 2),
		BackgroundColor3 = C.blue,
		BorderSizePixel = 0,
	}, topbar)

	local logoBox = make("Frame", {
		Name = "LogoBox",
		Size = UDim2.fromOffset(44, 44),
		Position = UDim2.fromOffset(8, 7),
		BackgroundColor3 = C.card,
		BorderSizePixel = 0,
	}, topbar)
	round(logoBox, 10)
	outline(logoBox, C.blue, 1, 0.3)
	local logo = make("ImageLabel", {
		Name = "Logo",
		Size = UDim2.fromOffset(32, 32),
		Position = UDim2.fromOffset(6, 6),
		BackgroundTransparency = 1,
		Image = logoAsset,
		ScaleType = Enum.ScaleType.Fit,
	}, logoBox)

	make("TextLabel", {
		Name = "Title",
		Size = UDim2.new(1, -170, 0, 24),
		Position = UDim2.fromOffset(62, 10),
		BackgroundTransparency = 1,
		Text = name,
		Font = Enum.Font.GothamBold,
		TextSize = 19,
		TextColor3 = C.text,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, topbar)
	make("TextLabel", {
		Name = "Subtitle",
		Size = UDim2.new(1, -170, 0, 18),
		Position = UDim2.fromOffset(63, 34),
		BackgroundTransparency = 1,
		Text = "Tempete UI  |  v" .. version,
		Font = Enum.Font.Gotham,
		TextSize = 11,
		TextColor3 = C.dim,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, topbar)

	local minBtn = make("TextButton", {
		Name = "Minimize",
		Size = UDim2.fromOffset(30, 30),
		Position = UDim2.new(1, -80, 0.5, -15),
		BackgroundColor3 = C.card,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "-",
		Font = Enum.Font.GothamBold,
		TextSize = 18,
		TextColor3 = C.text,
	}, topbar)
	round(minBtn, 8)
	local closeBtn = make("TextButton", {
		Name = "Close",
		Size = UDim2.fromOffset(30, 30),
		Position = UDim2.new(1, -44, 0.5, -15),
		BackgroundColor3 = C.card,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "x",
		Font = Enum.Font.GothamBold,
		TextSize = 16,
		TextColor3 = C.text,
	}, topbar)
	round(closeBtn, 8)
	hover(minBtn, C.card, C.blueDeep)
	hover(closeBtn, C.card, Color3.fromRGB(200, 45, 60))

	local body = make("Frame", {
		Name = "Body",
		Size = UDim2.new(1, 0, 1, -86),
		Position = UDim2.fromOffset(0, 58),
		BackgroundColor3 = C.bg,
		BorderSizePixel = 0,
	}, main)
	local sidebar = make("ScrollingFrame", {
		Name = "Sidebar",
		Size = UDim2.new(0, 158, 1, 0),
		BackgroundColor3 = C.bgSoft,
		BorderSizePixel = 0,
		CanvasSize = UDim2.fromScale(0, 0),
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarThickness = 4,
		ScrollBarImageColor3 = C.blue,
		ScrollBarImageTransparency = 0.3,
		HorizontalScrollBarInset = Enum.ScrollBarInset.None,
		VerticalScrollBarInset = Enum.ScrollBarInset.None,
		Selectable = false,
	}, body)
	local sidebarList = Instance.new("UIListLayout")
	sidebarList.FillDirection = Enum.FillDirection.Vertical
	sidebarList.SortOrder = Enum.SortOrder.LayoutOrder
	sidebarList.Padding = UDim.new(0, 8)
	sidebarList.Parent = sidebar
	local sidebarPad = Instance.new("UIPadding")
	sidebarPad.PaddingTop = UDim.new(0, 12)
	sidebarPad.PaddingLeft = UDim.new(0, 8)
	sidebarPad.PaddingRight = UDim.new(0, 8)
	sidebarPad.Parent = sidebar
	make("Frame", {
		Name = "Divider",
		Size = UDim2.fromOffset(2, math.floor(baseH) - 86),
		Position = UDim2.fromOffset(158, 0),
		BackgroundColor3 = C.line,
		BackgroundTransparency = 0.5,
		BorderSizePixel = 0,
	}, body)
	local content = make("ScrollingFrame", {
		Name = "Content",
		Size = UDim2.new(1, -160, 1, 0),
		Position = UDim2.fromOffset(160, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.fromScale(0, 0),
		ScrollBarThickness = 4,
		ScrollBarImageColor3 = C.blue,
		ScrollBarImageTransparency = 0.3,
		HorizontalScrollBarInset = Enum.ScrollBarInset.None,
		VerticalScrollBarInset = Enum.ScrollBarInset.None,
	}, body)

	local footer = make("Frame", {
		Name = "Footer",
		Size = UDim2.new(1, 0, 0, 28),
		Position = UDim2.new(0, 0, 1, -28),
		BackgroundColor3 = C.bgSoft,
		BorderSizePixel = 0,
	}, main)
	local statusLabel = make("TextLabel", {
		Name = "Status",
		Size = UDim2.new(1, -130, 1, 0),
		Position = UDim2.fromOffset(14, 0),
		BackgroundTransparency = 1,
		Text = "Siap. Ketuk logo ClipperHub untuk buka/tutup UI.",
		Font = Enum.Font.Gotham,
		TextSize = 11,
		TextColor3 = C.dim,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, footer)
	local keyHint = make("TextLabel", {
		Name = "KeyHint",
		Size = UDim2.fromOffset(110, 28),
		Position = UDim2.new(1, -120, 0, 0),
		BackgroundTransparency = 1,
		Text = "ClipperHub",
		Font = Enum.Font.GothamBold,
		TextSize = 10,
		TextColor3 = C.blueSoft,
		TextXAlignment = Enum.TextXAlignment.Right,
	}, footer)

	local toasts = make("Frame", {
		Name = "Toasts",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
	}, gui)

	local window = {
		Gui = gui, Main = main, Topbar = topbar, Body = body,
		Sidebar = sidebar, Content = content, Footer = footer,
		Logo = logo, StatusLabel = statusLabel,
		Tabs = {}, ActiveTab = nil, Visible = true, Minimized = false,
		Scale = 1, Rebinding = false,
		_surfaces = { main, topbar, body, sidebar, footer },
		_cards = {}, _strokes = { mainStroke }, _connections = {},
	}

	table.insert(window._connections, sidebarList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		sidebar.CanvasSize = UDim2.new(0, 0, 0,
			math.max(sidebar.AbsoluteWindowSize.Y, sidebarList.AbsoluteContentSize.Y + 24))
	end))
	table.insert(window._connections, content:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(function()
		if window.ActiveTab then
			content.CanvasSize = UDim2.new(0, 0, 0,
				math.max(content.AbsoluteWindowSize.Y, window.ActiveTab.Layout.AbsoluteContentSize.Y + 24))
		end
	end))

	function window:SetStatus(text)
		statusLabel.Text = tostring(text)
	end

	function window:Notify(message, duration)
		local index = #toasts:GetChildren()
		local y = 66 + index * 56
		local toast = make("Frame", {
			Size = UDim2.fromOffset(300, 48),
			Position = UDim2.new(1, -16, 1, -(y - 8)),
			AnchorPoint = Vector2.new(1, 0),
			BackgroundColor3 = C.panel,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
		}, toasts)
		round(toast, 10)
		outline(toast, C.blue, 1, 0.3)
		local bar = make("Frame", {
			Size = UDim2.fromOffset(4, 48),
			BackgroundColor3 = C.blue,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
		}, toast)
		local label = make("TextLabel", {
			Size = UDim2.new(1, -28, 1, 0),
			Position = UDim2.fromOffset(16, 0),
			BackgroundTransparency = 1,
			Text = tostring(message),
			Font = Enum.Font.GothamMedium,
			TextSize = 13,
			TextColor3 = C.text,
			TextTransparency = 1,
			TextWrapped = true,
		}, toast)
		tween(toast, { BackgroundTransparency = 0, Position = UDim2.new(1, -16, 1, -y) }, 0.2)
		tween(bar, { BackgroundTransparency = 0 }, 0.2)
		tween(label, { TextTransparency = 0 }, 0.2)
		task.delay(duration or Tempete.Settings.NotifyDuration, function()
			if toast.Parent ~= toasts then return end
			tween(toast, { BackgroundTransparency = 1, Position = UDim2.new(1, -16, 1, -(y - 16)) }, 0.25)
			tween(bar, { BackgroundTransparency = 1 }, 0.25)
			tween(label, { TextTransparency = 1 }, 0.25)
			task.wait(0.3)
			toast:Destroy()
		end)
	end

	function window:Toggle(force)
		if force == true then
			window.Visible = true
		elseif force == false then
			window.Visible = false
		else
			window.Visible = not window.Visible
		end
		if window.Visible and window.Minimized then
			window:Minimize(false)
		end
		main.Visible = window.Visible
	end

	function window:Minimize(force)
		if force == nil then
			window.Minimized = not window.Minimized
		else
			window.Minimized = force == true
		end
		body.Visible = true
		footer.Visible = true
		minBtn.Text = "-"
		main.Visible = not window.Minimized and window.Visible
	end

	function window:SetScale(scale)
		window.Scale = math.clamp(scale, 0.6, 1.25)
		main.Size = UDim2.fromOffset(math.floor(baseW * window.Scale), math.floor(baseH * window.Scale))
		for _, tab in ipairs(window.Tabs) do
			window:RefreshCanvas(tab)
		end
	end

	function window:GetTab(tabName)
		for _, tab in ipairs(window.Tabs) do
			if tab.Name == tabName then
				return tab
			end
		end
		return nil
	end

	function window:RefreshCanvas(tab)
		if not tab then return end
		task.defer(function()
			if window._destroyed or window.ActiveTab ~= tab then return end
			local height = tab.Layout.AbsoluteContentSize.Y + 24
			content.CanvasSize = UDim2.new(0, 0, 0, math.max(content.AbsoluteWindowSize.Y, height))
		end)
	end

	function window:RefreshSidebar()
		sidebar.CanvasSize = UDim2.new(0, 0, 0,
			math.max(sidebar.AbsoluteWindowSize.Y, sidebarList.AbsoluteContentSize.Y + 24))
	end

	function window:SelectTab(tab)
		if not tab then return end
		window.ActiveTab = tab
		content.CanvasPosition = Vector2.new(0, 0)
		for _, other in ipairs(window.Tabs) do
			local active = other == tab
			other.Active = active
			other.Frame.Visible = active
			other.Button.BackgroundColor3 = active and C.blueDeep or C.card
			other.Label.TextColor3 = active and C.text or C.dim
			if other.Icon then
				other.Icon.ImageColor3 = active and C.text or C.dim
			end
			other.Accent.Visible = active
		end
		window:RefreshCanvas(tab)
		window:SetStatus("Tab: " .. tab.Name)
	end

	function window:SetTransparency(alpha)
		alpha = math.clamp(alpha, 0, 1)
		for _, inst in ipairs(window._surfaces) do
			inst.BackgroundTransparency = alpha
		end
		for _, inst in ipairs(window._cards) do
			inst.BackgroundTransparency = alpha
		end
	end

	function window:SetBorder(on)
		for _, stroke in ipairs(window._strokes) do
			stroke.Transparency = on and 0.35 or 1
		end
	end

	function window:SetDarkMode(on)
		main.BackgroundColor3 = on and C.bg or Color3.fromRGB(16, 22, 38)
		topbar.BackgroundColor3 = on and C.bgSoft or Color3.fromRGB(22, 30, 50)
		body.BackgroundColor3 = on and C.bg or Color3.fromRGB(16, 22, 38)
		sidebar.BackgroundColor3 = on and C.bgSoft or Color3.fromRGB(22, 30, 50)
		footer.BackgroundColor3 = on and C.bgSoft or Color3.fromRGB(22, 30, 50)
	end

	function window:AddTab(tabName, icon)
		local tab = { Name = tabName, Window = window, _order = 0 }

		local button = make("TextButton", {
			Name = "Tab_" .. tabName,
			Size = UDim2.new(1, -16, 0, 40),
			BackgroundColor3 = C.card,
			BorderSizePixel = 0,
			AutoButtonColor = false,
			Text = "",
			LayoutOrder = #window.Tabs + 1,
		}, sidebar)
		round(button, 8)
		local tabStroke = outline(button, C.line, 1, 0.35)
		local accent = make("Frame", {
			Size = UDim2.fromOffset(3, 22),
			Position = UDim2.fromOffset(0, 9),
			BackgroundColor3 = C.blue,
			BorderSizePixel = 0,
			Visible = false,
		}, button)
		local iconImage
		if icon then
			iconImage = make("ImageLabel", {
				Name = "Icon",
				Size = UDim2.fromOffset(18, 18),
				Position = UDim2.fromOffset(10, 11),
				BackgroundTransparency = 1,
				Image = icon,
				ImageColor3 = C.dim,
				ScaleType = Enum.ScaleType.Fit,
			}, button)
		end
		local label = make("TextLabel", {
			Size = UDim2.new(1, iconImage and -44 or -30, 1, 0),
			Position = UDim2.fromOffset(iconImage and 36 or 14, 0),
			BackgroundTransparency = 1,
			Text = tabName,
			Font = Enum.Font.GothamSemibold,
			TextSize = 13,
			TextColor3 = C.dim,
			TextXAlignment = Enum.TextXAlignment.Left,
		}, button)
		hover(button, C.card, C.cardHover, function() return window.ActiveTab == tab end)

		local frame = make("Frame", {
			Name = "Page_" .. tabName,
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Visible = false,
		}, content)
		local layout = stack(frame, 10)
		inset(frame, 10)

		tab.Button = button
		tab.Accent = accent
		tab.Icon = iconImage
		tab.Label = label
		tab.Frame = frame
		tab.Layout = layout

		layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
			if window.ActiveTab == tab then
				window:RefreshCanvas(tab)
			end
		end)
		button.MouseButton1Click:Connect(function()
			window:SelectTab(tab)
		end)
		pcall(function()
			button.TouchTap:Connect(function()
				window:SelectTab(tab)
			end)
		end)

		table.insert(window.Tabs, tab)
		table.insert(window._cards, button)
		table.insert(window._strokes, tabStroke)
		window:RefreshSidebar()
		if #window.Tabs == 1 then
			window:SelectTab(tab)
		end
		return setmetatable(tab, TabMT)
	end

	function window:Destroy()
		if window._destroyed then return end
		window._destroyed = true
		for _, connection in ipairs(window._connections) do
			connection:Disconnect()
		end
		gui:Destroy()
		floatGui:Destroy()
	end

	draggable(topbar, main, window._connections)

	local floatGui = make("ScreenGui", {
		Name = "ClipperHub_Float",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 2147483647,
	})
	pcall(function()
		if type(syn) == "table" and type(syn.protect_gui) == "function" then
			syn.protect_gui(floatGui)
		end
	end)
	pcall(function() floatGui.Parent = uiHost end)
	if floatGui.Parent ~= uiHost then
		floatGui.Parent = playerGui
	end

	local floatBtn = make("ImageButton", {
		Name = "FloatToggle",
		Size = UDim2.fromOffset(52, 52),
		Position = UDim2.fromOffset(12, 130),
		BackgroundColor3 = C.card,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Image = CONFIG.LogoAsset,
		ImageColor3 = Color3.new(1, 1, 1),
		ScaleType = Enum.ScaleType.Fit,
	}, floatGui)
	round(floatBtn, 15)
	outline(floatBtn, C.blue, 1.5, 0.25)
	floatBtn.MouseButton1Click:Connect(function()
		window:Toggle()
	end)
	draggable(floatBtn, floatBtn, window._connections)

	task.spawn(function()
		while not window._destroyed do
			task.wait(1)
			if gui.Parent ~= uiHost then
				pcall(function() gui.Parent = uiHost end)
			end
			if floatGui.Parent ~= uiHost then
				pcall(function() floatGui.Parent = uiHost end)
			end
			if floatBtn.Parent ~= floatGui then
				pcall(function() floatBtn.Parent = floatGui end)
			end
			gui.DisplayOrder = 2147483646
			floatGui.DisplayOrder = 2147483647
			gui.Enabled = true
			floatGui.Enabled = true
		end
	end)

	minBtn.MouseButton1Click:Connect(function()
		window:Minimize()
	end)
	closeBtn.MouseButton1Click:Connect(function()
		window:Toggle(false)
	end)

	table.insert(window._connections, UserInputService.InputBegan:Connect(function(input, processed)
		if processed then return end
		if input.KeyCode == CONFIG.ToggleKey then
			window:Toggle()
		end
	end))

	local LINKS = {
		YouTube = "https://m.youtube.com/@lang-clipper",
		Discord = "https://discord.gg/4MnFZNzvk",
	}

	local function copyCommunityLink(url, name)
		if type(setclipboard) == "function" then
			setclipboard(url)
			window:Notify(name .. " disalin ke clipboard.", 2)
		else
			window:Notify("setclipboard tidak tersedia di executor ini.", 2)
		end
	end

	local home = window:AddTab("Home", ICON.home)
	home:AddSection("Selamat datang")
	home:AddLabel("ClipperHub - UI. Tema hitam dan biru, logo dari asset ID 102269948329032.")
	home:AddLabel("Gunakan sidebar untuk berpindah ke fitur. Status terkini ada di footer jendela.")
	home:AddLabel("Geser bagian atas jendela untuk memindahkan UI. Ketuk logo ClipperHub di sisi kiri untuk buka/tutup.")
	home:AddSection("Komunitas")
	home:AddLabel("Gabung Discord & subscribe YouTube. Ketuk tombol untuk menyalin link.")
	local dcBtn = home:AddButton("Discord - discord.gg/UvuVaZ4kc", function()
		local link = "https://discord.gg/UvuVaZ4kc"
		local ok = copyLink(link)
		window:SetStatus(ok and "Link Discord disalin ke clipboard." or "Discord: " .. link, ICON.link)
		window:Notify(ok and "Link Discord disalin." or link, 4)
	end)
	iconizeButton(dcBtn, ICON.link)
	local ytBtn = home:AddButton("YouTube - @lang-clipper", function()
		local link = "https://m.youtube.com/@lang-clipper"
		local ok = copyLink(link)
		window:SetStatus(ok and "Link YouTube disalin ke clipboard." or "YouTube: " .. link, ICON.link)
		window:Notify(ok and "Link YouTube disalin." or link, 4)
	end)
	iconizeButton(ytBtn, ICON.link)
	home:AddLabel("DC: https://discord.gg/UvuVaZ4kc")
	home:AddLabel("YT: https://m.youtube.com/@lang-clipper")
	local stealTab = window:AddTab("Auto Steal", ICON.bolt)
	stealTab:AddSection("Nyuri & antar telur")
	local autoStealToggle = stealTab:AddToggle("Auto Steal & Deliver", false, function(on)
		Steal.autoSteal = on
		setStealStatus(on and "Auto Steal & Deliver: ON" or "Auto Steal & Deliver: OFF", ICON.bolt)
		window:Notify(on and "Auto steal aktif." or "Auto steal dimatikan.", 2)
	end)
	iconizeToggle(autoStealToggle, ICON.bolt)
	local safeToggle = stealTab:AddToggle("Safe Mode (Guard Sleep Only)", true, function(on)
		Steal.onlyWhenGuardAsleep = on
		window:SetStatus("Safe Mode: " .. (on and "ON" or "OFF"), ICON.shield)
	end)
	iconizeToggle(safeToggle, ICON.shield)
	local rarityBtn
	rarityBtn = stealTab:AddButton("Filter Rarity: ALL", function()
		rarityIndex = (rarityIndex % #RARITY_OPTIONS) + 1
		Steal.rarityFilter = RARITY_OPTIONS[rarityIndex]
		setButtonText(rarityBtn, "Filter Rarity: " .. Steal.rarityFilter)
		window:Notify("Filter: " .. Steal.rarityFilter, 1.5)
	end)
	iconizeButton(rarityBtn, ICON.gem)
	local biomeBtn
	biomeBtn = stealTab:AddButton("Min Biome: Site 1+", function()
		biomeIndex = (biomeIndex % #BIOME_PRESETS) + 1
		Steal.minBiome = BIOME_PRESETS[biomeIndex]
		setButtonText(biomeBtn, string.format("Min Biome: Site %d+", Steal.minBiome))
	end)
	iconizeButton(biomeBtn, ICON.map)
	local hatchToggle = stealTab:AddToggle("Auto Hatch telur siap di Base", false, function(on)
		Steal.autoHatch = on
		setStealStatus(on and "Auto Hatch: ON" or "Auto Hatch: OFF", ICON.egg)
	end)
	iconizeToggle(hatchToggle, ICON.egg)
	stealTab:AddSlider("Jeda Loop (detik)", 0.1, 1.5, 0.35, function(value)
		Steal.delay = value
	end, 2)
	stealTab:AddSection("Aksi manual")
	local stealNowBtn = stealTab:AddButton("Curi 1 telur sekarang", function()
		task.spawn(stealOnce)
	end)
	iconizeButton(stealNowBtn, ICON.bolt)
	local deliverBtn = stealTab:AddButton("Antar telur yang dibawa", function()
		task.spawn(function()
			if isCarryingEgg() then
				deliverCarriedEgg()
			else
				setStealStatus("Kamu tidak sedang membawa telur.", ICON.warn)
			end
		end)
	end)
	iconizeButton(deliverBtn, ICON.box)
	local hatchBtn = stealTab:AddButton("Tetas telur siap di Base", function()
		task.spawn(function() hatchReadyEggsAtBase(true) end)
	end)
	iconizeButton(hatchBtn, ICON.egg)
	local stopBtn = stealTab:AddButton("Stop Automation", function()
		stopAutomation()
		window:Notify("Automation dihentikan.", 2)
	end)
	iconizeButton(stopBtn, ICON.stop)
	local startBtn = stealTab:AddButton("Mulai Ulang Automation", function()
		startAutomation()
		window:Notify("Automation berjalan lagi.", 2)
	end)
	iconizeButton(startBtn, ICON.play)
	stealTab:AddLabel("ClipperHub v" .. CONFIG.Version .. " | Auto Steal dari StealAnEggEntity | Status di footer.")
	local settings = window:AddTab("Pengaturan", ICON.gear)
	settings:AddSection("Tampilan")
	settings:AddSlider("Ukuran UI", 0.7, 1.2, 1, function(value)
		window:SetScale(value)
	end, 2)
	settings:AddSlider("Transparansi Panel", 0, 0.6, 0, function(value)
		window:SetTransparency(value)
	end, 2)
	settings:AddToggle("Efek Animasi", true, function(on)
		Tempete.Settings.Animate = on
	end)
	settings:AddSlider("Durasi Animasi", 0.05, 0.5, 0.18, function(value)
		Tempete.Settings.Duration = value
	end, 2)
	settings:AddSection("Kontrol")
	settings:AddButton("Tampilkan / Sembunyikan UI", function()
		window:Toggle()
	end)
	settings:AddLabel("Logo melayang di sisi kiri dipakai untuk buka/tutup tanpa keyboard.")
	settings:AddButton("Kembalikan Posisi", function()
		main.Position = UDim2.fromScale(0.5, 0.5)
		window:Notify("Posisi UI dikembalikan ke tengah.")
	end)
	settings:AddButton("Kecilkan / Besarkan", function()
		window:Minimize()
	end)
	settings:AddButton("Sembunyikan UI", function()
		window:Toggle(false)
	end)
	local visual = window:AddTab("Visual", ICON.palette)
	visual:AddSection("Tampilan")
	visual:AddToggle("Border Biru", true, function(on)
		window:SetBorder(on)
	end)
	visual:AddToggle("Mode Gelap", true, function(on)
		window:SetDarkMode(on)
	end)
	visual:AddToggle("Efek Hover", true, function(on)
		Tempete.Settings.Hover = on
	end)
	visual:AddSlider("Transparansi Panel", 0, 0.6, 0, function(value)
		window:SetTransparency(value)
	end, 2)
	local others = window:AddTab("Lainnya", ICON.dots)
	others:AddSection("Kontrol tambahan")
	others:AddButton("Tes Notifikasi", function()
		window:Notify("Halo dari ClipperHub!", 2.5)
	end)
	others:AddButton("Tampilkan / Sembunyikan UI", function()
		window:Toggle()
	end)
	others:AddButton("Kecilkan / Besarkan", function()
		window:Minimize()
	end)
	others:AddTextBox("Ketik sesuatu lalu Enter", function(text)
		window:Notify("Input: " .. text, 2)
	end)
	others:AddLabel("Fitur utama ada di tab Auto Steal. Tab ini berisi kontrol UI tambahan.")
	window:SelectTab(home)
	addLog("[ClipperHub] " .. tostring(#window.Tabs) .. " tab selesai dibuat")
	return window
end
pcall(function()
	local old = getgenv and getgenv().ClipperHubWindow
	if old then
		old:Destroy()
	end
	for _, gui in ipairs(playerGui:GetChildren()) do
		if gui.Name == "ClipperHub_UI" or gui.Name == "ClipperHub_TempeteUI" or gui.Name == "ClipperHub_Error" then
			gui:Destroy()
		end
	end
end)
local created = Tempete:CreateWindow()
activeWindow = created
pcall(function()
	if getgenv then
		getgenv().ClipperHub = Tempete
		getgenv().ClipperHubWindow = created
	end
	globalEnv[STEAL_CONTROL_KEY] = { stop = stopAutomation }
end)
startAutomation()
addLog("[ClipperHub] UI + AutoSteal siap dalam " .. tostring(math.floor((os.clock() - startedAt) * 1000)) .. " ms")
return created
end)
if not loaded then
	local message = "[ClipperHub] ERROR: " .. tostring(loadError)
	addLog(message)
	if debugFrame then debugFrame.Visible = true end
	pcall(function()
		local plr = game:GetService("Players").LocalPlayer
		local pg = plr and plr:FindFirstChild("PlayerGui")
		if not pg then return end
		local g = Instance.new("ScreenGui")
		g.Name = "ClipperHub_Error"
		g.IgnoreGuiInset = true
		g.Parent = pg
		local f = Instance.new("Frame", g)
		f.Size = UDim2.fromOffset(440, 140)
		f.Position = UDim2.fromScale(0.5, 0.5)
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.BackgroundColor3 = Color3.fromRGB(35, 12, 18)
		local t = Instance.new("TextLabel", f)
		t.Size = UDim2.new(1, -20, 1, -20)
		t.Position = UDim2.fromOffset(10, 10)
		t.BackgroundTransparency = 1
		t.Text = message
		t.TextColor3 = Color3.fromRGB(255, 220, 220)
		t.TextWrapped = true
		t.Font = Enum.Font.Code
		t.TextSize = 13
		task.delay(15, function()
			g:Destroy()
		end)
	end)
end
