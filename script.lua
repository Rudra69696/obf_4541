loadstring("--// PREVENT DUPLICATE\
if game.CoreGui:FindFirstChild(\"INSANE_OBF\") then\
    game.CoreGui.INSANE_OBF:Destroy()\
end\
\
--// SERVICES\
local HttpService = game:GetService(\"HttpService\")\
local UIS = game:GetService(\"UserInputService\")\
local TweenService = game:GetService(\"TweenService\")\
\
local TOKEN = getgenv().GITHUB_TOKEN\
local USERNAME = getgenv().GITHUB_USER\
\
math.randomseed(tick())\
\
--------------------------------------------------\
-- BASE64\
--------------------------------------------------\
local b='ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/'\
local function base64(data)\
    return ((data:gsub('.', function(x)\
        local r,bits='',x:byte()\
        for i=8,1,-1 do\
            r=r..(bits%2^i-bits%2^(i-1)>0 and '1' or '0')\
        end\
        return r\
    end)..'0000'):gsub('%d%d%d?%d?%d?%d?', function(x)\
        if (#x < 6) then return '' end\
        local c=0\
        for i=1,6 do\
            c=c+(x:sub(i,i)=='1' and 2^(6-i) or 0)\
        end\
        return b:sub(c+1,c+1)\
    end)..({ '', '==', '=' })[#data%3+1])\
end\
\
--------------------------------------------------\
-- SIMPLE OBF\
--------------------------------------------------\
local function obfuscate(src)\
    return \"loadstring(\"..string.format(\"%q\", src)..\")()\"\
end\
\
--------------------------------------------------\
-- UPLOAD\
--------------------------------------------------\
local function upload(code)\
    local repo = \"obf_\"..math.random(1000,9999)\
\
    pcall(function()\
        HttpService:RequestAsync({\
            Url=\"https://api.github.com/user/repos\",\
            Method=\"POST\",\
            Headers={[\"Authorization\"]=\"token \"..TOKEN},\
            Body=HttpService:JSONEncode({name=repo})\
        })\
    end)\
\
    local res = HttpService:RequestAsync({\
        Url=\"https://api.github.com/repos/\"..USERNAME..\"/\"..repo..\"/contents/script.lua\",\
        Method=\"PUT\",\
        Headers={[\"Authorization\"]=\"token \"..TOKEN},\
        Body=HttpService:JSONEncode({\
            message=\"upload\",\
            content=base64(code)\
        })\
    })\
\
    local data = HttpService:JSONDecode(res.Body)\
\
    if data and data.content then\
        return data.content.download_url\
    else\
        return nil, res.Body\
    end\
end\
\
--------------------------------------------------\
-- UI\
--------------------------------------------------\
local gui = Instance.new(\"ScreenGui\")\
gui.Name = \"INSANE_OBF\"\
gui.Parent = game.CoreGui\
\
local main = Instance.new(\"Frame\", gui)\
main.Size = UDim2.new(0,340,0,260) -- 🔥 BIGGER\
main.Position = UDim2.new(0.4,0,0.3,0)\
main.BackgroundColor3 = Color3.fromRGB(18,18,25)\
Instance.new(\"UICorner\", main)\
\
-- HEADER\
local header = Instance.new(\"Frame\", main)\
header.Size = UDim2.new(1,0,0,35)\
header.BackgroundColor3 = Color3.fromRGB(120,80,255)\
Instance.new(\"UICorner\", header)\
\
local title = Instance.new(\"TextLabel\", header)\
title.Text = \"🔥 INSANE OBFUSCATOR\"\
title.Size = UDim2.new(1,-90,1,0)\
title.BackgroundTransparency = 1\
title.TextColor3 = Color3.new(1,1,1)\
title.Font = Enum.Font.GothamBold\
\
-- BUTTONS\
local function makeBtn(text,pos,color)\
    local b = Instance.new(\"TextButton\", header)\
    b.Text = text\
    b.Size = UDim2.new(0,30,1,0)\
    b.Position = pos\
    b.BackgroundColor3 = color\
    Instance.new(\"UICorner\", b)\
    return b\
end\
\
local close = makeBtn(\"X\",UDim2.new(1,-30,0,0),Color3.fromRGB(200,60,60))\
local minimize = makeBtn(\"-\",UDim2.new(1,-60,0,0),Color3.fromRGB(80,80,120))\
\
--------------------------------------------------\
-- 🔥 PERFECT DRAG (SMOOTH)\
--------------------------------------------------\
local dragging = false\
local dragStart\
local startPos\
\
header.InputBegan:Connect(function(input)\
    if input.UserInputType == Enum.UserInputType.MouseButton1 \
    or input.UserInputType == Enum.UserInputType.Touch then\
        \
        dragging = true\
        dragStart = input.Position\
        startPos = main.Position\
\
        input.Changed:Connect(function()\
            if input.UserInputState == Enum.UserInputState.End then\
                dragging = false\
            end\
        end)\
    end\
end)\
\
UIS.InputChanged:Connect(function(input)\
    if dragging and (\
        input.UserInputType == Enum.UserInputType.MouseMovement \
        or input.UserInputType == Enum.UserInputType.Touch\
    ) then\
        local delta = input.Position - dragStart\
\
        main.Position = UDim2.new(\
            startPos.X.Scale,\
            startPos.X.Offset + delta.X,\
            startPos.Y.Scale,\
            startPos.Y.Offset + delta.Y\
        )\
    end\
end)\
\
--------------------------------------------------\
-- CONTENT\
--------------------------------------------------\
local content = Instance.new(\"Frame\", main)\
content.Size = UDim2.new(1,0,1,-35)\
content.Position = UDim2.new(0,0,0,35)\
content.BackgroundTransparency = 1\
\
local box = Instance.new(\"TextBox\", content)\
box.Size = UDim2.new(1,-20,0,100) -- 🔥 BIGGER\
box.Position = UDim2.new(0,10,0,10)\
box.BackgroundColor3 = Color3.fromRGB(30,30,45)\
box.TextColor3 = Color3.new(1,1,1)\
box.MultiLine = true\
box.PlaceholderText = \"Paste script...\"\
Instance.new(\"UICorner\", box)\
\
local out = Instance.new(\"TextBox\", content)\
out.Size = UDim2.new(1,-20,0,40)\
out.Position = UDim2.new(0,10,0,120)\
out.BackgroundColor3 = Color3.fromRGB(20,20,30)\
out.TextColor3 = Color3.fromRGB(0,255,150)\
out.TextEditable = false\
Instance.new(\"UICorner\", out)\
\
local run = Instance.new(\"TextButton\", content)\
run.Size = UDim2.new(1,-20,0,35)\
run.Position = UDim2.new(0,10,0,165)\
run.Text = \"🚀 OBFUSCATE\"\
run.BackgroundColor3 = Color3.fromRGB(120,80,255)\
Instance.new(\"UICorner\", run)\
\
local copy = Instance.new(\"TextButton\", content)\
copy.Size = UDim2.new(1,-20,0,30)\
copy.Position = UDim2.new(0,10,0,205)\
copy.Text = \"📋 COPY\"\
copy.BackgroundColor3 = Color3.fromRGB(60,140,90)\
Instance.new(\"UICorner\", copy)\
\
--------------------------------------------------\
-- LOGIC\
--------------------------------------------------\
run.MouseButton1Click:Connect(function()\
    if box.Text == \"\" then return end\
\
    out.Text = \"Uploading...\"\
\
    task.spawn(function()\
        local obf = obfuscate(box.Text)\
        local link,err = upload(obf)\
\
        if link then\
            out.Text = 'loadstring(game:HttpGet(\"'..link..'\"))()'\
        else\
            out.Text = \"ERROR\"\
            warn(err)\
        end\
    end)\
end)\
\
copy.MouseButton1Click:Connect(function()\
    if setclipboard then\
        setclipboard(out.Text)\
    end\
end)\
\
close.MouseButton1Click:Connect(function()\
    gui:Destroy()\
end)\
\
--------------------------------------------------\
-- MINIMIZE\
--------------------------------------------------\
local minimized=false\
minimize.MouseButton1Click:Connect(function()\
    minimized = not minimized\
    content.Visible = not minimized\
    main:TweenSize(\
        minimized and UDim2.new(0,340,0,35) or UDim2.new(0,340,0,260),\
        \"Out\",\"Quad\",0.25,true\
    )\
end)")()