-- Damon GUI | Built on Arcane UI Library by 192.0.0.2
local Players = game:GetService("Players")

Arcane = {}
drawings = {}
local tabs = {}
ActiveKeybinds = {}
ActiveNotifications = {}
local OpenDropdown = nil

local themes = {
    Damon = {
        Background = Color3.fromRGB(13, 13, 13),
        Section    = Color3.fromRGB(20, 20, 20),
        Accent     = Color3.fromRGB(180, 20, 35),
        Outline    = Color3.fromRGB(80, 10, 18),
        Text       = Color3.fromRGB(230, 230, 230),
        TextDark   = Color3.fromRGB(120, 120, 120),
        Button     = Color3.fromRGB(28, 28, 28)
    }
}

local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

local function lerp(a, b, t)
    if not a or not b or not t then return 0 end
    return a * (1 - t) + b * t
end
local function clamp(x, a, b)
    if x > b then return b elseif x < a then return a else return x end
end
local function lerpColor(c1, c2, t)
    return Color3.new(lerp(c1.R,c2.R,t), lerp(c1.G,c2.G,t), lerp(c1.B,c2.B,t))
end
local function Insert(t, v) table.insert(t, v) end

local function Draw(t, props)
    local o = Drawing.new(t)
    for k, v in pairs(props) do o[k] = v end
    Insert(drawings, o)
    return o
end

local function createGlow(obj, size, pos, corner, spread, color)
    local layers = {}
    for i = 1, spread do
        local glow = Drawing.new("Square")
        glow.Visible = obj.Visible
        glow.Filled = false
        glow.Thickness = 1.5
        glow.Transparency = 0.2 * (1 - (i / spread))
        glow.Color = color
        glow.Size = size + Vector2.new(i * 4, i * 4)
        glow.Position = pos - Vector2.new(i * 2, i * 2)
        glow.Corner = corner + i
        layers[i] = glow
        Insert(drawings, glow)
    end
    return layers
end

local function getMousePos() return Vector2.new(Mouse.X, Mouse.Y) end
local function isMouseOver(pos, size)
    local m = getMousePos()
    return m.X >= pos.X and m.X <= pos.X + size.X
        and m.Y >= pos.Y and m.Y <= pos.Y + size.Y
end

local KeyCodeNames = {
    ["None"]=0,["Enter"]=0x0D,["Space"]=0x20,["Backspace"]=0x08,
    ["0"]=0x30,["1"]=0x31,["2"]=0x32,["3"]=0x33,["4"]=0x34,
    ["5"]=0x35,["6"]=0x36,["7"]=0x37,["8"]=0x38,["9"]=0x39,
    ["A"]=0x41,["B"]=0x42,["C"]=0x43,["D"]=0x44,["E"]=0x45,
    ["F"]=0x46,["G"]=0x47,["H"]=0x48,["I"]=0x49,["J"]=0x4A,
    ["K"]=0x4B,["L"]=0x4C,["M"]=0x4D,["N"]=0x4E,["O"]=0x4F,
    ["P"]=0x50,["Q"]=0x51,["R"]=0x52,["S"]=0x53,["T"]=0x54,
    ["U"]=0x55,["V"]=0x56,["W"]=0x57,["X"]=0x58,["Y"]=0x59,["Z"]=0x5A,
    ["Insert"]=0x2D,["Delete"]=0x2E,["Home"]=0x24,["End"]=0x23,["PageUp"]=0x21,["PageDown"]=0x22,
    ["F1"]=0x70,["F2"]=0x71,["F3"]=0x72,["F4"]=0x73,["F5"]=0x74,
    ["F6"]=0x75,["F7"]=0x76,["F8"]=0x77,["F9"]=0x78,["F10"]=0x79,["F11"]=0x7A,["F12"]=0x7B
}
local ReverseKeyCodeNames = {}
for k, v in pairs(KeyCodeNames) do ReverseKeyCodeNames[v] = k end
local function GetKeyName(kc) return ReverseKeyCodeNames[kc] or "Key:"..tostring(kc) end

-- ═══════════════════════════════════
--        LOADING SCREEN
-- ═══════════════════════════════════
local SW = workspace.CurrentCamera.ViewportSize.X
local SH = workspace.CurrentCamera.ViewportSize.Y
local lObjs = {}
local function ld(t,p)
    local o = Drawing.new(t)  -- intentionally NOT added to drawings table
    for k,v in pairs(p) do o[k]=v end
    table.insert(lObjs,o)
    return o
end

ld("Square",{Filled=true,Color=Color3.fromRGB(0,0,0),Size=Vector2.new(SW,SH),Position=Vector2.new(0,0),ZIndex=500,Visible=true})
ld("Square",{Filled=true,Color=Color3.fromRGB(13,13,13),Size=Vector2.new(280,110),Position=Vector2.new(SW/2-140,SH/2-55),Corner=12,ZIndex=501,Visible=true})
ld("Square",{Filled=false,Color=Color3.fromRGB(180, 20, 35),Size=Vector2.new(280,110),Position=Vector2.new(SW/2-140,SH/2-55),Corner=12,Thickness=1,ZIndex=502,Visible=true})
ld("Square",{Filled=true,Color=Color3.fromRGB(180, 20, 35),Size=Vector2.new(280,2),Position=Vector2.new(SW/2-140,SH/2+53),ZIndex=502,Visible=true})
ld("Text",{Text="DAMON",Size=22,Color=Color3.fromRGB(180, 20, 35),Font=2,Position=Vector2.new(SW/2-32,SH/2-40),ZIndex=503,Visible=true})
local lSub = ld("Text",{Text="Loading...",Size=13,Color=Color3.fromRGB(120,120,120),Font=2,Position=Vector2.new(SW/2-32,SH/2-14),ZIndex=503,Visible=true})
ld("Square",{Filled=true,Color=Color3.fromRGB(30,30,30),Size=Vector2.new(200,5),Position=Vector2.new(SW/2-100,SH/2+14),Corner=3,ZIndex=503,Visible=true})
local lBar = ld("Square",{Filled=true,Color=Color3.fromRGB(180, 20, 35),Size=Vector2.new(0,5),Position=Vector2.new(SW/2-100,SH/2+14),Corner=3,ZIndex=504,Visible=true})
local lPct = ld("Text",{Text="0%",Size=11,Color=Color3.fromRGB(80,80,80),Font=2,Position=Vector2.new(SW/2-6,SH/2+24),ZIndex=504,Visible=true})

local lMsgs = {"Loading...","Preparing modules...","Building UI...","Almost ready...","Done!"}
spawn(function()
    for i=1,100 do
        wait(0.016)
        lBar.Size = Vector2.new(i*2,5); lPct.Text = i.."%"
        if i==20 then lSub.Text=lMsgs[2] elseif i==50 then lSub.Text=lMsgs[3]
        elseif i==80 then lSub.Text=lMsgs[4] elseif i==100 then lSub.Text=lMsgs[5] end
    end
    wait(0.4)
    for _,v in ipairs(lObjs) do v:Remove() end
    lObjs = {}
    -- also remove them from drawings table so Move() never touches them
    for i = #drawings, 1, -1 do
        if not drawings[i].Visible and drawings[i].Position then
            -- already removed above, just clean the reference
        end
    end
end)
wait(2.4)

-- ═══════════════════════════════════
--        ARCANE CORE
-- ═══════════════════════════════════
function Arcane:CreateWindow(Title, Size, ThemeName)
    local theme = themes[ThemeName] or themes.Damon
    local windowSize = Size or Vector2.new(650, 450)
    local screenPos = Vector2.new(
        math.floor(SW/2 - windowSize.X/2),
        math.floor(SH/2 - windowSize.Y/2)
    )
    local windowDrawingsStart = #drawings + 1

    local main     = Draw("Square",{Filled=true,Color=theme.Background,Size=windowSize,Position=screenPos,Corner=12,Visible=true,ZIndex=1})
    local sidebar  = Draw("Square",{Filled=true,Color=Color3.fromRGB(10,10,10),Size=Vector2.new(150,windowSize.Y),Position=screenPos,Corner=12,Visible=true,ZIndex=2})
    -- square off the right side of sidebar so it doesn't look rounded into content
    Draw("Square",{Filled=true,Color=Color3.fromRGB(10,10,10),Size=Vector2.new(12,windowSize.Y),Position=screenPos+Vector2.new(138,0),Visible=true,ZIndex=2})
    -- accent line under topbar
    Draw("Square",{Filled=true,Color=theme.Accent,Size=Vector2.new(windowSize.X,2),Position=screenPos+Vector2.new(0,50),Visible=true,ZIndex=4})
    -- sidebar right border
    Draw("Square",{Filled=true,Color=theme.Outline,Size=Vector2.new(1,windowSize.Y),Position=screenPos+Vector2.new(150,0),Visible=true,ZIndex=3})

    local logo     = Draw("Text",{Text=Title or "Damon",Size=20,Color=theme.Accent,Position=screenPos+Vector2.new(20,15),Font=2,Visible=true,ZIndex=3})
    Draw("Text",{Text="v1.0",Size=11,Color=theme.TextDark,Position=screenPos+Vector2.new(88,21),Font=2,Visible=true,ZIndex=3})

    local globalSelector = Draw("Square",{Filled=true,Color=theme.Accent,Size=Vector2.new(3,18),Position=screenPos+Vector2.new(0,76),Visible=true,ZIndex=5})

    local window = {
        Main=main, Sidebar=sidebar, Logo=logo, GlobalSelector=globalSelector,
        Pos=screenPos, Size=windowSize, Theme=theme, Sections={}, CurrentTab="",
        SidebarItems={}, SidebarLayoutY=70, SidebarPadding=6,
        TargetSelectorY=70, CurrentSelectorY=70, TabSections={}
    }

    window.Glow = createGlow(main, windowSize, screenPos, 12, 10, theme.Accent)
    Arcane.IsOpen = true

    function window:SetVisible(state)
        Arcane.IsOpen = state
        -- hide or show every window drawing
        for _, v in ipairs(drawings) do
            if v then v.Visible = state end
        end
        if state then
            -- re-show only what belongs to current tab
            self:UpdateVisibility()
        end
    end

    function window:Move(delta)
        self.Pos = self.Pos + delta
        -- only move window drawings, not loading screen ones
        for i = windowDrawingsStart, #drawings do
            local v = drawings[i]
            if v and v.Position then v.Position = v.Position + delta end
        end
        -- THE FIX: update tab.Position so hit detection moves with the window
        for _, tab in ipairs(tabs) do
            tab.Position = tab.Position + delta
        end
        self:RelayoutTab(self.CurrentTab)
    end

    function window:CreateTab(Name)
        local height = 30
        local y = self.SidebarLayoutY
        self.SidebarLayoutY = self.SidebarLayoutY + height + self.SidebarPadding
        local pos = self.Pos + Vector2.new(0, y)
        local text = Draw("Text",{Text=Name,Size=14,Color=theme.TextDark,Position=pos+Vector2.new(35,6),Font=2,Visible=true,ZIndex=4})
        local tab = {Name=Name, Position=pos, Size=Vector2.new(150,height), Text=text, RelativeY=y+6}
        -- _Move not needed anymore since Move() updates tab.Position directly
        function tab:_Move(d)
            self.Position = self.Position + d
            self.Text.Position = self.Text.Position + d
        end
        Insert(self.SidebarItems, tab)
        Insert(tabs, tab)
        if self.CurrentTab == "" then
            self.CurrentTab = Name
            text.Color = theme.Text
            self.TargetSelectorY = tab.RelativeY
            self.CurrentSelectorY = tab.RelativeY
        end
        return tab
    end

    function window:UpdateVisibility()
        for _, s in ipairs(self.Sections) do
            local isVisible = (s.Tab == self.CurrentTab) and Arcane.IsOpen
            s.Frame.Visible = isVisible
            s.Title.Visible = isVisible
            for _, item in ipairs(s.ContentDrawings) do
                if item.Type == "PickerPart" or item.Type == "DropdownPart" then
                    item.Obj.Visible = false
                else
                    item.Obj.Visible = isVisible
                end
            end
        end
        OpenDropdown = nil
        self:RelayoutTab(self.CurrentTab)
    end

    function window:CreateSection(Name, TabName)
        local section = {Frame=nil,Title=nil,Tab=TabName,Name=Name,ContentDrawings={},InternalY=5,Width=200}
        section.Frame = Draw("Square",{Filled=true,Color=theme.Section,Size=Vector2.new(200,25),Corner=8,Visible=(TabName==self.CurrentTab),ZIndex=10})
        section.Title = Draw("Text",{Text=Name,Size=14,Color=theme.TextDark,Font=2,Visible=(TabName==self.CurrentTab),ZIndex=11})

        function section:AddLabel(text)
            local label = Draw("Text",{Text=text,Size=14,Color=theme.Text,Font=2,Visible=self.Frame.Visible,ZIndex=12})
            Insert(self.ContentDrawings,{Obj=label,Type="Label",Height=18})
            self.InternalY = self.InternalY + 18
            window:RelayoutTab(self.Tab)
            return label
        end

        function section:AddToggle(text, default, callback)
            local toggle = {Value=default or false, Callback=callback or function() end}
            local boxFrame = Draw("Square",{Filled=true,Color=theme.Button,Size=Vector2.new(22,22),Corner=4,Visible=self.Frame.Visible,ZIndex=12})
            local check    = Draw("Square",{Filled=true,Color=theme.Accent,Size=Vector2.new(12,12),Corner=2,Visible=false,ZIndex=13})
            local label    = Draw("Text",{Text=text,Size=14,Color=theme.Text,Font=2,Visible=self.Frame.Visible,ZIndex=12})
            Insert(self.ContentDrawings,{Obj=label,Type="Label",Height=24})
            Insert(self.ContentDrawings,{Obj=boxFrame,Type="ToggleFrame",Height=0})
            Insert(self.ContentDrawings,{Obj=check,Type="Ignore"})

            function toggle:SetValue(val)
                self.Value = val
                check.Visible = self.Value and section.Frame.Visible and Arcane.IsOpen
                check.Position = boxFrame.Position + Vector2.new(5,5)
                self.Callback(self.Value)
            end
            function toggle:GetValue() return self.Value end

            spawn(function()
                local wasDown = false
                while true do
                    if section.Frame.Visible and window.CurrentTab==section.Tab and Arcane.IsOpen then
                        local over = isMouseOver(boxFrame.Position, boxFrame.Size)
                        local down = ismouse1pressed()
                        if not OpenDropdown and over and down and not wasDown then
                            toggle:SetValue(not toggle.Value)
                            wait(0.1)
                        end
                        wasDown = down
                        check.Visible = toggle.Value and section.Frame.Visible and Arcane.IsOpen
                        check.Position = boxFrame.Position + Vector2.new(5,5)
                    else
                        check.Visible = false
                    end
                    wait()
                end
            end)
            toggle:SetValue(toggle.Value)
            section.InternalY = section.InternalY + 24
            window:RelayoutTab(section.Tab)
            return toggle
        end

        function section:AddButton(text, callback)
            local btnFrame = Draw("Square",{Filled=true,Color=theme.Button,Size=Vector2.new(self.Width-20,22),Corner=4,Visible=self.Frame.Visible,ZIndex=12})
            local btnText  = Draw("Text",{Text=text,Size=14,Color=theme.Text,Center=true,Font=2,Visible=self.Frame.Visible,ZIndex=13})
            Insert(self.ContentDrawings,{Obj=btnFrame,Type="ButtonFrame",Height=26})
            Insert(self.ContentDrawings,{Obj=btnText,Type="ButtonText",Center=true})
            spawn(function()
                local wasDown = false
                while true do
                    if section.Frame.Visible and window.CurrentTab==section.Tab and Arcane.IsOpen then
                        local over = isMouseOver(btnFrame.Position, btnFrame.Size)
                        local down = ismouse1pressed()
                        if not OpenDropdown and over then
                            btnFrame.Color = lerpColor(theme.Button, theme.Accent, 0.2)
                            if down and not wasDown then callback(); btnFrame.Color=theme.Accent; wait(0.1) end
                        else btnFrame.Color=theme.Button end
                        wasDown = down
                    end
                    wait()
                end
            end)
            section.InternalY = section.InternalY + 26
            window:RelayoutTab(section.Tab)
            return {Frame=btnFrame, Text=btnText}
        end

        function section:AddSlider(text, options)
            local slider = {Value=options.Default or 0,Min=options.Min or 0,Max=options.Max or 100,Callback=options.Callback or function() end}
            local label     = Draw("Text",{Text=text,Size=14,Color=theme.Text,Font=2,Visible=self.Frame.Visible,ZIndex=12})
            local backFrame = Draw("Square",{Filled=true,Color=theme.Button,Size=Vector2.new(self.Width-20,16),Corner=4,Visible=self.Frame.Visible,ZIndex=12})
            local fillFrame = Draw("Square",{Filled=true,Color=theme.Accent,Size=Vector2.new(0,16),Corner=4,Visible=self.Frame.Visible,ZIndex=13})
            local valueText = Draw("Text",{Text=tostring(slider.Value),Size=14,Color=theme.Text,Center=true,Font=2,Visible=self.Frame.Visible,ZIndex=14})
            Insert(self.ContentDrawings,{Obj=label,Type="Label",Height=18})
            Insert(self.ContentDrawings,{Obj=backFrame,Type="SliderFrame",Height=20})
            Insert(self.ContentDrawings,{Obj=fillFrame,Type="Ignore"})
            Insert(self.ContentDrawings,{Obj=valueText,Type="Ignore"})

            function slider:SetValue(val)
                self.Value = math.clamp(val, self.Min, self.Max)
                local pct = (self.Value-self.Min)/(self.Max-self.Min)
                fillFrame.Size = Vector2.new(backFrame.Size.X*pct, backFrame.Size.Y)
                valueText.Text = tostring(self.Value)
                self.Callback(self.Value)
            end
            function slider:GetValue() return self.Value end

            spawn(function()
                local dragging = false
                while true do
                    if section.Frame.Visible and window.CurrentTab==section.Tab and Arcane.IsOpen then
                        local down = ismouse1pressed()
                        if not OpenDropdown and isMouseOver(backFrame.Position,backFrame.Size) and down then dragging=true end
                        if not down then dragging=false end
                        if dragging then
                            local pct = math.clamp((getMousePos().X-backFrame.Position.X)/backFrame.Size.X,0,1)
                            slider:SetValue(math.floor(slider.Min+(slider.Max-slider.Min)*pct))
                        end
                        fillFrame.Position = backFrame.Position
                        fillFrame.Visible = section.Frame.Visible and Arcane.IsOpen
                        valueText.Position = backFrame.Position+Vector2.new(backFrame.Size.X/2,backFrame.Size.Y/2)
                        valueText.Visible = section.Frame.Visible and Arcane.IsOpen
                    else fillFrame.Visible=false; valueText.Visible=false end
                    wait()
                end
            end)
            slider:SetValue(slider.Value)
            section.InternalY = section.InternalY + 38
            window:RelayoutTab(section.Tab)
            return slider
        end

        function section:AddKeybind(text, defaultKeyName, callback, isMenuKey)
            local kb = {Key=KeyCodeNames[defaultKeyName] or 0x70,Mode="Hold",Binding=false,Active=false,Callback=callback or function() end}
            local label    = Draw("Text",{Text=text,Size=14,Color=theme.Text,Font=2,Visible=self.Frame.Visible,ZIndex=12})
            local btnFrame = Draw("Square",{Filled=true,Color=theme.Button,Size=Vector2.new(60,18),Corner=4,Visible=self.Frame.Visible,ZIndex=12})
            local btnText  = Draw("Text",{Text="["..GetKeyName(kb.Key).."]",Size=13,Color=theme.Text,Center=true,Font=2,Visible=self.Frame.Visible,ZIndex=13})
            Insert(self.ContentDrawings,{Obj=label,Type="Label",Height=22})
            Insert(self.ContentDrawings,{Obj=btnFrame,Type="KeybindFrame",Height=0})
            Insert(self.ContentDrawings,{Obj=btnText,Type="KeybindText",Center=true})

            function kb:SetValue(k) self.Key=k; btnText.Text="["..GetKeyName(self.Key).."]" end
            function kb:GetValue() return self.Key end

            spawn(function()
                local wasPressed = {}
                while true do
                    for name, kc in pairs(KeyCodeNames) do
                        local down = iskeypressed(kc)
                        if down and not wasPressed[kc] then
                            if kb.Binding then
                                if kc ~= 0x01 then kb:SetValue(kc); kb.Binding=false; btnFrame.Color=theme.Button end
                            elseif kc==kb.Key then
                                if isMenuKey then kb.Callback()
                                elseif kb.Mode=="Hold" then kb.Active=true; kb.Callback(true)
                                elseif kb.Mode=="Toggle" then kb.Active=not kb.Active; kb.Callback(kb.Active) end
                            end
                        elseif not down and wasPressed[kc] then
                            if not isMenuKey and kc==kb.Key and kb.Mode=="Hold" then kb.Active=false; kb.Callback(false) end
                        end
                        wasPressed[kc] = down
                    end
                    wait()
                end
            end)
            spawn(function()
                local wasM1 = false
                while true do
                    if section.Frame.Visible and window.CurrentTab==section.Tab and Arcane.IsOpen then
                        local m1 = ismouse1pressed()
                        if not OpenDropdown and isMouseOver(btnFrame.Position,btnFrame.Size) and m1 and not wasM1 then
                            kb.Binding=true; btnText.Text="[ ... ]"; btnFrame.Color=theme.Accent
                        end
                        wasM1 = m1
                    end
                    wait()
                end
            end)
            section.InternalY = section.InternalY + 22
            window:RelayoutTab(section.Tab)
            return kb
        end

        Insert(self.Sections, section)
        return section
    end

    function window:RelayoutTab(TabName)
        local startX, startY, padding = 170, 80, 15
        local curX, curY, maxH = startX, startY, 0

        for _, s in ipairs(self.Sections) do
            if s.Tab == TabName then
                if curX + s.Width > self.Size.X - 20 then
                    curX = startX; curY = curY + maxH + 30; maxH = 0
                end
                s.Frame.Position = self.Pos + Vector2.new(curX, curY)
                s.Title.Position = s.Frame.Position + Vector2.new(5, -18)

                local lY = 5
                local lastLabelPos, lastSquarePos, lastSquareSize = nil, nil, nil

                for _, item in ipairs(s.ContentDrawings) do
                    local d = item.Obj
                    if item.Type=="ButtonFrame" or item.Type=="SliderFrame" then
                        d.Position = s.Frame.Position + Vector2.new(10, lY)
                        lastSquarePos = d.Position; lastSquareSize = d.Size
                        lY = lY + (item.Height or 26)
                    elseif item.Type=="Label" then
                        d.Position = s.Frame.Position + Vector2.new(10, lY)
                        lastLabelPos = d.Position
                        lY = lY + (item.Height or 18)
                    elseif item.Type=="ToggleFrame" then
                        if lastLabelPos then
                            d.Position = Vector2.new(s.Frame.Position.X+s.Width-d.Size.X-10, lastLabelPos.Y)
                        end
                    elseif item.Type=="ButtonText" or item.Type=="KeybindText" then
                        if item.Center and lastSquarePos then
                            d.Position = Vector2.new(lastSquarePos.X+(lastSquareSize.X/2), lastSquarePos.Y+(lastSquareSize.Y/2))
                        end
                    elseif item.Type=="KeybindFrame" then
                        if lastLabelPos then
                            d.Position = Vector2.new(s.Frame.Position.X+s.Width-d.Size.X-10, lastLabelPos.Y)
                            lastSquarePos = d.Position; lastSquareSize = d.Size
                        end
                    end
                end
                s.Frame.Size = Vector2.new(s.Width, lY+5)
                if s.Frame.Size.Y > maxH then maxH = s.Frame.Size.Y end
                curX = curX + s.Width + padding
            end
        end
    end

    -- Drag + tab switching loop
    spawn(function()
        local wasD = false
        local drag = false
        local dsm, dsp = nil, nil
        while true do
            local d  = ismouse1pressed()
            local mp = getMousePos()
            if Arcane.IsOpen then
                -- drag from topbar
                if d and not wasD and isMouseOver(window.Pos, Vector2.new(window.Size.X, 52)) then
                    drag=true; dsm=mp; dsp=window.Pos
                end
                if not d then drag=false end
                if drag then window:Move((dsp+(mp-dsm))-window.Pos) end

                -- tab clicks
                for _, tab in ipairs(tabs) do
                    if isMouseOver(tab.Position, tab.Size) then
                        if window.CurrentTab ~= tab.Name then tab.Text.Color = Color3.fromRGB(200,200,200) end
                        if d and not wasD then
                            for _, t in ipairs(tabs) do t.Text.Color = theme.TextDark end
                            tab.Text.Color = theme.Text
                            window.CurrentTab = tab.Name
                            window.TargetSelectorY = tab.RelativeY
                            window:UpdateVisibility()
                        end
                    elseif window.CurrentTab ~= tab.Name then
                        tab.Text.Color = theme.TextDark
                    end
                end
            end

            window.CurrentSelectorY = lerp(window.CurrentSelectorY, window.TargetSelectorY, 0.15)
            window.GlobalSelector.Position = Vector2.new(window.Pos.X, window.Pos.Y + window.CurrentSelectorY)
            wasD = d
            wait(0.01)
        end
    end)

    function window:Finalize()
        self.windowDrawingsEnd = #drawings
        self:UpdateVisibility()
    end

    return window
end

-- ═══════════════════════════════════
--        BUILD THE GUI
-- ═══════════════════════════════════
local win = Arcane:CreateWindow("Damon", Vector2.new(620, 440), "Damon")

win:CreateTab("ESP")
local espPlayers = win:CreateSection("Players", "ESP")
espPlayers:AddToggle("Player ESP",      false, function(v) end)
espPlayers:AddToggle("Box ESP",         false, function(v) end)
espPlayers:AddToggle("Name ESP",        false, function(v) end)
espPlayers:AddToggle("Health Bar",      false, function(v) end)
espPlayers:AddToggle("Distance",        false, function(v) end)
espPlayers:AddToggle("Tracers",         false, function(v) end)
local espWorld = win:CreateSection("World", "ESP")
espWorld:AddToggle("Dropped Items",     false, function(v) end)
espWorld:AddToggle("Vehicles",          false, function(v) end)

win:CreateTab("Aimbot")
local aimMain = win:CreateSection("Aimbot", "Aimbot")
aimMain:AddToggle("Enable Aimbot",      false, function(v) end)
aimMain:AddToggle("Visible Only",       false, function(v) end)
aimMain:AddToggle("Silent Aim",         false, function(v) end)
aimMain:AddToggle("FOV Circle",         false, function(v) end)
aimMain:AddSlider("FOV Radius", {Min=10,Max=500,Default=150,Callback=function(v) end})
local aimTarget = win:CreateSection("Target", "Aimbot")
aimTarget:AddToggle("Head",             false, function(v) end)
aimTarget:AddToggle("Nearest to Cursor",false, function(v) end)
aimTarget:AddToggle("Auto Shoot",       false, function(v) end)

win:CreateTab("Misc")
local miscPlayer = win:CreateSection("Player", "Misc")
miscPlayer:AddToggle("Speed Hack",      false, function(v) end)
miscPlayer:AddToggle("Infinite Jump",   false, function(v) end)
miscPlayer:AddToggle("No Clip",         false, function(v) end)
miscPlayer:AddToggle("Anti Ragdoll",    false, function(v) end)
miscPlayer:AddSlider("Walk Speed",{Min=16,Max=200,Default=16,Callback=function(v) end})
local miscVis = win:CreateSection("Visuals", "Misc")
miscVis:AddToggle("Fullbright",         false, function(v) end)
miscVis:AddToggle("No Fog",             false, function(v) end)

win:CreateTab("Settings")
local setUI = win:CreateSection("Interface", "Settings")
setUI:AddToggle("Show Watermark",       true,  function(v) end)
setUI:AddToggle("FPS Counter",          false, function(v) end)
setUI:AddToggle("Notifications",        true,  function(v) end)
setUI:AddKeybind("Toggle GUI", "F1", function() win:SetVisible(not Arcane.IsOpen) end, true)
setUI:AddButton("Unload", function() for _,v in ipairs(drawings) do v:Remove() end end)
local setAbout = win:CreateSection("About", "Settings")
setAbout:AddLabel("Damon GUI  v1.0")
setAbout:AddLabel("Universal Script")

win:Finalize()
