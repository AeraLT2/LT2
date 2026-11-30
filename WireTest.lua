local library = {}
local Objects = {BackgroundColor = {}, AccentColor = {}, TextColor = {}, GrayContrastColor = {}, DarkContrastColor = {}}
local ObjectsSearch = {}
local Highlighted = {}
local showsearch = true
--["http://www.roblox.com/asset/?id=5865572413","http://www.roblox.com/asset/?id=5865316406","http://www.roblox.com/asset/?id=5868605950","http://www.roblox.com/asset/?id=6021404469","http://www.roblox.com/asset/?id=5054982349","http://www.roblox.com/asset/?id=5118428654","rbxassetid://4695575676","http://www.roblox.com/asset/?id=5674514673","rbxassetid://5113592272","rbxassetid://5113600420"]

local Themes = {
	BackgroundColor = Color3.fromRGB(40, 40, 40),
	TextColor = Color3.fromRGB(255, 255, 255),
	AccentColor = Color3.fromRGB(30, 30, 30),
	GrayContrastColor = Color3.fromRGB(35, 35, 35),
	DarkContrastColor = Color3.fromRGB(25, 25, 25),
}

local ts = game:GetService("TweenService")
local uis = game:GetService("UserInputService")
local mouse = game:GetService("Players").LocalPlayer:GetMouse()
local rs = game:GetService("RunService")
local txts = game:GetService("TextService")
local playergui = game:GetService("Players").LocalPlayer.PlayerGui
local categoryopacity,categorytopacity = 0,0
local textcolorsave = Color3.fromRGB(255,255,255)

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
		Position = UDim2.new(1, -360, 0, 0),
		Size = UDim2.new(0, 360, 1, -10),
	})
	
	main.notifyframe.ClipsDescendants = true

	main.notifylayout = library.create("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 10),
		VerticalAlignment = Enum.VerticalAlignment.Bottom,
	})

	main.notifyframe.ClipsDescendants = true
	function main.notify(NotificationType, NotificationText, Duration, CallBack)

		local Notifications = main.notifyframe:GetChildren()
		if #Notifications >= 5 then
			ts:Create(Notifications[2], TweenInfo.new(0.08), {Size = UDim2.new(0, 350, 0, 0)}):Play()
			wait(.09)
			Notifications[2]:Destroy()
		end
		local returnwhat = false
		local NotificationTemplate

		local Text = Instance.new("TextLabel")
		local Icon = Instance.new("ImageLabel")
		local Title = Instance.new("TextLabel")

		if not CallBack then
			NotificationTemplate = Instance.new("ImageLabel")

			NotificationTemplate.Name = "NotificationTemplate"
			NotificationTemplate.Parent = main.notifyframe
			NotificationTemplate.AnchorPoint = Vector2.new(0, 1)
			NotificationTemplate.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			NotificationTemplate.BackgroundTransparency = 1.000
			NotificationTemplate.ClipsDescendants = true
			NotificationTemplate.Position = UDim2.new(1, -360, 1, -10)
			NotificationTemplate.Size = UDim2.new(0, 350, 0, 0)
			NotificationTemplate.Image = "rbxassetid://3570695787"
			NotificationTemplate.ImageColor3 = Color3.fromRGB(40, 40, 40)
			NotificationTemplate.ScaleType = Enum.ScaleType.Slice
			NotificationTemplate.SliceCenter = Rect.new(100, 100, 100, 100)
			NotificationTemplate.SliceScale = 0.060
		else 
			NotificationTemplate = Instance.new("ImageButton")

			NotificationTemplate.Name = "NotificationTemplate"
			NotificationTemplate.Parent = main.notifyframe
			NotificationTemplate.AnchorPoint = Vector2.new(0, 1)
			NotificationTemplate.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			NotificationTemplate.BackgroundTransparency = 1.000
			NotificationTemplate.ClipsDescendants = true
			NotificationTemplate.Position = UDim2.new(1, -360, 1, -10)
			NotificationTemplate.Size = UDim2.new(0, 350, 0, 0)
			NotificationTemplate.Image = "rbxassetid://3570695787"
			NotificationTemplate.ImageColor3 = Color3.fromRGB(40, 40, 40)
			NotificationTemplate.ScaleType = Enum.ScaleType.Slice
			NotificationTemplate.SliceCenter = Rect.new(100, 100, 100, 100)
			NotificationTemplate.SliceScale = 0.060

			NotificationTemplate.MouseEnter:Connect(function()
				ts:Create(NotificationTemplate, TweenInfo.new(0.1), {ImageColor3 = Color3.fromRGB(80,80,80)}):Play()
			end)
			NotificationTemplate.MouseLeave:Connect(function()
				ts:Create(NotificationTemplate, TweenInfo.new(0.1), {ImageColor3 = Color3.fromRGB(40, 40, 40)}):Play()
			end)
			NotificationTemplate.MouseButton1Click:Connect(function()
				ts:Create(NotificationTemplate, TweenInfo.new(0.08), {Size = UDim2.new(0, 350, 0, 0)}):Play()
				wait(.09)
				NotificationTemplate:Destroy()
				if CallBack then 
					CallBack(true)
				end
				returnwhat = true 
			end)
		end 
		
		Text.Name = "Text"
		Text.Parent = NotificationTemplate
		Text.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		Text.BackgroundTransparency = 1.000
		Text.Position = UDim2.new(0, 8, 0, 25)
		Text.Size = UDim2.new(0, 334, 0, 40)
		Text.Font = Enum.Font.Gotham
		Text.Text = NotificationText
		Text.TextColor3 = Color3.fromRGB(255, 255, 255)
		Text.TextSize = 14.000
		Text.TextWrapped = true
		Text.TextXAlignment = Enum.TextXAlignment.Left
		
		Icon.Name = "Icon"
		Icon.Parent = NotificationTemplate
		Icon.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		Icon.BackgroundTransparency = 1.000
		Icon.Position = UDim2.new(0, 8, 0, 5)
		Icon.Size = UDim2.new(0, 23, 0, 23)
		
		Title.Name = "Title"
		Title.Parent = NotificationTemplate
		Title.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		Title.BackgroundTransparency = 1.000
		Title.Position = UDim2.new(0, 40, 0, 5)
		Title.Size = UDim2.new(0, 310, 0, 23)
		Title.Font = Enum.Font.GothamBold
		Title.Text = "Notification"
		Title.TextColor3 = Color3.fromRGB(255, 255, 255)
		Title.TextSize = 15.000
		Title.TextWrapped = true
		Title.TextXAlignment = Enum.TextXAlignment.Left

		if NotificationType:lower() == "click here" or NotificationType:lower() == "click" then
			Title.Text = "Click here"
			Icon.Image = "http://www.roblox.com/asset/?id=6070014671"
		elseif NotificationType:lower() == "notify" or NotificationType:lower() == "notification" then
			Icon.Image = "http://www.roblox.com/asset/?id=6069122440"
			Title.Text = "Notification"
		elseif NotificationType:lower() == "error" then
			Icon.Image = "http://www.roblox.com/asset/?id=6069146108"
			Title.Text = "Error"
		end
		NotificationTemplate.Name = #Notifications+1
		ts:Create(NotificationTemplate, TweenInfo.new(0.08), {Size = UDim2.new(0, 350, 0, 65)}):Play()
		spawn(function()
			delay((Duration or 4),function()
				if not returnwhat then
					if CallBack then 
						CallBack(false)
					end
				end
				ts:Create(NotificationTemplate, TweenInfo.new(0.08), {Size = UDim2.new(0, 350, 0, 0)}):Play()
				wait(.09)
				NotificationTemplate:Destroy()
			end)
		end)
		return NotificationTemplate
	end

	main.mainframe = library.create("ImageLabel", {
		Name = "MainFrame",
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1.000,
		AnchorPoint = Vector2.new(0.5,0.5),
		Position = UDim2.new(0.5, 0,0.5, 0),
		Image = "rbxassetid://3570695787",
		ImageColor3 = Themes.BackgroundColor,
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(100, 100, 100, 100),
		SliceScale = 0.060,
	})
	table.insert(Objects.BackgroundColor, main.mainframe)

	if setting.default then 
		main.mainframe.Size = setting.default
	else 
		main.mainframe.Size = UDim2.new(0, 510, 0, 425)
	end

	main.backshadow = library.create("ImageLabel", {
		Name = "RoundShadow",
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1.000,
		Position = UDim2.new(0, -35, 0, -35),
		Size = UDim2.new(1, 70, 1, 70),
		ZIndex = 0,
		Image = "http://www.roblox.com/asset/?id=5865572413",
		ImageTransparency = 0.500,
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(50, 50, 50, 50),
	})

	main.navbar = library.create("ImageLabel", {
		Name = "TopNavBar",
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1.000,
		Size = UDim2.new(1, 0, 0, 38),
		Image = "http://www.roblox.com/asset/?id=5865316406",
		ImageColor3 = Themes.AccentColor,
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(100, 100, 100, 100),
		SliceScale = 0.060,
	})
	main.navbar.ClipsDescendants = true
	table.insert(Objects.AccentColor, main.navbar)

	local function hasi(v, p)
		local x = v[p]
	end
	local function has(v, p)
		return pcall(function()
			hasi(v, p)
		end)
	end

	local dragging
	local dragInput
	local dragStart
	local startPos

	local function update(input)
		local delta = input.Position - dragStart
		main.mainframe:TweenPosition(UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y), 'Out', 'Linear', 0.01, true)
	end

	main.navbar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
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
		Position = UDim2.new(0, 8, 0, 0),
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
		Position = UDim2.new(1, -35, 0, 4),
		Size = UDim2.new(0, 30, 0, 28),
		ZIndex = 2,
	})

	main.categorybuttonframe = library.create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1.000,
		Position = UDim2.new(0, 15, 0, 14),
		Size = UDim2.new(0, 30, 0, 28),
	})
	main.categorybuttonframe.ClipsDescendants = true

	main.categorybuttonimagefirst = library.create("ImageLabel", {
		Name = "first",
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1.000,
		Position = UDim2.new(0, 12, 0, 5),
		Size = UDim2.new(0, 25, 0, 3),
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
		Position = UDim2.new(0, 12, 0, 13),
		Size = UDim2.new(0, 25, 0, 3),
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
		Position = UDim2.new(0, 12, 0, 21),
		Size = UDim2.new(0, 25, 0, 3),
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
		Position = UDim2.new(1, -72, 0, 4),
		Size = UDim2.new(0, 26, 0, 28),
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
			sP = Vector2.new(mouse.X, mouse.Y)
			MSS = main.mainframe.Size
			connection = rs.Heartbeat:Connect(function()
				if sP then
					local distance = Vector2.new(mouse.X, mouse.Y) - sP;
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
				if (Check.UserInputType == Enum.UserInputType.MouseButton1 or Check.UserInputType == Enum.UserInputType.Touch) then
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
		ScrollBarThickness = 0,
	})

	main.categoryhandlerlayout = library.create("UIListLayout", {
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 8),
	})

	main.categoryhandlerpadding = library.create("UIPadding", {
		PaddingTop = UDim.new(0,8),
		PaddingBottom = UDim.new(0,8),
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
		Size = UDim2.new(0, 26, 0, 28),
		Image = "http://www.roblox.com/asset/?id=6021404469",
		ImageColor3 = Themes.TextColor,
	})
	table.insert(Objects.TextColor, main.searchicon)

	main.searchbox = library.create("TextBox", {
		Name = "SearchBox",
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.new(0, 8, 0, -38),
		Size = UDim2.new(0.8, 0, 1, 0),
		PlaceholderColor3 = Color3.fromRGB(255, 255, 255),
		Text = "Search...",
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
		Name = "CategoryHandlerScrolling",
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1.000,
		Size = UDim2.new(1, 0, 1, 0),
		Visible = false,
		CanvasSize = UDim2.new(0, 0, 0, 344),
		ScrollBarThickness = 0,
	})

	main.searchscrollinglayout = library.create("UIListLayout", {
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 8),
	})

	local showcategories = false

	main.searchbox.Focused:Connect(function()
		main.mainframe["Categories"][categoryopendname].ScrollingFrame.Visible = false
	end)

	main.searchbox.Changed:Connect(function()
		
		local searchtext = main.searchbox.Text:lower()

		if searchtext ~= "" and main.searchbox.Position == UDim2.new(0, 8, 0, 0) then 
			for i,v in pairs(main.categories:GetChildren()) do 
				v.ScrollingFrame.Visible = false
			end
			for i,v in pairs(Highlighted) do 
				v.TextColor3 = textcolorsave
			end
			for i,v in pairs(ObjectsSearch) do
				local text = v:FindFirstChildOfClass("TextLabel")
				local answers = 0
				if text and text.Text:gsub("%s", ""):lower():sub(1, #searchtext) == searchtext then
					answers = answers + 1
					for i,v in pairs(main.categories:GetChildren()) do
						v.ScrollingFrame.Visible = false
					end
					if answers == 1 then
						if v.Name:lower():find("section") then
							text.TextColor3 = Color3.fromRGB(0,255,0)
							table.insert(Highlighted, text)
							v.Parent.Parent.ScrollingFrame.Visible = false
							main.mainframe["Categories"][v.Parent.Parent.Name].ScrollingFrame.Visible = true
						elseif v.Name:lower():find("button") then
							text.TextColor3 = Color3.fromRGB(0,255,0)
							table.insert(Highlighted, text)
							main.mainframe["Categories"][v.Parent.Parent.Parent.Parent.Name].ScrollingFrame.Visible = true
						elseif v.Name:lower():find("toggle") then
							text.TextColor3 = Color3.fromRGB(0,255,0)
							table.insert(Highlighted, text)
							main.mainframe["Categories"][v.Parent.Parent.Parent.Name].ScrollingFrame.Visible = true
						elseif v.Name:lower():find("slider") then
							text.TextColor3 = Color3.fromRGB(0,255,0)
							table.insert(Highlighted, text)
							main.mainframe["Categories"][v.Parent.Parent.Parent.Name].ScrollingFrame.Visible = true
						elseif v.Name:lower():find("textbox") then
							text.TextColor3 = Color3.fromRGB(0,255,0)
							table.insert(Highlighted, text)
							main.mainframe["Categories"][v.Parent.Parent.Parent.Name].ScrollingFrame.Visible = true
						elseif v.Name:lower():find("label") then
							text.TextColor3 = Color3.fromRGB(0,255,0)
							table.insert(Highlighted, text)
							main.mainframe["Categories"][v.Parent.Parent.Parent.Name].ScrollingFrame.Visible = true
						elseif v.Name:lower():find("keybind") then
							text.TextColor3 = Color3.fromRGB(0,255,0)
							table.insert(Highlighted, text)
							main.mainframe["Categories"][v.Parent.Parent.Parent.Name].ScrollingFrame.Visible = true
						elseif v.Parent.Name:lower():find("dropdown") then
							text.TextColor3 = Color3.fromRGB(0,255,0)
							table.insert(Highlighted, text)
							main.mainframe["Categories"][v.Parent.Parent.Parent.Parent.Name].ScrollingFrame.Visible = true
						elseif v.Name:lower():find("colorpicker") then
							text.TextColor3 = Color3.fromRGB(0,255,0)
							table.insert(Highlighted, text)
							main.mainframe["Categories"][v.Parent.Parent.Parent.Name].ScrollingFrame.Visible = true
						end
					else 
						for i,v in pairs(main.categories:GetChildren()) do
							v.ScrollingFrame.Visible = false
						end
					end
				end
			end
		elseif searchtext == "" and main.searchbox.Position == UDim2.new(0, 8, 0, 0) then 
			for i,v in pairs(Highlighted) do 
				v.TextColor3 = textcolorsave
			end 
		end
	end)

	main.categorybutton.MouseButton1Click:Connect(function()
		showcategories = not showcategories
		if showcategories then
			main.categoryhandlerscrolling.Visible = true
			ts:Create(main.categorybuttonframe, TweenInfo.new(0.1), {Size = UDim2.new(0, 0, 0, 28)}):Play()
			wait(.1)
			ts:Create(main.closebuttonmark, TweenInfo.new(0.1), {Size = UDim2.new(0, 25, 0, 25)}):Play()
			for i,v in pairs(main.mainframe["Categories"]:GetChildren()) do 
				v.ScrollingFrame.Visible = false
			end

			for i,v in pairs(main.categoryhandlerscrolling:GetChildren()) do 
				if v:IsA("Frame") then 
					for a,b in pairs(v:GetChildren()) do 
						ts:Create(b, TweenInfo.new(0.15), {ImageTransparency = categoryopacity}):Play()
						ts:Create(b.Text, TweenInfo.new(0.15), {TextTransparency = categorytopacity}):Play()
						wait(.02)
					end
				end
			end
		else
			ts:Create(main.closebuttonmark, TweenInfo.new(0.1), {Size = UDim2.new(0, 0, 0, 0)}):Play()
			wait(.1)
			ts:Create(main.categorybuttonframe, TweenInfo.new(0.1), {Size = UDim2.new(0, 30, 0, 28)}):Play()
			for i,v in pairs(main.categoryhandlerscrolling:GetChildren()) do
				if v:IsA("Frame") then 
					for a,b in pairs(v:GetChildren()) do 
						ts:Create(b, TweenInfo.new(0.15), {ImageTransparency = 1}):Play()
						ts:Create(b.Text, TweenInfo.new(0.15), {TextTransparency = 1}):Play()
						wait()
					end
				end
			end
			main.categoryhandlerscrolling.Visible = false 
			main.mainframe["Categories"][categoryopendname].ScrollingFrame.Visible = true
		end
	end)

	function main.category(name)

		local category = {}

		local searchpp = false

		category.categorybuttonback = library.create("Frame", {
			Name = name,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1.000,
			Position = UDim2.new(0, 0, 0, 0),
			Size = UDim2.new(0.951, 0, 0, 35),
		})

		category.categorybutton = library.create("ImageButton", {
			Name = name,
			ImageTransparency = 1,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1.000,
			Position = UDim2.new(0, 0, 0, 0),
			Size = UDim2.new(1, 0, 0, 35),
			Image = "rbxassetid://3570695787",
			ImageColor3 = Themes.AccentColor,
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = Rect.new(100, 100, 100, 100),
			SliceScale = 0.060,
		})
		table.insert(Objects.AccentColor, category.categorybutton)

		category.text = library.create("TextLabel", {
			Name = "Text",
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1.000,
			TextTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			Position = UDim2.new(0, 8, 0, 0),
			Size = UDim2.new(0, 200, 0, 35),
			Font = Enum.Font.GothamBold,
			Text = name,
			TextColor3 = Themes.TextColor,
			TextSize = 18.000,
			TextXAlignment = Enum.TextXAlignment.Left,
		})
		table.insert(Objects.TextColor, category.text)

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
			CanvasSize = UDim2.new(0,0,0,8),
			ScrollBarThickness = 0,
		})

		category.categoryscrollinglayout = library.create("UIListLayout", {
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 8),
		})

		category.categoryscrollingpadding = library.create("UIPadding", {
			PaddingTop = UDim.new(0, 8),
			PaddingBottom = UDim.new(0,8),
		})

		category.categorybutton.MouseButton1Click:Connect(function()
			ts:Create(category.categorybutton, TweenInfo.new(0.08), {Position = UDim2.new(0, 2, 0, 3)}):Play()
			wait(.09)
			ts:Create(category.categorybutton, TweenInfo.new(0.08), {Position = UDim2.new(0, 0, 0, 0)}):Play()
			showcategories = false
			ts:Create(main.closebuttonmark, TweenInfo.new(0.1), {Size = UDim2.new(0, 0, 0, 0)}):Play()
			wait(.1)
			ts:Create(main.categorybuttonframe, TweenInfo.new(0.1), {Size = UDim2.new(0, 30, 0, 28)}):Play()
			for i,v in pairs(main.categoryhandlerscrolling:GetChildren()) do
				if v:IsA("Frame") then 
					for a,b in pairs(v:GetChildren()) do
						ts:Create(b, TweenInfo.new(0.15), {ImageTransparency = 1}):Play()
						ts:Create(b.Text, TweenInfo.new(0.15), {TextTransparency = 1}):Play()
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
				Position = UDim2.new(0.12330097, -56, 0.0204081628, 0),
				Size = UDim2.new(0.972, 0, 0, 36),
				Image = "rbxassetid://3570695787",
				ImageColor3 = Themes.GrayContrastColor,
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = Rect.new(100, 100, 100, 100),
				SliceScale = 0.060,
			})
			table.insert(ObjectsSearch, sections.section)
			table.insert(Objects.GrayContrastColor, sections.section)

			sections.text = library.create("TextLabel", {	
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1.000,
				BorderSizePixel = 0,
				Position = UDim2.new(0.140211612, 0, 0.0627451017, 0),
				Size = UDim2.new(0.97299999, 0, 0, 28),
				Font = Enum.Font.GothamBold,
				Text = name,
				TextColor3 = Themes.TextColor,
				TextSize = 18.000,
				TextXAlignment = Enum.TextXAlignment.Left,
			})
			table.insert(Objects.TextColor, sections.text)

			sections.sectionlayout = library.create("UIListLayout", {
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 8),
			})

			function sections.button(name, callback, animated)

				local buttons = {}

				buttons.buttonback = library.create("Frame", {
					Name = name.."Button",
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1.000,
					Position = UDim2.new(0.0155339809, 0, 0.0204081628, 0),
					Size = UDim2.new(0.964, 0, 0, 35),
				})

				buttons.button = library.create("ImageButton", {
					Name = name.."Button",
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1.000,
					Size = UDim2.new(1, 0, 0, 35),
					Position = UDim2.new(0.5, 0, 0.5, 0),
					Image = "rbxassetid://3570695787",
					ImageColor3 = Themes.AccentColor,
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(100, 100, 100, 100),
					SliceScale = 0.060,
				})
				table.insert(ObjectsSearch, buttons.button)
				table.insert(Objects.AccentColor, buttons.button)

				buttons.text = library.create("TextLabel", {
					Name = "Text",
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1.000,
					BorderColor3 = Color3.fromRGB(0, 0, 0),
					Position = UDim2.new(0, 0, 0, 0),
					Size = UDim2.new(1, 0, 0, 35),
					Font = Enum.Font.GothamBold,
					Text = name,
					TextColor3 = Themes.TextColor,
					TextSize = 18.000,
					TextXAlignment = Enum.TextXAlignment.Center,		
				})
				table.insert(Objects.TextColor, buttons.text)

				buttons.button.MouseButton1Click:Connect(function()
					if animated then 
						ts:Create(buttons.button, TweenInfo.new(0.08), {Size = UDim2.new(0.96, 0, 0, 30)}):Play()
						wait(.09)
						ts:Create(buttons.button, TweenInfo.new(0.08), {Size = UDim2.new(1, 0, 0, 35)}):Play()
					end
					
					if callback then 
						callback()
					end
				end)

				sections.section.Size = sections.section.Size + UDim2.new(0, 0, 0, 43)
				category.categoryscrolling.CanvasSize = category.categoryscrolling.CanvasSize + UDim2.new(0, 0, 0, 43)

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
					Position = UDim2.new(0.00576804997, 0, 0.055555556, 0),
					Size = UDim2.new(0.964, 0, 0, 35),
					Image = "rbxassetid://3570695787",
					ImageColor3 = Themes.AccentColor,
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(100, 100, 100, 100),
					SliceScale = 0.040,
				})
				table.insert(ObjectsSearch, toggles.toggle)
				table.insert(Objects.AccentColor, toggles.toggle)

				toggles.text = library.create("TextLabel", {
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1.000,
					BorderSizePixel = 0,
					Position = UDim2.new(0.00800000038, 0, 0.057, 0),
					Size = UDim2.new(0.399576753, 0, 0.857142866, 0),
					Font = Enum.Font.GothamBold,
					Text = name,
					TextColor3 = Themes.TextColor,
					TextSize = 18.000,
					TextXAlignment = Enum.TextXAlignment.Left,
				})
				table.insert(Objects.TextColor, toggles.text)

				toggles.showback = library.create("ImageLabel", {
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1.000,
					Position = UDim2.new(1, -56, 0.114, 0),
					Size = UDim2.new(0, 50, 0, 26),
					Image = "rbxassetid://3570695787",
					ImageColor3 = Themes.DarkContrastColor,
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(100, 100, 100, 100),
					SliceScale = 0.550,
				})
				table.insert(Objects.DarkContrastColor, toggles.showback)

				toggles.show = library.create("ImageLabel", {
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1.000,
					Position = UDim2.new(0.099999994, 0, 0.115000002, 0),
					Size = UDim2.new(0, 20, 0, 20),
					Image = "rbxassetid://3570695787",
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(100, 100, 100, 100),
					ImageColor3 = Themes.TextColor,
				})
				table.insert(Objects.TextColor, toggles.show)

				if default then 
					toggled = default 
					callback(default)
					if toggled then 
						ts:Create(toggles.show, TweenInfo.new(0.1), {
							Position = UDim2.new(0.5, 0, 0.115, 0)
						}):Play()
					else
						ts:Create(toggles.show, TweenInfo.new(0.1), {
							Position = UDim2.new(0.1, 0, 0.115, 0)
						}):Play()
					end
				end 

				toggles.toggle.MouseButton1Click:Connect(function()
					toggled = not toggled

					if toggled then 
						ts:Create(toggles.show, TweenInfo.new(0.1), {
							Position = UDim2.new(0.5, 0, 0.115, 0)
						}):Play()
					else
						ts:Create(toggles.show, TweenInfo.new(0.1), {
							Position = UDim2.new(0.1, 0, 0.115, 0)
						}):Play()
					end

					callback(toggled)

				end)

				function toggles:ChangeState(NewState)
					toggled = NewState

					if toggled then 
						ts:Create(toggles.show, TweenInfo.new(0.1), {
							Position = UDim2.new(0.5, 0, 0.115, 0)
						}):Play()
					else
						ts:Create(toggles.show, TweenInfo.new(0.1), {
							Position = UDim2.new(0.1, 0, 0.115, 0)
						}):Play()
					end

					callback(toggled)
				end 

				sections.section.Size = sections.section.Size + UDim2.new(0, 0, 0, 43)
				category.categoryscrolling.CanvasSize = category.categoryscrolling.CanvasSize + UDim2.new(0, 0, 0, 43)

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
					BorderColor3 = Color3.fromRGB(27, 42, 53),
					Position = UDim2.new(0, 8, 0, 91),
					Size = UDim2.new(0.964, 0, 0, 50),
					Image = "rbxassetid://3570695787",
					ImageColor3 = Themes.AccentColor,
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(100, 100, 100, 100),
					SliceScale = 0.060,
				})
				table.insert(ObjectsSearch, sliders.background)
				table.insert(Objects.AccentColor, sliders.background)

				sliders.text = library.create("TextLabel", {
					Name = "Text",
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1.000,
					BorderSizePixel = 0,
					Position = UDim2.new(0, 4, 0, 2),
					Size = UDim2.new(0, 150, 0, 30),
					Font = Enum.Font.GothamBold,
					Text = name,
					TextColor3 = Themes.TextColor,
					TextSize = 18.000,
					TextXAlignment = Enum.TextXAlignment.Left,
				})
				table.insert(Objects.TextColor, sliders.text)

				if not changablevalue then 
					sliders.value = library.create("TextLabel", {
						Name = "Value",
						BackgroundColor3 = Color3.fromRGB(255, 255, 255),
						BackgroundTransparency = 1.000,
						BorderSizePixel = 0,
						Position = UDim2.new(0.888000011, 0, 0, 6),
						Size = UDim2.new(0.0879999995, 0, 0, 22),
						Font = Enum.Font.GothamBold,
						Text = "0",
						TextColor3 = Themes.TextColor,
						TextSize = 18.000,
						TextXAlignment = Enum.TextXAlignment.Right,
					})
					table.insert(Objects.TextColor, sliders.value)
				else 
					sliders.value = library.create("TextBox", {
						Name = "Value",
						BackgroundColor3 = Color3.fromRGB(255, 255, 255),
						BackgroundTransparency = 1.000,
						BorderSizePixel = 0,
						Position = UDim2.new(0.78, 0, 0, 4),
						Size = UDim2.new(0.2, 0, 0, 28),
						ClearTextOnFocus = true,
						Font = Enum.Font.GothamBold,
						Text = "0",
						TextColor3 = Themes.TextColor,
						TextSize = 18.000,
						TextXAlignment = Enum.TextXAlignment.Right,
					})
					table.insert(Objects.TextColor, sliders.value)
					sliders.value.FocusLost:Connect(function()
						if sliders.value.Text == "" then 
							sliders.value.Text = Value
						end
					end)
					local function apply()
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
								ts:Create(sliders.inner, TweenInfo.new(0.05), {Size = UDim2.new(1, 0, 0, 6)}):Play()
								ts:create(sliders.circle, TweenInfo.new(0.05), {Position = UDim2.new(1, -7, 0, -3)}):Play()
							elseif number >= min and number <= max then 
								Value = number
								if callback then
									callback(number)
								end
								local scale = (number - min) / (max - min)
								ts:Create(sliders.inner, TweenInfo.new(0.05), {Size = UDim2.new(scale, 0, 0, 6)}):Play()
								ts:create(sliders.circle, TweenInfo.new(0.05), {Position = UDim2.new(scale, -7, 0, -3)}):Play()
							end 
						end 
					end
					sliders.value:GetPropertyChangedSignal("Text"):Connect(function()
						if not sliders.value:IsFocused() then apply() end
					end)
					sliders.value.FocusLost:Connect(apply)
				end

				sliders.slider = library.create("ImageButton", {
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1.000,
					BorderSizePixel = 0,
					Position = UDim2.new(0.011, 0, 0, 35),
					Size = UDim2.new(0.968, 0, 0, 7),
					AutoButtonColor = false,
					Image = "rbxassetid://3570695787",
					ImageColor3 = Themes.DarkContrastColor,
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(100, 100, 100, 100),
					SliceScale = 0.020,
				})
				table.insert(Objects.DarkContrastColor, sliders.slider)

				sliders.inner = library.create("ImageLabel", {			
					Name = "Inner",
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1.000,
					BorderSizePixel = 0,
					Position = UDim2.new(0, 0, 0, 0),
					Size = UDim2.new(0, 0, 0, 8),
					Image = "rbxassetid://3570695787",
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(100, 100, 100, 100),
					SliceScale = 0.03,
					ImageColor3 = Themes.TextColor,
				})
				table.insert(Objects.TextColor, sliders.inner)

				sliders.circle = library.create("ImageLabel", {
					Name = "Circle",
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1.000,
					Position = UDim2.new(-0.000949703157, 0, 0, -3),
					Size = UDim2.new(0, 13, 0, 13),
					Image = "rbxassetid://3570695787",
					ScaleType = Enum.ScaleType.Slice,
					ImageColor3 = Themes.TextColor,
					SliceCenter = Rect.new(100, 100, 100, 100),
				})
				table.insert(Objects.TextColor, sliders.circle)

				sliders.circletransparency = library.create("ImageLabel", {	
					Name = "CircleTrasparency",
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1.000,
					Position = UDim2.new(0.5, 0, 0.5, 0),
					Size = UDim2.new(0, 24, 0, 24),
					Image = "rbxassetid://3570695787",
					ImageTransparency = 1,
					ZIndex = 2,
					ImageColor3 = Themes.TextColor,
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(100, 100, 100, 100),
				})
				table.insert(Objects.TextColor, sliders.circletransparency)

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
					ts:Create(sliders.inner, TweenInfo.new(0.05), {Size = UDim2.new(scale, 0, 0, 6)}):Play()
					ts:create(sliders.circle, TweenInfo.new(0.05), {Position = UDim2.new(scale, -7, 0, -3)}):Play()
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
					ts:Create(sliders.inner, TweenInfo.new(0.05), {Size = UDim2.new(scale, 0, 0, 6)}):Play()
					ts:create(sliders.circle, TweenInfo.new(0.05), {Position = UDim2.new(scale, -7, 0, -3)}):Play()
				end

				local precise = (min%1 > 0)
				sliders.slider.MouseButton1Down:Connect(function()
					ts:create(sliders.circletransparency, TweenInfo.new(0.1), {ImageTransparency = 0.7}):Play()

					connection = rs.Heartbeat:Connect(function()
						local scale = math.clamp(mouse.X - sliders.slider.AbsolutePosition.X, 0, sliders.slider.AbsoluteSize.X) / sliders.slider.AbsoluteSize.X
						if precise then
							Value = string.format("%.1f", min + ((max - min) * scale))
						else
							Value = math.floor(min + ((max - min) * scale))
						end
						sliders.value.Text = tostring(Value)

						if callback then
							callback(Value)
						end

						ts:Create(sliders.inner, TweenInfo.new(0.05), {Size = UDim2.new(scale, 0, 0, 6)}):Play()
						ts:create(sliders.circle, TweenInfo.new(0.05), {Position = UDim2.new(scale, -8, 0, -3)}):Play()
					end)

					uis.InputEnded:Connect(function(Check)
						if (Check.UserInputType == Enum.UserInputType.MouseButton1 or Check.UserInputType == Enum.UserInputType.Touch) then
							if connection then
								ts:create(sliders.circletransparency, TweenInfo.new(0.1), {ImageTransparency = 1}):Play()
								connection:Disconnect()
								connection = nil
							end
						end
					end)

				end)

				sections.section.Size = sections.section.Size + UDim2.new(0, 0, 0, 58)
				category.categoryscrolling.CanvasSize = category.categoryscrolling.CanvasSize + UDim2.new(0, 0, 0, 58)

				sliders.background.Parent = sections.section
				sliders.text.Parent = sliders.background
				sliders.value.Parent = sliders.background
				sliders.slider.Parent = sliders.background
				sliders.inner.Parent = sliders.slider
				sliders.circle.Parent = sliders.slider
				sliders.circletransparency.Parent = sliders.circle

				return sliders 

			end 

			function sections.textbox(name, callback, placeholder)

				local textboxes = {}

				textboxes.background = library.create("ImageLabel", {
					Name = name.."Textbox",
					BackgroundColor3 = Color3.fromRGB(248, 248, 248),
					BackgroundTransparency = 1.000,
					BorderSizePixel = 0,
					Position = UDim2.new(0.0192307699, 0, 0.467741936, 0),
					Size = UDim2.new(0.964, 0, 0, 35),
					Image = "rbxassetid://3570695787",
					ImageColor3 = Themes.AccentColor,
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(100, 100, 100, 100),
					SliceScale = 0.040,
				})
				table.insert(ObjectsSearch, textboxes.background)
				table.insert(Objects.AccentColor, textboxes.background)

				textboxes.text = library.create("TextLabel", {
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1.000,
					Position = UDim2.new(0, 4, 0, 2),
					Size = UDim2.new(0.400000006, 0, 0, 30),
					Font = Enum.Font.GothamBold,
					Text = name,
					TextColor3 = Themes.TextColor,
					TextSize = 18.000,
					TextXAlignment = Enum.TextXAlignment.Left,
				})
				table.insert(Objects.TextColor, textboxes.text)

				textboxes.textboxbox = library.create("ImageLabel", {
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1.000,
					BorderSizePixel = 0,
					Position = UDim2.new(0.587970376, 0, 0.114, 0),
					Size = UDim2.new(0.400000006, 0, 0, 26),
					Image = "rbxassetid://3570695787",
					ImageColor3 = Themes.DarkContrastColor,
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(100, 100, 100, 100),
					SliceScale = 0.040,
				})
				table.insert(Objects.DarkContrastColor, textboxes.textboxbox)

				textboxes.textbox = library.create("TextBox", {
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1.000,
					Position = UDim2.new(0, 0, 0.0384615399, 0),
					Size = UDim2.new(0.966, 0, 0, 23),
					Font = Enum.Font.GothamBold,
					PlaceholderText = "",
					Text = "",
					TextColor3 = Themes.TextColor,
					TextSize = 14.000,
					TextXAlignment = Enum.TextXAlignment.Right,
				})
				table.insert(Objects.TextColor, textboxes.textbox)
				textboxes.textbox.TextWrapped = true

				if placeholder then
					textboxes.textbox.PlaceholderText = placeholder
				end

				textboxes.textbox.FocusLost:Connect(function()
					local text = textboxes.textbox.Text

					if callback then 
						callback(text)
					end
				end)

				sections.section.Size = sections.section.Size + UDim2.new(0, 0, 0, 43)
				category.categoryscrolling.CanvasSize = category.categoryscrolling.CanvasSize + UDim2.new(0, 0, 0, 43)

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
					Position = UDim2.new(0.0192307699, 0, 0.467741936, 0),
					Size = UDim2.new(0.964, 0, 0, 35),
					Image = "rbxassetid://3570695787",
					ImageColor3 = Themes.AccentColor,
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(100, 100, 100, 100),
					SliceScale = 0.040,
				})
				table.insert(ObjectsSearch, labels.background)
				table.insert(Objects.AccentColor, labels.background)

				labels.text = library.create("TextLabel", {
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1.000,
					Position = UDim2.new(0, 4, 0, 0),
					Size = UDim2.new(0.991999984, 0, 0, 35),
					Font = Enum.Font.GothamBold,
					TextColor3 = Themes.TextColor,
					TextSize = 18.000,
					Text = name,
					TextXAlignment = Enum.TextXAlignment.Left,
				})
				table.insert(Objects.TextColor, labels.text)

				sections.section.Size = sections.section.Size + UDim2.new(0, 0, 0, 43)
				category.categoryscrolling.CanvasSize = category.categoryscrolling.CanvasSize + UDim2.new(0, 0, 0, 43)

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
					BorderColor3 = Color3.fromRGB(27, 42, 53),
					Position = UDim2.new(0, 10, 0, 235),
					Size = UDim2.new(0.963999987, 0, 0, 35),
					Image = "rbxassetid://3570695787",
					ImageColor3 = Themes.AccentColor,
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(100, 100, 100, 100),
					SliceScale = 0.040,
				})
				table.insert(ObjectsSearch, keybinds.background)
				table.insert(Objects.AccentColor, keybinds.background)

				keybinds.text = library.create("TextLabel", {
					Name = "Text",
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1.000,
					BorderSizePixel = 0,
					Position = UDim2.new(0.00800000038, 0, 0, 2),
					Size = UDim2.new(0.400000006, 0, 0, 30),
					Font = Enum.Font.GothamBold,
					Text = name,
					TextColor3 = Color3.fromRGB(255, 255, 255),
					TextSize = 18.000,
					TextXAlignment = Enum.TextXAlignment.Left,
				})
				table.insert(Objects.TextColor, keybinds.text)

				keybinds.keybind = library.create("ImageButton", {
					Name = "Button",
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1.000,
					BorderSizePixel = 0,
					Position = UDim2.new(1, -126, 0, 4),
					Size = UDim2.new(0, 120, 0, 26),
					AutoButtonColor = false,
					Image = "rbxassetid://3570695787",
					ImageColor3 = Themes.DarkContrastColor,
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(100, 100, 100, 100),
					SliceScale = 0.040,
				})
				table.insert(Objects.DarkContrastColor, keybinds.keybind)

				keybinds.key = library.create("TextLabel", {
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1.000,
					BorderSizePixel = 0,
					Position = UDim2.new(0.639999986, -30, 0, 0),
					Size = UDim2.new(0, 30, 1, 0),
					Font = Enum.Font.GothamBold,
					Text = "None",
					TextColor3 = Themes.TextColor,
					TextSize = 18.000,
				})
				table.insert(Objects.TextColor, keybinds.key)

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

				sections.section.Size = sections.section.Size + UDim2.new(0, 0, 0, 43)
				category.categoryscrolling.CanvasSize = category.categoryscrolling.CanvasSize + UDim2.new(0, 0, 0, 43)

				return keybinds

			end

			function sections.dropdown(name, callback, options, playerlist, search, beforeopen)
				if search then 
					
					local tableA = {}

					local dropdowns = {}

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
						BorderColor3 = Color3.fromRGB(27, 42, 53),
						ClipsDescendants = true,
						Position = UDim2.new(0, 11, 0, 40),
						Size = UDim2.new(0.963999987, 0, 0, 30),
						Image = "rbxassetid://3570695787",
						ImageColor3 = Color3.fromRGB(29, 29, 35),
						ImageTransparency = 1.000,
						ScaleType = Enum.ScaleType.Slice,
						SliceCenter = Rect.new(100, 100, 100, 100),
						SliceScale = 0.040,
					})
					dropdowns.background.ClipsDescendants = true

					dropdowns.background2 = library.create("ImageLabel", {
						Name = "Background",
						BackgroundColor3 = Color3.fromRGB(255, 255, 255),
						BackgroundTransparency = 1.000,
						BorderColor3 = Color3.fromRGB(27, 42, 53),
						Size = UDim2.new(1, 0, 0, 30),
						Image = "rbxassetid://3570695787",
						ImageColor3 = Themes.AccentColor,
						ScaleType = Enum.ScaleType.Slice,
						SliceCenter = Rect.new(100, 100, 100, 100),
						SliceScale = 0.040,
					})
					table.insert(ObjectsSearch, dropdowns.background2)
					table.insert(Objects.AccentColor, dropdowns.background2)

					dropdowns.textbox = library.create("TextBox", {
						Active = false,
						BackgroundColor3 = Color3.fromRGB(248, 248, 248),
						BackgroundTransparency = 1.000,
						BorderSizePixel = 0,
						Position = UDim2.new(0.00800000038, 0, 0, 0),
						Selectable = false,
						Size = UDim2.new(0.9, 0, 1, 0),
						Font = Enum.Font.GothamBold,
						TextColor3 = Color3.fromRGB(255, 255, 255),
						TextSize = 18.000,
						Text = name,
						TextXAlignment = Enum.TextXAlignment.Left,
					})
					table.insert(Objects.TextColor, dropdowns.textbox)
	
					dropdowns.arrow = library.create("ImageButton", {
						Name = "Arrow",
						BackgroundColor3 = Color3.fromRGB(248, 248, 248),
						BackgroundTransparency = 1.000,
						BorderColor3 = Color3.fromRGB(27, 42, 53),
						BorderSizePixel = 0,
						Position = UDim2.new(1, -32, 0.0333333351, 0),
						Rotation = 90.000,
						AutoButtonColor = false,
						ImageColor3 = Themes.TextColor,
						Size = UDim2.new(0, 28, 0, 28),
						Image = "http://www.roblox.com/asset/?id=5054982349",
					})
					table.insert(Objects.TextColor, dropdowns.arrow)

					dropdowns.backgroundlist = library.create("ImageLabel", {
						Name = "Backgroundlist",
						BackgroundColor3 = Color3.fromRGB(248, 248, 248),
						BackgroundTransparency = 1.000,
						BorderColor3 = Color3.fromRGB(27, 42, 53),
						Position = UDim2.new(0, 0, 0, 40),
						Size = UDim2.new(1, 0, 0, 120),
						ZIndex = 2,
						Image = "rbxassetid://3570695787",
						ImageColor3 = Color3.fromRGB(math.floor(Themes.GrayContrastColor.r * 255) - 3, math.floor(Themes.GrayContrastColor.g * 255) - 3, math.floor(Themes.GrayContrastColor.b * 255) - 3),
						ScaleType = Enum.ScaleType.Slice,
						SliceCenter = Rect.new(100, 100, 100, 100),
						SliceScale = 0.040,
					})
					table.insert(Objects.GrayContrastColor, dropdowns.backgroundlist)

					dropdowns.list = library.create("ScrollingFrame", {
						BackgroundColor3 = Color3.fromRGB(29, 29, 35),
						BackgroundTransparency = 1.000,
						BorderSizePixel = 0,
						Size = UDim2.new(1, 0, 1, 0),
						ZIndex = 2,
						CanvasSize = UDim2.new(0, 0, 0, 0),
						ScrollBarImageColor3 = Color3.fromRGB(35 - 5, 35 - 5, 35 - 5),
						ScrollBarThickness = 3,
					})

					dropdowns.listlayout = library.create("UIListLayout", {
						SortOrder = Enum.SortOrder.LayoutOrder,
						Padding = UDim.new(0, 10),
					})

					dropdowns.listpadding = library.create("UIPadding", {
						PaddingBottom = UDim.new(0, 10),
						PaddingLeft = UDim.new(0, 10),
						PaddingTop = UDim.new(0, 10),						
					})

					local function HideShowList()
						if not listopend then
							ts:Create(dropdowns.arrow, TweenInfo.new(0.1), {Rotation = 90}):Play()
							ts:Create(sections.section, TweenInfo.new(0.1), {Size = sections.section.Size - UDim2.new(0, 0, 0, 125)}):Play()
							ts:Create(category.categoryscrolling, TweenInfo.new(0.1), {CanvasSize = category.categoryscrolling.CanvasSize - UDim2.new(0, 0, 0, 125)}):Play()
							ts:Create(dropdowns.background, TweenInfo.new(0.1), {Size = UDim2.new(0.964, 0, 0, 30)}):Play()
						else
							ts:Create(dropdowns.arrow, TweenInfo.new(0.1), {Rotation = 0}):Play()
							ts:Create(sections.section, TweenInfo.new(0.1), {Size = sections.section.Size + UDim2.new(0, 0, 0, 125)}):Play()
							ts:Create(dropdowns.list, TweenInfo.new(0.1), {CanvasSize = UDim2.new(0, 0, 0, dropdowns.list["UIListLayout"].AbsoluteContentSize.Y) + UDim2.new(0, 0, 0, 26)}):Play()
							ts:Create(category.categoryscrolling, TweenInfo.new(0.1), {CanvasSize = category.categoryscrolling.CanvasSize + UDim2.new(0, 0, 0, 125)}):Play()
							ts:Create(category.categoryscrolling, TweenInfo.new(0.1), {CanvasPosition = category.categoryscrolling.CanvasPosition + Vector2.new(0, 125)}):Play()
							ts:Create(dropdowns.background, TweenInfo.new(0.1), {Size = UDim2.new(0.964, 0, 0, 154)}):Play()
						end
					end

					local function RefreshList()

						for a, b in pairs(dropdowns.list:GetChildren()) do
							if b:IsA("ImageButton") then
								b:Destroy()
							end
						end

						for i, v in pairs(tableA) do
							local button = library.create("ImageButton", {
								Name = string.lower(v),
								AnchorPoint = Vector2.new(0.5, 0.5),
								BackgroundColor3 = Color3.fromRGB(255, 255, 255),
								BackgroundTransparency = 1.000,
								BorderColor3 = Color3.fromRGB(27, 42, 53),
								Position = UDim2.new(0, 252, 0, 0),
								Size = UDim2.new(0.98, 0, 0, 30),
								ZIndex = 2,
								AutoButtonColor = false,
								Image = "rbxassetid://3570695787",
								ImageColor3 = Themes.AccentColor,
								ScaleType = Enum.ScaleType.Slice,
								SliceCenter = Rect.new(100, 100, 100, 100),
								SliceScale = 0.040,
							})
							table.insert(Objects.AccentColor, button)

							local buttontext = library.create("TextLabel", {
								BackgroundColor3 = Color3.fromRGB(255, 255, 255),
								BackgroundTransparency = 1.000,
								BorderSizePixel = 0,
								Position = UDim2.new(0.078, 0, 0, 0),
								Size = UDim2.new(0.833, 0, 1, 0),
								ZIndex = 2,
								Font = Enum.Font.GothamBold,
								Text = v,
								TextColor3 = Themes.TextColor,
								TextSize = 18,
							})
							table.insert(Objects.TextColor, buttontext)

							button.Parent = dropdowns.list
							buttontext.Parent = button

							button.MouseButton1Click:Connect(function()
								if listopend then

									listopend = not listopend
									dropdowns.textbox.Text = v

									HideShowList()

									if callback then
										callback(v)
									end
								end
							end)
						end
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
							if string.find(v, dropdowns.textbox.Text, 1, true) then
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
						if num ~= nil then
							num = num * 40
							dropdowns.list.CanvasSize = UDim2.new(0, 0, 0, num) + UDim2.new(0, 0, 0, 20)
							num = 0
						end
					end

					local function Nil()
						for i, v in pairs(dropdowns.list:GetChildren()) do
							if not v:IsA("UIListLayout") and not v:IsA("UIPadding") and v.Visible == false then
								ts:Create(dropdowns.list, TweenInfo.new(0.1), {
									CanvasSize = UDim2.new(0, 0, 0, dropdowns.list["UIListLayout"].AbsoluteContentSize.Y) + UDim2.new(0, 0, 0, 26)
								}):Play()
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
							ts:Create(dropdowns.list, TweenInfo.new(0.1), {
								CanvasSize = UDim2.new(0, 0, 0, dropdowns.list["UIListLayout"].AbsoluteContentSize.Y) + UDim2.new(0, 0, 0, 26)
							}):Play()
						end
					end)

					dropdowns.textbox.FocusLost:connect(function()
						SearchLock = true
						if dropdowns.textbox.Text == "" then
							ts:Create(dropdowns.list, TweenInfo.new(0.1), {
								CanvasSize = UDim2.new(0, 0, 0, dropdowns.list["UIListLayout"].AbsoluteContentSize.Y) + UDim2.new(0, 0, 0, 26)
							}):Play()
							SearchLock = true
							Nil()
							dropdowns.textbox.Text = name
						end
					end)

					sections.section.Size = sections.section.Size + UDim2.new(0, 0, 0, 38)
					category.categoryscrolling.CanvasSize = category.categoryscrolling.CanvasSize + UDim2.new(0, 0, 0, 38)
	
					dropdowns.background.Parent = sections.section
					dropdowns.background2.Parent = dropdowns.background
					dropdowns.arrow.Parent = dropdowns.background2
					dropdowns.textbox.Parent = dropdowns.background2	
					dropdowns.backgroundlist.Parent = dropdowns.background
					dropdowns.list.Parent = dropdowns.backgroundlist
					dropdowns.listlayout.Parent = dropdowns.list 
					dropdowns.listpadding.Parent = dropdowns.list

				else

					local dropdowns = {}
					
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
						BorderColor3 = Color3.fromRGB(27, 42, 53),
						ClipsDescendants = true,
						Position = UDim2.new(0, 11, 0, 40),
						Size = UDim2.new(0.963999987, 0, 0, 30),
						Image = "rbxassetid://3570695787",
						ImageColor3 = Color3.fromRGB(29, 29, 35),
						ImageTransparency = 1.000,
						ScaleType = Enum.ScaleType.Slice,
						SliceCenter = Rect.new(100, 100, 100, 100),
						SliceScale = 0.040,
					})
					dropdowns.background.ClipsDescendants = true

					dropdowns.background2 = library.create("ImageButton", {
						Name = "Background",
						BackgroundColor3 = Color3.fromRGB(255, 255, 255),
						BackgroundTransparency = 1.000,
						BorderColor3 = Color3.fromRGB(27, 42, 53),
						Size = UDim2.new(1, 0, 0, 30),
						Image = "rbxassetid://3570695787",
						ImageColor3 = Themes.AccentColor,
						AutoButtonColor = false,
						ScaleType = Enum.ScaleType.Slice,
						SliceCenter = Rect.new(100, 100, 100, 100),
						SliceScale = 0.040,
					})
					table.insert(ObjectsSearch, dropdowns.background2)
					table.insert(Objects.AccentColor, dropdowns.background2)

					dropdowns.textbox = library.create("TextLabel", {
						Active = false,
						BackgroundColor3 = Color3.fromRGB(248, 248, 248),
						BackgroundTransparency = 1.000,
						BorderSizePixel = 0,
						Position = UDim2.new(0.00800000038, 0, 0, 0),
						Selectable = false,
						Size = UDim2.new(0.2, 0, 1, 0),
						Font = Enum.Font.GothamBold,
						TextColor3 = Themes.TextColor,
						TextSize = 18.000,
						Text = name,
						TextXAlignment = Enum.TextXAlignment.Left,
					})
					table.insert(Objects.TextColor, dropdowns.textbox)
	
					dropdowns.arrow = library.create("ImageButton", {
						Name = "Arrow",
						BackgroundColor3 = Color3.fromRGB(248, 248, 248),
						BackgroundTransparency = 1.000,
						BorderColor3 = Color3.fromRGB(27, 42, 53),
						BorderSizePixel = 0,
						Position = UDim2.new(1, -32, 0.0333333351, 0),
						Rotation = 90.000,
						AutoButtonColor = false,
						ImageColor3 = Themes.TextColor,
						Size = UDim2.new(0, 28, 0, 28),
						Image = "http://www.roblox.com/asset/?id=5054982349",
					})
					table.insert(Objects.TextColor, dropdowns.arrow)

					dropdowns.backgroundlist = library.create("ImageLabel", {
						Name = "Backgroundlist",
						BackgroundColor3 = Color3.fromRGB(248, 248, 248),
						BackgroundTransparency = 1.000,
						BorderColor3 = Color3.fromRGB(27, 42, 53),
						Position = UDim2.new(0, 0, 0, 40),
						Size = UDim2.new(1, 0, 0, 120),
						ZIndex = 2,
						Image = "rbxassetid://3570695787",
						ImageColor3 = Color3.fromRGB(math.floor(Themes.GrayContrastColor.r * 255) - 3, math.floor(Themes.GrayContrastColor.g * 255) - 3, math.floor(Themes.GrayContrastColor.b * 255) - 3),
						ScaleType = Enum.ScaleType.Slice,
						SliceCenter = Rect.new(100, 100, 100, 100),
						SliceScale = 0.040,
					})
					table.insert(Objects.GrayContrastColor, dropdowns.backgroundlist)

					dropdowns.list = library.create("ScrollingFrame", {
						BackgroundColor3 = Color3.fromRGB(29, 29, 35),
						BackgroundTransparency = 1.000,
						BorderSizePixel = 0,
						Size = UDim2.new(1, 0, 1, 0),
						ZIndex = 2,
						CanvasSize = UDim2.new(0, 0, 0, 0),
						ScrollBarImageColor3 = Color3.fromRGB(35 - 5, 35 - 5, 35 - 5),
						ScrollBarThickness = 3,
					})

					dropdowns.listlayout = library.create("UIListLayout", {
						SortOrder = Enum.SortOrder.LayoutOrder,
						Padding = UDim.new(0, 10),
					})

					dropdowns.listpadding = library.create("UIPadding", {
						PaddingBottom = UDim.new(0, 10),
						PaddingLeft = UDim.new(0, 10),
						PaddingTop = UDim.new(0, 10),						
					})

					local function HideShowList()
						if not listopend then 
							ts:Create(dropdowns.arrow, TweenInfo.new(0.1), {Rotation = 90}):Play()
							ts:Create(sections.section, TweenInfo.new(0.1), {Size = sections.section.Size - UDim2.new(0, 0, 0, 125)}):Play()
							ts:Create(category.categoryscrolling, TweenInfo.new(0.1), {CanvasSize = category.categoryscrolling.CanvasSize - UDim2.new(0, 0, 0, 125)}):Play()
							ts:Create(dropdowns.background, TweenInfo.new(0.1), {Size = UDim2.new(0.964, 0, 0, 30)}):Play()
						else
							ts:Create(dropdowns.arrow, TweenInfo.new(0.1), {Rotation = 0}):Play()
							ts:Create(sections.section, TweenInfo.new(0.1), {Size = sections.section.Size + UDim2.new(0, 0, 0, 125)}):Play()
							ts:Create(dropdowns.list, TweenInfo.new(0.1), {CanvasSize = UDim2.new(0, 0, 0, dropdowns.list["UIListLayout"].AbsoluteContentSize.Y) + UDim2.new(0, 0, 0, 26)}):Play()
							ts:Create(category.categoryscrolling, TweenInfo.new(0.1), {CanvasSize = category.categoryscrolling.CanvasSize + UDim2.new(0, 0, 0, 125)}):Play()
							ts:Create(category.categoryscrolling, TweenInfo.new(0.1), {CanvasPosition = category.categoryscrolling.CanvasPosition + Vector2.new(0, 125)}):Play()
							ts:Create(dropdowns.background, TweenInfo.new(0.1), {Size = UDim2.new(0.964, 0, 0, 154)}):Play()
						end
					end

					local function RefreshList()

						for a, b in pairs(dropdowns.list:GetChildren()) do
							if b:IsA("ImageButton") then
								b:Destroy()
							end
						end

						for i, v in pairs(tableA) do
							local button = library.create("ImageButton", {
								Name = string.lower(v),
								AnchorPoint = Vector2.new(0.5, 0.5),
								BackgroundColor3 = Color3.fromRGB(255, 255, 255),
								BackgroundTransparency = 1.000,
								BorderColor3 = Color3.fromRGB(27, 42, 53),
								Position = UDim2.new(0, 252, 0, 0),
								Size = UDim2.new(0.98, 0, 0, 30),
								ZIndex = 2,
								AutoButtonColor = false,
								Image = "rbxassetid://3570695787",
								ImageColor3 = Themes.AccentColor,
								ScaleType = Enum.ScaleType.Slice,
								SliceCenter = Rect.new(100, 100, 100, 100),
								SliceScale = 0.040,
							})
							table.insert(Objects.AccentColor, button)

							local buttontext = library.create("TextLabel", {
								BackgroundColor3 = Color3.fromRGB(255, 255, 255),
								BackgroundTransparency = 1.000,
								BorderSizePixel = 0,
								Position = UDim2.new(0.078, 0, 0, 0),
								Size = UDim2.new(0.833, 0, 1, 0),
								ZIndex = 2,
								Font = Enum.Font.GothamBold,
								Text = v,
								TextColor3 = Themes.TextColor,
								TextSize = 18,
							})
							table.insert(Objects.TextColor, buttontext)

							button.Parent = dropdowns.list
							buttontext.Parent = button

							button.MouseButton1Click:Connect(function()
								if listopend then

									listopend = not listopend
									dropdowns.textbox.Text = v

									HideShowList()

									if callback then
										callback(v)
									end
								end
							end)
						end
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

					sections.section.Size = sections.section.Size + UDim2.new(0, 0, 0, 38)
					category.categoryscrolling.CanvasSize = category.categoryscrolling.CanvasSize + UDim2.new(0, 0, 0, 38)
	
					dropdowns.background.Parent = sections.section
					dropdowns.background2.Parent = dropdowns.background
					dropdowns.arrow.Parent = dropdowns.background2
					dropdowns.textbox.Parent = dropdowns.background2	
					dropdowns.backgroundlist.Parent = dropdowns.background
					dropdowns.list.Parent = dropdowns.backgroundlist
					dropdowns.listlayout.Parent = dropdowns.list 
					dropdowns.listpadding.Parent = dropdowns.list

				end 

				return dropdowns

			end 

			function sections.colorpicker(name, callback, default, opacitydefault)

				local colorpickers = {}

				local pickeropen = false

				colorpickers.background = library.create("ImageLabel", {
					Name = name.."ColorPicker",
					BackgroundColor3 = Color3.fromRGB(248, 248, 248),
					BackgroundTransparency = 1.000,
					BorderColor3 = Color3.fromRGB(27, 42, 53),
					Position = UDim2.new(0, 10, 0, 235),
					Size = UDim2.new(0.963999987, 0, 0, 35),
					Image = "rbxassetid://3570695787",
					ImageColor3 = Themes.AccentColor,
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(100, 100, 100, 100),
					SliceScale = 0.040,
				})
				table.insert(Objects.AccentColor, colorpickers.background)
				table.insert(ObjectsSearch, colorpickers.background)

				colorpickers.text = library.create("TextLabel", {
					Name = "Text",
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1.000,
					BorderSizePixel = 0,
					Position = UDim2.new(0.00800000038, 0, 0, 2),
					Size = UDim2.new(0.400000006, 0, 0, 30),
					Font = Enum.Font.GothamBold,
					Text = name,
					TextColor3 = Themes.TextColor,
					TextSize = 18.000,
					TextXAlignment = Enum.TextXAlignment.Left,
				})
				table.insert(Objects.TextColor, colorpickers.text)

				colorpickers.button = library.create("ImageButton", {
					Name = "Button",
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1.000,
					BorderSizePixel = 0,
					Position = UDim2.new(1, -106, 0, 4),
					Size = UDim2.new(0, 100, 0, 26),
					AutoButtonColor = false,
					Image = "rbxassetid://3570695787",
					ImageColor3 = Color3.fromRGB(255,255,255),
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(100, 100, 100, 100),
					SliceScale = 0.040,
				})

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
						h = 1 - math.clamp(1 - ((mouse.Y - colorpickers.huepicker.AbsolutePosition.Y) / colorpickers.huepicker.AbsoluteSize.Y), 0, 1)
						color = Color3.fromHSV(h,s,v)

						r,g,b = math.floor(color.r * 255), math.floor(color.g * 255), math.floor(color.b * 255)

						Update()
					end)
				end)

				colorpickers.darknesspicker.MouseButton1Down:Connect(function()
					darknessconnection = rs.Heartbeat:Connect(function()
						s = math.clamp((mouse.X - colorpickers.darknesspicker.AbsolutePosition.X) / colorpickers.darknesspicker.AbsoluteSize.X, 0, 1)
						v = 1 - math.clamp((mouse.Y - colorpickers.darknesspicker.AbsolutePosition.Y) / colorpickers.darknesspicker.AbsoluteSize.Y, 0, 1)
						color = Color3.fromHSV(h,s,v)

						r,g,b = math.floor(color.r * 255), math.floor(color.g * 255), math.floor(color.b * 255)

						Update()
					end)
				end)
				
				colorpickers.alphapicker.MouseButton1Down:Connect(function()
					alphaconnection = rs.Heartbeat:Connect(function()
						opacity = math.clamp(mouse.X - colorpickers.alphapicker.AbsolutePosition.X, 0, colorpickers.alphapicker.AbsoluteSize.X) / colorpickers.alphapicker.AbsoluteSize.X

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
					if (Mouse.UserInputType == Enum.UserInputType.MouseButton1 or Mouse.UserInputType == Enum.UserInputType.Touch) then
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

				sections.section.Size = sections.section.Size + UDim2.new(0, 0, 0, 43)
				category.categoryscrolling.CanvasSize = category.categoryscrolling.CanvasSize + UDim2.new(0, 0, 0, 43)
				return colorpickers

			end 

			category.categoryscrolling.CanvasSize = category.categoryscrolling.CanvasSize + UDim2.new(0, 0, 0, 44)

			sections.section.Parent = category.categoryscrolling
			sections.text.Parent = sections.section
			sections.sectionlayout.Parent = sections.section

			return sections

		end 

		main.categoryhandlerscrolling.CanvasSize = main.categoryhandlerscrolling.CanvasSize + UDim2.new(0, 0, 0, 43)

		if firstcategory then 
			for i,v in pairs(main.categoryhandlerscrolling:GetChildren()) do
				if v:IsA("Frame") then 
					for a,b in pairs(v:GetChildren()) do
						ts:Create(b, TweenInfo.new(0.15), {ImageTransparency = 1}):Play()
						ts:Create(b.Text, TweenInfo.new(0.15), {TextTransparency = 1}):Play()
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
		category.categorycontainer.Parent = main.categories
		category.categoryscrolling.Parent = category.categorycontainer
		category.categoryscrollinglayout.Parent = category.categoryscrolling
		category.categoryscrollingpadding.Parent = category.categoryscrolling

		firstcategory = false

		return category

	end

	main.searchbutton.MouseButton1Click:Connect(function()
		showsearch = not showsearch

		if not showsearch then
			ts:Create(main.categorybutton, TweenInfo.new(0), {Position = UDim2.new(1, -35, 0, -28)}):Play()
			ts:Create(main.logo, TweenInfo.new(0), {Position = UDim2.new(0, 8, 0, -28)}):Play()
			ts:Create(main.searchbutton, TweenInfo.new(0.1), {Position = UDim2.new(1, -35, 0, 4)}):Play()
			ts:Create(main.searchicon, TweenInfo.new(0.1), {Size = UDim2.new(0, 0, 0, 28)}):Play()
			ts:Create(main.searchbox, TweenInfo.new(0), {Position = UDim2.new(0, 8, 0, 0)}):Play()
			main.mainframe["Categories"][categoryopendname].ScrollingFrame.Visible = false
			wait(.1)
			ts:Create(main.closebuttonmarksearch, TweenInfo.new(0.1), {Size = UDim2.new(0, 25, 0, 25)}):Play()
		else
			ts:Create(main.categorybutton, TweenInfo.new(0), {Position = UDim2.new(1, -35, 0, 4)}):Play()
			ts:Create(main.logo, TweenInfo.new(0), {Position = UDim2.new(0, 8, 0, 0)}):Play()
			ts:Create(main.searchbutton, TweenInfo.new(0.1), {Position = UDim2.new(1, -72, 0, 4)}):Play()
			ts:Create(main.closebuttonmarksearch, TweenInfo.new(0.1), {Size = UDim2.new(0, 0, 0, 0)}):Play()
			ts:Create(main.closebuttonmarksearch, TweenInfo.new(0.1), {Size = UDim2.new(0, 0, 0, 0)}):Play()
			ts:Create(main.searchbox, TweenInfo.new(0), {Position = UDim2.new(0, 8, 0, -38)}):Play()
			wait(.1)
			for i,v in pairs(main.categories:GetChildren()) do 
				v.ScrollingFrame.Visible = false
			end
			for i,v in pairs(Highlighted) do 
				v.TextColor3 = textcolorsave
			end 
			main.mainframe["Categories"][categoryopendname].ScrollingFrame.Visible = true
			ts:Create(main.searchicon, TweenInfo.new(0.1), {Size = UDim2.new(0, 26, 0, 28)}):Play()
		end 
	end)		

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

	return main

end

function library:SetThemeColor(Theme, Color, TransparencyValue)
	Themes[Theme] = Color

	if Theme == "TextColor" then 
		for i,v in pairs(Objects.TextColor) do 
			if v:IsA("TextLabel") or v:IsA("TextButton") or v:IsA("TextBox") then
				textcolorsave = Color
				if v.Parent and v.Parent.Parent and v.Parent.Parent.Parent and v.Parent.Parent.Parent.Name == "CategoryHandlerScrolling" then 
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
				v.BackgroundTransparency = TransparencyValue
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
				if v.Parent and v.Parent.Parent and v.Parent.Parent.Name == "CategoryHandlerScrolling" then 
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



-- wire art
-- loads a wire art file and builds it
local ui = library.initiate({default = UDim2.new(0, 572, 0, 353)})

local Players           = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService       = game:GetService("HttpService")
local LocalPlayer       = Players.LocalPlayer

local DIR = "Antler/WireArts"
local WIRE_TYPES = {
	"Wire", "NeonWireWhite", "NeonWireRed", "NeonWireOrange", "NeonWireYellow", "NeonWireGreen",
	"NeonWireCyan", "NeonWireBlue", "NeonWireViolet", "NeonWirePinky",
	"IcicleWireBlue", "IcicleWireAmber", "IcicleWireRed", "IcicleWireGreen", "IcicleWireMagenta",
}

local st = {
	sections = nil, fileName = nil,
	wireType = "Wire",
	scale = 1, rot = 0, ox = 0, oy = 0, oz = 0,
	maxOn = false, clean = true, boxedOnly = true,
	busy = false,
}

local function say(msg)
	print("[WireTest] " .. msg)
	ui.notify("Wire Art", msg, 6)
end

local function getHRP()
	local c = LocalPlayer.Character
	return c and c:FindFirstChild("HumanoidRootPart")
end

-- files
local function listFiles()
	local out = {}
	if listfiles and isfolder and isfolder(DIR) then
		local ok, files = pcall(listfiles, DIR)
		if ok then
			for _, p in ipairs(files) do
				local n = p:match("([^/\\]+)$")
				if n and n:match("%.acwire$") then table.insert(out, n) end
			end
		end
	end
	table.sort(out)
	if #out == 0 then out = { "(none - press Download)" } end
	return out
end

local function downloadArts()
	if not (makefolder and writefile and isfolder) then say("this executor has no file functions") return end
	pcall(function()
		if not isfolder("Antler") then makefolder("Antler") end
		if not isfolder(DIR) then makefolder(DIR) end
	end)
	local ok, body = pcall(function() return game:HttpGet("https://api.github.com/repos/AeraLT2/Wire/contents/") end)
	if not ok then say("could not reach GitHub") return end
	local ok2, list = pcall(function() return HttpService:JSONDecode(body) end)
	if not ok2 or type(list) ~= "table" then say("GitHub gave a bad file list") return end
	local done = 0
	for _, entry in ipairs(list) do
		if entry.type == "file" and tostring(entry.name):match("%.acwire$") and entry.download_url then
			local okf, content = pcall(function() return game:HttpGet(entry.download_url) end)
			if okf and type(content) == "string" and content ~= "" then
				pcall(writefile, DIR .. "/" .. entry.name, content)
				done += 1
			end
		end
	end
	say("downloaded " .. done .. " wire art file(s)")
end

-- parsing
local function isV(x) return typeof(x) == "Vector3" end

local function parseArt(raw)
	local secs = {}
	local ok, res = pcall(function()
		local f = loadstring(raw) or loadstring("return " .. raw)
		return f and f()
	end)
	if ok and type(res) == "table" and #res > 0 then
		local function grab(t)
			local pts = {}
			for _, v in ipairs(t) do
				if isV(v) then
					table.insert(pts, v)
				elseif type(v) == "table" then
					for _, w in ipairs(v) do if isV(w) then table.insert(pts, w) break end end
				end
			end
			return pts
		end
		if isV(res[1]) then
			secs = { res }
		elseif type(res[1]) == "table" then
			if isV(res[1][1]) and not isV(res[1][2]) then
				secs = { grab(res) }            -- list of coloured points
			else
				for _, sec in ipairs(res) do secs[#secs + 1] = grab(sec) end
			end
		end
	end
	if #secs == 0 then
		-- fallback
		for block in raw:gmatch("%b{}") do
			local inner = block:sub(2, -2)
			if not inner:find("{", 1, true) then
				local pts = {}
				for x, y, z in inner:gmatch("Vector3%.new%(%s*([%-%.%deE]+)%s*,%s*([%-%.%deE]+)%s*,%s*([%-%.%deE]+)%s*%)") do
					table.insert(pts, Vector3.new(tonumber(x), tonumber(y), tonumber(z)))
				end
				if #pts > 0 then table.insert(secs, pts) end
			end
		end
	end
	local clean = {}
	for _, s in ipairs(secs) do if #s >= 2 then table.insert(clean, s) end end
	return clean
end

local function strokeLength(pts)
	local t = 0
	for i = 2, #pts do t += (pts[i] - pts[i - 1]).Magnitude end
	return t
end

-- wire info
local function wireInfo(name)
	local cii = ReplicatedStorage:FindFirstChild("ClientItemInfo")
	return cii and cii:FindFirstChild(name, true)
end

local function wireThickness(name)
	local info = wireInfo(name)
	local other = info and info:FindFirstChild("OtherInfo")
	local t = other and other:FindFirstChild("Thickness")
	return t and t.Value or 0.2
end

local function wireCap(name)
	if name == "Wire" then return 68.5 end
	return 63.9
end

local function currentLimit()
	if st.maxOn then return wireCap(st.wireType) end
	return 25
end

local function ownedBoxes(name)
	local out = {}
	local pm = workspace:FindFirstChild("PlayerModels")
	if not pm then return out end
	for _, m in ipairs(pm:GetChildren()) do
		local t = m:FindFirstChild("Type")
		local owner = m:FindFirstChild("Owner")
		local os = owner and owner:FindFirstChild("OwnerString")
		local boxed = m:FindFirstChild("PurchasedBoxItemName")
		if t and t.Value == "Wire" and os and os.Value == LocalPlayer.Name and boxed
			and (name == nil or boxed.Value == name) then
			table.insert(out, m)
		end
	end
	return out
end

-- placed wires that can be reused
local function ownedPlaced(name)
	local out = {}
	local pm = workspace:FindFirstChild("PlayerModels")
	if not pm then return out end
	for _, m in ipairs(pm:GetChildren()) do
		local t = m:FindFirstChild("Type")
		local owner = m:FindFirstChild("Owner")
		local os = owner and owner:FindFirstChild("OwnerString")
		local item = m:FindFirstChild("ItemName")
		if t and t.Value == "Wire" and os and os.Value == LocalPlayer.Name
			and not m:FindFirstChild("PurchasedBoxItemName") and item and item.Value == name then
			table.insert(out, m)
		end
	end
	return out
end

local function placedSet()
	local set, n = {}, 0
	local pm = workspace:FindFirstChild("PlayerModels")
	if not pm then return set, 0 end
	for _, m in ipairs(pm:GetChildren()) do
		local t = m:FindFirstChild("Type")
		local owner = m:FindFirstChild("Owner")
		local os = owner and owner:FindFirstChild("OwnerString")
		if t and t.Value == "Wire" and os and os.Value == LocalPlayer.Name and not m:FindFirstChild("PurchasedBoxItemName") then
			set[m] = true
			n += 1
		end
	end
	return set, n
end

-- plot
local function propertySquares()
	local props = workspace:FindFirstChild("Properties")
	if not props then return nil end
	-- picked plot, or yours
	local who = st.plotOwner
	if not who or who.Parent ~= game:GetService("Players") then who = LocalPlayer end
	for _, prop in ipairs(props:GetChildren()) do
		local owner = prop:FindFirstChild("Owner")
		local mine = false
		if owner then
			if owner:IsA("ObjectValue") and owner.Value == who then mine = true end
			if owner:IsA("StringValue") and owner.Value == who.Name then mine = true end
			local os = owner:FindFirstChild("OwnerString")
			if os and os:IsA("StringValue") and os.Value == who.Name then mine = true end
		end
		if mine then
			-- if no squares are named, use every part
			local rects, parts, top = {}, {}, -math.huge
			local function collect(onlyNamed)
				for _, c in ipairs(prop:GetChildren()) do
					if c:IsA("BasePart") and (not onlyNamed or c.Name == "Square" or c.Name == "OriginSquare") then
						local p, h = c.Position, c.Size * 0.5
						table.insert(rects, { minX = p.X - h.X, maxX = p.X + h.X, minZ = p.Z - h.Z, maxZ = p.Z + h.Z })
						table.insert(parts, c)
						if p.Y + h.Y > top then top = p.Y + h.Y end
					end
				end
			end
			collect(true)
			if #rects == 0 then collect(false) end
			if #rects > 0 then return rects, top, prop, parts end
		end
	end
	return nil
end

-- clean and split
local MIN_SEG = 0.55

local function cleanPoints(pts)
	if #pts < 2 then return {} end
	local out = { pts[1] }
	for i = 2, #pts - 1 do
		if (pts[i] - out[#out]).Magnitude >= MIN_SEG then table.insert(out, pts[i]) end
	end
	local last = pts[#pts]
	while #out > 1 and (last - out[#out]).Magnitude < MIN_SEG do table.remove(out) end
	table.insert(out, last)
	if #out < 2 or (out[2] - out[1]).Magnitude < MIN_SEG then return {} end
	return out
end

-- fill each wire up to the limit
local function chunk(pts, maxLen)
	local limit = math.max(maxLen - 0.001, 2)
	local wires = {}
	if #pts < 2 then return wires end
	local cur, len, a = { pts[1] }, 0, pts[1]
	for i = 2, #pts do
		local b = pts[i]
		while true do
			local dist = (b - a).Magnitude
			if len + dist <= limit then
				table.insert(cur, b)
				len += dist
				a = b
				break
			end
			local cutAt = limit - len
			if dist - cutAt < MIN_SEG then cutAt = dist - MIN_SEG end
			if cutAt >= MIN_SEG then
				local c = a + (b - a).Unit * cutAt
				c = Vector3.new(math.floor(c.X * 10000 + 0.5) / 10000, math.floor(c.Y * 10000 + 0.5) / 10000, math.floor(c.Z * 10000 + 0.5) / 10000)
				table.insert(cur, c)
				table.insert(wires, cur)
				cur, len, a = { c }, 0, c
			else
				if #cur >= 2 then table.insert(wires, cur) end
				cur, len = { a }, 0
			end
		end
	end
	if #cur >= 2 then table.insert(wires, cur) end
	return wires
end

-- placing
-- points are centred on the pose
local function groundY(pos)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local ignore = {}
	if LocalPlayer.Character then table.insert(ignore, LocalPlayer.Character) end
	local pv = workspace:FindFirstChild("WireTestPreview")
	if pv then table.insert(ignore, pv) end
	params.FilterDescendantsInstances = ignore
	local r = workspace:Raycast(pos + Vector3.new(0, 2, 0), Vector3.new(0, -80, 0), params)
	return r and r.Position.Y or pos.Y - 3
end

local function rebuildBase()
	st.lsecs, st.flat = nil, nil
	if not st.sections then return end
	local lo, hi
	for _, s in ipairs(st.sections) do
		for _, v in ipairs(s) do
			if lo then
				lo = Vector3.new(math.min(lo.X, v.X), math.min(lo.Y, v.Y), math.min(lo.Z, v.Z))
				hi = Vector3.new(math.max(hi.X, v.X), math.max(hi.Y, v.Y), math.max(hi.Z, v.Z))
			else
				lo, hi = v, v
			end
		end
	end
	if not lo then return end
	local c = (lo + hi) / 2
	st.lsecs, st.flat = {}, {}
	for _, s in ipairs(st.sections) do
		local pts = {}
		for _, v in ipairs(s) do
			local p = (v - c) * st.scale
			table.insert(pts, p)
			table.insert(st.flat, p)
		end
		table.insert(st.lsecs, pts)
	end
	st.halfH = (hi.Y - lo.Y) / 2 * st.scale
end

-- first placement
local function defaultPose()
	local hrp = getHRP()
	local pos = hrp and hrp.Position or Vector3.zero
	local gy = groundY(pos) + wireThickness(st.wireType) / 2
	local x, z = pos.X, pos.Z
	-- keep the start inside the plot
	local rects, top = propertySquares()
	if rects and st.plotOwner then
		-- other plot: start in the middle
		local loX, hiX, loZ, hiZ = math.huge, -math.huge, math.huge, -math.huge
		for _, r in ipairs(rects) do
			loX, hiX = math.min(loX, r.minX), math.max(hiX, r.maxX)
			loZ, hiZ = math.min(loZ, r.minZ), math.max(hiZ, r.maxZ)
		end
		x, z = (loX + hiX) / 2, (loZ + hiZ) / 2
		gy = top + wireThickness(st.wireType) / 2
	elseif rects and st.flat then
		local loX, hiX, loZ, hiZ = math.huge, -math.huge, math.huge, -math.huge
		for _, r in ipairs(rects) do
			loX, hiX = math.min(loX, r.minX), math.max(hiX, r.maxX)
			loZ, hiZ = math.min(loZ, r.minZ), math.max(hiZ, r.maxZ)
		end
		local aLoX, aHiX, aLoZ, aHiZ = math.huge, -math.huge, math.huge, -math.huge
		for _, v in ipairs(st.flat) do
			aLoX, aHiX = math.min(aLoX, v.X), math.max(aHiX, v.X)
			aLoZ, aHiZ = math.min(aLoZ, v.Z), math.max(aHiZ, v.Z)
		end
		local function fit(c, aLo, aHi, lo, hi)
			if aHi - aLo >= hi - lo then return (lo + hi) / 2 end
			if c + aLo < lo then return lo - aLo end
			if c + aHi > hi then return hi - aHi end
			return c
		end
		x = fit(x, aLoX - 0.1, aHiX + 0.1, loX, hiX)
		z = fit(z, aLoZ - 0.1, aHiZ + 0.1, loZ, hiZ)
	end
	return CFrame.new(x, gy + (st.halfH or 0), z)
end

local function currentPose()
	local m = workspace:FindFirstChild("WireTestPreview")
	if m and m.PrimaryPart then st.pose = m:GetPivot() end
	if not st.pose then st.pose = defaultPose() end
	return st.pose
end

local function worldWires()
	if not getHRP() then say("no character") return nil end
	if not st.sections then say("load a wire art file first") return nil end
	if not st.lsecs then rebuildBase() end
	if not st.lsecs then say("the art has no points") return nil end
	local pose = currentPose()
	local limit = currentLimit()
	local out = {}
	for _, sec in ipairs(st.lsecs) do
		local pts = {}
		for _, v in ipairs(sec) do table.insert(pts, pose:PointToWorldSpace(v)) end
		if st.clean then pts = cleanPoints(pts) end
		for _, w in ipairs(chunk(pts, limit)) do table.insert(out, w) end
	end
	return out
end

-- fire
-- stay under the length limit
local function fire(box, points, info, maxAttempts)
	local hardMax = (info and info.Name == "Wire") and 68.5 or 63.9
	if strokeLength(points) > hardMax then
		say(string.format("blocked a %.2f stud wire (limit %.1f) - nothing was sent", strokeLength(points), hardMax))
		return false
	end
	local ps = ReplicatedStorage:FindFirstChild("PlaceStructure")
	local remote = ps and ps:FindFirstChild("ClientPlacedWire")
	if not remote then say("ClientPlacedWire not found") return false end
	local n = 0
	repeat
		pcall(function() remote:FireServer(info, points, LocalPlayer, box, true) end)
		task.wait(0.25)
		n += 1
	until box.Parent == nil or n >= (maxAttempts or 10)
	task.wait(0.2)
	return box.Parent == nil
end

-- preview
-- wire colour
local function wireLook(name)
	local info = wireInfo(name)
	local other = info and info:FindFirstChild("OtherInfo")
	local cols = {}
	if other then
		local direct = other:FindFirstChild("OnColor")
		if direct and direct:IsA("BrickColorValue") then
			table.insert(cols, direct.Value.Color)
		else
			-- one colour per lamp
			local seen = {}
			for _, d in ipairs(other:GetDescendants()) do
				if d.Name == "OnColor" and d:IsA("BrickColorValue") and not seen[d.Value.Name] then
					seen[d.Value.Name] = true
					table.insert(cols, d.Value.Color)
				end
			end
		end
	end
	if #cols == 0 then
		return { colors = { Color3.fromRGB(30, 30, 30) }, material = Enum.Material.SmoothPlastic }
	end
	return { colors = cols, material = Enum.Material.Neon }
end

local function clearPreview()
	local f = workspace:FindFirstChild("WireTestPreview")
	if f then f:Destroy() return true end
	return false
end

local function showPreview()
	if clearPreview() then return end
	local wires = worldWires()
	if not wires then return end
	local pose = currentPose()
	local f = Instance.new("Model")
	f.Name = "WireTestPreview"
	local pivot = Instance.new("Part")
	pivot.Name = "Pivot"
	pivot.Anchored, pivot.CanCollide, pivot.CanQuery, pivot.CanTouch = true, false, false, false
	pivot.Transparency = 1
	pivot.Size = Vector3.new(0.2, 0.2, 0.2)
	pivot.CFrame = pose
	pivot.Parent = f
	f.PrimaryPart = pivot
	local look = wireLook(st.wireType)
	local th = wireThickness(st.wireType)
	local n = 0
	for _, w in ipairs(wires) do
		for j = 2, #w do
			n += 1
			local col = look.colors[(n - 1) % #look.colors + 1]
			local a, b = w[j - 1], w[j]
			local p = Instance.new("Part")
			p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
			p.Material, p.Color = look.material, col
			p.Size = Vector3.new(th, th, math.max((b - a).Magnitude, 0.01))
			p.CFrame = CFrame.new((a + b) / 2, b)
			p.Parent = f
		end
	end
	f.Parent = workspace
	say("preview: " .. #wires .. " wire(s)")
end

-- rebuild preview, keep position
local function refreshPreview()
	if workspace:FindFirstChild("WireTestPreview") then
		currentPose()
		clearPreview()
		showPreview()
	end
end

-- progress
local function startProgress(total)
	local P = { total = total }
	local function make()
		local f = ui.notify("notify", "Placing wires 0/" .. total, 36000)
		if typeof(f) ~= "Instance" then return end
		local title = f:FindFirstChild("Title")
		if title then title.Text = "Wire Art" end
		local track = Instance.new("Frame")
		track.Name = "Track"
		track.BackgroundColor3 = Themes.DarkContrastColor
		track.BorderSizePixel = 0
		track.Position = UDim2.new(0, 8, 1, -12)
		track.Size = UDim2.new(1, -16, 0, 5)
		track.Parent = f
		Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)
		local fill = Instance.new("Frame")
		fill.Name = "Fill"
		fill.BackgroundColor3 = Themes.TextColor
		fill.BorderSizePixel = 0
		fill.Size = UDim2.new(0, 0, 1, 0)
		fill.Parent = track
		Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)
		P.frame, P.fill, P.text = f, fill, f:FindFirstChild("Text")
	end
	local ok = pcall(make)
	if not ok then P.frame = nil end

	local function alive() return P.frame and P.frame.Parent end
	function P.update(done, used)
		if not P.frame then return end
		if not alive() then pcall(make) end   -- bring it back if pushed off
		if not alive() then return end
		local frac = math.clamp(done / math.max(total, 1), 0, 1)
		if P.text then P.text.Text = string.format("Placing wires %d/%d (%d%%)", done, total, math.floor(frac * 100 + 0.5)) end
		if P.fill then
			game:GetService("TweenService"):Create(P.fill, TweenInfo.new(0.2), { Size = UDim2.new(frac, 0, 1, 0) }):Play()
		end
	end
	function P.finish(msg)
		if not P.frame then return end
		if not alive() then pcall(make) end
		if not alive() then return end
		if P.text then P.text.Text = msg end
		if P.fill then P.fill.Size = UDim2.new(1, 0, 1, 0) end
		local f = P.frame
		task.delay(4, function()
			if f and f.Parent then
				game:GetService("TweenService"):Create(f, TweenInfo.new(0.08), { Size = UDim2.new(0, 350, 0, 0) }):Play()
				task.wait(0.09)
				f:Destroy()
			end
		end)
	end
	return P
end

-- move and rotate handles
local gizmo, gizmoSet
do
	local UserInputService = game:GetService("UserInputService")
	local RunService = game:GetService("RunService")
	local GuiService = game:GetService("GuiService")
	local ContextActionService = game:GetService("ContextActionService")
	local Camera = workspace.CurrentCamera

	local W = {
		tool = "Move",
		cfg = {
			Move   = { Axes = "Global", Increment = 1,  Color = BrickColor.new("Bright blue").Color },
			Rotate = { Pivot = "Center", Increment = 15, Color = BrickColor.new("Bright green").Color },
		},
		keepPlot = true, keepGround = true, status = "",
		conns = {}, moveBtns = {}, arcBtns = {}, circles = {}, hstates = {}, hflags = {}, arrows = {},
		history = {}, gridOn = false,
		handlesOn = true, locked = false, follow = false,
	}
	gizmo = W

	function W.round(n, d)
		local m = 10 ^ (d or 3)
		return math.floor(n * m + 0.5) / m
	end

	function W.incMultiple(n, inc)
		if inc <= 0 then return n end
		local diff = n % inc
		local lower = n - diff
		local upper = lower + inc
		if math.abs(n - lower) <= math.abs(n - upper) then return lower end
		return upper
	end

	function W.hideHandles()
		W.hVisible = false
		for _, b in pairs(W.moveBtns or {}) do b.Visible = false end
		for _, b in pairs(W.arcBtns or {}) do b.Visible = false end
	end

	function W.refreshHandles()
		local m = W.model
		if not m or not W.hgui then return end
		local cf, size
		if W.tool == "Move" then
			if W.cfg.Move.Axes == "Global" then
				cf, size = CFrame.new(W.aabbCenter), W.aabbSize
			else
				cf, size = W.obbCF, W.obbSize
			end
		else
			if W.customPivot then
				cf, size = W.customPivot, Vector3.new(5, 1, 5)
			elseif W.cfg.Rotate.Pivot == "Center" then
				cf, size = CFrame.new(W.aabbCenter), W.aabbSize
			else
				cf, size = m:GetPivot(), W.obbSize
			end
		end
		W.hCF = cf
		W.hSize = Vector3.new(math.max(size.X, 0.2), math.max(size.Y, 0.2), math.max(size.Z, 0.2))
		W.hVisible = true
	end

	function W.curCenter()
		if W.drag and W.drag.T then return (W.drag.T * CFrame.new(W.aabbCenter)).Position end
		return W.aabbCenter
	end

	W.SideToAxis = { Top = "Z", Bottom = "Z", Left = "Y", Right = "Y", Front = "X", Back = "X" }
	W.AxisToSide = { X = "Front", Y = "Right", Z = "Top" }
	W.AxisColors = { X = Color3.new(1, 0, 0), Y = Color3.new(0, 1, 0), Z = Color3.new(0, 0, 1) }
	W.handleMinPx = 12

	function W.touchScale()
		return UserInputService.MouseEnabled and 1 or 1.6
	end

	function W.pxToWorld(depth)
		return math.tan(math.rad(Camera.FieldOfView) / 2) * 2 * depth / Camera.ViewportSize.X * 14
	end

	function W.toViewport(point)
		local v, on = Camera:WorldToViewportPoint(point)
		local p = Vector2.new(v.X, v.Y)
		if v.Z < 0 then p = Camera.ViewportSize - p end
		return p, v.Z, on
	end

	function W.handleSize(depth)
		local studWidth = 2 * math.tan(math.rad(Camera.FieldOfView) / 2) * depth
		local pxPerStud = Camera.ViewportSize.X / studWidth
		local s = math.max(W.handleMinPx, 0.5 * pxPerStud) * W.touchScale()
		if s ~= s then return W.handleMinPx end
		return math.min(s, 150)
	end

	function W.makeArrow(folder, color)
		local arrow = { head = {}, color = color }
		local function cyl()
			local c = Instance.new("CylinderHandleAdornment")
			c.Adornee = W.proxy
			c.AlwaysOnTop = true
			c.ZIndex = 1
			c.Color3 = color
			c.Transparency = 0.1
			c.Radius, c.Height = 0, 0
			c.Visible = false
			c.Parent = folder
			return c
		end
		arrow.shaft = cyl()
		for i = 1, 24 do arrow.head[i] = cyl() end
		return arrow
	end

	function W.styleHandle(btn)
		local fl = W.hflags[btn]
		if not fl then return end
		if btn:GetAttribute("HitOnly") then
			local arrow = W.arrows[btn]
			if arrow then
				local col = arrow.color
				if fl.hover or fl.press then col = col:Lerp(Color3.new(1, 1, 1), 0.45) end
				local tr = fl.blocked and 0.8 or (fl.press and 0 or 0.1)
				arrow.shaft.Color3, arrow.shaft.Transparency = col, tr
				for _, c in ipairs(arrow.head) do c.Color3, c.Transparency = col, tr end
			end
			return
		end
		local t = 0.33
		if fl.hover or fl.press then t = 0 end
		if fl.blocked then t = 0.85 end
		btn.BackgroundTransparency = t
		btn.TextTransparency = t
		local arrow = btn:FindFirstChild("Arrow")
		if arrow then
			local at = fl.blocked and 0.85 or 0
			for _, c in ipairs(arrow:GetChildren()) do
				if c:IsA("Frame") then c.BackgroundTransparency = at end
			end
		end
		local sc = btn:FindFirstChild("UIScale")
		if sc then sc.Scale = fl.press and 0.85 or 1 end
	end

	function W.setFlag(btn, key, value)
		local fl = W.hflags[btn]
		if not fl then fl = {} W.hflags[btn] = fl end
		if fl[key] == value then return end
		fl[key] = value
		W.styleHandle(btn)
	end

	function W.checkObstacle(btn, pos2, depth)
		local ray = Camera:ViewportPointToRay(pos2.X, pos2.Y)
		local hit = workspace:Raycast(ray.Origin, ray.Direction * (depth - 0.25), W.rayParams)
		W.setFlag(btn, "blocked", hit ~= nil)
	end

	function W.updateMoveHandle(btn, face)
		local cf, size = W.hCF, W.hSize
		local n = Vector3.FromNormalId(face)
		local half = (size * n / 2).Magnitude
		local faceVP, faceDepth = W.toViewport((cf * CFrame.new(half * n)).Position)
		local dist = half + math.max(2 * (math.max(1, W.pxToWorld(faceDepth)) * W.touchScale()), size.Magnitude * 0.15)
		local hcf = cf * CFrame.new(dist * n)
		local hVP, hDepth, onScreen = W.toViewport(hcf.Position)

		btn.Visible = onScreen
		-- arrow length in pixels
		local Lpx = math.clamp(90 + (hDepth - 20), 90, 170) * (UserInputService.MouseEnabled and 1 or 1.3)
		local hit = math.clamp(Lpx * 0.5, 40, 85) * (UserInputService.MouseEnabled and 1 or 1.6)
		btn.Size = UDim2.fromOffset(hit, hit)
		btn.Position = UDim2.fromOffset(hVP.X, hVP.Y)

		local arrow = W.arrows[btn]
		if arrow then
			local L = Lpx * (W.pxToWorld(hDepth) / 14)
			if not onScreen or L ~= L or L <= 0 then
				arrow.shaft.Visible = false
				for _, c in ipairs(arrow.head) do c.Visible = false end
			else
				local up = (math.abs(n.Y) > 0.9) and Vector3.xAxis or Vector3.yAxis
				local function place(c, along, len, radius)
					local p = n * (dist - L * 0.1 + along + len / 2)
					c.CFrame = CFrame.lookAt(p, p + n, up)
					c.Height, c.Radius = len, radius
					c.Visible = true
				end
				local shaftLen, headLen = L * 0.78, L * 0.22
				place(arrow.shaft, 0, shaftLen, L * 0.016)
				local steps = #arrow.head
				local seg = headLen / steps
				for i, c in ipairs(arrow.head) do
					place(c, shaftLen + (i - 1) * seg, seg * 1.2, L * 0.07 * (1 - (i - 0.5) / steps))
				end
			end
		end

		local d = hVP - faceVP
		if d.Magnitude > 0.001 then btn.Rotation = math.deg(math.atan2(d.Y, d.X)) end

		local st = W.hstates[btn] or {}
		W.hstates[btn] = st
		st.PlaneNormal = (face == Enum.NormalId.Top or face == Enum.NormalId.Bottom) and cf.LookVector or cf.UpVector
		st.HandleCFrame = hcf
		st.HandleNormal = (hcf.Position - cf.Position).Unit
		st.AdorneeVP = faceVP
		st.HandleVP = hVP
		W.checkObstacle(btn, hVP, hDepth)
	end

	function W.updateArcHandle(btn, face)
		local cf, size = W.hCF, W.hSize
		local _, depth = W.toViewport(cf.Position)
		local radius = size.Magnitude / 2 + 2 * (math.max(1, W.pxToWorld(depth)) * W.touchScale())
		local hcf = cf * CFrame.new(radius * Vector3.FromNormalId(face))
		local hVP, hDepth, onScreen = W.toViewport(hcf.Position)

		btn.Visible = onScreen
		local px = W.handleSize(hDepth)
		btn.Size = UDim2.fromOffset(px, px)
		btn.Position = UDim2.fromOffset(hVP.X, hVP.Y)

		local st = W.hstates[btn] or {}
		W.hstates[btn] = st
		st.HandleCFrame = hcf
		st.PlaneNormal = (cf * Vector3.FromAxis(Enum.Axis[W.SideToAxis[face.Name]]) - cf.Position).Unit
		st.AdorneeCFrame = cf
		W.checkObstacle(btn, hVP, hDepth)
	end

	function W.updateCircle(axisName, slices)
		local cf, size = W.hCF, W.hSize
		local axisVec = Vector3.FromAxis(Enum.Axis[axisName])
		local sideVec = Vector3.FromNormalId(Enum.NormalId[W.AxisToSide[axisName]])
		local _, depth = W.toViewport(cf.Position)
		local radius = size.Magnitude / 2 + 2 * (math.max(1, W.pxToWorld(depth)) * W.touchScale())
		local step = 2 * math.pi / #slices
		local tanHalf = math.tan(math.rad(Camera.FieldOfView) / 2)
		for i, adorn in ipairs(slices) do
			local a = CFrame.fromAxisAngle(axisVec, step * (i - 1)) * (sideVec * radius)
			local b = CFrame.fromAxisAngle(axisVec, step * i) * (sideVec * radius)
			local mid = a:Lerp(b, 0.5)
			local _, d = W.toViewport(cf * mid)
			adorn.Radius = 1.5 * (tanHalf * 2 * d / Camera.ViewportSize.X) / 2
			adorn.CFrame = CFrame.new(mid, b) * CFrame.new(0, 0, adorn.Radius / 2)
			adorn.Height = (b - a).Magnitude
		end
	end

	function W.stepHandles()
		local on = W.hVisible and W.hCF and W.model and W.handlesOn and not W.follow and not W.locked
		local moveOn = on and W.tool == "Move"
		local rotOn = on and W.tool == "Rotate"

		if not moveOn then for _, b in pairs(W.moveBtns) do b.Visible = false end end
		if not rotOn then for _, b in pairs(W.arcBtns) do b.Visible = false end end
		if (W.circlesFolder.Parent ~= nil) ~= (rotOn and true or false) then
			W.circlesFolder.Parent = rotOn and W.hgui or nil
		end
		if (W.arrowsFolder.Parent ~= nil) ~= (moveOn and true or false) then
			W.arrowsFolder.Parent = moveOn and W.hgui or nil
		end
		if not on then return end

		W.proxy.CFrame = W.hCF
		W.proxy.Size = W.hSize

		-- ignore the character when the camera is close
		local char = LocalPlayer.Character
		local close = (Camera.CFrame.Position - Camera.Focus.Position).Magnitude <= 0.6
		W.rayParams.FilterDescendantsInstances = (close and char) and { W.proxy, char } or { W.proxy }

		if moveOn then
			for face, b in pairs(W.moveBtns) do W.updateMoveHandle(b, face) end
		elseif rotOn then
			for face, b in pairs(W.arcBtns) do W.updateArcHandle(b, face) end
			for axisName, slices in pairs(W.circles) do W.updateCircle(axisName, slices) end
		end
	end

	function W.onMoveDrag(face, dist)
		local d = W.drag
		if not d or not W.model then return end
		dist = W.incMultiple(dist, W.cfg.Move.Increment)
		local new, clamped = W.moveAlong(face, dist, d.init)
		d.T = new * d.init:Inverse()
		W.hCF = d.T * d.hCF
		W.setChanges("moved " .. math.abs(W.round(dist, 3)) .. " studs" .. (clamped and " (plot edge)" or ""))
	end

	function W.onRotateDrag(axis, rotation)
		local d = W.drag
		if not d or not W.model then return end
		local deg = W.incMultiple(math.deg(rotation), W.cfg.Rotate.Increment) % 360
		local shown = W.displayDelta(deg)
		local fits = W.rotateAround(W.cfg.Rotate.Pivot, d.pivotPoint, axis, deg, d.init)
		W.setChanges("rotated " .. W.round(shown, 3) .. " degrees" .. (fits and "" or " (won't fit your plot)"))
	end

	function W.finishHandleDrag()
		for _, k in ipairs({ "dragMove", "btnMove", "dragEnd" }) do
			if W.conns[k] then W.conns[k]:Disconnect() W.conns[k] = nil end
		end
		local h = W.hdrag
		W.hdrag = nil
		if h and h.btn then
			W.setFlag(h.btn, "press", false)
			if not UserInputService.MouseEnabled then
				W.setFlag(h.btn, "hover", false)
				if h.axisName then
					for _, c in ipairs(W.circles[h.axisName]) do c.Transparency = 0.4 end
				end
			end
		end
		W.endDrag()
	end

	function W.beginHandleDrag(kind, btn, face, x, y)
		if W.hdrag or W.locked or W.fd then return end
		W.syncProxy()
		local m = W.model
		local st = W.hstates[btn]
		if not m or not st then return end
		W.pushHistory()
		local inset = GuiService:GetGuiInset()
		local h = { kind = kind, btn = btn }
		local planeN, hcf = st.PlaneNormal, st.HandleCFrame

		if kind == "Move" then
			local handleN, origin = st.HandleNormal, hcf.Position
			local dir2 = (st.HandleVP - st.AdorneeVP).Unit
			local proj = dir2:Dot(Vector2.new(x, y) - st.AdorneeVP) * dir2 + st.AdorneeVP
			local ray = Camera:ViewportPointToRay(proj.X, proj.Y)
			local denom = ray.Direction:Dot(planeN)
			if math.abs(denom) < 1e-4 then return end
			local start = handleN:Dot((origin - ray.Origin):Dot(planeN) / denom * ray.Direction + ray.Origin - origin)
			W.drag = { init = m:GetPivot(), hCF = W.hCF }

			h.process = function(p)
				local d2 = (st.HandleVP - st.AdorneeVP).Unit
				local c = st.AdorneeVP - inset
				local pr = d2:Dot(p - c) * d2 + c
				local r = Camera:ScreenPointToRay(pr.X, pr.Y)
				local dn = r.Direction:Dot(planeN)
				if math.abs(dn) < 1e-4 then return end
				local dist = handleN:Dot((origin - r.Origin):Dot(planeN) / dn * r.Direction + r.Origin - origin) - start
				W.onMoveDrag(face, dist)
			end
		else
			local adCF = st.AdorneeCFrame
			local axisName = W.SideToAxis[face.Name]
			h.axisName = axisName
			local ray = Camera:ViewportPointToRay(x, y)
			local denom = ray.Direction:Dot(planeN)
			if math.abs(denom) < 1e-4 then return end
			local hit = (hcf.Position - ray.Origin):Dot(planeN) / denom * ray.Direction + ray.Origin
			local s = adCF:PointToObjectSpace(hit)
			local init = m:GetPivot()
			W.drag = { init = init, pivotPoint = W.getPivotPoint(init) }
			W.hFirst, W.hDir, W.hLast = nil, nil, nil

			h.process = function(p)
				local r = Camera:ScreenPointToRay(p.X, p.Y)
				local dn = r.Direction:Dot(planeN)
				if math.abs(dn) < 1e-4 then return end
				local o = adCF:PointToObjectSpace((hcf.Position - r.Origin):Dot(planeN) / dn * r.Direction + r.Origin)
				local a
				if axisName == "X" then
					a = math.atan2(o.Y, -o.Z) - math.atan2(s.Y, -s.Z)
				elseif axisName == "Y" then
					a = math.atan2(o.X, o.Z) - math.atan2(s.X, s.Z)
				else
					a = math.atan2(-o.X, o.Y) - math.atan2(-s.X, s.Y)
				end
				W.onRotateDrag(Enum.Axis[axisName], a)
			end
		end

		W.hdrag = h
		W.setFlag(btn, "press", true)
		W.conns.dragMove = UserInputService.InputChanged:Connect(function(inp)
			local t = inp.UserInputType
			if t == Enum.UserInputType.MouseMovement or t == Enum.UserInputType.Touch then
				h.process(Vector2.new(inp.Position.X, inp.Position.Y))
			end
		end)
		W.conns.btnMove = btn.MouseMoved:Connect(function(px, py)
			h.process(Vector2.new(px, py) - inset)
		end)
		W.conns.dragEnd = UserInputService.InputEnded:Connect(function(inp)
			local t = inp.UserInputType
			if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then
				W.finishHandleDrag()
			end
		end)
	end

	function W.endDrag()
		if not W.drag then return end
		W.drag = nil
		W.hFirst, W.hDir, W.hLast = nil, nil, nil
		W.recalcBounds()
		W.refreshHandles()
	end

	function W.moveAlong(face, amount, init)
		local shift = Vector3.FromNormalId(face) * amount
		local new
		if W.cfg.Move.Axes == "Global" then
			new = CFrame.new(shift) * init
		else
			new = init * CFrame.new(shift)
		end
		W.model:PivotTo(new)
		local _, clamped = W.clampToPlot(init)
		return W.model:GetPivot(), clamped
	end

	function W.rotateAround(mode, pivotPoint, axis, deg, init)
		local rot = CFrame.fromAxisAngle(Vector3.FromAxis(axis), math.rad(deg))
		if mode == "Local" then
			W.model:PivotTo(init * rot)
		else
			W.model:PivotTo((pivotPoint * rot) * (pivotPoint:Inverse() * init))
		end
		return W.clampToPlot(init)
	end

	function W.getPivotPoint(init)
		local mode = W.cfg.Rotate.Pivot
		if mode == "Center" then return CFrame.new(W.aabbCenter) end
		if mode == "Last" then return W.customPivot or init end
		return nil
	end

	function W.displayDelta(rotation)
		if W.hFirst == nil then
			W.hFirst = true
			W.hDir = true
		elseif W.hFirst == true then
			W.hDir = not (math.abs(rotation) > 180)
			W.hFirst = false
		end

		local shown
		if W.hDir == true then shown = (360 - rotation) % 360 else shown = rotation % 360 end

		if W.hLast and ((W.hLast <= 120 and shown >= 240) or (W.hLast >= 240 and shown <= 120)) then
			W.hDir = not W.hDir
		end

		if W.hDir == true then shown = (360 - rotation) % 360 else shown = rotation % 360 end
		W.hLast = shown
		return shown
	end

	-- arrow colour
	function W.moveColor(face)
		return W.cfg.Move.Color
	end

	function W.getModel() return workspace:FindFirstChild("WireTestPreview") end
	function W.setChanges(text) W.status = text or "" end

	-- art points in the world
	function W.worldPoints(maxN)
		local flat, m = st.flat, W.model
		if not flat or not m then return {} end
		local cf = m:GetPivot()
		local step = math.max(1, math.ceil(#flat / (maxN or 1e9)))
		local out = {}
		for i = 1, #flat, step do out[#out + 1] = cf:PointToWorldSpace(flat[i]) end
		return out
	end

	function W.recalcBounds()
		local m = W.model
		if not m then return end
		local lo, hi
		for _, v in ipairs(W.worldPoints()) do
			if lo then
				lo = Vector3.new(math.min(lo.X, v.X), math.min(lo.Y, v.Y), math.min(lo.Z, v.Z))
				hi = Vector3.new(math.max(hi.X, v.X), math.max(hi.Y, v.Y), math.max(hi.Z, v.Z))
			else
				lo, hi = v, v
			end
		end
		if not lo then return end
		W.aabbCenter = (lo + hi) / 2
		W.aabbSize = (hi - lo) + Vector3.new(0.2, 0.2, 0.2)
		W.obbCF, W.obbSize = m:GetBoundingBox()
	end

	function W.syncProxy()
		local m = W.getModel()
		if st.busy or not m or not m.PrimaryPart or not st.flat then
			W.model = nil
			W.hideHandles()
			return
		end
		if m == W.model then return end
		W.model = m
		W.history = {}
		W.redoStack = {}
		W.customPivot = nil
		W.plotCache = nil
		W.recalcBounds()
		W.refreshHandles()
	end

	-- undo
	function W.pushHistory(cf)
		local m = W.model
		if not m then return end
		local h = W.history
		h[#h + 1] = cf or m:GetPivot()
		if #h > 40 then table.remove(h, 1) end
		W.redoStack = {}
	end

	function W.undo()
		if W.locked then ui.notify("Wire Art", "Wire art is locked", 2) return false end
		W.syncProxy()
		local m = W.model
		local h = W.history
		if not m or #h == 0 then return false end
		W.redoStack = W.redoStack or {}
		table.insert(W.redoStack, m:GetPivot())
		m:PivotTo(table.remove(h))
		W.refresh()
		W.setChanges("undo")
		return true
	end

	function W.redo()
		if W.locked then ui.notify("Wire Art", "Wire art is locked", 2) return false end
		W.syncProxy()
		local m = W.model
		local r = W.redoStack
		if not m or not r or #r == 0 then return false end
		table.insert(W.history, m:GetPivot())
		m:PivotTo(table.remove(r))
		W.refresh()
		W.setChanges("redo")
		return true
	end

	function W.refresh()
		W.recalcBounds()
		W.refreshHandles()
	end

	-- plot limits
	function W.plotLimits()
		local c = W.plotCache
		if c and os.clock() - c.t < 5 then return c end
		c = { t = os.clock() }
		local rects, top = propertySquares()
		if rects then
			c.minX, c.maxX, c.minZ, c.maxZ = math.huge, -math.huge, math.huge, -math.huge
			for _, r in ipairs(rects) do
				c.minX, c.maxX = math.min(c.minX, r.minX), math.max(c.maxX, r.maxX)
				c.minZ, c.maxZ = math.min(c.minZ, r.minZ), math.max(c.maxZ, r.maxZ)
			end
			c.top = top
			c.gx, c.gz = rects[1].minX, rects[1].minZ
		end
		W.plotCache = c
		return c
	end

	function W.floorY(x, z, y)
		local lim = W.plotLimits()
		local top = lim.top or groundY(Vector3.new(x, y, z))
		return top + wireThickness(st.wireType) / 2
	end

	-- keep inside plot and above ground
	function W.clampToPlot(revertPivot)
		local m = W.model
		if not m then return true, false end
		local pts = W.worldPoints(1500)
		if #pts == 0 then return true, false end
		local loX, hiX, loY, loZ, hiZ = math.huge, -math.huge, math.huge, math.huge, -math.huge
		for _, v in ipairs(pts) do
			if v.X < loX then loX = v.X end
			if v.X > hiX then hiX = v.X end
			if v.Y < loY then loY = v.Y end
			if v.Z < loZ then loZ = v.Z end
			if v.Z > hiZ then hiZ = v.Z end
		end
		local half = 0.1
		loX, hiX, loZ, hiZ = loX - half, hiX + half, loZ - half, hiZ + half
		local sx, sy, sz = 0, 0, 0
		local lim = W.plotLimits()
		if W.keepPlot and lim.minX then
			if hiX - loX > lim.maxX - lim.minX or hiZ - loZ > lim.maxZ - lim.minZ then
				if revertPivot then m:PivotTo(revertPivot) end
				return false, true
			end
			if loX < lim.minX then sx = lim.minX - loX elseif hiX > lim.maxX then sx = lim.maxX - hiX end
			if loZ < lim.minZ then sz = lim.minZ - loZ elseif hiZ > lim.maxZ then sz = lim.maxZ - hiZ end
		end
		if W.keepGround then
			local floor = W.floorY((loX + hiX) / 2, (loZ + hiZ) / 2, loY)
			if loY < floor - 0.001 then sy = floor - loY end
		end
		if math.abs(sx) > 0.001 or math.abs(sy) > 0.001 or math.abs(sz) > 0.001 then
			m:PivotTo(CFrame.new(sx, sy, sz) * m:GetPivot())
			return true, true
		end
		return true, false
	end

	-- quick actions
	function W.resetPosition()
		if W.locked then ui.notify("Wire Art", "Wire art is locked", 2) return end
		W.syncProxy()
		local m = W.model
		if not m then ui.notify("Wire Art", "Pick a wire art file first", 3) return end
		W.pushHistory()
		local prev = m:GetPivot()
		m:PivotTo(defaultPose() * prev.Rotation)
		W.clampToPlot(prev)
		W.refresh()
		W.setChanges("moved back to you")
	end

	function W.setTool(name)
		W.tool = name
		W.drag = nil
		W.customPivot = nil
		W.setChanges("")
		W.refreshHandles()
	end

	function W.setStep(tool, v)
		local n = tonumber(v)
		if n and n > 0 then W.cfg[tool].Increment = n end
	end

	function W.cleanup()
		for k, c in pairs(W.conns) do
			if typeof(c) == "RBXScriptConnection" then c:Disconnect() end
			W.conns[k] = nil
		end
		if W.hgui then W.hgui:Destroy() end
		if W.proxy then W.proxy:Destroy() end
		W.hgui, W.proxy, W.circlesFolder, W.arrowsFolder = nil, nil, nil, nil
		W.moveBtns, W.arcBtns, W.circles, W.hstates, W.hflags, W.arrows = {}, {}, {}, {}, {}, {}
		W.hdrag, W.hVisible, W.hCF = nil, false, nil
		W.model, W.drag, W.customPivot = nil, nil, nil
		W.history = {}
		W.redoStack = {}
		pcall(function() ContextActionService:UnbindAction("AntlerWireDrag") end)
		W.fd, W.follow, W.locked, W.handlesOn = nil, false, false, true
		W.on = false
	end

	-- drag, follow and lock
	function W.setLocked(v)
		W.locked = v
		if v then W.follow = false end
		if W.fd then W.finishFree() end
		W.refresh()
	end

	function W.setHandles(v)
		W.handlesOn = v
		if v then W.follow = false end
	end

	function W.setFollow(v)
		if v and W.locked then ui.notify("Wire Art", "Wire art is locked", 2) return end
		W.syncProxy()
		if v and not W.model then return end
		if v then W.pushHistory() end
		W.follow = v
		if not v then W.refresh() end
	end

	-- pointer position on a flat plane
	function W.pointerHit(x, y, planeY)
		local ray = Camera:ViewportPointToRay(x, y)
		if math.abs(ray.Direction.Y) < 1e-4 then return nil end
		local t = (planeY - ray.Origin.Y) / ray.Direction.Y
		if t <= 0 then return nil end
		return ray.Origin + ray.Direction * t
	end

	-- is the pointer on the art
	function W.overArt(vx, vy)
		local c = Camera:WorldToViewportPoint(W.aabbCenter)
		if c.Z > 0 and (Vector2.new(c.X, c.Y) - Vector2.new(vx, vy)).Magnitude < 70 then return true end
		for _, p in ipairs(W.worldPoints(600)) do
			local s = Camera:WorldToViewportPoint(p)
			if s.Z > 0 and (Vector2.new(s.X, s.Y) - Vector2.new(vx, vy)).Magnitude < 28 then return true end
		end
		return false
	end

	function W.overGui(x, y)
		local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
		if not pg then return false end
		for _, o in ipairs(pg:GetGuiObjectsAtPosition(x, y)) do
			if o:IsA("GuiButton") or o:IsA("TextBox") or o.Active then return true end
		end
		return false
	end

	function W.pointerPos(input)
		local inset = GuiService:GetGuiInset()
		if input.UserInputType == Enum.UserInputType.Touch then
			return input.Position.X, input.Position.Y + inset.Y
		end
		local l = UserInputService:GetMouseLocation()
		return l.X, l.Y
	end

	function W.finishFree()
		local fd = W.fd
		W.fd = nil
		if W.conns.free then W.conns.free:Disconnect() W.conns.free = nil end
		if fd then W.setChanges("") W.refresh() end
	end

	function W.beginFree(input)
		W.syncProxy()
		local m = W.model
		if not m or W.hdrag or W.fd then return false end
		local vx, vy = W.pointerPos(input)
		local y = W.aabbCenter.Y
		local start = W.pointerHit(vx, vy, y)
		if not start then return false end
		W.pushHistory()
		local fd = { init = m:GetPivot(), start = start, y = y, input = input }
		W.fd = fd
		W.hideHandles()
		W.conns.free = RunService.RenderStepped:Connect(function()
			if W.fd ~= fd or not W.model then return end
			local px, py = W.pointerPos(fd.input)
			local hit = W.pointerHit(px, py, fd.y)
			if not hit then return end
			local d = hit - fd.start
			W.model:PivotTo(CFrame.new(d.X, 0, d.Z) * fd.init)
			W.clampToPlot(fd.init)
		end)
		return true
	end

	-- quick rotate and up / down
	function W.canEdit()
		if W.locked then ui.notify("Wire Art", "Wire art is locked", 2) return false end
		if W.hdrag or W.fd then return false end
		W.syncProxy()
		if not W.model or not W.aabbCenter then
			ui.notify("Wire Art", "Pick a wire art file first", 2)
			return false
		end
		return true
	end

	function W.quickRotate(axisName)
		if not W.canEdit() then return end
		W.pushHistory()
		local init = W.model:GetPivot()
		local fits = W.rotateAround("Center", CFrame.new(W.aabbCenter), Enum.Axis[axisName], 90, init)
		if not fits then
			table.remove(W.history)
			ui.notify("Wire Art", "Won't fit your plot", 2)
		end
		W.refresh()
	end

	function W.nudgeY(dir)
		if not W.canEdit() then return end
		W.pushHistory()
		local init = W.model:GetPivot()
		W.model:PivotTo(CFrame.new(0, dir * W.cfg.Move.Increment, 0) * init)
		W.clampToPlot(init)
		W.refresh()
	end

	function W.startInput()
		ContextActionService:BindActionAtPriority("AntlerWireDrag", function(_, state, input)
			if state == Enum.UserInputState.Begin then
				if W.locked or W.follow or W.hdrag or W.fd then return Enum.ContextActionResult.Pass end
				W.syncProxy()
				if not W.model or not W.aabbCenter then return Enum.ContextActionResult.Pass end
				local vx, vy = W.pointerPos(input)
				local inset = GuiService:GetGuiInset()
				if W.overGui(vx, vy - inset.Y) then return Enum.ContextActionResult.Pass end
				if not W.overArt(vx, vy) then return Enum.ContextActionResult.Pass end
				if W.beginFree(input) then return Enum.ContextActionResult.Sink end
				return Enum.ContextActionResult.Pass
			elseif W.fd and W.fd.input == input then
				if state == Enum.UserInputState.End or state == Enum.UserInputState.Cancel then
					W.finishFree()
				end
				return Enum.ContextActionResult.Sink
			end
			return Enum.ContextActionResult.Pass
		end, false, Enum.ContextActionPriority.High.Value + 10, Enum.UserInputType.MouseButton1, Enum.UserInputType.Touch)

		-- follow the mouse, click to put down
		W.conns.follow = RunService.RenderStepped:Connect(function()
			if not W.follow then return end
			local m = W.model
			if not m or W.locked then return end
			local l = UserInputService:GetMouseLocation()
			local ray = Camera:ViewportPointToRay(l.X, l.Y)
			local rp = RaycastParams.new()
			rp.FilterType = Enum.RaycastFilterType.Exclude
			local ex = { m, W.proxy }
			if LocalPlayer.Character then ex[#ex + 1] = LocalPlayer.Character end
			rp.FilterDescendantsInstances = ex
			local r = workspace:Raycast(ray.Origin, ray.Direction * 1000, rp)
			local hit = r and r.Position or W.pointerHit(l.X, l.Y, W.aabbCenter.Y)
			if not hit then return end
			local d = Vector3.new(hit.X - W.aabbCenter.X, 0, hit.Z - W.aabbCenter.Z)
			local prev = m:GetPivot()
			m:PivotTo(CFrame.new(d) * prev)
			W.clampToPlot(prev)
			W.recalcBounds()
		end)

		W.conns.click = UserInputService.InputBegan:Connect(function(input, gpe)
			if gpe then return end
			if W.follow and input.UserInputType == Enum.UserInputType.MouseButton1 then
				W.setFollow(false)
			end
		end)
	end

	function W.build()
		W.on = true
		local hgui = Instance.new("ScreenGui")
		hgui.Name = "AntlerWireHandles" hgui.ResetOnSpawn = false
		hgui.IgnoreGuiInset = true hgui.DisplayOrder = 998
		hgui.Parent = LocalPlayer:WaitForChild("PlayerGui")
		W.hgui = hgui

		-- rotate ring
		local proxy = Instance.new("Part")
		proxy.Name = "AntlerWireProxy"
		proxy.Anchored = true proxy.CanCollide = false proxy.CanQuery = false proxy.CanTouch = false
		proxy.Transparency = 1
		proxy.Parent = Camera
		W.proxy = proxy

		W.rayParams = RaycastParams.new()
		W.rayParams.FilterType = Enum.RaycastFilterType.Exclude

		local function makeHandle(text, color, name)
			local btn = Instance.new("TextButton")
			btn.Name = name
			btn.AnchorPoint = Vector2.new(0.5, 0.5)
			btn.Size = UDim2.fromOffset(W.handleMinPx, W.handleMinPx)
			btn.BackgroundColor3 = color
			btn.BackgroundTransparency = 0.33
			btn.Text = text btn.TextColor3 = Color3.new(1, 1, 1)
			btn.Font = Enum.Font.GothamBold btn.TextSize = 14
			btn.AutoButtonColor = false
			btn.Interactable = true
			btn.Visible = false
			btn.ZIndex = 1
			btn.Parent = hgui
			Instance.new("UICorner", btn).CornerRadius = UDim.new(1, 0)
			local grad = Instance.new("UIGradient", btn)
			grad.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(190, 190, 190))
			grad.Rotation = 90
			Instance.new("UIScale", btn)

			if text == ">" then
				-- move handle
				btn.Text = ""
				btn.BackgroundTransparency = 1
				btn:SetAttribute("HitOnly", true)
			else
				btn.TextScaled = true
				local pad = Instance.new("UIPadding", btn)
				pad.PaddingLeft, pad.PaddingRight = UDim.new(0.2, 0), UDim.new(0.2, 0)
				pad.PaddingTop, pad.PaddingBottom = UDim.new(0.2, 0), UDim.new(0.2, 0)
			end

			W.hflags[btn] = {}
			return btn
		end

		-- move handles
		local arrowsFolder = Instance.new("Folder")
		arrowsFolder.Name = "MoveArrows"
		W.arrowsFolder = arrowsFolder
		for _, face in ipairs(Enum.NormalId:GetEnumItems()) do
			local btn = makeHandle(">", W.moveColor(face), face.Name)
			W.arrows[btn] = W.makeArrow(arrowsFolder, W.moveColor(face))
			btn.MouseButton1Down:Connect(function(x, y) W.beginHandleDrag("Move", btn, face, x, y) end)
			btn.MouseButton1Up:Connect(function() W.finishHandleDrag() end)
			btn.MouseEnter:Connect(function() W.setFlag(btn, "hover", true) end)
			btn.MouseLeave:Connect(function() W.setFlag(btn, "hover", false) end)
			W.moveBtns[face] = btn
		end

		-- rotate handles
		local ringFolder = Instance.new("Folder")
		ringFolder.Name = "AxisCircles"
		W.circlesFolder = ringFolder
		for _, axis in ipairs(Enum.Axis:GetEnumItems()) do
			local folder = Instance.new("Folder", ringFolder)
			folder.Name = axis.Name
			local slices = {}
			for i = 1, 60 do
				local c = Instance.new("CylinderHandleAdornment")
				c.Transparency = 0.4
				c.Color3 = W.AxisColors[axis.Name]
				c.Radius = 0 c.Height = 0
				c.Adornee = proxy
				c.Parent = folder
				slices[i] = c
			end
			W.circles[axis.Name] = slices
		end

		for _, face in ipairs(Enum.NormalId:GetEnumItems()) do
			local axisName = W.SideToAxis[face.Name]
			local btn = makeHandle(axisName, W.AxisColors[axisName], face.Name)
			btn.TextSize = 12
			btn.MouseButton1Down:Connect(function(x, y) W.beginHandleDrag("Rotate", btn, face, x, y) end)
			btn.MouseButton1Up:Connect(function() W.finishHandleDrag() end)
			btn.MouseEnter:Connect(function()
				W.setFlag(btn, "hover", true)
				for _, c in ipairs(W.circles[axisName]) do c.Transparency = 0 end
			end)
			btn.MouseLeave:Connect(function()
				W.setFlag(btn, "hover", false)
				for _, c in ipairs(W.circles[axisName]) do c.Transparency = 0.4 end
			end)
			W.arcBtns[face] = btn
		end

		W.conns.step = RunService.RenderStepped:Connect(function()
			Camera = workspace.CurrentCamera
			W.stepHandles()
		end)
		W.startInput()

		task.spawn(function()
			while W.hgui == hgui do
				W.syncProxy()
				task.wait(0.1)
			end
		end)
	end

	gizmoSet = function(on)
		W.cleanup()
		if on then
			if not st.sections then
				say("load a wire art file first")
				return false
			end
			if not W.getModel() then showPreview() end
			W.build()
		end
		return on
	end
end

-- plot grid
local gridSet, gridShift
do
	local folder, plates, lift = nil, {}, 0
	local LIFT, CELL_STUDS, HEAVY_EVERY, DARKNESS, FINE, HEAVY = 0.04, 2.5, 4, 0.2, 0.45, 0.8
	local CANVAS = 640

	local function overlay(parent, position, size, transparency)
		local f = Instance.new("Frame")
		f.BackgroundColor3 = Color3.new(0, 0, 0)
		f.BackgroundTransparency = transparency
		f.BorderSizePixel = 0
		f.Position = position
		f.Size = size
		f.Parent = parent
		return f
	end

	local function drawSquare(plate, dx, dz)
		local gui = Instance.new("SurfaceGui")
		gui.Face = Enum.NormalId.Top
		gui.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
		gui.CanvasSize = Vector2.new(CANVAS, CANVAS)
		gui.LightInfluence = 0
		gui.Parent = plate
		local cells = math.floor(40 / CELL_STUDS + 0.5)
		local blocks = math.max(1, cells // HEAVY_EVERY)
		for gx = 0, blocks - 1 do
			for gz = 0, blocks - 1 do
				if (gx + gz + (dx + dz) * blocks) % 2 == 0 then
					overlay(gui, UDim2.fromScale(gx / blocks, gz / blocks), UDim2.fromScale(1 / blocks, 1 / blocks), 1 - DARKNESS)
				end
			end
		end
		for i = 0, cells do
			local heavy = (i % HEAVY_EVERY == 0)
			local w = heavy and 6 or 2
			local t = 1 - (heavy and HEAVY or FINE)
			overlay(gui, UDim2.new(i / cells, -w / 2, 0, 0), UDim2.new(0, w, 1, 0), t)
			overlay(gui, UDim2.new(0, 0, i / cells, -w / 2), UDim2.new(1, 0, 0, w), t)
		end
	end

	gridSet = function(on)
		if folder then folder:Destroy() folder = nil end
		plates = {}
		if not on then return false end
		local rects, _, prop, parts = propertySquares()
		if not rects then say("could not find your plot for the grid") return false end
		folder = Instance.new("Folder")
		folder.Name = "AntlerPlotGrid"
		folder.Parent = workspace.CurrentCamera
		local origin = prop:FindFirstChild("OriginSquare") or parts[1]
		for _, sq in ipairs(parts) do
			local plate = Instance.new("Part")
			plate.Name = "GridPlate"
			plate.Anchored = true plate.CanCollide = false plate.CanQuery = false plate.CanTouch = false
			plate.CastShadow = false plate.Transparency = 1
			plate.Size = Vector3.new(sq.Size.X, 0.05, sq.Size.Z)
			local base = sq.CFrame * CFrame.new(0, sq.Size.Y / 2 + LIFT + 0.025, 0)
			plate.CFrame = base + Vector3.new(0, lift, 0)
			table.insert(plates, { plate, base })
			local dx = math.floor((sq.Position.X - origin.Position.X) / 40 + 0.5)
			local dz = math.floor((sq.Position.Z - origin.Position.Z) / 40 + 0.5)
			drawSquare(plate, dx, dz)
			plate.Parent = folder
		end
		return true
	end

	-- grid height: nil puts it back on the ground
	gridShift = function(dy)
		if dy == nil then lift = 0 else lift = math.clamp(lift + dy, 0, 300) end
		for _, e in ipairs(plates) do e[1].CFrame = e[2] + Vector3.new(0, lift, 0) end
		return lift
	end
end

-- build
local function buildArt()
	if st.busy then say("already running") return end
	local wires = worldWires()
	if not wires then return end
	local info = wireInfo(st.wireType)
	if not info then say("no wire info for " .. st.wireType) return end

	local list, skippedLong = {}, 0
	local cap = wireCap(st.wireType)
	for _, w in ipairs(wires) do
		if strokeLength(w) > cap then
			skippedLong += 1
		else
			table.insert(list, w)
		end
	end

	local sources = {}
	for _, b in ipairs(ownedBoxes(st.wireType)) do table.insert(sources, { obj = b }) end
	if not st.boxedOnly then
		for _, w in ipairs(ownedPlaced(st.wireType)) do table.insert(sources, { obj = w, placed = true }) end
	end
	if #sources < #list then
		say(string.format("You have %d wires, you need %d wires", #sources, #list))
		return
	end
	local count = #list

	clearPreview()
	st.busy = true
	task.spawn(function()
		local _, before = placedSet()
		local used, moved = 0, 0
		local prog = startProgress(#list)
		for i = 1, count do
			local src = sources[i]
			if src then
				print(string.format("[WireTest] wire %d/%d: %d points, length %.2f", i, count, #list[i], strokeLength(list[i])))
				local ok = false
				if src.placed then
					-- same as the game's move
					local home = src.obj.Parent
					for _ = 1, 4 do
						pcall(function() src.obj.Parent = nil end)
						local _, c0 = placedSet()
						fire(src.obj, list[i], info, 1)
						-- check now, wait only if needed
						local waited = 0
						while true do
							local _, now = placedSet()
							-- wire is back or a new one exists
							ok = src.obj.Parent ~= nil or now > c0
							if ok or waited >= 0.6 then break end
							task.wait(0.15)
							waited += 0.15
						end
						if ok then moved += 1 break end
					end
					if not ok then pcall(function() src.obj.Parent = home end) end
				elseif src.obj.Parent then
					ok = fire(src.obj, list[i], info, 10)
				end
				if ok then used += 1 end
			end
			prog.update(i, used)
		end
		task.wait(1.5)
		local _, after = placedSet()
		local placed = after - before + moved
		print(string.format("[WireTest] sent %d, boxes used %d, new wires in world %d, skipped %d too long",
			count, used, placed, skippedLong))
		prog.finish(string.format("Done: Placed %d/%d", placed, #list))
		st.busy = false
	end)
	return true
end

-- tab
-- wire art mode
local modeOpen, modeBar, lucide = false, nil, nil
local exitMode

local filled
local FILLED = {
	["settings"] = "gearshape",
	["move"] = "arrowUpAndDownAndArrowLeftAndRight",
	["x"] = "xmark",
	["grid-3x3"] = "squareGrid3x3Fill",
	["folder-open"] = "folderFill",
	["paintbrush"] = { "paintbrushPointed", "paintbrush" },
	["hammer"] = "hammer",
	["lock"] = "lock",
}

-- the Rotate icon F3X uses on its own dock
local RAW = {
	["move"] = "rbxassetid://141741366",
	["rotate-3d"] = "rbxassetid://141807775",
	["paintbrush"] = "rbxassetid://141741444",
	["lock"] = "rbxassetid://141741323",
	["settings"] = "rbxassetid://141809090",
	["hammer"] = "rbxassetid://141741393",
	["undo"] = "rbxassetid://141741408",
	["redo"] = "rbxassetid://141741327",
	["x"] = "rbxassetid://141896298",
}

-- icon sizes, tuned so they all look the same size
local SIZE = {
	["move"] = 34, ["rotate-3d"] = 33, ["paintbrush"] = 34, ["lock"] = 34, ["settings"] = 33,
	["hammer"] = 34, ["undo"] = 35, ["redo"] = 35, ["x"] = 40, ["grid-3x3"] = 26,
	["folder-open"] = 23, ["rotate-cw"] = 20,
}

local function icon(name)
	if RAW[name] then return RAW[name] end
	if filled == nil then
		local ok, res = pcall(function()
			return loadstring(game:HttpGet("https://raw.githubusercontent.com/Footagesus/Icons/main/sfsymbols/dist/Icons.lua"))()
		end)
		filled = (ok and type(res) == "table") and res or false
	end
	local keys = FILLED[name]
	if type(keys) == "string" then keys = { keys } end
	if filled and keys then
		for _, k in ipairs(keys) do
			if filled[k] then return filled[k] end
		end
	end
	if lucide == nil then
		local ok, res = pcall(function()
			return loadstring(game:HttpGet("https://raw.githubusercontent.com/Footagesus/Icons/main/lucide/dist/Icons.lua"))()
		end)
		lucide = (ok and type(res) == "table") and res or false
	end
	return lucide and lucide[name] or nil
end

-- start preview
local function startPreview()
	if not st.sections then return end
	gizmoSet(true)
	if not workspace:FindFirstChild("WireTestPreview") then gizmoSet(false) end
end

local function loadFile(name)
	local ok, raw = pcall(readfile, DIR .. "/" .. name)
	if not ok or type(raw) ~= "string" or raw == "" then say("could not read " .. name) return false end
	local secs = parseArt(raw)
	if #secs == 0 then say("no Vector3 points found in " .. name) return false end
	st.sections, st.fileName = secs, name
	st.pose = nil
	rebuildBase()
	local pts, len, short = 0, 0, 0
	for _, s in ipairs(secs) do
		pts += #s
		len += strokeLength(s)
		for i = 2, #s do if (s[i] - s[i - 1]).Magnitude < 0.5 then short += 1 end end
	end
	print(string.format("[WireTest] %s: %d section(s), %d points, length %.1f, %d segments under 0.5", name, #secs, pts, len, short))
	if modeOpen then
		clearPreview()
		startPreview()
	end
	return true
end

local BG = Color3.fromRGB(40, 40, 40)
local ACCENT = Color3.fromRGB(190, 190, 190)

local function tween(obj, time, props)
	ts:Create(obj, TweenInfo.new(time, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
end

-- press animation
local function press(btn, target)
	target = target or btn
	local sc = Instance.new("UIScale", target)
	btn.MouseButton1Down:Connect(function() tween(sc, 0.08, { Scale = 0.92 }) end)
	local function up() tween(sc, 0.15, { Scale = 1 }) end
	btn.MouseButton1Up:Connect(up)
	btn.MouseLeave:Connect(up)
end

local function buildBar()
	local gui = Instance.new("ScreenGui")
	gui.Name = "AntlerWireMode"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 999
	-- draw children above parents
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
	modeBar = gui

	-- the dock: one column of panes on the right edge
	local bar = Instance.new("Frame")
	bar.AnchorPoint = Vector2.new(1, 0.5)
	bar.Position = UDim2.new(1, -14, 0.5, 0)
	bar.BackgroundTransparency = 1
	bar.BorderSizePixel = 0
	bar.Parent = gui
	local stack = Instance.new("Frame")
	stack.BackgroundTransparency = 1
	stack.Size = UDim2.fromScale(1, 1)
	stack.Parent = bar
	local dockList = Instance.new("UIListLayout")
	dockList.Padding = UDim.new(0, 1)
	dockList.SortOrder = Enum.SortOrder.LayoutOrder
	dockList.Parent = stack

	local function pane(order)
		local f = Instance.new("Frame")
		f.LayoutOrder = order
		f.Active = true
		f.BackgroundColor3 = Color3.new(0, 0, 0)
		f.BackgroundTransparency = 0.7
		f.BorderSizePixel = 0
		f.Parent = stack
		Instance.new("UICorner", f).CornerRadius = UDim.new(0, 3)
		local g = Instance.new("UIGridLayout")
		g.CellSize = UDim2.fromOffset(35, 35)
		g.CellPadding = UDim2.fromOffset(0, 0)
		g.FillDirectionMaxCells = 2
		g.SortOrder = Enum.SortOrder.LayoutOrder
		g.Parent = f
		return f
	end
	local row = pane(0)
	local lowRow = pane(1)

	-- true while the dock sits on the right half of the screen
	local function dockRight()
		local cam = workspace.CurrentCamera.ViewportSize
		return bar.AbsolutePosition.X + bar.AbsoluteSize.X / 2 > cam.X / 2
	end

	-- hold the name bar to move the dock
	local about = Instance.new("Frame")
	about.LayoutOrder = 2
	about.Active = true
	about.BackgroundColor3 = Color3.new(0, 0, 0)
	about.BackgroundTransparency = 0.7
	about.BorderSizePixel = 0
	about.Size = UDim2.fromOffset(70, 32)
	about.Parent = stack
	Instance.new("UICorner", about).CornerRadius = UDim.new(0, 3)
	local logo = Instance.new("TextButton")
	logo.AutoButtonColor = false
	logo.BackgroundTransparency = 1
	logo.Size = UDim2.fromScale(1, 1)
	logo.Text = ""
	logo.Parent = about
	local dragging
	local uis = game:GetService("UserInputService")
	logo.InputBegan:Connect(function(input)
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
		dragging = { start = input.Position, pos = bar.Position }
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then dragging = nil end
		end)
	end)
	local dragConn = uis.InputChanged:Connect(function(input)
		if not dragging then return end
		if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then return end
		local d = input.Position - dragging.start
		local cam = workspace.CurrentCamera.ViewportSize
		local sz = bar.AbsoluteSize
		local x = math.clamp(dragging.pos.X.Offset + d.X, -(cam.X - sz.X), 0)
		local y = math.clamp(dragging.pos.Y.Offset + d.Y, -(cam.Y - sz.Y) / 2, (cam.Y - sz.Y) / 2)
		bar.Position = UDim2.new(1, x, 0.5, y)
	end)
	gui.Destroying:Connect(function() dragConn:Disconnect() end)

	local function label(parent, text, size)
		local t = Instance.new("TextLabel")
		t.BackgroundTransparency = 1
		t.Font = Enum.Font.GothamMedium
		t.TextSize = size
		t.TextColor3 = Themes.TextColor
		t.Text = text
		t.Parent = parent
		return t
	end

	-- small tag beside the dock
	local function makeTag(anchorX, posX)
		local t = label(bar, "", 13)
		t.AnchorPoint = Vector2.new(anchorX, 0.5)
		t.Position = UDim2.new(posX, 0, 0, 0)
		t.ZIndex = 20
		t.AutomaticSize = Enum.AutomaticSize.XY
		t.BackgroundTransparency = 0
		t.BackgroundColor3 = BG
		Instance.new("UICorner", t).CornerRadius = UDim.new(0, 6)
		local pad = Instance.new("UIPadding", t)
		pad.PaddingLeft, pad.PaddingRight = UDim.new(0, 8), UDim.new(0, 8)
		pad.PaddingTop, pad.PaddingBottom = UDim.new(0, 4), UDim.new(0, 4)
		return t
	end
	local tag = makeTag(1, 0)
	tag.Visible = false

	-- label pops up left of the icon your finger or cursor is on
	local stamp, lastBtn = 0, nil
	local function placeTag(b)
		if not b or not b.Parent then return end
		local k = bar.AbsoluteSize.Y / math.max(1, bar.Size.Y.Offset)
		local y = (b.AbsolutePosition.Y + b.AbsoluteSize.Y / 2 - bar.AbsolutePosition.Y) / k
		local right = dockRight()
		tag.AnchorPoint = Vector2.new(right and 1 or 0, 0.5)
		tag.Position = UDim2.new(0, right and -6 or (bar.Size.X.Offset + 6), 0, y)
	end
	local function say2(text, b)
		stamp += 1
		local mine = stamp
		lastBtn = b or lastBtn
		tag.Text = text
		placeTag(lastBtn)
		tag.Visible = true
		task.delay(2, function() if stamp == mine then tag.Visible = false end end)
	end
	local function hoverTip(b, text, obj)
		local grow = Instance.new("UIScale", obj)
		b.MouseEnter:Connect(function()
			tween(grow, 0.12, { Scale = 1.18 })
			stamp += 1
			lastBtn = b
			tag.Text = text
			placeTag(b)
			tag.Visible = true
		end)
		b.MouseLeave:Connect(function()
			tween(grow, 0.15, { Scale = 1 })
			stamp += 1
			local mine = stamp
			task.delay(0.4, function() if stamp == mine then tag.Visible = false end end)
		end)
	end

	-- popup panels left of the dock
	local panel, panelName
	local refresh
	local function closePanel()
		local old = panel
		panel, panelName = nil, nil
		if refresh then refresh() end
		if old then
			tween(old, 0.12, { GroupTransparency = 1, Position = UDim2.new(0, -12, 0.5, -60) })
			task.delay(0.14, function() old:Destroy() end)
		end
	end

	local function newPanel(name, title, width, plain)
		local same = panelName == name
		closePanel()
		if same then return nil end
		local p = Instance.new("CanvasGroup")
		p.GroupTransparency = 1
		p.Position = UDim2.new(0, -12, 0.5, -60)
		p.Size = UDim2.fromOffset(width, 0)
		p.AutomaticSize = Enum.AutomaticSize.Y
		p.BackgroundTransparency = 1
		p.BorderSizePixel = 0
		p.Parent = gui
		local fit = Instance.new("UIScale", p)
		fit.Name = "Fit"
		fit.Scale = math.min(1, (workspace.CurrentCamera.ViewportSize.X - 110) / width)
		if not plain then
			local pad = Instance.new("UIPadding", p)
			pad.PaddingLeft, pad.PaddingRight = UDim.new(0, 8), UDim.new(0, 6)
			pad.PaddingTop, pad.PaddingBottom = UDim.new(0, 0), UDim.new(0, 0)
		end
		local l = Instance.new("UIListLayout")
		l.Padding = UDim.new(0, 5)
		l.SortOrder = Enum.SortOrder.LayoutOrder
		l.Parent = p
		if not plain then
			-- one colored line on top and one at the bottom, title row between
			local function line(order)
				local ln = Instance.new("Frame")
				ln.Size = UDim2.new(1, 8, 0, 2)
				ln.BackgroundColor3 = ACCENT
				ln.BorderSizePixel = 0
				ln.LayoutOrder = order
				ln.Parent = p
			end
			line(-3)
			local head = Instance.new("Frame")
			head.Size = UDim2.new(1, 0, 0, 20)
			head.BackgroundTransparency = 1
			head.LayoutOrder = -2
			head.Parent = p
			local t = label(head, string.upper(title or name), 12)
			t.Font = Enum.Font.GothamBold
			t.TextStrokeTransparency = 0.75
			t.Size = UDim2.new(0.6, 0, 1, 0)
			t.TextXAlignment = Enum.TextXAlignment.Left
			local tagRow = Instance.new("Frame")
			tagRow.BackgroundTransparency = 1
			tagRow.AnchorPoint = Vector2.new(1, 0.5)
			tagRow.Position = UDim2.new(1, 0, 0.5, 0)
			tagRow.Size = UDim2.fromOffset(0, 20)
			tagRow.AutomaticSize = Enum.AutomaticSize.X
			tagRow.Parent = head
			local tl = Instance.new("UIListLayout", tagRow)
			tl.FillDirection = Enum.FillDirection.Horizontal
			tl.HorizontalAlignment = Enum.HorizontalAlignment.Right
			tl.VerticalAlignment = Enum.VerticalAlignment.Center
			tl.Padding = UDim.new(0, 6)
			tl.SortOrder = Enum.SortOrder.LayoutOrder
			local help = Instance.new("Frame")
			help.LayoutOrder = 1
			help.Size = UDim2.fromOffset(14, 14)
			help.BackgroundColor3 = Color3.fromRGB(150, 150, 150)
			help.BorderSizePixel = 0
			help.Parent = tagRow
			Instance.new("UICorner", help).CornerRadius = UDim.new(1, 0)
			local q = label(help, "?", 10)
			q.Font = Enum.Font.GothamBold
			q.TextColor3 = Color3.fromRGB(40, 40, 40)
			q.Size = UDim2.fromScale(1, 1)
			local brand = label(tagRow, "ANTLER", 13)
			brand.LayoutOrder = 2
			brand.Font = Enum.Font.GothamBlack
			brand.TextStrokeTransparency = 0.75
			brand.AutomaticSize = Enum.AutomaticSize.X
			brand.Size = UDim2.fromOffset(0, 20)
			line(100000)
		end
		panel, panelName = p, name
		if refresh then refresh() end
		tween(p, 0.18, { GroupTransparency = 0, Position = UDim2.new(0, 0, 0.5, -60) })
		return p
	end

	local SLANT = "rbxassetid://127772502"


	-- label on the left, control on the right
	local function fRow(p, order, text, labelW)
		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, 0, 0, 25)
		row.BackgroundTransparency = 1
		row.LayoutOrder = order
		row.Parent = p
		local l = label(row, text, 12)
		l.Font = Enum.Font.GothamMedium
		l.TextStrokeTransparency = 0.75
		l.Size = UDim2.new(0, labelW or 70, 1, 0)
		l.TextXAlignment = Enum.TextXAlignment.Left
		return row
	end

	-- slanted dark box for the control; boxes with a white line on top are inputs
	local function field(row, lined, width)
		local f = Instance.new("ImageLabel")
		f.AnchorPoint = Vector2.new(1, 0.5)
		f.Position = UDim2.fromScale(1, 0.5)
		f.Size = width and UDim2.fromOffset(width, 25) or UDim2.new(1, -72, 0, 25)
		f.BackgroundTransparency = 1
		f.Image = SLANT
		f.ImageColor3 = Color3.new(0, 0, 0)
		f.ImageTransparency = 0.22
		f.Parent = row
		if lined then
			local ln = Instance.new("Frame")
			ln.Position = UDim2.fromOffset(6, 0)
			ln.Size = UDim2.new(1, -12, 0, 2)
			ln.BackgroundColor3 = Color3.new(1, 1, 1)
			ln.BorderSizePixel = 0
			ln.ZIndex = 2
			ln.Parent = f
		end
		return f
	end

	local function item(parent, text, selected, onTap, color)
		local b = Instance.new("TextButton")
		b.Size = UDim2.new(1, 0, 0, 22)
		b.AutoButtonColor = false
		b.BackgroundColor3 = Color3.new(1, 1, 1)
		b.BackgroundTransparency = selected and 0.8 or 1
		b.BorderSizePixel = 0
		b.Font = Enum.Font.GothamMedium
		b.TextSize = 12
		b.TextColor3 = Themes.TextColor
		b.TextXAlignment = Enum.TextXAlignment.Center
		b.Text = text
		b.Name = text:lower()
		b.Parent = parent
		if color then
			local sw = Instance.new("Frame")
			sw.AnchorPoint = Vector2.new(1, 0.5)
			sw.Position = UDim2.new(1, -10, 0.5, 0)
			sw.Size = UDim2.fromOffset(12, 12)
			sw.BackgroundColor3 = color
			sw.BorderSizePixel = 0
			sw.Parent = b
			Instance.new("UICorner", sw).CornerRadius = UDim.new(1, 0)
		end
		press(b)
		b.Activated:Connect(onTap)
		return b
	end

	local function scroller(parent, height)
		local s = Instance.new("ScrollingFrame")
		s.Size = UDim2.new(1, 0, 0, height)
		s.BackgroundTransparency = 1
		s.BorderSizePixel = 0
		s.ScrollBarThickness = 3
		s.CanvasSize = UDim2.new()
		s.AutomaticCanvasSize = Enum.AutomaticSize.Y
		s.LayoutOrder = 2
		s.Parent = parent
		local l = Instance.new("UIListLayout")
		l.Padding = UDim.new(0, 3)
		l.SortOrder = Enum.SortOrder.LayoutOrder
		l.Parent = s
		return s
	end

	-- scale
	local function setScale(n)
		st.scale = math.clamp(math.floor(n * 100 + 0.5) / 100, 0.05, 50)
		rebuildBase()
		st.scaleStamp = (st.scaleStamp or 0) + 1
		local mine = st.scaleStamp
		task.delay(0.4, function()
			if st.scaleStamp == mine then refreshPreview() end
		end)
	end

	-- new plot: start in the middle
	local function plotChanged()
		st.pose = nil
		gizmo.plotCache = nil
		if gizmo.gridOn then gizmo.gridOn = gridSet(true) end
		clearPreview()
		startPreview()
	end

	local function switchRow(p, order, title, current, apply)
		local row = fRow(p, order, title, 190)
		local box = Instance.new("Frame")
		box.AnchorPoint = Vector2.new(1, 0.5)
		box.Position = UDim2.fromScale(1, 0.5)
		box.Size = UDim2.fromOffset(20, 20)
		box.BackgroundColor3 = Color3.new(0, 0, 0)
		box.BackgroundTransparency = 0.22
		box.BorderSizePixel = 0
		box.Parent = row
		local mark = Instance.new("TextLabel")
		mark.BackgroundTransparency = 1
		mark.Size = UDim2.fromScale(1, 1)
		mark.Font = Enum.Font.GothamBold
		mark.Text = "✓"
		mark.TextSize = 16
		mark.TextColor3 = Color3.new(1, 1, 1)
		mark.Parent = box
		local b = Instance.new("TextButton")
		b.BackgroundTransparency = 1
		b.Size = UDim2.fromScale(1, 1)
		b.Text = ""
		b.ZIndex = 3
		b.Parent = row
		local function paint() mark.Visible = current() and true or false end
		paint()
		b.Activated:Connect(function()
			apply(not current())
			paint()
		end)
	end

	-- scale: tap the box and type a number
	local function scaleRow(p, order)
		local row = fRow(p, order, "Scale")
		local box = field(row, true, 90)
		local function getText() return string.format("%g", st.scale) end
		local v = Instance.new("TextBox")
		v.BackgroundTransparency = 1
		v.Font = Enum.Font.GothamMedium
		v.TextSize = 12
		v.TextColor3 = Themes.TextColor
		v.Text = getText()
		v.ClearTextOnFocus = true
		v.Size = UDim2.fromScale(1, 1)
		v.Parent = box
		v.FocusLost:Connect(function()
			local x = tonumber(v.Text)
			if x then setScale(x) end
			v.Text = getText()
		end)
	end

	-- a plain full-width button
	local function buttonRow(p, order, text, onTap)
		local b = Instance.new("ImageButton")
		b.Size = UDim2.new(1, 0, 0, 25)
		b.LayoutOrder = order
		b.AutoButtonColor = false
		b.BackgroundTransparency = 1
		b.Image = SLANT
		b.ImageColor3 = Color3.new(0, 0, 0)
		b.ImageTransparency = 0.22
		b.Parent = p
		local t = label(b, text, 12)
		t.Font = Enum.Font.GothamBold
		t.TextStrokeTransparency = 0.75
		t.Size = UDim2.fromScale(1, 1)
		press(b)
		b.Activated:Connect(onTap)
		return b
	end

	local ARROW = "http://www.roblox.com/asset/?id=5054982349"

	-- one dropdown: a label, a box, and a list that slides open under the box
	local function makeDrop(p, drops, order, title, text, searchable, z)
		local d = { open = false, count = 0, stamp = 0, items = {} }
		d.row = fRow(p, order, title)
		d.row.ZIndex = z
		d.head = field(d.row)
		if searchable then
			local box = Instance.new("TextBox")
			box.BackgroundTransparency = 1
			box.BorderSizePixel = 0
			box.Position = UDim2.fromOffset(26, 0)
			box.Size = UDim2.new(1, -52, 1, 0)
			box.Active = true
			box.Selectable = true
			box.Font = Enum.Font.GothamMedium
			box.TextColor3 = Themes.TextColor
			box.TextSize = 12
			box.TextXAlignment = Enum.TextXAlignment.Center
			box.Text = text
			box.ClearTextOnFocus = true
			box.Parent = d.head
			d.box = box
		else
			local t = label(d.head, text, 12)
			t.Font = Enum.Font.GothamMedium
			t.Position = UDim2.fromOffset(26, 0)
			t.Size = UDim2.new(1, -52, 1, 0)
			t.TextXAlignment = Enum.TextXAlignment.Center
			d.label = t
			local tap = Instance.new("TextButton")
			tap.BackgroundTransparency = 1
			tap.Size = UDim2.fromScale(1, 1)
			tap.Text = ""
			tap.ZIndex = 0
			tap.Parent = d.head
			d.tap = tap
		end
		d.arrow = Instance.new("ImageButton")
		d.arrow.BackgroundTransparency = 1
		d.arrow.AutoButtonColor = false
		d.arrow.AnchorPoint = Vector2.new(1, 0.5)
		d.arrow.Position = UDim2.new(1, -4, 0.5, 0)
		d.arrow.Size = UDim2.fromOffset(22, 22)
		d.arrow.Rotation = 90
		d.arrow.Image = ARROW
		d.arrow.ImageColor3 = Themes.TextColor
		d.arrow.Parent = d.head

		-- the list floats over the rows below
		d.back = Instance.new("Frame")
		d.back.BackgroundColor3 = Color3.new(0, 0, 0)
		d.back.BackgroundTransparency = 0.3
		d.back.BorderSizePixel = 0
		d.back.Position = UDim2.new(0, 0, 1, 4)
		d.back.Size = UDim2.new(1, 0, 0, 0)
		d.back.Active = true
		d.back.ClipsDescendants = true
		d.back.Visible = false
		d.back.Parent = d.head
		d.list = Instance.new("ScrollingFrame")
		d.list.BackgroundTransparency = 1
		d.list.BorderSizePixel = 0
		d.list.Size = UDim2.fromScale(1, 1)
		d.list.ScrollBarThickness = 3
		d.list.ScrollBarImageColor3 = Color3.fromRGB(90, 90, 90)
		d.list.CanvasSize = UDim2.new()
		d.list.AutomaticCanvasSize = Enum.AutomaticSize.Y
		d.list.Parent = d.back
		local l = Instance.new("UIListLayout")
		l.SortOrder = Enum.SortOrder.LayoutOrder
		l.Padding = UDim.new(0, 4)
		l.Parent = d.list
		local lp = Instance.new("UIPadding", d.list)
		lp.PaddingTop, lp.PaddingLeft, lp.PaddingRight, lp.PaddingBottom = UDim.new(0, 4), UDim.new(0, 4), UDim.new(0, 4), UDim.new(0, 4)

		function d.setOpen(v)
			d.open = v
			d.stamp += 1
			local mine = d.stamp
			local h = v and math.min(d.maxH or 124, d.count * 26 + 8) or 0
			if v then d.back.Visible = true end
			local info = TweenInfo.new(v and 0.4 or 0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
			ts:Create(d.back, info, { Size = d.backW and UDim2.fromOffset(d.backW, h) or UDim2.new(1, 0, 0, h) }):Play()
			ts:Create(d.arrow, info, { Rotation = v and 0 or 90 }):Play()
			if v then
				for _, o in ipairs(drops) do
					if o ~= d and o.open then o.setOpen(false) end
				end
			else
				task.delay(0.32, function()
					if d.stamp == mine and d.back.Parent then d.back.Visible = false end
				end)
			end
		end

		function d.fill(items)
			d.items = items
			for _, c in ipairs(d.list:GetChildren()) do
				if c:IsA("TextButton") then c:Destroy() end
			end
			d.count = #items
			for i, it in ipairs(items) do
				local b = item(d.list, it.text, it.selected, it.onPick, it.color)
				b.LayoutOrder = i
			end
			if d.open then d.setOpen(true) end
		end

		function d.setText(t)
			if d.box then d.box.Text = t elseif d.label then d.label.Text = t end
		end

		table.insert(drops, d)
		return d
	end

	local function openFiles(force)
		if force then closePanel() end
		local p = newPanel("file", "Wire Art", 245)
		if not p then return end
		p:FindFirstChildOfClass("UIListLayout").Padding = UDim.new(0, 5)
		local drops = {}

		-- file dropdown
		local fileDrop = makeDrop(p, drops, 2, "File", st.fileLabel or (st.fileName and (st.fileName:gsub("%.acwire$", ""))) or "Choose file", true, 6)
		local function refreshFiles()
			local items = {}
			for _, name in ipairs(listFiles()) do
				if name:sub(1, 1) ~= "(" then
					local shown = (#items + 1) .. " - " .. (name:gsub("%.acwire$", ""))
					items[#items + 1] = { text = shown, onPick = function()
						if loadFile(name) then
							st.fileLabel = shown
							closePanel()
							say2(shown)
						end
					end }
				end
			end
			fileDrop.fill(items)
		end
		refreshFiles()

		-- tap to search: the list opens and filters as you type, Enter jumps to the first match
		local box = fileDrop.box
		local lastText = st.fileLabel or (st.fileName and (st.fileName:gsub("%.acwire$", ""))) or "Choose file"
		local searching = false
		local function filter()
			if not searching then return end
			local q = box.Text:lower()
			local first
			for _, c in ipairs(fileDrop.list:GetChildren()) do
				if c:IsA("TextButton") then
					local hit = q == "" or string.find(c.Name, q, 1, true) ~= nil
					c.Visible = hit
					c.BackgroundTransparency = 1
					if hit and q ~= "" and (not first or c.LayoutOrder < first.LayoutOrder) then first = c end
				end
			end
			if first then first.BackgroundTransparency = 0.8 end
			fileDrop.list.CanvasPosition = Vector2.zero
		end
		local function showAll()
			for _, c in ipairs(fileDrop.list:GetChildren()) do
				if c:IsA("TextButton") then c.Visible = true end
			end
		end
		fileDrop.arrow.Activated:Connect(function()
			if not fileDrop.open then showAll() end
			fileDrop.setOpen(not fileDrop.open)
		end)
		box.Focused:Connect(function()
			searching = true
			filter()
			fileDrop.setOpen(true)
		end)
		box:GetPropertyChangedSignal("Text"):Connect(filter)
		box.FocusLost:Connect(function(enter)
			-- Enter jumps to the match and leaves the list open; tap it to load
			if enter and box.Text ~= "" then
				filter()
				return
			end
			searching = false
			box.Text = lastText
		end)

		-- who the art is built for
		local function plotName() return st.plotOwner and st.plotOwner.Name or "Me" end
		local plotDrop = makeDrop(p, drops, 4, "Build for", plotName(), false, 5)
		local function fillPlayers()
			local items = {}
			local all = { LocalPlayer }
			for _, other in ipairs(game:GetService("Players"):GetPlayers()) do
				if other ~= LocalPlayer then table.insert(all, other) end
			end
			for _, pl in ipairs(all) do
				items[#items + 1] = { text = pl == LocalPlayer and "Me" or pl.Name, onPick = function()
					local old = st.plotOwner
					st.plotOwner = pl ~= LocalPlayer and pl or nil
					if st.plotOwner and not propertySquares() then
						st.plotOwner = old
						say(pl.Name .. " has no plot")
						return
					end
					plotDrop.setText(plotName())
					plotDrop.setOpen(false)
					say2("Build for: " .. plotName())
					plotChanged()
				end }
			end
			plotDrop.fill(items)
		end
		fillPlayers()
		local function plotToggle()
			if not plotDrop.open then fillPlayers() end
			plotDrop.setOpen(not plotDrop.open)
		end
		plotDrop.tap.Activated:Connect(plotToggle)
		plotDrop.arrow.Activated:Connect(plotToggle)

		scaleRow(p, 8)
		switchRow(p, 9, "Boxed Wires Only", function() return st.boxedOnly end, function(v) st.boxedOnly = v end)
		switchRow(p, 10, "Max Wire Length", function() return st.maxOn end, function(v) st.maxOn = v refreshPreview() end)
		buttonRow(p, 11, "Download Wire Arts", function()
			task.spawn(function()
				downloadArts()
				if panelName == "file" then refreshFiles() end
			end)
		end)
	end

	-- wire types: the same dropdown as the folder panel
	local function openTypes()
		local p = newPanel("type", "Wire Types", 210)
		if not p then return end
		local drops = {}
		local d = makeDrop(p, drops, 1, "Type", tostring(st.wireType), false, 5)
		local items = {}
		for _, name in ipairs(WIRE_TYPES) do
			items[#items + 1] = { text = tostring(name), selected = name == st.wireType, color = wireLook(name).colors[1], onPick = function()
				st.wireType = name
				refreshPreview()
				closePanel()
				say2(tostring(name))
			end }
		end
		d.fill(items)
		-- names to the left, dots on the right
		for _, c in ipairs(d.list:GetChildren()) do
			if c:IsA("TextButton") then
				c.TextXAlignment = Enum.TextXAlignment.Left
				c.TextSize = 11
				local pad = Instance.new("UIPadding", c)
				pad.PaddingLeft = UDim.new(0, 8)
			end
		end
		-- the list lives outside the panel so it can hang below the lines
		d.back.ZIndex = 10
		d.back.Parent = gui
		p.Destroying:Connect(function() d.back:Destroy() end)
		local function toggle()
			if not d.open then
				local dx = d.head.AbsolutePosition.X - p.AbsolutePosition.X
				local dy = d.head.AbsolutePosition.Y - p.AbsolutePosition.Y + d.head.AbsoluteSize.Y + 4
				d.backW = d.head.AbsoluteSize.X
				d.back.Position = UDim2.new(0, p.Position.X.Offset + dx, 0.5, p.Position.Y.Offset + dy)
			end
			d.setOpen(not d.open)
			if d.open then
				-- scroll so the current type is in view
				for i, name in ipairs(WIRE_TYPES) do
					if name == st.wireType then
						d.list.CanvasPosition = Vector2.new(0, math.max(0, (i - 2) * 26))
						break
					end
				end
			end
		end
		d.tap.Activated:Connect(toggle)
		d.arrow.Activated:Connect(toggle)
	end

	-- keybinds
	local KEYS = {
		{ "move", "Move", "M" }, { "rotate", "Rotate", "G" }, { "quick", "Quick Rotate", "R" },
		{ "tilt", "Tilt", "T" }, { "up", "Raise", "E" }, { "down", "Lower", "Q" },
		{ "undo", "Undo", "Z" }, { "redo", "Redo", "Y" }, { "lock", "Lock", "L" }, { "follow", "Follow cursor", "F" },
	}
	local hotLabels = {}
	if not st.keys then
		st.keys = {}
		for _, k in ipairs(KEYS) do st.keys[k[1]] = k[3] end
	end

	-- step picker
	local function stepRow(parent, text, options, current, apply, order)
		local row = fRow(parent, order, text, 150)
		local box = field(row, true, 104)
		local val = label(box, "", 12)
		val.Font = Enum.Font.GothamMedium
		val.Position = UDim2.fromOffset(28, 0)
		val.Size = UDim2.new(1, -56, 1, 0)
		local function index()
			for i, o in ipairs(options) do
				if tostring(o) == tostring(current()) then return i end
			end
			return 1
		end
		local function paint() val.Text = string.format("%g", options[index()]) end
		local function arrow(txt, x, d)
			local b = Instance.new("TextButton")
			b.AnchorPoint = Vector2.new(x, 0.5)
			b.Position = UDim2.new(x, 0, 0.5, 0)
			b.Size = UDim2.fromOffset(28, 28)
			b.BackgroundTransparency = 1
			b.AutoButtonColor = false
			b.Font = Enum.Font.GothamMedium
			b.TextSize = 14
			b.TextColor3 = Themes.TextColor
			b.Text = txt
			b.ZIndex = 3
			b.Parent = box
			press(b)
			b.Activated:Connect(function()
				apply(options[math.clamp(index() + d, 1, #options)])
				paint()
			end)
		end
		arrow("<", 0, -1)
		arrow(">", 1, 1)
		paint()
	end

	local function openSettings()
		local p = newPanel("settings", "Settings", 245)
		if not p then return end
		p:FindFirstChildOfClass("UIListLayout").Padding = UDim.new(0, 5)
		local after = 0
		stepRow(p, "Move step", { 0.1, 0.25, 0.5, 1, 2.5, 5 }, function() return gizmo.cfg.Move.Increment end, function(o) gizmo.setStep("Move", o) end, after + 1)
		stepRow(p, "Rotate step", { 1, 5, 15, 45, 90 }, function() return gizmo.cfg.Rotate.Increment end, function(o) gizmo.setStep("Rotate", o) end, after + 2)
		-- fit the screen
		task.spawn(function()
			game:GetService("RunService").Heartbeat:Wait()
			if not p.Parent then return end
			local sc = p:FindFirstChild("Fit")
			local room = workspace.CurrentCamera.ViewportSize.Y - 40
			sc.Scale = math.min(sc.Scale, room / math.max(1, p.AbsoluteSize.Y / sc.Scale))
		end)
	end

	-- buttons
	local btns = {}
	-- icons are gray; the selected one is white
	local SELECT, MUTED = Color3.new(1, 1, 1), Color3.new(1, 1, 1)
	refresh = function()
		for _, b in ipairs(btns) do
			if b.active and b.tint then
				local on = b.active()
				local props = on and { [b.prop] = SELECT } or { [b.prop] = MUTED }
				tween(b.tint, 0.15, props)
				tween(b.frame, 0.15, { BackgroundTransparency = on and 0 or 1 })
			end
		end
	end

	local acts = {}
	local count = 0
	local function add(name, text, action, active, id, parent)
		local b = Instance.new("TextButton")
		count += 1
		b.LayoutOrder = count
		b.Text = ""
		b.AutoButtonColor = false
		b.BackgroundColor3 = Color3.fromRGB(75, 75, 75)
		b.BackgroundTransparency = 1
		b.BorderSizePixel = 0
		b.Parent = parent or row
		Instance.new("UICorner", b).CornerRadius = UDim.new(0, 3)
		if id and st.keys[id] then
			local hk = label(b, st.keys[id], 9)
			hk.Font = Enum.Font.Gotham
			hk.AnchorPoint = Vector2.new(0, 0)
			hk.Position = UDim2.fromOffset(3, 3)
			hk.Size = UDim2.fromOffset(12, 10)
			hk.TextXAlignment = Enum.TextXAlignment.Left
			hk.TextYAlignment = Enum.TextYAlignment.Top
			hk.ZIndex = 3
			hotLabels[id] = hk
		end
		local tintObj, tintProp
		local img = icon(name)
		if img then
			local i = Instance.new("ImageLabel")
			i.AnchorPoint = Vector2.new(0.5, 0.5)
			i.Position = UDim2.fromScale(0.5, 0.5)
			i.Size = UDim2.fromOffset(SIZE[name] or 28, SIZE[name] or 28)
			i.BackgroundTransparency = 1
			i.Image = img
			i.ImageColor3 = MUTED
			i.Parent = b
			tintObj, tintProp = i, "ImageColor3"
		else
			local t = label(b, text, 10)
			t.Size = UDim2.fromScale(1, 1)
			t.TextWrapped = true
			tintObj, tintProp = t, "TextColor3"
		end
		press(b)
		hoverTip(b, text, tintObj)
		local rec = { frame = b, active = active, tint = tintObj, prop = tintProp }
		table.insert(btns, rec)
		local function run()
			if name ~= "folder-open" and name ~= "paintbrush" and name ~= "settings" then closePanel() end
			if name ~= "folder-open" and name ~= "paintbrush" and name ~= "settings" then say2(text, b) end
			action(rec)
			refresh()
		end
		b.Activated:Connect(run)
		if id then acts[id] = run end
		return rec
	end

		add("folder-open", "Wire Art File", function() openFiles() end, function() return panelName == "file" end, "files")
	add("paintbrush", "Wire Type", function() openTypes() end, function() return panelName == "type" end, "types")
	add("grid-3x3", "Plot grid", function()
		gizmo.gridOn = not gizmo.gridOn
		gridSet(gizmo.gridOn)
	end, function() return gizmo.gridOn end, "grid")
	add("move", "Move", function() if gizmo.tool == "Move" then gizmo.setTool(nil) else gizmo.setTool("Move") end end, function() return gizmo.tool == "Move" end, "move")
	add("rotate-3d", "Rotate", function() if gizmo.tool == "Rotate" then gizmo.setTool(nil) else gizmo.setTool("Rotate") end end, function() return gizmo.tool == "Rotate" end, "rotate")
	add("rotate-cw", "Quick rotate", function() gizmo.quickRotate("Y") end, nil, "quick")
	add("lock", "Lock", function() gizmo.setLocked(not gizmo.locked) end, function() return gizmo.locked end, "lock")
	-- PC only
	local UIS = game:GetService("UserInputService")
	if UIS.MouseEnabled and UIS.KeyboardEnabled then
		add("axis-3d", "Handles", function() gizmo.setHandles(not gizmo.handlesOn) end, function() return gizmo.handlesOn and not gizmo.follow end, "handles")
		add("mouse-pointer-2", "Follow cursor", function() gizmo.setFollow(not gizmo.follow) end, function() return gizmo.follow end, "follow")
	end
	add("settings", "Settings", function() openSettings() end, function() return panelName == "settings" end, "settings")

	add("hammer", "Build", function()
		if not st.sections then say2("Pick a wire art file first") return end
		buildArt()
	end, nil, "build")

	-- undo and close sit in the lower pane
	add("undo", "Undo", function()
		if not gizmo.undo() then say2("Nothing to undo") end
	end, nil, "undo", lowRow)
	add("redo", "Redo", function()
		if not gizmo.redo() then say2("Nothing to redo") end
	end, nil, "redo", lowRow)
	add("x", "Close", function() exitMode() end, nil, "close", lowRow)

	refresh()

	-- keybinds
	acts.tilt = function() gizmo.quickRotate("X") end
	acts.up = function() gizmo.nudgeY(1) end
	acts.down = function() gizmo.nudgeY(-1) end
	local keyConn = game:GetService("UserInputService").InputBegan:Connect(function(input, gpe)
		if input.UserInputType ~= Enum.UserInputType.Keyboard or not modeOpen then return end
		local key = input.KeyCode.Name
		if gpe then return end
		for id, kc in pairs(st.keys) do
			if kc == key and acts[id] then acts[id]() return end
		end
	end)
	gui.Destroying:Connect(function() keyConn:Disconnect() end)

	-- size the dock and fit short screens
	local mainRows = math.ceil((count - 3) / 2)
	local height = mainRows * 35 + 1 + 70 + 1 + 32
	bar.Size = UDim2.fromOffset(70, height)
	row.Size = UDim2.fromOffset(70, mainRows * 35)
	lowRow.Size = UDim2.fromOffset(70, 70)
	local scale = Instance.new("UIScale", bar)
	local function fit()
		local cam = workspace.CurrentCamera
		scale.Scale = math.min(1, (cam.ViewportSize.Y - 24) / height)
	end
	fit()
	bar.Position = UDim2.new(1, 90, 0.5, 0)
	tween(bar, 0.3, { Position = UDim2.new(1, -14, 0.5, 0) })
	if workspace.CurrentCamera then
		workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fit)
	end

end

local uiWasOpen = true

local function enterMode()
	if modeOpen then return end
	modeOpen = true
	uiWasOpen = ui.mainframe.Visible
	ui.mainframe.Visible = false
	gizmo.gridOn = true
	buildBar()
	gizmo.gridOn = gridSet(true)
	startPreview()
end

exitMode = function()
	if not modeOpen then return end
	modeOpen = false
	ui.mainframe.Visible = uiWasOpen
	gizmoSet(false)
	gizmo.gridOn = false
	gridSet(false)
	gridShift(nil)
	clearPreview()
	st.plotOwner = nil
	local g = modeBar
	modeBar = nil
	if g then
		local f = g:FindFirstChildOfClass("Frame")
		if f then tween(f, 0.2, { Position = UDim2.new(1, 90, 0.5, 0) }) end
		task.delay(0.25, function() g:Destroy() end)
	end
end

local tab = ui.category("Wire Art")
local main = tab.section("Wire Art")
main.button("Wire Art Mode", function()
	if modeOpen then exitMode() else enterMode() end
end, true)

ui.notify("Wire Art", "Wire Art loaded", 4)
