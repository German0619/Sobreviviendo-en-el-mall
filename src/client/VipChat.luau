-- VipChat (lobby y mall): etiquetas delante del nombre en el chat:
--   [VIP] dorada para los jugadores con el pase VIP (atributo Pass_VIP, PassService)
--   [Titulo] del titulo equipado (atributo Title, Config.Titles / TitleService)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextChatService = game:GetService("TextChatService")

local Lang = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared").Lang)
local Config = require(ReplicatedStorage:WaitForChild("Shared").Config)

local VipChat = {}

local TAG = '<font color="#FFC83C"><b>[VIP]</b></font> '

local function titleTag(text: string): string
	local c = Config.Titles.Color
	-- (sin < ni > en el texto: rompen el RichText)
	local safe = string.gsub(text, "[<>]", "")
	return string.format('<font color="#%02X%02X%02X"><b>[%s]</b></font> ', math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5), safe)
end

function VipChat.Start()
	TextChatService.OnIncomingMessage = function(message: TextChatMessage)
		local properties = Instance.new("TextChatMessageProperties")
		local source = message.TextSource
		local sender = source and Players:GetPlayerByUserId(source.UserId)
		if sender then
			local prefix = message.PrefixText
			local title = Lang.tr(sender:GetAttribute("Title"))
			if type(title) == "string" and title ~= "" then
				prefix = titleTag(title) .. prefix
			end
			if sender:GetAttribute("Pass_VIP") == true then
				prefix = TAG .. prefix
			end
			if prefix ~= message.PrefixText then
				properties.PrefixText = prefix
			end
		end
		return properties
	end
end

return VipChat
