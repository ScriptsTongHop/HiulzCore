-- HiulzHub Loader
-- File này đặt tại 2 link cũ (OfficialDev.lua và 67hub.vn.lua), người dùng không phải đổi gì.
-- Nó chỉ tải code thật (Core) từ 2 link Core bên dưới. Link khác sẽ không được chạy.

local OFFICIAL = {
	"https://raw.githubusercontent.com/ScriptsTongHop/HiulzHub/refs/heads/main/HiulzCore.lua",
	"https://raw.githubusercontent.com/67HubDev/all/refs/heads/main/HiulzCore.lua",
}

-- PHẢI GIỐNG HỆT SECRET trong OfficialDev.lua (đoạn GATE ở đầu file)
local SECRET = "a13ddc0a" .. "0ccd1c09" .. "0b81d361"

local function notify(text)
	pcall(function()
		game:GetService("StarterGui"):SetCore("SendNotification", {
			Title = "HiulzHub",
			Text = text,
			Duration = 6,
		})
	end)
end

local function xor32(x, y)
	local r, m = 0, 1
	for _ = 1, 32 do
		local p, q = x % 2, y % 2
		if p ~= q then r = r + m end
		x, y, m = (x - p) / 2, (y - q) / 2, m * 2
	end
	return r
end
local bxor = (bit32 and bit32.bxor) or xor32

local function sign(s)
	s = SECRET .. s .. SECRET
	local M = 4294967296
	local a, b = 5381, 52711
	for i = 1, #s do
		local c = s:byte(i)
		a = bxor((a * 33) % M, c)
		b = bxor((b * 131 + i) % M, c)
	end
	a = bxor(a, (b * 7) % M)
	return string.format("%08x%08x", a, b)
end

local function fetch(url)
	local ok, body = pcall(function()
		return game:HttpGet(url)
	end)
	if ok and type(body) == "string" and #body > 1000 and body:sub(1, 3) ~= "404" and not body:find("^%s*<") then
		return body
	end
	return nil
end

-- ===== CẢNH BÁO LỪA ĐẢO (key giả / bán key) =====
local DISCORD = "discord.gg/UcFrgBPZbZ"
local ALWAYS_NOTICE = true -- true: luôn hiện 1 dòng nhắc nhở nhỏ khi chạy; false: chỉ cảnh báo khi phát hiện dấu hiệu

local WARN_TEXT = "CẢNH BÁO: Có dấu hiệu bạn đang mở HiulzHub qua bản bên thứ ba có hỏi KEY / link rút gọn. "
	.. "HiulzHub chính thức MIỄN PHÍ, KHÔNG cần key. Nếu bạn đã nhập key hoặc trả tiền, bạn đang bị lừa. "
	.. "Hỗ trợ: " .. DISCORD

local KEY_PHRASES = {
	"get key", "getkey", "check key", "checkkey", "verify key", "submit key", "paste key",
	"enter key", "enter your key", "input key", "your key", "key here", "key system",
	"nhap key", "nhập key", "lay key", "lấy key", "mua key", "buy key",
	"linkvertise", "lootlabs", "work.ink", "key expired", "invalid key",
}

local function guiRoots()
	local roots = {}
	pcall(function()
		if gethui then
			local h = gethui()
			if h then roots[#roots + 1] = h end
		end
	end)
	pcall(function()
		roots[#roots + 1] = game:GetService("CoreGui")
	end)
	pcall(function()
		local lp = game:GetService("Players").LocalPlayer
		local pg = lp and lp:FindFirstChildOfClass("PlayerGui")
		if pg then roots[#roots + 1] = pg end
	end)
	return roots
end

-- Quét giao diện đang hiện: có ô/nút "nhập key", "get key", link kiếm key... thì coi là đáng ngờ
local function looksLikeKeyGui()
	for _, root in ipairs(guiRoots()) do
		local ok, found = pcall(function()
			for _, d in ipairs(root:GetDescendants()) do
				local txt
				if d:IsA("TextBox") then
					txt = (d.PlaceholderText or "") .. " " .. (d.Text or "")
				elseif d:IsA("TextButton") or d:IsA("TextLabel") then
					txt = d.Text or ""
				end
				if txt and txt ~= "" then
					txt = string.lower(txt)
					for _, p in ipairs(KEY_PHRASES) do
						if txt:find(p, 1, true) then return true end
					end
				end
			end
			return false
		end)
		if ok and found then return true end
	end
	return false
end

local function showWarning(msg)
	warn("[HiulzHub] " .. msg)
	pcall(function()
		local sg = Instance.new("ScreenGui")
		sg.Name = "HiulzNotice"
		sg.ResetOnSpawn = false
		sg.DisplayOrder = 999999

		local f = Instance.new("Frame")
		f.AnchorPoint = Vector2.new(0.5, 0)
		f.Position = UDim2.new(0.5, 0, 0, 12)
		f.Size = UDim2.new(0, 480, 0, 120)
		f.BackgroundColor3 = Color3.fromRGB(120, 20, 20)
		f.BorderSizePixel = 0
		f.Parent = sg

		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, 10)
		c.Parent = f

		local l = Instance.new("TextLabel")
		l.BackgroundTransparency = 1
		l.Position = UDim2.new(0, 12, 0, 8)
		l.Size = UDim2.new(1, -24, 1, -16)
		l.TextWrapped = true
		l.TextXAlignment = Enum.TextXAlignment.Left
		l.TextYAlignment = Enum.TextYAlignment.Top
		l.TextColor3 = Color3.new(1, 1, 1)
		l.Font = Enum.Font.GothamBold
		l.TextSize = 15
		l.Text = msg
		l.Parent = f

		for _, root in ipairs(guiRoots()) do
			local ok = pcall(function() sg.Parent = root end)
			if ok and sg.Parent then break end
		end
		task.delay(15, function() pcall(function() sg:Destroy() end) end)
	end)
end

do
	local suspicious = false
	pcall(function() suspicious = looksLikeKeyGui() end)
	if suspicious then
		showWarning(WARN_TEXT)
	elseif ALWAYS_NOTICE then
		notify("HiulzHub miễn phí, không cần key. Bị đòi key/tiền = lừa đảo. " .. DISCORD)
	end
end
-- ===== HẾT CẢNH BÁO =====

if type(loadstring) ~= "function" then
	notify("Executor không hỗ trợ loadstring.")
	return
end

local code, src
for _, url in ipairs(OFFICIAL) do
	local body = fetch(url)
	if body then
		code, src = body, url
		break
	end
end

if not code then
	notify("Không tải được script. Kiểm tra mạng rồi thử lại.")
	return
end

local chunk, err = loadstring(code, "=HiulzHub")
if not chunk then
	notify("Script lỗi khi nạp, báo admin.")
	warn("[HiulzHub] " .. tostring(err))
	return
end

local ts, nonce = tostring(os.time()), tostring(math.random(100000, 999999))
local boot = { url = src, ts = ts, nonce = nonce }
boot.sig = sign(src .. "|" .. ts .. "|" .. nonce)

-- Gửi "vé" cho script chính qua tham số (không đặt vào _G/getgenv để người khác khó đọc/giả)
chunk(boot)
