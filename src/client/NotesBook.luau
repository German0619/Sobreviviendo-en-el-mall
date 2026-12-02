-- NotesBook (solo en el lobby): BESTIARIO > NOTAS. Las 12 paginas del antiguo vigilante
-- (Config.Notes) como hojitas amarillentas; las que aun no encontraste, oscuras con "???".
-- Tocar una encontrada la abre entera (client/NoteReader).
-- Las encontradas llegan en el atributo Notes del Player ("Note1,Note2", DataService).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Lang = require(Shared.Lang)
local Config = require(Shared.Config)
local NativeUI = require(script.Parent.NativeUI)
local LobbyPanels = require(script.Parent.LobbyPanels)
local NoteReader = require(script.Parent.NoteReader)

local COLORS = NativeUI.COLORS
local label, frame = NativeUI.label, NativeUI.frame

local NotesBook = {}

local player = Players.LocalPlayer
local ACCENT = Color3.fromRGB(196, 160, 96)
local PAPER = Color3.fromRGB(226, 208, 160)
local INK = Color3.fromRGB(44, 36, 58)

local window: Frame
local diamondsLabel: TextLabel
local countLabel: TextLabel
local cards: { [string]: TextButton } = {}
local gridLayout: UIGridLayout
local COLUMNS = 6

local function foundSet(): { [string]: boolean }
	local set = {}
	local raw = player:GetAttribute("Notes")
	if type(raw) == "string" and raw ~= "" then
		for _, id in string.split(raw, ",") do
			set[id] = true
		end
	end
	return set
end

function NotesBook.Count(): (number, number)
	local found = foundSet()
	local n = 0
	for _, id in Config.Notes.Order do
		if found[id] then
			n += 1
		end
	end
	return n, #Config.Notes.Order
end

local function refresh()
	if not window then
		return
	end
	diamondsLabel.Text = string.format("💎 %d", player:GetAttribute("Diamonds") or 0)
	local found = foundSet()
	for i, id in Config.Notes.Order do
		local card = cards[id]
		local entry = Config.Notes.Entries[id]
		local has = found[id] == true
		card.BackgroundColor3 = if has then PAPER else Color3.fromRGB(24, 25, 36)
		card.AutoButtonColor = has
		local title = card:FindFirstChild("NoteTitle") :: TextLabel
		local date = card:FindFirstChild("NoteDate") :: TextLabel
		title.Text = if has then Lang.tr(entry.Title) else "???"
		title.TextColor3 = if has then INK else COLORS.Dim
		title.Font = if has then Enum.Font.IndieFlower else Enum.Font.GothamBold
		date.Text = if has then Lang.tr(entry.Date) else string.format(Lang.tr("Página %d"), i)
		date.TextColor3 = if has then INK else Color3.fromRGB(80, 82, 100)
	end
	local n, total = NotesBook.Count()
	countLabel.Text = string.format(Lang.tr("Páginas encontradas: %d / %d  ·  cada noche aparece una nueva en el mall"), n, total)

	-- Pagina secreta (Config.Notes.Secret): solo se ve cuando la encontraste (una fila mas)
	local secretId = Config.Notes.Secret.Id
	local hasSecret = found[secretId] == true
	local secretCard = cards[secretId]
	secretCard.Visible = hasSecret
	if hasSecret then
		local entry = Config.Notes.Entries[secretId]
		secretCard.BackgroundColor3 = Color3.fromRGB(214, 200, 168) -- (otro papel: no es del diario)
		secretCard.AutoButtonColor = true
		local title = secretCard:FindFirstChild("NoteTitle") :: TextLabel
		title.Text = Lang.tr(entry.Title)
		title.TextColor3 = INK
		title.Font = Enum.Font.IndieFlower
		local date = secretCard:FindFirstChild("NoteDate") :: TextLabel
		date.Text = Lang.tr(entry.Date)
		date.TextColor3 = INK
	end
	local count = #Config.Notes.Order + (if hasSecret then 1 else 0)
	local rows = math.ceil(count / COLUMNS)
	gridLayout.CellSize = UDim2.fromScale((1 - 0.02 * (COLUMNS - 1)) / COLUMNS, (1 - 0.04 * (rows - 1)) / rows)
end

local function build(gui: ScreenGui)
	local close, plus
	window, diamondsLabel, close, plus = NativeUI.window(gui, Lang.tr("NOTAS DEL VIGILANTE"), ACCENT, Lang.tr("Páginas de un diario que alguien dejó por el mall"))
	close.Activated:Connect(function()
		NotesBook.Close()
	end)
	plus.Activated:Connect(function()
		LobbyPanels.open("Shop")
	end)

	local body = frame(window, "Body", UDim2.fromScale(1, 0.89), UDim2.fromScale(0, 0.11))
	countLabel = label(body, "Count", UDim2.fromScale(1, 0.06), UDim2.fromScale(0, 0), 16, {
		TextColor3 = COLORS.Dim,
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	local grid = frame(body, "Grid", UDim2.fromScale(1, 0.92), UDim2.fromScale(0, 0.08))
	local layout = Instance.new("UIGridLayout")
	layout.CellPadding = UDim2.fromScale(0.02, 0.04)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = grid
	gridLayout = layout -- (el tamaño de las casillas lo pone refresh)

	-- Las 12 del vigilante y, al final, la secreta (oculta hasta encontrarla)
	local ids = table.clone(Config.Notes.Order)
	table.insert(ids, Config.Notes.Secret.Id)
	for i, id in ids do
		local card = Instance.new("TextButton")
		card.Name = id
		card.LayoutOrder = i
		card.Text = ""
		card.BorderSizePixel = 0
		card.Parent = grid
		-- cada hojita un poco torcida, como tiradas sobre la mesa
		card.Rotation = ((i * 37) % 7) - 3
		NativeUI.corner(card, 0.04)
		NativeUI.stroke(card, Color3.fromRGB(120, 90, 50), 0.6, 1)
		label(card, "NoteDate", UDim2.fromScale(0.86, 0.12), UDim2.fromScale(0.07, 0.07), 14, {
			Font = Enum.Font.IndieFlower,
			TextXAlignment = Enum.TextXAlignment.Right,
			TextTransparency = 0.2,
		})
		label(card, "NoteTitle", UDim2.fromScale(0.86, 0.5), UDim2.fromScale(0.07, 0.28), 22, {
			TextWrapped = true,
		})
		label(card, "Number", UDim2.fromScale(0.5, 0.1), UDim2.fromScale(0.25, 0.86), 13, {
			Text = if i <= #Config.Notes.Order then string.format("— %d —", i) else "",
			Font = Enum.Font.IndieFlower,
			TextColor3 = Color3.fromRGB(110, 90, 70),
		})
		card.Activated:Connect(function()
			if foundSet()[id] then
				NoteReader.Show(id)
			end
		end)
		cards[id] = card
	end
end

function NotesBook.Open()
	if not window then
		return
	end
	refresh()
	window.Visible = true
end

function NotesBook.Close()
	if window then
		window.Visible = false
	end
end

function NotesBook.Start()
	local gui = Instance.new("ScreenGui")
	gui.Name = "NotesBook"
	gui.ResetOnSpawn = false
	gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.DisplayOrder = 8 -- encima del bestiario, que queda detras
	gui.Parent = player:WaitForChild("PlayerGui")
	build(gui)
	player.AttributeChanged:Connect(function(attribute: string)
		if (attribute == "Notes" or attribute == "Diamonds") and window.Visible then
			refresh()
		end
	end)
end

return NotesBook
