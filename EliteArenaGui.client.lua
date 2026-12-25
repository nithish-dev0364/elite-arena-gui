--[[
	ELITE ARENA - Admin GUI for YOUR OWN Roblox game
	==================================================
	Install: Roblox Studio -> StarterGui -> insert a LocalScript
	         -> delete the default code -> paste this whole file.

	This is normal game development code. It only works inside a
	game you own / have permission to edit in Studio. It does NOT
	work in other people's games, and it uses no executor functions.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TeleportService = game:GetService("TeleportService")
local TextChatService = game:GetService("TextChatService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local camera = workspace.CurrentCamera

------------------------------------------------------------
-- Small helpers
------------------------------------------------------------

local function getCharacter()
	local character = player.Character
	if not character then return nil, nil, nil end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local root = character:FindFirstChild("HumanoidRootPart")
	return character, humanoid, root
end

local function corner(parent, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius or 12)
	c.Parent = parent
	return c
end

local function stroke(parent, transparency)
	local s = Instance.new("UIStroke")
	s.Color = Color3.fromRGB(255, 255, 255)
	s.Transparency = transparency or 0.75
	s.Thickness = 1
	s.Parent = parent
	return s
end

local GLASS = Color3.fromRGB(28, 28, 34)      -- dark glass
local GLASS_LIGHT = Color3.fromRGB(255, 255, 255)
local ACCENT = Color3.fromRGB(10, 132, 255)   -- iOS blue
local GREEN = Color3.fromRGB(48, 209, 88)     -- iOS green
local TEXT = Color3.fromRGB(255, 255, 255)
local TEXT_DIM = Color3.fromRGB(200, 200, 210)

local function makeLabel(parent, text, size, bold)
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham
	label.Text = text
	label.TextColor3 = TEXT
	label.TextSize = size or 14
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = parent
	return label
end

local function makeButton(parent, text, color)
	local button = Instance.new("TextButton")
	button.BackgroundColor3 = color or GLASS_LIGHT
	button.BackgroundTransparency = color and 0.15 or 0.88
	button.Font = Enum.Font.GothamSemibold
	button.Text = text
	button.TextColor3 = TEXT
	button.TextSize = 14
	button.AutoButtonColor = true
	button.Parent = parent
	corner(button, 10)
	stroke(button, 0.8)
	return button
end

local function makeTextBox(parent, placeholder)
	local box = Instance.new("TextBox")
	box.BackgroundColor3 = GLASS_LIGHT
	box.BackgroundTransparency = 0.9
	box.Font = Enum.Font.Gotham
	box.PlaceholderText = placeholder
	box.PlaceholderColor3 = TEXT_DIM
	box.Text = ""
	box.TextColor3 = TEXT
	box.TextSize = 14
	box.ClearTextOnFocus = false
	box.Parent = parent
	corner(box, 10)
	stroke(box, 0.8)
	return box
end

------------------------------------------------------------
-- Main window (frosted glass style)
------------------------------------------------------------

local gui = Instance.new("ScreenGui")
gui.Name = "EliteArenaGui"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.fromOffset(400, 520)
main.Position = UDim2.new(0.5, -200, 0.5, -260)
main.BackgroundColor3 = GLASS
main.BackgroundTransparency = 0.25 -- see-through glass
main.BorderSizePixel = 0
main.Active = true
main.Parent = gui
corner(main, 18)
stroke(main, 0.65)

-- Title bar (drag with this)
local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1, 0, 0, 44)
titleBar.BackgroundTransparency = 1
titleBar.Parent = main

local title = makeLabel(titleBar, "  ELITE ARENA", 18, true)
title.Size = UDim2.new(1, -90, 1, 0)

local minimizeBtn = makeButton(titleBar, "-", nil)
minimizeBtn.Size = UDim2.fromOffset(34, 30)
minimizeBtn.Position = UDim2.new(1, -82, 0, 7)

local closeBtn = makeButton(titleBar, "X", nil)
closeBtn.Size = UDim2.fromOffset(34, 30)
closeBtn.Position = UDim2.new(1, -42, 0, 7)

-- Small reopen button shown after close/minimize
local openBtn = makeButton(gui, "ELITE", ACCENT)
openBtn.Size = UDim2.fromOffset(76, 36)
openBtn.Position = UDim2.new(1, -88, 0, 12)
openBtn.Visible = false

local body = Instance.new("Frame")
body.Name = "Body"
body.Size = UDim2.new(1, 0, 1, -44)
body.Position = UDim2.fromOffset(0, 44)
body.BackgroundTransparency = 1
body.Parent = main

local minimized = false
minimizeBtn.MouseButton1Click:Connect(function()
	minimized = not minimized
	body.Visible = not minimized
	main.Size = minimized and UDim2.fromOffset(400, 44) or UDim2.fromOffset(400, 520)
end)

closeBtn.MouseButton1Click:Connect(function()
	main.Visible = false
	openBtn.Visible = true
end)

openBtn.MouseButton1Click:Connect(function()
	main.Visible = true
	openBtn.Visible = false
end)

-- Dragging
do
	local dragging, dragStart, frameStart = false, nil, nil
	titleBar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			frameStart = main.Position
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - dragStart
			main.Position = UDim2.new(
				frameStart.X.Scale, frameStart.X.Offset + delta.X,
				frameStart.Y.Scale, frameStart.Y.Offset + delta.Y)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
end

------------------------------------------------------------
-- Tabs + pages
------------------------------------------------------------

local tabBar = Instance.new("Frame")
tabBar.Size = UDim2.new(1, -16, 0, 36)
tabBar.Position = UDim2.fromOffset(8, 4)
tabBar.BackgroundColor3 = GLASS_LIGHT
tabBar.BackgroundTransparency = 0.92
tabBar.Parent = body
corner(tabBar, 12)

local pages = {}
local tabButtons = {}
local tabNames = { "Movement", "Teleport", "Chat", "Logs" }

local function showPage(name)
	for pageName, page in pairs(pages) do
		page.Visible = (pageName == name)
	end
	for tabName, button in pairs(tabButtons) do
		button.BackgroundColor3 = (tabName == name) and ACCENT or GLASS_LIGHT
		button.BackgroundTransparency = (tabName == name) and 0.1 or 1
	end
end

for i, name in ipairs(tabNames) do
	local button = makeButton(tabBar, name, nil)
	button.Size = UDim2.new(0.25, -4, 1, -6)
	button.Position = UDim2.new((i - 1) * 0.25, 2, 0, 3)
	button.BackgroundTransparency = 1
	tabButtons[name] = button
	button.MouseButton1Click:Connect(function() showPage(name) end)

	local page = Instance.new("ScrollingFrame")
	page.Name = name .. "Page"
	page.Size = UDim2.new(1, -16, 1, -52)
	page.Position = UDim2.fromOffset(8, 48)
	page.BackgroundTransparency = 1
	page.BorderSizePixel = 0
	page.ScrollBarThickness = 4
	page.CanvasSize = UDim2.new(0, 0, 0, 0)
	page.AutomaticCanvasSize = Enum.AutomaticSize.Y
	page.Visible = false
	page.Parent = body

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 8)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = page

	pages[name] = page
end

-- One row inside a page
local function makeRow(page, height)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -6, 0, height or 40)
	row.BackgroundColor3 = GLASS_LIGHT
	row.BackgroundTransparency = 0.93
	row.BorderSizePixel = 0
	row.Parent = page
	corner(row, 12)
	return row
end

-- iOS-style toggle row. Returns a function to read its state.
local function makeToggle(page, labelText, defaultOn, onChanged)
	local row = makeRow(page, 44)
	local label = makeLabel(row, "  " .. labelText, 15)
	label.Size = UDim2.new(1, -80, 1, 0)

	local switch = Instance.new("TextButton")
	switch.Size = UDim2.fromOffset(52, 30)
	switch.Position = UDim2.new(1, -62, 0.5, -15)
	switch.Text = ""
	switch.AutoButtonColor = false
	switch.Parent = row
	corner(switch, 15)

	local knob = Instance.new("Frame")
	knob.Size = UDim2.fromOffset(26, 26)
	knob.BackgroundColor3 = TEXT
	knob.BorderSizePixel = 0
	knob.Parent = switch
	corner(knob, 13)

	local state = defaultOn == true
	local function refresh()
		switch.BackgroundColor3 = state and GREEN or Color3.fromRGB(90, 90, 100)
		switch.BackgroundTransparency = state and 0 or 0.4
		knob.Position = state and UDim2.fromOffset(24, 2) or UDim2.fromOffset(2, 2)
	end
	refresh()

	switch.MouseButton1Click:Connect(function()
		state = not state
		refresh()
		if onChanged then onChanged(state) end
	end)

	return function() return state end
end

-- Slider row (drag the bar). onChanged(value) fires while dragging.
local function makeSlider(page, labelText, minValue, maxValue, defaultValue, onChanged)
	local row = makeRow(page, 56)
	local label = makeLabel(row, "  " .. labelText, 15)
	label.Size = UDim2.new(1, -70, 0, 24)

	local valueLabel = makeLabel(row, tostring(defaultValue), 15, true)
	valueLabel.Size = UDim2.fromOffset(56, 24)
	valueLabel.Position = UDim2.new(1, -62, 0, 0)
	valueLabel.TextXAlignment = Enum.TextXAlignment.Right

	local track = Instance.new("Frame")
	track.Size = UDim2.new(1, -24, 0, 8)
	track.Position = UDim2.fromOffset(12, 36)
	track.BackgroundColor3 = GLASS_LIGHT
	track.BackgroundTransparency = 0.8
	track.BorderSizePixel = 0
	track.Parent = row
	corner(track, 4)

	local fill = Instance.new("Frame")
	fill.BackgroundColor3 = ACCENT
	fill.BorderSizePixel = 0
	fill.Parent = track
	corner(fill, 4)

	local value = defaultValue
	local function setFromAlpha(alpha)
		alpha = math.clamp(alpha, 0, 1)
		value = math.floor(minValue + (maxValue - minValue) * alpha + 0.5)
		fill.Size = UDim2.new(alpha, 0, 1, 0)
		valueLabel.Text = tostring(value)
		if onChanged then onChanged(value) end
	end
	setFromAlpha((defaultValue - minValue) / (maxValue - minValue))

	local sliding = false
	track.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			sliding = true
			setFromAlpha((input.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X)
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch) then
			setFromAlpha((input.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X)
		end
	end)
	UserInputService.InputEnded:Connect(function()
		sliding = false
	end)

	return function() return value end
end

local function toast(text)
	local note = Instance.new("TextLabel")
	note.Size = UDim2.fromOffset(300, 40)
	note.Position = UDim2.new(0.5, -150, 0, 60)
	note.BackgroundColor3 = GLASS
	note.BackgroundTransparency = 0.2
	note.Font = Enum.Font.GothamSemibold
	note.Text = text
	note.TextColor3 = TEXT
	note.TextSize = 14
	note.Parent = gui
	corner(note, 12)
	stroke(note, 0.7)
	task.delay(2.2, function() note:Destroy() end)
end

------------------------------------------------------------
-- MOVEMENT
------------------------------------------------------------

local movementPage = pages.Movement
local state = {
	fly = false, noclip = false, infJump = false,
	float = false, wallWalk = false,
	flySpeed = 50,
}

local flyVelocity, flyGyro
local function stopFly()
	if flyVelocity then flyVelocity:Destroy() flyVelocity = nil end
	if flyGyro then flyGyro:Destroy() flyGyro = nil end
	local _, humanoid = getCharacter()
	if humanoid then humanoid.PlatformStand = false end
end

local function startFly()
	local _, humanoid, root = getCharacter()
	if not humanoid or not root then return end
	stopFly()
	humanoid.PlatformStand = true
	flyVelocity = Instance.new("BodyVelocity")
	flyVelocity.MaxForce = Vector3.new(1e6, 1e6, 1e6)
	flyVelocity.Velocity = Vector3.zero
	flyVelocity.Parent = root
	flyGyro = Instance.new("BodyGyro")
	flyGyro.MaxTorque = Vector3.new(1e6, 1e6, 1e6)
	flyGyro.P = 1e5
	flyGyro.CFrame = root.CFrame
	flyGyro.Parent = root
end

-- Fly loop: WASD / joystick move where the camera looks,
-- Space = up, Left Ctrl = down.
RunService.RenderStepped:Connect(function()
	if not state.fly then return end
	local _, humanoid, root = getCharacter()
	if not humanoid or not root then return end
	if not flyVelocity or not flyVelocity.Parent then startFly() end
	if not flyVelocity then return end

	local move = humanoid.MoveDirection -- works for WASD and joystick
	local velocity = Vector3.zero
	if move.Magnitude > 0 then
		-- Turn the flat move direction to face where the camera faces
		local camLook = camera.CFrame.LookVector
		local flat = Vector3.new(camLook.X, 0, camLook.Z)
		if flat.Magnitude > 0 then
			local angle = math.atan2(-flat.X, -flat.Z)
			local rotated = CFrame.Angles(0, angle, 0) * move
			velocity = rotated * state.flySpeed
			-- Add a little up/down from the camera pitch when moving forward
			velocity += Vector3.new(0, camLook.Y, 0) * state.flySpeed * 0.6
		end
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
		velocity += Vector3.new(0, state.flySpeed, 0)
	end
	if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
		velocity -= Vector3.new(0, state.flySpeed, 0)
	end
	flyVelocity.Velocity = velocity
	if flyGyro then
		flyGyro.CFrame = CFrame.lookAt(root.Position, root.Position + camera.CFrame.LookVector)
	end
end)

makeToggle(movementPage, "Fly (Space up / Ctrl down)", false, function(on)
	state.fly = on
	if on then startFly() else stopFly() end
end)

makeSlider(movementPage, "Fly Speed", 10, 200, 50, function(value)
	state.flySpeed = value
end)

-- Noclip: turn off collision for every character part, every step.
RunService.Stepped:Connect(function()
	if not state.noclip then return end
	local character = getCharacter()
	if not character then return end
	for _, part in ipairs(character:GetDescendants()) do
		if part:IsA("BasePart") then
			part.CanCollide = false
		end
	end
end)

makeToggle(movementPage, "Noclip (walk through walls)", false, function(on)
	state.noclip = on
	if not on then
		local character = getCharacter()
		if character then
			for _, part in ipairs(character:GetDescendants()) do
				if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
					part.CanCollide = true
				end
			end
		end
	end
end)

makeSlider(movementPage, "Walk Speed", 0, 200, 16, function(value)
	local _, humanoid = getCharacter()
	if humanoid then humanoid.WalkSpeed = value end
end)

makeSlider(movementPage, "Jump Power", 0, 300, 50, function(value)
	local _, humanoid = getCharacter()
	if humanoid then
		humanoid.UseJumpPower = true
		humanoid.JumpPower = value
	end
end)

makeToggle(movementPage, "Infinite Jump", false, function(on)
	state.infJump = on
end)
UserInputService.JumpRequest:Connect(function()
	if not state.infJump then return end
	local _, humanoid = getCharacter()
	if humanoid then
		humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
	end
end)

-- Float: hover in place (no falling) while ON.
local floatForce
makeToggle(movementPage, "Float", false, function(on)
	state.float = on
	local _, _, root = getCharacter()
	if on and root then
		floatForce = Instance.new("BodyVelocity")
		floatForce.MaxForce = Vector3.new(0, 1e6, 0)
		floatForce.Velocity = Vector3.zero
		floatForce.Parent = root
	elseif floatForce then
		floatForce:Destroy()
		floatForce = nil
	end
end)

-- Wall Walk: walk into a wall and you climb up it.
makeToggle(movementPage, "Wall Walk (climb walls)", false, function(on)
	state.wallWalk = on
end)
RunService.Heartbeat:Connect(function()
	if not state.wallWalk or state.fly then return end
	local _, humanoid, root = getCharacter()
	if not humanoid or not root then return end
	local move = humanoid.MoveDirection
	if move.Magnitude == 0 then return end
	local params = RaycastParams.new()
	params.FilterDescendantsInstances = { player.Character }
	params.FilterType = Enum.RaycastFilterType.Exclude
	local hit = workspace:Raycast(root.Position, move * 2.5, params)
	if hit and math.abs(hit.Normal.Y) < 0.5 then
		-- Wall in front: push the character upward to climb
		root.AssemblyLinearVelocity = Vector3.new(
			root.AssemblyLinearVelocity.X, 14, root.AssemblyLinearVelocity.Z)
	end
end)

-- Re-apply speed/jump after respawn
player.CharacterAdded:Connect(function()
	task.wait(0.2)
	stopFly()
	if state.fly then startFly() end
end)

------------------------------------------------------------
-- TELEPORT
------------------------------------------------------------

local teleportPage = pages.Teleport

local function teleportTo(position)
	local _, _, root = getCharacter()
	if not root then return false end
	root.CFrame = CFrame.new(position + Vector3.new(0, 3, 0))
	return true
end

-- Find a player in this server, or a part/model in Workspace
-- named Spawn / Lobby / Bridge / Center / Tower (any name works).
local function findTarget(name)
	name = string.lower(name)
	for _, other in ipairs(Players:GetPlayers()) do
		if string.lower(other.Name) == name
			or string.sub(string.lower(other.Name), 1, #name) == name then
			local char = other.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			if root then return root.Position, other.Name end
		end
	end
	for _, obj in ipairs(workspace:GetDescendants()) do
		if string.lower(obj.Name) == name then
			if obj:IsA("BasePart") then
				return obj.Position, obj.Name
			elseif obj:IsA("Model") then
				return obj:GetPivot().Position, obj.Name
			end
		end
	end
	return nil, nil
end

-- Goto: type bar + button
do
	local row = makeRow(teleportPage, 92)
	local label = makeLabel(row, "  Goto (player or place name)", 15)
	label.Size = UDim2.new(1, 0, 0, 26)

	local box = makeTextBox(row, "type: dj / spawn / player name")
	box.Size = UDim2.new(1, -110, 0, 40)
	box.Position = UDim2.fromOffset(10, 34)

	local goBtn = makeButton(row, "Goto", ACCENT)
	goBtn.Size = UDim2.fromOffset(84, 40)
	goBtn.Position = UDim2.new(1, -94, 0, 34)

	local function doGoto()
		local name = box.Text
		if name == "" then toast("Type a name first") return end
		local position, foundName = findTarget(name)
		if position and teleportTo(position) then
			toast("Teleported to " .. tostring(foundName))
		else
			toast("Not found: " .. name)
		end
	end
	goBtn.MouseButton1Click:Connect(doGoto)
	box.FocusLost:Connect(function(enterPressed)
		if enterPressed then doGoto() end
	end)
end

-- Quick place buttons (work if parts with these names exist,
-- otherwise they tell you the part is missing)
do
	local row = makeRow(teleportPage, 84)
	local label = makeLabel(row, "  Quick Places", 15)
	label.Size = UDim2.new(1, 0, 0, 26)
	local places = { "Spawn", "Lobby", "Center", "Tower", "Bridge" }
	for i, placeName in ipairs(places) do
		local button = makeButton(row, placeName, nil)
		button.Size = UDim2.new(0.2, -8, 0, 36)
		button.Position = UDim2.new((i - 1) * 0.2, 4, 0, 36)
		button.MouseButton1Click:Connect(function()
			local position = findTarget(placeName)
			if position and teleportTo(position) then
				toast("Teleported to " .. placeName)
			else
				toast("No part named " .. placeName .. " in Workspace")
			end
		end)
	end
end

-- Waypoints: save where you stand, go back, delete.
local waypoints = {} -- [name] = Vector3
local waypointListRow
local function refreshWaypointList()
	-- Clear old buttons
	for _, child in ipairs(waypointListRow:GetChildren()) do
		if child:IsA("TextButton") or child:IsA("TextLabel") then
			child:Destroy()
		end
	end
	local y = 4
	local any = false
	for name, position in pairs(waypoints) do
		any = true
		local goBtn = makeButton(waypointListRow, name, nil)
		goBtn.Size = UDim2.new(1, -76, 0, 34)
		goBtn.Position = UDim2.fromOffset(6, y)
		goBtn.MouseButton1Click:Connect(function()
			if teleportTo(position) then toast("Waypoint: " .. name) end
		end)
		local delBtn = makeButton(waypointListRow, "Delete", Color3.fromRGB(255, 69, 58))
		delBtn.Size = UDim2.fromOffset(62, 34)
		delBtn.Position = UDim2.new(1, -68, 0, y)
		delBtn.MouseButton1Click:Connect(function()
			waypoints[name] = nil
			refreshWaypointList()
		end)
		y += 40
	end
	if not any then
		local empty = makeLabel(waypointListRow, "  No waypoints saved yet", 13)
		empty.Size = UDim2.new(1, 0, 0, 30)
		empty.TextColor3 = TEXT_DIM
		y = 36
	end
	waypointListRow.Size = UDim2.new(1, -6, 0, y + 4)
end

do
	local row = makeRow(teleportPage, 92)
	local label = makeLabel(row, "  Waypoints", 15)
	label.Size = UDim2.new(1, 0, 0, 26)

	local box = makeTextBox(row, "waypoint name")
	box.Size = UDim2.new(1, -110, 0, 40)
	box.Position = UDim2.fromOffset(10, 34)

	local saveBtn = makeButton(row, "Save", GREEN)
	saveBtn.Size = UDim2.fromOffset(84, 40)
	saveBtn.Position = UDim2.new(1, -94, 0, 34)
	saveBtn.MouseButton1Click:Connect(function()
		local _, _, root = getCharacter()
		if not root then return end
		local name = box.Text ~= "" and box.Text or ("Point " .. tostring(#waypoints + 1))
		waypoints[name] = root.Position
		box.Text = ""
		refreshWaypointList()
		toast("Saved waypoint: " .. name)
	end)

	waypointListRow = makeRow(teleportPage, 40)
	refreshWaypointList()
end

-- Click Teleport: click/tap the ground to teleport there.
local clickTeleportOn = false
makeToggle(teleportPage, "Click Teleport (click ground)", false, function(on)
	clickTeleportOn = on
end)
local mouse = player:GetMouse()
mouse.Button1Down:Connect(function()
	if not clickTeleportOn then return end
	-- Ignore clicks on the GUI itself
	local pos = UserInputService:GetMouseLocation()
	local mainPos, mainSize = main.AbsolutePosition, main.AbsoluteSize
	if main.Visible and pos.X >= mainPos.X and pos.X <= mainPos.X + mainSize.X
		and pos.Y >= mainPos.Y and pos.Y <= mainPos.Y + mainSize.Y then
		return
	end
	if mouse.Hit then
		teleportTo(mouse.Hit.Position)
	end
end)

-- Rejoin this game (fresh server / same place)
do
	local row = makeRow(teleportPage, 52)
	local button = makeButton(row, "Rejoin Game", ACCENT)
	button.Size = UDim2.new(1, -20, 0, 38)
	button.Position = UDim2.fromOffset(10, 7)
	button.MouseButton1Click:Connect(function()
		toast("Rejoining...")
		TeleportService:Teleport(game.PlaceId, player)
	end)
end

------------------------------------------------------------
-- LOGS (declared early so Chat can write into it)
------------------------------------------------------------

local logsPage = pages.Logs
local chatLogLines, joinLogLines = {}, {}

local function makeLogBox(titleText)
	local row = makeRow(logsPage, 200)
	local label = makeLabel(row, "  " .. titleText, 15, true)
	label.Size = UDim2.new(1, 0, 0, 26)
	local scroller = Instance.new("ScrollingFrame")
	scroller.Size = UDim2.new(1, -16, 1, -40)
	scroller.Position = UDim2.fromOffset(8, 32)
	scroller.BackgroundTransparency = 1
	scroller.BorderSizePixel = 0
	scroller.ScrollBarThickness = 4
	scroller.CanvasSize = UDim2.new(0, 0, 0, 0)
	scroller.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroller.Parent = row
	local text = makeLabel(scroller, "", 13)
	text.Size = UDim2.new(1, -6, 0, 0)
	text.AutomaticSize = Enum.AutomaticSize.Y
	text.TextWrapped = true
	text.TextYAlignment = Enum.TextYAlignment.Top
	return text
end

local chatLogText = makeLogBox("Chat Logs")
local joinLogText = makeLogBox("Join Logs")

local function timeNow()
	return os.date("%H:%M:%S")
end

local function addChatLog(line)
	table.insert(chatLogLines, "[" .. timeNow() .. "] " .. line)
	if #chatLogLines > 100 then table.remove(chatLogLines, 1) end
	chatLogText.Text = table.concat(chatLogLines, "\n")
end

local function addJoinLog(line)
	table.insert(joinLogLines, "[" .. timeNow() .. "] " .. line)
	joinLogText.Text = table.concat(joinLogLines, "\n")
end

-- Join logs: players already here + everyone who joins later
for _, other in ipairs(Players:GetPlayers()) do
	addJoinLog(other.Name .. " is in the game")
end
Players.PlayerAdded:Connect(function(other)
	addJoinLog(other.Name .. " joined")
end)
Players.PlayerRemoving:Connect(function(other)
	addJoinLog(other.Name .. " left")
end)

------------------------------------------------------------
-- CHAT
------------------------------------------------------------

local chatPage = pages.Chat

-- Send a chat message in YOUR game.
-- New chat system (TextChatService) first, legacy chat as backup.
local function sendChat(message)
	if message == "" then return end
	local sent = false
	local channels = TextChatService:FindFirstChild("TextChannels")
	local general = channels and channels:FindFirstChild("RBXGeneral")
	if general and general.SendAsync then
		sent = pcall(function() general:SendAsync(message) end)
	end
	if not sent then
		local chatEvents = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
		local sayRequest = chatEvents and chatEvents:FindFirstChild("SayMessageRequest")
		if sayRequest then
			pcall(function() sayRequest:FireServer(message, "All") end)
		end
	end
end

-- Normal chat box
do
	local row = makeRow(chatPage, 92)
	local label = makeLabel(row, "  Chat", 15)
	label.Size = UDim2.new(1, 0, 0, 26)
	local box = makeTextBox(row, "type message...")
	box.Size = UDim2.new(1, -110, 0, 40)
	box.Position = UDim2.fromOffset(10, 34)
	local sendBtn = makeButton(row, "Send", ACCENT)
	sendBtn.Size = UDim2.fromOffset(84, 40)
	sendBtn.Position = UDim2.new(1, -94, 0, 34)
	local function doSend()
		sendChat(box.Text)
		box.Text = ""
	end
	sendBtn.MouseButton1Click:Connect(doSend)
	box.FocusLost:Connect(function(enterPressed)
		if enterPressed then doSend() end
	end)
end

-- Whisper: private message to one player in this game
do
	local row = makeRow(chatPage, 140)
	local label = makeLabel(row, "  Whisper (private message)", 15)
	label.Size = UDim2.new(1, 0, 0, 26)
	local nameBox = makeTextBox(row, "player name")
	nameBox.Size = UDim2.new(1, -20, 0, 38)
	nameBox.Position = UDim2.fromOffset(10, 32)
	local msgBox = makeTextBox(row, "private message...")
	msgBox.Size = UDim2.new(1, -110, 0, 38)
	msgBox.Position = UDim2.fromOffset(10, 80)
	local sendBtn = makeButton(row, "Whisper", GREEN)
	sendBtn.Size = UDim2.fromOffset(84, 38)
	sendBtn.Position = UDim2.new(1, -94, 0, 80)
	sendBtn.MouseButton1Click:Connect(function()
		if nameBox.Text == "" or msgBox.Text == "" then
			toast("Type player name + message")
			return
		end
		-- Roblox whisper command format
		sendChat("/w " .. nameBox.Text .. " " .. msgBox.Text)
		addChatLog("You whispered to " .. nameBox.Text .. ": " .. msgBox.Text)
		msgBox.Text = ""
	end)
end

-- Spam: repeat a message on a timer (your game, your rules)
local spamOn = false
do
	local row = makeRow(chatPage, 140)
	local label = makeLabel(row, "  Spam Message", 15)
	label.Size = UDim2.new(1, 0, 0, 26)
	local box = makeTextBox(row, "message to repeat...")
	box.Size = UDim2.new(1, -20, 0, 38)
	box.Position = UDim2.fromOffset(10, 32)
	local intervalBox = makeTextBox(row, "every seconds (e.g. 3)")
	intervalBox.Size = UDim2.new(1, -20, 0, 38)
	intervalBox.Position = UDim2.fromOffset(10, 78)

	local spamToggleRow = makeRow(chatPage, 44)
	local spamLabel = makeLabel(spamToggleRow, "  Spam On/Off", 15)
	spamLabel.Size = UDim2.new(1, -80, 1, 0)
	-- Reuse the toggle builder on a temp page trick is messy,
	-- so this is a simple start/stop button instead:
	local spamBtn = makeButton(spamToggleRow, "Start", GREEN)
	spamBtn.Size = UDim2.fromOffset(84, 34)
	spamBtn.Position = UDim2.new(1, -94, 0.5, -17)
	spamBtn.MouseButton1Click:Connect(function()
		spamOn = not spamOn
		spamBtn.Text = spamOn and "Stop" or "Start"
		spamBtn.BackgroundColor3 = spamOn and Color3.fromRGB(255, 69, 58) or GREEN
		if spamOn then
			task.spawn(function()
				while spamOn do
					local interval = tonumber(intervalBox.Text) or 3
					interval = math.max(interval, 1) -- never faster than 1s
					if box.Text ~= "" then
						sendChat(box.Text)
					end
					task.wait(interval)
				end
			end)
		end
	end)
end

-- Record incoming chat into Chat Logs.
-- New chat system:
do
	local channels = TextChatService:FindFirstChild("TextChannels")
	local general = channels and channels:FindFirstChild("RBXGeneral")
	if general then
		local ok = pcall(function()
			general.MessageReceived:Connect(function(message)
				local sender = message.TextSource and message.TextSource.Name or "?"
				addChatLog(sender .. ": " .. message.Text)
			end)
		end)
		if not ok then
			-- Older API fallback: OnIncomingMessage
			pcall(function()
				TextChatService.OnIncomingMessage = function(message)
					local sender = message.TextSource and message.TextSource.Name or "?"
					addChatLog(sender .. ": " .. message.Text)
					return nil
				end
			end)
		end
	end
end

-- Legacy chat system:
local function hookLegacyChat(other)
	other.Chatted:Connect(function(message)
		addChatLog(other.Name .. ": " .. message)
	end)
end
for _, other in ipairs(Players:GetPlayers()) do
	hookLegacyChat(other)
end
Players.PlayerAdded:Connect(hookLegacyChat)

------------------------------------------------------------
-- Start
------------------------------------------------------------

showPage("Movement")
toast("ELITE ARENA loaded")
print("[ELITE ARENA] GUI loaded for " .. player.Name)
