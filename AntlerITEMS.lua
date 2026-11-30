local library = {}
local Objects = {BackgroundColor = {}, AccentColor = {}, TextColor = {}, GrayContrastColor = {}, DarkContrastColor = {}, ToggleColor = {}, KnobColor = {}, BorderColor = {}, SubColor = {}, LabelColor = {}, TrackStroke = {}}
local ToggleObjects = {}
local ObjectsSearch = {}
local Highlighted = {}
local showsearch = true
--["http://www.roblox.com/asset/?id=5865572413","http://www.roblox.com/asset/?id=5865316406","http://www.roblox.com/asset/?id=5868605950","http://www.roblox.com/asset/?id=6021404469","http://www.roblox.com/asset/?id=5054982349","http://www.roblox.com/asset/?id=5118428654","rbxassetid://4695575676","http://www.roblox.com/asset/?id=5674514673","rbxassetid://5113592272","rbxassetid://5113600420"]

local Themes = {
	BackgroundColor = Color3.fromRGB(46, 52, 64),
	GrayContrastColor = Color3.fromRGB(36, 41, 51),
	AccentColor = Color3.fromRGB(51, 57, 71),
	DarkContrastColor = Color3.fromRGB(36, 41, 51),
	TextColor = Color3.fromRGB(255, 255, 255),
	ToggleColor = Color3.fromRGB(136, 192, 208),
	KnobColor = Color3.fromRGB(236, 239, 244),
	BorderColor = Color3.fromRGB(61, 68, 85),
	SubColor = Color3.fromRGB(255, 255, 255),
	LabelColor = Color3.fromRGB(255, 255, 255),
}

local ts = game:GetService("TweenService")
local uis = game:GetService("UserInputService")
local mouse = game:GetService("Players").LocalPlayer:GetMouse()
local rs = game:GetService("RunService")
local txts = game:GetService("TextService")
local playergui = game:GetService("Players").LocalPlayer.PlayerGui
local categoryopacity,categorytopacity = 0,0
local textcolorsave = Color3.fromRGB(255,255,255)

-- ---- helpers used by the restyled (HTML-matching) components
local Refreshers = {}
local Searchables = {}
local rowCounter = 0

-- every row registers itself so search can move it around and put it back in order
local function register(row, label, sec)
	rowCounter = rowCounter + 1
	row.LayoutOrder = rowCounter
	table.insert(Searchables, {row = row, label = tostring(label), sec = sec})
end

-- rounded corners + optional 1px themed border
local function decorate(inst, radius, stroke)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = inst
	-- draw the fill as a rounded background instead of the sliced image (avoids corner notches);
	-- the image colour/transparency (used by themes, hover, fades) is mirrored onto the background
	if inst:IsA("ImageLabel") or inst:IsA("ImageButton") then
		inst.Image = ""
		local function sync()
			inst.BackgroundColor3 = inst.ImageColor3
			inst.BackgroundTransparency = inst.ImageTransparency
		end
		sync()
		inst:GetPropertyChangedSignal("ImageColor3"):Connect(sync)
		inst:GetPropertyChangedSignal("ImageTransparency"):Connect(sync)
	end
	if stroke then
		local s = Instance.new("UIStroke")
		s.Thickness = 1
		s.Color = Themes.BorderColor
		s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		s.Parent = inst
		table.insert(Objects.BorderColor, s)
		return s
	end
end

local function brighten(c, k)
	return Color3.new(math.min(c.R * k, 1), math.min(c.G * k, 1), math.min(c.B * k, 1))
end

-- css filter: brightness(1.18) on hover
local function hoverBrighten(btn)
	btn.MouseEnter:Connect(function()
		ts:Create(btn, TweenInfo.new(0.1), {ImageColor3 = brighten(Themes.AccentColor, 1.18)}):Play()
	end)
	btn.MouseLeave:Connect(function()
		ts:Create(btn, TweenInfo.new(0.1), {ImageColor3 = Themes.AccentColor}):Play()
	end)
end

-- css: rgba(128,140,170,.16) background on hover (nav icon buttons)
local function hoverTint(btn)
	btn.AutoButtonColor = false
	btn.BackgroundColor3 = Color3.fromRGB(128, 140, 170)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 7)
	c.Parent = btn
	btn.MouseEnter:Connect(function()
		ts:Create(btn, TweenInfo.new(0.1), {BackgroundTransparency = 0.84}):Play()
	end)
	btn.MouseLeave:Connect(function()
		ts:Create(btn, TweenInfo.new(0.1), {BackgroundTransparency = 1}):Play()
	end)
end

-- mouse + touch pointer helpers
local pointerPos = Vector2.new(0, 0)
local pointerTouch = false
local function pointerX() return pointerTouch and pointerPos.X or mouse.X end
local function pointerY() return pointerTouch and pointerPos.Y or mouse.Y end
local function isPress(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end
uis.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.Touch then
		pointerTouch = true
		pointerPos = Vector2.new(i.Position.X, i.Position.Y)
	elseif i.UserInputType == Enum.UserInputType.MouseButton1 then
		pointerTouch = false
	end
end)
uis.InputChanged:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.Touch then
		pointerTouch = true
		pointerPos = Vector2.new(i.Position.X, i.Position.Y)
	elseif i.UserInputType == Enum.UserInputType.MouseMovement then
		pointerTouch = false
	end
end)
library.mobile = uis.TouchEnabled

function library.create(what, propri)
	local instance = Instance.new(what)

	for i, v in next, propri do
		if instance[i] and propri ~= "Parent" then
			instance[i] = v
		end
	end

	return instance
end

function library.initiate(setting)

	if game:GetService("CoreGui"):FindFirstChild("Azure") then
		game:GetService("CoreGui").Azure:Destroy()
	end

	for k in pairs(Searchables) do Searchables[k] = nil end

	local firstcategory = true

	local categoryopendname

	local main = {}

	main.screengui = library.create("ScreenGui" ,{
		Name = "Azure",
		ZIndexBehavior = Enum.ZIndexBehavior.Global,
		ResetOnSpawn = false,
	})

	main.notifyframe = library.create("Frame", {
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1.000,
		BorderSizePixel = 0,
		Position = UDim2.new(1, -310, 0, 0),
		Size = UDim2.new(0, 300, 1, -10),
	})

	main.notifylayout = library.create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 8),
		VerticalAlignment = Enum.VerticalAlignment.Bottom,
	})

	function main.notify(NotificationType, NotificationText, Duration, CallBack)

		local Notifications = main.notifyframe:GetChildren()
		if #Notifications >= 6 then
			ts:Create(Notifications[2], TweenInfo.new(0.08), {Size = UDim2.new(0, 300, 0, 0)}):Play()
			wait(.09)
			Notifications[2]:Destroy()
		end
		local returnwhat = false

		NotificationText = tostring(NotificationText)
		local textSize = txts:GetTextSize(NotificationText, 13, Enum.Font.Gotham, Vector2.new(270, 1000))
		local height = 8 + 16 + 2 + textSize.Y + 8 + 2

		local NotificationTemplate = Instance.new(CallBack and "ImageButton" or "ImageLabel")
		NotificationTemplate.Name = "NotificationTemplate"
		NotificationTemplate.BackgroundTransparency = 1
		NotificationTemplate.BorderSizePixel = 0
		NotificationTemplate.ClipsDescendants = true
		NotificationTemplate.Size = UDim2.new(0, 300, 0, 0)
		-- solid rounded fill (no sliced image) so the corners match the border exactly
		NotificationTemplate.Image = ""
		NotificationTemplate.BackgroundColor3 = Themes.BackgroundColor
		NotificationTemplate.BackgroundTransparency = 0

		local nCorner = Instance.new("UICorner")
		nCorner.CornerRadius = UDim.new(0, 9)
		nCorner.Parent = NotificationTemplate
		local nStroke = Instance.new("UIStroke")
		nStroke.Color = Themes.BorderColor
		nStroke.Thickness = 1
		nStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		nStroke.Parent = NotificationTemplate

		if CallBack then
			NotificationTemplate.AutoButtonColor = false
			NotificationTemplate.MouseEnter:Connect(function()
				ts:Create(NotificationTemplate, TweenInfo.new(0.1), {BackgroundColor3 = brighten(Themes.BackgroundColor, 1.18)}):Play()
			end)
			NotificationTemplate.MouseLeave:Connect(function()
				ts:Create(NotificationTemplate, TweenInfo.new(0.1), {BackgroundColor3 = Themes.BackgroundColor}):Play()
			end)
			NotificationTemplate.MouseButton1Click:Connect(function()
				ts:Create(NotificationTemplate, TweenInfo.new(0.08), {Size = UDim2.new(0, 300, 0, 0)}):Play()
				wait(.09)
				NotificationTemplate:Destroy()
				if CallBack then
					CallBack(true)
				end
				returnwhat = true
			end)
		end

		local Title = Instance.new("TextLabel")
		Title.Name = "Title"
		Title.BackgroundTransparency = 1
		Title.Position = UDim2.new(0, 15, 0, 8)
		Title.Size = UDim2.new(1, -27, 0, 16)
		Title.Font = Enum.Font.GothamBold
		Title.Text = "Notification"
		Title.TextColor3 = Color3.fromRGB(255, 255, 255)
		Title.TextSize = 13
		Title.TextXAlignment = Enum.TextXAlignment.Left
		Title.Parent = NotificationTemplate

		local Text = Instance.new("TextLabel")
		Text.Name = "Text"
		Text.BackgroundTransparency = 1
		Text.Position = UDim2.new(0, 15, 0, 26)
		Text.Size = UDim2.new(1, -27, 0, textSize.Y)
		Text.Font = Enum.Font.Gotham
		Text.Text = NotificationText
		Text.TextColor3 = Color3.fromRGB(255, 255, 255)
		Text.TextSize = 13
		Text.TextWrapped = true
		Text.TextXAlignment = Enum.TextXAlignment.Left
		Text.TextYAlignment = Enum.TextYAlignment.Top
		Text.Parent = NotificationTemplate

		local ntype = tostring(NotificationType):lower()
		if ntype == "click here" or ntype == "click" then
			Title.Text = "Click here"
		elseif ntype == "error" then
			Title.Text = "Error"
		end

		NotificationTemplate.Name = #Notifications + 1
		NotificationTemplate.Parent = main.notifyframe
		ts:Create(NotificationTemplate, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = UDim2.new(0, 300, 0, height)}):Play()
		spawn(function()
			delay((Duration or 4), function()
				if not returnwhat then
					if CallBack then
						CallBack(false)
					end
				end
				ts:Create(NotificationTemplate, TweenInfo.new(0.08), {Size = UDim2.new(0, 300, 0, 0)}):Play()
				wait(.09)
				NotificationTemplate:Destroy()
			end)
		end)
	end

	main.mainframe = library.create("ImageLabel", {
		Name = "MainFrame",
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1.000,
		AnchorPoint = Vector2.new(0,0),
		Position = UDim2.new(0.367, 0,0.303, 0),
		Image = "rbxassetid://3570695787",
		ImageColor3 = Themes.BackgroundColor,
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(100, 100, 100, 100),
		SliceScale = 0.10,
	})
	table.insert(Objects.BackgroundColor, main.mainframe)
	decorate(main.mainframe, 6, true)

	-- backdrop art: five presets (Streaks, Gradient, Silk, Flow, Layers) drawn behind the sections.
	-- The art lives in a frame that clips everything to the window, so nothing spills outside it.
	main.art = Instance.new("Frame")
	main.art.Name = "BackdropArt"
	main.art.BackgroundTransparency = 1
	main.art.BorderSizePixel = 0
	main.art.Size = UDim2.new(1, 0, 1, 0)
	main.art.ClipsDescendants = true
	main.art.Visible = false
	local artCorner = Instance.new("UICorner")
	artCorner.CornerRadius = UDim.new(0, 6)
	artCorner.Parent = main.art
	main.art.Parent = main.mainframe

	library.ArtObjects = {root = main.art, presets = {Streaks = {}, Gradient = {}, Silk = {}, Flow = {}, Layers = {}}}
	local P = library.ArtObjects.presets

	local function mk(px, py, size, rot)
		local f = Instance.new("Frame")
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.Position = UDim2.new(px, 0, py, 0)
		f.Size = size
		f.Rotation = rot or 0
		f.BorderSizePixel = 0
		f.BackgroundTransparency = 1
		f.Visible = false
		f.Parent = main.art
		return f
	end

	local function round(f)
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(1, 0)
		c.Parent = f
	end

	-- solid soft shape (ci = which art colour: 1, 2 or 3, t = base transparency)
	local function addShape(preset, f, ci, t)
		round(f)
		table.insert(P[preset], {kind = "bg", f = f, ci = ci, t = t})
	end

	-- thin brush streak that fades out at both ends
	local function addStreak(preset, x, y, w, h, rot, t, ci)
		local f = mk(x, y, UDim2.new(w, 0, 0, h), rot)
		f.BackgroundTransparency = 0
		round(f)
		local g = Instance.new("UIGradient")
		g.Parent = f
		table.insert(P[preset], {kind = "streak", f = f, g = g, ci = ci, t = t})
	end

	-- soft glow patch, built from a few stacked circles
	local function addGlow(preset, x, y, w, h, ci)
		addShape(preset, mk(x, y, UDim2.new(0, w, 0, h)), ci, 0.9)
		addShape(preset, mk(x, y, UDim2.new(0, w * 0.7, 0, h * 0.7)), ci, 0.86)
		addShape(preset, mk(x, y, UDim2.new(0, w * 0.43, 0, h * 0.43)), ci, 0.8)
	end

	-- outlined wave ring
	local function addWave(preset, x, y, w, h, rot, t, ci, thick)
		local f = mk(x, y, UDim2.new(w, 0, h, 0), rot)
		round(f)
		local st = Instance.new("UIStroke")
		st.Thickness = thick or 2
		st.Parent = f
		table.insert(P[preset], {kind = "stroke", f = f, st = st, ci = ci, t = t})
	end

	-- 1. Streaks: corner glows + brush streaks
	addGlow("Streaks", 0.1, 0.06, 300, 130, 2)
	addGlow("Streaks", 0.9, 0.97, 320, 120, 2)
	addStreak("Streaks", 0.3, 0.12, 1.1, 46, -4, 0.72, 1)
	addStreak("Streaks", 0.55, 0.27, 1.2, 24, 3, 0.66, 1)
	addStreak("Streaks", 0.4, 0.41, 1.0, 64, -6, 0.78, 1)
	addStreak("Streaks", 0.65, 0.57, 1.2, 30, 5, 0.68, 1)
	addStreak("Streaks", 0.35, 0.71, 1.1, 52, -3, 0.74, 1)
	addStreak("Streaks", 0.6, 0.85, 1.2, 36, 4, 0.68, 1)
	addStreak("Streaks", 0.5, 0.97, 1.0, 70, -2, 0.72, 1)
	addStreak("Streaks", 0.5, 0.34, 1.3, 3, -5, 0.5, 1)
	addStreak("Streaks", 0.45, 0.64, 1.2, 2, 4, 0.54, 1)
	addStreak("Streaks", 0.55, 0.79, 1.3, 3, -3, 0.5, 1)

	local function addBand(preset, x, y, w, h, rot, t, ci, fade)
		local f = mk(x, y, UDim2.new(w, 0, h, 0), rot)
		f.BackgroundTransparency = 0
		round(f)
		local g = Instance.new("UIGradient")
		g.Rotation = fade or 90
		g.Parent = f
		table.insert(P[preset], {kind = "band", f = f, g = g, ci = ci, t = t})
	end
	-- 2. smooth sweeping shape helper (used by Flow)
	local function addFlow(preset, x, y, w, h, rot, t, ci, ci2, ang, spread, fade)
		-- smooth sweeping shape (ci = colour at one end, ci2 = at the other, 0 = white).
		-- It is 8 stacked copies shrinking a little (spread = how much, default 28%), so the edge fades over a band.
		-- Big spread = melts away with no outline, small spread = smooth but visible edge (Flow).
		-- fade = how much opacity the far end keeps. t is the shape's final see-through.
		local layers = 8
		local layerT = t ^ (1 / layers)
		for i = 1, layers do
			local k = 1 - (i - 1) / (layers - 1) * (spread or 0.28)
			local f = mk(x, y, UDim2.new(w * k, 0, h * k, 0), rot)
			f.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			f.BackgroundTransparency = 0
			round(f)
			local g = Instance.new("UIGradient")
			g.Rotation = ang or 45
			g.Parent = f
			table.insert(P[preset], {kind = "flow", f = f, g = g, ci = ci, ci2 = ci2, t = layerT, fade = fade})
		end
	end

	-- 3. Gradient: a colour gradient (colour 1 > 2 > 3 at an angle) with soft flowing shapes on top
	local gf = mk(0.5, 0.5, UDim2.new(1, 0, 1, 0))
	gf.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	gf.BackgroundTransparency = 0
	local gg = Instance.new("UIGradient")
	gg.Parent = gf
	table.insert(P.Gradient, {kind = "grad", f = gf, g = gg, t = 0.45})
	addShape("Gradient", mk(0.66, 0.55, UDim2.new(1.3, 0, 1.2, 0), -28), 2, 0.55)
	addShape("Gradient", mk(0.15, 1.0, UDim2.new(1.0, 0, 0.7, 0), 14), 3, 0.68)
	addShape("Gradient", mk(0.0, 0.2, UDim2.new(0.55, 0, 1.0, 0), 8), 1, 0.7)

	-- 4. Silk: a pink gradient with a glowing silk ribbon and drifting sparkles. The ribbon, sparkles and the soft
	-- glow are three uploaded images (white on transparent) tinted with the art colours, so it follows the theme.
	-- Colour 1 = deep top-left, 2 = middle, 3 = pale bottom-right. If an image does not load in a game, make sure the
	-- asset is public (Creator Hub > asset > Permissions) - the gradient still draws without it.
	local SILK_IDS = {
		glow     = "135484994529049",
		ribbon   = "129705836791683",
		sparkles = "133155852931099",
	}
	local slf = mk(0.5, 0.5, UDim2.new(1, 0, 1, 0))
	slf.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	slf.BackgroundTransparency = 0
	local slg = Instance.new("UIGradient")
	slg.Parent = slf
	table.insert(P.Silk, {kind = "grad", f = slf, g = slg, t = 0.10})
	local function addSilkImage(id, t, ci, ci2, ang)
		local f = Instance.new("ImageLabel")
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.Position = UDim2.new(0.5, 0, 0.5, 0)
		f.Size = UDim2.new(1, 0, 1, 0) -- the images match the window's 572x353 shape
		f.BackgroundTransparency = 1
		f.BorderSizePixel = 0
		f.Image = "rbxassetid://" .. id
		f.ScaleType = Enum.ScaleType.Stretch
		f.ImageColor3 = Color3.fromRGB(255, 255, 255)
		f.Visible = false
		f.Parent = main.art
		local g = Instance.new("UIGradient")
		g.Rotation = ang
		g.Parent = f
		table.insert(P.Silk, {kind = "img", f = f, g = g, ci = ci, ci2 = ci2, t = t})
	end
	addSilkImage(SILK_IDS.glow, 0.75, 0, 3, 0)         -- soft pale glow, lower right
	addSilkImage(SILK_IDS.ribbon, 0.15, 0, 3, 0)       -- the ribbon: white at the bright left end into the pale colour
	addSilkImage(SILK_IDS.sparkles, 0.25, 0, 0, 0)     -- sparkles stay white

	-- 5. Flow: smooth layered shapes over a colour gradient (colour 1 > 2 > 3 at the Gradient Angle).
	-- Every shape has its own soft diagonal fade between two of the art colours.
	local ff = mk(0.5, 0.5, UDim2.new(1, 0, 1, 0))
	ff.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	ff.BackgroundTransparency = 0
	local fg = Instance.new("UIGradient")
	fg.Parent = ff
	table.insert(P.Flow, {kind = "grad", f = ff, g = fg, t = 0.35})
	-- Shapes are placed like the reference: big circles pushed past the corners give the long smooth arcs, and a
	-- single tilted pill makes the tongue-shaped lobe on the left. Each is a light-to-colour sweep
	-- (0 = white) with a smooth but visible edge. Sizes are scale of the 572x353 window, so w = px / 572, h = px / 353.
	addFlow("Flow", 0.02, 0.00, 0.45, 0.74, 0, 0.45, 0, 1, 45, 0.02, 0.8)       -- top-left corner circle
	addFlow("Flow", 0.26, 0.22, 0.73, 0.43, 42, 0.72, 0, 1, 60, 0.02, 0.8)      -- lobe: one tilted pill, rounded tip pointing down-right
	addFlow("Flow", 0.85, -0.10, 0.80, 1.30, 0, 0.50, 0, 2, 30, 0.02, 0.8)      -- top-right arc
	addFlow("Flow", 0.95, 0.00, 0.52, 0.85, 0, 0.72, 0, 2, 30, 0.02, 0.8)       -- top-right inner layer
	addFlow("Flow", 0.05, 1.25, 0.73, 1.18, 0, 0.45, 0, 1, 30, 0.02, 0.8)       -- bottom-left hill
	addFlow("Flow", 0.95, 1.12, 0.77, 1.25, 0, 0.52, 3, 2, 60, 0.02, 0.8)       -- bottom-right swell

	-- 6. Layers: the exact shapes from the reference, drawn from six uploaded images (white shapes on transparent).
	-- Stacked back to front over a colour gradient; every shape is tinted with its own two art colours
	-- (0 = white), so the whole thing still follows the theme. If an image does not load in a game, make sure the
	-- asset is public (Creator Hub > asset > Permissions) - the rest of the style still draws.
	local LAYER_IDS = {
		topleft  = "81056264222655",
		scurve   = "133085707271085",
		topright = "89835062105433",
		midright = "134064468922163",
		hill     = "140298986804302",
		swell    = "115492393881645",
	}
	local lyf = mk(0.5, 0.5, UDim2.new(1, 0, 1, 0))
	lyf.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	lyf.BackgroundTransparency = 0
	local lyg = Instance.new("UIGradient")
	lyg.Parent = lyf
	table.insert(P.Layers, {kind = "grad", f = lyf, g = lyg, t = 0.35})
	local function addImage(id, t, ci, ci2, ang)
		local f = Instance.new("ImageLabel")
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.Position = UDim2.new(0.5, 0, 0.5, 0)
		f.Size = UDim2.new(1, 0, 1, 0) -- the images match the window's 572x353 shape
		f.BackgroundTransparency = 1
		f.BorderSizePixel = 0
		f.Image = "rbxassetid://" .. id
		f.ScaleType = Enum.ScaleType.Stretch
		f.ImageColor3 = Color3.fromRGB(255, 255, 255)
		f.Visible = false
		f.Parent = main.art
		local g = Instance.new("UIGradient")
		g.Rotation = ang
		g.Parent = f
		table.insert(P.Layers, {kind = "img", f = f, g = g, ci = ci, ci2 = ci2, t = t})
	end
	addImage(LAYER_IDS.topleft, 0.60, 0, 1, 45)    -- top-left corner blob
	addImage(LAYER_IDS.scurve, 0.78, 2, 1, 60)     -- the S-curve: darker layer wrapping the light tongue
	addImage(LAYER_IDS.topright, 0.70, 0, 2, 30)   -- top-right arc
	addImage(LAYER_IDS.midright, 0.70, 2, 1, 45)   -- darker band through the middle right
	addImage(LAYER_IDS.hill, 0.50, 0, 1, 30)       -- bottom-left hill
	addImage(LAYER_IDS.swell, 0.50, 3, 2, 60)      -- bottom-right swell

	if setting.default then 
		main.mainframe.Size = setting.default
	else 
		main.mainframe.Size = UDim2.new(0, 572, 0, 353)
	end

	-- fixed 572x353 like Antler: centred, no scaling
	main.mainframe.AnchorPoint = Vector2.new(0.5, 0.5)
	main.mainframe.Position = UDim2.new(0.5, 0, 0.5, 0)

	main.backshadow = library.create("ImageLabel", {
		Name = "RoundShadow",
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1.000,
		Position = UDim2.new(0, -45, 0, -33),
		Size = UDim2.new(1, 90, 1, 90),
		ZIndex = 0,
		Image = "http://www.roblox.com/asset/?id=5865572413",
		ImageTransparency = 1,
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(50, 50, 50, 50),
	})

	main.navbar = library.create("ImageLabel", {
		Name = "TopNavBar",
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1.000,
		Size = UDim2.new(1, 0, 0, 38),
		Image = "http://www.roblox.com/asset/?id=5865316406",
		ImageColor3 = Themes.DarkContrastColor,
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(100, 100, 100, 100),
		SliceScale = 0.10,
	})
	main.navbar.ClipsDescendants = true
	table.insert(Objects.DarkContrastColor, main.navbar)
	decorate(main.navbar, 6)

	local function hasi(v, p)
		local x = v[p]
	end
	local function has(v, p)
		return pcall(function()
			hasi(v, p)
		end)
	end

	local dragInput
	local dragStart
	local startPos

	local function update(input)
		local delta = input.Position - dragStart
		main.mainframe:TweenPosition(UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y), 'Out', 'Linear', 0.01, true)
	end

	main.navbar.InputBegan:Connect(function(input)
		if isPress(input) then
			dragging = true
			dragStart = input.Position
			startPos = main.mainframe.Position
			repeat
				wait()
			until input.UserInputState == Enum.UserInputState.End
			dragging = false
		end
	end)

	main.navbar.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)

	uis.InputChanged:Connect(function(input)
		if input == dragInput and dragging then
			update(input)
		end
	end)

	main.logo = library.create("TextLabel", {
		Name = "Logo",
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1.000,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		Position = UDim2.new(0, 12, 0, 0),
		Size = UDim2.new(0, 200, 0, 38),
		Font = Enum.Font.GothamBold,
		Text = "Azure",
		TextColor3 = Themes.TextColor,
		TextSize = 20.000,
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	table.insert(Objects.TextColor, main.logo)

	main.categorybutton = library.create("ImageButton", {
		Name = "Button",
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1.000,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		Position = UDim2.new(1, -37, 0, 5),
		Size = UDim2.new(0, 32, 0, 28),
		ZIndex = 2,
	})

	main.categorybuttonframe = library.create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1.000,
		Position = UDim2.new(0, 16, 0, 14),
		Size = UDim2.new(0, 32, 0, 28),
	})
	main.categorybuttonframe.ClipsDescendants = true

	main.categorybuttonimagefirst = library.create("ImageLabel", {
		Name = "first",
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1.000,
		Position = UDim2.new(0, 16, 0, 8),
		Size = UDim2.new(0, 20, 0, 3),
		Image = "rbxassetid://3570695787",
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(100, 100, 100, 100),
		SliceScale = 0.050,
		ImageColor3 = Themes.TextColor,
	})	
	table.insert(Objects.TextColor, main.categorybuttonimagefirst)

	main.categorybuttonimagesecond = library.create("ImageLabel", {
		Name = "second",
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1.000,
		Position = UDim2.new(0, 16, 0, 14),
		Size = UDim2.new(0, 20, 0, 3),
		Image = "rbxassetid://3570695787",
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(100, 100, 100, 100),
		SliceScale = 0.050,
		ImageColor3 = Themes.TextColor,
	})	
	table.insert(Objects.TextColor, main.categorybuttonimagesecond)

	main.categorybuttonimagethird = library.create("ImageLabel", {
		Name = "third",
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1.000,
		Position = UDim2.new(0, 16, 0, 20),
		Size = UDim2.new(0, 20, 0, 3),
		Image = "rbxassetid://3570695787",
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(100, 100, 100, 100),
		SliceScale = 0.050,
		ImageColor3 = Themes.TextColor,
	})	
	table.insert(Objects.TextColor, main.categorybuttonimagethird)

	main.closebuttonmark = library.create("ImageLabel", {
		Name = "CloseMark",
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1.000,
		Position = UDim2.new(0.366666704, 0, 0.464285702, 0),
		Size = UDim2.new(0, 0, 0, 0),
		Image = "http://www.roblox.com/asset/?id=5868605950",
		ImageColor3 = Themes.TextColor,
	})
	table.insert(Objects.TextColor, main.closebuttonmark)

	main.searchbutton = library.create("ImageButton", {
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1.000,
		Position = UDim2.new(1, -69, 0, 5),
		Size = UDim2.new(0, 32, 0, 28),
		AutoButtonColor = false,
		ImageTransparency = 1,
	})

	if setting.resize then 

		main.resizablebutton = library.create("TextButton", {
			Name = "Resizable",
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1.000,
			Position = UDim2.new(1, -20, 1, -20),
			Size = UDim2.new(0, 20, 0, 20),
			Font = Enum.Font.SourceSans,
			Text = "",
			TextColor3 = Color3.fromRGB(0, 0, 0),
			TextSize = 14.000,
		})

		main.resizablebutton.Parent = main.mainframe

		local min = setting.min
		local max = setting.max
		local connection
		local sP
		local MSS
		local size

		main.resizablebutton.MouseButton1Down:Connect(function()
			sP = Vector2.new(pointerX(), pointerY())
			MSS = main.mainframe.Size
			connection = rs.Heartbeat:Connect(function()
				if sP then
					local distance = Vector2.new(pointerX(), pointerY()) - sP;
					size = (MSS + UDim2.new(0, distance.X, 0, distance.Y))
					if (MSS + UDim2.new(0, distance.X, 0, distance.Y)).X.Offset <= min.X.Offset then
						size = UDim2.new(0, min.X.Offset, 0, size.Y.Offset)
					elseif (MSS + UDim2.new(0, distance.X, 0, distance.Y)).X.Offset >= max.X.Offset then
						size = UDim2.new(0, max.X.Offset, 0, size.Y.Offset)
					end

					if (MSS + UDim2.new(0, distance.X, 0, distance.Y)).Y.Offset <= min.Y.Offset then
						size = UDim2.new(0, size.X.Offset, 0, min.Y.Offset)
					elseif (MSS + UDim2.new(0, distance.X, 0, distance.Y)).Y.Offset >= max.Y.Offset then
						size = UDim2.new(0, size.X.Offset, 0, max.Y.Offset)
					end
					main.mainframe.Size = size				
				end
			end)
			uis.InputEnded:Connect(function(Check)
				if isPress(Check) then
					if connection then
						connection:Disconnect()
						connection = nil
					end
				end
			end)
		end)

	end

	main.categoryhandler = library.create("ImageLabel", {
		Name = "CategoryHandler",
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1.000,
		Position = UDim2.new(0, 0, 0, 38),
		Size = UDim2.new(1, 0, 1, -38),
		ImageTransparency = 1.000,
	})

	main.categoryhandlerscrolling = library.create("ScrollingFrame", {
		Name = "CategoryHandlerScrolling",
		Active = true,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1.000,
		Size = UDim2.new(1, 0, 1, 0),
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 0,
	})

	main.categoryhandlerlayout = library.create("UIListLayout", {
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 10),
	})

	main.categoryhandlerpadding = library.create("UIPadding", {
		PaddingTop = UDim.new(0,9),
		PaddingBottom = UDim.new(0,9),
		PaddingLeft = UDim.new(0,9),
		PaddingRight = UDim.new(0,9),
	})

	main.categories = library.create("ImageLabel", {
		Name = "Categories",
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1.000,
		Position = UDim2.new(0, 0, 0, 38),
		Size = UDim2.new(1, 0, 1, 0),
		ImageTransparency = 1.000,
	})

	main.closebuttonmarksearch = library.create("ImageLabel", {
		Name = "CloseMark",
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1.000,
		Position = UDim2.new(0.366666704, 0, 0.464285702, 0),
		Size = UDim2.new(0, 0, 0, 0),
		Image = "http://www.roblox.com/asset/?id=5868605950",
		ImageColor3 = Themes.TextColor,
	})
	table.insert(Objects.TextColor, main.closebuttonmarksearch)

	main.searchicon = library.create("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1.000,
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = UDim2.new(0, 24, 0, 24),
		Image = "http://www.roblox.com/asset/?id=6021404469",
		ImageColor3 = Themes.TextColor,
	})
	table.insert(Objects.TextColor, main.searchicon)

	main.searchbox = library.create("TextBox", {
		Name = "SearchBox",
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.new(0, 12, 0, -38),
		Size = UDim2.new(1, -82, 1, 0),
		PlaceholderColor3 = Color3.fromRGB(154, 165, 184),
		PlaceholderText = "Search...",
		ClearTextOnFocus = false,
		Text = "",
		TextColor3 = Themes.TextColor,
		TextSize = 14.000,
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	table.insert(Objects.TextColor, main.searchbox)

	main.searchscrollingback = library.create("ImageLabel", {
		Name = "SearchScrollingBack",
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1.000,
		Position = UDim2.new(0, 0, 0, 38),
		Size = UDim2.new(1, 0, 1, -38),
		ImageTransparency = 1.000,
	})

	main.searchscrolling = library.create("ScrollingFrame", {
		Name = "SearchScrolling",
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1.000,
		Size = UDim2.new(1, 0, 1, 0),
		Visible = false,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 0,
	})

	main.searchscrollinglayout = library.create("UIListLayout", {
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 10),
	})

	main.searchscrollingpadding = library.create("UIPadding", {
		PaddingTop = UDim.new(0, 9),
		PaddingBottom = UDim.new(0, 9),
		PaddingLeft = UDim.new(0, 9),
		PaddingRight = UDim.new(0, 9),
	})

	local showcategories = false
	local searching = false

	hoverTint(main.categorybutton)
	hoverTint(main.searchbutton)

	-- search results live in a section-looking frame, matching the HTML version
	main.searchresults = library.create("ImageLabel", {
		Name = "SearchResults",
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1.000,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Image = "rbxassetid://3570695787",
		ImageColor3 = Themes.GrayContrastColor,
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(100, 100, 100, 100),
		SliceScale = 0.10,
	})
	table.insert(Objects.GrayContrastColor, main.searchresults)
	decorate(main.searchresults, 10, true)
	library.create("UIPadding", {
		PaddingTop = UDim.new(0, 8),
		PaddingBottom = UDim.new(0, 8),
		PaddingLeft = UDim.new(0, 8),
		PaddingRight = UDim.new(0, 8),
	}).Parent = main.searchresults
	library.create("UIListLayout", {
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 8),
	}).Parent = main.searchresults
	main.searchresults.Parent = main.searchscrolling
	main.searchscrollinglayout.Parent = main.searchscrolling
	main.searchscrollingpadding.Parent = main.searchscrolling

	local function openPane()
		return main.categories[categoryopendname].ScrollingFrame
	end

	-- hamburger <-> X (the three bars rotate like the HTML version)
	local function burgerX(on, instant)
		local ti = TweenInfo.new(instant and 0 or 0.18)
		local a, b, c = main.categorybuttonimagefirst, main.categorybuttonimagesecond, main.categorybuttonimagethird
		if on then
			ts:Create(a, ti, {Position = UDim2.new(0, 16, 0, 14), Rotation = 45}):Play()
			ts:Create(b, ti, {ImageTransparency = 1}):Play()
			ts:Create(c, ti, {Position = UDim2.new(0, 16, 0, 14), Rotation = -45}):Play()
		else
			ts:Create(a, ti, {Position = UDim2.new(0, 16, 0, 8), Rotation = 0}):Play()
			ts:Create(b, ti, {ImageTransparency = 0}):Play()
			ts:Create(c, ti, {Position = UDim2.new(0, 16, 0, 20), Rotation = 0}):Play()
		end
	end
	main.burgerX = burgerX

	local function restoreRows()
		for _, s in ipairs(Searchables) do
			if s.row.Parent ~= s.sec then
				s.row.Parent = s.sec
			end
		end
	end

	local function runSearch()
		restoreRows()
		local q = main.searchbox.Text:lower()
		for _, s in ipairs(Searchables) do
			if s.label:lower():find(q, 1, true) then
				s.row.Parent = main.searchresults
			end
		end
	end

	local function toggleSearch()
		searching = not searching
		showsearch = not searching
		if searching then
			main.logo.Visible = false
			main.searchbox.Position = UDim2.new(0, 12, 0, 0)
			burgerX(true)
			main.categoryhandlerscrolling.Visible = false
			openPane().Visible = false
			main.searchscrolling.Visible = true
			main.searchbox.Text = ""
			runSearch()
			main.searchbox:CaptureFocus()
		else
			restoreRows()
			main.searchscrolling.Visible = false
			main.searchbox.Position = UDim2.new(0, 12, 0, -38)
			main.searchbox.Text = ""
			main.logo.Visible = true
			if showcategories then
				burgerX(false)
				main.categoryhandlerscrolling.Visible = true
			else
				burgerX(true)
				openPane().Visible = true
			end
		end
	end

	main.searchbox:GetPropertyChangedSignal("Text"):Connect(function()
		if searching then
			runSearch()
		end
	end)

	main.searchbutton.MouseButton1Click:Connect(toggleSearch)

	main.categorybutton.MouseButton1Click:Connect(function()
		if searching then
			return toggleSearch()
		end
		showcategories = not showcategories
		if showcategories then
			burgerX(false)
			main.categoryhandlerscrolling.Visible = true
			for i,v in pairs(main.categories:GetChildren()) do
				v.ScrollingFrame.Visible = false
			end

			for i,v in pairs(main.categoryhandlerscrolling:GetChildren()) do
				if v:IsA("Frame") then
					for a,b in pairs(v:GetChildren()) do
						ts:Create(b, TweenInfo.new(0.15), {ImageTransparency = categoryopacity}):Play()
						ts:Create(b.Text, TweenInfo.new(0.15), {TextTransparency = categorytopacity}):Play()
ts:Create(b.Chevron, TweenInfo.new(0.15), {TextTransparency = categorytopacity}):Play()
						wait(.02)
					end
				end
			end
		else
			burgerX(true)
			for i,v in pairs(main.categoryhandlerscrolling:GetChildren()) do
				if v:IsA("Frame") then
					for a,b in pairs(v:GetChildren()) do
						ts:Create(b, TweenInfo.new(0.15), {ImageTransparency = 1}):Play()
						ts:Create(b.Text, TweenInfo.new(0.15), {TextTransparency = 1}):Play()
ts:Create(b.Chevron, TweenInfo.new(0.15), {TextTransparency = 1}):Play()
						wait()
					end
				end
			end
			main.categoryhandlerscrolling.Visible = false
			openPane().Visible = true
		end
	end)

	function main.category(name)

		local category = {}

		local searchpp = false

		category.categorybuttonback = library.create("Frame", {
			Name = name,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1.000,
			Size = UDim2.new(1, 0, 0, 36),
		})

		category.categorybutton = library.create("ImageButton", {
			Name = name,
			ImageTransparency = 1,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1.000,
			Size = UDim2.new(1, 0, 0, 36),
			AutoButtonColor = false,
			Image = "rbxassetid://3570695787",
			ImageColor3 = Themes.AccentColor,
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = Rect.new(100, 100, 100, 100),
			SliceScale = 0.09,
		})
		table.insert(Objects.AccentColor, category.categorybutton)
		decorate(category.categorybutton, 9, true)
		hoverBrighten(category.categorybutton)

		category.text = library.create("TextLabel", {
			Name = "Text",
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1.000,
			TextTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.new(0, 14, 0, 0),
			Size = UDim2.new(1, -44, 1, 0),
			Font = Enum.Font.GothamBold,
			Text = name,
			TextColor3 = Themes.TextColor,
			TextSize = 16,
			TextXAlignment = Enum.TextXAlignment.Left,
		})
		table.insert(Objects.TextColor, category.text)

		category.chevron = library.create("TextLabel", {
			Name = "Chevron",
			BackgroundTransparency = 1.000,
			TextTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.new(1, -28, 0, 0),
			Size = UDim2.new(0, 14, 1, 0),
			Font = Enum.Font.SourceSansBold,
			Text = "\u{203A}",
			TextColor3 = Themes.SubColor,
			TextSize = 24,
		})
		table.insert(Objects.SubColor, category.chevron)

		category.categorycontainer = library.create("ImageLabel", {
			Name = name.."Container",
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1.000,
			Position = UDim2.new(0, 0, 0, 0),
			Size = UDim2.new(1, 0, 1, -38),
			ImageTransparency = 1.000,
		})
		category.categorycontainer.ClipsDescendants = true

		category.categoryscrolling = library.create("ScrollingFrame", {
			Visible = false,
			Active = true,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1.000,
			Size = UDim2.new(1, 0, 1, 0),
			CanvasSize = UDim2.new(0, 0, 0, 0),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			ScrollBarThickness = 0,
		})

		category.categoryscrollinglayout = library.create("UIListLayout", {
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 10),
		})

		category.categoryscrollingpadding = library.create("UIPadding", {
			PaddingTop = UDim.new(0, 9),
			PaddingBottom = UDim.new(0, 9),
			PaddingLeft = UDim.new(0, 9),
			PaddingRight = UDim.new(0, 9),
		})

		category.categorybutton.MouseButton1Click:Connect(function()
			ts:Create(category.categorybutton, TweenInfo.new(0.08), {Position = UDim2.new(0, 1, 0, 2)}):Play()
			wait(.09)
			ts:Create(category.categorybutton, TweenInfo.new(0.08), {Position = UDim2.new(0, 0, 0, 0)}):Play()
			showcategories = false
			burgerX(true)
			for i,v in pairs(main.categoryhandlerscrolling:GetChildren()) do
				if v:IsA("Frame") then
					for a,b in pairs(v:GetChildren()) do
						ts:Create(b, TweenInfo.new(0.15), {ImageTransparency = 1}):Play()
						ts:Create(b.Text, TweenInfo.new(0.15), {TextTransparency = 1}):Play()
ts:Create(b.Chevron, TweenInfo.new(0.15), {TextTransparency = 1}):Play()
						wait()
					end
				end
			end
			category.categoryscrolling.Visible = true
			main.categoryhandlerscrolling.Visible = false
			categoryopendname = name.."Container"
		end)

		function category.section(name)

			local sections = {}

			sections.section = library.create("ImageLabel", {
				Name = name.."Section",
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1.000,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				Image = "rbxassetid://3570695787",
				ImageColor3 = Themes.GrayContrastColor,
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = Rect.new(100, 100, 100, 100),
				SliceScale = 0.10,
			})
			table.insert(Objects.GrayContrastColor, sections.section)
			decorate(sections.section, 10, true)

			sections.text = library.create("TextLabel", {
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1.000,
				BorderSizePixel = 0,
				LayoutOrder = -1,
				Size = UDim2.new(1, -4, 0, 19),
				Font = Enum.Font.GothamBold,
				Text = name,
				TextColor3 = Themes.TextColor,
				TextSize = 16,
				TextXAlignment = Enum.TextXAlignment.Left,
			})
			table.insert(Objects.TextColor, sections.text)

			sections.sectionlayout = library.create("UIListLayout", {
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 8),
			})

			sections.sectionpadding = library.create("UIPadding", {
				PaddingTop = UDim.new(0, 8),
				PaddingBottom = UDim.new(0, 9),
				PaddingLeft = UDim.new(0, 9),
				PaddingRight = UDim.new(0, 9),
			})

			function sections.button(name, callback, animated)

				local buttons = {}

				buttons.buttonback = library.create("Frame", {
					Name = name.."Button",
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1.000,
					Size = UDim2.new(1, 0, 0, 38),
				})

				buttons.button = library.create("ImageButton", {
					Name = name.."Button",
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1.000,
					Size = UDim2.new(1, 0, 1, 0),
					Position = UDim2.new(0.5, 0, 0.5, 0),
					AutoButtonColor = false,
					Image = "rbxassetid://3570695787",
					ImageColor3 = Themes.AccentColor,
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(100, 100, 100, 100),
					SliceScale = 0.09,
				})
				table.insert(Objects.AccentColor, buttons.button)
				decorate(buttons.button, 9, true)
				hoverBrighten(buttons.button)

				buttons.text = library.create("TextLabel", {
					Name = "Text",
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1.000,
					Position = UDim2.new(0, 13, 0, 0),
					Size = UDim2.new(1, -26, 1, 0),
					Font = Enum.Font.GothamBold,
					Text = name,
					TextColor3 = Themes.LabelColor,
					TextSize = 13,
					TextXAlignment = Enum.TextXAlignment.Left,
				})
				table.insert(Objects.LabelColor, buttons.text)

				buttons.button.MouseButton1Click:Connect(function()
					if animated ~= false then
						ts:Create(buttons.button, TweenInfo.new(0.08), {Size = UDim2.new(0.99, 0, 0.99, 0)}):Play()
						wait(.09)
						ts:Create(buttons.button, TweenInfo.new(0.08), {Size = UDim2.new(1, 0, 1, 0)}):Play()
					end

					if callback then
						callback()
					end
				end)

				register(buttons.buttonback, name, sections.section)
				buttons.buttonback.Parent = sections.section
				buttons.button.Parent = buttons.buttonback
				buttons.text.Parent = buttons.button

				return buttons

			end

			function sections.toggle(name, callback, default)

				local toggles = {}

				local toggled = false

				toggles.toggle = library.create("ImageButton", {
					Name = name.."Toggle",
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1.000,
					BorderSizePixel = 0,
					Size = UDim2.new(1, 0, 0, 38),
					AutoButtonColor = false,
					Image = "rbxassetid://3570695787",
					ImageColor3 = Themes.AccentColor,
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(100, 100, 100, 100),
					SliceScale = 0.09,
				})
				table.insert(Objects.AccentColor, toggles.toggle)
				decorate(toggles.toggle, 9, true)

				toggles.text = library.create("TextLabel", {
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1.000,
					BorderSizePixel = 0,
					Position = UDim2.new(0, 13, 0, 0),
					Size = UDim2.new(1, -80, 1, 0),
					Font = Enum.Font.GothamBold,
					Text = name,
					TextColor3 = Themes.LabelColor,
					TextSize = 13,
					TextXAlignment = Enum.TextXAlignment.Left,
				})
				table.insert(Objects.LabelColor, toggles.text)

				-- track: 40x22, radius 7 (dark when off, accent when on)
				toggles.showback = library.create("ImageLabel", {
					Name = "ToggleTrack",
					AnchorPoint = Vector2.new(1, 0.5),
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1.000,
					Position = UDim2.new(1, -13, 0.5, 0),
					Size = UDim2.new(0, 40, 0, 22),
					Image = "rbxassetid://3570695787",
					ImageColor3 = Themes.DarkContrastColor,
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(100, 100, 100, 100),
					SliceScale = 0.070,
				})

				-- knob: 18x18, radius 5
				toggles.show = library.create("ImageLabel", {
					Name = "ToggleKnob",
					AnchorPoint = Vector2.new(0, 0.5),
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1.000,
					Position = UDim2.new(0, 2, 0.5, 0),
					Size = UDim2.new(0, 18, 0, 18),
					Image = "rbxassetid://3570695787",
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(100, 100, 100, 100),
					SliceScale = 0.050,
					ImageColor3 = Themes.KnobColor,
				})

				local function render(animate)
					local info = TweenInfo.new(animate and 0.18 or 0, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
					ts:Create(toggles.show, info, {Position = toggled and UDim2.new(0, 20, 0.5, 0) or UDim2.new(0, 2, 0.5, 0)}):Play()
					ts:Create(toggles.showback, info, {ImageColor3 = toggled and Themes.ToggleColor or Themes.DarkContrastColor}):Play()
				end

				function toggles.refreshColors()
					toggles.showback.ImageColor3 = toggled and Themes.ToggleColor or Themes.DarkContrastColor
					toggles.show.ImageColor3 = Themes.KnobColor
				end
				table.insert(ToggleObjects, toggles)

				if default then
					toggled = default
					callback(default)
					render(false)
				end

				toggles.toggle.MouseButton1Click:Connect(function()
					toggled = not toggled
					render(true)
					callback(toggled)
				end)

				function toggles:ChangeState(NewState)
					toggled = NewState
					render(true)
					callback(toggled)
				end

				register(toggles.toggle, name, sections.section)
				toggles.toggle.Parent = sections.section
				toggles.text.Parent = toggles.toggle
				toggles.showback.Parent = toggles.toggle
				toggles.show.Parent = toggles.showback

				return toggles

			end

			function sections.slider(name, callback, min, max, default, changablevalue, overmax)
				
				local sliders = {}

				local Value = 0

				local connection

				sliders.background = library.create("ImageLabel", {
					Name = name.."Slider",
					BackgroundColor3 = Color3.fromRGB(248, 248, 248),
					BackgroundTransparency = 1.000,
					BorderSizePixel = 0,
					Size = UDim2.new(1, 0, 0, 50),
					Image = "rbxassetid://3570695787",
					ImageColor3 = Themes.AccentColor,
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(100, 100, 100, 100),
					SliceScale = 0.09,
				})
				table.insert(Objects.AccentColor, sliders.background)
				decorate(sliders.background, 9, true)
				register(sliders.background, name, sections.section)

				sliders.text = library.create("TextLabel", {
					Name = "Text",
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1.000,
					BorderSizePixel = 0,
					Position = UDim2.new(0, 13, 0, 6),
					Size = UDim2.new(1, -80, 0, 22),
					Font = Enum.Font.GothamBold,
					Text = name,
					TextColor3 = Themes.LabelColor,
					TextSize = 13,
					TextXAlignment = Enum.TextXAlignment.Left,
				})
				table.insert(Objects.LabelColor, sliders.text)

				if not changablevalue then 
						sliders.value = library.create("TextLabel", {
							Name = "Value",
							BackgroundColor3 = Color3.fromRGB(255, 255, 255),
							BackgroundTransparency = 1.000,
							BorderSizePixel = 0,
							Position = UDim2.new(1, -61, 0, 6),
							Size = UDim2.new(0, 48, 0, 22),
							Font = Enum.Font.GothamBold,
							Text = "0",
							TextColor3 = Themes.SubColor,
							TextSize = 12,
							TextXAlignment = Enum.TextXAlignment.Right,
						})
						table.insert(Objects.SubColor, sliders.value)
				else 
						sliders.value = library.create("TextBox", {
							Name = "Value",
							BackgroundColor3 = Color3.fromRGB(255, 255, 255),
							BackgroundTransparency = 1.000,
							BorderSizePixel = 0,
							Position = UDim2.new(1, -61, 0, 6),
							Size = UDim2.new(0, 48, 0, 22),
							Font = Enum.Font.GothamBold,
							Text = "0",
							TextColor3 = Themes.SubColor,
							TextSize = 12,
							TextXAlignment = Enum.TextXAlignment.Right,
						})
						table.insert(Objects.SubColor, sliders.value)
					sliders.value.FocusLost:Connect(function()
						if sliders.value.Text == "" then 
							sliders.value.Text = Value
						end
					end)
					sliders.value:GetPropertyChangedSignal("Text"):Connect(function()
						if not connection then
							local number = tonumber(sliders.value.Text)
							if not tonumber(number) then 
								sliders.value.Text = sliders.value.Text:gsub("%D", "")
							elseif number < min then
								Value = min
								sliders.value.Text = tostring(min)
							elseif number > max and not overmax then 
								Value = max 
								sliders.value.Text = tostring(max)
							elseif number >= max and overmax then 
								Value = number
								if Value > 10000 then 
									Value = 10000
									sliders.value.Text = tonumber(10000)
								end 
								if callback then
									callback(number)
								end
								ts:Create(sliders.inner, TweenInfo.new(0.05), {Size = UDim2.new(1, 0, 0, 5)}):Play()
								ts:create(sliders.circle, TweenInfo.new(0.05), {Position = UDim2.new(1, -7, 0, -4)}):Play()
							elseif number >= min and number <= max then 
								Value = number
								if callback then
									callback(number)
								end
								local scale = (number - min) / (max - min)
								ts:Create(sliders.inner, TweenInfo.new(0.05), {Size = UDim2.new(scale, 0, 0, 5)}):Play()
								ts:create(sliders.circle, TweenInfo.new(0.05), {Position = UDim2.new(scale, -7, 0, -4)}):Play()
							end 
						end 
					end)
				end

					sliders.slider = library.create("ImageButton", {
						BackgroundColor3 = Color3.fromRGB(255, 255, 255),
						BackgroundTransparency = 1.000,
						BorderSizePixel = 0,
						Position = UDim2.new(0, 13, 0, 35),
						Size = UDim2.new(1, -26, 0, 5),
						AutoButtonColor = false,
						Image = "rbxassetid://3570695787",
						ImageColor3 = Themes.DarkContrastColor,
						ScaleType = Enum.ScaleType.Slice,
						SliceCenter = Rect.new(100, 100, 100, 100),
						SliceScale = 0.025,
					})
					table.insert(Objects.DarkContrastColor, sliders.slider)

					sliders.inner = library.create("ImageLabel", {
						Name = "Inner",
						BackgroundColor3 = Color3.fromRGB(255, 255, 255),
						BackgroundTransparency = 1.000,
						BorderSizePixel = 0,
						Position = UDim2.new(0, 0, 0, 0),
						Size = UDim2.new(0, 0, 0, 5),
						Image = "rbxassetid://3570695787",
						ScaleType = Enum.ScaleType.Slice,
						SliceCenter = Rect.new(100, 100, 100, 100),
						SliceScale = 0.025,
						ImageColor3 = Themes.ToggleColor,
					})
					table.insert(Objects.ToggleColor, sliders.inner)

					sliders.circle = library.create("ImageLabel", {
						Name = "Circle",
						BackgroundColor3 = Color3.fromRGB(255, 255, 255),
						BackgroundTransparency = 1.000,
						Position = UDim2.new(0, -7, 0, -4),
						Size = UDim2.new(0, 14, 0, 14),
						Image = "rbxassetid://3570695787",
						ScaleType = Enum.ScaleType.Slice,
						ImageColor3 = Themes.KnobColor,
						SliceCenter = Rect.new(100, 100, 100, 100),
					})
					table.insert(Objects.KnobColor, sliders.circle)

				sliders.circletransparency = library.create("ImageLabel", {	
					Name = "CircleTrasparency",
						Visible = false,
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1.000,
					Position = UDim2.new(0.5, 0, 0.5, 0),
					Size = UDim2.new(0, 24, 0, 24),
					Image = "rbxassetid://3570695787",
					ImageTransparency = 1,
					ZIndex = 2,
					ImageColor3 = Themes.KnobColor,
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(100, 100, 100, 100),
				})
				table.insert(Objects.KnobColor, sliders.circletransparency)

				sliders.circle.MouseEnter:Connect(function()
					if not connection then 
						ts:create(sliders.circletransparency, TweenInfo.new(0.1), {ImageTransparency = 0.9}):Play()
					end
				end)

				sliders.circle.MouseLeave:Connect(function()
					if not connection then 
						ts:create(sliders.circletransparency, TweenInfo.new(0.1), {ImageTransparency = 1}):Play()
					end
				end)

				if tonumber(default) and not overmax then
					sliders.value.Text = tostring(default)
					if callback then
						callback(default)
					end
					local scale = (default - min) / (max - min)
					ts:Create(sliders.inner, TweenInfo.new(0.05), {Size = UDim2.new(scale, 0, 0, 5)}):Play()
					ts:create(sliders.circle, TweenInfo.new(0.05), {Position = UDim2.new(scale, -7, 0, -4)}):Play()
				elseif tonumber(default) and overmax then
					sliders.value.Text = tostring(default)
					if callback then
						callback(default)
					end
					local scale 
					if tonumber(default) >= max then
						scale = 1
					elseif tonumber(default) < max then 
						scale = (default - min) / (max - min)
					end
					ts:Create(sliders.inner, TweenInfo.new(0.05), {Size = UDim2.new(scale, 0, 0, 5)}):Play()
					ts:create(sliders.circle, TweenInfo.new(0.05), {Position = UDim2.new(scale, -7, 0, -4)}):Play()
				end

				local precise = (min%1 > 0)
				-- invisible 30px tall hit area so the thin track is easy to grab with a finger
				sliders.hit = library.create("TextButton", {
					Name = "Hit",
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Text = "",
					AutoButtonColor = false,
					Position = UDim2.new(0, 0, 0.5, -15),
					Size = UDim2.new(1, 0, 0, 30),
				})
				sliders.hit.Parent = sliders.slider

				local function startDrag()
					if connection then return end
					category.categoryscrolling.ScrollingEnabled = false
					ts:create(sliders.circletransparency, TweenInfo.new(0.1), {ImageTransparency = 0.7}):Play()

					connection = rs.Heartbeat:Connect(function()
						local scale = math.clamp(pointerX() - sliders.slider.AbsolutePosition.X, 0, sliders.slider.AbsoluteSize.X) / sliders.slider.AbsoluteSize.X
						if precise then
							Value = string.format("%.1f", min + ((max - min) * scale))
						else
							Value = math.floor(min + ((max - min) * scale))
						end
						sliders.value.Text = tostring(Value)

						if callback then
							callback(Value)
						end

						ts:Create(sliders.inner, TweenInfo.new(0.05), {Size = UDim2.new(scale, 0, 0, 5)}):Play()
						ts:create(sliders.circle, TweenInfo.new(0.05), {Position = UDim2.new(scale, -7, 0, -4)}):Play()
					end)

					uis.InputEnded:Connect(function(Check)
						if isPress(Check) then
							if connection then
								category.categoryscrolling.ScrollingEnabled = true
								ts:create(sliders.circletransparency, TweenInfo.new(0.1), {ImageTransparency = 1}):Play()
								connection:Disconnect()
								connection = nil
							end
						end
					end)

				end
				sliders.slider.MouseButton1Down:Connect(startDrag)
				sliders.hit.MouseButton1Down:Connect(startDrag)


				sliders.background.Parent = sections.section
				sliders.text.Parent = sliders.background
				sliders.value.Parent = sliders.background
				sliders.slider.Parent = sliders.background
				sliders.inner.Parent = sliders.slider
				sliders.circle.Parent = sliders.slider
				sliders.circletransparency.Parent = sliders.circle

				-- set the slider from code: slider:Set(50) or slider:Set(50, true) to skip the callback
				function sliders:Set(v, silent)
					v = tonumber(v) or min
					v = math.clamp(v, min, max)
					if not precise then v = math.floor(v + 0.5) end
					Value = v
					sliders.value.Text = tostring(v)
					local scale = 0
					if max > min then scale = (v - min) / (max - min) end
					sliders.inner.Size = UDim2.new(scale, 0, 0, 5)
					sliders.circle.Position = UDim2.new(scale, -7, 0, -4)
					if callback and not silent then
						callback(v)
					end
				end

				return sliders 

			end 

			function sections.textbox(name, callback, placeholder)

				local textboxes = {}

				textboxes.background = library.create("ImageLabel", {
					Name = name.."Textbox",
					BackgroundColor3 = Color3.fromRGB(248, 248, 248),
					BackgroundTransparency = 1.000,
					BorderSizePixel = 0,
					Size = UDim2.new(1, 0, 0, 38),
					Image = "rbxassetid://3570695787",
					ImageColor3 = Themes.AccentColor,
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(100, 100, 100, 100),
					SliceScale = 0.09,
				})
				table.insert(Objects.AccentColor, textboxes.background)
				decorate(textboxes.background, 9, true)
				register(textboxes.background, name, sections.section)

				textboxes.text = library.create("TextLabel", {
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1.000,
					Position = UDim2.new(0, 13, 0, 0),
					Size = UDim2.new(1, -190, 1, 0),
					Font = Enum.Font.GothamBold,
					Text = name,
					TextColor3 = Themes.LabelColor,
					TextSize = 13,
					TextXAlignment = Enum.TextXAlignment.Left,
				})
				table.insert(Objects.LabelColor, textboxes.text)

				textboxes.textboxbox = library.create("ImageLabel", {
					AnchorPoint = Vector2.new(1, 0.5),
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1.000,
					BorderSizePixel = 0,
					Position = UDim2.new(1, -13, 0.5, 0),
					Size = UDim2.new(0, 150, 0, 26),
					Image = "rbxassetid://3570695787",
					ImageColor3 = Themes.DarkContrastColor,
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(100, 100, 100, 100),
					SliceScale = 0.07,
				})
				table.insert(Objects.DarkContrastColor, textboxes.textboxbox)

				textboxes.textbox = library.create("TextBox", {
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1.000,
					Position = UDim2.new(0, 9, 0, 0),
					Size = UDim2.new(1, -18, 1, 0),
					Font = Enum.Font.GothamBold,
					PlaceholderText = "",
					Text = "",
					TextColor3 = Themes.TextColor,
					TextSize = 12,
					TextXAlignment = Enum.TextXAlignment.Left,
					ClearTextOnFocus = false,
				})
				table.insert(Objects.TextColor, textboxes.textbox)

				if placeholder then
					textboxes.textbox.PlaceholderText = placeholder
				end

				textboxes.textbox.FocusLost:Connect(function()
					local text = textboxes.textbox.Text

					if callback then
						callback(text)
					end
				end)

				textboxes.background.Parent = sections.section
				textboxes.text.Parent = textboxes.background
				textboxes.textboxbox.Parent = textboxes.background
				textboxes.textbox.Parent = textboxes.textboxbox

				return textboxes

			end

			function sections.label(name)

				local labels = {}

				labels.background = library.create("ImageLabel", {
					Name = name.."Label",
					BackgroundColor3 = Color3.fromRGB(248, 248, 248),
					BackgroundTransparency = 1.000,
					BorderSizePixel = 0,
					Size = UDim2.new(1, 0, 0, 38),
					Image = "rbxassetid://3570695787",
					ImageColor3 = Themes.AccentColor,
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(100, 100, 100, 100),
					SliceScale = 0.09,
				})
				table.insert(Objects.AccentColor, labels.background)
				decorate(labels.background, 9, true)
				register(labels.background, name, sections.section)

				labels.text = library.create("TextLabel", {
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1.000,
					Position = UDim2.new(0, 13, 0, 0),
					Size = UDim2.new(1, -26, 1, 0),
					Font = Enum.Font.GothamBold,
					TextColor3 = Themes.LabelColor,
					TextSize = 13,
					Text = name,
					TextXAlignment = Enum.TextXAlignment.Left,
				})
				table.insert(Objects.LabelColor, labels.text)

				labels.background.Parent = sections.section
				labels.text.Parent = labels.background

				return labels

			end

			function sections.keybind(name, callback, default)

				local keybinds = {}

				local bind = nil

				local changing

				local inputconnection

				local checkconnection
					keybinds.background = library.create("ImageLabel", {
						Name = name.."KeyBind",
						BackgroundColor3 = Color3.fromRGB(248, 248, 248),
						BackgroundTransparency = 1.000,
						BorderSizePixel = 0,
						Size = UDim2.new(1, 0, 0, 38),
						Image = "rbxassetid://3570695787",
						ImageColor3 = Themes.AccentColor,
						ScaleType = Enum.ScaleType.Slice,
						SliceCenter = Rect.new(100, 100, 100, 100),
						SliceScale = 0.09,
					})
					table.insert(Objects.AccentColor, keybinds.background)
					decorate(keybinds.background, 9, true)
					register(keybinds.background, name, sections.section)

					keybinds.text = library.create("TextLabel", {
						Name = "Text",
						BackgroundColor3 = Color3.fromRGB(255, 255, 255),
						BackgroundTransparency = 1.000,
						BorderSizePixel = 0,
						Position = UDim2.new(0, 13, 0, 0),
						Size = UDim2.new(1, -190, 1, 0),
						Font = Enum.Font.GothamBold,
						Text = name,
						TextColor3 = Themes.LabelColor,
						TextSize = 13,
						TextXAlignment = Enum.TextXAlignment.Left,
					})
					table.insert(Objects.LabelColor, keybinds.text)

					keybinds.keybind = library.create("ImageButton", {
						Name = "Button",
						AnchorPoint = Vector2.new(1, 0.5),
						BackgroundColor3 = Color3.fromRGB(255, 255, 255),
						BackgroundTransparency = 1.000,
						BorderSizePixel = 0,
						Position = UDim2.new(1, -13, 0.5, 0),
						Size = UDim2.new(0, 30, 0, 26),
						AutoButtonColor = false,
						Image = "rbxassetid://3570695787",
						ImageColor3 = Themes.DarkContrastColor,
						ScaleType = Enum.ScaleType.Slice,
						SliceCenter = Rect.new(100, 100, 100, 100),
						SliceScale = 0.07,
					})
					table.insert(Objects.DarkContrastColor, keybinds.keybind)

					keybinds.key = library.create("TextLabel", {
						BackgroundColor3 = Color3.fromRGB(255, 255, 255),
						BackgroundTransparency = 1.000,
						BorderSizePixel = 0,
						Position = UDim2.new(0, 0, 0, 0),
						Size = UDim2.new(1, 0, 1, 0),
						Font = Enum.Font.GothamBold,
						Text = "None",
						TextColor3 = Themes.TextColor,
						TextSize = 12,
					})
					table.insert(Objects.TextColor, keybinds.key)

					-- the key box is as wide as its text (min 30, 9px padding each side)
					local function fitKey()
						local w = txts:GetTextSize(keybinds.key.Text, 12, Enum.Font.GothamBold, Vector2.new(1000, 26)).X
						keybinds.keybind.Size = UDim2.new(0, math.max(30, w + 18), 0, 26)
					end
					keybinds.key:GetPropertyChangedSignal("Text"):Connect(fitKey)
					fitKey()

					keybinds.background.Parent = sections.section
					keybinds.keybind.Parent = keybinds.background
					keybinds.text.Parent = keybinds.background
					keybinds.key.Parent = keybinds.keybind

				if default then 
					bind = default 
					keybinds.key.Text = bind.Name
				end 

				keybinds.keybind.MouseButton1Click:Connect(function()
					changing = true
					keybinds.key.Text = "..."
					connection = uis.InputBegan:Connect(function(i)
						if i.UserInputType.Name == "Keyboard" and i.KeyCode ~= Enum.KeyCode.Backspace then
							keybinds.key.Text = i.KeyCode.Name
							bind = i.KeyCode
							if connection then
								connection:Disconnect()
								connection = nil
								wait(.1)
								changing = false
							end
						elseif i.KeyCode == Enum.KeyCode.Backspace then
							keybinds.key.Text = "None"
							bind = nil
							if connection then
								connection:Disconnect()
								connection = nil 
								wait(.1)
								changing = false
							end
						end
					end)
				end)

				inputconnection = uis.InputBegan:Connect(function(i, GPE)
					if bind and i.KeyCode == bind and not GPE and not connection then
						if callback and not changing then
							callback(i.KeyCode)
						end
					end
				end)

				checkconnection = game:GetService("CoreGui").ChildRemoved:Connect(function(child)
					if child.Name == "Azure" then 
						if inputconnection then
							inputconnection:Disconnect()
							inputconnection = nil
						end
						if checkconnection then 
							checkconnection:Disconnect()
							checkconnection = nil
						end 
					end 
				end)


				return keybinds

			end

			function sections.dropdown(name, callback, options, playerlist, search, beforeopen)
				local ddret
				if search then 
					
					local tableA = {}

					local dropdowns = {}
					ddret = dropdowns

					local listopend = false

					local SearchLock = true

					local selectedvalue 

					if options and not playerlist then
						tableA = {}
						tableA = options
					elseif options and playerlist then 
						tableA = {}
						for i,v in pairs(options) do 
							table.insert(tableA, v)
						end 
						local list = game:GetService("Players")
						for a,b in pairs(list:GetChildren()) do 
							if b:IsA("Player") then
								table.insert(tableA, b.Name)
							end 
						end
					elseif not options and playerlist then 
						tableA = {}
						local list = game:GetService("Players")
						for a,b in pairs(list:GetChildren()) do 
							if b:IsA("Player") then
								table.insert(tableA, b.Name)
							end 
						end
					end

					dropdowns.background = library.create("ImageLabel", {
						Name = name.."DropDown",
						BackgroundColor3 = Color3.fromRGB(255, 255, 255),
						BackgroundTransparency = 1.000,
						BorderSizePixel = 0,
						Size = UDim2.new(1, 0, 0, 38),
						Image = "rbxassetid://3570695787",
						ImageColor3 = Themes.AccentColor,
						ScaleType = Enum.ScaleType.Slice,
						SliceCenter = Rect.new(100, 100, 100, 100),
						SliceScale = 0.09,
					})
					dropdowns.background.ClipsDescendants = true
					table.insert(Objects.AccentColor, dropdowns.background)
					decorate(dropdowns.background, 9, true)

					dropdowns.background2 = library.create("ImageLabel", {
						Name = "Background",
						BackgroundColor3 = Color3.fromRGB(255, 255, 255),
						BackgroundTransparency = 1.000,
						BorderSizePixel = 0,
						Size = UDim2.new(1, 0, 0, 38),
						ImageTransparency = 1,
					})

					dropdowns.textbox = library.create("TextBox", {
						Active = false,
						BackgroundColor3 = Color3.fromRGB(248, 248, 248),
						BackgroundTransparency = 1.000,
						BorderSizePixel = 0,
						Position = UDim2.new(0, 13, 0, 0),
						Selectable = false,
						Size = UDim2.new(1, -60, 1, 0),
						Font = Enum.Font.GothamBold,
						TextColor3 = Themes.LabelColor,
						TextSize = 13,
						Text = name,
						TextXAlignment = Enum.TextXAlignment.Left,
					})
					table.insert(Objects.LabelColor, dropdowns.textbox)
	
					dropdowns.arrow = library.create("ImageButton", {
						Name = "Arrow",
						BackgroundColor3 = Color3.fromRGB(248, 248, 248),
						BackgroundTransparency = 1.000,
						BorderSizePixel = 0,
						Position = UDim2.new(1, -44, 0, 0),
						Size = UDim2.new(0, 44, 1, 0),
						AutoButtonColor = false,
						ImageTransparency = 1,
						Image = "http://www.roblox.com/asset/?id=5054982349",
					})

					dropdowns.chevron = library.create("ImageLabel", {
            Name = "Chevron",
            AnchorPoint = Vector2.new(1, 0.5),
            BackgroundTransparency = 1.000,
            BorderSizePixel = 0,
            Position = UDim2.new(1, -8, 0.5, 0),
            Size = UDim2.new(0, 28, 0, 28),
            Rotation = 90,
            ImageColor3 = Themes.TextColor,
            Image = "http://www.roblox.com/asset/?id=5054982349",
          })
          table.insert(Objects.TextColor, dropdowns.chevron)

					dropdowns.backgroundlist = library.create("ImageLabel", {
						Name = "Backgroundlist",
						BackgroundColor3 = Color3.fromRGB(248, 248, 248),
						BackgroundTransparency = 1.000,
						BorderSizePixel = 0,
						Position = UDim2.new(0, 6, 0, 42),
						Size = UDim2.new(1, -12, 0, 0),
						ZIndex = 2,
						ImageTransparency = 1,
					})

					dropdowns.list = library.create("ScrollingFrame", {
						BackgroundColor3 = Color3.fromRGB(29, 29, 35),
						BackgroundTransparency = 1.000,
						BorderSizePixel = 0,
						Size = UDim2.new(1, 0, 1, 0),
						ZIndex = 2,
						CanvasSize = UDim2.new(0, 0, 0, 0),
						AutomaticCanvasSize = Enum.AutomaticSize.Y,
						ScrollBarThickness = 3,
						ScrollBarImageColor3 = Color3.fromRGB(150, 158, 176),
						ScrollBarImageTransparency = 1,
						VerticalScrollBarInset = Enum.ScrollBarInset.Always,
					})

					dropdowns.listlayout = library.create("UIListLayout", {
						SortOrder = Enum.SortOrder.LayoutOrder,
						Padding = UDim.new(0, 4),
					})

					dropdowns.listpadding = library.create("UIPadding", {
						PaddingBottom = UDim.new(0, 0),
						PaddingLeft = UDim.new(0, 0),
						PaddingRight = UDim.new(0, 3),
						PaddingTop = UDim.new(0, 0),
					})

					-- scrollbar only shows while scrolling
					local barTween
					local barTick = 0
					dropdowns.list:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
						barTick = barTick + 1
						local mine = barTick
						if barTween then barTween:Cancel() end
						dropdowns.list.ScrollBarImageTransparency = 0
						delay(0.7, function()
							if mine == barTick then
								barTween = ts:Create(dropdowns.list, TweenInfo.new(0.25), {ScrollBarImageTransparency = 1})
								barTween:Play()
							end
						end)
					end)

					local function HideShowList()
						local listH = math.min(math.max(#tableA * 36 - 4, 0), 160)
						dropdowns.backgroundlist.Size = UDim2.new(1, -12, 0, listH)
						ts:Create(dropdowns.chevron, TweenInfo.new(0.15), {Rotation = listopend and 0 or 90}):Play()
						ts:Create(dropdowns.background, TweenInfo.new(0.15), {Size = UDim2.new(1, 0, 0, listopend and (42 + listH + 6) or 38)}):Play()
					end

					local function recolor()
						for _, b in pairs(dropdowns.list:GetChildren()) do
							if b:IsA("ImageButton") then
								local t = b:FindFirstChildOfClass("TextLabel")
								if t then
									t.TextColor3 = Themes.LabelColor
									local on = (selectedvalue ~= nil and t.Text == selectedvalue) or b:GetAttribute("hov") == true
									b.BackgroundColor3 = on and brighten(Themes.AccentColor, 1.18) or Themes.DarkContrastColor
								end
								local st = b:FindFirstChildOfClass("UIStroke")
								if st then st.Color = Themes.BorderColor end
							end
						end
					end
					table.insert(Refreshers, recolor)

					local function RefreshList()

						for a, b in pairs(dropdowns.list:GetChildren()) do
							if b:IsA("ImageButton") then
								b:Destroy()
							end
						end

						for i, v in pairs(tableA) do
							local button = library.create("ImageButton", {
								Name = string.lower(v),
								BackgroundColor3 = Themes.DarkContrastColor,
								BackgroundTransparency = 0,
								BorderSizePixel = 0,
								Size = UDim2.new(1, 0, 0, 32),
								ZIndex = 2,
								AutoButtonColor = false,
								Image = "",
							})

							local bcorner = Instance.new("UICorner")
							bcorner.CornerRadius = UDim.new(0, 8)
							bcorner.Parent = button
							local bstroke = Instance.new("UIStroke")
							bstroke.Thickness = 1
							bstroke.Color = Themes.BorderColor
							bstroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
							bstroke.Parent = button

							local buttontext = library.create("TextLabel", {
								BackgroundColor3 = Color3.fromRGB(255, 255, 255),
								BackgroundTransparency = 1.000,
								BorderSizePixel = 0,
								Position = UDim2.new(0, 10, 0, 0),
								Size = UDim2.new(1, -10, 1, 0),
								ZIndex = 2,
								Font = Enum.Font.GothamBold,
								Text = v,
								TextColor3 = Themes.LabelColor,
								TextSize = 13,
								TextXAlignment = Enum.TextXAlignment.Left,
							})

							button.MouseEnter:Connect(function()
								button:SetAttribute("hov", true)
								ts:Create(button, TweenInfo.new(0.1), {BackgroundColor3 = brighten(Themes.AccentColor, 1.18)}):Play()
							end)
							button.MouseLeave:Connect(function()
								button:SetAttribute("hov", false)
								local sel = selectedvalue ~= nil and buttontext.Text == selectedvalue
								ts:Create(button, TweenInfo.new(0.1), {BackgroundColor3 = sel and brighten(Themes.AccentColor, 1.18) or Themes.DarkContrastColor}):Play()
							end)

							button.Parent = dropdowns.list
							buttontext.Parent = button

							button.MouseButton1Click:Connect(function()
								if listopend then

									listopend = not listopend
									dropdowns.textbox.Text = v
									selectedvalue = v
									recolor()

									HideShowList()

									if callback then
										callback(v)
									end
								end
							end)
						end
						recolor()
					end

					local Found = {}
					local searchtable = {}

					for f,h in pairs(tableA) do
						table.insert(searchtable, string.lower(h))
					end

					RefreshList()

					dropdowns.textbox.Focused:Connect(function()
						SearchLock = false
						if not listopend then 
							if beforeopen then 
								local newtable = beforeopen()
								tableA = newtable
								for f,h in pairs(tableA) do
									table.insert(searchtable, string.lower(h))
								end
							end
							if options and playerlist then 
								tableA = {}
								for i,v in pairs(options) do 
									table.insert(tableA, v)
								end 
								local list = game:GetService("Players")
								for a,b in pairs(list:GetChildren()) do 
									if b:IsA("Player") then
										table.insert(tableA, b.Name)
									end 
								end
							elseif not options and playerlist then 
								tableA = {}
								local list = game:GetService("Players")
								for i,v in pairs(list:GetChildren()) do 
									if v:IsA("Player") then
										table.insert(tableA, v.Name)
									end
								end
							end
							listopend = not listopend
							HideShowList()
							RefreshList()
						end
					end)

					dropdowns.arrow.MouseButton1Click:Connect(function()
						listopend = not listopend
						if beforeopen then 
							local newtable = beforeopen()
							tableA = newtable
							for f,h in pairs(tableA) do
								table.insert(searchtable, string.lower(h))
							end
						end
						if options and playerlist then 
							tableA = {}
							for i,v in pairs(options) do 
								table.insert(tableA, v)
							end 
							local list = game:GetService("Players")
							for a,b in pairs(list:GetChildren()) do 
								if b:IsA("Player") then
									table.insert(tableA, b.Name)
								end 
							end
						elseif not options and playerlist then 
							tableA = {}
							local list = game:GetService("Players")
							for i,v in pairs(list:GetChildren()) do 
								if v:IsA("Player") then
									table.insert(tableA, v.Name)
								end
							end
						end
						HideShowList()
						RefreshList()
					end)

					local function Edit()
						for i in pairs(Found) do
							Found[i] = nil
						end
						for h, l in pairs(dropdowns.list:GetChildren()) do
							if not l:IsA("UIListLayout") and not l:IsA("UIPadding") then
								l.Visible = false
							end
						end
						dropdowns.textbox.Text = string.lower(dropdowns.textbox.Text)
					end

					local function Search()
						local Results = {}
						local num
						for i, v in pairs(searchtable) do
							if string.find(v, dropdowns.textbox.Text) then
								table.insert(Found, v)
							end
						end
						for a, b in pairs(dropdowns.list:GetChildren()) do
							for c, d in pairs(Found) do
								if d == b.Name then
									b.Visible = true
								end
							end
						end
						for p, n in pairs(dropdowns.list:GetChildren()) do
							if not n:IsA("UIListLayout") and not n:IsA("UIPadding") and n.Visible == true then
								table.insert(Results, n)
								for c, d in pairs(Results) do
									num = c
								end
							end
						end
					end

					local function Nil()
						for i, v in pairs(dropdowns.list:GetChildren()) do
							if not v:IsA("UIListLayout") and not v:IsA("UIPadding") and v.Visible == false then
								v.Visible = true
							end 
						end
					end

					dropdowns.textbox.Changed:connect(function()
						if not SearchLock then
							Edit()
							Search()
						end
						if dropdowns.textbox.Text == "" then
							Nil()
						end
					end)

					dropdowns.textbox.FocusLost:connect(function()
						SearchLock = true
						if dropdowns.textbox.Text == "" then
							SearchLock = true
							Nil()
							dropdowns.textbox.Text = name
						end
					end)

					function dropdowns:Set(v, silent)
						selectedvalue = v
						dropdowns.textbox.Text = tostring(v)
						recolor()
						if callback and not silent then
							callback(v)
						end
					end

					register(dropdowns.background, name, sections.section)
					dropdowns.background.Parent = sections.section
					dropdowns.background2.Parent = dropdowns.background
					dropdowns.arrow.Parent = dropdowns.background2
					dropdowns.chevron.Parent = dropdowns.background2
					dropdowns.textbox.Parent = dropdowns.background2
					dropdowns.backgroundlist.Parent = dropdowns.background
					dropdowns.list.Parent = dropdowns.backgroundlist
					dropdowns.listlayout.Parent = dropdowns.list
					dropdowns.listpadding.Parent = dropdowns.list

				else

					local dropdowns = {}
					ddret = dropdowns
					
					local tableA = {}

					local listopend = false

					local SearchLock = true

					local selectedvalue 

					if options and not playerlist then
						tableA = {}
						tableA = options
					elseif options and playerlist then 
						tableA = {}
						for i,v in pairs(options) do 
							table.insert(tableA, v)
						end 
						local list = game:GetService("Players")
						for a,b in pairs(list:GetChildren()) do 
							if b:IsA("Player") then
								table.insert(tableA, b.Name)
							end 
						end
					elseif not options and playerlist then 
						tableA = {}
						local list = game:GetService("Players")
						for a,b in pairs(list:GetChildren()) do 
							if b:IsA("Player") then
								table.insert(tableA, b.Name)
							end 
						end
					end

					dropdowns.background = library.create("ImageLabel", {
						Name = name.."DropDown",
						BackgroundColor3 = Color3.fromRGB(255, 255, 255),
						BackgroundTransparency = 1.000,
						BorderSizePixel = 0,
						Size = UDim2.new(1, 0, 0, 38),
						Image = "rbxassetid://3570695787",
						ImageColor3 = Themes.AccentColor,
						ScaleType = Enum.ScaleType.Slice,
						SliceCenter = Rect.new(100, 100, 100, 100),
						SliceScale = 0.09,
					})
					dropdowns.background.ClipsDescendants = true
					table.insert(Objects.AccentColor, dropdowns.background)
					decorate(dropdowns.background, 9, true)

					dropdowns.background2 = library.create("ImageButton", {
						Name = "Background",
						BackgroundColor3 = Color3.fromRGB(255, 255, 255),
						BackgroundTransparency = 1.000,
						BorderSizePixel = 0,
						Size = UDim2.new(1, 0, 0, 38),
						ImageTransparency = 1,
						AutoButtonColor = false,
					})

					dropdowns.textbox = library.create("TextLabel", {
						Active = false,
						BackgroundColor3 = Color3.fromRGB(248, 248, 248),
						BackgroundTransparency = 1.000,
						BorderSizePixel = 0,
						Position = UDim2.new(0, 13, 0, 0),
						Selectable = false,
						Size = UDim2.new(0.5, 0, 1, 0),
						Font = Enum.Font.GothamBold,
						TextColor3 = Themes.LabelColor,
						TextSize = 13,
						Text = name,
						TextXAlignment = Enum.TextXAlignment.Left,
					})
					table.insert(Objects.LabelColor, dropdowns.textbox)

					dropdowns.value = library.create("TextLabel", {
						Name = "Value",
						BackgroundTransparency = 1.000,
						BorderSizePixel = 0,
						AnchorPoint = Vector2.new(1, 0),
						Position = UDim2.new(1, -40, 0, 0),
						Size = UDim2.new(0.4, 0, 1, 0),
						Font = Enum.Font.GothamBold,
						Text = "",
						TextColor3 = Themes.SubColor,
						TextSize = 12,
						TextXAlignment = Enum.TextXAlignment.Right,
					})
					table.insert(Objects.SubColor, dropdowns.value)
	
					dropdowns.arrow = library.create("ImageButton", {
						Name = "Arrow",
						BackgroundColor3 = Color3.fromRGB(248, 248, 248),
						BackgroundTransparency = 1.000,
						BorderSizePixel = 0,
						Position = UDim2.new(1, -44, 0, 0),
						Size = UDim2.new(0, 44, 1, 0),
						AutoButtonColor = false,
						ImageTransparency = 1,
						Image = "http://www.roblox.com/asset/?id=5054982349",
					})

					dropdowns.chevron = library.create("ImageLabel", {
            Name = "Chevron",
            AnchorPoint = Vector2.new(1, 0.5),
            BackgroundTransparency = 1.000,
            BorderSizePixel = 0,
            Position = UDim2.new(1, -8, 0.5, 0),
            Size = UDim2.new(0, 28, 0, 28),
            Rotation = 90,
            ImageColor3 = Themes.TextColor,
            Image = "http://www.roblox.com/asset/?id=5054982349",
          })
          table.insert(Objects.TextColor, dropdowns.chevron)

					dropdowns.backgroundlist = library.create("ImageLabel", {
						Name = "Backgroundlist",
						BackgroundColor3 = Color3.fromRGB(248, 248, 248),
						BackgroundTransparency = 1.000,
						BorderSizePixel = 0,
						Position = UDim2.new(0, 6, 0, 42),
						Size = UDim2.new(1, -12, 0, 0),
						ZIndex = 2,
						ImageTransparency = 1,
					})

					dropdowns.list = library.create("ScrollingFrame", {
						BackgroundColor3 = Color3.fromRGB(29, 29, 35),
						BackgroundTransparency = 1.000,
						BorderSizePixel = 0,
						Size = UDim2.new(1, 0, 1, 0),
						ZIndex = 2,
						CanvasSize = UDim2.new(0, 0, 0, 0),
						AutomaticCanvasSize = Enum.AutomaticSize.Y,
						ScrollBarThickness = 3,
						ScrollBarImageColor3 = Color3.fromRGB(150, 158, 176),
						ScrollBarImageTransparency = 1,
						VerticalScrollBarInset = Enum.ScrollBarInset.Always,
					})

					dropdowns.listlayout = library.create("UIListLayout", {
						SortOrder = Enum.SortOrder.LayoutOrder,
						Padding = UDim.new(0, 4),
					})

					dropdowns.listpadding = library.create("UIPadding", {
						PaddingBottom = UDim.new(0, 0),
						PaddingLeft = UDim.new(0, 0),
						PaddingRight = UDim.new(0, 3),
						PaddingTop = UDim.new(0, 0),
					})

					-- scrollbar only shows while scrolling
					local barTween
					local barTick = 0
					dropdowns.list:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
						barTick = barTick + 1
						local mine = barTick
						if barTween then barTween:Cancel() end
						dropdowns.list.ScrollBarImageTransparency = 0
						delay(0.7, function()
							if mine == barTick then
								barTween = ts:Create(dropdowns.list, TweenInfo.new(0.25), {ScrollBarImageTransparency = 1})
								barTween:Play()
							end
						end)
					end)

					local function HideShowList()
						local listH = math.min(math.max(#tableA * 36 - 4, 0), 160)
						dropdowns.backgroundlist.Size = UDim2.new(1, -12, 0, listH)
						ts:Create(dropdowns.chevron, TweenInfo.new(0.15), {Rotation = listopend and 0 or 90}):Play()
						ts:Create(dropdowns.background, TweenInfo.new(0.15), {Size = UDim2.new(1, 0, 0, listopend and (42 + listH + 6) or 38)}):Play()
					end

					local function recolor()
						for _, b in pairs(dropdowns.list:GetChildren()) do
							if b:IsA("ImageButton") then
								local t = b:FindFirstChildOfClass("TextLabel")
								if t then
									t.TextColor3 = Themes.LabelColor
									local on = (selectedvalue ~= nil and t.Text == selectedvalue) or b:GetAttribute("hov") == true
									b.BackgroundColor3 = on and brighten(Themes.AccentColor, 1.18) or Themes.DarkContrastColor
								end
								local st = b:FindFirstChildOfClass("UIStroke")
								if st then st.Color = Themes.BorderColor end
							end
						end
					end
					table.insert(Refreshers, recolor)

					local function RefreshList()

						for a, b in pairs(dropdowns.list:GetChildren()) do
							if b:IsA("ImageButton") then
								b:Destroy()
							end
						end

						for i, v in pairs(tableA) do
							local button = library.create("ImageButton", {
								Name = string.lower(v),
								BackgroundColor3 = Themes.DarkContrastColor,
								BackgroundTransparency = 0,
								BorderSizePixel = 0,
								Size = UDim2.new(1, 0, 0, 32),
								ZIndex = 2,
								AutoButtonColor = false,
								Image = "",
							})

							local bcorner = Instance.new("UICorner")
							bcorner.CornerRadius = UDim.new(0, 8)
							bcorner.Parent = button
							local bstroke = Instance.new("UIStroke")
							bstroke.Thickness = 1
							bstroke.Color = Themes.BorderColor
							bstroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
							bstroke.Parent = button

							local buttontext = library.create("TextLabel", {
								BackgroundColor3 = Color3.fromRGB(255, 255, 255),
								BackgroundTransparency = 1.000,
								BorderSizePixel = 0,
								Position = UDim2.new(0, 10, 0, 0),
								Size = UDim2.new(1, -10, 1, 0),
								ZIndex = 2,
								Font = Enum.Font.GothamBold,
								Text = v,
								TextColor3 = Themes.LabelColor,
								TextSize = 13,
								TextXAlignment = Enum.TextXAlignment.Left,
							})

							button.MouseEnter:Connect(function()
								button:SetAttribute("hov", true)
								ts:Create(button, TweenInfo.new(0.1), {BackgroundColor3 = brighten(Themes.AccentColor, 1.18)}):Play()
							end)
							button.MouseLeave:Connect(function()
								button:SetAttribute("hov", false)
								local sel = selectedvalue ~= nil and buttontext.Text == selectedvalue
								ts:Create(button, TweenInfo.new(0.1), {BackgroundColor3 = sel and brighten(Themes.AccentColor, 1.18) or Themes.DarkContrastColor}):Play()
							end)

							button.Parent = dropdowns.list
							buttontext.Parent = button

							button.MouseButton1Click:Connect(function()
								if listopend then

									listopend = not listopend
									dropdowns.value.Text = v
									selectedvalue = v
									recolor()

									HideShowList()

									if callback then
										callback(v)
									end
								end
							end)
						end
						recolor()
					end

					RefreshList()

					dropdowns.arrow.MouseButton1Click:Connect(function()
						listopend = not listopend
						if beforeopen then 
							local newtable = beforeopen()
							tableA = newtable
							RefreshList()
						end
						if options and playerlist then 
							tableA = {}
							for i,v in pairs(options) do 
								table.insert(tableA, v)
							end 
							local list = game:GetService("Players")
							for a,b in pairs(list:GetChildren()) do 
								if b:IsA("Player") then
									table.insert(tableA, b.Name)
								end 
							end
						elseif not options and playerlist then 
							tableA = {}
							local list = game:GetService("Players")
							for a,b in pairs(list:GetChildren()) do 
								if b:IsA("Player") then
									table.insert(tableA, b.Name)
								end 
							end
						end
						HideShowList()
					end)

					dropdowns.background2.MouseButton1Click:Connect(function()
						listopend = not listopend
						if beforeopen then 
							local newtable = beforeopen()
							tableA = newtable
							RefreshList()
						end
						if options and playerlist then 
							tableA = {}
							for i,v in pairs(options) do 
								table.insert(tableA, v)
							end 
							local list = game:GetService("Players")
							for a,b in pairs(list:GetChildren()) do 
								if b:IsA("Player") then
									table.insert(tableA, b.Name)
								end 
							end
						elseif not options and playerlist then 
							tableA = {}
							local list = game:GetService("Players")
							for a,b in pairs(list:GetChildren()) do 
								if b:IsA("Player") then
									table.insert(tableA, b.Name)
								end 
							end
						end
						HideShowList()
					end)

					function dropdowns:Set(v, silent)
						selectedvalue = v
						dropdowns.value.Text = tostring(v)
						recolor()
						if callback and not silent then
							callback(v)
						end
					end

					register(dropdowns.background, name, sections.section)
					dropdowns.background.Parent = sections.section
					dropdowns.background2.Parent = dropdowns.background
					dropdowns.arrow.Parent = dropdowns.background2
					dropdowns.chevron.Parent = dropdowns.background2
					dropdowns.value.Parent = dropdowns.background2
					dropdowns.textbox.Parent = dropdowns.background2
					dropdowns.backgroundlist.Parent = dropdowns.background
					dropdowns.list.Parent = dropdowns.backgroundlist
					dropdowns.listlayout.Parent = dropdowns.list
					dropdowns.listpadding.Parent = dropdowns.list

				end 

				return ddret

			end 

			function sections.colorpicker(name, callback, default, opacitydefault)

				local colorpickers = {}

				local pickeropen = false

				colorpickers.background = library.create("ImageLabel", {
					Name = name.."ColorPicker",
					BackgroundColor3 = Color3.fromRGB(248, 248, 248),
					BackgroundTransparency = 1.000,
					BorderSizePixel = 0,
					Size = UDim2.new(1, 0, 0, 38),
					Image = "rbxassetid://3570695787",
					ImageColor3 = Themes.AccentColor,
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(100, 100, 100, 100),
					SliceScale = 0.09,
				})
				table.insert(Objects.AccentColor, colorpickers.background)
				decorate(colorpickers.background, 9, true)
				register(colorpickers.background, name, sections.section)

				colorpickers.text = library.create("TextLabel", {
					Name = "Text",
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1.000,
					BorderSizePixel = 0,
					Position = UDim2.new(0, 13, 0, 0),
					Size = UDim2.new(1, -90, 1, 0),
					Font = Enum.Font.GothamBold,
					Text = name,
					TextColor3 = Themes.LabelColor,
					TextSize = 13,
					TextXAlignment = Enum.TextXAlignment.Left,
				})
				table.insert(Objects.LabelColor, colorpickers.text)

				-- swatch: 48x24 with a 2px track-coloured border (44x20 fill + 2px stroke outside)
				colorpickers.button = library.create("ImageButton", {
					Name = "Button",
					AnchorPoint = Vector2.new(1, 0.5),
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1.000,
					BorderSizePixel = 0,
					Position = UDim2.new(1, -15, 0.5, 0),
					Size = UDim2.new(0, 44, 0, 20),
					AutoButtonColor = false,
					Image = "rbxassetid://3570695787",
					ImageColor3 = Color3.fromRGB(255,255,255),
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(100, 100, 100, 100),
					SliceScale = 0.05,
				})
				do
					colorpickers.button.Image = ""
		local function swSync()
			colorpickers.button.BackgroundColor3 = colorpickers.button.ImageColor3
			colorpickers.button.BackgroundTransparency = colorpickers.button.ImageTransparency
		end
		swSync()
		colorpickers.button:GetPropertyChangedSignal("ImageColor3"):Connect(swSync)
		colorpickers.button:GetPropertyChangedSignal("ImageTransparency"):Connect(swSync)
		local swCorner = Instance.new("UICorner")
					swCorner.CornerRadius = UDim.new(0, 5)
					swCorner.Parent = colorpickers.button
					local swStroke = Instance.new("UIStroke")
					swStroke.Thickness = 2
					swStroke.Color = Themes.DarkContrastColor
					swStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
					swStroke.Parent = colorpickers.button
					table.insert(Objects.TrackStroke, swStroke)
				end

				colorpickers.framebackground = library.create("Frame", {
					Name = "colorframe",
					BackgroundColor3 = Color3.fromRGB(46, 46, 54),
					BackgroundTransparency = 1.000,
					BorderSizePixel = 0,
					ClipsDescendants = true,
					Position = UDim2.new(1, 8, 0, 0),
					Size = UDim2.new(0, 0, 0, 265),
				})
				colorpickers.framebackground.ClipsDescendants = true

				colorpickers.frame = library.create("ImageLabel", {
					Name = "MainFrame",
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1.000,
					Size = UDim2.new(0, 220, 0, 265),
					Image = "rbxassetid://3570695787",
					ImageColor3 = Themes.BackgroundColor,
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(100, 100, 100, 100),
					SliceScale = 0.060,
				})
				table.insert(Objects.BackgroundColor, colorpickers.frame)

				colorpickers.huepicker = library.create("ImageButton", {
					Name = "HuePicker",
					BackgroundColor3 = Color3.fromRGB(46, 46, 54),
					BackgroundTransparency = 1.000,
					BorderSizePixel = 0,
					Position = UDim2.new(0, 183, 0, 20),
					Size = UDim2.new(0, 17, 0, 150),
					ZIndex = 2,
					AutoButtonColor = false,
					Image = "http://www.roblox.com/asset/?id=5118428654",
				})

				colorpickers.huerounder = library.create("ImageLabel", {
					Name = "HueRounder",
					BackgroundColor3 = Color3.fromRGB(46, 46, 54),
					BackgroundTransparency = 1.000,
					BorderColor3 = Color3.fromRGB(27, 42, 53),
					BorderSizePixel = 0,
					Size = UDim2.new(1, 0, 1, 0),
					ZIndex = 2,
					Image = "rbxassetid://4695575676",
					ImageColor3 = Color3.fromRGB(40, 40, 40),
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(128, 128, 128, 128),
					SliceScale = 0.080,
				})
				table.insert(Objects.BackgroundColor, colorpickers.huerounder)

				colorpickers.huering = library.create("ImageLabel", {
					Name = "HueRing",
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1.000,
					Position = UDim2.new(0.147, 0, 0, -6),
					Size = UDim2.new(0, 12, 0, 12),
					SizeConstraint = Enum.SizeConstraint.RelativeYY,
					ZIndex = 5,
					Image = "http://www.roblox.com/asset/?id=5674514673",
				})

				colorpickers.darknesspicker = library.create("ImageButton", {
					Name = "DarknessPicker",
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BorderColor3 = Color3.fromRGB(221, 221, 221),
					BorderSizePixel = 0,
					Position = UDim2.new(0, 20, 0, 20),
					Size = UDim2.new(0, 150, 0, 150),
					AutoButtonColor = false,
					Image = "rbxassetid://5113592272",
					ImageColor3 = Color3.fromRGB(255, 0, 0),
				})

				colorpickers.darknesslight = library.create("ImageLabel", {
					Name = "Light",
					BackgroundTransparency = 1.000,
					BorderSizePixel = 0,
					Size = UDim2.new(1, 0, 1, 0),
					Image = "rbxassetid://5113600420",
				})

				colorpickers.darknessrounder = library.create("ImageLabel", {
					Name = "DarknessRounder",
					BackgroundColor3 = Color3.fromRGB(46, 46, 54),
					BackgroundTransparency = 1.000,
					BorderColor3 = Color3.fromRGB(27, 42, 53),
					BorderSizePixel = 0,
					Size = UDim2.new(1, 0, 1, 0),
					ZIndex = 2,
					Image = "rbxassetid://4695575676",
					ImageColor3 = Color3.fromRGB(40, 40, 40),
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(128, 128, 128, 128),
					SliceScale = 0.050,
				})
				table.insert(Objects.BackgroundColor, colorpickers.darknessrounder)

				colorpickers.darknessring = library.create("ImageLabel", {
					Name = "DarknessRing",
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1.000,
					Position = UDim2.new(0, -6, 0, -6),
					Size = UDim2.new(0, 12, 0, 12),
					SizeConstraint = Enum.SizeConstraint.RelativeYY,
					ZIndex = 5,
					Image = "http://www.roblox.com/asset/?id=5674514673",
				})

				colorpickers.alphapicker = library.create("ImageButton", {
					Name = "Alpha",
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BorderSizePixel = 0,
					Position = UDim2.new(0, 20, 0, 180),
					Size = UDim2.new(0, 180, 0, 17),
					AutoButtonColor = false,
				})

				colorpickers.alpharounder = library.create("ImageLabel", {
					Name = "AlphaRounder",
					BackgroundColor3 = Color3.fromRGB(46, 46, 54),
					BackgroundTransparency = 1.000,
					BorderColor3 = Color3.fromRGB(27, 42, 53),
					BorderSizePixel = 0,
					Size = UDim2.new(1, 0, 1, 0),
					ZIndex = 2,
					Image = "rbxassetid://4695575676",
					ImageColor3 = Color3.fromRGB(40, 40, 40),
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(128, 128, 128, 128),
					SliceScale = 0.080,
				})
				table.insert(Objects.BackgroundColor, colorpickers.alpharounder)

				colorpickers.alpharing = library.create("ImageLabel", {
					Name = "AlphaRing",
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1.000,
					Position = UDim2.new(1, -6, 0.125, 0),
					Size = UDim2.new(0, 12, 0, 12),
					SizeConstraint = Enum.SizeConstraint.RelativeYY,
					ZIndex = 5,
					Image = "http://www.roblox.com/asset/?id=5674514673",
				})

				colorpickers.alphagradient = library.create("UIGradient", {
					Color = ColorSequence.new{ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 255, 255)), ColorSequenceKeypoint.new(1.00, Color3.fromRGB(0, 0, 0))}
				})

				colorpickers.R = library.create("Frame", {
					Name = "R",
					BackgroundColor3 = Color3.fromRGB(72, 72, 85),
					BorderSizePixel = 0,
					Position = UDim2.new(0, 20, 0, 244),
					Size = UDim2.new(0, 30, 0, 2),    
				})

				colorpickers.RLabel = library.create("TextLabel", {
					Name = "RLabel",
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1.000,
					Position = UDim2.new(0, 0, 0, -34),
					Size = UDim2.new(0, 30, 0, 15),
					Font = Enum.Font.GothamBold,
					Text = "R:",
					TextColor3 = Color3.fromRGB(255, 255, 255),
					TextSize = 14.000,
					TextXAlignment = Enum.TextXAlignment.Left,
				})

				colorpickers.RBox = library.create("TextBox", {
					Name = "RBox",
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1.000,
					BorderSizePixel = 0,
					Position = UDim2.new(0, 0, 0, -15),
					Size = UDim2.new(0, 30, 0, 15),
					Font = Enum.Font.GothamBold,
					Text = "255",
					TextColor3 = Color3.fromRGB(255, 255, 255),
					TextSize = 14.000,
					TextXAlignment = Enum.TextXAlignment.Left,    
				})

				colorpickers.G = library.create("Frame", {
					Name = "G",
					BackgroundColor3 = Color3.fromRGB(72, 72, 85),
					BorderSizePixel = 0,
					Position = UDim2.new(0, 95, 0, 244),
					Size = UDim2.new(0, 30, 0, 2),
				})

				colorpickers.GLabel = library.create("TextLabel", {
					Name = "GLabel",
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1.000,
					Position = UDim2.new(0, 0, 0, -34),
					Size = UDim2.new(0, 30, 0, 15),
					Font = Enum.Font.GothamBold,
					Text = "G:",
					TextColor3 = Color3.fromRGB(255, 255, 255),
					TextSize = 14.000,
					TextXAlignment = Enum.TextXAlignment.Left,
				})

				colorpickers.GBox = library.create("TextBox", {
					Name = "GBox",
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1.000,
					BorderSizePixel = 0,
					Position = UDim2.new(0, 0, 0, -15),
					Size = UDim2.new(0, 30, 0, 15),
					Font = Enum.Font.GothamBold,
					Text = "255",
					TextColor3 = Color3.fromRGB(255, 255, 255),
					TextSize = 14.000,
					TextXAlignment = Enum.TextXAlignment.Left,
				})

				colorpickers.B = library.create("Frame", {
					Name = "B",
					BackgroundColor3 = Color3.fromRGB(72, 72, 85),
					BorderSizePixel = 0,
					Position = UDim2.new(0, 171, 0, 244),
					Size = UDim2.new(0, 30, 0, 2),
				})

				colorpickers.BLabel = library.create("TextLabel", {
					Name = "BLabel",
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1.000,
					Position = UDim2.new(0, 0, 0, -34),
					Size = UDim2.new(0, 30, 0, 15),
					Font = Enum.Font.GothamBold,
					Text = "B:",
					TextColor3 = Color3.fromRGB(255, 255, 255),
					TextSize = 14.000,
					TextXAlignment = Enum.TextXAlignment.Left,
				})

				colorpickers.BBox = library.create("TextBox", {
					Name = "BBox",
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1.000,
					BorderSizePixel = 0,
					Position = UDim2.new(0, 0, 0, -15),
					Size = UDim2.new(0, 30, 0, 15),
					Font = Enum.Font.GothamBold,
					Text = "255",
					TextColor3 = Color3.fromRGB(255, 255, 255),
					TextSize = 14.000,
					TextXAlignment = Enum.TextXAlignment.Left,
				})

				colorpickers.background.Parent = sections.section
				colorpickers.text.Parent = colorpickers.background
				colorpickers.button.Parent = colorpickers.background
				colorpickers.framebackground.Parent = main.mainframe
				colorpickers.frame.Parent = colorpickers.framebackground
				colorpickers.huepicker.Parent = colorpickers.frame 
				colorpickers.huerounder.Parent = colorpickers.huepicker
				colorpickers.huering.Parent = colorpickers.huepicker
				colorpickers.darknesspicker.Parent = colorpickers.frame
				colorpickers.darknessrounder.Parent = colorpickers.darknesspicker
				colorpickers.darknessring.Parent = colorpickers.darknesspicker
				colorpickers.darknesslight.Parent = colorpickers.darknesspicker
				colorpickers.alphapicker.Parent = colorpickers.frame
				colorpickers.alpharounder.Parent = colorpickers.alphapicker
				colorpickers.alpharing.Parent = colorpickers.alphapicker
				colorpickers.alphagradient.Parent = colorpickers.alphapicker
				colorpickers.R.Parent = colorpickers.frame
				colorpickers.RLabel.Parent = colorpickers.R
				colorpickers.RBox.Parent = colorpickers.R
				colorpickers.G.Parent = colorpickers.frame
				colorpickers.GLabel.Parent = colorpickers.G
				colorpickers.GBox.Parent = colorpickers.G
				colorpickers.B.Parent = colorpickers.frame
				colorpickers.BLabel.Parent = colorpickers.B
				colorpickers.BBox.Parent = colorpickers.B

				colorpickers.button.MouseButton1Click:Connect(function()
					pickeropen = not pickeropen

					for i,v in pairs(main.mainframe:GetChildren()) do
						if v.Name == "colorframe" then
							ts:Create(v, TweenInfo.new(0.3), {Size = UDim2.new(0, 0, 0, 265)}):Play()
						end
					end

					if pickeropen then 
						ts:Create(colorpickers.framebackground, TweenInfo.new(0.3), {Size = UDim2.new(0, 220, 0, 265)}):Play()
					end
				end)

				local h,s,v = 0,0,1
				local color = Color3.fromRGB(255,255,255)
				local r,g,b = 255,255,255
				local opacity = 1

				local hueconnection
				local darknessconnection
				local alphaconnection

				local function Update()

					colorpickers.RBox.Text = math.floor(r)
					colorpickers.GBox.Text = math.floor(g)
					colorpickers.BBox.Text = math.floor(b)
					
					ts:Create(colorpickers.huering, TweenInfo.new(0.12), {Position = UDim2.new(0.147, 0, h, -6)}):Play()
					ts:Create(colorpickers.darknessring, TweenInfo.new(0.12), {Position = UDim2.new(s, -6, 1 - v, -6)}):Play()
					ts:Create(colorpickers.alpharing, TweenInfo.new(0.12), {Position = UDim2.new(opacity, -6, 0.125, 0)}):Play()

					colorpickers.darknesspicker.ImageColor3 = Color3.fromHSV(h,1,1)

					colorpickers.button.ImageColor3 = Color3.fromRGB(r,g,b)
					colorpickers.button.ImageTransparency = 1 - opacity

					local colorvalue = Color3.fromHSV(h,s,v)
					local opacityvalue = 1 - opacity

					if callback then 
						callback(colorvalue, opacityvalue)
					end
				end

				colorpickers.huepicker.MouseButton1Down:Connect(function()
					hueconnection = rs.Heartbeat:Connect(function()
						h = 1 - math.clamp(1 - ((pointerY() - colorpickers.huepicker.AbsolutePosition.Y) / colorpickers.huepicker.AbsoluteSize.Y), 0, 1)
						color = Color3.fromHSV(h,s,v)

						r,g,b = math.floor(color.r * 255), math.floor(color.g * 255), math.floor(color.b * 255)

						Update()
					end)
				end)

				colorpickers.darknesspicker.MouseButton1Down:Connect(function()
					darknessconnection = rs.Heartbeat:Connect(function()
						s = math.clamp((pointerX() - colorpickers.darknesspicker.AbsolutePosition.X) / colorpickers.darknesspicker.AbsoluteSize.X, 0, 1)
						v = 1 - math.clamp((pointerY() - colorpickers.darknesspicker.AbsolutePosition.Y) / colorpickers.darknesspicker.AbsoluteSize.Y, 0, 1)
						color = Color3.fromHSV(h,s,v)

						r,g,b = math.floor(color.r * 255), math.floor(color.g * 255), math.floor(color.b * 255)

						Update()
					end)
				end)
				
				colorpickers.alphapicker.MouseButton1Down:Connect(function()
					alphaconnection = rs.Heartbeat:Connect(function()
						opacity = math.clamp(pointerX() - colorpickers.alphapicker.AbsolutePosition.X, 0, colorpickers.alphapicker.AbsoluteSize.X) / colorpickers.alphapicker.AbsoluteSize.X

						Update()
					end)
				end)

				colorpickers.RBox:GetPropertyChangedSignal("Text"):Connect(function()
					if not hueconnection and not darknessconnection then  
						local Text = colorpickers.RBox.Text

						if not tonumber(Text) then 
							colorpickers.RBox.Text = colorpickers.RBox.Text:gsub("%D", "")
						elseif tonumber(Text) > 255 then 
							colorpickers.RBox.Text = "255"
						elseif tonumber(Text) and tonumber(Text) <= 255 then 
							r = Text
							local color = Color3.fromRGB(r,g,b)
							h,s,v = Color3.toHSV(color)
							Update()
						end
					end 
				end)

				colorpickers.GBox:GetPropertyChangedSignal("Text"):Connect(function()
					if not hueconnection and not darknessconnection then 
						local Text = colorpickers.GBox.Text

						if not tonumber(Text) then 
							colorpickers.GBox.Text = colorpickers.GBox.Text:gsub("%D", "")
						elseif tonumber(Text) > 255 then 
							colorpickers.GBox.Text = "255"
						elseif tonumber(Text) and tonumber(Text) <= 255 then 
							g = Text
							local color = Color3.fromRGB(r,g,b)
							h,s,v = Color3.toHSV(color)
							Update()
						end
					end 
				end)

				colorpickers.BBox:GetPropertyChangedSignal("Text"):Connect(function()
					if not hueconnection and not darknessconnection then 
						local Text = colorpickers.BBox.Text

						if not tonumber(Text) then 
							colorpickers.BBox.Text = colorpickers.BBox.Text:gsub("%D", "")
						elseif tonumber(Text) > 255 then
							colorpickers.BBox.Text = "255"
						elseif tonumber(Text) and tonumber(Text) <= 255 then 
							b = Text
							local color = Color3.fromRGB(r,g,b)
							h,s,v = Color3.toHSV(color)
							Update()
						end
					end 
				end)

				if default then 
					r,g,b = default.r * 255, default.g * 255, default.b * 255
					h,s,v = Color3.toHSV(default)
					Update()
				end

				if opacitydefault then 
					opacity = opacitydefault
					Update()
				end

				function colorpickers:SetColor(Color)
					r,g,b = Color.r * 255, Color.g * 255, Color.b * 255
					h,s,v = Color3.toHSV(Color)
					Update()
				end

				uis.InputEnded:Connect(function(Mouse)
					if isPress(Mouse) then
						if hueconnection then
							hueconnection:Disconnect()
							hueconnection = nil
						end
						if darknessconnection then
							darknessconnection:Disconnect()
							darknessconnection = nil
						end
						if alphaconnection then
							alphaconnection:Disconnect()
							alphaconnection = nil
						end
					end
				end)

				return colorpickers

			end 


			sections.section.Parent = category.categoryscrolling
			sections.text.Parent = sections.section
			sections.sectionlayout.Parent = sections.section
			sections.sectionpadding.Parent = sections.section

			return sections

		end 


		if firstcategory then 
			for i,v in pairs(main.categoryhandlerscrolling:GetChildren()) do
				if v:IsA("Frame") then 
					for a,b in pairs(v:GetChildren()) do
						ts:Create(b, TweenInfo.new(0.15), {ImageTransparency = 1}):Play()
						ts:Create(b.Text, TweenInfo.new(0.15), {TextTransparency = 1}):Play()
ts:Create(b.Chevron, TweenInfo.new(0.15), {TextTransparency = 1}):Play()
						wait()
					end
				end
			end
			category.categoryscrolling.Visible = true
			main.categoryhandlerscrolling.Visible = false 
			categoryopendname = name.."Container"
		end

		category.categorybuttonback.Parent = main.categoryhandlerscrolling
		category.categorybutton.Parent = category.categorybuttonback
		category.text.Parent = category.categorybutton
		category.chevron.Parent = category.categorybutton
		category.categorycontainer.Parent = main.categories
		category.categoryscrolling.Parent = category.categorycontainer
		category.categoryscrollinglayout.Parent = category.categoryscrolling
		category.categoryscrollingpadding.Parent = category.categoryscrolling

		firstcategory = false

		return category

	end


	main.screengui.Parent = game:GetService("CoreGui")
	main.mainframe.Parent = main.screengui
	main.notifyframe.Parent = main.screengui
	main.notifylayout.Parent = main.notifyframe
	main.backshadow.Parent = main.mainframe
	main.navbar.Parent = main.mainframe
	main.logo.Parent = main.navbar
	main.categorybutton.Parent = main.navbar
	main.categorybuttonframe.Parent = main.categorybutton
	main.closebuttonmark.Parent = main.categorybutton
	main.searchbutton.Parent = main.navbar
	main.searchicon.Parent = main.searchbutton
	main.searchbox.Parent = main.navbar
	main.searchscrollingback.Parent = main.mainframe
	main.searchscrolling.Parent = main.searchscrollingback
	main.searchscrollinglayout.Parent = main.searchscrolling
	main.closebuttonmarksearch.Parent = main.searchbutton
	main.categorybuttonimagefirst.Parent = main.categorybuttonframe
	main.categorybuttonimagesecond.Parent = main.categorybuttonframe
	main.categorybuttonimagethird.Parent = main.categorybuttonframe
	main.categoryhandler.Parent = main.mainframe
	main.categoryhandlerscrolling.Parent = main.categoryhandler
	main.categoryhandlerlayout.Parent = main.categoryhandlerscrolling
	main.categoryhandlerpadding.Parent = main.categoryhandler
	main.categories.Parent = main.mainframe

	burgerX(true, true)

	return main

end

local function setThemeColorBase(Theme, Color, TransparencyValue)
	Themes[Theme] = Color
	TransparencyValue = TransparencyValue or 0

	if Theme == "ToggleColor" or Theme == "KnobColor" then
		for i,v in pairs(Objects[Theme]) do
			v.ImageColor3 = Color
		end
	end
	if Theme == "ToggleColor" or Theme == "KnobColor" or Theme == "DarkContrastColor" then
		for i,t in pairs(ToggleObjects) do
			t.refreshColors()
		end
	end

	if Theme == "TextColor" then 
		for i,v in pairs(Objects.TextColor) do 
			if v:IsA("TextLabel") or v:IsA("TextButton") or v:IsA("TextBox") then
				textcolorsave = Color
				if v.Parent.Parent.Parent ~= nil and v.Parent.Parent.Parent.Name == "CategoryHandlerScrolling" then 
					v.TextColor3 = Color
					v.TextTransparency = TransparencyValue
					categorytopacity = TransparencyValue
				else
					v.TextColor3 = Color
					v.TextTransparency = TransparencyValue
				end 
			elseif v:IsA("ImageLabel") or v:IsA("ImageButton") then 
				v.ImageColor3 = Color
				if not v.Name == "CircleTrasparency" then 
					v.ImageTransparency = TransparencyValue
				end
			end 
		end  
	elseif Theme == "BackgroundColor" then 
		for i,v in pairs(Objects.BackgroundColor) do
			if v:IsA("Frame") or v:IsA("TextButton") or v:IsA("ScrollingFrame") then
				v.BackgroundColor3 = Color
				v.Transparency = TransparencyValue
			elseif v:IsA("ImageLabel") then 
				v.ImageColor3 = Color
				v.ImageTransparency = TransparencyValue
			end
		end
	elseif Theme == "GrayContrastColor" then 
		for i,v in pairs(Objects.GrayContrastColor) do 
			if v:IsA("ImageLabel") then
				if v.Name ~= "Backgroundlist" then 
					v.ImageColor3 = Color 
					v.ImageTransparency = TransparencyValue
				else 
					v.ImageColor3 = Color3.fromRGB(math.floor(Color.r * 255) - 3, math.floor(Color.g * 255) - 3, math.floor(Color.b * 255) - 3)
					v.ImageTransparency = TransparencyValue
				end
			end 
		end 
	elseif Theme == "DarkContrastColor" then 
		for i,v in pairs(Objects.DarkContrastColor) do
			if v:IsA("ImageLabel") or v:IsA("ImageButton") then 
				v.ImageColor3 = Color 
				v.ImageTransparency = TransparencyValue
			end 
		end
	elseif Theme == "AccentColor" then
		for i,v in pairs(Objects.AccentColor) do 
			if v:IsA("ImageLabel") or v:IsA("ImageButton") then 
				if v.Parent.Parent ~= nil and v.Parent.Parent.Name == "CategoryHandlerScrolling" then 
					v.ImageColor3 = Color
					v.ImageTransparency = TransparencyValue
					categoryopacity = TransparencyValue
				else 
					v.ImageColor3 = Color
					v.ImageTransparency = TransparencyValue
				end
			end
		end 
	end
end

-- Theme presets: BackgroundColor, GrayContrastColor (sections), AccentColor (rows),
-- DarkContrastColor (navbar + tracks), TextColor, ToggleColor (on / slider fill), KnobColor
local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end

local function runRefreshers()
	for _, f in pairs(Refreshers) do
		pcall(f)
	end
end

function library:SetThemeColor(Theme, Color, TransparencyValue)
	if Theme == "BorderColor" then
		Themes[Theme] = Color
		for _, v in pairs(Objects.BorderColor) do
			if v:IsA("UIStroke") then
				v.Color = Color
			else
				v.BackgroundColor3 = Color
			end
		end
	elseif Theme == "SubColor" or Theme == "LabelColor" then
		Themes[Theme] = Color
		for _, v in pairs(Objects[Theme]) do
			v.TextColor3 = Color
		end
	else
		setThemeColorBase(Theme, Color, TransparencyValue)
	end
	if Theme == "DarkContrastColor" then
		for _, s in pairs(Objects.TrackStroke) do
			s.Color = Color
		end
	end
	runRefreshers()
end

library.Themes = {
	Nord = {
		BackgroundColor = rgb(46,52,64), GrayContrastColor = rgb(36,41,51), AccentColor = rgb(51,57,71),
		DarkContrastColor = rgb(36,41,51), TextColor = rgb(255,255,255), ToggleColor = rgb(136,192,208), KnobColor = rgb(236,239,244),
		BorderColor = rgb(61,68,85), SubColor = rgb(255,255,255), LabelColor = rgb(255,255,255),
	},
	Vice = {
		BackgroundColor = rgb(31,35,56), GrayContrastColor = rgb(39,45,72), AccentColor = rgb(22,25,42),
		DarkContrastColor = rgb(16,18,30), TextColor = rgb(255,255,255), ToggleColor = rgb(89,109,192), KnobColor = rgb(255,255,255),
		BorderColor = rgb(54,61,96), SubColor = rgb(255,255,255), LabelColor = rgb(255,255,255),
	},
	Mocha = {
		BackgroundColor = rgb(46,28,11), GrayContrastColor = rgb(33,19,7), AccentColor = rgb(79,46,27),
		DarkContrastColor = rgb(33,19,7), TextColor = rgb(241,237,230), ToggleColor = rgb(180,150,121), KnobColor = rgb(241,237,230),
		BorderColor = rgb(105,70,46), SubColor = rgb(241,237,230), LabelColor = rgb(241,237,230),
	},
	Bone = {
		BackgroundColor = rgb(241,237,230), GrayContrastColor = rgb(212,192,168), AccentColor = rgb(248,245,240),
		DarkContrastColor = rgb(212,192,168), TextColor = rgb(77,45,27), ToggleColor = rgb(179,104,54), KnobColor = rgb(248,245,240),
		BorderColor = rgb(205,185,159), SubColor = rgb(77,45,27), LabelColor = rgb(77,45,27),
	},
	Umber = {
		BackgroundColor = rgb(37,26,23), GrayContrastColor = rgb(24,16,17), AccentColor = rgb(54,35,28),
		DarkContrastColor = rgb(24,16,17), TextColor = rgb(240,230,220), ToggleColor = rgb(169,123,92), KnobColor = rgb(240,230,220),
		BorderColor = rgb(87,61,46), SubColor = rgb(240,230,220), LabelColor = rgb(240,230,220),
		Art = {Preset = "Streaks", C1 = rgb(150,112,88), C2 = rgb(176,134,104), C3 = rgb(176,134,104)},
		Transparency = {GrayContrastColor = 0.58, AccentColor = 0.18, DarkContrastColor = 0.25},
	},
	Sakura = {
		BackgroundColor = rgb(253,232,243), GrayContrastColor = rgb(249,214,232), AccentColor = rgb(255,245,250),
		DarkContrastColor = rgb(243,184,214), TextColor = rgb(104,36,76), ToggleColor = rgb(233,98,158), KnobColor = rgb(255,255,255),
		BorderColor = rgb(240,170,205), SubColor = rgb(104,36,76), LabelColor = rgb(104,36,76),
		Art = {Preset = "Streaks", C1 = rgb(238,120,176), C2 = rgb(244,140,190), C3 = rgb(250,190,215)},
		Transparency = {GrayContrastColor = 0.58, AccentColor = 0.18, DarkContrastColor = 0.25},
	},
	Orchid = {
		BackgroundColor = rgb(190,100,145), GrayContrastColor = rgb(196,108,156), AccentColor = rgb(168,58,118),
		DarkContrastColor = rgb(142,26,82), TextColor = rgb(255,240,248), ToggleColor = rgb(255,160,214), KnobColor = rgb(255,255,255),
		BorderColor = rgb(236,150,200), SubColor = rgb(255,226,242), LabelColor = rgb(255,240,248),
		Art = {Preset = "Silk", C1 = rgb(166,30,90), C2 = rgb(188,105,145), C3 = rgb(217,185,208), Strength = 100, Angle = 60},
		Transparency = {GrayContrastColor = 0.58, AccentColor = 0.35, DarkContrastColor = 0.30},
	},
	-- blank baseplate: sets no colours and no backdrop, it keeps whatever is applied right now so you can build on it.
	-- Only the top bar / sections / rows are made see-through (like Sakura).
	Custom = {
		Custom = true,
		Transparency = {GrayContrastColor = 0.58, AccentColor = 0.18, DarkContrastColor = 0.25},
	},
}
library.ThemeNames = {"Nord", "Vice", "Mocha", "Bone", "Umber", "Sakura", "Orchid", "Custom"}

-- library:SetTheme("Sakura")
-- Backdrop presets: default palette per style (users can recolour everything afterwards)
library.BackdropNames = {"None", "Streaks", "Gradient", "Silk", "Flow", "Layers"}
library.BackdropPresets = {
	Streaks = {C1 = rgb(150,130,230), C2 = rgb(190,140,240), C3 = rgb(120,170,240), Strength = 100, Angle = 35},
	Gradient = {C1 = rgb(255,150,196), C2 = rgb(255,244,236), C3 = rgb(252,196,208), Strength = 100, Angle = 35},
	Silk = {C1 = rgb(166,30,90), C2 = rgb(188,105,145), C3 = rgb(217,185,208), Strength = 100, Angle = 60},
	Flow = {C1 = rgb(255,170,110), C2 = rgb(205,125,215), C3 = rgb(140,160,215), Strength = 100, Angle = 35},
	Layers = {C1 = rgb(255,172,108), C2 = rgb(205,128,215), C3 = rgb(140,158,222), Strength = 100, Angle = 35},
}

-- what is currently applied (themes load into this, the editor changes it)
library.Current = {Name = "Nord", Colors = {}, Transparency = {}}
library.Backdrop = {Preset = "None", C1 = rgb(150,130,230), C2 = rgb(190,140,240), C3 = rgb(120,170,240), Strength = 100, Angle = 35}

-- merge a config into the backdrop and redraw it: SetBackdrop({Preset = "Silk", C1 = Color3..., Strength = 80, Angle = 90})
function library:SetBackdrop(cfg)
	local bd = library.Backdrop
	if cfg then
		for k, v in pairs(cfg) do bd[k] = v end
	end
	local o = library.ArtObjects
	if not o then return end
	local preset = bd.Preset
	o.root.Visible = preset ~= nil and preset ~= "None" and o.presets[preset] ~= nil
	local st = math.clamp((tonumber(bd.Strength) or 100) / 100, 0, 1.6)
	local cols = {bd.C1, bd.C2, bd.C3}
	local function sc(t)
		return math.clamp(1 - (1 - t) * st, 0, 1)
	end
	for name, list in pairs(o.presets) do
		local on = (name == preset)
		for _, e in ipairs(list) do
			e.f.Visible = on
			if on then
				local c = cols[e.ci or 1] or bd.C1
				if e.kind == "bg" then
					e.f.BackgroundColor3 = e.color or c
					e.f.BackgroundTransparency = sc(e.t)
				elseif e.kind == "flow" then
					local white = Color3.fromRGB(255, 255, 255)
					local ca = e.ci == 0 and white or cols[e.ci] or bd.C1
					local cb = e.ci2 == 0 and white or cols[e.ci2] or bd.C2
					e.g.Color = ColorSequence.new(ca, cb)
					local base = sc(e.t)
					e.g.Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, base),
						NumberSequenceKeypoint.new(1, 1 - (1 - base) * (e.fade or 0.45)),
					})
				elseif e.kind == "img" then
					local white = Color3.fromRGB(255, 255, 255)
					local ca = e.ci == 0 and white or cols[e.ci] or bd.C1
					local cb = e.ci2 == 0 and white or cols[e.ci2] or bd.C2
					e.g.Color = ColorSequence.new(ca, cb)
					e.f.ImageTransparency = sc(e.t)
				elseif e.kind == "streak" then
					e.f.BackgroundColor3 = c
					e.g.Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 1),
						NumberSequenceKeypoint.new(0.5, sc(e.t)),
						NumberSequenceKeypoint.new(1, 1),
					})
				elseif e.kind == "band" then
					e.f.BackgroundColor3 = c
					e.g.Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, sc(e.t)),
						NumberSequenceKeypoint.new(1, sc(math.min(e.t + 0.35, 1))),
					})
				elseif e.kind == "stroke" then
					e.st.Color = c
					e.st.Transparency = sc(e.t)
				elseif e.kind == "grad" then
					e.g.Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, bd.C1),
						ColorSequenceKeypoint.new(0.5, bd.C2),
						ColorSequenceKeypoint.new(1, bd.C3),
					})
					e.g.Rotation = tonumber(bd.Angle) or 35
					e.g.Transparency = NumberSequence.new(sc(e.t))
				end
			end
		end
	end
end

-- art colours worked out from the colour sections
-- silk, gradient and flow blend all three across the window: deep top bar > window > pale tint of the window
function library:AutoArtColors(style)
	local W, D, T, K = Themes.BackgroundColor, Themes.DarkContrastColor, Themes.ToggleColor, Themes.KnobColor
	if style == "Silk" or style == "Gradient" or style == "Flow" then
		local h, s, v = W:ToHSV()
		-- darker windows get a smaller lift so they stay rich instead of washing out
		local lift = 0.25 + 0.4 * v
		local pale = Color3.fromHSV(h, math.clamp(s * (0.85 - 0.5 * v), 0.08, 1), math.min(1, v + (1 - v) * lift))
		return D:Lerp(W, 0.35), W, pale:Lerp(T, 0.12)
	end
	return W:Lerp(T, 0.35), T:Lerp(K, 0.5), K
end

-- change one theme colour and remember it (keeps that colour's transparency)
function library:ApplyColor(key, color)
	library.Current.Colors[key] = color
	library:SetThemeColor(key, color, library.Current.Transparency[key] or 0)
end

-- change how see-through sections (GrayContrastColor), rows (AccentColor) or the top bar + tracks (DarkContrastColor) are
function library:ApplyTransparency(key, value)
	library.Current.Transparency[key] = value
	library:SetThemeColor(key, Themes[key], value)
end

-- add your own theme (or paste one from Export): library:AddTheme("MyTheme", {...})
function library:AddTheme(name, theme)
	if not library.Themes[name] then
		table.insert(library.ThemeNames, name)
	end
	library.Themes[name] = theme
end

function library:SetTheme(name)
	local theme = library.Themes[name]
	if not theme then return end
	local cur = library.Current
	if theme.Custom then
		-- blank baseplate: leave every colour and the backdrop exactly as they are
		cur.Name = name
		for key, v in pairs(theme.Transparency or {}) do
			library:ApplyTransparency(key, v)
		end
		if library.SyncEditor then library.SyncEditor() end
		return
	end
	cur.Name = name
	cur.Colors = {}
	cur.Transparency = {}
	local tr = theme.Transparency
	for key, color in pairs(theme) do
		if key ~= "Art" and key ~= "Transparency" then
			cur.Colors[key] = color
			cur.Transparency[key] = (tr and tr[key]) or 0
			library:SetThemeColor(key, color, cur.Transparency[key])
		end
	end
	if theme.Art then
		local art = {Preset = "None", C1 = rgb(150,130,230), C2 = rgb(190,140,240), C3 = rgb(120,170,240), Strength = 100, Angle = 35}
		for k, v in pairs(theme.Art) do art[k] = v end
		library:SetBackdrop(art)
	else
		library:SetBackdrop({Preset = "None"})
	end
	if library.SyncEditor then library.SyncEditor() end
end

-- Theme editor: adds a "Theme" tab where people can customise everything and export it.
-- Use it once after library.initiate:  library.ThemeEditor(ui)
function library.ThemeEditor(ui)
	local cat = ui.category("Theme")
	local loading = true
	local pickers = {}
	local sliders = {}

	local COLORS = {
		{"Window", "BackgroundColor"},
		{"Sections", "GrayContrastColor"},
		{"Rows & Buttons", "AccentColor"},
		{"Top Bar & Tracks", "DarkContrastColor"},
		{"Text", "TextColor"},
		{"Toggle On / Slider Fill", "ToggleColor"},
		{"Knob", "KnobColor"},
		{"Border", "BorderColor"},
	}
	local TRANS = {
		{"Sections See-Through %", "GrayContrastColor"},
		{"Rows See-Through %", "AccentColor"},
		{"Top Bar See-Through %", "DarkContrastColor"},
	}

	local presetSec = cat.section("Presets")
	local themeDD = presetSec.dropdown("Theme", function(v)
		if loading then return end
		library:SetTheme(v)
	end, library.ThemeNames)
	presetSec.button("Reset To Preset", function()
		library:SetTheme(library.Current.Name)
	end)

	local colorSec = cat.section("Colors")
	for _, c in ipairs(COLORS) do
		local key = c[2]
		pickers[key] = colorSec.colorpicker(c[1], function(col)
			if loading then return end
			library:ApplyColor(key, col)
			if key == "TextColor" then
				library:ApplyColor("LabelColor", col)
				library:ApplyColor("SubColor", col)
			end
		end, Themes[key] or Color3.fromRGB(255, 255, 255))
	end

	local transSec = cat.section("See-Through")
	for _, t in ipairs(TRANS) do
		local key = t[2]
		sliders[key] = transSec.slider(t[1], function(v)
			if loading then return end
			library:ApplyTransparency(key, (tonumber(v) or 0) / 100)
		end, 0, 90, 0)
	end

	local bdSec = cat.section("Backdrop Art")
	local styleDD
	local artPickers = {}
	local strengthSlider
	local angleSlider
	styleDD = bdSec.dropdown("Style", function(v)
		if loading then return end
		if v == "None" then
			library:SetBackdrop({Preset = "None"})
		else
			local d = library.BackdropPresets[v]
			local c1, c2, c3 = library:AutoArtColors(v)
			library:SetBackdrop({Preset = v, C1 = c1, C2 = c2, C3 = c3, Strength = d.Strength, Angle = d.Angle})
		end
		if library.SyncEditor then library.SyncEditor() end
	end, library.BackdropNames)
	for i = 1, 3 do
		local key = "C" .. i
		artPickers[key] = bdSec.colorpicker("Art Color " .. i, function(col)
			if loading then return end
			library:SetBackdrop({[key] = col})
		end, library.Backdrop[key])
	end
	bdSec.button("Auto Colors", function()
		local style = library.Backdrop.Preset
		if style == "None" then return end
		local c1, c2, c3 = library:AutoArtColors(style)
		library:SetBackdrop({C1 = c1, C2 = c2, C3 = c3})
		if library.SyncEditor then library.SyncEditor() end
	end)
	bdSec.label("Gradient style blends colour 1 > 2 > 3")
	strengthSlider = bdSec.slider("Art Strength %", function(v)
		if loading then return end
		library:SetBackdrop({Strength = tonumber(v) or 100})
	end, 0, 150, 100)
	angleSlider = bdSec.slider("Gradient Angle", function(v)
		if loading then return end
		library:SetBackdrop({Angle = tonumber(v) or 35})
	end, 0, 360, 35)

	local shareSec = cat.section("Share")
	local function c3(c)
		return string.format("rgb(%d,%d,%d)", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
	end
	shareSec.button("Export Theme", function()
		local cur = library.Current
		local bd = library.Backdrop
		local out = {"library:AddTheme(\"MyTheme\", {"}
		local keys = {"BackgroundColor", "GrayContrastColor", "AccentColor", "DarkContrastColor", "TextColor", "ToggleColor", "KnobColor", "BorderColor", "SubColor", "LabelColor"}
		for _, k in ipairs(keys) do
			local col = cur.Colors[k] or Themes[k]
			if col then
				table.insert(out, "\t" .. k .. " = " .. c3(col) .. ",")
			end
		end
		table.insert(out, string.format("\tTransparency = {GrayContrastColor = %.2f, AccentColor = %.2f, DarkContrastColor = %.2f},",
			cur.Transparency.GrayContrastColor or 0, cur.Transparency.AccentColor or 0, cur.Transparency.DarkContrastColor or 0))
		if bd.Preset ~= "None" then
			table.insert(out, string.format("\tArt = {Preset = \"%s\", C1 = %s, C2 = %s, C3 = %s, Strength = %d, Angle = %d},",
				bd.Preset, c3(bd.C1), c3(bd.C2), c3(bd.C3), tonumber(bd.Strength) or 100, tonumber(bd.Angle) or 35))
		end
		table.insert(out, "})")
		local text = table.concat(out, "\n")
		local ok = false
		if setclipboard then
			ok = pcall(setclipboard, text)
		end
		print(text)
		if ok then
			ui.notify("notify", "Theme copied to your clipboard", 4)
		else
			ui.notify("notify", "Theme printed to the console (F9)", 4)
		end
	end)
	shareSec.label("Paste an exported theme into your script to keep it")

	-- keep every control in step with whatever theme / backdrop is applied
	function library.SyncEditor()
		loading = true
		local cur = library.Current
		local bd = library.Backdrop
		for key, p in pairs(pickers) do
			local col = cur.Colors[key] or Themes[key]
			if col then p:SetColor(col) end
		end
		for key, sl in pairs(sliders) do
			sl:Set(math.floor((cur.Transparency[key] or 0) * 100 + 0.5), true)
		end
		themeDD:Set(cur.Name or "Nord", true)
		styleDD:Set(bd.Preset or "None", true)
		for key, p in pairs(artPickers) do
			if bd[key] then p:SetColor(bd[key]) end
		end
		strengthSlider:Set(tonumber(bd.Strength) or 100, true)
		angleSlider:Set(tonumber(bd.Angle) or 35, true)
		loading = false
	end
	library.SyncEditor()
end

-- -Size
local ui = library.initiate({default = UDim2.new(0, 572, 0, 353)})

local lp = game:GetService("Players").LocalPlayer
local function hum()
	return lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
end

-- -Main
local main = ui.category("LocalPlayer")
local player = main.section("Player")
player.button("Reset Character", function()
	if hum() then hum().Health = 0 end
end)
player.button("Show Notification", function()
	ui.notify("notify", "This is a test notification", 4)
end)
player.toggle("Fly", function(v) print("Fly", v) end, false)
player.slider("WalkSpeed", function(v)
	if hum() then hum().WalkSpeed = v end
end, 16, 200, 16, true)
player.slider("JumpPower", function(v)
	if hum() then hum().JumpPower = v end
end, 50, 300, 50, true)

local visuals = main.section("Visuals")
visuals.toggle("ESP", function(v) print("ESP", v) end, false)
local accent = visuals.colorpicker("Accent", function(c)
	library:ApplyColor("ToggleColor", c)
end, Color3.fromRGB(136, 192, 208))
local themeDD = visuals.dropdown("Theme", function(v)
	library:SetTheme(v)
	accent:SetColor(Themes.ToggleColor)
end, library.ThemeNames)
themeDD:Set("Nord", true)

-- items tab
-- select loose items, then teleport or sort them
do
    local source = [==[
local LooseObjectTeleport = {}

local UIS          = game:GetService("UserInputService")
local RunService   = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local GuiService   = game:GetService("GuiService")
local ContextActionService = game:GetService("ContextActionService")
local Players      = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Player    = Players.LocalPlayer
local Camera    = workspace.CurrentCamera
local Mouse     = Player:GetMouse()

local ClientIsDragging = ReplicatedStorage:WaitForChild("Interaction"):WaitForChild("ClientIsDragging")

local function NewSignal()
    local sig = { _listeners = {} }
    function sig:Connect(fn)
        local id = {}
        self._listeners[id] = fn
        return { Disconnect = function() self._listeners[id] = nil end }
    end
    function sig:Wait()
        local co = coroutine.running()
        local conn
        conn = self:Connect(function(...)
            conn:Disconnect()
            task.spawn(co, ...)
        end)
        return coroutine.yield()
    end
    function sig:_Fire(...)
        for _, fn in pairs(self._listeners) do
            task.spawn(fn, ...)
        end
    end
    return sig
end

local Settings = {
    -- Teleport timing
    OwnershipTimeout = 1,
    FallbackWait     = 0.5,
    PreFireWait      = 0.05,
    PostObjectDelay  = 0.1,
    ProximityRadius  = 10,

    -- Selection look
    SelectionColor   = Color3.fromRGB(33, 84, 185),
    OutlineThickness = 0.04,
    FillTransparency = 0.75,

    -- Sorting
    StackX       = 5,
    StackY       = 1,
    StackZ       = 2,
    StackPadding = 0.1,
    PyramidMode  = false,

    -- Behaviour
    KeepSelected   = false,
    ReturnToOrigin = true,
    MatchPlankSize = true,
    TruckTp        = false,

    -- Delete
    DeleteDelay    = 0.8,   -- seconds between destroy remote fires (server rate limit)
}

local State = {
    SelectedObjects = {},
    SelectionBoxes  = {},
    Connections     = {},
    IsBusy          = false,
    BatchCancelled  = false,

    ClickSelectMode = false,
    GroupSelectMode = false,
    LassoMode       = false,
    LassoDragging   = false,
    LassoStartPos   = nil,
    LassoGui        = nil,
    LassoFrame      = nil,
    TpBtn           = nil,

    DeleteMode      = false,
    DeleteCategory  = "Everything Placed",
    LastSkipNotify  = 0,
    DeleteBusy      = false,
    DeleteCancel    = false,
    DeleteArmedAt   = 0,

    StackMode         = false,
    StackPreviewParts = {},
    StackPreviewBoxes = {},
    StackPreviewConn  = nil,
    StackStartBtn     = nil,
    StackRotation     = CFrame.new(),
    ItemRotation      = CFrame.new(),

    Library        = nil,
    BatchCompleted = NewSignal(),
}

local TapPos, TapTarget = nil, nil

-- Position of the in-game aim cursor (TargetGui.Cross), in viewport pixels.
-- Falls back to the real mouse on PC, then to the last tap / screen centre.
local CrossRef
local function GetAimPos()
    if not (CrossRef and CrossRef.Parent) then
        local gui = Player:FindFirstChild("PlayerGui") and Player.PlayerGui:FindFirstChild("TargetGui")
        CrossRef  = gui and gui:FindFirstChild("Cross") or nil
    end
    local gui = CrossRef and CrossRef:FindFirstAncestorOfClass("ScreenGui")
    if CrossRef and gui and gui.Enabled then
        -- the game draws this cursor without the top-bar inset, so add it back
        local point = CrossRef.AbsolutePosition + CrossRef.AbsoluteSize * CrossRef.AnchorPoint
        return point + GuiService:GetGuiInset()
    end
    if UIS.MouseEnabled and not UIS.TouchEnabled then
        return UIS:GetMouseLocation()
    end
    return TapPos or (Camera.ViewportSize / 2)
end

local function TapRay()
    local pos = State.StackMode and GetAimPos() or TapPos or (Camera.ViewportSize / 2)
    return Camera:ViewportPointToRay(pos.X, pos.Y)
end

-- Exclude the character and every preview model (models cover their descendants).
local function BuildRayExclude()
    local exclude = {}
    if Player.Character then table.insert(exclude, Player.Character) end
    for _, preview in ipairs(State.StackPreviewParts) do
        table.insert(exclude, preview)
    end
    return exclude
end

local function TapRaycast()
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = BuildRayExclude()
    local ray = TapRay()
    return workspace:Raycast(ray.Origin, ray.Direction * 500, params), ray
end

local function GetItemName(model)
    if not model then return nil end
    local iv = model:FindFirstChild("ItemName")
    return (iv and iv.Value ~= "") and iv.Value or model.Name
end

local function GetOwnerIdentity(model)
    if not model then return nil end
    local ownerValue = model:FindFirstChild("Owner")
    if ownerValue then
        local val = ownerValue.Value
        if typeof(val) == "Instance" and val:IsA("Player") then return val.Name end
        return tostring(val)
    end
    return nil
end

local function GetModelSignature(model)
    local mainPart  = model:FindFirstChild("Main") or model:FindFirstChildWhichIsA("BasePart")
    local mainClass = mainPart and mainPart.ClassName or "nil"
    local childKeys = {}
    for _, child in ipairs(model:GetChildren()) do
        if child.Name == "Type" then continue end
        table.insert(childKeys, child.ClassName .. ":" .. child.Name)
    end
    table.sort(childKeys)
    return mainClass .. "|" .. table.concat(childKeys, ",")
end

local function GetTreeClass(model)
    local tc = model:FindFirstChild("TreeClass")
    return tc and tostring(tc.Value) or nil
end

-- Delete mode: pick your own items by category
local DELETE_CATEGORIES = {
    "Everything I Own", "Everything Placed",
    "Wood Structures", "Hard Structures", "Blueprints", "Wires", "Furniture",
    "Gifts", "Vehicles", "Loose Items", "Other (unlisted types)",
}

-- item Types the named categories know about; anything else counts as "Other"
local KNOWN_TYPES = {
    ["Structure"] = true, ["Blueprint"] = true, ["Wire"] = true, ["Furniture"] = true,
    ["Vehicle Spot"] = true, ["Vehicle"] = true, ["Loose Item"] = true,
}

local function IsGiftModel(model)
    local name = model.Name:lower()
    local typeVal = model:FindFirstChild("Type")
    local t = typeVal and tostring(typeVal.Value):lower() or ""
    return name:find("gift") ~= nil or name:find("present") ~= nil
        or t:find("gift") ~= nil or t:find("present") ~= nil
end

-- the item model (direct child of PlayerModels) a part belongs to
local function DeleteTopModel(inst)
    local playerModels = workspace:FindFirstChild("PlayerModels")
    if not playerModels then return nil end
    while inst and inst.Parent and inst.Parent ~= playerModels do
        inst = inst.Parent
    end
    if inst and inst.Parent == playerModels and inst:IsA("Model") then
        return inst
    end
    return nil
end

local function DeleteCategoryMatches(model)
    local typeVal = model:FindFirstChild("Type")
    local t = typeVal and typeVal.Value
    local cat = State.DeleteCategory

    if cat == "Everything I Own" then
        return true
    elseif cat == "Wood Structures" then
        return t == "Structure" and model:FindFirstChild("BuildDependentWood") ~= nil
    elseif cat == "Hard Structures" then
        return t == "Structure" and model:FindFirstChild("BuildDependentWood") == nil
    elseif cat == "Blueprints" then
        return t == "Blueprint"
    elseif cat == "Wires" then
        return t == "Wire"
    elseif cat == "Furniture" then
        return t == "Furniture"
    elseif cat == "Gifts" then
        return IsGiftModel(model)
    elseif cat == "Vehicles" then
        return t == "Vehicle" or t == "Vehicle Spot"
    elseif cat == "Loose Items" then
        return t == "Loose Item"
    elseif cat == "Other (unlisted types)" then
        return t == nil or not KNOWN_TYPES[t]
    end
    -- "Everything Placed"
    return t == "Structure" or t == "Blueprint" or t == "Wire" or t == "Furniture" or t == "Vehicle Spot"
end

-- only your own items, only the chosen category
local function getDeleteData(target)
    if not target or not target:IsA("BasePart") then return nil end
    if Player.Character and target:IsDescendantOf(Player.Character) then return nil end
    local model = DeleteTopModel(target)
    if not model then return nil end
    if GetOwnerIdentity(model) ~= Player.Name then return nil end
    if not DeleteCategoryMatches(model) then
        -- tell the player what was skipped (at most every 2s) so they can pick the right category
        if tick() - State.LastSkipNotify > 2 then
            State.LastSkipNotify = tick()
            local typeVal = model:FindFirstChild("Type")
            if State.Library then
                State.Library:Notify("Items", ("Skipped \"%s\" (type: %s) - not in \"%s\". Try \"Everything I Own\"."):format(
                    model.Name, typeVal and tostring(typeVal.Value) or "none", State.DeleteCategory))
            end
        end
        return nil
    end
    local main = model:FindFirstChild("Main") or model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart")
    if not main then return nil end
    return main, model.Name, model
end

local function getObjectData(target)
    if State.DeleteMode then return getDeleteData(target) end
    if not target or not target:IsA("BasePart") or target.Anchored then return nil end
    if target:IsDescendantOf(Player.Character) then return nil end

    local current = target.Parent
    while current and current ~= workspace do
        if current:IsA("Model") then
            local typeVal = current:FindFirstChild("Type")
            if typeVal and (typeVal.Value == "Vehicle" or typeVal.Value == "Structure")
            and not current:FindFirstChild("PurchasedBoxItemName") then
                return nil
            end
        end
        current = current.Parent
    end

    local model = target:FindFirstAncestorOfClass("Model")
    local main  = (model and model:FindFirstChild("Main")) or target
    if main:IsA("BasePart") and not main.Anchored then
        return main, (model and model.Name or target.Name), model
    end
    return nil
end

local function FindTapTarget()
    local center = TapPos or (Camera.ViewportSize / 2)
    local offsets = {
        Vector2.new(0, 0),
        Vector2.new(6, 0), Vector2.new(-6, 0), Vector2.new(0, 6), Vector2.new(0, -6),
    }
    local exclude = {}
    if Player.Character then table.insert(exclude, Player.Character) end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.IgnoreWater = true
    params.FilterDescendantsInstances = exclude
    for _, off in ipairs(offsets) do
        local p = center + off
        local ray = Camera:ViewportPointToRay(p.X, p.Y)
        local result = workspace:Raycast(ray.Origin, ray.Direction * 500, params)
        if result and getObjectData(result.Instance) then
            return result.Instance
        end
    end
    return nil
end

local function NewSelectionBox(adornee, thickness, fillTransparency)
    local box               = Instance.new("SelectionBox")
    box.Color3              = Settings.SelectionColor
    box.SurfaceColor3       = Settings.SelectionColor
    box.LineThickness       = thickness
    box.SurfaceTransparency = fillTransparency
    box.Adornee             = adornee
    box.Parent              = game:GetService("CoreGui")
    return box
end

local function UpdateVisuals()
    local wanted = {}
    for _, obj in ipairs(State.SelectedObjects) do
        if obj and obj.Parent then wanted[obj] = true end
    end

    for obj, box in pairs(State.SelectionBoxes) do
        if not wanted[obj] then
            box:Destroy()
            State.SelectionBoxes[obj] = nil
        end
    end

    for obj in pairs(wanted) do
        if not State.SelectionBoxes[obj] then
            local adornee = State.DeleteMode and DeleteTopModel(obj) or obj
            State.SelectionBoxes[obj] = NewSelectionBox(adornee, Settings.OutlineThickness, Settings.FillTransparency)
        end
    end

end

local function GetDynamicDelay()
    local samples = {}
    local last = workspace.DistributedGameTime
    for _ = 1, 5 do
        RunService.Heartbeat:Wait()
        local now = workspace.DistributedGameTime
        if now ~= last then
            table.insert(samples, now - last)
            last = now
        end
    end
    local avg = if #samples > 0
        then (function() local s = 0 for _, v in ipairs(samples) do s += v end return s / #samples end)()
        else 1/20

    return math.clamp(avg * 20, 0.5, 1)
end

local function PlayerAlignedCFrame(position, root)
    local look     = root.CFrame.LookVector
    local flatLook = Vector3.new(look.X, 0, look.Z)
    if flatLook.Magnitude < 0.001 then
        flatLook = Vector3.new(0, 0, -1)
    end
    flatLook = flatLook.Unit
    local yaw = math.atan2(-flatLook.X, -flatLook.Z)
    return CFrame.new(position) * CFrame.Angles(0, yaw, 0) * CFrame.Angles(math.rad(90), 0, 0)
end

local function FindLastInteraction(model)
    local ownerFolder = model:FindFirstChild("Owner")
    if ownerFolder then
        local li = ownerFolder:FindFirstChild("LastInteraction")
        if li then return li end
    end
    return model:FindFirstChild("LastInteraction")
end

local function TeleportSingle(target, goalCF, root)
    if not target or not target.Parent then return end

    local model          = target:FindFirstAncestorOfClass("Model") or target.Parent
    local lastInteracted = FindLastInteraction(model)

    local flat = (root.Position - target.Position) * Vector3.new(1, 0, 1)
    if flat.Magnitude > Settings.ProximityRadius then
        root.CFrame = CFrame.new(target.Position + Vector3.new(0, 3, 0))
    end

    local ownerFolder = model:FindFirstChild("Owner")
    local ownerString = ownerFolder and ownerFolder:FindFirstChild("OwnerString")
    if ownerString and ownerString.Value ~= Player.Name then
        local MAX_ATTEMPTS = 5
        local BASE_DELAY   = GetDynamicDelay()

        for attempt = 1, MAX_ATTEMPTS do
            local deadline = tick() + (BASE_DELAY * attempt)
            while tick() < deadline do
                pcall(ClientIsDragging.FireServer, ClientIsDragging, model)
                task.wait()
            end

            if target and target.Parent then
                target.CFrame = goalCF
            end
            task.wait(0.2)

            local dist = (target.Position - goalCF.Position).Magnitude
            if dist < 2 then break end
        end

        task.wait(Settings.PostObjectDelay)
        return
    end

    task.wait(Settings.PreFireWait)

    if lastInteracted then
        local co    = coroutine.running()
        local fired = false

        local conn = lastInteracted:GetPropertyChangedSignal("Value"):Connect(function()
            if not fired then
                fired = true
                task.spawn(co)
            end
        end)

        local fireLoop = task.spawn(function()
            local deadline = tick() + Settings.OwnershipTimeout

            local ok, err = pcall(function()
                while not fired and tick() < deadline do
                    ClientIsDragging:FireServer(model)
                    task.wait()
                end
            end)

            if not fired then
                fired = true
                task.spawn(co)
                if not ok then
                    warn(("[LOT] FireServer errored on '%s': %s")
                        :format(model.Name, tostring(err)))
                else
                    warn(("[LOT] LastInteraction on '%s' never changed within %.1fs — proceeding anyway.")
                        :format(model.Name, Settings.OwnershipTimeout))
                end
            end
        end)

        coroutine.yield()
        conn:Disconnect()
        pcall(task.cancel, fireLoop)
    else
        warn(("[LOT] No Owner.LastInteraction found on '%s' — using fallback wait."):format(model.Name))
        local deadline = tick() + Settings.FallbackWait
        while tick() < deadline do
            local ok, err = pcall(ClientIsDragging.FireServer, ClientIsDragging, model)
            if not ok then
                warn(("[LOT] Fallback FireServer errored on '%s': %s"):format(model.Name, tostring(err)))
                break
            end
            task.wait()
        end
    end

    if target and target.Parent then
        target.CFrame = goalCF
    end

    task.wait(Settings.PostObjectDelay)
end

-- ============================================================
--  TRUCK TP
--  Sit in your truck's driver seat. It flies over the items upside
--  down so they end up in the bed (which gives you ownership of all
--  of them), then every item is teleported to its goal at once.
-- ============================================================
local function NotifyItems(text)
    if State.Library then State.Library:Notify("Items", text) end
end

local function OwnedByMe(part)
    if type(isnetworkowner) == "function" then
        local ok, res = pcall(isnetworkowner, part)
        if ok then return res end
    end
    return part.ReceiveAge == 0
end

-- Returns { model, bedCF, bedSize } for the vehicle we're sitting in, or nil + reason.
local function FindTruck()
    local hum  = Player.Character and Player.Character:FindFirstChildOfClass("Humanoid")
    local seat = hum and hum.SeatPart
    if not seat then return nil, "Sit in your truck's driver seat first." end

    local playerModels = workspace:FindFirstChild("PlayerModels")
    local model = seat
    while model and model.Parent ~= playerModels do model = model.Parent end
    if not (model and model:IsA("Model")) then
        return nil, "This seat isn't in one of your vehicles."
    end

    local info = model:FindFirstChild("BedInfo")
    local cf   = info and info:FindFirstChild("CFrame")
    local size = info and info:FindFirstChild("Size")
    if not (cf and size and model.PrimaryPart) then
        return nil, "This vehicle has no cargo bed."
    end
    return { model = model, bedCF = cf.Value, bedSize = size.Value }
end

local TRUCK = {
    GroupRadius  = 6,     -- before the final grab, every item must be this close to its spot
    ArriveRadius = 3,     -- a sent item counts as "arrived" within this many studs
    FixDistance  = 1.5,   -- fix pass: further than this from its spot = out of place
    FixTilt      = 0.97,  -- fix pass: up-vector dot below this = tipped over
    StraySlack   = 4,     -- extra studs around the stack that still count as "inside"
    Settle       = 0.2,   -- time a send gets to land before it is checked (same wait the normal teleport uses to verify)
    FixSettle    = 0.5,   -- time the finished stack gets to settle (or flop) before checking
    MaxVisits    = 3,     -- failed visits before an item is skipped
}

local function Flat(v) return Vector3.new(v.X, 0, v.Z) end

local function ZeroVelocity(part)
    part.AssemblyLinearVelocity  = Vector3.zero
    part.AssemblyAngularVelocity = Vector3.zero
end

-- Holds the truck where we tell it (session.hold), noclips truck + character,
-- and puts everything back on Stop().
local function StartTruckSession(model, homeCF)
    local main        = model.PrimaryPart
    local pivotOffset = main.CFrame:ToObjectSpace(model:GetPivot())
    local session     = { hold = homeCF }

    local holdConn = RunService.Heartbeat:Connect(function()
        if model.Parent then
            model:PivotTo(session.hold * pivotOffset)
            ZeroVelocity(main)
        end
    end)

    local noclipParts = {}
    for _, root in ipairs({ model, Player.Character }) do
        for _, v in ipairs(root:GetDescendants()) do
            if v:IsA("BasePart") and v.CanCollide then
                v.CanCollide = false
                table.insert(noclipParts, v)
            end
        end
    end
    local noclipConn = RunService.Stepped:Connect(function()
        for _, v in ipairs(noclipParts) do
            if v.Parent and v.CanCollide then v.CanCollide = false end
        end
    end)

    local savedOcclusion
    pcall(function()
        savedOcclusion = Player.DevCameraOcclusionMode
        Player.DevCameraOcclusionMode = Enum.DevCameraOcclusionMode.Invisicam
    end)

    function session:Stop()
        self.hold = homeCF
        task.wait(Settings.PostObjectDelay)  -- let the truck get home
        holdConn:Disconnect()
        noclipConn:Disconnect()
        for _, v in ipairs(noclipParts) do
            if v.Parent then v.CanCollide = true end
        end
        pcall(function()
            if savedOcclusion then Player.DevCameraOcclusionMode = savedOcclusion end
        end)
    end

    return session
end

--[[
    Truck Tp, in phases:
      1. GATHER   send every item to its spot, check it is really there, retry strays
      2. OWN+DROP own every item (now all grouped), then put them all in place at once
      3. FIX      if the stack flopped, re-own whatever is off and put it back in one go
      4. STRAYS   anything still outside the stack area gets one more try
    jobs = { { target = Part, goalCF = CFrame }, ... }
]]
local function RunTruckBatch(jobs, onHover)
    local truck, err = FindTruck()
    if not truck then
        NotifyItems(err)
        State.BatchCompleted:_Fire(false, 0)
        return false
    end

    local model, bedCF, bedSize = truck.model, truck.bedCF, truck.bedSize
    local homeCF  = model.PrimaryPart.CFrame
    local _, yaw  = homeCF:ToOrientation()
    local upright = CFrame.Angles(0, yaw, 0)             -- bed facing up
    local flipped = CFrame.Angles(0, yaw, math.pi)       -- bed facing down
    local bandHalf = math.max(bedSize.Y / 2 - 0.5, 1.5)

    State.IsBusy         = true
    State.BatchCancelled = false
    local session = StartTruckSession(model, homeCF)

    local hoverOnly = onHover ~= nil          -- delete mode: act on whatever the bed is over, no gathering
    local held, recent, failed = {}, {}, 0   -- held[job] = we own it; recent = sent, not yet confirmed
    local lastPos = homeCF.Position

    -- where the finished stack is
    local stackCenter = Vector3.zero
    for _, job in ipairs(jobs) do stackCenter += job.goalCF.Position end
    stackCenter /= math.max(#jobs, 1)
    local stackRadius = TRUCK.StraySlack
    for _, job in ipairs(jobs) do
        stackRadius = math.max(stackRadius,
            Flat(job.goalCF.Position - stackCenter).Magnitude + TRUCK.StraySlack)
    end

    ------------------------------------------------------------------
    -- helpers
    ------------------------------------------------------------------
    local function StillSeated()
        local hum = Player.Character and Player.Character:FindFirstChildOfClass("Humanoid")
        return model.Parent and hum and hum.SeatPart
    end

    local function Send(job)
        if hoverOnly then
            onHover(job)                      -- delete mode: act on the item where it is
        else
            job.target.CFrame = job.goalCF
            ZeroVelocity(job.target)
            table.insert(recent, job)
        end
        job.done = true
        held[job] = nil
    end

    -- claim an item if we own it: send it now, or just remember we hold it
    local function TryClaim(job, sendNow)
        local p = job.target
        local reached = if p.Anchored then hoverOnly else OwnedByMe(p)   -- placed items can't be owned
        if reached then
            if sendNow then Send(job) else held[job] = true end
            return true
        end
        held[job] = nil
        return false
    end

    local function SendHeld(list)
        for _, job in ipairs(list) do
            if held[job] and job.target.Parent then Send(job) end
        end
    end

    -- stay until what we just sent has really arrived; resend anything that snapped back
    local function ConfirmArrival()
        if #recent == 0 then return end
        for _ = 1, 3 do
            task.wait(TRUCK.Settle)
            local allThere = true
            for _, job in ipairs(recent) do
                local p = job.target
                if p.Parent and (p.Position - job.goalCF.Position).Magnitude > TRUCK.ArriveRadius then
                    allThere = false
                    p.CFrame = job.goalCF
                    ZeroVelocity(p)
                end
            end
            if allThere then break end
        end
        table.clear(recent)
    end

    -- plan one stop: the group of items to visit and where the truck goes for them
    local function PlanVisit(pending)
        -- closest unowned item first (shortest route)
        local anchor, best = pending[1].target, math.huge
        for _, job in ipairs(pending) do
            local d = (job.target.Position - lastPos).Magnitude
            if d < best then anchor, best = job.target, d end
        end

        -- Ownership comes from items sitting INSIDE the bed, so only group items that really
        -- fit in the bed's box together (measured in the bed's own axes), at a similar height.
        local toBed = upright * bedCF.Rotation
        local ordered = table.clone(pending)
        table.sort(ordered, function(a, b)
            return (a.target.Position - anchor.Position).Magnitude < (b.target.Position - anchor.Position).Magnitude
        end)

        local cluster = {}
        local loX, hiX, loZ, hiZ =  math.huge, -math.huge, math.huge, -math.huge
        local minBottom, maxTop  =  math.huge, -math.huge
        for _, job in ipairs(ordered) do
            local p   = job.target
            local rel = toBed:VectorToObjectSpace(p.Position)
            local nLoX, nHiX = math.min(loX, rel.X), math.max(hiX, rel.X)
            local nLoZ, nHiZ = math.min(loZ, rel.Z), math.max(hiZ, rel.Z)
            local fits = (nHiX - nLoX) <= bedSize.X - 1
                and (nHiZ - nLoZ) <= bedSize.Z - 1
                and math.abs(p.Position.Y - anchor.Position.Y) <= bandHalf
            if #cluster == 0 or fits then
                table.insert(cluster, job)
                loX, hiX, loZ, hiZ = nLoX, nHiX, nLoZ, nHiZ
                minBottom = math.min(minBottom, p.Position.Y - p.Size.Y / 2)
                maxTop    = math.max(maxTop,    p.Position.Y + p.Size.Y / 2)
            end
        end

        -- centre the bed on the group's bounding box
        local mid    = toBed:VectorToWorldSpace(Vector3.new((loX + hiX) / 2, 0, (loZ + hiZ) / 2))
        local center = Vector3.new(mid.X, 0, mid.Z)

        -- first visit: truck upside down, bed facing down over the items. Retries change the
        -- height, and the last resort is right way up with the bed under the items.
        local attempt = 0
        for _, job in ipairs(cluster) do attempt = math.max(attempt, job.tries or 0) end

        local rot, bedY
        if attempt == 0 and (maxTop - minBottom) <= bedSize.Y - 0.4 then
            rot, bedY = flipped, minBottom + 0.2 + bedSize.Y / 2   -- items at the bed's bottom
        elseif attempt <= 1 then
            rot, bedY = flipped, (minBottom + maxTop) / 2          -- centered on the items
        else
            rot, bedY = upright, minBottom - 0.2 + bedSize.Y / 2   -- right way up, bed under them
        end

        local bedPos = Vector3.new(center.X, bedY, center.Z)
        return cluster, CFrame.new(bedPos - rot:VectorToWorldSpace(bedCF.Position)) * rot, bedPos
    end

    --[[
        Visit the items in `list` group by group until we own them.
          sendNow = true : each item goes to its spot the moment we own it
          sendNow = false: items are only held, so the caller can move them all at once
          quick           : short look at each stop, misses are not retried
    ]]
    local function Collect(list, sendNow, countFailures, quick)
        -- same pacing as the normal teleport: a short pre-wait, then at most OwnershipTimeout
        local settle   = Settings.PreFireWait
        local maxDwell = quick and Settings.OwnershipTimeout / 2 or Settings.OwnershipTimeout

        for _ = 1, #list * 3 + 10 do
            if State.BatchCancelled then return end
            if not StillSeated() then
                NotifyItems("You left the driver seat. Stopping.")
                State.BatchCancelled = true
                return
            end

            local pending = {}
            for _, job in ipairs(list) do
                if job.target.Parent and not job.skipped and not job.done
                    and not (quick and job.quickMiss) and not TryClaim(job, sendNow or hoverOnly) then
                    table.insert(pending, job)
                end
            end
            if #pending == 0 then
                if sendNow then ConfirmArrival() end
                return
            end

            local cluster, scoopCF, bedPos = PlanVisit(pending)
            session.hold = scoopCF
            lastPos      = bedPos

            -- let the truck arrive, then wait (frame by frame) until the group is ours
            task.wait(settle)
            local deadline = tick() + maxDwell
            repeat
                local all = true
                for _, job in ipairs(cluster) do
                    if not held[job] and not job.done and job.target.Parent
                        and not TryClaim(job, sendNow) then
                        all = false
                    end
                end
                if all then break end
                RunService.Heartbeat:Wait()
            until tick() > deadline or State.BatchCancelled

            for _, job in ipairs(cluster) do
                if not held[job] and not job.done and job.target.Parent then
                    if quick then
                        job.quickMiss = true
                    else
                        job.tries = (job.tries or 0) + 1
                        if job.tries >= TRUCK.MaxVisits then
                            job.skipped = true
                            if countFailures then failed += 1 end
                        end
                    end
                end
            end

            if hoverOnly then SendHeld(cluster) end      -- delete this chunk before moving on
            if sendNow then ConfirmArrival() end
        end
    end

    local function Requeue(list, full)
        for _, job in ipairs(list) do
            job.done, job.quickMiss = false, nil
            if full then job.tries, job.skipped = 0, nil end
            held[job] = nil
        end
    end

    -- own `list` first, then put all of it in place at once
    local function OwnThenPlace(list, countFailures)
        Collect(list, false, countFailures)
        if State.BatchCancelled then return false end
        SendHeld(list)
        ConfirmArrival()
        return true
    end

    ------------------------------------------------------------------
    -- phases
    ------------------------------------------------------------------
    local function NotGrouped()
        local list = {}
        for _, job in ipairs(jobs) do
            local p = job.target
            if p.Parent and not job.skipped
                and (p.Position - job.goalCF.Position).Magnitude > TRUCK.GroupRadius then
                table.insert(list, job)
            end
        end
        return list
    end

    local function Misplaced()
        local list = {}
        for _, job in ipairs(jobs) do
            local p = job.target
            if job.done and p.Parent then
                local off  = (p.Position - job.goalCF.Position).Magnitude > TRUCK.FixDistance
                local tilt = p.CFrame.UpVector:Dot(job.goalCF.UpVector) < TRUCK.FixTilt
                if off or tilt then table.insert(list, job) end
            end
        end
        return list
    end

    local function Strays()
        local list = {}
        for _, job in ipairs(jobs) do
            local p = job.target
            if p.Parent and Flat(p.Position - stackCenter).Magnitude > stackRadius then
                table.insert(list, job)
            end
        end
        return list
    end

    local ok, runErr = pcall(function()
        if hoverOnly then
            Collect(jobs, false, true)         -- own each chunk in the bed, delete it, move on
            return
        end

        -- 1) GATHER: quick passes first, then proper waits, until everything is near its spot
        for pass = 1, 6 do
            if State.BatchCancelled then return end
            local todo = NotGrouped()
            if #todo == 0 then break end
            Requeue(todo)
            Collect(todo, true, pass >= 3, pass < 3)
        end
        if State.BatchCancelled then return end

        Requeue(jobs)                          -- everything gets re-owned in the next step
        for _, job in ipairs(jobs) do job.tries = 0 end

        -- 2) OWN + DROP: it's all grouped now, so own every item and place the stack at once
        if not OwnThenPlace(jobs, true) then return end

        -- 3) FIX: re-place whatever flopped, all in one go
        for _ = 1, 3 do
            task.wait(TRUCK.FixSettle)
            local bad = Misplaced()
            if #bad == 0 then break end
            Requeue(bad, true)
            if not OwnThenPlace(bad, false) then return end
        end

        -- 4) STRAYS: anything still outside the stack area gets one more try
        for _ = 1, 2 do
            local strays = Strays()
            if #strays == 0 or State.BatchCancelled then break end
            Requeue(strays, true)
            if not OwnThenPlace(strays, false) then return end
        end

        local outside = #Strays()
        if outside > 0 then
            NotifyItems(("%d item(s) are still outside the stack area."):format(outside))
        end
    end)
    if not ok then warn("[LOT] Truck Tp error: " .. tostring(runErr)) end

    session:Stop()
    State.IsBusy = false
    if failed > 0 then
        NotifyItems(("%d item(s) couldn't be grabbed."):format(failed))
    end

    local success = ok and not State.BatchCancelled
    State.BatchCompleted:_Fire(success, #jobs)
    return success
end

local function RunBatch(jobs, returnToOrigin)
    if returnToOrigin == nil then
        returnToOrigin = Settings.ReturnToOrigin
    end

    if #jobs == 0 then
        State.BatchCompleted:_Fire(true, 0)
        return true
    end

    local char = Player.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not char or not root then
        State.BatchCompleted:_Fire(false, 0)
        return false
    end

    if Settings.TruckTp then
        return RunTruckBatch(jobs)
    end

    State.IsBusy         = true
    State.BatchCancelled = false

    local savedCFrame = root.CFrame

    for _, job in ipairs(jobs) do
        if State.BatchCancelled then break end
        if job.target and job.target.Parent then
            local ok, err = pcall(TeleportSingle, job.target, job.goalCF, root)
            if not ok then
                warn(("[LOT] TeleportSingle failed, skipping object: %s"):format(tostring(err)))
            end
        end
    end

    if returnToOrigin and root and root.Parent then
        root.CFrame = savedCFrame
    end

    State.IsBusy = false

    local success = not State.BatchCancelled
    State.BatchCompleted:_Fire(success, #jobs)
    return success
end

local function InitLassoGui()
    if State.LassoGui then State.LassoGui:Destroy() end
    local sg = Instance.new("ScreenGui")
    sg.Name           = "LassoDragGui"
    sg.ResetOnSpawn   = false
    sg.IgnoreGuiInset = true
    sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    sg.Parent         = game:GetService("CoreGui")

    local frame = Instance.new("Frame")
    frame.BackgroundColor3       = Settings.SelectionColor
    frame.BackgroundTransparency = 0.7
    frame.BorderSizePixel        = 0
    frame.Visible                = false
    frame.ZIndex                 = 10
    frame.Parent                 = sg

    local stroke           = Instance.new("UIStroke")
    stroke.Color           = Settings.SelectionColor:Lerp(Color3.new(1, 1, 1), 0.45)
    stroke.Thickness       = 2
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.Parent          = frame

    State.LassoGui   = sg
    State.LassoFrame = frame
end

local function UpdateLassoFrame(currentPos)
    if not State.LassoFrame or not State.LassoStartPos then return end
    local minX = math.min(State.LassoStartPos.X, currentPos.X)
    local minY = math.min(State.LassoStartPos.Y, currentPos.Y)
    local maxX = math.max(State.LassoStartPos.X, currentPos.X)
    local maxY = math.max(State.LassoStartPos.Y, currentPos.Y)
    State.LassoFrame.Position = UDim2.fromOffset(minX, minY)
    State.LassoFrame.Size     = UDim2.fromOffset(maxX - minX, maxY - minY)
    State.LassoFrame.Visible  = true
end

local function SelectObjectsInLassoRect(startPos, endPos)
    local minX = math.min(startPos.X, endPos.X)
    local minY = math.min(startPos.Y, endPos.Y)
    local maxX = math.max(startPos.X, endPos.X)
    local maxY = math.max(startPos.Y, endPos.Y)
    if (maxX - minX) < 6 or (maxY - minY) < 6 then return end

    local playerModels = workspace:FindFirstChild("PlayerModels")
    if not playerModels then return end

    local inset = GuiService:GetGuiInset()
    local selectedSet, seen, added = {}, {}, {}
    for _, o in ipairs(State.SelectedObjects) do selectedSet[o] = true end

    for _, obj in ipairs(playerModels:GetDescendants()) do
        if obj:IsA("BasePart") then
            local main = getObjectData(obj)
            if main and not seen[main] then
                seen[main] = true
                local screenPos, onScreen = Camera:WorldToScreenPoint(main.Position)
                local sx, sy = screenPos.X + inset.X, screenPos.Y + inset.Y
                if onScreen and screenPos.Z > 0 and sx >= minX and sx <= maxX and sy >= minY and sy <= maxY then
                    if selectedSet[main] then
                        selectedSet[main] = nil
                    else
                        selectedSet[main] = true
                        table.insert(added, main)
                    end
                end
            end
        end
    end

    local result = {}
    for _, o in ipairs(State.SelectedObjects) do
        if selectedSet[o] then table.insert(result, o) end
    end
    for _, o in ipairs(added) do table.insert(result, o) end
    State.SelectedObjects = result

    UpdateVisuals()
end

-- Drag-to-select. Works with touch (finger down, drag, release) and mouse (hold left click).
local LASSO_ACTION = "ItemsLassoSelect"

local function LassoPointerPos(input)
    if input.UserInputType == Enum.UserInputType.Touch then
        return Vector2.new(input.Position.X, input.Position.Y) + GuiService:GetGuiInset()
    end
    return UIS:GetMouseLocation()
end

local function UnbindLasso()
    ContextActionService:UnbindAction(LASSO_ACTION)
    if State.LassoUpdateConn then
        State.LassoUpdateConn:Disconnect()
        State.LassoUpdateConn = nil
    end
    State.LassoDragging = false
    State.LassoInput    = nil
    if State.LassoFrame then State.LassoFrame.Visible = false end
end

local function BindLasso()
    UnbindLasso()
    if not State.LassoFrame then InitLassoGui() end

    -- follow the finger / mouse while dragging
    State.LassoUpdateConn = RunService.RenderStepped:Connect(function()
        if State.LassoDragging and State.LassoInput then
            State.LassoLastPos = LassoPointerPos(State.LassoInput)
            UpdateLassoFrame(State.LassoLastPos)
        end
    end)

    -- high priority + Sink: the drag doesn't also spin the camera
    ContextActionService:BindActionAtPriority(LASSO_ACTION, function(_, inputState, input)
        local sink = Enum.ContextActionResult.Sink

        if inputState == Enum.UserInputState.Begin then
            if State.LassoDragging then return sink end
            State.LassoDragging = true
            State.LassoInput    = input
            State.LassoStartPos = LassoPointerPos(input)
            State.LassoLastPos  = State.LassoStartPos
            return sink
        end

        local mine = State.LassoDragging and State.LassoInput
            and input.UserInputType == State.LassoInput.UserInputType
            and (input.UserInputType ~= Enum.UserInputType.Touch or input == State.LassoInput)
        if not mine then return sink end

        if inputState == Enum.UserInputState.End then
            local endPos = LassoPointerPos(input)
            State.LassoDragging = false
            State.LassoInput    = nil
            if State.LassoFrame then State.LassoFrame.Visible = false end
            SelectObjectsInLassoRect(State.LassoStartPos, endPos)
        elseif inputState == Enum.UserInputState.Cancel then
            State.LassoDragging = false
            State.LassoInput    = nil
            if State.LassoFrame then State.LassoFrame.Visible = false end
        end
        return sink
    end, false, Enum.ContextActionPriority.High.Value, Enum.UserInputType.Touch, Enum.UserInputType.MouseButton1)
end

local function GetMainPartSizeY(model)
    local main = model:FindFirstChild("Main") or model:FindFirstChildWhichIsA("BasePart")
    if not main then return nil end
    return math.round(main.Size.Y * 100) / 100
end

local function AllSelectedSameType()
    if #State.SelectedObjects == 0 then return false, "Queue is empty." end
    local refName, refSig, refTreeClass, refSizeY
    for _, obj in ipairs(State.SelectedObjects) do
        if not (obj and obj.Parent) then continue end
        local model     = obj:FindFirstAncestorOfClass("Model")
        local name      = model and GetItemName(model) or obj.Name
        local sig       = model and GetModelSignature(model) or (obj.ClassName .. ":" .. obj.Name)
        local treeClass = model and GetTreeClass(model) or nil
        local sizeY     = model and GetMainPartSizeY(model) or nil

        if not refName then
            refName = name; refSig = sig
            refTreeClass = treeClass; refSizeY = sizeY
        else
            if name ~= refName or sig ~= refSig then
                return false, "Mixed item types — all items must be identical."
            end
            if treeClass ~= refTreeClass then
                return false, "Mixed wood types — all items must be the same tree class."
            end
            if sizeY ~= nil and refSizeY ~= nil then
                if Settings.MatchPlankSize and math.abs(sizeY - refSizeY) > 1 then
                    return false, "Mixed sizes — all items must be the same size."
                end
            end
        end
    end
    return true, "OK"
end

local function GetStackPositions(origin, itemSize, countX, countY, countZ, totalItems, stackRotation)
    stackRotation = stackRotation or CFrame.new()
    local stepX = itemSize.X + Settings.StackPadding
    local stepY = itemSize.Y
    local stepZ = itemSize.Z + Settings.StackPadding

    local raw = {}
    for y = 0, countY - 1 do
        for z = 0, countZ - 1 do
            for x = 0, countX - 1 do
                table.insert(raw, Vector3.new(x * stepX, y * stepY, z * stepZ))
                if #raw >= totalItems then break end
            end
            if #raw >= totalItems then break end
        end
        if #raw >= totalItems then break end
    end

    local sumX, sumZ = 0, 0
    for _, p in ipairs(raw) do sumX += p.X; sumZ += p.Z end
    local cx = sumX / #raw
    local cz = sumZ / #raw

    local positions = {}
    for _, p in ipairs(raw) do
        local centered = Vector3.new(p.X - cx, p.Y, p.Z - cz)
        table.insert(positions, origin + stackRotation:VectorToWorldSpace(centered))
    end
    return positions
end

local function GetPyramidCapacity(countX, countZ)
    local total, layer = 0, 0
    while true do
        local lx = countX - layer
        local lz = countZ - layer
        if lx <= 0 or lz <= 0 then break end
        total += lx * lz
        layer += 1
    end
    return math.max(total, 1)
end

local function GetPyramidPositions(origin, itemSize, countX, countZ, totalItems, stackRotation)
    stackRotation = stackRotation or CFrame.new()
    local stepX = itemSize.X + Settings.StackPadding
    local stepY = itemSize.Y
    local stepZ = itemSize.Z + Settings.StackPadding

    local raw   = {}
    local layer = 0

    while #raw < totalItems do
        local lx = countX - layer
        local lz = countZ - layer
        if lx <= 0 or lz <= 0 then break end

        local offsetX = layer * stepX * 0.5
        local offsetZ = layer * stepZ * 0.5

        for z = 0, lz - 1 do
            for x = 0, lx - 1 do
                table.insert(raw, Vector3.new(
                    x * stepX + offsetX,
                    layer * stepY,
                    z * stepZ + offsetZ
                ))
                if #raw >= totalItems then break end
            end
            if #raw >= totalItems then break end
        end
        layer += 1
    end

    local sumX, sumZ = 0, 0
    for _, p in ipairs(raw) do sumX += p.X; sumZ += p.Z end
    local cx = sumX / #raw
    local cz = sumZ / #raw

    local positions = {}
    for _, p in ipairs(raw) do
        local centered = Vector3.new(p.X - cx, p.Y, p.Z - cz)
        table.insert(positions, origin + stackRotation:VectorToWorldSpace(centered))
    end
    return positions
end

-- Capacity of the current sort grid / pyramid, capped by how many items are selected.
local function GetStackCount()
    local capacity = Settings.PyramidMode
        and GetPyramidCapacity(Settings.StackX, Settings.StackZ)
        or  (Settings.StackX * Settings.StackY * Settings.StackZ)
    return math.min(capacity, #State.SelectedObjects)
end

-- First valid selected item: its model, part size and model bounding-box size.
local function GetReferenceItem()
    for _, obj in ipairs(State.SelectedObjects) do
        if obj and obj.Parent then
            local model = obj:FindFirstAncestorOfClass("Model") or obj.Parent
            local _, bbSize = model:GetBoundingBox()
            return model, obj.Size, bbSize
        end
    end
end

-- Grid or pyramid positions for a given origin.
local function GetLayoutPositions(origin, itemSize, count, stackRotation)
    if Settings.PyramidMode then
        return GetPyramidPositions(origin, itemSize, Settings.StackX, Settings.StackZ, count, stackRotation)
    end
    return GetStackPositions(origin, itemSize, Settings.StackX, Settings.StackY, Settings.StackZ, count, stackRotation)
end

local function ClearStackPreview()
    if State.StackPreviewConn then State.StackPreviewConn:Disconnect() State.StackPreviewConn = nil end
    for _, box in ipairs(State.StackPreviewBoxes) do if box and box.Parent then box:Destroy() end end
    State.StackPreviewBoxes = {}
    for _, p in ipairs(State.StackPreviewParts) do if p and p.Parent then p:Destroy() end end
    State.StackPreviewParts = {}
end

local function SetTpBtnLabel(label)
    if State.TpBtn and State.TpBtn.SetText then
        State.TpBtn:SetText(label)
    end
end

local function SetStackBtnLabel(label)
    if State.StackStartBtn and State.StackStartBtn.SetText then
        State.StackStartBtn:SetText(label)
    end
end

local function StopStackMode(silent)
    State.StackMode     = false
    State.StackRotation = CFrame.new()
    State.ItemRotation  = CFrame.new()
    ClearStackPreview()
    if not silent then
        SetStackBtnLabel("Start")
    end
end

local function RotatedBoundingSize(size, rotation)
    local c1 = rotation.RightVector
    local c2 = rotation.UpVector
    local c3 = -rotation.LookVector
    return Vector3.new(
        math.abs(c1.X)*size.X + math.abs(c2.X)*size.Y + math.abs(c3.X)*size.Z,
        math.abs(c1.Y)*size.X + math.abs(c2.Y)*size.Y + math.abs(c3.Y)*size.Z,
        math.abs(c1.Z)*size.X + math.abs(c2.Z)*size.Y + math.abs(c3.Z)*size.Z
    )
end

local function StartStackMode()
    if State.StackMode then StopStackMode() return end
    if State.DeleteMode then
        NotifyItems("Turn off Delete Mode to sort items.")
        return
    end

    local ok, why = AllSelectedSameType()
    if not ok then
        if State.Library then State.Library:Notify("Items", why) end
        return
    end

    local refModel, refSize, refBBSize = GetReferenceItem()
    if not refModel then return end

    ClearStackPreview()

    local function AddPreview()
        local clone = refModel:Clone()
        for _, desc in ipairs(clone:GetDescendants()) do
            if desc:IsA("BasePart") then
                desc.Transparency = 0.55
                desc.Anchored     = true
                desc.CanCollide   = false
                desc.CanTouch     = false
                desc.CastShadow   = false
            end
        end
        clone.PrimaryPart = clone:FindFirstChild("Main") or clone:FindFirstChildWhichIsA("BasePart")
        clone.Parent = workspace
        table.insert(State.StackPreviewParts, clone)
        table.insert(State.StackPreviewBoxes, NewSelectionBox(clone, Settings.OutlineThickness, Settings.FillTransparency))
    end

    local function RemovePreview()
        local clone = table.remove(State.StackPreviewParts)
        local box   = table.remove(State.StackPreviewBoxes)
        if box   then box:Destroy()   end
        if clone then clone:Destroy() end
    end

    -- keep the number of preview items in step with the current settings
    local function SyncPreviewCount()
        local want = GetStackCount()
        while #State.StackPreviewParts < want do AddPreview() end
        while #State.StackPreviewParts > want do RemovePreview() end
    end

    State.StackMode = true
    SetStackBtnLabel("Stop")

    local rayParams = RaycastParams.new()
    rayParams.FilterType = Enum.RaycastFilterType.Exclude

    State.StackPreviewConn = RunService.RenderStepped:Connect(function()
        if not State.StackMode then return end

        SyncPreviewCount()
        rayParams.FilterDescendantsInstances = BuildRayExclude()
        local unitRay = TapRay()
        local result  = workspace:Raycast(unitRay.Origin, unitRay.Direction * 500, rayParams)

        local itemSize = RotatedBoundingSize(refSize, State.ItemRotation)
        local origin   = result
            and (result.Position + Vector3.new(0, RotatedBoundingSize(refBBSize, State.ItemRotation).Y * 0.5, 0))
            or  (unitRay.Origin + unitRay.Direction * 40)

        local positions = GetLayoutPositions(origin, itemSize, #State.StackPreviewParts, State.StackRotation)
        for i, preview in ipairs(State.StackPreviewParts) do
            if positions[i] then
                preview:PivotTo(CFrame.new(positions[i]) * State.StackRotation * State.ItemRotation)
            end
        end
    end)
end

local function PerformStackExecute(hitPos)
    if not State.StackMode then return end
    if not AllSelectedSameType() then StopStackMode() return end

    local refModel, refSize, refBBSize = GetReferenceItem()
    if not refModel then StopStackMode() return end

    local stackCount   = GetStackCount()
    local stackRot     = State.StackRotation
    local itemRot      = State.ItemRotation

    local origin = hitPos + Vector3.new(0, RotatedBoundingSize(refBBSize, itemRot).Y * 0.5, 0)
    local goals  = GetLayoutPositions(origin, RotatedBoundingSize(refSize, itemRot), stackCount, stackRot)

    StopStackMode(true)

    local jobs = {}
    for i = 1, stackCount do
        local obj = State.SelectedObjects[i]
        if obj and obj.Parent then
            table.insert(jobs, {
                target = obj,
                goalCF = CFrame.new(goals[i] or origin) * stackRot * itemRot,
            })
        end
    end

    task.spawn(function()
        SetStackBtnLabel("Stop")
        RunBatch(jobs)
        SetStackBtnLabel("Start")
        if not Settings.KeepSelected then State.SelectedObjects = {} end
        UpdateVisuals()
    end)
end

local function PerformSingleSelect()
    local main = getObjectData(TapTarget)
    if main then
        local idx = table.find(State.SelectedObjects, main)
        if not idx then
            table.insert(State.SelectedObjects, main)
        else
            table.remove(State.SelectedObjects, idx)
        end
        UpdateVisuals()
    end
end

local function PerformGroupSelect()
    local _, _, targetModel = getObjectData(TapTarget)
    if not targetModel then return end

    local targetItemName  = GetItemName(targetModel)
    if not targetItemName then return end
    local targetOwnerIden = GetOwnerIdentity(targetModel)
    local targetSig       = GetModelSignature(targetModel)
    local targetTreeClass = GetTreeClass(targetModel)
    local targetSizeY     = GetMainPartSizeY(targetModel)

    local playerModels = workspace:FindFirstChild("PlayerModels")
    if not playerModels then return end

    local selectedSet = {}
    for _, o in ipairs(State.SelectedObjects) do selectedSet[o] = true end

    local seen, added = {}, {}
    for _, obj in ipairs(playerModels:GetDescendants()) do
        if obj:IsA("Model")
            and GetItemName(obj) == targetItemName
            and GetOwnerIdentity(obj) == targetOwnerIden
            and GetTreeClass(obj) == targetTreeClass
        then
            local okSize = true
            if Settings.MatchPlankSize and targetSizeY ~= nil then
                local sy = GetMainPartSizeY(obj)
                okSize = sy ~= nil and math.abs(sy - targetSizeY) <= 1
            end
            if okSize and GetModelSignature(obj) == targetSig then
                local rawPart = obj:FindFirstChild("Main") or obj:FindFirstChildWhichIsA("BasePart")
                if rawPart then
                    local main = getObjectData(rawPart)
                    if main and not seen[main] then
                        seen[main] = true
                        if selectedSet[main] then
                            selectedSet[main] = nil
                        else
                            selectedSet[main] = true
                            table.insert(added, main)
                        end
                    end
                end
            end
        end
    end

    local result = {}
    for _, o in ipairs(State.SelectedObjects) do
        if selectedSet[o] then table.insert(result, o) end
    end
    for _, o in ipairs(added) do table.insert(result, o) end
    State.SelectedObjects = result

    UpdateVisuals()
end

local function PerformClear()
    if State.StackMode then StopStackMode() end
    State.SelectedObjects = {}
    State.BatchCancelled  = true
    UpdateVisuals()
end

local DeleteBtn

local function ResetDeleteArm()
    State.DeleteArmedAt = 0
    if DeleteBtn then DeleteBtn:SetText("Delete") end
end

-- fires the game's DestroyStructure remote for every selected item
local function PerformDelete()
    if State.DeleteBusy then
        State.DeleteCancel = true
        return
    end
    if not State.DeleteMode then
        NotifyItems("Turn on Delete Mode first.")
        return
    end

    local models, seen = {}, {}
    for _, part in ipairs(State.SelectedObjects) do
        local model = part and DeleteTopModel(part)
        if model and not seen[model] then
            seen[model] = true
            table.insert(models, model)
        end
    end
    if #models == 0 then
        NotifyItems("Nothing selected to delete.")
        return
    end

    -- two presses, so a stray tap can't wipe a build
    if State.DeleteArmedAt == 0 or tick() - State.DeleteArmedAt > 5 then
        State.DeleteArmedAt = tick()
        if DeleteBtn then DeleteBtn:SetText("Confirm " .. #models) end
        NotifyItems(("Press again within 5 seconds to delete %d item(s)."):format(#models))
        local armed = State.DeleteArmedAt
        task.delay(5.1, function()
            if State.DeleteArmedAt == armed and not State.DeleteBusy then
                ResetDeleteArm()
            end
        end)
        return
    end
    ResetDeleteArm()

    State.DeleteBusy   = true
    State.DeleteCancel = false
    if DeleteBtn then DeleteBtn:SetText("Stop") end

    task.spawn(function()
        local remote  = ReplicatedStorage:WaitForChild("Interaction"):WaitForChild("DestroyStructure")
        local pending = models

        local function Gone(m) return not m:IsDescendantOf(workspace) end

        -- The server rate-limits the destroy remote, so never fire it faster than
        -- Settings.DeleteDelay (0.8s by default). Waits in small slices so Stop is instant.
        local lastFire = 0
        local function WaitForSlot()
            while not State.DeleteCancel and tick() - lastFire < Settings.DeleteDelay do
                task.wait()
            end
        end

        local function Fire(m)
            WaitForSlot()
            if State.DeleteCancel or Gone(m) then return end
            lastFire = tick()
            pcall(remote.FireServer, remote, m)
        end

        NotifyItems(("Deleting %d item(s), about %d seconds."):format(
            #pending, math.ceil(#pending * Settings.DeleteDelay)))

        -- One fire per slot. After a pass, whatever is left gets retried (never gives up on
        -- its own) until everything is gone or you press Stop.
        local pass, idle = 0, 0
        while #pending > 0 and not State.DeleteCancel do
            pass += 1
            local before = #pending

            for _, m in ipairs(pending) do
                if State.DeleteCancel then break end
                if not Gone(m) then Fire(m) end
            end

            -- give the last one time to land before judging what is left
            WaitForSlot()

            local left = {}
            for _, m in ipairs(pending) do
                if not Gone(m) then table.insert(left, m) end
            end
            pending = left

            if #pending == before then idle += 1 else idle = 0 end
            if #pending > 0 and not State.DeleteCancel and idle == 5 then
                NotifyItems(("%d item(s) aren't going away, still trying. Press Stop to give up."):format(#pending))
            end
        end

        -- if you stopped it, list what is left (F9 console)
        for _, model in ipairs(pending) do
            local t = model:FindFirstChild("Type")
            warn(("[Delete] still in world: %s | Type=%s | Owner=%s"):format(
                model.Name, t and tostring(t.Value) or "?", tostring(GetOwnerIdentity(model))))
        end

        local deleted   = #models - #pending
        local cancelled = State.DeleteCancel
        State.DeleteBusy   = false
        State.DeleteCancel = false

        -- keep only what is still in the world
        local keep = {}
        for _, part in ipairs(State.SelectedObjects) do
            if part and part:IsDescendantOf(workspace) then table.insert(keep, part) end
        end
        State.SelectedObjects = keep
        UpdateVisuals()

        if DeleteBtn then DeleteBtn:SetText("Delete") end
        if cancelled then
            NotifyItems(("Stopped after %d item(s)."):format(deleted))
        elseif #pending > 0 then
            NotifyItems(("Deleted %d item(s), %d couldn't be deleted."):format(deleted, #pending))
        else
            NotifyItems(("Deleted %d item(s)."):format(deleted))
        end
    end)
end

local function PerformExecute()
    if State.IsBusy then
        State.BatchCancelled = true
        return
    end

    if State.DeleteMode then
        NotifyItems("Turn off Delete Mode to teleport items.")
        return
    end

    if #State.SelectedObjects == 0 or not Player.Character then return end
    local char = Player.Character
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then return end

    local finalPos = root.Position

    local jobs = {}
    for _, obj in ipairs(State.SelectedObjects) do
        if obj and obj.Parent then
            table.insert(jobs, {
                target = obj,
                goalCF = PlayerAlignedCFrame(finalPos, root)
            })
        end
    end

    task.spawn(function()
        SetTpBtnLabel("Stop")
        RunBatch(jobs)

        SetTpBtnLabel("Start")
        if not Settings.KeepSelected then State.SelectedObjects = {} end
        UpdateVisuals()
    end)
end

function LooseObjectTeleport.Select(part)
    assert(typeof(part) == "Instance" and part:IsA("BasePart"), "LOT.Select: expected BasePart")
    if State.IsBusy then warn("LOT.Select: ignored — batch running.") return end
    if not table.find(State.SelectedObjects, part) then
        table.insert(State.SelectedObjects, part)
        UpdateVisuals()
    end
end

function LooseObjectTeleport.Deselect(part)
    local idx = table.find(State.SelectedObjects, part)
    if idx then table.remove(State.SelectedObjects, idx) UpdateVisuals() end
end

function LooseObjectTeleport.Clear()
    PerformClear()
end

function LooseObjectTeleport.TeleportTo(goalCF, returnToOrigin)
    assert(typeof(goalCF) == "CFrame", "LOT.TeleportTo: expected CFrame")
    if #State.SelectedObjects == 0 then return false end
    if State.IsBusy then warn("LOT.TeleportTo: ignored — batch running.") return false end
    local jobs = {}
    for _, obj in ipairs(State.SelectedObjects) do
        if obj and obj.Parent then table.insert(jobs, { target = obj, goalCF = goalCF }) end
    end
    local success = RunBatch(jobs, returnToOrigin)
    State.SelectedObjects = {}
    UpdateVisuals()
    return success
end

function LooseObjectTeleport.TeleportObjectTo(part, goalCF, returnToOrigin)
    assert(typeof(part) == "Instance" and part:IsA("BasePart"), "LOT.TeleportObjectTo: expected BasePart")
    assert(typeof(goalCF) == "CFrame", "LOT.TeleportObjectTo: expected CFrame")
    if State.IsBusy then warn("LOT.TeleportObjectTo: ignored — batch running.") return false end
    return RunBatch({ { target = part, goalCF = goalCF } }, returnToOrigin)
end

function LooseObjectTeleport.TeleportMany(jobs, returnToOrigin)
    assert(type(jobs) == "table", "LOT.TeleportMany: expected table of jobs")
    if State.IsBusy then warn("LOT.TeleportMany: ignored — batch running.") return false end
    return RunBatch(jobs, returnToOrigin)
end

function LooseObjectTeleport.WaitForBatch()
    if not State.IsBusy then return true, 0 end
    return State.BatchCompleted:Wait()
end

function LooseObjectTeleport.IsBusy()
    return State.IsBusy
end

function LooseObjectTeleport.GetQueueSize()
    return #State.SelectedObjects
end

LooseObjectTeleport.BatchCompleted = nil

function LooseObjectTeleport.Init(Tab, LibraryInstance)
    State.Library = LibraryInstance
    LooseObjectTeleport.BatchCompleted = State.BatchCompleted

    for _, conn in ipairs(State.Connections) do conn:Disconnect() end
    State.Connections = {}
    UnbindLasso()
    InitLassoGui()

    local ClickToggle, GroupToggle, LassoToggle

    local function DisableOtherSelectionModes(except)
        if except ~= "click" and State.ClickSelectMode then
            State.ClickSelectMode = false
            if ClickToggle then ClickToggle:SetState(false) end
        end
        if except ~= "group" and State.GroupSelectMode then
            State.GroupSelectMode = false
            if GroupToggle then GroupToggle:SetState(false) end
        end
        if except ~= "lasso" and State.LassoMode then
            State.LassoMode     = false
            State.LassoDragging = false
            if State.LassoFrame then State.LassoFrame.Visible = false end
            if LassoToggle then LassoToggle:SetState(false) end
        end
    end

    -- Selection tools
    Tab:CreateSection("Selection Tools")
    ClickToggle = Tab:CreateToggle("Click Selection", false, function(val)
        State.ClickSelectMode = val
        if val then DisableOtherSelectionModes("click") end
    end)
    GroupToggle = Tab:CreateToggle("Group Selection", false, function(val)
        State.GroupSelectMode = val
        if val then DisableOtherSelectionModes("group") end
    end)
    LassoToggle = Tab:CreateToggle("Lasso Selection", false, function(val)
        State.LassoMode = val
        if val then
            DisableOtherSelectionModes("lasso")
            BindLasso()
        else
            UnbindLasso()
        end
    end)

    Tab:CreateToggle("Truck Tp", false, function(val)
        Settings.TruckTp = val
        if val then NotifyItems("Truck Tp on: sit in your truck's driver seat, then teleport or place a stack.") end
    end):AddTooltip("Uses your truck to take ownership of everything in the bed and teleport the whole batch at once. You must be sitting in the truck.")

    local MainRow = Tab:CreateRow()
    MainRow:CreateAction("Clear Selection", "Clear", PerformClear)
    State.TpBtn = MainRow:CreateAction("Teleport Selection", "Start", function()
        task.spawn(PerformExecute)
    end)


    -- Sorting
    Tab:CreateSection("Sorting")
    Tab:CreateSlider("X", 1, 40, Settings.StackX, function(val) Settings.StackX = val end)
    Tab:CreateSlider("Y", 1, 20, Settings.StackY, function(val) Settings.StackY = val end)
    Tab:CreateSlider("Z", 1, 40, Settings.StackZ, function(val) Settings.StackZ = val end)
    Tab:CreateSlider("Padding (tenths)", 0, 10, math.floor(Settings.StackPadding * 10 + 0.5), function(val)
        Settings.StackPadding = val / 10
    end)

    local StackRow = Tab:CreateRow()
    State.StackStartBtn = StackRow:CreateAction("Sort Selected Objects", "Start", function()
        if State.StackMode then
            StopStackMode()
        elseif State.IsBusy then
            State.BatchCancelled = true
        else
            StartStackMode()
        end
    end)

    Tab:CreateAction("Place Stack", "Place", function()
        if not State.StackMode or State.IsBusy then return end
        local result, ray = TapRaycast()
        local hit = result and result.Position or (ray.Origin + ray.Direction * 40)
        task.spawn(PerformStackExecute, hit)
    end)
    Tab:CreateAction("Rotate (X)", "Rotate", function()
        if State.StackMode then
            State.ItemRotation = State.ItemRotation * CFrame.Angles(0, math.rad(90), 0)
        end
    end)
    Tab:CreateAction("Rotate (Y)", "Rotate", function()
        if State.StackMode then
            State.ItemRotation = State.ItemRotation * CFrame.Angles(math.rad(90), 0, 0)
        end
    end)
    Tab:CreateToggle("Pyramid Sorter", false, function(val)
        Settings.PyramidMode = val
    end):AddTooltip("Stacks objects into a pyramid shape. Y layer is unused in pyramid mode.")

    -- Delete
    Tab:CreateSection("Delete")
    Tab:CreateToggle("Delete Mode", false, function(val)
        if State.StackMode then StopStackMode(true) end
        State.SelectedObjects = {}
        UpdateVisuals()
        State.DeleteMode = val
        ResetDeleteArm()
        if val then
            NotifyItems("Delete Mode: pick a category, then select with Click / Group / Lasso Selection. Only your own items can be picked.")
        end
    end):AddTooltip("While on, the selection tools pick your own items in the chosen category (\"Everything I Own\" picks anything). Press Delete Selected twice to confirm.")

    Tab:CreateDropdown("Category", DELETE_CATEGORIES, State.DeleteCategory, function(val)
        State.DeleteCategory = val
        State.SelectedObjects = {}
        UpdateVisuals()
        ResetDeleteArm()
    end)

    Tab:CreateSlider("Delete Delay (ms)", 500, 2000, math.floor(Settings.DeleteDelay * 1000 + 0.5), function(val)
        Settings.DeleteDelay = (tonumber(val) or 800) / 1000
    end):AddTooltip("Time between delete requests. The server rate-limits the destroy remote, so about 800 is the sweet spot; lower may get ignored.")

    local DeleteRow = Tab:CreateRow()
    DeleteBtn = DeleteRow:CreateAction("Delete Selected", "Delete", function()
        task.spawn(PerformDelete)
    end)

    -- Settings
    Tab:CreateSection("Settings")
    Tab:CreateToggle("Keep Selection After TP", false, function(val)
        Settings.KeepSelected = val
    end)
    Tab:CreateToggle("Return To Origin After TP", true, function(val)
        Settings.ReturnToOrigin = val
    end)
    Tab:CreateToggle("Match Plank Y Size (Group Select)", true, function(val)
        Settings.MatchPlankSize = val
    end):AddTooltip("When on, group selection only picks planks within 1 stud of the target's Y size. When off, Y size is ignored.")
    Tab:CreateSlider("Ownership Timeout (s)", 1, 6, Settings.OwnershipTimeout, function(val)
        Settings.OwnershipTimeout = val
    end):AddTooltip("Max amount of seconds to attempt obtaining ownership of the object.")


    -- Tap handling (click / group select)
    local tapStart, tapTime, tapKind, tapInput
    local lastAct = 0

    table.insert(State.Connections, UIS.InputBegan:Connect(function(input, processed)
        if processed then return end
        local kind = input.UserInputType
        if kind ~= Enum.UserInputType.Touch and kind ~= Enum.UserInputType.MouseButton1 then return end
        tapKind = kind
        tapInput = input
        tapStart = Vector2.new(input.Position.X, input.Position.Y)
        tapTime = tick()
    end))

    table.insert(State.Connections, UIS.InputEnded:Connect(function(input)
        if input.UserInputType ~= tapKind then return end
        if tapKind == Enum.UserInputType.Touch and input ~= tapInput then return end
        tapKind = nil
        if State.IsBusy then return end
        if not (State.StackMode or State.GroupSelectMode or State.ClickSelectMode) then return end
        local pos = Vector2.new(input.Position.X, input.Position.Y)
        if (pos - tapStart).Magnitude > 25 or tick() - tapTime > 0.6 then return end
        if tick() - lastAct < 0.2 then return end
        lastAct = tick()
        TapPos = pos + GuiService:GetGuiInset()
        if State.StackMode then return end
        TapTarget = FindTapTarget()
        if State.GroupSelectMode then
            task.spawn(PerformGroupSelect)
        elseif State.ClickSelectMode then
            PerformSingleSelect()
        end
    end))

    UpdateVisuals()
end

function LooseObjectTeleport.Unload()
    StopStackMode(true)
    UnbindLasso()
    for _, conn in ipairs(State.Connections) do conn:Disconnect() end
    for _, v in pairs(State.SelectionBoxes) do v:Destroy() end
    if State.LassoGui then State.LassoGui:Destroy() end
end

return LooseObjectTeleport
]==]

    ------------------------------------------------------------------
    -- Adapter: maps the Items module's Tab API onto this UI library
    ------------------------------------------------------------------
    local tab = ui.category("Items")
    local cur
    local null = setmetatable({}, {__index = function() return function(self) return self end end})

    local function sec()
        if not cur then cur = tab.section("Items") end
        return cur
    end

    local api = {}

    function api:CreateSection(name)
        cur = tab.section(tostring(name))
        return null
    end

    function api:CreateRow()
        return self
    end

    function api:CreateToggle(title, default, cb)
        local state = default == true
        local t = sec().toggle(title, function(v)
            state = v and true or false
            if cb then cb(state) end
        end, default == true or nil)
        local obj = {}
        function obj:SetState(v)
            v = v and true or false
            if state == v then return end -- avoid redundant callbacks / re-entrancy
            t:ChangeState(v)
        end
        function obj:GetState() return state end
        function obj:AddTooltip() return self end
        return obj
    end

    function api:CreateAction(title, btnText, cb)
        local obj = {}
        -- no tags, running shows abort
        local function label(t)
            if t == "Stop" then return "Abort " .. title end
            local n = type(t) == "string" and t:match("^Confirm%s+(.+)$")
            if n then return "Confirm " .. title .. " (" .. n .. ")" end
            return title
        end
        local b = sec().button(label(btnText), function()
            if cb then cb() end
        end, true)
        if b and b.text then
            b.text.TextSize = 13
            b.text.TextTruncate = Enum.TextTruncate.AtEnd
        end
        function obj:SetText(t)
            if b and b.text then b.text.Text = label(t) end
        end
        function obj:SetFullText(t)
            if b and b.text then b.text.Text = t end
        end
        function obj:AddTooltip() return self end
        return obj
    end

    function api:CreateDropdown(title, options, default, cb)
        local list = {}
        for _, o in ipairs(options) do table.insert(list, o) end
        local d = sec().dropdown(title, function(v)
            if cb then cb(v) end
        end, list)
        if d and default then
            pcall(function() d:Set(default, true) end)
        end
        local obj = {}
        function obj:AddTooltip() return self end
        return obj
    end

    function api:CreateSlider(title, min, max, default, cb)
        default = math.clamp(tonumber(default) or min, min, max)
        sec().slider(title, function(v)
            if cb then cb(tonumber(v)) end
        end, min, max, default, true)
        local obj = {}
        function obj:AddTooltip() return self end
        return obj
    end

    for _, name in ipairs({"CreateToggle", "CreateAction", "CreateSlider", "CreateDropdown"}) do
        local fn = api[name]
        api[name] = function(self, ...)
            local ok, res = pcall(fn, self, ...)
            if ok then return res end
            warn("[items] " .. name .. " failed: " .. tostring(res))
            return null
        end
    end

    ------------------------------------------------------------------
    -- Load + run
    ------------------------------------------------------------------
    local lib = {}
    function lib:Notify(title, text)
        ui.notify("notify", tostring(text), 3)
    end

    task.spawn(function()
        local ok, module = pcall(function() return loadstring(source)() end)
        if ok and module then
            local ok2, err = pcall(module.Init, api, lib)
            if not ok2 then warn("[items] init failed: " .. tostring(err)) end
        else
            warn("[items] load failed: " .. tostring(module))
        end
    end)
end

-- -Settings
library.ThemeEditor(ui)

local settings = ui.category("Settings")
local sec = settings.section("UI")
sec.textbox("Config Name", function(t) print("Config", t) end, "name...")
sec.keybind("Toggle UI", function() ui.mainframe.Visible = not ui.mainframe.Visible end, Enum.KeyCode.RightShift)
sec.label("Azure UI Library")

-- -Button  (44px circle, same colours as the HTML "A" button)
local btn = Instance.new("TextButton")
btn.Name = "ToggleUI"
btn.Parent = ui.screengui
btn.AnchorPoint = Vector2.new(0, 0.5)
btn.Size = UDim2.new(0, 44, 0, 44)
btn.Position = UDim2.new(0, 10, 0.5, 0)
btn.BackgroundColor3 = Color3.fromRGB(36, 41, 51)
btn.AutoButtonColor = false
btn.Text = "A"
btn.TextColor3 = Color3.fromRGB(236, 239, 244)
btn.Font = Enum.Font.GothamBold
btn.TextSize = 20
Instance.new("UICorner", btn).CornerRadius = UDim.new(1, 0)
local btnStroke = Instance.new("UIStroke")
btnStroke.Color = Color3.fromRGB(61, 68, 85)
btnStroke.Thickness = 1
btnStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
btnStroke.Parent = btn

-- tap toggles the UI, dragging (> 4px) only moves the button
local moved = false
btn.MouseButton1Click:Connect(function()
	if moved then
		moved = false
		return
	end
	ui.mainframe.Visible = not ui.mainframe.Visible
end)

-- -Drag
local drag, start, origin
btn.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
		drag, start, origin = true, i.Position, btn.Position
		moved = false
		i.Changed:Connect(function()
			if i.UserInputState == Enum.UserInputState.End then drag = false end
		end)
	end
end)
game:GetService("UserInputService").InputChanged:Connect(function(i)
	if drag and (i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseMovement) then
		local d = i.Position - start
		if math.abs(d.X) + math.abs(d.Y) > 4 then
			moved = true
		end
		if moved then
			btn.Position = UDim2.new(origin.X.Scale, origin.X.Offset + d.X, origin.Y.Scale, origin.Y.Offset + d.Y)
		end
	end
end)

ui.notify("notify", "Azure loaded", 4)
