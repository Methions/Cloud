-- Oxe UI Framework v1.3.3 | Independent usability and input-safety fork.
local cloneref = (cloneref or clonereference or function(instance: any)
    return instance
end)
local CoreGui: CoreGui = cloneref(game:GetService("CoreGui"))
local GuiService: GuiService = cloneref(game:GetService("GuiService"))
local HttpService: HttpService = cloneref(game:GetService("HttpService"))
local Players: Players = cloneref(game:GetService("Players"))
local RunService: RunService = cloneref(game:GetService("RunService"))
local SoundService: SoundService = cloneref(game:GetService("SoundService"))
local UserInputService: UserInputService = cloneref(game:GetService("UserInputService"))
local TextService: TextService = cloneref(game:GetService("TextService"))
local Teams: Teams = cloneref(game:GetService("Teams"))
local TweenService: TweenService = cloneref(game:GetService("TweenService"))

local getgenv = getgenv or function()
    return shared
end
local Environment = getgenv()
local PreviousOxe = Environment.Oxe
if PreviousOxe and typeof(PreviousOxe.Unload) == "function" then
    pcall(function()
        PreviousOxe:Unload()
    end)
end
local setclipboard = setclipboard or nil
local protectgui = protectgui or (syn and syn.protect_gui) or function() end
local gethui = gethui or function()
    return CoreGui
end

local LocalPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()
local Mouse = cloneref(LocalPlayer:GetMouse())

local Labels = {}
local Buttons = {}
local Toggles = {}
local Options = {}
local Tooltips = {}

local BaseURL = "https://raw.githubusercontent.com/deividcomsono/Obsidian/refs/heads/main/"
local CustomImageManager = {}
local CustomImageManagerAssets = {
    TransparencyTexture = {
        RobloxId = 139785960036434,
        Path = "Oxe/assets/TransparencyTexture.png",
        URL = BaseURL .. "assets/TransparencyTexture.png",

        Id = nil,
    },

    SaturationMap = {
        RobloxId = 4155801252,
        Path = "Oxe/assets/SaturationMap.png",
        URL = BaseURL .. "assets/SaturationMap.png",

        Id = nil,
    },

    LoadingIcon = {
        RobloxId = 97544096941083,
        Path = "Oxe/assets/LoadingIcon.png",
        URL = BaseURL .. "assets/LoadingIcon.png",

        Id = nil,
    },

    CheckIcon = {
        RobloxId = 97682394690683,
        Path = "Oxe/assets/CheckIcon.png",
        URL = BaseURL .. "assets/CheckIcon.png",

        Id = nil,
    },
}
do
    local function RecursiveCreatePath(Path: string, IsFile: boolean?)
        if not isfolder or not makefolder then
            return
        end

        local Segments = Path:split("/")
        local TraversedPath = ""

        if IsFile then
            table.remove(Segments, #Segments)
        end

        for _, Segment in ipairs(Segments) do
            if not isfolder(TraversedPath .. Segment) then
                makefolder(TraversedPath .. Segment)
            end

            TraversedPath = TraversedPath .. Segment .. "/"
        end

        return TraversedPath
    end

    function CustomImageManager.AddAsset(
        AssetName: string,
        RobloxAssetId: number,
        URL: string,
        ForceRedownload: boolean?
    )
        if CustomImageManagerAssets[AssetName] ~= nil then
            error(string.format("Asset %q already exists", AssetName))
        end

        assert(typeof(RobloxAssetId) == "number", "RobloxAssetId must be a number")

        CustomImageManagerAssets[AssetName] = {
            RobloxId = RobloxAssetId,
            Path = string.format("Oxe/custom_assets/%s", AssetName),
            URL = URL,

            Id = nil,
        }

        CustomImageManager.DownloadAsset(AssetName, ForceRedownload)
    end

    function CustomImageManager.GetAsset(AssetName: string)
        if not CustomImageManagerAssets[AssetName] then
            return nil
        end

        local AssetData = CustomImageManagerAssets[AssetName]
        if AssetData.Id then
            return AssetData.Id
        end

        local AssetID = string.format("rbxassetid://%s", AssetData.RobloxId)

        if getcustomasset then
            local Success, NewID = pcall(getcustomasset, AssetData.Path)

            if Success and NewID then
                AssetID = NewID
            end
        end

        AssetData.Id = AssetID
        return AssetID
    end

    function CustomImageManager.DownloadAsset(AssetName: string, ForceRedownload: boolean?)
        if not getcustomasset or not writefile or not isfile then
            return false, "missing functions"
        end

        local AssetData = CustomImageManagerAssets[AssetName]

        RecursiveCreatePath(AssetData.Path, true)

        if ForceRedownload ~= true and isfile(AssetData.Path) then
            return true, nil
        end

        local success, errorMessage = pcall(function()
            writefile(AssetData.Path, game:HttpGet(AssetData.URL))
        end)

        return success, errorMessage
    end

    for AssetName, _ in CustomImageManagerAssets do
        CustomImageManager.DownloadAsset(AssetName)
    end
end

--// Oxe Fennec Mascot (Cloud-style remote image pipeline) \\--
local OXE_MASCOT_URL = "https://raw.githubusercontent.com/Methions/modf/refs/heads/main/sunsets"

local function GetOxeHttpRequest()
    if typeof(syn) == "table" and typeof(syn.request) == "function" then
        return syn.request
    end
    if typeof(http) == "table" and typeof(http.request) == "function" then
        return http.request
    end
    if typeof(http_request) == "function" then
        return http_request
    end
    if typeof(fluxus) == "table" and typeof(fluxus.request) == "function" then
        return fluxus.request
    end
    if typeof(request) == "function" then
        return request
    end
    return nil
end

local function NormalizeOxeAssetId(Value)
    if typeof(Value) == "number" then
        return "rbxassetid://" .. tostring(math.floor(Value))
    end
    if typeof(Value) ~= "string" or Value == "" then
        return nil
    end
    if Value:match("^%d+$") then
        return "rbxassetid://" .. Value
    end
    return Value
end

local function FetchOxeImageSource(URL: string): (string?, string?)
    local RequestFunction = GetOxeHttpRequest()
    if RequestFunction then
        local Success, Response = pcall(RequestFunction, {
            Url = URL,
            Method = "GET",
            Headers = { ["Cache-Control"] = "no-cache" },
        })
        if Success and typeof(Response) == "table" then
            local Status = tonumber(Response.StatusCode or Response.Status or Response.status_code)
            local Body = Response.Body or Response.body or Response.Data or Response.data or Response.Content
            if typeof(Body) == "string" and #Body > 0 and (not Status or (Status >= 200 and Status < 300)) then
                local Headers = Response.Headers or Response.headers
                local Mime = typeof(Headers) == "table" and (Headers["Content-Type"] or Headers["content-type"]) or nil
                return Body, Mime
            end
        end
    end

    local Success, Body = pcall(function()
        return game:HttpGet(URL)
    end)
    if Success and typeof(Body) == "string" and #Body > 0 then
        return Body, nil
    end

    if HttpService then
        Success, Body = pcall(function()
            return HttpService:GetAsync(URL, true)
        end)
        if Success and typeof(Body) == "string" and #Body > 0 then
            return Body, nil
        end
    end

    return nil, "All available HTTPS transports failed"
end

local function DecodeOxeBase64(Encoded: string): (string?, string?)
    local Data = tostring(Encoded or "")
    local Mime = Data:match("^%s*data:([^;]+);base64,")
    Data = Data:gsub("^%s*data:[^;]+;base64,", "")
    Data = Data:gsub("^\239\187\191", "")
    Data = Data:gsub("%s+", ""):gsub("-", "+"):gsub("_", "/")
    if Data == "" then
        return nil, "Base64 image payload is empty"
    end
    if Data:find("[^A-Za-z0-9%+/%=]") then
        return nil, "Image URL did not return plain Base64 data"
    end

    local Padding = #Data % 4
    if Padding == 1 then
        return nil, "Base64 image payload is incomplete"
    elseif Padding > 0 then
        Data ..= string.rep("=", 4 - Padding)
    end

    local Decoders = {}
    if typeof(crypt) == "table" and typeof(crypt.base64) == "table" and typeof(crypt.base64.decode) == "function" then
        table.insert(Decoders, function() return crypt.base64.decode(Data) end)
    end
    if typeof(syn) == "table" and typeof(syn.crypt) == "table"
        and typeof(syn.crypt.base64) == "table" and typeof(syn.crypt.base64.decode) == "function" then
        table.insert(Decoders, function() return syn.crypt.base64.decode(Data) end)
    end
    if typeof(base64decode) == "function" then
        table.insert(Decoders, function() return base64decode(Data) end)
    end
    if typeof(base64_decode) == "function" then
        table.insert(Decoders, function() return base64_decode(Data) end)
    end
    table.insert(Decoders, function() return HttpService:Base64Decode(Data) end)

    for _, Decode in ipairs(Decoders) do
        local Success, Result = pcall(Decode)
        if Success and typeof(Result) == "string" and #Result > 0 then
            return Result, Mime
        end
    end

    local Alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
    local Values = {}
    for Index = 1, #Alphabet do
        Values[string.byte(Alphabet, Index)] = Index - 1
    end

    local Parts = {}
    local Chunk = table.create(8192)
    local ChunkCount = 0
    for Index = 1, #Data, 4 do
        if Index > 1 and Index % 131072 == 1 then
            task.wait()
        end
        local A, B, C, D = Data:byte(Index, Index + 3)
        if not A or not B then
            return nil, "Base64 image payload is incomplete"
        end
        local VA, VB = Values[A], Values[B]
        if VA == nil or VB == nil then
            return nil, "Base64 image payload contains an invalid character"
        end
        local First = VA * 4 + math.floor(VB / 16)
        ChunkCount += 1
        Chunk[ChunkCount] = string.char(First)

        if C ~= 61 and C ~= nil then
            local VC = Values[C]
            if VC == nil then
                return nil, "Base64 image payload contains an invalid character"
            end
            local Second = (VB % 16) * 16 + math.floor(VC / 4)
            ChunkCount += 1
            Chunk[ChunkCount] = string.char(Second)

            if D ~= 61 and D ~= nil then
                local VD = Values[D]
                if VD == nil then
                    return nil, "Base64 image payload contains an invalid character"
                end
                local Third = (VC % 4) * 64 + VD
                ChunkCount += 1
                Chunk[ChunkCount] = string.char(Third)
            end
        end

        if ChunkCount >= 8192 then
            Parts[#Parts + 1] = table.concat(Chunk, "", 1, ChunkCount)
            table.clear(Chunk)
            ChunkCount = 0
        end
    end
    if ChunkCount > 0 then
        Parts[#Parts + 1] = table.concat(Chunk, "", 1, ChunkCount)
    end

    local Decoded = table.concat(Parts)
    if #Decoded > 0 then
        return Decoded, Mime
    end
    return nil, "Base64 image payload could not be decoded"
end

local function DetectOxeImageExtension(Bytes: string, Mime: string?): string?
    Mime = tostring(Mime or ""):lower()
    if Mime:find("png", 1, true) then return "png" end
    if Mime:find("jpeg", 1, true) or Mime:find("jpg", 1, true) then return "jpg" end
    if Bytes:sub(1, 8) == "\137PNG\r\n\26\n" then return "png" end
    local A, B = Bytes:byte(1, 2)
    if A == 255 and B == 216 then return "jpg" end
    return nil
end

local function LoadOxeImageAsset(Path: string): (string?, string?)
    local Loaders = {}
    if typeof(getcustomasset) == "function" then
        table.insert(Loaders, { Name = "getcustomasset", Call = getcustomasset })
    end
    if typeof(getsynasset) == "function" and getsynasset ~= getcustomasset then
        table.insert(Loaders, { Name = "getsynasset", Call = getsynasset })
    end
    if typeof(getasset) == "function" and getasset ~= getcustomasset and getasset ~= getsynasset then
        table.insert(Loaders, { Name = "getasset", Call = getasset })
    end
    if typeof(syn) == "table" then
        if typeof(syn.getcustomasset) == "function" then
            table.insert(Loaders, { Name = "syn.getcustomasset", Call = syn.getcustomasset })
        end
        if typeof(syn.getsynasset) == "function" then
            table.insert(Loaders, { Name = "syn.getsynasset", Call = syn.getsynasset })
        end
    end
    if #Loaders == 0 then
        return nil, "Executor is missing getcustomasset/getsynasset/getasset"
    end

    local Normalized = tostring(Path):gsub("\\", "/")
    local Candidates = {
        Normalized,
        "./" .. Normalized,
        Normalized:gsub("/", "\\"),
        ".\\" .. Normalized:gsub("/", "\\"),
    }
    local LastError = nil
    for _, Loader in ipairs(Loaders) do
        for _, Candidate in ipairs(Candidates) do
            for Attempt = 1, 2 do
                local Success, Result
                if Attempt == 1 then
                    Success, Result = pcall(Loader.Call, Candidate)
                else
                    Success, Result = pcall(Loader.Call, Candidate, true)
                end
                local AssetId = Success and NormalizeOxeAssetId(Result) or nil
                if AssetId then
                    return AssetId, nil
                end
                LastError = Loader.Name .. "(" .. Candidate .. "): " .. (Success and ("returned " .. typeof(Result)) or tostring(Result))
            end
        end
    end
    return nil, LastError or "No executor asset loader accepted the cached image"
end

local function GetOxeMascotAsset(): string?
    if typeof(writefile) ~= "function" then
        warn("Oxe: mascot requires writefile to cache the decoded image")
        return nil
    end

    local HasLoader = typeof(getcustomasset) == "function"
        or typeof(getsynasset) == "function"
        or typeof(getasset) == "function"
        or (typeof(syn) == "table" and (typeof(syn.getcustomasset) == "function" or typeof(syn.getsynasset) == "function"))
    if not HasLoader then
        warn("Oxe: mascot requires getcustomasset, getsynasset, or getasset")
        return nil
    end

    if typeof(makefolder) == "function" then
        pcall(function()
            if typeof(isfolder) ~= "function" or not isfolder("Oxe") then makefolder("Oxe") end
            if typeof(isfolder) ~= "function" or not isfolder("Oxe/assets") then makefolder("Oxe/assets") end
        end)
    end

    local BasePath = "Oxe/assets/FennecMascot_CloudLoader_v3"
    for _, Extension in ipairs({ "png", "jpg" }) do
        local CachedPath = BasePath .. "." .. Extension
        if typeof(isfile) == "function" and typeof(readfile) == "function" then
            local ExistsSuccess, Exists = pcall(isfile, CachedPath)
            if ExistsSuccess and Exists then
                local ReadSuccess, CachedBytes = pcall(readfile, CachedPath)
                if ReadSuccess and typeof(CachedBytes) == "string" and DetectOxeImageExtension(CachedBytes, nil) then
                    local CachedAsset = LoadOxeImageAsset(CachedPath)
                    if CachedAsset then
                        return CachedAsset
                    end
                elseif typeof(delfile) == "function" then
                    pcall(delfile, CachedPath)
                end
            end
        end
    end

    local Payload, FetchError = FetchOxeImageSource(OXE_MASCOT_URL)
    if not Payload then
        warn("Oxe: mascot download failed: " .. tostring(FetchError))
        return nil
    end

    local ImageBytes = Payload
    local Extension = DetectOxeImageExtension(ImageBytes, nil)
    if not Extension then
        local Layer = Payload
        for _ = 1, 4 do
            local Decoded, Mime = DecodeOxeBase64(Layer)
            if not Decoded then
                break
            end
            ImageBytes = Decoded
            Extension = DetectOxeImageExtension(ImageBytes, Mime)
            if Extension then
                break
            end
            Layer = Decoded
        end
    end

    if Extension ~= "png" and Extension ~= "jpg" then
        local Prefix = tostring(Payload):sub(1, 100):gsub("[%c]", " ")
        warn(string.format("Oxe: mascot payload is not a PNG/JPEG after decoding (bytes=%d, prefix=%q)", #Payload, Prefix))
        return nil
    end

    local Path = BasePath .. "." .. Extension
    local WriteSuccess, WriteError = pcall(writefile, Path, ImageBytes)
    if not WriteSuccess then
        warn("Oxe: mascot image decoded but could not be saved: " .. tostring(WriteError))
        return nil
    end

    if typeof(isfile) == "function" then
        local ExistsSuccess, Exists = pcall(isfile, Path)
        if not ExistsSuccess or not Exists then
            warn("Oxe: mascot writefile returned but the cached image was not found")
            return nil
        end
    end

    local AssetId, LoadError = LoadOxeImageAsset(Path)
    if not AssetId then
        warn("Oxe: mascot image is decoded and cached, but the executor could not load it: " .. tostring(LoadError))
        return nil
    end
    return AssetId
end

local OxeMascotAsset: string? = nil

local Library = {
    Name = "Oxe",
    Brand = "Oxe",
    Version = "1.3.6",
    LocalPlayer = LocalPlayer,
    IsRobloxFocused = true,

    --// Device \\--
    DevicePlatform = nil,
    IsMobile = false,

    --// Oxe Windows \\--
    ScreenGui = nil,
    Floats = nil,
    Overlay = nil,

    Window = nil,
    WindowContainer = nil,

    --// Search \\--
    SearchText = "",
    Searching = false,
    GlobalSearch = false,
    LastSearchTab = nil,

    --// Tabs \\--
    ActiveTab = nil,
    PreviousTab = nil,
    Tabs = {},
    TabButtons = {},
    DetachedTabs = {},

    --// Dependency Boxes \\--
    DependencyBoxes = {},

    --// Keybinds Frame \\--
    KeybindFrame = nil,
    KeybindContainer = nil,
    KeybindToggles = {},
    KeybindMenu = nil,

    --// Notifications \\--
    Notifications = {},
    NotifySide = "Right",
    NotifyTweenInfo = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),

    --// Dialogues \\--
    Dialogues = {},
    ActiveDialog = nil,

    --// Loading Window \\--
    ActiveLoading = nil,

    --// Context Menu \\--
    ContextMenus = {}, 

    --// Corners \\--
    Corners = {},
    SpecificCorners = {},

    --// Animations \\--
    TweenInfo = TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),

    TabTransitionInfo = TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    TabSwipeOffset = 14,
    TabSwipeFrom = "bottom",
    TabTransitionMaxOffset = 20,
    TabTransitionMinScale = 0.985,

    WindowAnimationInfo = TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    DropdownTransitionInfo = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    KeyPickerTransitionInfo = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),

    GroupboxTweenInfo = TweenInfo.new(0.28, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
    RotatingChevronTweenInfo = TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out),

    Animations = {
        ToggleWindow = false,
        TabSwitch = true,
        Groupbox = true,
        Dropdown = false,
        KeyPicker = false
    },

    --// States \\--
    Toggled = false,
    Unloaded = false,

    --// Elements \\--
    Labels = Labels,
    Buttons = Buttons,
    Toggles = Toggles,
    Options = Options,

    --// Options \\--
    ToggleKeybind = Enum.KeyCode.RightControl,
    ShowToggleFrameInKeybinds = true,

    NotifyOnError = false,
    ShowCustomCursor = false,
    ForceCheckbox = false,

    CantDragForced = false,
    DraggableElements = {},

    --// Pop Out \\--
    PopOutSnapDistance = 80,
    PopOutDragThreshold = 8,
    PopOutHoldTime = 0.15,

    --// Signals \\--
    Signals = {},
    UnloadSignals = {},

    OriginalMinSize = Vector2.new(480, 360),
    MinSize = Vector2.new(480, 360),
    DPIScale = 1,
    CornerRadius = 8,

    --// Scheme \\--
    IsLightTheme = false,
    Scheme = {
        BackgroundColor = Color3.fromRGB(14, 14, 15),
        MainColor = Color3.fromRGB(21, 21, 22),
        AccentColor = Color3.fromRGB(200, 49, 63),
        OutlineColor = Color3.fromRGB(41, 41, 43),
        FontColor = Color3.fromRGB(214, 214, 216),
        Font = Font.fromEnum(Enum.Font.Code),

        RedColor = Color3.fromRGB(255, 50, 50),
        DestructiveColor = Color3.fromRGB(220, 38, 38),
        DarkColor = Color3.new(0, 0, 0),
        WhiteColor = Color3.new(1, 1, 1),

        BackgroundImage = ""
    },

    --// Registry \\--
    Registry = {},
    Scales = {},
    ScalesOffset = {},

    --// Image Manager \\--
    ImageManager = CustomImageManager,

    --// Misc \\--
    Notify = nil, Toggle = nil -- we love luau lsp
}

if RunService:IsStudio() then
    if UserInputService.TouchEnabled and not UserInputService.MouseEnabled then
        Library.IsMobile = true
        Library.OriginalMinSize = Vector2.new(480, 240)
    else
        Library.IsMobile = false
        Library.OriginalMinSize = Vector2.new(480, 360)
    end
else
    pcall(function()
        Library.DevicePlatform = UserInputService:GetPlatform()
    end)

    Library.IsMobile = (Library.DevicePlatform == Enum.Platform.Android or Library.DevicePlatform == Enum.Platform.IOS)
    Library.OriginalMinSize = Library.IsMobile and Vector2.new(480, 240) or Vector2.new(480, 360)
end

local Templates = {
    --// UI \\--
    Frame = {
        BorderSizePixel = 0,
    },
    ImageLabel = {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    },
    ImageButton = {
        AutoButtonColor = false,
        BorderSizePixel = 0,
    },
    ScrollingFrame = {
        BorderSizePixel = 0,
    },
    TextLabel = {
        BorderSizePixel = 0,
        FontFace = "Font",
        RichText = true,
        TextColor3 = "FontColor",
    },
    TextButton = {
        AutoButtonColor = false,
        BorderSizePixel = 0,
        FontFace = "Font",
        RichText = true,
        TextColor3 = "FontColor",
    },
    TextBox = {
        BorderSizePixel = 0,
        FontFace = "Font",
        PlaceholderColor3 = function()
            local H, S, V = Library.Scheme.FontColor:ToHSV()
            return Color3.fromHSV(H, S, V / 2)
        end,
        Text = "",
        TextColor3 = "FontColor",
    },
    UIListLayout = {
        SortOrder = Enum.SortOrder.LayoutOrder,
    },
    UIStroke = {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    },

    --// Library \\--
    Window = {
        Title = "Oxe",
        Footer = "Oxe UI Framework",

        Position = UDim2.fromOffset(6, 6),
        Size = UDim2.fromOffset(720, 600),
        IconSize = UDim2.fromOffset(30, 30),

        AutoShow = true,
        Center = true,
        Resizable = true,
        AlwaysOnTop = false,

        --// Window Snapping \\--
        Snapping = false,
        SnapDistance = 28,
        SnapMargin = 8,
        SnapAvoidCoreGui = true,

        SearchbarSize = UDim2.fromScale(1, 1),
        GlobalSearch = false,

        CornerRadius = 3,
        NotifySide = "Right",
        ShowCustomCursor = false,
        ProfileImage = nil,
        ShowProfileImage = true,

        ShowMascot = true,
        MascotImage = nil,
        MascotWidth = 360,
        MascotMinWidth = 120,
        MascotMaxWidth = 440,
        MascotMaxHeight = 300,
        MascotOffsetX = 55,
        MascotOffsetY = 75,

        ShowMobileReopenButton = true,
        MobileReopenSide = "Top",

        Font = Enum.Font.Code,
        ToggleKeybind = Enum.KeyCode.RightControl,

        ShowMobileButtons = true,
        MobileButtonsSide = "Left",

        UnlockMouseWhileOpen = false,

        EnableSidebarResize = false,
        EnableCompacting = true,
        DisableCompactingSnap = false,
        SidebarCompacted = false,
        MinContainerWidth = 256,

        --// Snapping \\--
        MinSidebarWidth = 128,
        SidebarCompactWidth = 48,
        SidebarCollapseThreshold = 0.5,

        --// Dragging \\--
        CompactWidthActivation = 128,

        --// Background \\--
        BackgroundImage = "",

        --// Animations \\--
        Animations = {
            ToggleWindow = false,
            TabSwitch = true,
            Groupbox = true,
            Dropdown = false,
            KeyPicker = false,
        },

        TabTransitionTime = 0.16,
        TabSwipeOffset = 14,
        TabSwipeFrom = "bottom",
        TabTransitionMaxOffset = 20,
        TabTransitionMinScale = 0.985,
        TabButtonsStyle = {
            Gap = 0,
            Padding = 0,
            CornerRadius = 0,
            Indicator = false,
            IndicatorWidth = 2,
            IndicatorHeight = 20,
        },
    },
    Groupbox = {
        Side = 1,
        Name = "Groupbox",
        IconName = nil,
        Description = nil,
        Visible = true,
        Collapsed = false,
        DisableCollapsing = false,
        MaxHeight = nil,
        PopOut = true,
        MaxPopOutHeight = nil,
        PopOutWidth = nil,
    },
    Tabbox = {
        Side = 1,
        Name = nil,
        MaxHeight = nil,
        PopOut = true,
        MaxPopOutHeight = nil,
        PopOutWidth = nil,
    },
    Settings = {
        Width = nil,
    },
    Dialog = {
        Title = "Dialog",
        Description = "Description",
        AutoDismiss = true,
        OutsideClickDismiss = true,
        FooterButtons = {}
    },
    Loading = {
        Title = "mspaint",
        Icon = 95816097006870,
        IconSize = UDim2.fromOffset(30, 30),

        LoadingIcon = CustomImageManager.GetAsset("LoadingIcon"),
        LoadingIconColor = nil,
        LoadingIconTweenTime = 1,

        CurrentStep = 0,
        TotalSteps = 10,

        ShowSidebar = false,
        AutoResizeHeight = false,
        AlwaysOnTop = true,

        WindowWidth = 450,
        WindowHeight = 275,

        ContentWidth = 450,
        SidebarWidth = 250,
    },
    Toggle = {
        Text = "Toggle",
        Default = false,

        Callback = function() end,
        Changed = function() end,

        Risky = false,
        Disabled = false,
        Visible = true,
    },
    Input = {
        Text = "Input",
        Default = "",
        Finished = false,
        Numeric = false,
        ClearTextOnFocus = true,
        ClearTextOnBlur = false,
        Placeholder = "",
        AllowEmpty = true,
        EmptyReset = "---",

        Callback = function() end,
        Changed = function() end,
        VerifyValue = nil,

        Disabled = false,
        Visible = true,
    },
    Slider = {
        Text = "Slider",
        Default = 0,
        Min = 0,
        Max = 100,
        Rounding = 0,

        Prefix = "",
        Suffix = "",

        Callback = function() end,
        Changed = function() end,

        Disabled = false,
        Visible = true,

        AllowRightClickInput = true
    },
    Dropdown = {
        Values = {},
        DisabledValues = {},
        ValueImages = {},

        Multi = false,
        DragSelect = false,
        MaxVisibleDropdownItems = 8,
        KeepDisabledValuePosition = false,
        AutoWidth = false,

        Callback = function() end,
        Changed = function() end,

        Disabled = false,
        Visible = true,
    },
    Viewport = {
        Object = nil,
        Camera = nil,
        Clone = true,
        AutoFocus = true,
        Interactive = false,
        Height = 200,
        Visible = true,
    },
    Image = {
        Image = "",
        Transparency = 0,
        BackgroundTransparency = 0,
        Color = Color3.new(1, 1, 1),
        RectOffset = Vector2.zero,
        RectSize = Vector2.zero,
        ScaleType = Enum.ScaleType.Fit,
        Height = 200,
        Visible = true,
    },
    Video = {
        Video = "",
        Looped = false,
        Playing = false,
        Volume = 1,
        Height = 200,
        Visible = true,
    },
    UIPassthrough = {
        Instance = nil,
        Height = 24,
        Visible = true,
    },

    --// Addons \\-
    KeyPicker = {
        Text = "KeyPicker",

        Default = "None",
        DefaultModifiers = {},

        Blacklisted = {},
        BlacklistedModifiers = {},
        Whitelisted = {},
        WhitelistedModifiers = {},

        Mode = "Toggle",
        Modes = { "Always", "Toggle", "Hold" },
        SyncToggleState = false,

        Callback = function() end,
        ChangedCallback = function() end,
        Changed = function() end,
        Clicked = function() end,
    },
    ColorPicker = {
        Default = Color3.new(1, 1, 1),

        Resizable = true,

        Callback = function() end,
        Changed = function() end,
    },
}

local Places = {
    Bottom = { 0, 1 },
    Right = { 1, 0 },
}
local Sizes = {
    Left = { 0.5, 1 },
    Right = { 0.5, 1 },
}
local SideIndex = {
    left = 1,
    right = 2,
}

--// Scheme Functions \\--
local SchemeReplaceAlias = {
    RedColor = "Red",
    WhiteColor = "White",
    DarkColor = "Dark"
}

local SchemeAlias = {
    Red = "RedColor",
    White = "WhiteColor",
    Dark = "DarkColor"
}

local function GetSchemeValue(Index)
    if not Index then
        return nil
    end

    local ReplaceAliasIndex = SchemeReplaceAlias[Index]
    if ReplaceAliasIndex and Library.Scheme[ReplaceAliasIndex] ~= nil then
        Library.Scheme[Index] = Library.Scheme[ReplaceAliasIndex]
        Library.Scheme[ReplaceAliasIndex] = nil

        return Library.Scheme[Index]
    end

    local AliasIndex = SchemeAlias[Index]
    if AliasIndex and Library.Scheme[AliasIndex] ~= nil then
        warn(string.format("Scheme Value %q is deprecated, please use %q instead.", Index, AliasIndex))
        return Library.Scheme[AliasIndex]
    end

    return Library.Scheme[Index]
end

local function GetTextStrokeColor(): Color3
    local Color = Library.Scheme.FontColor
    return (Color.R * 0.299 + Color.G * 0.587 + Color.B * 0.114) > 0.5 and Library.Scheme.DarkColor or Library.Scheme.WhiteColor
end

--// Basic Functions \\--
local function WaitForEvent(Event, Timeout, Condition)
    local Bindable = Instance.new("BindableEvent")
    local Connection = Event:Once(function(...)
        if not Condition or typeof(Condition) == "function" and Condition(...) then
            Bindable:Fire(true)
        else
            Bindable:Fire(false)
        end
    end)
    task.delay(Timeout, function()
        Connection:Disconnect()
        Bindable:Fire(false)
    end)

    local Result = Bindable.Event:Wait()
    Bindable:Destroy()

    return Result
end

local function IsMouseInput(Input: InputObject, IncludeM2: boolean?)
    return Input.UserInputType == Enum.UserInputType.MouseButton1
        or (IncludeM2 == true and Input.UserInputType == Enum.UserInputType.MouseButton2)
        or Input.UserInputType == Enum.UserInputType.Touch
end
local function IsClickInput(Input: InputObject, IncludeM2: boolean?)
    return IsMouseInput(Input, IncludeM2)
        and Input.UserInputState == Enum.UserInputState.Begin
        and Library.IsRobloxFocused
end
local function IsHoverInput(Input: InputObject)
    return (Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch)
        and Input.UserInputState == Enum.UserInputState.Change
end
local function IsDragInput(Input: InputObject, IncludeM2: boolean?)
    return IsMouseInput(Input, IncludeM2)
        and (Input.UserInputState == Enum.UserInputState.Begin or Input.UserInputState == Enum.UserInputState.Change)
        and Library.IsRobloxFocused
end

local function GetDragPointerPosition(Input: InputObject?): Vector2
    if Input and Input.UserInputType == Enum.UserInputType.Touch then
        return Input.Position
    end
    return Vector2.new(Mouse.X, Mouse.Y)
end
local function IsMouseClickInput(Input: InputObject)
    return Input.UserInputType == Enum.UserInputType.MouseButton1 or
        Input.UserInputType == Enum.UserInputType.MouseButton2 or
        Input.UserInputType == Enum.UserInputType.MouseButton3
end
local function IsMovementInput(Input: InputObject)
    return (Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch)
        and Library.IsRobloxFocused
end

local function GetTableSize(Table: { [any]: any })
    local Size = 0

    for _, _ in Table do
        Size += 1
    end

    return Size
end
local function IsSequentialArray(Table: { [any]: any })
    for Key in Table do
        if typeof(Key) ~= "number" or Key < 1 or Key % 1 ~= 0 then
            return false
        end
    end

    return true
end

local function IsDropdownDivider(Value: any): boolean
    return typeof(Value) == "table" and Value.DropdownDivider == true
end

function Library:DropdownDivider(Title: string?)
    return { DropdownDivider = true, Title = Title }
end

local function StopTween(Tween: TweenBase, Destroy: boolean?)
    if not Tween then
        return
    end

    if Tween.PlaybackState == Enum.PlaybackState.Playing then
        Tween:Cancel()
    end

    if Destroy == true then
        pcall(Tween.Destroy, Tween)
    end
end

local function Trim(Text: string)
    return Text:match("^%s*(.-)%s*$")
end
local function Round(Value, Rounding)
    assert(Rounding >= 0, "Invalid rounding number.")

    if Rounding == 0 then
        return math.floor(Value)
    end

    return tonumber(string.format("%." .. Rounding .. "f", Value))
end

--// Fuzzy Search \\--
local function LowerText(Text: string): string
    return (Text:lower():gsub("[\195\206\208][\128-\191]", function(Char)
        local Code = utf8.codepoint(Char)
        if (Code >= 0xC0 and Code <= 0xDE and Code ~= 0xD7) or (Code >= 0x391 and Code <= 0x3AB) or (Code >= 0x410 and Code <= 0x42F) then
            return utf8.char(Code + 32)
        elseif Code >= 0x400 and Code <= 0x40F then
            return utf8.char(Code + 80)
        end

        return Char
    end))
end

local function FuzzyScore(Text: string, Search: string): (boolean, number)
    if Search == "" then
        return true, 0
    end
    if Text == "" then
        return false, 0
    end

    --// Fast path: literal substring match (also the best possible score) \\--
    local ExactIdx = Text:find(Search, 1, true)
    if ExactIdx then
        local PrevChar = ExactIdx > 1 and Text:sub(ExactIdx - 1, ExactIdx - 1) or ""
        local AtBoundary = ExactIdx == 1 or PrevChar:match("[%s%p_]") ~= nil

        return true, 1e5 - ExactIdx + (AtBoundary and 500 or 0) + (Search:len() * 5)
    end

    --// Fallback: fuzzy, in-order, non-consecutive character matching \\--
    local TextChars, SearchChars = {}, {}
    for Char in Text:gmatch(utf8.charpattern) do table.insert(TextChars, Char) end
    for Char in Search:gmatch(utf8.charpattern) do table.insert(SearchChars, Char) end

    local TextLen, SearchLen = #TextChars, #SearchChars
    if SearchLen > TextLen then
        return false, 0
    end

    local SearchIdx = 1
    local Score = 0
    local RunLength = 0
    local LastMatchIdx = 0

    for TextIdx = 1, TextLen do
        if SearchIdx > SearchLen then
            break
        end

        if TextChars[TextIdx] == SearchChars[SearchIdx] then
            local PrevChar = TextIdx > 1 and TextChars[TextIdx - 1] or ""
            local AtBoundary = TextIdx == 1 or PrevChar:match("[%s%p_]") ~= nil

            RunLength = (LastMatchIdx == TextIdx - 1) and (RunLength + 1) or 1
            Score += 1 + (AtBoundary and 6 or 0) + math.min(RunLength - 1, 5) * 3

            LastMatchIdx = TextIdx
            SearchIdx += 1
        end
    end

    if SearchIdx <= SearchLen then
        return false, 0 --// Not every Search character was found, in order
    end

    Score -= (LastMatchIdx - SearchLen) * 0.05 --// Slightly favour tighter matches
    return true, Score
end

local function NormalizeSearch(Search: string): string
    return (Search:gsub("%s+", ""))
end

local function TryFuzzyMatch(Text: any, Search: string): (boolean, number)
    if typeof(Text) ~= "string" or Text == "" then
        return false, 0
    end

    return FuzzyScore(LowerText(Text), Search)
end

local function FuzzyMatchScore(Text: any, Search: string): number
    if typeof(Text) ~= "string" or Text == "" then
        return 0
    end

    local Normalized = NormalizeSearch(LowerText(Text))
    local Matched, Score = FuzzyScore(Normalized, Search)
    if not Matched then
        return 0
    end

    if Normalized == Search then
        Score += 1000
    end

    return Score
end

local function MatchesSearch(ElementInfo, Search: string, ForceMatch: boolean?): boolean
    if not ElementInfo then
        return false
    end
    if ForceMatch then
        return true
    end

    if TryFuzzyMatch(ElementInfo.Text, Search) then
        return true
    end
    if TryFuzzyMatch(ElementInfo.Tooltip, Search) then
        return true
    end
    if TryFuzzyMatch(ElementInfo.DisabledTooltip, Search) then
        return true
    end

    --// Optional: search inside Dropdown value lists, so e.g. searching a specific option name reveals the Dropdown that contains it \\--
    if typeof(ElementInfo.Values) == "table" then
        local Checked = 0
        for Key, Value in ElementInfo.Values do
            Checked += 1
            if Checked > 200 then
                break
            end

            if IsDropdownDivider(Value) then
                continue
            end

            if TryFuzzyMatch(Value, Search) or (typeof(Value) ~= "string" and TryFuzzyMatch(tostring(Value), Search)) then
                return true
            end
            if typeof(Key) == "string" and TryFuzzyMatch(Key, Search) then
                return true
            end
        end
    end

    return false
end

local function GetPlayers(ExcludeLocalPlayer: boolean?)
    local PlayerList = Players:GetPlayers()

    if ExcludeLocalPlayer then
        local Idx = table.find(PlayerList, LocalPlayer)
        if Idx then
            table.remove(PlayerList, Idx)
        end
    end

    table.sort(PlayerList, function(Player1, Player2)
        return Player1.Name:lower() < Player2.Name:lower()
    end)

    return PlayerList
end
local function GetTeams()
    local TeamList = Teams:GetTeams()

    table.sort(TeamList, function(Team1, Team2)
        return Team1.Name:lower() < Team2.Name:lower()
    end)

    return TeamList
end

--// Deferred Layout \\--
local QueuedResizes = {}
local ResizeFlushQueued = false
local ResizeFlushRunning = false
local SearchUpdateQueued = false
local DependencyUpdateQueued = false

local function IsTabShown(Tab): boolean
    if Library.DetachedTabs and Library.DetachedTabs[Tab] then
        return true
    end

    if Tab.ParentTab then
        return Tab.ParentTab.ActiveSubTab == Tab and Library.ActiveTab == Tab.ParentTab
    end

    return Library.ActiveTab == Tab
end

local function FlushResizes()
    ResizeFlushQueued = false

    if Library.Unloaded or ResizeFlushRunning then
        return
    end

    ResizeFlushRunning = true
    local Boxes = QueuedResizes
    QueuedResizes = {}

    for Box in Boxes do
        if not Library.Unloaded and not Box.Destroyed and typeof(Box.Resize) == "function" then
            local Success, ErrorMessage = pcall(Box.Resize, Box)
            if not Success then
                warn("Oxe: deferred resize failed: " .. tostring(ErrorMessage))
            end
        end
    end
    ResizeFlushRunning = false
end

local function QueueResize(Box)
    if not Box or Box.Destroyed or not Box.Resize then
        return
    end

    local Tab = Box.Tab
    if not Box.PoppedOut and typeof(Tab) == "table" and Tab.Groupboxes and not IsTabShown(Tab) then
        Tab.DirtyBoxes = Tab.DirtyBoxes or {}
        Tab.DirtyBoxes[Box] = true
        return
    end

    QueuedResizes[Box] = true
    if ResizeFlushQueued then
        return
    end

    ResizeFlushQueued = true
    task.spawn(function()
        RunService.Heartbeat:Wait()
        if Library.Unloaded then
            ResizeFlushQueued = false
            table.clear(QueuedResizes)
            return
        end
        FlushResizes()
    end)
end

local function FlushTabLayout(Tab)
    if not Tab then
        return
    end

    local Boxes = Tab.DirtyBoxes
    if Boxes then
        Tab.DirtyBoxes = nil

        for Box in Boxes do
            if not Box.Destroyed then
                Box:Resize(true)
            end
        end
    end

    if Tab.ActiveSubTab then
        FlushTabLayout(Tab.ActiveSubTab)
    end
end

local function QueueSearchUpdate()
    if SearchUpdateQueued then
        return
    end

    SearchUpdateQueued = true
    task.defer(function()
        SearchUpdateQueued = false

        if Library.Searching and not Library.Unloaded then
            Library:UpdateSearch(Library.SearchText)
        end
    end)
end

function Library:UpdateDependencyBoxes(Immediate: boolean?)
    if not Immediate then
        if DependencyUpdateQueued then
            return
        end

        DependencyUpdateQueued = true
        task.defer(Library.UpdateDependencyBoxes, Library, true)
        return
    end

    DependencyUpdateQueued = false
    if Library.Unloaded then
        return
    end

    for _, Depbox in Library.DependencyBoxes do
        Depbox:Update(true)
    end

    if Library.Searching then
        Library:UpdateSearch(Library.SearchText)
    end
end

function Library:UpdateAddons(Parent)
    if not Parent or not Parent.Addons then
        return
    end

    for _, Addon in Parent.Addons do
        Addon:Update()
    end
end

local function CheckDepbox(Box, Search, ForceVisible: boolean?)
    local VisibleElements = 0
    local BestScore = 0

    for _, ElementInfo in Box.Elements do
        if ElementInfo.Type == "Divider" then
            ElementInfo.Holder.Visible = false
            continue
        elseif ElementInfo.SubButton then
            --// Check if any of the Buttons Name matches with Search
            local Visible = false

            --// Check if Search matches Element's Name and if Element is Visible
            if MatchesSearch(ElementInfo, Search, ForceVisible) and ElementInfo.Visible then
                Visible = true
                BestScore = math.max(BestScore, FuzzyMatchScore(ElementInfo.Text, Search))
            else
                ElementInfo.Base.Visible = false
            end
            if MatchesSearch(ElementInfo.SubButton, Search, ForceVisible) and ElementInfo.SubButton.Visible then
                Visible = true
                BestScore = math.max(BestScore, FuzzyMatchScore(ElementInfo.SubButton.Text, Search))
            else
                ElementInfo.SubButton.Base.Visible = false
            end
            ElementInfo.Holder.Visible = Visible
            if Visible then
                VisibleElements += 1
            end

            continue
        end

        --// Check if Search matches Element's Name and if Element is Visible
        if ElementInfo.Text and MatchesSearch(ElementInfo, Search, ForceVisible) and ElementInfo.Visible then
            ElementInfo.Holder.Visible = true
            VisibleElements += 1
            BestScore = math.max(BestScore, FuzzyMatchScore(ElementInfo.Text, Search))
        else
            ElementInfo.Holder.Visible = false
        end
    end

    for _, Depbox in Box.DependencyBoxes do
        if not Depbox.Visible then
            continue
        end

        local DepVisible, DepScore = CheckDepbox(Depbox, Search, ForceVisible)
        VisibleElements += DepVisible
        if DepScore > BestScore then
            BestScore = DepScore
        end
    end

    Box.Holder.Visible = VisibleElements > 0
    return VisibleElements, BestScore
end
local function RestoreDepbox(Box)
    for _, ElementInfo in Box.Elements do
        ElementInfo.Holder.Visible = ElementInfo.Visible ~= false

        if ElementInfo.SubButton then
            ElementInfo.Base.Visible = ElementInfo.Visible
            ElementInfo.SubButton.Base.Visible = ElementInfo.SubButton.Visible
        end
    end

    for _, Depbox in Box.DependencyBoxes do
        RestoreDepbox(Depbox)
    end

    Box.Holder.Visible = Box.Visible
    if Box.Visible then
        Box:Resize()
    end
end

--// Pop Out
function SyncPopOutVisibility(Box: any)
    if not Box.PopOutFloat then
        return
    end

    Box.PopOutFloat.Visible = Box.BoxHolder.Visible ~= false and Box.Visible ~= false
end

local function RegisterPopOutClone(Source: Instance, Clone: Instance)
    local SourceProps = Library.Registry[Source]
    if SourceProps then
        local CloneProps = {}
        for Property, Index in SourceProps do
            if Property ~= "FontFace" then
                CloneProps[Property] = Index
            end
        end
        if next(CloneProps) then
            Library.Registry[Clone] = CloneProps
        end
    end

    local SourceChildren = Source:GetChildren()
    local CloneChildren = Clone:GetChildren()
    for Index = 1, math.min(#SourceChildren, #CloneChildren) do
        RegisterPopOutClone(SourceChildren[Index], CloneChildren[Index])
    end
end

local function DimPopOutClone(Root: GuiObject)
    for _, Descendant in Root:QueryDescendants("TextLabel, TextButton, TextBox") do
        Descendant.TextTransparency = math.max(Descendant.TextTransparency, 0.45)
    end

    for _, Descendant in Root:QueryDescendants("ImageLabel, ImageButton") do
        Descendant.ImageTransparency = math.max(Descendant.ImageTransparency, 0.45)
    end

    for _, Descendant in Root:QueryDescendants("GuiButton") do
        Descendant.Active = false
        Descendant.AutoButtonColor = false
    end
end

local function IsScreenPointOutsideMain(Point: Vector2): boolean
    local MainFrame = Library.Window and Library.Window.MainFrame
    if not MainFrame or not Library.Toggled or not MainFrame.Visible then
        return true
    end

    return not Library:MouseIsOverFrame(MainFrame, Point)
end

local function GetTopFloatAt(Point: Vector2): GuiObject?
    local Best: GuiObject? = nil
    local BestOrder = -math.huge
    local Floats = Library.Floats

    for _, Surface in Library.DraggableElements do
        if not Surface or not Surface.Parent or not Surface.Visible then
            continue
        end
        if Floats and Surface.Parent ~= Floats then
            continue
        end
        if not Library:MouseIsOverFrame(Surface, Point) then
            continue
        end

        local SiblingIndex = tonumber(select(2, pcall(function() return Surface:GetSiblingIndex() end))) or 0
        local Order = Surface.ZIndex * 100000 + SiblingIndex
        if Order >= BestOrder then
            BestOrder = Order
            Best = Surface
        end
    end

    return Best
end

local function GetPopOutBodyMaxHeight(Box: any, Reserved: number): number
    local Float = Box.PopOutFloat
    local ScreenGui = Library.ScreenGui
    if not Float or not ScreenGui then
        return math.huge
    end

    local Gap = 12 * Library.DPIScale
    local MaxBottom = ScreenGui.AbsolutePosition.Y + ScreenGui.AbsoluteSize.Y - Gap
    local Available = math.min(MaxBottom - Float.AbsolutePosition.Y, ScreenGui.AbsoluteSize.Y * 0.9)
    local ScreenMax = math.max(0, Available / Library.DPIScale - Reserved)

    local CustomMax = Box.PopOutMaxHeight
    if typeof(CustomMax) == "number" then
        return math.min(ScreenMax, math.max(0, CustomMax))
    end

    return ScreenMax
end

--// Search
local function ApplySearchToTab(Tab, Search)
    if not Tab then
        return false, 0
    end

    local HasVisible = false
    local BestScore = 0

    --// If the Tab itself matches Search (by name/description), don't filter out its contents -- pull everything in the Tab along with it \\--
    local TabMatches = TryFuzzyMatch(Tab.Name, Search) or TryFuzzyMatch(Tab.Description, Search)
    BestScore = math.max(BestScore, FuzzyMatchScore(Tab.Name, Search), FuzzyMatchScore(Tab.Description, Search))

    for _, Groupbox in Tab.Groupboxes do
        if Groupbox.Visible == false then
            continue
        end

        --// Optional: matching the Groupbox's own name/description reveals every element inside it, without needing each one to match too
        local GroupboxMatches = TabMatches or (TryFuzzyMatch(Groupbox.Name, Search) or TryFuzzyMatch(Groupbox.Description, Search))
        BestScore = math.max(BestScore, FuzzyMatchScore(Groupbox.Name, Search), FuzzyMatchScore(Groupbox.Description, Search))

        local VisibleElements = 0
        for _, ElementInfo in Groupbox.Elements do
            if ElementInfo.Type == "Divider" then
                ElementInfo.Holder.Visible = false
                continue
            elseif ElementInfo.SubButton then
                --// Check if any of the Buttons Name matches with Search
                local Visible = false
                if MatchesSearch(ElementInfo, Search, GroupboxMatches) and ElementInfo.Visible then
                    Visible = true
                    BestScore = math.max(BestScore, FuzzyMatchScore(ElementInfo.Text, Search))
                else
                    ElementInfo.Base.Visible = false
                end

                if MatchesSearch(ElementInfo.SubButton, Search, GroupboxMatches) and ElementInfo.SubButton.Visible then
                    Visible = true
                    BestScore = math.max(BestScore, FuzzyMatchScore(ElementInfo.SubButton.Text, Search))
                else
                    ElementInfo.SubButton.Base.Visible = false
                end

                ElementInfo.Holder.Visible = Visible
                if Visible then
                    VisibleElements += 1
                end

                continue
            end

            --// Check if Search matches Element's Name and if Element is Visible
            if ElementInfo.Text and MatchesSearch(ElementInfo, Search, GroupboxMatches) and ElementInfo.Visible then
                ElementInfo.Holder.Visible = true
                VisibleElements += 1
                BestScore = math.max(BestScore, FuzzyMatchScore(ElementInfo.Text, Search))
            else
                ElementInfo.Holder.Visible = false
            end
        end

        for _, Depbox in Groupbox.DependencyBoxes do
            if not Depbox.Visible then
                continue
            end

            local DepVisible, DepScore = CheckDepbox(Depbox, Search, GroupboxMatches)
            VisibleElements += DepVisible
            if DepScore > BestScore then
                BestScore = DepScore
            end
        end

        --// Update Groupbox Size and Visibility if found any element
        if VisibleElements > 0 then
            QueueResize(Groupbox)
            HasVisible = true
        end
        Groupbox.BoxHolder.Visible = VisibleElements > 0
        SyncPopOutVisibility(Groupbox)
    end

    for _, Tabbox in Tab.Tabboxes do
        local VisibleTabs = 0
        local VisibleElements = {}
        local SubTabScores = {}

        for _, SubTab in Tabbox.Tabs do
            VisibleElements[SubTab] = 0

            --// Optional: matching a Tabbox sub-tab's own name reveals every element inside it, without needing each one to match too
            local SubTabMatches = TabMatches or TryFuzzyMatch(SubTab.Name, Search)
            local SubScore = FuzzyMatchScore(SubTab.Name, Search)
            BestScore = math.max(BestScore, SubScore)

            for _, ElementInfo in SubTab.Elements do
                if ElementInfo.Type == "Divider" then
                    ElementInfo.Holder.Visible = false
                    continue
                elseif ElementInfo.SubButton then
                    --// Check if any of the Buttons Name matches with Search
                    local Visible = false
                    if MatchesSearch(ElementInfo, Search, SubTabMatches) and ElementInfo.Visible then
                        Visible = true
                        local ElementScore = FuzzyMatchScore(ElementInfo.Text, Search)
                        SubScore = math.max(SubScore, ElementScore)
                        BestScore = math.max(BestScore, ElementScore)
                    else
                        ElementInfo.Base.Visible = false
                    end

                    if MatchesSearch(ElementInfo.SubButton, Search, SubTabMatches) and ElementInfo.SubButton.Visible then
                        Visible = true
                        local ElementScore = FuzzyMatchScore(ElementInfo.SubButton.Text, Search)
                        SubScore = math.max(SubScore, ElementScore)
                        BestScore = math.max(BestScore, ElementScore)
                    else
                        ElementInfo.SubButton.Base.Visible = false
                    end

                    ElementInfo.Holder.Visible = Visible
                    if Visible then
                        VisibleElements[SubTab] += 1
                    end

                    continue
                end

                --// Check if Search matches Element's Name and if Element is Visible
                if ElementInfo.Text and MatchesSearch(ElementInfo, Search, SubTabMatches) and ElementInfo.Visible then
                    ElementInfo.Holder.Visible = true
                    VisibleElements[SubTab] += 1
                    local ElementScore = FuzzyMatchScore(ElementInfo.Text, Search)
                    SubScore = math.max(SubScore, ElementScore)
                    BestScore = math.max(BestScore, ElementScore)
                else
                    ElementInfo.Holder.Visible = false
                end
            end

            for _, Depbox in SubTab.DependencyBoxes do
                if not Depbox.Visible then
                    continue
                end

                local DepVisible, DepScore = CheckDepbox(Depbox, Search, SubTabMatches)
                VisibleElements[SubTab] += DepVisible
                SubScore = math.max(SubScore, DepScore)
                BestScore = math.max(BestScore, DepScore)
            end

            SubTabScores[SubTab] = SubScore
        end

        local BestSubTab = nil
        local BestSubScore = -1

        for SubTab, Visible in VisibleElements do
            SubTab.ButtonHolder.Visible = Visible > 0
            if Visible > 0 then
                VisibleTabs += 1
                HasVisible = true

                local SubScore = SubTabScores[SubTab] or 0
                if SubScore > BestSubScore then
                    BestSubScore = SubScore
                    BestSubTab = SubTab
                end
            end
        end

        local ActiveSubTab = Tabbox.ActiveTab
        local ActiveSubVisible = ActiveSubTab and (VisibleElements[ActiveSubTab] or 0) > 0
        local ActiveSubScore = ActiveSubTab and (SubTabScores[ActiveSubTab] or -1) or -1

        if ActiveSubVisible and ActiveSubScore >= BestSubScore then
            ActiveSubTab:Resize()
        elseif BestSubTab then
            BestSubTab:Show()
        end

        --// Update Tabbox Visibility if any visible
        Tabbox.BoxHolder.Visible = VisibleTabs > 0
        SyncPopOutVisibility(Tabbox)
    end

    return HasVisible, BestScore
end

local function ResetTab(Tab)
    if not Tab then
        return
    end

    for _, Groupbox in Tab.Groupboxes do
        for _, ElementInfo in Groupbox.Elements do
            ElementInfo.Holder.Visible = ElementInfo.Visible ~= false

            if ElementInfo.SubButton then
                ElementInfo.Base.Visible = ElementInfo.Visible
                ElementInfo.SubButton.Base.Visible = ElementInfo.SubButton.Visible
            end
        end

        for _, Depbox in Groupbox.DependencyBoxes do
            RestoreDepbox(Depbox)
        end

        QueueResize(Groupbox)
        Groupbox.BoxHolder.Visible = Groupbox.Visible ~= false
        SyncPopOutVisibility(Groupbox)
    end

    for _, Tabbox in Tab.Tabboxes do
        for _, SubTab in Tabbox.Tabs do
            for _, ElementInfo in SubTab.Elements do
                ElementInfo.Holder.Visible = ElementInfo.Visible ~= false

                if ElementInfo.SubButton then
                    ElementInfo.Base.Visible = ElementInfo.Visible
                    ElementInfo.SubButton.Base.Visible = ElementInfo.SubButton.Visible
                end
            end

            for _, Depbox in SubTab.DependencyBoxes do
                RestoreDepbox(Depbox)
            end

            SubTab.ButtonHolder.Visible = true
        end

        if Tabbox.ActiveTab then
            Tabbox.ActiveTab:Resize()
        end
        Tabbox.BoxHolder.Visible = true
        SyncPopOutVisibility(Tabbox)
    end
end

function Library:UpdateSearch(SearchText)
    Library.SearchText = SearchText

    local TabsToSearch = {}
    for _, Tab in Library.Tabs do
        if typeof(Tab) == "table" and not Tab.IsKeyTab and not Tab.IsCustomTab and not Tab.HasSubTabs then
            table.insert(TabsToSearch, Tab)
        end
    end

    for _, Tab in TabsToSearch do
        ResetTab(Tab)
    end

    local Search = NormalizeSearch(LowerText(SearchText))
    if Trim(Search) == "" then
        Library.Searching = false
        Library.LastSearchTab = nil
        return
    end
    if not Library.GlobalSearch and Library.ActiveTab and Library.ActiveTab.IsKeyTab then
        Library.Searching = false
        Library.LastSearchTab = nil
        return
    end

    Library.Searching = true

    local BestTab = nil
    local BestScore = -1
    local ActiveScore = -1
    local ActiveHasVisible = false
    local CurrentTab = Library.ActiveTab and (Library.ActiveTab.ActiveSubTab or Library.ActiveTab)

    for _, Tab in TabsToSearch do
        local HasVisible, Score = ApplySearchToTab(Tab, Search)
        if not HasVisible then
            continue
        end

        if Tab == CurrentTab then
            ActiveHasVisible = true
            ActiveScore = Score
        end
        if Score > BestScore then
            BestScore = Score
            BestTab = Tab
        end
    end

    if not Library.GlobalSearch then
        for _, Tab in TabsToSearch do
            if Tab ~= BestTab then
                ResetTab(Tab)
            end
        end
    end

    local StayOnActive = ActiveHasVisible and ActiveScore >= BestScore
    if StayOnActive and Library.ActiveTab then
        Library.ActiveTab:RefreshSides()
    elseif BestTab then
        local SearchMarker = SearchText
        task.defer(function()
            if Library.SearchText ~= SearchMarker then
                return
            end

            local Current = Library.ActiveTab and (Library.ActiveTab.ActiveSubTab or Library.ActiveTab)
            if Current ~= BestTab then
                BestTab:Show()
            elseif Library.ActiveTab then
                Library.ActiveTab:RefreshSides()
            end
        end)
    end

    Library.LastSearchTab = nil
end

function Library:AddToRegistry(Instance, Properties)
    Library.Registry[Instance] = Properties
end

function Library:RemoveFromRegistry(Instance)
    Library.Registry[Instance] = nil
end

function Library:UpdateColorsUsingRegistry()
    for Instance, Properties in Library.Registry do
        for Property, Index in Properties do
            local SchemeValue = GetSchemeValue(Index)

            if SchemeValue or typeof(Index) == "function" then
                Instance[Property] = SchemeValue or Index()
            end
        end
    end
end

function Library:SetDPIScale(DPIScale: number)
    Library.DPIScale = DPIScale / 100
    Library.MinSize = Library.OriginalMinSize * Library.DPIScale

    for _, UIScale in Library.Scales do
        UIScale.Scale = Library.DPIScale - (tonumber(Library.ScalesOffset[UIScale]) or 0)
    end

    for _, Option in Options do
        if Option.Type == "Dropdown" then
            Option:RecalculateListSize()
            Option:RefreshPool()
        end
    end

    for _, Notification in Library.Notifications do
        Notification:Resize()
    end
end

function Library:GiveSignal(Connection: RBXScriptConnection | RBXScriptSignal)
    local ConnectionType = typeof(Connection)
    if Connection and (ConnectionType == "RBXScriptConnection" or ConnectionType == "RBXScriptSignal") then
        table.insert(Library.Signals, Connection)
    end

    return Connection
end

function IsValidCustomIcon(Icon: string)
    return typeof(Icon) == "string" and (Icon:match("^rbxasset://textures/") or Icon:match("roblox%.com/asset/%?id=") or Icon:match("rbxthumb://type="))
end

local function IsCustomAssetIcon(Icon: string, IncludeAssetId: boolean)
    return typeof(Icon) == "string" and (Icon:match("^content://") or (Icon:match("^rbxasset://%x+/") or Icon:match("^rbxasset://[^/]+/")) or (IncludeAssetId == true and Icon:match("^rbxassetid://")))
end

type Icon = {
    Url: string,
    Id: number,
    IconName: string,
    ImageRectOffset: Vector2,
    ImageRectSize: Vector2,
    FontFace: Font?,
    Text: string?,
    Custom: boolean?,
}

type IconModule = {
    Icons: { string },
    GetAsset: (Name: string) -> Icon?,
}

local FetchIcons = false
local Icons: IconModule | nil = nil

function Library:GetIcon(IconName: string): Icon?
    if not FetchIcons or not Icons then
        return nil
    end

    local Success, Icon = pcall(Icons.GetAsset, IconName)
    return if Success then Icon else nil
end

function Library:GetCustomIcon(IconName: string): any
    if not IconName then
        return nil
    end

    if tonumber(IconName) then
        IconName = string.format("rbxassetid://%s", tostring(IconName))
    end

    if IsCustomAssetIcon(IconName, true) then
        return {
            Url = IconName,
            ImageRectOffset = Vector2.zero,
            ImageRectSize = Vector2.zero,
        }
    elseif IsValidCustomIcon(IconName) then
        return {
            Url = IconName,
            ImageRectOffset = Vector2.zero,
            ImageRectSize = Vector2.zero,
            Custom = true,
        }
    end

    local LucideIcon = Library:GetIcon(IconName)
    if LucideIcon then
        return LucideIcon
    end

    return nil
end

local OxeSemanticIcons = {
    { "home", "house" },
    { "main", "house" },
    { "combat", "swords" },
    { "aim", "crosshair" },
    { "visual", "eye" },
    { "render", "eye" },
    { "player", "user-round" },
    { "character", "user-round" },
    { "movement", "footprints" },
    { "world", "globe" },
    { "environment", "globe" },
    { "settings", "settings-2" },
    { "config", "sliders-horizontal" },
    { "utility", "wrench" },
    { "misc", "grid-2x2" },
    { "debug", "bug" },
    { "about", "info" },
    { "info", "info" },
    { "layout", "panels-top-left" },
    { "window", "panels-top-left" },
    { "control", "sliders-horizontal" },
    { "input", "keyboard" },
    { "selection", "list-filter" },
    { "audio", "volume-2" },
    { "sound", "volume-2" },
    { "network", "radio-tower" },
    { "performance", "gauge" },
    { "profile", "user-round" },
    { "security", "shield" },
    { "visuals", "eye" },
}

local function GetOxeSemanticIcon(Name: any, Fallback: string?): string
    local Normalized = string.lower(tostring(Name or ""))
    for _, Entry in OxeSemanticIcons do
        if string.find(Normalized, Entry[1], 1, true) then
            return Entry[2]
        end
    end
    return Fallback or "layers-3"
end

function Library:Validate(Table: { [string]: any }, Template: { [string]: any }): { [string]: any }
    if typeof(Table) ~= "table" then
        return Template
    end

    for k, v in Template do
        if typeof(k) == "number" then
            continue
        end

        if typeof(v) == "table" then
            Table[k] = Library:Validate(Table[k], v)
        elseif Table[k] == nil then
            Table[k] = v
        end
    end

    return Table
end

--// Creator Functions \\--
local function FillInstance(Table: { [string]: any }, Instance: GuiObject)
    local ThemeProperties = Library.Registry[Instance] or {}

    for key, value in Table do
        if key == "Parent" then
            continue
        end

        if key ~= "Text" then
            local SchemeValue = GetSchemeValue(value)

            if SchemeValue or typeof(value) == "function" then
                ThemeProperties[key] = value
                value = SchemeValue or value()
            else
                ThemeProperties[key] = nil
            end
        end

        Instance[key] = value
    end

    if next(ThemeProperties) ~= nil then
        Library.Registry[Instance] = ThemeProperties
    end

    if Table.Parent ~= nil then
        Instance.Parent = Table.Parent
    end
end

local function New(ClassName: string, Properties: { [string]: any }): any
    local Instance = Instance.new(ClassName)

    if Templates[ClassName] then
        FillInstance(Templates[ClassName], Instance)
    end

    if Properties["Parent"] and not Properties["ZIndex"] then
        pcall(function()
            Instance.ZIndex = Properties.Parent.ZIndex
        end)
    end

    FillInstance(Properties, Instance)
    return Instance
end

--// Icon Instances \\--
local IconTextProperties = { ImageColor3 = "TextColor3", ImageTransparency = "TextTransparency" }
local IconSharedProperties = { "Name", "AnchorPoint", "Position", "Size", "SizeConstraint", "LayoutOrder", "ZIndex", "Visible", "Rotation", "ImageColor3", "ImageTransparency" }

local function IconProperties(ClassName: string, Properties: { [string]: any }): { [string]: any }
    if ClassName ~= "TextLabel" and ClassName ~= "TextButton" then
        return Properties
    end

    local Mapped: { [string]: any } = {}
    for Property, Value in Properties do
        Mapped[IconTextProperties[Property] or Property] = Value
    end

    return Mapped
end

local function IsFontIcon(Icon: Icon?): boolean
    return Icon ~= nil and Icon.FontFace ~= nil
end

local function ImageContent(Icon: Icon?): { [string]: any }
    return {
        Image = Icon and Icon.Url or "",
        ImageRectOffset = Icon and Icon.ImageRectOffset or Vector2.zero,
        ImageRectSize = Icon and Icon.ImageRectSize or Vector2.zero,
    }
end

local function SetIconProperties(Target: GuiObject, Properties: { [string]: any })
    FillInstance(IconProperties(Target.ClassName, Properties), Target)
end

local function TweenIcon(Target: GuiObject, Properties: { [string]: any }): Tween
    local Tween = TweenService:Create(Target, Library.TweenInfo, IconProperties(Target.ClassName, Properties))
    Tween:Play()

    return Tween
end

function Library:CreateIcon(Icon: Icon?, Properties: { [string]: any }?, IsButton: boolean?): GuiObject
    local IsFont = IsFontIcon(Icon)
    local ClassName = (if IsFont then "Text" else "Image") .. (if IsButton then "Button" else "Label")

    local Merged: { [string]: any } = {
        BackgroundTransparency = 1,
        ImageColor3 = Color3.new(1, 1, 1),
    }

    if not IsFont then
        Merged.ScaleType = Enum.ScaleType.Fit
    end

    if Properties then
        for Property, Value in Properties do
            Merged[Property] = Value
        end
    end

    return Library:ApplyIcon(New(ClassName, IconProperties(ClassName, Merged)), Icon)
end

function Library:ApplyIcon(Target: GuiObject, Icon: Icon?): GuiObject
    local IsFont = IsFontIcon(Icon)
    local IsText = Target:IsA("TextLabel") or Target:IsA("TextButton")

    if IsFont ~= IsText then
        local Theme = Library.Registry[Target] or {}
        local Properties: { [string]: any } = { Parent = Target.Parent }

        for _, Property in IconSharedProperties do
            local Source = if IsText then IconTextProperties[Property] or Property else Property
            Properties[Property] = if Theme[Source] ~= nil then Theme[Source] else (Target :: any)[Source]
        end

        local Replacement = Library:CreateIcon(Icon, Properties, Target:IsA("GuiButton"))
        Library:RemoveFromRegistry(Target)
        Target:Destroy()

        return Replacement
    end

    if IsFont and Icon then
        FillInstance({
            FontFace = Icon.FontFace,
            RichText = false,
            Text = Icon.Text,
            TextScaled = true,
        }, Target)

        if not Target:FindFirstChild("IconPadding") then
            New("UIPadding", {
                Name = "IconPadding",
                PaddingLeft = UDim.new(-0.5, -0.5),
                PaddingRight = UDim.new(-0.5, 0),
                Parent = Target,
            })
        end
    else
        FillInstance(ImageContent(Icon), Target)
    end

    return Target
end

--// DEPRECATED
function Library:ApplyLucideIcon(ImageGui: ImageLabel | ImageButton, Icon: Icon, Rotation: number?)
    warn("Oxe:ApplyLucideIcon is deprecated, please use Oxe:CreateIcon or Oxe:ApplyIcon instead.")

    ImageGui.Rotation = Rotation or ImageGui.Rotation
    FillInstance(ImageContent(Icon), ImageGui)
end

--// Main Instances \\-
local function SafeParentUI(Instance: Instance, Parent: Instance | () -> Instance)
    local success, _error = pcall(function()
        if not Parent then
            Parent = CoreGui
        end

        local DestinationParent
        if typeof(Parent) == "function" then
            DestinationParent = Parent()
        else
            DestinationParent = Parent
        end

        Instance.Parent = DestinationParent
    end)

    if not (success and Instance.Parent) then
        Instance.Parent = Library.LocalPlayer:WaitForChild("PlayerGui", math.huge)
    end
end

local function ParentUI(UI: Instance, SkipHiddenUI: boolean?)
    if SkipHiddenUI then
        SafeParentUI(UI, CoreGui)
        return
    end

    pcall(protectgui, UI)
    SafeParentUI(UI, gethui)
end

local function SetAlwaysOnTop(Gui: ScreenGui, Enabled: boolean)
    if not Gui then
        return
    end

    pcall(function()
        if sethiddenproperty then
            sethiddenproperty(Gui, "OnTopOfCoreBlur", Enabled)
        elseif setscriptable then
            setscriptable(Gui, "OnTopOfCoreBlur", true)
            Gui.OnTopOfCoreBlur = Enabled
            setscriptable(Gui, "OnTopOfCoreBlur", false)
        end
    end)
end

local ScreenGui = New("ScreenGui", {
    Name = "Oxe",
    DisplayOrder = 998,
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})
ParentUI(ScreenGui)
Library.ScreenGui = ScreenGui

ScreenGui.DescendantRemoving:Connect(function(Instance)
    task.defer(function()
        if Instance.Parent and Instance:IsDescendantOf(ScreenGui) then
            return
        end

        Library:RemoveFromRegistry(Instance)
    end)
end)

local ModalElement = New("TextButton", {
    BackgroundTransparency = 1,
    Modal = false,
    Size = UDim2.fromScale(0, 0),
    AnchorPoint = Vector2.zero,
    Text = "",
    ZIndex = -999,
    Parent = ScreenGui,
})

--// Floats and Overlays
local Floats = New("Frame", {
    BackgroundTransparency = 1,
    Size = UDim2.fromScale(1, 1),
    ZIndex = 10,
    Active = false,
    Parent = ScreenGui,
})

local Overlay = New("Frame", {
    BackgroundTransparency = 1,
    Size = UDim2.fromScale(1, 1),
    ZIndex = 20,
    Active = false,
    Parent = ScreenGui,
})

Library.Floats = Floats
Library.Overlay = Overlay

--// Native Cursor Policy
-- Oxe intentionally does not draw a replacement cursor, hide Roblox's cursor,
-- or write to UserInputService.MouseBehavior. This avoids camera/mouse snaps in first person.
--// Notification \\--
local NotificationArea
local NotifyOrder = {}
do
    NotificationArea = New("Frame", {
        AnchorPoint = Vector2.new(1, 0),
        BackgroundTransparency = 1,
        Position = UDim2.new(1, -6, 0, 6),
        Size = UDim2.new(0, 300, 1, -6),
        ZIndex = 200,
        Parent = ScreenGui,
    })
    table.insert(
        Library.Scales,
        New("UIScale", {
            Parent = NotificationArea,
        })
    )
end

--// Icons \\--
local CheckIcon, ArrowIcon, ResizeIcon, KeyIcon, MoveIcon, PopOutIcon, CloseIcon, SettingsIcon
function Library:SetIconModule(module: IconModule)
    FetchIcons = true
    Icons = module

    CheckIcon = Library:GetIcon("check")
    ArrowIcon = Library:GetIcon("chevron-up")
    ResizeIcon = Library:GetIcon("move-diagonal-2")
    KeyIcon = Library:GetIcon("key")
    MoveIcon = Library:GetIcon("move")
    PopOutIcon = Library:GetIcon("square-arrow-down-left")
    CloseIcon = Library:GetIcon("x")
    SettingsIcon = Library:GetIcon("settings")
end

local OnlineFetchIcons, OnlineIcons = pcall(function()
    return (loadstring(
        game:HttpGet("https://raw.githubusercontent.com/notpoiu/Molto/refs/heads/main/source.lua")
    ) :: () -> IconModule)()
end)
do
    if OnlineFetchIcons and OnlineIcons then
        OnlineIcons.SetProvider("lucide")
        Library:SetIconModule(OnlineIcons)
    else
        OnlineFetchIcons, OnlineIcons = pcall(function()
            return (loadstring(
                game:HttpGet("https://raw.githubusercontent.com/notpoiu/lucide-roblox-direct/refs/heads/main/source.lua")
            ) :: () -> IconModule)()
        end)
        
        if OnlineFetchIcons and OnlineIcons then
            Library:SetIconModule(OnlineIcons)
        end
    end
end

--// Cursor Compatibility
Library.Cursor = {}

function Library.Cursor:ResetCross() end
function Library.Cursor:ResetIcon() end
function Library.Cursor:ResetCursor() end
function Library.Cursor:ChangeCrossColor(Color: Color3) end
function Library.Cursor:ChangeIcon(ImageId: string) end
function Library.Cursor:ChangeIconColor(Color: Color3) end
function Library.Cursor:ChangeIconSize(Size: UDim2) end

function Library:ChangeCursorCrossColor(Color: Color3)
    warn("Oxe: custom cursor rendering is disabled; Roblox's native cursor is preserved.")
end

function Library:ResetCursorCross() end
function Library:ChangeCursorIcon(ImageId: string)
    warn("Oxe: custom cursor rendering is disabled; Roblox's native cursor is preserved.")
end
function Library:ChangeCursorIconColor(Color: Color3) end
function Library:ChangeCursorIconSize(Size: UDim2) end
function Library:ResetCursorIcon() end

--// Colors \\--
function Library:GetBetterColor(Color: Color3, Add: number): Color3
    Add = Add * (Library.IsLightTheme and -4 or 2)
    return Color3.fromRGB(
        math.clamp(Color.R * 255 + Add, 0, 255),
        math.clamp(Color.G * 255 + Add, 0, 255),
        math.clamp(Color.B * 255 + Add, 0, 255)
    )
end

function Library:GetLighterColor(Color: Color3): Color3
    local H, S, V = Color:ToHSV()
    return Color3.fromHSV(H, math.max(0, S - 0.1), math.min(1, V + 0.1))
end

function Library:GetDarkerColor(Color: Color3): Color3
    local H, S, V = Color:ToHSV()
    return Color3.fromHSV(H, S, V / 2)
end

function Library:GetKeyString(KeyCode: Enum.KeyCode)
    if KeyCode.EnumType == Enum.KeyCode and KeyCode.Value > 33 and KeyCode.Value < 127 then
        return string.char(KeyCode.Value)
    end

    return KeyCode.Name
end

function Library:GetTextBounds(Text: string, Font: Font, Size: number, Width: number?): (number, number)
    local Scale = Library.DPIScale
    local Params = Instance.new("GetTextBoundsParams")
    Params.Text = Text
    Params.RichText = true
    Params.Font = Font
    Params.Size = Size * Scale
    if Width then
        Params.Width = Width * Scale
    else
        Params.Width = workspace.CurrentCamera.ViewportSize.X - 32
    end

    local Bounds = TextService:GetTextBoundsAsync(Params)
    return math.ceil(Bounds.X / Scale), math.ceil(Bounds.Y / Scale)
end

function Library:MouseIsOverFrame(Frame: GuiObject, Mouse: Vector2): boolean
    local AbsPos, AbsSize = Frame.AbsolutePosition, Frame.AbsoluteSize
    return Mouse.X >= AbsPos.X
        and Mouse.X <= AbsPos.X + AbsSize.X
        and Mouse.Y >= AbsPos.Y
        and Mouse.Y <= AbsPos.Y + AbsSize.Y
end

function Library:IsInsideFrame(ParentFrame: GuiObject, Frame: GuiObject)
    local GuiPos = Frame.AbsolutePosition
    local GuiSize = Frame.AbsoluteSize

    local FramePos = ParentFrame.AbsolutePosition
    local FrameSize = ParentFrame.AbsoluteSize

    return GuiPos.X >= FramePos.X
        and GuiPos.X + GuiSize.X <= FramePos.X + FrameSize.X
        and GuiPos.Y >= FramePos.Y
        and GuiPos.Y + GuiSize.Y <= FramePos.Y + FrameSize.Y
end

function Library:SafeCallback(Func: (...any) -> ...any, ...: any)
    if not (Func and typeof(Func) == "function") then
        return
    end

    local Result = table.pack(xpcall(Func, function(Error)
        task.defer(error, debug.traceback(Error, 2))
        if Library.NotifyOnError and Library.Notify then
            Library:Notify(Error)
        end

        return Error
    end, ...))

    if not Result[1] then
        return nil
    end

    return table.unpack(Result, 2, Result.n)
end

function GetOverlappingDraggable(UI: GuiObject, TargetPos: Vector2?)
    local Pos1 = TargetPos or UI.AbsolutePosition
    local Size1 = UI.AbsoluteSize

    for _, Other in ipairs(Library.DraggableElements) do
        if Other == UI or not Other.Visible or not Other.Parent then
            continue
        end

        local Pos2 = Other.AbsolutePosition
        local Size2 = Other.AbsoluteSize

        if Pos1.X < Pos2.X + Size2.X and
            Pos1.X + Size1.X > Pos2.X and
            Pos1.Y < Pos2.Y + Size2.Y and
            Pos1.Y + Size1.Y > Pos2.Y then
            return Other
        end
    end

    return nil
end

function GetNonOverlappingPosition(UI: GuiObject, StartPos: UDim2?)
    local ScreenSize = (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1920, 1080)) - Vector2.new(100, 100)
    local Start = StartPos and Vector2.new(StartPos.X.Offset, StartPos.Y.Offset) or Vector2.new(6, 6)
    local Padding = 6

    local CurrentX = Start.X
    local CurrentY = Start.Y

    local Size = UI.AbsoluteSize
    if Size.X == 0 and Size.Y == 0 then
        RunService.RenderStepped:Wait()
        Size = UI.AbsoluteSize
    end

    if Size.X == 0 then Size = Vector2.new(150, 40) end

    local MaxXInColumn = Size.X

    while true do
        local Obstacle = GetOverlappingDraggable(UI, Vector2.new(CurrentX, CurrentY))
        if not Obstacle then
            break
        end

        if Obstacle.AbsoluteSize.X > MaxXInColumn then
            MaxXInColumn = Obstacle.AbsoluteSize.X
        end

        local NextY = Obstacle.AbsolutePosition.Y + Obstacle.AbsoluteSize.Y + Padding
        if NextY + Size.Y > ScreenSize.Y - Padding then
            local NextX = CurrentX + MaxXInColumn + Padding

            if NextX + Size.X > ScreenSize.X - Padding then
                break
            end

            CurrentY = Start.Y
            CurrentX = NextX
            MaxXInColumn = Size.X
        else
            CurrentY = NextY
        end
    end

    return UDim2.fromOffset(CurrentX, CurrentY)
end

function PositionDraggable(UI: GuiObject, StartPos: UDim2?)
    UI.Position = GetNonOverlappingPosition(UI, StartPos)
end

--// Window Snapping \\--
local function GetCoreGuiInset(): (Vector2, Vector2)
    local Success, TopLeft, BottomRight = pcall(function()
        return GuiService:GetGuiInset()
    end)

    if Success and TopLeft and BottomRight then
        return TopLeft, BottomRight
    end

    return Vector2.zero, Vector2.zero
end

local function GetSnapEdges(ElemSize: Vector2, ViewportSize: Vector2, Margin: number, AvoidCoreGui: boolean)
    local SafeMin, SafeMax = Vector2.zero, ViewportSize

    if AvoidCoreGui then
        local TopLeftInset, BottomRightInset = GetCoreGuiInset()
        SafeMin = TopLeftInset
        SafeMax = ViewportSize - BottomRightInset
    end

    local TargetsX = {
        LeftEdge = SafeMin.X + Margin,
        Center = SafeMin.X + (SafeMax.X - SafeMin.X - ElemSize.X) / 2,
        RightEdge = SafeMax.X - ElemSize.X - Margin,
    }
    local TargetsY = {
        TopEdge = SafeMin.Y + Margin,
        Center = SafeMin.Y + (SafeMax.Y - SafeMin.Y - ElemSize.Y) / 2,
        BottomEdge = SafeMax.Y - ElemSize.Y - Margin,
    }

    return TargetsX, TargetsY
end

local function GetClosestSnapTarget(Value: number, Targets: { [string]: number }, Distance: number): (number?, string?)
    local ClosestName, ClosestValue, ClosestDist = nil, nil, Distance

    for Name, Target in Targets do
        local Dist = math.abs(Value - Target)
        if Dist <= ClosestDist then
            ClosestDist = Dist
            ClosestName = Name
            ClosestValue = Target
        end
    end

    return ClosestValue, ClosestName
end

local function GetSnapGuideOffset(Name: string, SnappedValue: number, ElemDimension: number): number
    if Name == "RightEdge" or Name == "BottomEdge" then
        return SnappedValue + ElemDimension
    elseif Name == "Center" then
        return SnappedValue + ElemDimension / 2
    end

    return SnappedValue -- LeftEdge / TopEdge
end

function Library:MakeDraggable(
    UI: GuiObject,
    DragFrame: GuiObject,
    IgnoreToggled: boolean?,
    IsMainWindow: boolean?,
    SnapConfig: { Enabled: boolean, Distance: number?, Margin: number?, AvoidCoreGui: boolean? }?
)
    local StartPos
    local FramePos
    local Dragging = false
    local Changed
    local InputBegan
    local InputChanged

    local SnapGuideX, SnapGuideY

    local function GetSnapGuides()
        if not SnapGuideX then
            SnapGuideX = New("Frame", {
                BackgroundColor3 = "AccentColor",
                BackgroundTransparency = 0.25,
                BorderSizePixel = 0,
                AnchorPoint = Vector2.new(0.5, 0),
                Size = UDim2.new(0, 2, 1, 0),
                Visible = false,
                ZIndex = 10000,
                Parent = ScreenGui,
            })
        end

        if not SnapGuideY then
            SnapGuideY = New("Frame", {
                BackgroundColor3 = "AccentColor",
                BackgroundTransparency = 0.25,
                BorderSizePixel = 0,
                AnchorPoint = Vector2.new(0, 0.5),
                Size = UDim2.new(1, 0, 0, 2),
                Visible = false,
                ZIndex = 10000,
                Parent = ScreenGui,
            })
        end

        return SnapGuideX, SnapGuideY
    end

    local function HideSnapGuides()
        if SnapGuideX then
            SnapGuideX.Visible = false
        end
        if SnapGuideY then
            SnapGuideY.Visible = false
        end
    end

    InputBegan = DragFrame.InputBegan:Connect(function(Input: InputObject)
        if not IsClickInput(Input) or IsMainWindow and Library.CantDragForced then
            return
        end

        StartPos = Input.Position
        FramePos = UI.Position
        Dragging = true

        Changed = Input.Changed:Connect(function()
            if Input.UserInputState ~= Enum.UserInputState.End then
                return
            end

            Dragging = false
            HideSnapGuides()

            if Changed and Changed.Connected then
                Changed:Disconnect()
                Changed = nil
            end
        end)
    end)

    InputChanged = UserInputService.InputChanged:Connect(function(Input: InputObject)
        if
            (not IgnoreToggled and not Library.Toggled)
            or (IsMainWindow and Library.CantDragForced)
            or not (ScreenGui and ScreenGui.Parent)
        then
            Dragging = false
            HideSnapGuides()

            if Changed and Changed.Connected then
                Changed:Disconnect()
                Changed = nil
            end

            return
        end

        if Dragging and IsHoverInput(Input) then
            local Delta = Input.Position - StartPos
            local NewX = FramePos.X.Offset + Delta.X
            local NewY = FramePos.Y.Offset + Delta.Y

            if SnapConfig and SnapConfig.Enabled then
                local ViewportSize = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1920, 1080)
                local Distance = SnapConfig.Distance or 28
                local Margin = SnapConfig.Margin or 8

                local AbsX = FramePos.X.Scale * ViewportSize.X + NewX
                local AbsY = FramePos.Y.Scale * ViewportSize.Y + NewY

                local ElemSize = UI.AbsoluteSize
                local TargetsX, TargetsY = GetSnapEdges(ElemSize, ViewportSize, Margin, SnapConfig.AvoidCoreGui ~= false)
                local SnappedX, SnappedXName = GetClosestSnapTarget(AbsX, TargetsX, Distance)
                local SnappedY, SnappedYName = GetClosestSnapTarget(AbsY, TargetsY, Distance)

                if SnappedX then
                    NewX = SnappedX - FramePos.X.Scale * ViewportSize.X
                end
                if SnappedY then
                    NewY = SnappedY - FramePos.Y.Scale * ViewportSize.Y
                end

                local GuideX, GuideY = GetSnapGuides()
                GuideX.Visible = SnappedX ~= nil
                if SnappedX then
                    GuideX.Position = UDim2.fromOffset(GetSnapGuideOffset(SnappedXName, SnappedX, ElemSize.X), 0)
                end

                GuideY.Visible = SnappedY ~= nil
                if SnappedY then
                    GuideY.Position = UDim2.fromOffset(0, GetSnapGuideOffset(SnappedYName, SnappedY, ElemSize.Y))
                end
            end

            UI.Position = UDim2.new(FramePos.X.Scale, NewX, FramePos.Y.Scale, NewY)
        end
    end)

    Library:GiveSignal(InputChanged)
    Library:GiveSignal(InputBegan)

    UI.Destroying:Once(function()
        if InputChanged and InputChanged.Connected then
            InputChanged:Disconnect()
        end

        if InputBegan and InputBegan.Connected then
            InputBegan:Disconnect()
        end

        if Changed and Changed.Connected then
            Changed:Disconnect()
        end

        if SnapGuideX then
            SnapGuideX:Destroy()
        end
        if SnapGuideY then
            SnapGuideY:Destroy()
        end

        local IdxChanged = table.find(Library.Signals, InputChanged)
        if IdxChanged then
            table.remove(Library.Signals, IdxChanged)
        end

        local IdxBegan = table.find(Library.Signals, InputBegan)
        if IdxBegan then
            table.remove(Library.Signals, IdxBegan)
        end
    end)
end

function Library:MakeResizable(UI: GuiObject, DragFrame: GuiObject, Callback: () -> ()?)
    local StartPos
    local FrameSize
    local Dragging = false
    local Changed
    local InputBegan
    local InputChanged

    InputBegan = DragFrame.InputBegan:Connect(function(Input: InputObject)
        if not IsClickInput(Input) then
            return
        end

        StartPos = Input.Position
        FrameSize = UI.Size
        Dragging = true

        Changed = Input.Changed:Connect(function()
            if Input.UserInputState ~= Enum.UserInputState.End then
                return
            end

            Dragging = false
            if Changed and Changed.Connected then
                Changed:Disconnect()
                Changed = nil
            end
        end)
    end)

    InputChanged = UserInputService.InputChanged:Connect(function(Input: InputObject)
        if not UI.Visible or not (ScreenGui and ScreenGui.Parent) then
            Dragging = false
            if Changed and Changed.Connected then
                Changed:Disconnect()
                Changed = nil
            end

            return
        end

        if Dragging and IsHoverInput(Input) then
            local Delta = Input.Position - StartPos
            local MinimumWidth = tonumber(UI:GetAttribute("OxeMinWidth")) or Library.MinSize.X
            local MinimumHeight = tonumber(UI:GetAttribute("OxeMinHeight")) or Library.MinSize.Y
            UI.Size = UDim2.new(
                FrameSize.X.Scale,
                math.clamp(FrameSize.X.Offset + Delta.X, MinimumWidth, math.huge),
                FrameSize.Y.Scale,
                math.clamp(FrameSize.Y.Offset + Delta.Y, MinimumHeight, math.huge)
            )
            if Callback then
                Library:SafeCallback(Callback)
            end
        end
    end)

    Library:GiveSignal(InputChanged)
    Library:GiveSignal(InputBegan)

    UI.Destroying:Once(function()
        if InputChanged and InputChanged.Connected then
            InputChanged:Disconnect()
        end

        if InputBegan and InputBegan.Connected then
            InputBegan:Disconnect()
        end

        if Changed and Changed.Connected then
            Changed:Disconnect()
        end

        local IdxChanged = table.find(Library.Signals, InputChanged)
        if IdxChanged then
            table.remove(Library.Signals, IdxChanged)
        end

        local IdxBegan = table.find(Library.Signals, InputBegan)
        if IdxBegan then
            table.remove(Library.Signals, IdxBegan)
        end
    end)
end

function Library:MakeCover(Holder: GuiObject, Place: string)
    local Pos = Places[Place] or { 0, 0 }
    local Size = Sizes[Place] or { 1, 0.5 }

    local Cover = New("Frame", {
        AnchorPoint = Vector2.new(Pos[1], Pos[2]),
        BackgroundColor3 = Holder.BackgroundColor3,
        Position = UDim2.fromScale(Pos[1], Pos[2]),
        Size = UDim2.fromScale(Size[1], Size[2]),
        Parent = Holder,
    })

    return Cover
end

function Library:MakeLine(Frame: GuiObject, Info)
    local Line = New("Frame", {
        AnchorPoint = Info.AnchorPoint or Vector2.zero,
        BackgroundColor3 = "OutlineColor",
        LayoutOrder = Info.LayoutOrder or 0,
        Position = Info.Position,
        Size = Info.Size,
        ZIndex = Info.ZIndex or Frame.ZIndex,
        Parent = Frame,
    })

    return Line
end

function Library:AddOutline(Frame: GuiObject)
    local OutlineStroke = New("UIStroke", {
        Color = "OutlineColor",
        Thickness = 1,
        ZIndex = 2,
        Parent = Frame,
    })
    local ShadowStroke = New("UIStroke", {
        Color = "DarkColor",
        Thickness = 1.5,
        ZIndex = 1,
        Parent = Frame,
    })
    return OutlineStroke, ShadowStroke
end

function Library:AddBlank(Frame: GuiObject, Size: UDim2)
    return New("Frame", {
        BackgroundTransparency = 1,
        Size = Size or UDim2.fromScale(0, 0),
        Parent = Frame,
    })
end

--// Animations \\--
local ActiveTabTweens = setmetatable({}, { __mode = "k" })

function Library:PlayTabAnimation(Tab, Showing: boolean, OnComplete: (() -> ())?, PreviousTab: any?)
    if type(Tab) ~= "table" or not Tab.Container then
        if OnComplete then
            OnComplete()
        end
        return
    end

    local TabContainer = Tab.Container :: CanvasGroup
    local Existing = ActiveTabTweens[TabContainer]
    if Existing then
        if typeof(Existing) == "table" then
            for _, Tween in Existing do
                StopTween(Tween, true)
            end
        else
            StopTween(Existing, true)
        end
        ActiveTabTweens[TabContainer] = nil
    end

    local BaseZIndex = TabContainer.ZIndex
    local TransitionScale = Tab.TransitionScale
    local TargetPosition = UDim2.fromScale(0, 0)

    if TransitionScale then
        TransitionScale.Scale = 1
    end

    if not (Library.Animations and Library.Animations.TabSwitch) then
        TabContainer.Visible = Showing
        TabContainer.Position = TargetPosition
        TabContainer.GroupTransparency = Showing and 0 or 1
        TabContainer.ZIndex = BaseZIndex

        if OnComplete then
            OnComplete()
        end
        return
    end

    if not Showing then
        TabContainer.Visible = false
        TabContainer.Position = TargetPosition
        TabContainer.GroupTransparency = 1
        TabContainer.ZIndex = BaseZIndex

        if OnComplete then
            OnComplete()
        end
        return
    end

    -- A clean opacity transition replaces the old directional slide and scale effect.
    local FadeInfo = Library.TabTransitionInfo
        or TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

    TabContainer.Position = TargetPosition
    TabContainer.GroupTransparency = 1
    TabContainer.ZIndex = BaseZIndex + 1
    TabContainer.Visible = true

    local FadeTween = TweenService:Create(TabContainer, FadeInfo, {
        GroupTransparency = 0,
    })
    ActiveTabTweens[TabContainer] = FadeTween

    local Connection
    Connection = FadeTween.Completed:Connect(function(PlaybackState)
        if Connection then
            Connection:Disconnect()
        end

        if ActiveTabTweens[TabContainer] == FadeTween then
            ActiveTabTweens[TabContainer] = nil
            TabContainer.ZIndex = BaseZIndex
        end

        if PlaybackState ~= Enum.PlaybackState.Cancelled and OnComplete then
            OnComplete()
        end
    end)

    FadeTween:Play()
end

--// Pop Out \\--
function Library:MakeBoxPopOut(Box: any, Options: {
    Enabled: boolean?,
    Header: GuiObject?,
    Children: (() -> { GuiObject })?,
    Before: (() -> ())?,
    After: (() -> ())?,
    MaxPopOutHeight: number?,
    PopOutWidth: number?,
})
    Box.PoppedOut = false
    Box.PopOutEnabled = Options.Enabled ~= false
    Box.PopOutFloat = nil
    Box.PopOutPlaceholder = nil
    Box.PopOutMaxHeight = if typeof(Options.MaxPopOutHeight) == "number" then Options.MaxPopOutHeight else nil
    Box.PopOutWidth = if typeof(Options.PopOutWidth) == "number" then Options.PopOutWidth else nil

    if not Box.PopOutEnabled then
        function Box:SetPoppedOut(_Value: boolean, _SetPoppedOut: UDim2) end
        function Box:TogglePoppedOut() end
        function Box:RefreshPopOutPlaceholder() end
        function Box:SetMaxPopOutHeight(_Height: number?) end
        function Box:SetPopOutWidth(_Width: number?) end
        return
    end

    local BoxHolder = Box.BoxHolder
    local Holder = Box.Holder
    local Header = Options.Header

    local Placeholder
    local PlaceholderHeader
    local Float
    local FloatScale

    local HandledChildren: { GuiObject } = {}
    local OriginalParents: { [GuiObject]: Instance? } = {}
    local OriginalLayoutOrders: { [GuiObject]: number } = {}

    local DragState: "Idle" | "Holding" | "Dragging" = "Idle"
    local DragInput: InputObject?
    local PressMouse: Vector2?

    local DragStartPos: UDim2?
    local DragChanged: RBXScriptConnection?
    local DragDidMove = false

    --// UI Handler
    local function GetPopOutWidth(): number
        if typeof(Box.PopOutWidth) == "number" then
            return math.max(50, math.floor(Box.PopOutWidth + 0.5))
        end

        if typeof(Box.PopOutDockedWidth) == "number" then
            return math.max(50, math.floor(Box.PopOutDockedWidth + 0.5))
        end

        local Width = Holder.AbsoluteSize.X / Library.DPIScale
        if Width < 50 then
            Width = 200
        end

        return math.max(50, math.floor(Width + 0.5))
    end

    local function ApplyPopOutWidth()
        if not (Box.PoppedOut and Float) then
            return
        end

        Float.Size = UDim2.fromOffset(GetPopOutWidth(), Float.Size.Y.Offset)
        if Box.Resize then
            Box:Resize()
        end
    end

    local function RaiseFloat()
        if not Float or not Floats then
            return
        end

        local MaxZ = Float.ZIndex
        for _, Child in Floats:GetChildren() do
            if Child:IsA("GuiObject") and Child ~= Float then
                MaxZ = math.max(MaxZ, Child.ZIndex)
            end
        end

        Float.ZIndex = MaxZ + 1
        if Float.Parent == Floats then
            Float.Parent = Overlay
        end
        Float.Parent = Floats
    end

    local function CreatePlaceholder()
        local Frame = New("Frame", {
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = "BackgroundColor",
            BackgroundTransparency = 0.12,
            ClipsDescendants = true,
            Size = UDim2.new(1, 0, 0, 0),
            Parent = BoxHolder,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius),
                Parent = Frame,
            })
        )
        Library:AddOutline(Frame)

        PlaceholderHeader = Header:Clone()
        PlaceholderHeader.Parent = Frame
        RegisterPopOutClone(Header, PlaceholderHeader)
        DimPopOutClone(PlaceholderHeader)

        if PopOutIcon then
            local PlaceholderDockIcon = Library:CreateIcon(PopOutIcon, {
                AnchorPoint = Vector2.new(1, 0.5),
                ImageColor3 = "WhiteColor",
                Position = UDim2.new(1, -8, 0.5, 0),
                Size = UDim2.fromOffset(22, 22),
                ZIndex = PlaceholderHeader.ZIndex + 1,
                Parent = Frame,
            }, true)
            PlaceholderDockIcon.Activated:Connect(function()
                Box:SetPoppedOut(false)
            end)
        end

        return Frame
    end

    function Box:RefreshPopOutPlaceholder()
        if not Box.PoppedOut or not Placeholder or not Header then
            return
        end

        if PlaceholderHeader then
            PlaceholderHeader:Destroy()
            PlaceholderHeader = nil
        end

        PlaceholderHeader = Header:Clone()
        PlaceholderHeader.Parent = Placeholder
        RegisterPopOutClone(Header, PlaceholderHeader)
        DimPopOutClone(PlaceholderHeader)
    end

    function Box:SetPoppedOut(Value: boolean, FloatPosition: UDim2?)
        if not Box.PopOutEnabled or Box.Destroyed then
            return
        end

        Value = Value == true
        if Box.PoppedOut == Value then
            if Value and FloatPosition and Float then
                Float.Position = FloatPosition
            end
            return
        end

        if Value then
            if Options.Before then
                Options.Before()
            end

            local BoxChildren = if Options.Children then Options.Children() else { Holder }
            HandledChildren = {}

            table.clear(OriginalParents)
            table.clear(OriginalLayoutOrders)

            for _, Child in BoxChildren do
                if not Child or not Child.Parent then
                    continue
                end

                table.insert(HandledChildren, Child)
                OriginalParents[Child] = Child.Parent
                OriginalLayoutOrders[Child] = Child.LayoutOrder
            end

            if #HandledChildren == 0 then
                return
            end

            local DockedWidth = Holder.AbsoluteSize.X / Library.DPIScale
            if DockedWidth < 50 then
                DockedWidth = 200
            end
            Box.PopOutDockedWidth = math.max(50, math.floor(DockedWidth + 0.5))

            local Width = GetPopOutWidth()

            local AbsolutePosition = Holder.AbsolutePosition
            Placeholder = CreatePlaceholder()
            Box.PopOutPlaceholder = Placeholder

            Float = New("Frame", {
                Active = true,
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Position = FloatPosition or UDim2.fromOffset(
                    AbsolutePosition.X / Library.DPIScale,
                    AbsolutePosition.Y / Library.DPIScale
                ),
                Size = UDim2.fromOffset(Width, 0),
                ZIndex = 1,
                Parent = Floats,
            })
            FloatScale = New("UIScale", {
                Parent = Float,
            })
            table.insert(Library.Scales, FloatScale)
            FloatScale.Scale = Library.DPIScale - (tonumber(Library.ScalesOffset[FloatScale]) or 0)

            New("UIListLayout", {
                Padding = UDim.new(0, 6),
                Parent = Float,
            })

            for _, Child in HandledChildren do
                Child.Parent = Float
            end

            if not table.find(Library.DraggableElements, Float) then
                table.insert(Library.DraggableElements, Float)
            end

            Box.PopOutFloat = Float
            Box.PoppedOut = true
            SyncPopOutVisibility(Box)
            RaiseFloat()

            Float:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
                Box:Resize()
            end)

            if Options.After then
                Options.After()
            end

            return
        end

        if Float then
            local DraggableIndex = table.find(Library.DraggableElements, Float)
            if DraggableIndex then
                table.remove(Library.DraggableElements, DraggableIndex)
            end
        end

        if FloatScale then
            local ScaleIndex = table.find(Library.Scales, FloatScale)
            if ScaleIndex then
                table.remove(Library.Scales, ScaleIndex)
            end

            FloatScale = nil
        end

        for _, Child in HandledChildren do
            if not Child or not Child.Parent then
                continue
            end

            Child.Parent = OriginalParents[Child] or BoxHolder
            Child.LayoutOrder = OriginalLayoutOrders[Child] or 0
        end

        if Placeholder then
            Placeholder:Destroy()
            Placeholder = nil
        end
        
        PlaceholderHeader = nil

        if Float then
            Float:Destroy()
            Float = nil
        end

        Box.PopOutFloat = nil
        Box.PopOutPlaceholder = nil
        Box.PopOutDockedWidth = nil
        Box.PoppedOut = false

        table.clear(HandledChildren)
        table.clear(OriginalParents)
        table.clear(OriginalLayoutOrders)

        if Options.After then
            Options.After()
        end
    end

    function Box:TogglePoppedOut()
        Box:SetPoppedOut(not Box.PoppedOut)
    end

    function Box:SetMaxPopOutHeight(Height: number?)
        if Height ~= nil then
            assert(typeof(Height) == "number", "Height must be a number or nil")
            assert(Height >= 0, "Height must be higher than 0")
        end

        Box.PopOutMaxHeight = Height
        if Box.PoppedOut and Box.Resize then
            Box:Resize()
        end
    end

    function Box:SetPopOutWidth(Width: number?)
        if Width ~= nil then
            assert(typeof(Width) == "number", "Width must be a number or nil")
            assert(Width >= 0, "Width must be higher than 0")
        end

        Box.PopOutWidth = Width
        ApplyPopOutWidth()
    end

    --// Drag Handler
    local function StopDrag()
        if DragState == "Idle" then
            return
        end

        local WasDragging = DragState == "Dragging"
        local DidMove = DragDidMove
        DragState = "Idle"
        DragInput = nil
        PressMouse = nil
        DragStartPos = nil
        DragDidMove = false

        if DragChanged and DragChanged.Connected then
            DragChanged:Disconnect()
            DragChanged = nil
        end

        if not WasDragging or not Box.PoppedOut or not Float then
            return
        end

        local FloatCenter = Float.AbsolutePosition + (Float.AbsoluteSize * 0.5)
        local NearPlaceholder = false
        if Library.Toggled and Placeholder and Placeholder.Parent then
            local PlaceholderCenter = Placeholder.AbsolutePosition + (Placeholder.AbsoluteSize * 0.5)
            NearPlaceholder = (FloatCenter - PlaceholderCenter).Magnitude <= Library.PopOutSnapDistance
        end

        if NearPlaceholder or (DidMove and not IsScreenPointOutsideMain(FloatCenter)) then
            Box:SetPoppedOut(false)
        end
    end

    local function BeginDrag(Input: InputObject)
        if DragState ~= "Idle" or Box.Destroyed or not (ScreenGui and ScreenGui.Parent) then
            return
        end

        local Point = Vector2.new(Input.Position.X, Input.Position.Y)
        local Top = GetTopFloatAt(Point)
        if Box.PoppedOut then
            if not Float or Top ~= Float then
                return
            end
        elseif Top ~= nil and not Header:IsDescendantOf(Top) then
            return
        end

        DragState = "Holding"
        DragInput = Input
        PressMouse = Vector2.new(Input.Position.X, Input.Position.Y)
        DragStartPos = nil
        DragDidMove = false

        if Box.PoppedOut and Float then
            RaiseFloat()
        end

        DragChanged = Input.Changed:Connect(function()
            if Input.UserInputState == Enum.UserInputState.End then
                StopDrag()
            end
        end)

        task.delay(Library.PopOutHoldTime, function()
            if (DragState :: any) ~= "Holding" or DragInput ~= Input then
                return
            end

            DragState = "Dragging"
            if Box.PoppedOut and Float then
                RaiseFloat()
                DragStartPos = Float.Position
            end
        end)
    end

    local function UpdateDrag(Input: InputObject)
        if DragState ~= "Dragging" or not PressMouse then
            return
        end
        if not (ScreenGui and ScreenGui.Parent) then
            StopDrag()
            return
        end

        local MousePosition = Vector2.new(Input.Position.X, Input.Position.Y)
        local Delta = MousePosition - PressMouse

        if not Box.PoppedOut then
            if Delta.Magnitude < Library.PopOutDragThreshold then
                return
            end

            Box:SetPoppedOut(true)
            if not Float then
                return
            end

            RaiseFloat()
            DragStartPos = Float.Position
            DragDidMove = true
        elseif Delta.Magnitude >= Library.PopOutDragThreshold then
            DragDidMove = true
        end

        if Float and DragStartPos then
            Float.Position = UDim2.new(
                DragStartPos.X.Scale,
                DragStartPos.X.Offset + Delta.X,
                DragStartPos.Y.Scale,
                DragStartPos.Y.Offset + Delta.Y
            )
        end
    end

    local function BindDragSource(Gui: GuiObject)
        Library:GiveSignal(Gui.InputBegan:Connect(function(Input: InputObject)
            if IsClickInput(Input) then
                BeginDrag(Input)
            end
        end))
    end

    BindDragSource(Header)
    for _, Descendant in Header:QueryDescendants("GuiObject:not(ImageButton)") do
        BindDragSource(Descendant)
    end

    Library:GiveSignal(Header.DescendantAdded:Connect(function(Descendant)
        if Descendant:IsA("GuiObject") and not Descendant:IsA("ImageButton") then
            BindDragSource(Descendant)
        end
    end))

    Library:GiveSignal(UserInputService.InputChanged:Connect(function(Input: InputObject)
        if IsHoverInput(Input) then
            UpdateDrag(Input)
        end
    end))
end

--// Deprecated \\--
function Library:MakeOutline(Frame: GuiObject, Corner: number?, ZIndex: number?)
    warn("Oxe:MakeOutline is deprecated, please use Oxe:AddOutline instead.")
    local Holder = New("Frame", {
        BackgroundColor3 = "DarkColor",
        Position = UDim2.fromOffset(-2, -2),
        Size = UDim2.new(1, 4, 1, 4),
        ZIndex = ZIndex,
        Parent = Frame,
    })

    local Outline = New("Frame", {
        BackgroundColor3 = "OutlineColor",
        Position = UDim2.fromOffset(1, 1),
        Size = UDim2.new(1, -2, 1, -2),
        ZIndex = ZIndex,
        Parent = Holder,
    })

    if Corner and Corner > 0 then
        New("UICorner", {
            CornerRadius = UDim.new(0, Corner + 1),
            Parent = Holder,
        })
        New("UICorner", {
            CornerRadius = UDim.new(0, Corner),
            Parent = Outline,
        })
    end

    return Holder, Outline
end

function Library:AddDraggableLabel(...)
    local Params = select(1, ...)
    local Text
    local Icon
    local IconPosition = "left"

    if typeof(Params) == "table" then
        Text = Params.Text
        Icon = Params.Icon
        IconPosition = Params.IconPosition or "left"
    elseif typeof(Params) == "string" then
        Text = Params
        Icon = select(2, ...)
        IconPosition = select(3, ...) or "left"
    end

    if typeof(IconPosition) ~= "string" then
        IconPosition = "left"
    end

    IconPosition = string.lower(IconPosition)
    assert(IconPosition == "left" or IconPosition == "right", "Icon Position needs to be either 'left' or 'right'.")

    local DraggableLabel = {
        Connections = {},
        Destroyed = false
    }

    local IconImage
    local Label = New("TextLabel", {
        AutomaticSize = Enum.AutomaticSize.XY,
        BackgroundColor3 = "BackgroundColor",
        Size = UDim2.fromOffset(0, 0),
        Position = UDim2.fromOffset(6, 6),
        Text = Text,
        TextSize = 15,
        ZIndex = 1,
        Parent = Floats,
    })

    table.insert(
        Library.Corners,
        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius),
            Parent = Label,
        })
    )

    local Padding = New("UIPadding", {
        PaddingBottom = UDim.new(0, 6),
        PaddingLeft = UDim.new(0, 12),
        PaddingRight = UDim.new(0, 12),
        PaddingTop = UDim.new(0, 6),
        Parent = Label,
    })
    table.insert(
        Library.Scales,
        New("UIScale", {
            Parent = Label,
        })
    )

    Library:AddOutline(Label)
    Library:MakeDraggable(Label, Label, true)

    function DraggableLabel:SetText(Text: string)
        Label.Text = Text
    end

    function DraggableLabel:SetIcon(NewIcon: string)
        Icon = NewIcon

        local IsNotEmpty = Icon and Trim(tostring(Icon)) ~= ""
        if IsNotEmpty then
            local CustomIcon = Library:GetCustomIcon(Icon)
            assert(CustomIcon, "Icon must be a valid Roblox asset or a valid URL or a valid lucide icon.")

            IconImage = if IconImage then Library:ApplyIcon(IconImage, CustomIcon) else Library:CreateIcon(CustomIcon, {
                ImageColor3 = "FontColor",
                Size = UDim2.fromOffset(16, 16),
                ZIndex = 2,
                Parent = Label,
            })
        end

        if IconImage then IconImage.Visible = IsNotEmpty end
        DraggableLabel:SetIconPosition(IconPosition)
    end

    function DraggableLabel:SetIconPosition(NewPosition: string)
        IconPosition = string.lower(NewPosition)
        assert(IconPosition == "left" or IconPosition == "right", "Icon Position needs to be either 'left' or 'right'.")

        local IsNotEmpty = Icon and Trim(tostring(Icon)) ~= ""
        Padding.PaddingLeft = UDim.new(0, (IsNotEmpty and IconPosition == "left") and 34 or 12)
        Padding.PaddingRight = UDim.new(0, (IsNotEmpty and IconPosition == "right") and 34 or 12)

        if IconImage then
            if IconPosition == "left" then
                IconImage.AnchorPoint = Vector2.new(0, 0.5)
                IconImage.Position = UDim2.new(0, -22, 0.5, 0)
            else
                IconImage.AnchorPoint = Vector2.new(1, 0.5)
                IconImage.Position = UDim2.new(1, 22, 0.5, 0)
            end
        end
    end

    function DraggableLabel:SetVisible(Visible: boolean)
        Label.Visible = Visible
    end

    DraggableLabel:SetIcon(Icon)
    DraggableLabel.Label = Label

    if not table.find(Library.DraggableElements, Label) then
        table.insert(Library.DraggableElements, Label)
    end

    PositionDraggable(Label, Label.Position)

    function DraggableLabel:Destroy()
        DraggableLabel.Destroyed = true

        if DraggableLabel.Connections then
            for _, connection in DraggableLabel.Connections do
                connection:Disconnect()
            end
        end

        local ElemIdx = table.find(Library.DraggableElements, Label)
        if ElemIdx then
            table.remove(Library.DraggableElements, ElemIdx)
        end

        if Label then
            Label:Destroy()
        end
    end

    return DraggableLabel
end

function Library:AddDraggableButton(...)
    local Params = select(1, ...)

    local Text
    local Func
    local ExcludeScaling
    local ExcludeDragging

    if typeof(Params) == "table" then
        Text = Params.Text
        Func = Params.Callback or Params.Func
        ExcludeScaling = Params.ExcludeScaling
        ExcludeDragging = Params.ExcludeDragging
    elseif typeof(Params) == "string" then
        Text = Params
        Func = select(2, ...)
        ExcludeScaling = select(3, ...)
        ExcludeDragging = select(4, ...)
    end

    local DraggableButton = {
        Connections = {},
        Destroyed = false
    }

    local Button = New("TextButton", {
        BackgroundColor3 = "BackgroundColor",
        Position = UDim2.fromOffset(6, 6),
        TextSize = 16,
        ZIndex = 1,
        Parent = Floats,
    })
    table.insert(
        Library.Corners,
        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius),
            Parent = Button,
        })
    )
    if not ExcludeScaling then
        table.insert(
            Library.Scales,
            New("UIScale", {
                Parent = Button,
            })
        )
    end
    Library:AddOutline(Button)

    local PressPosition
    Button.InputBegan:Connect(function(Input: InputObject)
        if IsMouseInput(Input) then
            PressPosition = Button.AbsolutePosition
        end
    end)
    Button.Activated:Connect(function()
        if PressPosition and (Button.AbsolutePosition - PressPosition).Magnitude > 10 then
            return
        end

        Library:SafeCallback(Func, DraggableButton)
    end)

    function DraggableButton:SetText(Text: string)
        local X, Y = Library:GetTextBounds(Text, Library.Scheme.Font, 16)

        Button.Text = Text
        Button.Size = UDim2.fromOffset(X * 2, Y * 2)
    end

    if not ExcludeDragging then
        Library:MakeDraggable(Button, Button, true)
    end
    DraggableButton:SetText(Text)
    DraggableButton.Button = Button

    if not table.find(Library.DraggableElements, Button) then
        table.insert(Library.DraggableElements, Button)
    end

    PositionDraggable(Button, Button.Position)

    function DraggableButton:Destroy()
        DraggableButton.Destroyed = true

        if DraggableButton.Connections then
            for _, connection in DraggableButton.Connections do
                connection:Disconnect()
            end
        end

        local ElemIdx = table.find(Library.DraggableElements, Button)
        if ElemIdx then
            table.remove(Library.DraggableElements, ElemIdx)
        end

        if Button then
            Button:Destroy()
        end
    end

    return DraggableButton
end

function Library:AddDraggableMenu(Name: string)
    local Holder = New("Frame", {
        AutomaticSize = Enum.AutomaticSize.XY,
        BackgroundColor3 = "BackgroundColor",
        Position = UDim2.fromOffset(6, 6),
        Size = UDim2.fromOffset(0, 0),
        ZIndex = 1,
        Parent = Floats,
    })
    table.insert(
        Library.Corners,
        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius),
            Parent = Holder,
        })
    )
    table.insert(
        Library.Scales,
        New("UIScale", {
            Parent = Holder,
        })
    )
    Library:AddOutline(Holder)

    local DividerLine = Library:MakeLine(Holder, {
        Position = UDim2.fromOffset(0, 34),
        Size = UDim2.new(1, 0, 0, 1),
    })

    local Label = New("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 34),
        Text = Name,
        TextSize = 15,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = Holder,
    })
    local LabelPadding = New("UIPadding", {
        PaddingLeft = UDim.new(0, 12),
        PaddingRight = UDim.new(0, 12),
        Parent = Label,
    })

    local Container = New("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 35),
        Size = UDim2.new(1, 0, 1, -35),
        Parent = Holder,
    })
    New("UIListLayout", {
        Padding = UDim.new(0, 7),
        Parent = Container,
    })
    New("UIPadding", {
        PaddingBottom = UDim.new(0, 7),
        PaddingLeft = UDim.new(0, 7),
        PaddingRight = UDim.new(0, 7),
        PaddingTop = UDim.new(0, 7),
        Parent = Container,
    })

    Library:MakeDraggable(Holder, Label, true)

    if not table.find(Library.DraggableElements, Holder) then
        table.insert(Library.DraggableElements, Holder)
    end

    PositionDraggable(Holder, Holder.Position)

    return Holder, Container, Label, DividerLine, LabelPadding
end

function Library:AddDraggableImageButton(...)
    local Params = select(1, ...)

    local Icon
    local IconSize
    local Func
    local ExcludeScaling
    local ExcludeDragging

    if typeof(Params) == "table" then
        Icon = Params.Icon
        IconSize = Params.IconSize or 24
        Func = Params.Callback or Params.Func
        ExcludeScaling = Params.ExcludeScaling
        ExcludeDragging = Params.ExcludeDragging
    elseif typeof(Params) == "string" or typeof(Params) == "number" then
        Icon = Params
        IconSize = select(2, ...)
        Func = select(3, ...)
        ExcludeScaling = select(4, ...)
        ExcludeDragging = select(5, ...)
    end

    local DraggableImageButton = {}

    local Button = New("TextButton", {
        BackgroundColor3 = "BackgroundColor",
        Position = UDim2.fromOffset(6, 6),
        Size = UDim2.fromOffset(IconSize + 12, IconSize + 12),
        Text = "",
        ZIndex = 1,
        Parent = Floats,
    })

    local IconImage = Library:CreateIcon(nil, {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(IconSize, IconSize),
        ImageColor3 = "FontColor",
        ZIndex = 2,
        Parent = Button,
    })

    table.insert(
        Library.Corners,
        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius),
            Parent = Button,
        })
    )
    if not ExcludeScaling then
        table.insert(
            Library.Scales,
            New("UIScale", {
                Parent = Button,
            })
        )
    end
    Library:AddOutline(Button)

    local PressPosition
    Button.InputBegan:Connect(function(Input: InputObject)
        if IsMouseInput(Input) then
            PressPosition = Button.AbsolutePosition
        end
    end)
    Button.Activated:Connect(function()
        if PressPosition and (Button.AbsolutePosition - PressPosition).Magnitude > 10 then
            return
        end

        Library:SafeCallback(Func, DraggableImageButton)
    end)

    function DraggableImageButton:SetIcon(NewIcon: string)
        Icon = NewIcon or Icon

        local CustomIcon = Library:GetCustomIcon(Icon)
        assert(CustomIcon, "Icon must be a valid Roblox asset or a valid URL or a valid lucide icon.")

        IconImage = Library:ApplyIcon(IconImage, CustomIcon)
    end

    function DraggableImageButton:SetIconSize(NewSize: number)
        IconSize = NewSize
        IconImage.Size = UDim2.fromOffset(IconSize, IconSize)
        Button.Size = UDim2.fromOffset(IconSize + 12, IconSize + 12)
    end

    if not ExcludeDragging then
        Library:MakeDraggable(Button, Button, true)
    end
    DraggableImageButton:SetIcon(Icon)
    DraggableImageButton.Button = Button

    if not table.find(Library.DraggableElements, Button) then
        table.insert(Library.DraggableElements, Button)
    end

    PositionDraggable(Button, Button.Position)

    return DraggableImageButton
end

--// Watermark - Deprecated \\--
do
    local WatermarkLabel = Library:AddDraggableLabel("")
    WatermarkLabel:SetVisible(false)

    function Library:SetWatermark(Text: string)
        warn("Watermark is deprecated, please use Library:AddDraggableLabel instead.")
        WatermarkLabel:SetText(Text)
    end

    function Library:SetWatermarkVisibility(Visible: boolean)
        warn("Watermark is deprecated, please use Library:AddDraggableLabel instead.")
        WatermarkLabel:SetVisible(Visible)
    end
end

--// Context Menu \\--
local CurrentMenu

local function CloseMenus(Until: any?, ShouldClose: ((Menu: any) -> boolean)?)
    local Closed = {}

    while CurrentMenu and CurrentMenu ~= Until and not Closed[CurrentMenu] do
        local Menu = CurrentMenu
        if ShouldClose and not ShouldClose(Menu) then
            break
        end

        Closed[Menu] = true
        Menu:Close()
    end
end

function Library:AddContextMenu(
    Holder: GuiObject,
    Size: UDim2 | () -> (),
    Offset: { [number]: number } | () -> {},
    List: number?,
    ActiveCallback: (Active: boolean) -> ()?,
    IgnoreCornerRadius: boolean?,
    SpecificCornersOnly: ("top" | "bottom" | "no_left" | "no_top_left")?, -- stupid way of doing this
    AnimationType: ("Dropdown" | "KeyPicker" | "none")?
)
    local Menu
    local HolderGui = Holder:FindFirstAncestorOfClass("ScreenGui")
    local ParentGui = Overlay
    if HolderGui and HolderGui ~= ScreenGui and Library.ActiveLoading and HolderGui == Library.ActiveLoading.ScreenGui then
        ParentGui = HolderGui
    end

    if List then
        Menu = New("ScrollingFrame", {
            AutomaticCanvasSize = Enum.AutomaticSize.None,
            AutomaticSize = List == 1 and Enum.AutomaticSize.Y or Enum.AutomaticSize.None,
            BackgroundColor3 = "BackgroundColor",
            BottomImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
            CanvasSize = UDim2.fromOffset(0, 0),
            ScrollBarImageColor3 = "OutlineColor",
            ScrollBarThickness = List == 2 and 2 or 0,
            Size = typeof(Size) == "function" and UDim2.new() or Size,
            TopImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
            Visible = false,
            ZIndex = 1,
            Parent = ParentGui,
        })
    else
        Menu = New("Frame", {
            BackgroundColor3 = "BackgroundColor",
            Size = typeof(Size) == "function" and UDim2.new() or Size,
            Visible = false,
            ZIndex = 1,
            Parent = ParentGui,
        })
    end
    table.insert(
        Library.Scales,
        New("UIScale", {
            Parent = Menu,
        })
    )

    New("UIStroke", {
        Color = "OutlineColor",
        Parent = Menu,
    })

    local Corner;
    if IgnoreCornerRadius ~= true then
        if SpecificCornersOnly == "top" then
            Corner = New("UICorner", {
                TopLeftRadius = UDim.new(0, Library.CornerRadius / 2),
                TopRightRadius = UDim.new(0, Library.CornerRadius / 2),
                BottomRightRadius = UDim.new(0, 0),
                BottomLeftRadius = UDim.new(0, 0),
                Parent = Menu,
            }); table.insert(Library.SpecificCorners, Corner)
        elseif SpecificCornersOnly == "bottom" then
            Corner = New("UICorner", {
                TopLeftRadius = UDim.new(0, 0),
                TopRightRadius = UDim.new(0, 0),
                BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
                BottomLeftRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = Menu,
            }); table.insert(Library.SpecificCorners, Corner)
        elseif SpecificCornersOnly == "no_left" then
            Corner = New("UICorner", {
                TopLeftRadius = UDim.new(0, 0),
                TopRightRadius = UDim.new(0, Library.CornerRadius / 2),
                BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
                BottomLeftRadius = UDim.new(0, 0),
                Parent = Menu,
            }); table.insert(Library.SpecificCorners, Corner)
        elseif SpecificCornersOnly == "no_top_left" then
            Corner = New("UICorner", {
                TopLeftRadius = UDim.new(0, 0),
                TopRightRadius = UDim.new(0, Library.CornerRadius / 2),
                BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
                BottomLeftRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = Menu,
            }); table.insert(Library.SpecificCorners, Corner)
        else
            Corner = New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = Menu,
            }); table.insert(Library.Corners, Corner)
        end
    end

    local Table = {
        Connections = {},
        Destroyed = false,

        Active = false,
        ActiveCallback = ActiveCallback,

        Holder = Holder,
        Menu = Menu,
        Corner = Corner,

        List = nil,
        Signal = nil,

        Size = Size,
        AutoSizeY = List == 1,

        OpenCloseTween = nil,
        Animated = function()
            if not AnimationType or AnimationType == "none" then
                return false
            end

            if not (Library.Animations and Library.Animations[AnimationType] == true) then
                return false
            end

            return true, Library[string.format("%sTransitionInfo", AnimationType)] or TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        end
    }

    if List == 1 then
        Table.List = New("UIListLayout", {
            Parent = Menu,
        })
    end

    function Table:Open()
        if CurrentMenu == Table then
            return
        end

        local NestedParent = nil
        local Check = CurrentMenu
        while Check do
            if Holder:IsDescendantOf(Check.Menu) then
                NestedParent = Check
                break
            end
            Check = Check.ParentMenu
        end

        CloseMenus(NestedParent)

        Table.ParentMenu = NestedParent
        CurrentMenu = Table
        Table.Active = true
        Menu.ZIndex = NestedParent and NestedParent.Menu.ZIndex + 1 or 1

        local TargetParent = if ParentGui == Overlay then Overlay else ParentGui
        Menu.Parent = nil
        Menu.Parent = TargetParent

        if typeof(Offset) == "function" then
            Menu.Position = UDim2.fromOffset(
                math.floor(Holder.AbsolutePosition.X + Offset()[1]),
                math.floor(Holder.AbsolutePosition.Y + Offset()[2])
            )
        else
            Menu.Position = UDim2.fromOffset(
                math.floor(Holder.AbsolutePosition.X + Offset[1]),
                math.floor(Holder.AbsolutePosition.Y + Offset[2])
            )
        end

        local TargetSize = typeof(Table.Size) == "function" and Table.Size() or Table.Size

        if typeof(ActiveCallback) == "function" then
            Library:SafeCallback(ActiveCallback, true)
        end

        if Table.OpenCloseTween then
            StopTween(Table.OpenCloseTween, true)
            Table.OpenCloseTween = nil
        end

        local IsAnimated, TweenInfo = Table.Animated()
        if IsAnimated == true then
            local OpenSize = TargetSize
            if Table.AutoSizeY then
                local FullHeight = Menu.AbsoluteSize.Y

                Menu.AutomaticSize = Enum.AutomaticSize.None
                OpenSize = UDim2.new(TargetSize.X.Scale, TargetSize.X.Offset, 0, FullHeight)
            end

            Menu.Size = UDim2.new(OpenSize.X.Scale, OpenSize.X.Offset, 0, 0)
            Menu.Visible = true

            local Tween = TweenService:Create(Menu, TweenInfo, { Size = OpenSize })
            Table.OpenCloseTween = Tween

            Tween.Completed:Once(function()
                if Table.OpenCloseTween == Tween then
                    StopTween(Table.OpenCloseTween, true)
                    Table.OpenCloseTween = nil

                    if Table.AutoSizeY then
                        Menu.AutomaticSize = Enum.AutomaticSize.Y
                    end
                end
            end)

            Tween:Play()
        else
            Menu.Size = TargetSize
            Menu.Visible = true
        end

        Table.Signal = Holder:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
            if typeof(Offset) == "function" then
                Menu.Position = UDim2.fromOffset(
                    math.floor(Holder.AbsolutePosition.X + Offset()[1]),
                    math.floor(Holder.AbsolutePosition.Y + Offset()[2])
                )
            else
                Menu.Position = UDim2.fromOffset(
                    math.floor(Holder.AbsolutePosition.X + Offset[1]),
                    math.floor(Holder.AbsolutePosition.Y + Offset[2])
                )
            end

            local HolderAllowed = Table.ParentMenu ~= nil or Library:IsInsideFrame(Library.WindowContainer, Holder)
            if not HolderAllowed then
                for _, Surface in Library.DraggableElements do
                    if not (Surface and Library:IsInsideFrame(Surface, Holder)) then
                        continue
                    end

                    HolderAllowed = true
                    break
                end
            end

            if not HolderAllowed and Table.Active then
                Table:Close()
            end
        end)
    end

    function Table:Close()
        if CurrentMenu ~= Table then
            return
        end

        if Table.Signal then
            Table.Signal:Disconnect()
            Table.Signal = nil
        end

        Table.Active = false
        CurrentMenu = Table.ParentMenu
        Table.ParentMenu = nil

        if typeof(ActiveCallback) == "function" then
            Library:SafeCallback(ActiveCallback, false)
        end

        if Table.OpenCloseTween then
            StopTween(Table.OpenCloseTween, true)
            Table.OpenCloseTween = nil
        end

        local IsAnimated, TweenInfo = Table.Animated()
        if IsAnimated == true then
            if Table.AutoSizeY then
                Menu.AutomaticSize = Enum.AutomaticSize.None
            end

            local CurrentSize = Menu.Size
            local CollapsedSize = UDim2.new(CurrentSize.X.Scale, CurrentSize.X.Offset, 0, 0)

            local Tween = TweenService:Create(Menu, TweenInfo, { Size = CollapsedSize })
            Table.OpenCloseTween = Tween

            Tween.Completed:Once(function()
                if Table.OpenCloseTween == Tween then
                    StopTween(Table.OpenCloseTween, true)
                    Table.OpenCloseTween = nil

                    Menu.Visible = false
                    if Table.AutoSizeY then
                        Menu.AutomaticSize = Enum.AutomaticSize.Y
                    end
                end
            end)

            Tween:Play()
        else
            Menu.Visible = false
        end
    end

    function Table:Toggle()
        if Table.Active then
            Table:Close()
        else
            Table:Open()
        end
    end

    function Table:SetSize(Size)
        Table.Size = Size

        if typeof(Size) ~= "function" then
            Menu.Size = Size
        elseif Table.Active then
            Menu.Size = Size()
        end
    end

    function Table:Destroy()
        Table.Destroyed = true

        if Table.Connections then
            for _, Connection in Table.Connections do
                Connection:Disconnect()
            end
        end

        if Table.Active then
            CloseMenus(Table)
            Table:Close()
        end

        if Table.OpenCloseTween then
            StopTween(Table.OpenCloseTween, true)
            Table.OpenCloseTween = nil
        end

        local MenuIndex = table.find(Library.ContextMenus, Table)
        if MenuIndex then
            table.remove(Library.ContextMenus, MenuIndex)
        end

        if Menu then
            Menu:Destroy()
        end
    end

    table.insert(Library.ContextMenus, Table)
    return Table
end

Library:GiveSignal(UserInputService.InputBegan:Connect(function(Input: InputObject)
    if Library.Unloaded then
        return
    end

    if IsClickInput(Input, true) then
        local Location = Input.Position

        CloseMenus(nil, function(Menu)
            return not (Library:MouseIsOverFrame(Menu.Menu, Location) or Library:MouseIsOverFrame(Menu.Holder, Location))
        end)
    end
end))

--// Tooltip \\--
local TooltipLabel = New("TextLabel", {
    BackgroundColor3 = "BackgroundColor",
    TextSize = 14,
    TextWrapped = true,
    Visible = false,
    ZIndex = 30,
    Parent = ScreenGui,
})
New("UIPadding", {
    PaddingBottom = UDim.new(0, 2),
    PaddingLeft = UDim.new(0, 4),
    PaddingRight = UDim.new(0, 4),
    PaddingTop = UDim.new(0, 2),
    Parent = TooltipLabel,
})
table.insert(
    Library.Scales,
    New("UIScale", {
        Parent = TooltipLabel,
    })
)
New("UIStroke", {
    Color = "OutlineColor",
    Parent = TooltipLabel,
})
table.insert(
    Library.Corners,
    New("UICorner", {
        CornerRadius = UDim.new(0, Library.CornerRadius / 2),
        Parent = TooltipLabel,
    })
)

local TooltipMeasureId = 0
local LastTooltipText = ""
local LastTooltipMaxWidth = 0

local function UpdateTooltipSize(Force: boolean?)
    if Library.Unloaded or not TooltipLabel.Visible then
        return
    end

    local MaxWidth = math.max(
        40,
        (workspace.CurrentCamera.ViewportSize.X - TooltipLabel.AbsolutePosition.X - 8) / Library.DPIScale
    )

    if
        not Force
        and TooltipLabel.Text == LastTooltipText
        and math.abs(MaxWidth - LastTooltipMaxWidth) < 1
        and TooltipLabel.Size.X.Offset > 0
    then
        return
    end

    TooltipMeasureId += 1
    local MeasureId = TooltipMeasureId
    local Text = TooltipLabel.Text

    local X, Y = Library:GetTextBounds(Text, TooltipLabel.FontFace, TooltipLabel.TextSize, MaxWidth)
    if MeasureId ~= TooltipMeasureId or TooltipLabel.Text ~= Text then
        return
    end

    LastTooltipText = Text
    LastTooltipMaxWidth = MaxWidth
    TooltipLabel.Size = UDim2.fromOffset(X + 8, Y + 4)
end

TooltipLabel:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
    UpdateTooltipSize(false)
end)

local CurrentHoverInstance
function Library:AddTooltip(InfoStr: string, DisabledInfoStr: string, HoverInstance: GuiObject)
    local TooltipTable = {
        Disabled = false,
        Hovering = false,
        Signals = {},
    }

    local function DoHover()
        if
            CurrentHoverInstance == HoverInstance
            or Library.ActiveDialog
            or (CurrentMenu and not HoverInstance:IsDescendantOf(CurrentMenu.Menu) and Library:MouseIsOverFrame(CurrentMenu.Menu, Mouse))
            or (TooltipTable.Disabled and typeof(DisabledInfoStr) ~= "string")
            or (not TooltipTable.Disabled and typeof(InfoStr) ~= "string")
        then
            return
        end
        CurrentHoverInstance = HoverInstance

        local HolderGui = HoverInstance:FindFirstAncestorOfClass("ScreenGui")
        if HolderGui and HolderGui ~= ScreenGui and Library.ActiveLoading and HolderGui == Library.ActiveLoading.ScreenGui then
            TooltipLabel.Parent = HolderGui
        else
            TooltipLabel.Parent = ScreenGui
        end

        TooltipLabel.Text = TooltipTable.Disabled and DisabledInfoStr or InfoStr
        TooltipLabel.Position = UDim2.fromOffset(
            Mouse.X + (Library.ShowCustomCursor and 8 or 14),
            Mouse.Y + (Library.ShowCustomCursor and 8 or 12)
        )
        TooltipLabel.Visible = true
        UpdateTooltipSize(true)

        while
            (Library.Toggled or Library.ActiveLoading)
            and not Library.ActiveDialog
            and Library:MouseIsOverFrame(HoverInstance, Mouse)
            and not (CurrentMenu and not HoverInstance:IsDescendantOf(CurrentMenu.Menu) and Library:MouseIsOverFrame(CurrentMenu.Menu, Mouse))
        do
            TooltipLabel.Position = UDim2.fromOffset(
                Mouse.X + (Library.ShowCustomCursor and 8 or 14),
                Mouse.Y + (Library.ShowCustomCursor and 8 or 12)
            )

            RunService.RenderStepped:Wait()
        end

        TooltipLabel.Visible = false
        CurrentHoverInstance = nil
    end

    local function GiveSignal(Connection: RBXScriptConnection | RBXScriptSignal)
        local ConnectionType = typeof(Connection)
        if Connection and (ConnectionType == "RBXScriptConnection" or ConnectionType == "RBXScriptSignal") then
            table.insert(TooltipTable.Signals, Connection)
        end

        return Connection
    end

    GiveSignal(HoverInstance.MouseEnter:Connect(DoHover))
    GiveSignal(HoverInstance.MouseMoved:Connect(DoHover))
    GiveSignal(HoverInstance.MouseLeave:Connect(function()
        if CurrentHoverInstance ~= HoverInstance then
            return
        end

        TooltipLabel.Visible = false
        CurrentHoverInstance = nil
    end))

    function TooltipTable:Destroy()
        for Index = #TooltipTable.Signals, 1, -1 do
            local Connection = table.remove(TooltipTable.Signals, Index)
            if Connection and Connection.Connected then
                Connection:Disconnect()
            end
        end

        if CurrentHoverInstance == HoverInstance then
            if TooltipLabel then
                TooltipLabel.Visible = false
            end

            CurrentHoverInstance = nil
        end
    end

    table.insert(Tooltips, TooltipLabel)
    return TooltipTable
end

function Library:OnUnload(Callback)
    table.insert(Library.UnloadSignals, Callback)
end

local BaseAddons, BaseGroupbox = {}, {}
do
    local Funcs = {}

    function Funcs:AddKeyPicker(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.KeyPicker)

        local ParentObj = self
        local ToggleLabel = ParentObj.TextLabel

        if ParentObj.Type == "Button" or ParentObj.Type == "SubButton" then
            assert(Info.Mode == "Press", "KeyPicker on Buttons can only be applied with the 'Press' mode.")

            ToggleLabel = ParentObj.Base
        end

        local KeyPicker = {
            Connections = {},

            Text = Info.Text,
            Value = Info.Default, -- Key
            Modifiers = Info.DefaultModifiers, -- Modifiers
            DisplayValue = Info.Default, -- Picker Text

            Blacklisted = Info.Blacklisted,
            BlacklistedModifiers = Info.BlacklistedModifiers,
            Whitelisted = Info.Whitelisted,
            WhitelistedModifiers = Info.WhitelistedModifiers,

            Toggled = false,
            Mode = Info.Mode,
            SyncToggleState = Info.SyncToggleState,

            NoUI = Info.NoUI == true,
            MenuVisible = Info.NoUI ~= true,

            Callback = Info.Callback,
            ChangedCallback = Info.ChangedCallback,
            Changed = Info.Changed,
            Clicked = Info.Clicked,

            Type = "KeyPicker",
            Idx = Idx,
            ParentControl = ParentObj,
        }

        if KeyPicker.Mode == "Press" then
            assert(ParentObj.Type == "Label" or ParentObj.Type == "Button" or ParentObj.Type == "SubButton", "KeyPicker with the mode 'Press' can be only applied on Labels and Buttons.")

            KeyPicker.SyncToggleState = false
            Info.Modes = { "Press" }
            Info.Mode = "Press"
        end

        if KeyPicker.SyncToggleState then
            Info.Modes = { "Toggle", "Hold" }

            if not table.find(Info.Modes, Info.Mode) then
                Info.Mode = "Toggle"
            end
        end

        local Picking = false
        local IsForButton = ParentObj.Type == "Button" or ParentObj.Type == "SubButton"

        -- Special Keys
        local SpecialKeys = {
            ["MB1"] = Enum.UserInputType.MouseButton1,
            ["MB2"] = Enum.UserInputType.MouseButton2,
            ["MB3"] = Enum.UserInputType.MouseButton3,
        }

        local SpecialKeysInput = {
            [Enum.UserInputType.MouseButton1] = "MB1",
            [Enum.UserInputType.MouseButton2] = "MB2",
            [Enum.UserInputType.MouseButton3] = "MB3",
        }

        -- Modifiers
        local Modifiers = {
            ["LAlt"] = Enum.KeyCode.LeftAlt,
            ["RAlt"] = Enum.KeyCode.RightAlt,

            ["LCtrl"] = Enum.KeyCode.LeftControl,
            ["RCtrl"] = Enum.KeyCode.RightControl,

            ["LShift"] = Enum.KeyCode.LeftShift,
            ["RShift"] = Enum.KeyCode.RightShift,

            ["Tab"] = Enum.KeyCode.Tab,
            ["CapsLock"] = Enum.KeyCode.CapsLock,
        }

        local ModifiersInput = {
            [Enum.KeyCode.LeftAlt] = "LAlt",
            [Enum.KeyCode.RightAlt] = "RAlt",

            [Enum.KeyCode.LeftControl] = "LCtrl",
            [Enum.KeyCode.RightControl] = "RCtrl",

            [Enum.KeyCode.LeftShift] = "LShift",
            [Enum.KeyCode.RightShift] = "RShift",

            [Enum.KeyCode.Tab] = "Tab",
            [Enum.KeyCode.CapsLock] = "CapsLock",
        }

        local IsModifierInput = function(Input)
            return Input.UserInputType == Enum.UserInputType.Keyboard and ModifiersInput[Input.KeyCode] ~= nil
        end

        local GetActiveModifiers = function()
            local ActiveModifiers = {}

            for Name, Input in Modifiers do
                if table.find(ActiveModifiers, Name) then
                    continue
                end
                if not UserInputService:IsKeyDown(Input) then
                    continue
                end

                table.insert(ActiveModifiers, Name)
            end

            return ActiveModifiers
        end

        local AreModifiersHeld = function(Required)
            if not (typeof(Required) == "table" and GetTableSize(Required) > 0) then
                return true
            end

            local ActiveModifiers = GetActiveModifiers()
            local Holding = true

            for _, Name in Required do
                if table.find(ActiveModifiers, Name) then
                    continue
                end

                Holding = false
                break
            end

            return Holding
        end

        local IsInputDown = function(Input)
            if not Input then
                return false
            end

            if SpecialKeysInput[Input.UserInputType] ~= nil then
                return UserInputService:IsMouseButtonPressed(Input.UserInputType)
                    and not UserInputService:GetFocusedTextBox()
            elseif Input.UserInputType == Enum.UserInputType.Keyboard then
                return UserInputService:IsKeyDown(Input.KeyCode) and not UserInputService:GetFocusedTextBox()
            else
                return false
            end
        end

        local ConvertToInputModifiers = function(CurrentModifiers)
            local InputModifiers = {}

            for _, name in CurrentModifiers do
                table.insert(InputModifiers, Modifiers[name])
            end

            return InputModifiers
        end

        local VerifyModifiers = function(CurrentModifiers)
            if typeof(CurrentModifiers) ~= "table" then
                return {}
            end

            local ValidModifiers = {}

            for _, name in CurrentModifiers do
                if not Modifiers[name] then
                    continue
                end

                table.insert(ValidModifiers, name)
            end

            return ValidModifiers
        end

        KeyPicker.Modifiers = VerifyModifiers(KeyPicker.Modifiers)

        local SlideOverflow = true
        local LastDisplayText = nil
        local MaxPickerWidth = 85
        local SlidingLabel

        local SlideForwardTween
        local SlideBackTween
        local HandleForwardTween = function(State)
            if State ~= Enum.PlaybackState.Completed then
                return
            end

            task.wait(1.5)
            if SlideBackTween then
                SlideBackTween:Play()
            end
        end

        local HandleBackTween = function(State)
            if State ~= Enum.PlaybackState.Completed then
                return
            end

            task.wait(1.5)
            if SlideForwardTween then
                SlideForwardTween:Play()
            end
        end

        local SlideForwardConn, SlideBackConn
        local CancelSlidingTweens = function()
            if SlideForwardConn then
                SlideForwardConn:Disconnect()
                SlideForwardConn = nil
            end

            if SlideBackConn then
                SlideBackConn:Disconnect()
                SlideBackConn = nil
            end

            if SlideForwardTween then
                StopTween(SlideForwardTween, true)
                SlideForwardTween = nil
            end

            if SlideBackTween then
                StopTween(SlideBackTween, true)
                SlideBackTween = nil
            end

            RunService.RenderStepped:Wait()
        end

        local Picker = New("TextButton", {
            BackgroundColor3 = "MainColor",
            Size = UDim2.fromOffset(21, 21),
            Text = (IsForButton and SlideOverflow) and "" or KeyPicker.Value,
            TextSize = 14,
            TextTransparency = 0.4,
            Parent = ToggleLabel,
        })

        if IsForButton and SlideOverflow then
            Picker.ClipsDescendants = true

            SlidingLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 1, 0),
                Position = UDim2.new(0, 0, 0, 0),
                Text = KeyPicker.Value,
                TextSize = 14,
                TextXAlignment = Enum.TextXAlignment.Center,
                Parent = Picker,
            })
        end

        New("UIStroke", {
            Color = "OutlineColor",
            Parent = Picker,
        })

        local PickerCorner = New("UICorner", {
            TopLeftRadius = UDim.new(0, Library.CornerRadius / 2),
            TopRightRadius = UDim.new(0, Library.CornerRadius / 2),
            BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
            BottomLeftRadius = UDim.new(0, Library.CornerRadius / 2),
            Parent = Picker,
        }); table.insert(Library.SpecificCorners, PickerCorner)

        local PickerHoverTween = nil

        local function ApplyPickerTextTransparency(Transparency: number)
            StopTween(PickerHoverTween)
            PickerHoverTween = nil

            Picker.TextTransparency = Transparency
            if SlidingLabel then
                SlidingLabel.TextTransparency = Transparency
            end
        end

        local function TweenPickerTextTransparency(Transparency: number)
            StopTween(PickerHoverTween)

            PickerHoverTween = TweenService:Create(Picker, Library.TweenInfo, {
                TextTransparency = Transparency,
            })
            PickerHoverTween:Play()

            if SlidingLabel then
                TweenService:Create(SlidingLabel, Library.TweenInfo, {
                    TextTransparency = Transparency,
                }):Play()
            end
        end

        table.insert(KeyPicker.Connections, Picker.MouseEnter:Connect(function()
            if ParentObj.Disabled then
                return
            end

            TweenPickerTextTransparency(0)
        end))

        table.insert(KeyPicker.Connections, Picker.MouseLeave:Connect(function()
            if ParentObj.Disabled then
                return
            end

            TweenPickerTextTransparency(0.4)
        end))

        if IsForButton then
            local Holder = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 21),
                Parent = ToggleLabel.Parent,
            })

            New("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                Padding = UDim.new(0, 6),
                Parent = Holder,
            })

            New("UIFlexItem", {
                FlexMode = Enum.UIFlexMode.Fill,
                Parent = ToggleLabel,
            })

            ToggleLabel.Parent = Holder
            Picker.Parent = Holder

            Picker.Size = UDim2.new(0, 18, 1, 0)
        end

        local KeybindsToggle = { Normal = KeyPicker.Mode ~= "Toggle" }
        do
            local Holder = New("TextButton", {
                BackgroundColor3 = "MainColor",
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 16),
                Text = "",
                Visible = not Info.NoUI,
                Parent = Library.KeybindContainer,
            })
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                    Parent = Holder,
                })
            )
            local ButtonStroke = New("UIStroke", {
                Color = "OutlineColor",
                Enabled = false,
                Parent = Holder,
            })
            local ButtonPadding = New("UIPadding", {
                Parent = Holder,
            })

            local Label = New("TextLabel", {
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(0, 1),
                Text = "",
                TextSize = 14,
                TextTransparency = 0.5,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = Holder,
            })

            local Checkbox = New("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                BackgroundColor3 = "MainColor",
                Position = UDim2.fromScale(0, 0.5),
                Size = UDim2.fromOffset(14, 14),
                SizeConstraint = Enum.SizeConstraint.RelativeYY,
                Parent = Holder,
            })
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                    Parent = Checkbox,
                })
            )
            New("UIStroke", {
                Color = "OutlineColor",
                Parent = Checkbox,
            })

            local CheckImage = Library:CreateIcon(CheckIcon, {
                ImageColor3 = "FontColor",
                ImageTransparency = 1,
                Position = UDim2.fromOffset(2, 2),
                Size = UDim2.new(1, -4, 1, -4),
                Parent = Checkbox,
            })

            function KeybindsToggle:Display(State)
                if KeyPicker.Mode == "Press" then
                    Label.TextTransparency = 0.4
                    SetIconProperties(CheckImage, { ImageTransparency = 1 })
                    return
                end

                Label.TextTransparency = State and 0 or 0.5
                SetIconProperties(CheckImage, { ImageTransparency = State and 0 or 1 })
            end

            function KeybindsToggle:SetText(Text)
                Label.Text = Text
            end

            function KeybindsToggle:SetVisibility(Visibility)
                Holder.Visible = Visibility
            end

            function KeybindsToggle:SetNormal(Normal)
                KeybindsToggle.Normal = Normal

                local IsPress = KeyPicker.Mode == "Press"
                Holder.Active = not Normal or IsPress
                Checkbox.Visible = not Normal
                ButtonStroke.Enabled = IsPress
                Holder.BackgroundTransparency = IsPress and 0 or 1
                Holder.AutomaticSize = IsPress and Enum.AutomaticSize.X or Enum.AutomaticSize.None
                Holder.Size = IsPress and UDim2.fromOffset(0, 20) or UDim2.new(1, 0, 0, 16)
                ButtonPadding.PaddingLeft = UDim.new(0, IsPress and 8 or 0)
                ButtonPadding.PaddingRight = UDim.new(0, IsPress and 8 or 0)

                Label.AutomaticSize = Enum.AutomaticSize.X
                Label.Size = UDim2.fromScale(0, 1)
                Label.TextXAlignment = Enum.TextXAlignment.Left
                Label.Position = (not IsPress and not Normal) and UDim2.fromOffset(22, 0) or UDim2.fromOffset(0, 0)
            end

            KeyPicker.DoClick = function(...) end --// make luau lsp shut up
            table.insert(KeyPicker.Connections, Holder.Activated:Connect(function()
                if KeyPicker.Mode == "Press" then
                    KeyPicker:DoClick()
                    return
                end

                if KeybindsToggle.Normal then
                    return
                end

                KeyPicker.Toggled = not KeyPicker.Toggled
                KeyPicker:DoClick()
                KeyPicker:Update()
            end))
            table.insert(KeyPicker.Connections, Holder.MouseEnter:Connect(function()
                if KeyPicker.Mode == "Press" and not ParentObj.Disabled then
                    Label.TextTransparency = 0
                end
            end))
            table.insert(KeyPicker.Connections, Holder.MouseLeave:Connect(function()
                if KeyPicker.Mode == "Press" then
                    Label.TextTransparency = 0.4
                end
            end))

            KeybindsToggle.Holder = Holder
            KeybindsToggle.Label = Label
            KeybindsToggle.Checkbox = Checkbox
            KeybindsToggle.Loaded = true
            table.insert(Library.KeybindToggles, KeybindsToggle)
        end

        local ModeButtons = {}
        local ModeCorners = {}
        local TotalModeButtons = GetTableSize(Info.Modes) + 1
        local MenuCornersOnly = if TotalModeButtons == 1 then "no_left" else "no_top_left"

        local MenuTable
        MenuTable = Library:AddContextMenu(Picker, UDim2.fromOffset(62, 0), function()
            return { Picker.AbsoluteSize.X + 1.5, 0.5 }
        end, 1, function(Active: boolean)
            local Half = UDim.new(0, Library.CornerRadius / 2)
            local Zero = UDim.new(0, 0)

            PickerCorner.TopLeftRadius = Half
            PickerCorner.BottomLeftRadius = Half
            PickerCorner.TopRightRadius = Active and Zero or Half
            PickerCorner.BottomRightRadius = Active and Zero or Half

            local MenuCorner = MenuTable and MenuTable.Corner
            if MenuCorner then
                if MenuCornersOnly == "no_left" then
                    MenuCorner.TopLeftRadius = Zero
                    MenuCorner.BottomLeftRadius = Zero
                    MenuCorner.TopRightRadius = Half
                    MenuCorner.BottomRightRadius = Half
                else
                    MenuCorner.TopLeftRadius = Zero
                    MenuCorner.TopRightRadius = Half
                    MenuCorner.BottomRightRadius = Half
                    MenuCorner.BottomLeftRadius = Half
                end
            end

            for _, Entry in ModeCorners do
                local Corner = Entry.Corner
                if Entry.Style == "single" then
                    Corner.TopLeftRadius = Zero
                    Corner.BottomLeftRadius = Zero
                    Corner.TopRightRadius = Half
                    Corner.BottomRightRadius = Half
                elseif Entry.Style == "first" then
                    Corner.TopLeftRadius = Zero
                    Corner.TopRightRadius = Half
                    Corner.BottomLeftRadius = Zero
                    Corner.BottomRightRadius = Zero
                elseif Entry.Style == "last" then
                    Corner.TopLeftRadius = Zero
                    Corner.TopRightRadius = Zero
                    Corner.BottomLeftRadius = Half
                    Corner.BottomRightRadius = Half
                end
            end
        end, false, MenuCornersOnly, "KeyPicker")
        KeyPicker.Menu = MenuTable

        for Index, Mode in Info.Modes do
            local ModeButton = {}

            local Button = New("TextButton", {
                BackgroundColor3 = "MainColor",
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, IsForButton and 21 or (TotalModeButtons == 1 and 18 or 19)),
                Text = Mode,
                TextSize = 14,
                TextTransparency = 0.5,
                Parent = MenuTable.Menu,
            })
            ModeButton.Button = Button

            if Index == 1 and TotalModeButtons == 1 then
                local Corner = New("UICorner", {
                    TopLeftRadius = UDim.new(0, 0),
                    TopRightRadius = UDim.new(0, Library.CornerRadius / 2),
                    BottomLeftRadius = UDim.new(0, 0),
                    BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
                    Parent = Button,
                })
                table.insert(Library.SpecificCorners, Corner)
                table.insert(ModeCorners, { Corner = Corner, Style = "single" })
            elseif Index == 1 then
                local Corner = New("UICorner", {
                    TopLeftRadius = UDim.new(0, 0),
                    TopRightRadius = UDim.new(0, Library.CornerRadius / 2),
                    BottomLeftRadius = UDim.new(0, 0),
                    BottomRightRadius = UDim.new(0, 0),
                    Parent = Button,
                })
                table.insert(Library.SpecificCorners, Corner)
                table.insert(ModeCorners, { Corner = Corner, Style = "first" })
            elseif Index == TotalModeButtons then
                local Corner = New("UICorner", {
                    TopLeftRadius = UDim.new(0, 0),
                    TopRightRadius = UDim.new(0, 0),
                    BottomLeftRadius = UDim.new(0, Library.CornerRadius / 2),
                    BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
                    Parent = Button,
                })
                table.insert(Library.SpecificCorners, Corner)
                table.insert(ModeCorners, { Corner = Corner, Style = "last" })
            end

            function ModeButton:Select()
                for _, Button in ModeButtons do
                    Button:Deselect()
                end

                KeyPicker.Mode = Mode

                Button.BackgroundTransparency = 0
                Button.TextTransparency = 0

                MenuTable:Close()
                if KeyPicker.Update then
                    KeyPicker:Update()
                end
            end

            function ModeButton:Deselect()
                KeyPicker.Mode = nil

                Button.BackgroundTransparency = 1
                Button.TextTransparency = 0.5
            end

            table.insert(KeyPicker.Connections, Button.Activated:Connect(function()
                ModeButton:Select()
            end))

            table.insert(KeyPicker.Connections, Button.MouseEnter:Connect(function()
                if KeyPicker.Mode == Mode then
                    return
                end

                TweenService:Create(Button, Library.TweenInfo, {
                    BackgroundTransparency = 0.7,
                    TextTransparency = 0.1,
                }):Play()
            end))

            table.insert(KeyPicker.Connections, Button.MouseLeave:Connect(function()
                if KeyPicker.Mode == Mode then
                    return
                end

                TweenService:Create(Button, Library.TweenInfo, {
                    BackgroundTransparency = 1,
                    TextTransparency = 0.5,
                }):Play()
            end))

            if KeyPicker.Mode == Mode then
                ModeButton:Select()
            end

            ModeButtons[Mode] = ModeButton
        end

        do
            local RemoveButton = New("TextButton", {
                BackgroundColor3 = "MainColor",
                BackgroundTransparency = 1,
                LayoutOrder = TotalModeButtons,
                Size = UDim2.new(1, 0, 0, IsForButton and 21 or 19),
                Text = "Remove",
                TextSize = 14,
                TextTransparency = 0.5,
                Parent = MenuTable.Menu,
            })

            local Corner = New("UICorner", {
                TopLeftRadius = UDim.new(0, 0),
                TopRightRadius = UDim.new(0, 0),
                BottomLeftRadius = UDim.new(0, Library.CornerRadius / 2),
                BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = RemoveButton,
            })
            table.insert(Library.SpecificCorners, Corner)
            table.insert(ModeCorners, { Corner = Corner, Style = "last" })

            table.insert(KeyPicker.Connections, RemoveButton.Activated:Connect(function()
                MenuTable:Close()
                KeyPicker:SetValue({ "None", KeyPicker.Mode, {} })
            end))

            table.insert(KeyPicker.Connections, RemoveButton.MouseEnter:Connect(function()
                TweenService:Create(RemoveButton, Library.TweenInfo, {
                    BackgroundTransparency = 0.7,
                    TextTransparency = 0.1,
                }):Play()
            end))

            table.insert(KeyPicker.Connections, RemoveButton.MouseLeave:Connect(function()
                TweenService:Create(RemoveButton, Library.TweenInfo, {
                    BackgroundTransparency = 1,
                    TextTransparency = 0.5,
                }):Play()
            end))
        end

        local SetPickingState = function(State, SkipUpdate: boolean?)
            Picking = State
            Library.IsPicking = State

            if ParentObj then
                ParentObj.AnyKeyPickerPicking = Picking
            end

            if IsForButton then
                ToggleLabel.Visible = not Picking
                LastDisplayText = nil
                RunService.RenderStepped:Wait()
            end

            if SkipUpdate ~= true then
                (KeyPicker :: any):Update()
            end
        end

        function KeyPicker:Display(PickerText)
            if Library.Unloaded then
                return
            end

            local DisplayText = PickerText or KeyPicker.DisplayValue
            if IsForButton and SlideOverflow then
                local X, _Y = Library:GetTextBounds(
                    DisplayText,
                    Picker.FontFace,
                    Picker.TextSize,
                    10000
                )

                local OffsetScale = X + 9
                local TextChanged = LastDisplayText ~= DisplayText
                local LabelWidth

                SlidingLabel.Text = DisplayText
                LastDisplayText = DisplayText

                if Picking then
                    Picker.Size = UDim2.new(1, 0, 1, 0)
                    RunService.RenderStepped:Wait()
                    LabelWidth = Picker.AbsoluteSize.X

                    if LabelWidth <= 0 then
                        LabelWidth = MaxPickerWidth
                    end
                else
                    LabelWidth = math.min(OffsetScale, MaxPickerWidth)
                    Picker.Size = UDim2.new(0, LabelWidth, 1, 0)
                end

                if OffsetScale > LabelWidth then
                    SlidingLabel.TextXAlignment = Enum.TextXAlignment.Left
                    SlidingLabel.Size = UDim2.new(0, OffsetScale, 1, 0)

                    local OverflowDistance = OffsetScale - LabelWidth - 4.5
                    if OverflowDistance > 0 then
                        if TextChanged or not SlideForwardTween then
                            SlidingLabel.Position = UDim2.fromOffset(4.5, 0)
                            CancelSlidingTweens()

                            local Duration = math.max(OverflowDistance / 25, 0.35)
                            local TweenInfo = TweenInfo.new(
                                Duration,
                                Enum.EasingStyle.Linear,
                                Enum.EasingDirection.InOut
                            )

                            SlideForwardTween = TweenService:Create(SlidingLabel, TweenInfo, {
                                Position = UDim2.fromOffset(-OverflowDistance, 0),
                            })

                            SlideBackTween = TweenService:Create(SlidingLabel, TweenInfo, {
                                Position = UDim2.fromOffset(4.5, 0),
                            })

                            SlideForwardTween:Play()

                            if SlideForwardConn then
                                SlideForwardConn:Disconnect()
                            end

                            if SlideBackConn then
                                SlideBackConn:Disconnect()
                            end

                            SlideForwardConn = SlideForwardTween.Completed:Connect(HandleForwardTween)
                            SlideBackConn = SlideBackTween.Completed:Connect(HandleBackTween)
                        end
                    else
                        CancelSlidingTweens()

                        SlidingLabel.TextXAlignment = Enum.TextXAlignment.Center
                        SlidingLabel.Size = UDim2.new(1, 0, 1, 0)
                        SlidingLabel.Position = UDim2.new(0, 0, 0, 0)
                    end
                else
                    CancelSlidingTweens()

                    SlidingLabel.TextXAlignment = Enum.TextXAlignment.Center
                    SlidingLabel.Size = UDim2.new(1, 0, 1, 0)
                    SlidingLabel.Position = UDim2.new(0, 0, 0, 0)
                end
            else
                local X, Y = Library:GetTextBounds(
                    DisplayText,
                    Picker.FontFace,
                    Picker.TextSize,
                    ToggleLabel.AbsoluteSize.X / Library.DPIScale
                )
                Picker.Text = DisplayText
                Picker.Size = IsForButton and UDim2.new(0, X + 9, 1, 0) or UDim2.fromOffset(X + 9, 21)
            end
        end

        function KeyPicker:Update()
            local Disabled = ParentObj.Disabled == true

            if Disabled and Picking then
                SetPickingState(false, true)
            end

            KeyPicker:Display()

            Picker.Active = not Disabled
            ApplyPickerTextTransparency(Disabled and 0.8 or 0.4)

            if Disabled then
                if MenuTable.Active then
                    MenuTable:Close()
                end
            end

            if KeyPicker.Mode == "Toggle" and ParentObj.Type == "Toggle" and ParentObj.Disabled then
                KeybindsToggle:SetVisibility(false)
                return
            end

            local State = KeyPicker:GetState()
            local ShowToggle = Library.ShowToggleFrameInKeybinds and KeyPicker.Mode == "Toggle"

            if KeyPicker.SyncToggleState and ParentObj.Value ~= State then
                ParentObj:SetValue(State)
                State = KeyPicker:GetState()
            end

            if Info.NoUI then
                return
            end

            if KeybindsToggle.Loaded then
                if ShowToggle then
                    KeybindsToggle:SetNormal(false)
                else
                    KeybindsToggle:SetNormal(true)
                end

                KeybindsToggle:SetText(("[%s] %s (%s)"):format(KeyPicker.DisplayValue, KeyPicker.Text, KeyPicker.Mode))
                KeybindsToggle:SetVisibility(KeyPicker.MenuVisible ~= false)
                KeybindsToggle:Display(State)
            end
        end

        function KeyPicker:GetState()
            if KeyPicker.Mode == "Always" then
                return true
            elseif KeyPicker.Mode == "Hold" then
                local Key = KeyPicker.Value
                if Key == "None" then
                    return false
                end

                if not AreModifiersHeld(KeyPicker.Modifiers) then
                    return false
                end

                if Picking then
                    return false
                end

                if SpecialKeys[Key] ~= nil then
                    if Library.Toggled then
                        return false
                    end

                    return UserInputService:IsMouseButtonPressed(SpecialKeys[Key])
                        and not UserInputService:GetFocusedTextBox()
                else
                    return UserInputService:IsKeyDown(Enum.KeyCode[Key] :: any) and not UserInputService:GetFocusedTextBox()
                end
            else
                return KeyPicker.Toggled
            end
        end

        function KeyPicker:OnChanged(Func)
            KeyPicker.Changed = Func
        end

        function KeyPicker:OnClick(Func)
            KeyPicker.Clicked = Func
        end

        function KeyPicker:DoClick()
            if Picking or ParentObj.Disabled then
                return
            end

            if KeyPicker.Mode == "Press" then
                if KeyPicker.Toggled and Info.WaitForCallback == true then
                    return
                end

                KeyPicker.Toggled = true
            end

            Library:SafeCallback(KeyPicker.Callback, KeyPicker.Toggled)
            Library:SafeCallback(KeyPicker.Clicked, KeyPicker.Toggled)

            if IsForButton then
                Library:SafeCallback(ParentObj.Func, KeyPicker.Toggled)
            end

            if Library.ToggleKeybind == KeyPicker and Library.Toggle then
                Library:Toggle()
            end

            if KeyPicker.Mode == "Press" then
                KeyPicker.Toggled = false
            end
        end

        function KeyPicker:RunChanged(IsKeyValid, KeyCode)
            if ParentObj.Disabled then
                return
            end

            if IsKeyValid == nil or KeyCode == nil then
                IsKeyValid, KeyCode = pcall(function()
                    if KeyPicker.Value == "None" then
                        return nil
                    end

                    if SpecialKeys[KeyPicker.Value] == nil then
                        return Enum.KeyCode[KeyPicker.Value]
                    end

                    return SpecialKeys[KeyPicker.Value]
                end)
            end

            local NewModifiers = ConvertToInputModifiers(KeyPicker.Modifiers)
            Library:SafeCallback(KeyPicker.ChangedCallback, KeyCode, NewModifiers)
            Library:SafeCallback(KeyPicker.Changed, KeyCode, NewModifiers)
        end

        function KeyPicker:SetValue(Data)
            local Key, Mode, Modifiers = Data[1], Data[2], Data[3]

            local IsKeyValid, KeyCode = pcall(function()
                if Key == "None" then
                    Key = nil
                    return nil
                end

                if SpecialKeys[Key] == nil then
                    return Enum.KeyCode[Key]
                end

                return SpecialKeys[Key]
            end)

            if Key == nil then
                KeyPicker.Value = "None"
            elseif IsKeyValid then
                KeyPicker.Value = Key
            else
                KeyPicker.Value = "Unknown"
            end

            KeyPicker.Modifiers =
                VerifyModifiers(if typeof(Modifiers) == "table" then Modifiers else KeyPicker.Modifiers)
            KeyPicker.DisplayValue = if GetTableSize(KeyPicker.Modifiers) > 0
                then (table.concat(KeyPicker.Modifiers, " + ") .. " + " .. KeyPicker.Value)
                else KeyPicker.Value

            if ModeButtons[Mode] then
                ModeButtons[Mode]:Select()
            end

            KeyPicker:Update()
            KeyPicker:RunChanged(IsKeyValid, KeyCode)
        end

        function KeyPicker:SetText(Text)
            KeyPicker.Text = Text
            KeybindsToggle:SetText(Text)
            KeyPicker:Update()

            local KeybindMenu = Library.KeybindMenu
            if KeybindMenu and KeybindMenu.SettingsOpen then
                KeybindMenu:RefreshSettings()
            end
        end

        function KeyPicker:SetMenuVisibility(Visible: boolean)
            assert(typeof(Visible) == "boolean", "Visible must be a boolean")

            KeyPicker.MenuVisible = Visible
            KeyPicker:Update()

            local KeybindMenu = Library.KeybindMenu
            if KeybindMenu and KeybindMenu.SettingsOpen then
                KeybindMenu:RefreshSettings()
            end
        end

        table.insert(KeyPicker.Connections, Picker.Activated:Connect(function()
            if Picking or Library.IsPicking or ParentObj.Disabled then
                return
            end

            SetPickingState(true)

            if IsForButton and SlideOverflow then
                KeyPicker:Display("...")
            else
                Picker.Text = "..."
                Picker.Size = IsForButton and UDim2.new(0, 29, 1, 0) or UDim2.fromOffset(29, 21)
            end

            -- Wait for any input --
            local ActiveModifiers = {}
            local CurrentInput = nil

            local IsValidInput = function(InputObj)
                if InputObj.KeyCode == Enum.KeyCode.Escape then
                    return true
                end

                local IsMod = IsModifierInput(InputObj)
                local KeyName
                if SpecialKeysInput[InputObj.UserInputType] ~= nil then
                    KeyName = SpecialKeysInput[InputObj.UserInputType]
                elseif InputObj.UserInputType == Enum.UserInputType.Keyboard then
                    if IsMod then
                        KeyName = ModifiersInput[InputObj.KeyCode]
                    else
                        KeyName = InputObj.KeyCode.Name
                    end
                end

                if KeyName then
                    if IsMod then
                        if KeyPicker.WhitelistedModifiers and #KeyPicker.WhitelistedModifiers > 0 and not table.find(KeyPicker.WhitelistedModifiers, KeyName) then
                            return false
                        end

                        if KeyPicker.BlacklistedModifiers and table.find(KeyPicker.BlacklistedModifiers, KeyName) then
                            return false
                        end
                    else
                        if KeyPicker.Whitelisted and #KeyPicker.Whitelisted > 0 and not table.find(KeyPicker.Whitelisted, KeyName) then
                            return false
                        end

                        if KeyPicker.Blacklisted and table.find(KeyPicker.Blacklisted, KeyName) then
                            return false
                        end
                    end
                end

                return true
            end

            -- Wait for the first valid InputBegan --
            while true do
                local InputObj = UserInputService.InputBegan:Wait()
                if UserInputService:GetFocusedTextBox() ~= nil then
                    SetPickingState(false)
                    return
                end

                if IsValidInput(InputObj) then
                    CurrentInput = InputObj
                    break
                end
            end

            -- If it's a modifier key, we wait for either its release or another input --
            while IsModifierInput(CurrentInput) do
                if CurrentInput.KeyCode == Enum.KeyCode.Escape then
                    break
                end

                -- Display the current state including the current modifier key --
                local ModName = ModifiersInput[CurrentInput.KeyCode]
                if ModName then
                    local text = if #ActiveModifiers > 0 then table.concat(ActiveModifiers, " + ") .. " + " .. ModName .. " + ..." else ModName .. " + ..."
                    KeyPicker:Display(text)
                end

                local NextInput = nil
                local Released = false

                local BeganConn
                local EndedConn

                BeganConn = UserInputService.InputBegan:Connect(function(InputObj)
                    if UserInputService:GetFocusedTextBox() ~= nil then
                        return
                    end
                    if IsValidInput(InputObj) then
                        NextInput = InputObj
                    end
                end)

                EndedConn = UserInputService.InputEnded:Connect(function(InputObj)
                    if InputObj.KeyCode == CurrentInput.KeyCode then
                        Released = true
                    end
                end)

                repeat
                    task.wait()
                until Released or NextInput or UserInputService:GetFocusedTextBox() ~= nil or Library.Unloaded

                if BeganConn then BeganConn:Disconnect() end
                if EndedConn then EndedConn:Disconnect() end

                if UserInputService:GetFocusedTextBox() ~= nil or Library.Unloaded then
                    SetPickingState(false)
                    return
                end

                if Released then
                    break -- Use modifier key as bind
                elseif NextInput then
                    -- Add another modifier or continue to normal key
                    local OldModName = ModifiersInput[CurrentInput.KeyCode]
                    if OldModName and not table.find(ActiveModifiers, OldModName) then
                        ActiveModifiers[#ActiveModifiers + 1] = OldModName
                    end

                    CurrentInput = NextInput
                    if CurrentInput.KeyCode == Enum.KeyCode.Escape then
                        break
                    end
                end
            end

            local Key = "Unknown"
            if SpecialKeysInput[CurrentInput.UserInputType] ~= nil then
                Key = SpecialKeysInput[CurrentInput.UserInputType]
            elseif CurrentInput.UserInputType == Enum.UserInputType.Keyboard then
                Key = CurrentInput.KeyCode == Enum.KeyCode.Escape and "None" or CurrentInput.KeyCode.Name
            end

            ActiveModifiers = if CurrentInput.KeyCode == Enum.KeyCode.Escape or Key == "Unknown" then {} else ActiveModifiers

            KeyPicker.Toggled = if ParentObj.Type == "Toggle" then ParentObj.Value else false
            KeyPicker:SetValue({ Key, KeyPicker.Mode, ActiveModifiers })

            repeat
                task.wait()
            until not IsInputDown(CurrentInput) or UserInputService:GetFocusedTextBox()

            SetPickingState(false)
        end))

        table.insert(KeyPicker.Connections, Picker.MouseButton2Click:Connect(function()
            if ParentObj.Disabled then
                return
            end

            MenuTable:Toggle()
        end))

        table.insert(KeyPicker.Connections, UserInputService.InputBegan:Connect(function(Input: InputObject)
            if Library.Unloaded then
                return
            end

            local IsMouse = IsMouseClickInput(Input)
            if
                ParentObj.Disabled
                or KeyPicker.Mode == "Always"
                or KeyPicker.Value == "Unknown"
                or KeyPicker.Value == "None"
                or Picking
                or Library.IsPicking
                or UserInputService:GetFocusedTextBox()
                or (IsMouse and Library.Toggled)
            then
                return
            end

            local Key = KeyPicker.Value
            local HoldingModifiers = AreModifiersHeld(KeyPicker.Modifiers)
            local HoldingKey = false

            if
                Key
                and HoldingModifiers == true
                and (
                    SpecialKeysInput[Input.UserInputType] == Key
                    or (Input.UserInputType == Enum.UserInputType.Keyboard and Input.KeyCode.Name == Key)
                )
            then
                HoldingKey = true
            end

            if HoldingKey then
                if KeyPicker.Mode == "Toggle" then
                    KeyPicker.Toggled = not KeyPicker.Toggled
                    KeyPicker:DoClick()
                elseif KeyPicker.Mode == "Press" then
                    KeyPicker:DoClick()
                elseif KeyPicker.Mode == "Hold" then
                    InputChanged = Input.Changed:Connect(function()
                        if KeyPicker:GetState() then
                            return
                        end

                        KeyPicker:Update()
                        if InputChanged and InputChanged.Connected then
                            InputChanged:Disconnect()
                            InputChanged = nil
                        end
                    end)
                end

                KeyPicker:Update()
            end
        end))

        KeyPicker:Update()
        KeyPicker.MirrorModeButtons = ModeButtons
        KeyPicker.MirrorControls = {
            Holder = Picker,
            Menu = MenuTable and MenuTable.Menu,
            OpenOnRightClick = true,
        }

        if not ParentObj.Addons then
            ParentObj.Addons = {}
        end

        table.insert(ParentObj.Addons, KeyPicker)

        KeyPicker.Default = KeyPicker.Value
        KeyPicker.DefaultModifiers = table.clone(KeyPicker.Modifiers or {})

        function KeyPicker:Destroy()
            KeyPicker.Destroyed = true

            if SlideForwardConn then
                SlideForwardConn:Disconnect()
                SlideForwardConn = nil
            end

            if SlideBackConn then
                SlideBackConn:Disconnect()
                SlideBackConn = nil
            end

            if KeyPicker.Connections then
                for _, Connection in KeyPicker.Connections do
                    Connection:Disconnect()
                end
            end

            if KeybindsToggle and KeybindsToggle.Loaded then
                if KeybindsToggle.Holder then
                    KeybindsToggle.Holder:Destroy()
                end
                local KTIdx = table.find(Library.KeybindToggles, KeybindsToggle)
                if KTIdx then
                    table.remove(Library.KeybindToggles, KTIdx)
                end
            end

            if MenuTable then
                MenuTable:Destroy()
            end

            if IsForButton and SlideOverflow then
                if SlideForwardTween then
                    SlideForwardTween:Destroy()
                end

                if SlideBackTween then
                    SlideBackTween:Destroy()
                end
            end

            if Picker then
                Picker:Destroy()
            end

            if ParentObj and ParentObj.Addons then
                local AddonIdx = table.find(ParentObj.Addons, KeyPicker)

                if AddonIdx then
                    table.remove(ParentObj.Addons, AddonIdx)
                end
            end

            Options[Idx] = nil

            local KeybindMenu = Library.KeybindMenu
            if KeybindMenu and KeybindMenu.SettingsOpen then
                KeybindMenu:RefreshSettings()
            end
        end

        Options[Idx] = KeyPicker

        local KeybindMenu = Library.KeybindMenu
        if KeybindMenu and KeybindMenu.SettingsOpen then
            KeybindMenu:RefreshSettings()
        end

        return self
    end

    local HueSequenceTable = {}
    for Hue = 0, 1, 0.1 do
        table.insert(HueSequenceTable, ColorSequenceKeypoint.new(Hue, Color3.fromHSV(Hue, 1, 1)))
    end
    function Funcs:AddColorPicker(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.ColorPicker)

        local ParentObj = self
        local ToggleLabel = ParentObj.TextLabel

        local ColorPicker = {
            Connections = {},
            Destroyed = false,

            Value = Info.Default,

            Transparency = Info.Transparency or 0,
            Title = Info.Title,

            Callback = Info.Callback,
            Changed = Info.Changed,

            Type = "ColorPicker",
        }
        ColorPicker.Hue, ColorPicker.Sat, ColorPicker.Vib = ColorPicker.Value:ToHSV()

        local Holder = New("TextButton", {
            BackgroundColor3 = ColorPicker.Value,
            Size = UDim2.fromOffset(21, 21),
            Text = "",
            Parent = ToggleLabel,
        })

        local HolderStroke = New("UIStroke", {
            Color = Library:GetDarkerColor(ColorPicker.Value),
            Parent = Holder,
        })

        local ColorPickerCorner = New("UICorner", {
            TopLeftRadius = UDim.new(0, Library.CornerRadius / 2),
            TopRightRadius = UDim.new(0, Library.CornerRadius / 2),
            BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
            BottomLeftRadius = UDim.new(0, Library.CornerRadius / 2),
            Parent = Holder,
        }); table.insert(Library.SpecificCorners, ColorPickerCorner)

        local HolderTransparency = New("ImageLabel", {
            Image = CustomImageManager.GetAsset("TransparencyTexture"),
            ImageTransparency = (1 - ColorPicker.Transparency),
            ScaleType = Enum.ScaleType.Tile,
            Position = UDim2.new(0, -1, 0, -1),
            Size = UDim2.new(1, 2, 1, 2),
            TileSize = UDim2.fromOffset(9, 9),
            Parent = Holder,
        })

        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = HolderTransparency,
            })
        )

        --// Color Menu \\--
        local MapSize = Library.IsMobile and 140 or 200
        local BarWidth = 16
        local MenuWidth = MapSize + BarWidth + 6 + 12
        if Info.Transparency then
            MenuWidth += BarWidth + 6
        end

        local ColorMenu
        local FooterCorner
        ColorMenu = Library:AddContextMenu(
            Holder,
            UDim2.fromOffset(MenuWidth, 0),
            function()
                return { 0.5, Holder.AbsoluteSize.Y + 1.5 }
            end,
            1, function(Active: boolean)
                local Half = UDim.new(0, Library.CornerRadius / 2)
                local Zero = UDim.new(0, 0)

                ColorPickerCorner.TopLeftRadius = Half
                ColorPickerCorner.TopRightRadius = Half
                ColorPickerCorner.BottomRightRadius = Active and Zero or Half
                ColorPickerCorner.BottomLeftRadius = Active and Zero or Half

                local MenuCorner = ColorMenu and ColorMenu.Corner
                if MenuCorner then
                    MenuCorner.TopLeftRadius = Zero
                    MenuCorner.TopRightRadius = Half
                    MenuCorner.BottomRightRadius = Half
                    MenuCorner.BottomLeftRadius = Half
                end

                if FooterCorner then
                    FooterCorner.TopLeftRadius = Zero
                    FooterCorner.TopRightRadius = Zero
                    FooterCorner.BottomLeftRadius = Half
                    FooterCorner.BottomRightRadius = Half
                end
            end, false, "no_top_left")
        ColorMenu.List.Padding = UDim.new(0, 0)
        ColorPicker.ColorMenu = ColorMenu

        --// Content Holder \\--
        local ContentHolder = New("Frame", {
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 0),
            Parent = ColorMenu.Menu,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 8),
            Parent = ContentHolder,
        })
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 6),
            PaddingLeft = UDim.new(0, 6),
            PaddingRight = UDim.new(0, 6),
            PaddingTop = UDim.new(0, 6),
            Parent = ContentHolder,
        })

        --// Footer \\--
        local FooterHeight = Library.IsMobile and 30 or 22

        local FooterBackground = New("Frame", {
            BackgroundColor3 = function()
                return Library:GetBetterColor(Library.Scheme.BackgroundColor, 4)
            end,
            Size = UDim2.new(1, 0, 0, FooterHeight),
            Parent = ColorMenu.Menu,
        })
        FooterCorner = New("UICorner", {
            TopLeftRadius = UDim.new(0, 0),
            TopRightRadius = UDim.new(0, 0),
            BottomLeftRadius = UDim.new(0, Library.CornerRadius / 2),
            BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
            Parent = FooterBackground,
        })
        table.insert(Library.SpecificCorners, FooterCorner)
        Library:MakeLine(FooterBackground, {
            Position = UDim2.fromScale(0, 0),
            Size = UDim2.new(1, 0, 0, 1),
        })

        local FooterBar = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Parent = FooterBackground,
        })
        New("UIPadding", {
            PaddingLeft = UDim.new(0, 6),
            PaddingRight = UDim.new(0, Info.Resizable and (FooterHeight + 4) or 6),
            Parent = FooterBar,
        })

        local FooterInfoLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Text = "",
            TextSize = 14,
            TextTransparency = 0.5,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextXAlignment = Enum.TextXAlignment.Center,
            Parent = FooterBar,
        })

        local function RefreshFooterInfo()
            FooterInfoLabel.Text = string.format(
                "#%s • %d, %d, %d",
                ColorPicker.Value:ToHex(),
                math.floor(ColorPicker.Value.R * 255),
                math.floor(ColorPicker.Value.G * 255),
                math.floor(ColorPicker.Value.B * 255)
            )
        end
        RefreshFooterInfo()

        if typeof(ColorPicker.Title) == "string" then
            New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 8),
                Text = ColorPicker.Title,
                TextSize = 14,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = ContentHolder,
            })
        end

        local ColorHolder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, MapSize),
            Parent = ContentHolder,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            Padding = UDim.new(0, 6),
            Parent = ColorHolder,
        })

        --// Sat Map
        local SatVipMap = New("ImageButton", {
            BackgroundColor3 = ColorPicker.Value,
            Image = CustomImageManager.GetAsset("SaturationMap"),
            Size = UDim2.fromOffset(MapSize, MapSize),
            Parent = ColorHolder,
        })

        local SatVibCursor = New("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = "WhiteColor",
            Size = UDim2.fromOffset(6, 6),
            Parent = SatVipMap,
        })
        New("UICorner", {
            CornerRadius = UDim.new(1, 0),
            Parent = SatVibCursor,
        })
        New("UIStroke", {
            Color = "DarkColor",
            Parent = SatVibCursor,
        })

        --// Hue
        local HueSelector = New("TextButton", {
            Size = UDim2.fromOffset(BarWidth, MapSize),
            Text = "",
            Parent = ColorHolder,
        })
        New("UIGradient", {
            Color = ColorSequence.new(HueSequenceTable),
            Rotation = 90,
            Parent = HueSelector,
        })

        local HueCursor = New("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = "WhiteColor",
            BorderColor3 = "DarkColor",
            BorderSizePixel = 1,
            Position = UDim2.fromScale(0.5, ColorPicker.Hue),
            Size = UDim2.new(1, 2, 0, 1),
            Parent = HueSelector,
        })

        --// Alpha
        local TransparencySelector, TransparencyColor, TransparencyCursor
        if Info.Transparency then
            TransparencySelector = New("ImageButton", {
                Image = CustomImageManager.GetAsset("TransparencyTexture"),
                ScaleType = Enum.ScaleType.Tile,
                Size = UDim2.fromOffset(BarWidth, MapSize),
                TileSize = UDim2.fromOffset(8, 8),
                Parent = ColorHolder,
            })

            TransparencyColor = New("Frame", {
                BackgroundColor3 = ColorPicker.Value,
                Size = UDim2.fromScale(1, 1),
                Parent = TransparencySelector,
            })
            New("UIGradient", {
                Rotation = 90,
                Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 0),
                    NumberSequenceKeypoint.new(1, 1),
                }),
                Parent = TransparencyColor,
            })

            TransparencyCursor = New("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                BackgroundColor3 = "WhiteColor",
                BorderColor3 = "DarkColor",
                BorderSizePixel = 1,
                Position = UDim2.fromScale(0.5, ColorPicker.Transparency),
                Size = UDim2.new(1, 2, 0, 1),
                Parent = TransparencySelector,
            })
        end

        --// Resizing \\--
        local ResizeGrabber
        if Info.Resizable then
            local BaseMapSize = 200
            local BaseBarWidth = BarWidth
            local BasePadding = 6
            local MinMapSize = 140

            ColorPicker.MapWidth = MapSize
            ColorPicker.MapHeight = MapSize

            local function GetBarWidth(MapWidth)
                return math.clamp(math.floor((MapWidth / BaseMapSize) * BaseBarWidth + 0.5), 12, 24)
            end

            local function GetContentWidth(MapWidth)
                local CurrentBarWidth = GetBarWidth(MapWidth)
                local Width = MapWidth + CurrentBarWidth + BasePadding
                if Info.Transparency then
                    Width += (CurrentBarWidth + BasePadding)
                end

                return Width + 12
            end

            local FixedVerticalOverhead = 6 + 6 + 8 + 20 + 8 + 20 + FooterHeight
            if typeof(ColorPicker.Title) == "string" then
                FixedVerticalOverhead += 8 + 8
            end

            local function ClampToViewport(NewWidth, NewHeight)
                local Camera = workspace.CurrentCamera
                if not Camera then
                    return NewWidth, NewHeight
                end

                local ViewportSize = Camera.ViewportSize
                local ScreenMargin = 12

                local MaxWidth = ViewportSize.X - ColorMenu.Menu.AbsolutePosition.X - ScreenMargin
                local MaxHeight = ViewportSize.Y - ColorMenu.Menu.AbsolutePosition.Y - ScreenMargin - FixedVerticalOverhead

                while NewWidth > MinMapSize and GetContentWidth(NewWidth) > MaxWidth do
                    NewWidth -= 4
                end

                if NewHeight > MaxHeight then
                    NewHeight = math.max(MinMapSize, math.floor(MaxHeight))
                end

                return NewWidth, NewHeight
            end

            local function UpdateColorMenuSize(NewWidth, NewHeight)
                NewWidth = math.max(MinMapSize, math.floor(NewWidth + 0.5))
                NewHeight = math.max(MinMapSize, math.floor(NewHeight + 0.5))
                NewWidth, NewHeight = ClampToViewport(NewWidth, NewHeight)

                if NewWidth == ColorPicker.MapWidth and NewHeight == ColorPicker.MapHeight then
                    return
                end

                local CurrentBarWidth = GetBarWidth(NewWidth)
                local CursorSize = math.clamp(math.floor((math.min(NewWidth, NewHeight) / BaseMapSize) * 6 + 0.5), 4, 10)

                ColorHolder.Size = UDim2.new(1, 0, 0, NewHeight)
                SatVipMap.Size = UDim2.fromOffset(NewWidth, NewHeight)
                SatVibCursor.Size = UDim2.fromOffset(CursorSize, CursorSize)
                HueSelector.Size = UDim2.new(0, CurrentBarWidth, 0, NewHeight)

                if TransparencySelector then
                    TransparencySelector.Size = UDim2.new(0, CurrentBarWidth, 0, NewHeight)
                end

                ColorPicker.MapWidth = NewWidth
                ColorPicker.MapHeight = NewHeight
                ColorMenu:SetSize(UDim2.new(0, GetContentWidth(NewWidth), 0, 0))
            end

            ResizeGrabber = New("TextButton", {
                AnchorPoint = Vector2.new(1, 0),
                BackgroundTransparency = 1,
                Position = UDim2.new(1, -Library.CornerRadius / 4, 0, 0),
                Size = UDim2.fromScale(1, 1),
                SizeConstraint = Enum.SizeConstraint.RelativeYY,
                Text = "",
                Parent = FooterBackground,
            })
            Library:CreateIcon(ResizeIcon, {
                ImageColor3 = "FontColor",
                ImageTransparency = 0.5,
                Position = UDim2.fromOffset(2, 2),
                Size = UDim2.new(1, -4, 1, -4),
                Parent = ResizeGrabber,
            })

            table.insert(ColorPicker.Connections, ResizeGrabber.InputBegan:Connect(function(Input: InputObject)
                Library.CantDragForced = true
                local StartMouse = Vector2.new(Mouse.X, Mouse.Y)
                local StartWidth = ColorPicker.MapWidth
                local StartHeight = ColorPicker.MapHeight

                while IsDragInput(Input) and not ColorPicker.Destroyed do
                    local Delta = Vector2.new(Mouse.X, Mouse.Y) - StartMouse
                    UpdateColorMenuSize(StartWidth + Delta.X, StartHeight + Delta.Y)

                    RunService.RenderStepped:Wait()
                end

                Library.CantDragForced = false
            end))
        end

        local InfoHolder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 20),
            Parent = ContentHolder,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalFlex = Enum.UIFlexAlignment.Fill,
            Padding = UDim.new(0, 8),
            Parent = InfoHolder,
        })

        local HueBox = New("TextBox", {
            BackgroundColor3 = "MainColor",
            ClearTextOnFocus = false,
            Size = UDim2.fromScale(1, 1),
            Text = "#??????",
            TextSize = 14,
            Parent = InfoHolder,
        })

        local HueBoxStroke = New("UIStroke", {
            Color = "OutlineColor",
            Parent = HueBox,
        })

        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = HueBox,
            })
        )

        local RgbBox = New("TextBox", {
            BackgroundColor3 = "MainColor",
            ClearTextOnFocus = false,
            Size = UDim2.fromScale(1, 1),
            Text = "?, ?, ?",
            TextSize = 14,
            Parent = InfoHolder,
        })

        local RgbBoxStroke = New("UIStroke", {
            Color = "OutlineColor",
            Parent = RgbBox,
        })

        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = RgbBox,
            })
        )

        --// Context Menu \\--
        local ContextMenu
        ContextMenu = Library:AddContextMenu(Holder, UDim2.fromOffset(93, 0), function()
            return { Holder.AbsoluteSize.X + 1.5, 0.5 }
        end, 1, function(Active: boolean)
            local Half = UDim.new(0, Library.CornerRadius / 2)
            local Zero = UDim.new(0, 0)

            ColorPickerCorner.TopLeftRadius = Half
            ColorPickerCorner.BottomLeftRadius = Half
            ColorPickerCorner.TopRightRadius = Active and Zero or Half
            ColorPickerCorner.BottomRightRadius = Active and Zero or Half

            local MenuCorner = ContextMenu and ContextMenu.Corner
            if MenuCorner then
                MenuCorner.TopLeftRadius = Zero
                MenuCorner.TopRightRadius = Half
                MenuCorner.BottomRightRadius = Half
                MenuCorner.BottomLeftRadius = Half
            end
        end, false, "no_top_left")
        ColorPicker.ContextMenu = ContextMenu
        ContextMenu.List.Padding = UDim.new(0, 6)
        do
            local function CreateButton(Text, Func)
                local Button = New("TextButton", {
                    BackgroundColor3 = "MainColor",
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 21),
                    Text = Text,
                    TextSize = 14,
                    Parent = ContextMenu.Menu,
                })

                table.insert(ColorPicker.Connections, Button.Activated:Connect(function()
                    Library:SafeCallback(Func)
                    ContextMenu:Close()
                end))

                table.insert(ColorPicker.Connections, Button.MouseEnter:Connect(function()
                    TweenService:Create(Button, Library.TweenInfo, {
                        BackgroundTransparency = 0.7,
                    }):Play()
                end))

                table.insert(ColorPicker.Connections, Button.MouseLeave:Connect(function()
                    TweenService:Create(Button, Library.TweenInfo, {
                        BackgroundTransparency = 1,
                    }):Play()
                end))
            end

            CreateButton("Copy color", function()
                Library.CopiedColor = { ColorPicker.Value, ColorPicker.Transparency }
            end)

            ColorPicker.SetValueRGB = function(...) end --// make luau lsp shut up
            CreateButton("Paste color", function()
                if not Library.CopiedColor then
                    return
                end

                ColorPicker:SetValueRGB(Library.CopiedColor[1], Library.CopiedColor[2])
            end)

            if setclipboard then
                CreateButton("Copy Hex", function()
                    setclipboard(tostring(ColorPicker.Value:ToHex()))
                end)

                CreateButton("Copy RGB", function()
                    setclipboard(table.concat({
                        math.floor(ColorPicker.Value.R * 255),
                        math.floor(ColorPicker.Value.G * 255),
                        math.floor(ColorPicker.Value.B * 255),
                    }, ", "))
                end)
            end
        end

        --// Copy/Paste Buttons \\--
        local ActionHolder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 20),
            Parent = ContentHolder,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalFlex = Enum.UIFlexAlignment.Fill,
            Padding = UDim.new(0, 8),
            Parent = ActionHolder,
        })

        local CopyColorButton = New("TextButton", {
            BackgroundColor3 = "MainColor",
            Size = UDim2.fromScale(1, 1),
            Text = "Copy color",
            TextSize = 14,
            Parent = ActionHolder,
        })
        New("UIStroke", {
            Color = "OutlineColor",
            Parent = CopyColorButton,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = CopyColorButton,
            })
        )

        local PasteColorButton = New("TextButton", {
            BackgroundColor3 = "MainColor",
            Size = UDim2.fromScale(1, 1),
            Text = "Paste color",
            TextSize = 14,
            Parent = ActionHolder,
        })
        New("UIStroke", {
            Color = "OutlineColor",
            Parent = PasteColorButton,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = PasteColorButton,
            })
        )

        local CopyColorOriginalText = CopyColorButton.Text
        local PasteColorOriginalText = PasteColorButton.Text
        local CopyColorResetId = 0
        local PasteColorResetId = 0

        table.insert(ColorPicker.Connections, CopyColorButton.MouseEnter:Connect(function()
            TweenService:Create(CopyColorButton, Library.TweenInfo, {
                BackgroundColor3 = Library:GetBetterColor(Library.Scheme.MainColor, 10),
            }):Play()
        end))

        table.insert(ColorPicker.Connections, CopyColorButton.MouseLeave:Connect(function()
            TweenService:Create(CopyColorButton, Library.TweenInfo, {
                BackgroundColor3 = Library.Scheme.MainColor,
            }):Play()
        end))

        table.insert(ColorPicker.Connections, PasteColorButton.MouseEnter:Connect(function()
            TweenService:Create(PasteColorButton, Library.TweenInfo, {
                BackgroundColor3 = Library:GetBetterColor(Library.Scheme.MainColor, 10),
            }):Play()
        end))

        table.insert(ColorPicker.Connections, PasteColorButton.MouseLeave:Connect(function()
            TweenService:Create(PasteColorButton, Library.TweenInfo, {
                BackgroundColor3 = Library.Scheme.MainColor,
            }):Play()
        end))

        table.insert(ColorPicker.Connections, CopyColorButton.Activated:Connect(function()
            Library.CopiedColor = { ColorPicker.Value, ColorPicker.Transparency }

            CopyColorResetId += 1
            local ThisResetId = CopyColorResetId
            CopyColorButton.Text = "Copied color"

            task.delay(1, function()
                if ColorPicker.Destroyed or ThisResetId ~= CopyColorResetId then
                    return
                end

                CopyColorButton.Text = CopyColorOriginalText
            end)
        end))

        table.insert(ColorPicker.Connections, PasteColorButton.Activated:Connect(function()
            PasteColorResetId += 1
            local ThisResetId = PasteColorResetId

            if not Library.CopiedColor then
                PasteColorButton.Text = "Nothing to paste"
            else
                ColorPicker:SetValueRGB(Library.CopiedColor[1], Library.CopiedColor[2])
                PasteColorButton.Text = "Pasted color"
            end

            task.delay(1, function()
                if ColorPicker.Destroyed or ThisResetId ~= PasteColorResetId then
                    return
                end

                PasteColorButton.Text = PasteColorOriginalText
            end)
        end))

        --// End \\--
        function ColorPicker:SetHSVFromRGB(Color)
            ColorPicker.Hue, ColorPicker.Sat, ColorPicker.Vib = Color:ToHSV()
        end

        function ColorPicker:Display()
            if Library.Unloaded then
                return
            end

            ColorPicker.Value = Color3.fromHSV(ColorPicker.Hue, ColorPicker.Sat, ColorPicker.Vib)

            SatVipMap.BackgroundColor3 = Color3.fromHSV(ColorPicker.Hue, 1, 1)
            if TransparencyColor then
                TransparencyColor.BackgroundColor3 = ColorPicker.Value
            end

            SatVibCursor.Position = UDim2.fromScale(ColorPicker.Sat, 1 - ColorPicker.Vib)
            HueCursor.Position = UDim2.fromScale(0.5, ColorPicker.Hue)
            if TransparencyCursor then
                TransparencyCursor.Position = UDim2.fromScale(0.5, ColorPicker.Transparency)
            end

            HueBox.Text = "#" .. ColorPicker.Value:ToHex()
            RgbBox.Text = table.concat({
                math.floor(ColorPicker.Value.R * 255),
                math.floor(ColorPicker.Value.G * 255),
                math.floor(ColorPicker.Value.B * 255),
            }, ", ")

            RefreshFooterInfo()
        end

        local function ApplyHolderVisual(Disabled: boolean)
            Holder.Active = not Disabled
            HolderStroke.Transparency = Disabled and 0.5 or 0
            Holder.BackgroundTransparency = Disabled and 0.5 or 0

            if Disabled then
                Holder.BackgroundColor3 = ColorPicker.Value:Lerp(Library.Scheme.BackgroundColor, 0.5)
                HolderTransparency.ImageTransparency = math.clamp((1 - ColorPicker.Transparency) + 0.5, 0, 1)
            else
                Holder.BackgroundColor3 = ColorPicker.Value
                HolderStroke.Color = Library:GetDarkerColor(ColorPicker.Value)
                HolderTransparency.ImageTransparency = (1 - ColorPicker.Transparency)
            end
        end

        function ColorPicker:RunChanged()
            if ParentObj.Disabled then
                return
            end

            Library:SafeCallback(ColorPicker.Callback, ColorPicker.Value)
            Library:SafeCallback(ColorPicker.Changed, ColorPicker.Value)
        end

        function ColorPicker:Update()
            ColorPicker:Display()

            local Disabled = ParentObj.Disabled == true
            ApplyHolderVisual(Disabled)

            if Disabled then
                if ColorMenu.Active then
                    ColorMenu:Close()
                end

                if ContextMenu.Active then
                    ContextMenu:Close()
                end
            end

            ColorPicker:RunChanged()
        end

        function ColorPicker:OnChanged(Func)
            ColorPicker.Changed = Func
        end

        function ColorPicker:SetValue(HSV, Transparency)
            if typeof(HSV) == "Color3" then
                ColorPicker:SetValueRGB(HSV, Transparency)
                return
            end

            local Color = Color3.fromHSV(HSV[1], HSV[2], HSV[3])
            ColorPicker.Transparency = Info.Transparency and Transparency or 0
            ColorPicker:SetHSVFromRGB(Color)
            ColorPicker:Update()
        end

        function ColorPicker:SetValueRGB(Color, Transparency)
            ColorPicker.Transparency = Info.Transparency and Transparency or 0
            ColorPicker:SetHSVFromRGB(Color)
            ColorPicker:Update()
        end

        table.insert(ColorPicker.Connections, Holder.Activated:Connect(function()
            if ParentObj.Disabled then
                return
            end

            ColorMenu:Toggle()
        end))

        table.insert(ColorPicker.Connections, Holder.MouseButton2Click:Connect(function()
            if ParentObj.Disabled then
                return
            end

            ContextMenu:Toggle()
        end))

        table.insert(ColorPicker.Connections, SatVipMap.InputBegan:Connect(function(Input: InputObject)
            while IsDragInput(Input) and not ColorPicker.Destroyed do
                local MinX = SatVipMap.AbsolutePosition.X
                local MaxX = MinX + SatVipMap.AbsoluteSize.X
                local LocationX = math.clamp(Mouse.X, MinX, MaxX)

                local MinY = SatVipMap.AbsolutePosition.Y
                local MaxY = MinY + SatVipMap.AbsoluteSize.Y
                local LocationY = math.clamp(Mouse.Y, MinY, MaxY)

                local OldSat = ColorPicker.Sat
                local OldVib = ColorPicker.Vib
                ColorPicker.Sat = (LocationX - MinX) / (MaxX - MinX)
                ColorPicker.Vib = 1 - ((LocationY - MinY) / (MaxY - MinY))

                if ColorPicker.Sat ~= OldSat or ColorPicker.Vib ~= OldVib then
                    ColorPicker:Update()
                end

                RunService.RenderStepped:Wait()
            end
        end))

        table.insert(ColorPicker.Connections, HueSelector.InputBegan:Connect(function(Input: InputObject)
            while IsDragInput(Input) and not ColorPicker.Destroyed do
                local Min = HueSelector.AbsolutePosition.Y
                local Max = Min + HueSelector.AbsoluteSize.Y
                local Location = math.clamp(Mouse.Y, Min, Max)

                local OldHue = ColorPicker.Hue
                ColorPicker.Hue = (Location - Min) / (Max - Min)

                if ColorPicker.Hue ~= OldHue then
                    ColorPicker:Update()
                end

                RunService.RenderStepped:Wait()
            end
        end))

        if TransparencySelector then
            table.insert(ColorPicker.Connections, TransparencySelector.InputBegan:Connect(function(Input: InputObject)
                while IsDragInput(Input) and not ColorPicker.Destroyed do
                    local Min = TransparencySelector.AbsolutePosition.Y
                    local Max = TransparencySelector.AbsolutePosition.Y + TransparencySelector.AbsoluteSize.Y
                    local Location = math.clamp(Mouse.Y, Min, Max)

                    local OldTransparency = ColorPicker.Transparency
                    ColorPicker.Transparency = (Location - Min) / (Max - Min)

                    if ColorPicker.Transparency ~= OldTransparency then
                        ColorPicker:Update()
                    end

                    RunService.RenderStepped:Wait()
                end
            end))
        end

        table.insert(ColorPicker.Connections, HueBox.FocusLost:Connect(function(Enter)
            if not Enter then
                return
            end

            local Success, Color = pcall(Color3.fromHex, HueBox.Text)
            if Success and typeof(Color) == "Color3" then
                ColorPicker.Hue, ColorPicker.Sat, ColorPicker.Vib = Color:ToHSV()
            end

            ColorPicker:Update()
        end))

        table.insert(ColorPicker.Connections, RgbBox.FocusLost:Connect(function(Enter)
            if not Enter then
                return
            end

            local R, G, B = RgbBox.Text:match("(%d+),%s*(%d+),%s*(%d+)")
            if R and G and B then
                ColorPicker:SetHSVFromRGB(Color3.fromRGB(R, G, B))
            end

            ColorPicker:Update()
        end))

        for _, BoxPair in {
            { HueBox, HueBoxStroke },
            { RgbBox, RgbBoxStroke }
        } do
            local TextBoxInstance, Stroke = BoxPair[1], BoxPair[2]

            table.insert(ColorPicker.Connections, TextBoxInstance.Focused:Connect(function()
                Library.Registry[Stroke].Color = "AccentColor"
                TweenService:Create(Stroke, Library.TweenInfo, {
                    Color = Library.Scheme.AccentColor,
                }):Play()
            end))

            table.insert(ColorPicker.Connections, TextBoxInstance.FocusLost:Connect(function()
                Library.Registry[Stroke].Color = "OutlineColor"
                TweenService:Create(Stroke, Library.TweenInfo, {
                    Color = Library.Scheme.OutlineColor,
                }):Play()
            end))
        end

        ColorPicker:Update()
        ColorPicker.MirrorControls = {
            Holder = Holder,
            Menu = ColorMenu and ColorMenu.Menu,
            ContextMenu = ContextMenu and ContextMenu.Menu,
            CopyButton = CopyColorButton,
            PasteButton = PasteColorButton,
            SatMap = SatVipMap,
            HueSelector = HueSelector,
            TransparencySelector = TransparencySelector,
            HueBox = HueBox,
            RgbBox = RgbBox,
        }

        if not ParentObj.Addons then
            ParentObj.Addons = {}
        end

        table.insert(ParentObj.Addons, ColorPicker)

        ColorPicker.Default = ColorPicker.Value

        function ColorPicker:Destroy()
            ColorPicker.Destroyed = true

            if ColorPicker.Connections then
                for _, Connection in ColorPicker.Connections do
                    Connection:Disconnect()
                end
            end

            if ColorMenu then
                ColorMenu:Destroy()
            end

            if ResizeGrabber then
                ResizeGrabber:Destroy()
            end

            if ContextMenu then
                ContextMenu:Destroy()
            end

            if Holder then
                Holder:Destroy()
            end

            if ParentObj and ParentObj.Addons then
                local AddonIdx = table.find(ParentObj.Addons, ColorPicker)

                if AddonIdx then
                    table.remove(ParentObj.Addons, AddonIdx)
                end
            end

            Options[Idx] = nil
        end

        Options[Idx] = ColorPicker

        return self
    end

    function Funcs:AddSettings(Info)
        if self.Destroyed then return nil end

        local ParentObj = self
        if ParentObj.Settings and not ParentObj.Settings.Destroyed then
            return ParentObj.Settings
        end

        Info = Library:Validate(Info, Templates.Settings)

        local Settings = {
            Connections = {},
            Destroyed = false,

            Elements = {},
            DependencyBoxes = {},

            Width = Info.Width,

            Type = "Settings",
            Parent = ParentObj,
        }

        local IsForButton = ParentObj.Type == "Button" or ParentObj.Type == "SubButton"
        local IsForContainer = ParentObj.Type == "Input" or ParentObj.Type == "Dropdown"
        local ParentContainer = IsForContainer and ParentObj.Container or nil

        local Gear = New("TextButton", {
            BackgroundColor3 = "MainColor",
            Size = UDim2.fromOffset(18, 18),
            Text = "",
        })

        New("UIStroke", {
            Color = "OutlineColor",
            Parent = Gear,
        })

        local GearCorner = New("UICorner", {
            TopLeftRadius = UDim.new(0, Library.CornerRadius / 2),
            TopRightRadius = UDim.new(0, Library.CornerRadius / 2),
            BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
            BottomLeftRadius = UDim.new(0, Library.CornerRadius / 2),
            Parent = Gear,
        }); table.insert(Library.SpecificCorners, GearCorner)

        New("UIPadding", {
            PaddingBottom = UDim.new(0, 3),
            PaddingLeft = UDim.new(0, 3),
            PaddingRight = UDim.new(0, 3),
            PaddingTop = UDim.new(0, 3),
            Parent = Gear,
        })

        local Icon = Library:CreateIcon(SettingsIcon, {
            ImageColor3 = "FontColor",
            ImageTransparency = 0.5,
            Size = UDim2.fromScale(1, 1),
            Parent = Gear,
        })

        if IsForButton then
            New("UIFlexItem", {
                FlexMode = Enum.UIFlexMode.None,
                Parent = Gear,
            })

            Gear.LayoutOrder = ParentObj.Base.LayoutOrder + 1
            Gear.Size = UDim2.new(0, 21, 1, 0)
            Gear.Parent = ParentObj.Base.Parent
        elseif IsForContainer then
            local Height = ParentContainer.Size.Y.Offset
            ParentContainer.Size = UDim2.new(1, -(Height + 6), 0, Height)

            Gear.AnchorPoint = Vector2.new(1, 1)
            Gear.Position = UDim2.fromScale(1, 1)
            Gear.Size = UDim2.fromOffset(Height, Height)
            Gear.Parent = ParentObj.Holder
        else
            Gear.Size = UDim2.fromOffset(21, 21)
            Gear.Parent = ParentObj.TextLabel
        end

        local function GetMenuSize()
            if typeof(Settings.Width) == "number" then
                return UDim2.fromOffset(Settings.Width, 0)
            end

            if not Library.WindowContainer then
                return UDim2.fromOffset(200, 0)
            end

            local Width = (Library.WindowContainer.AbsoluteSize.X / Library.DPIScale - 12) / 2 - 7
            return UDim2.fromOffset(math.floor(Width), 0)
        end

        local SettingsMenu; SettingsMenu = Library:AddContextMenu(Gear, GetMenuSize, function()
            return { 0.5, Gear.AbsoluteSize.Y + 1.5 }
        end, 1, function(Active: boolean)
            local Half = UDim.new(0, Library.CornerRadius / 2)
            local Zero = UDim.new(0, 0)

            GearCorner.TopLeftRadius = Half
            GearCorner.TopRightRadius = Half
            GearCorner.BottomRightRadius = Active and Zero or Half
            GearCorner.BottomLeftRadius = Active and Zero or Half

            local MenuCorner = SettingsMenu and SettingsMenu.Corner
            if MenuCorner then
                MenuCorner.TopLeftRadius = Zero
                MenuCorner.TopRightRadius = Half
                MenuCorner.BottomRightRadius = Half
                MenuCorner.BottomLeftRadius = Half
            end

            if ParentObj.Disabled then
                return
            end

            SetIconProperties(Icon, { ImageTransparency = Active and 0 or 0.5 })
        end, false, "no_top_left")
        Settings.Menu = SettingsMenu

        local Container = New("Frame", {
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 0),
            Parent = SettingsMenu.Menu,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 8),
            Parent = Container,
        })
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 7),
            PaddingLeft = UDim.new(0, 7),
            PaddingRight = UDim.new(0, 7),
            PaddingTop = UDim.new(0, 7),
            Parent = Container,
        })

        Settings.Holder = Container
        Settings.Container = Container
        Settings.Gear = Gear

        function Settings:Resize() end

        function Settings:SetWidth(Width: number?)
            if Width ~= nil then
                assert(typeof(Width) == "number", "Width must be a number or nil")
                assert(Width >= 0, "Width must be higher than 0")
            end

            Settings.Width = Width
            SettingsMenu:SetSize(GetMenuSize)
        end

        function Settings:Open()
            if ParentObj.Disabled then
                return
            end

            SettingsMenu:Open()
        end

        function Settings:Close()
            if not SettingsMenu.Active then
                return
            end

            CloseMenus(SettingsMenu)

            SettingsMenu:Close()
        end

        function Settings:Toggle()
            if SettingsMenu.Active then
                Settings:Close()
            else
                Settings:Open()
            end
        end

        function Settings:Update()
            local Disabled = ParentObj.Disabled == true

            Gear.Active = not Disabled
            Gear.BackgroundColor3 = Disabled and Library.Scheme.BackgroundColor or Library.Scheme.MainColor
            Library.Registry[Gear].BackgroundColor3 = Disabled and "BackgroundColor" or "MainColor"
            SetIconProperties(Icon, { ImageTransparency = Disabled and 0.8 or (SettingsMenu.Active and 0 or 0.5) })

            if Disabled then
                Settings:Close()
            end
        end

        table.insert(Settings.Connections, Gear.Activated:Connect(function()
            Settings:Toggle()
        end))

        table.insert(Settings.Connections, Gear.MouseEnter:Connect(function()
            if ParentObj.Disabled then
                return
            end

            TweenIcon(Icon, { ImageTransparency = 0 })
        end))

        table.insert(Settings.Connections, Gear.MouseLeave:Connect(function()
            if ParentObj.Disabled then
                return
            end

            TweenIcon(Icon, { ImageTransparency = SettingsMenu.Active and 0 or 0.5 })
        end))

        setmetatable(Settings, BaseGroupbox)

        function Settings:Destroy()
            Settings.Destroyed = true

            for _, Connection in Settings.Connections do
                Connection:Disconnect()
            end

            for Index = #Settings.Elements, 1, -1 do
                local Element = Settings.Elements[Index]
                if Element and Element.Destroy then
                    Element:Destroy()
                end
            end

            for Index = #Settings.DependencyBoxes, 1, -1 do
                local SubDepbox = Settings.DependencyBoxes[Index]
                if SubDepbox and SubDepbox.Destroy then
                    SubDepbox:Destroy()
                end
            end

            SettingsMenu:Destroy()

            if ParentContainer and ParentContainer.Parent then
                ParentContainer.Size = UDim2.new(1, 0, 0, ParentContainer.Size.Y.Offset)
            end

            if Gear then
                Gear:Destroy()
            end

            if ParentObj.Addons then
                local AddonIdx = table.find(ParentObj.Addons, Settings)
                if AddonIdx then
                    table.remove(ParentObj.Addons, AddonIdx)
                end
            end

            if ParentObj.Settings == Settings then
                ParentObj.Settings = nil
            end
        end

        if not ParentObj.Addons then
            ParentObj.Addons = {}
        end

        table.insert(ParentObj.Addons, Settings)
        ParentObj.Settings = Settings

        Settings:Update()

        return Settings
    end

    BaseAddons.__index = Funcs
    BaseAddons.__namecall = function(_, Key, ...)
        return Funcs[Key](...)
    end
end

do
    local Funcs = {}

    function Funcs:AddDivider(...)
        if self.Destroyed then return nil end

        local Params = select(1, ...)
        local Text
        local MarginTop = 0
        local MarginBottom = 0

        if typeof(Params) == "table" then
            Text = Params.Text
            MarginTop = Params.MarginTop or Params.Margin or 0
            MarginBottom = Params.MarginBottom or Params.Margin or 0
        elseif typeof(Params) == "string" then
            Text = Params
        end

        local Groupbox = self
        local Container = Groupbox.Container

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 6 + MarginTop + MarginBottom),
            Parent = Container,
        })

        local InnerHolder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 1, 0),
            Parent = Holder,
        })

        New("UIPadding", {
            PaddingTop = UDim.new(0, MarginTop),
            PaddingBottom = UDim.new(0, MarginBottom),
            Parent = Holder,
        })

        if Text then
            local TextLabel = New("TextLabel", {
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Text = Text,
                TextSize = 14,
                TextTransparency = 0.5,
                TextXAlignment = Enum.TextXAlignment.Center,
                Parent = InnerHolder,
            })

            local X, _ = Library:GetTextBounds(Text, TextLabel.FontFace, TextLabel.TextSize, TextLabel.AbsoluteSize.X / Library.DPIScale)
            local SizeX = X // 2 + 10

            New("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                BackgroundColor3 = "MainColor",
                BorderColor3 = "OutlineColor",
                BorderSizePixel = 1,
                Position = UDim2.fromScale(0, 0.5),
                Size = UDim2.new(0.5, -SizeX, 0, 2),
                Parent = InnerHolder,
            })
            New("Frame", {
                AnchorPoint = Vector2.new(1, 0.5),
                BackgroundColor3 = "MainColor",
                BorderColor3 = "OutlineColor",
                BorderSizePixel = 1,
                Position = UDim2.fromScale(1, 0.5),
                Size = UDim2.new(0.5, -SizeX, 0, 2),
                Parent = InnerHolder,
            })
        else
            New("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                BackgroundColor3 = "MainColor",
                BorderColor3 = "OutlineColor",
                BorderSizePixel = 1,
                Position = UDim2.fromScale(0, 0.5),
                Size = UDim2.new(1, 0, 0, 2),
                Parent = InnerHolder,
            })
        end

        QueueResize(Groupbox)

        local Divider = {
            Connections = {},
            Destroyed = false,

            Holder = Holder,
            Text = Text,
            MarginTop = MarginTop,
            MarginBottom = MarginBottom,
            Type = "Divider",

            Parent = Groupbox,
        }

        function Divider:SetVisible(Value)
            Holder.Visible = Value == true
            QueueResize(Groupbox)
        end

        function Divider:Destroy()
            Divider.Destroyed = true

            if Divider.Connections then
                for _, Connection in Divider.Connections do
                    Connection:Disconnect()
                end
            end

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Divider)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            QueueResize(Groupbox)
        end

        table.insert(Groupbox.Elements, Divider)
        return Divider
    end

    function Funcs:AddProcessList(Idx, Info)
        if self.Destroyed then return nil end
        if typeof(Idx) == "table" and Info == nil then
            Info = Idx
            Idx = Info.Id
        end
        Info = typeof(Info) == "table" and Info or {}

        local Groupbox = self
        local Accent = typeof(Info.AccentColor) == "Color3" and Info.AccentColor or Color3.fromRGB(37, 211, 231)
        local Data = table.clone(Info)
        Data.Items = typeof(Info.Items) == "table" and table.clone(Info.Items) or {}

        local Process = {
            Type = "ProcessList",
            Idx = Idx,
            Parent = Groupbox,
            Data = Data,
            Items = {},
            Connections = {},
            Destroyed = false,
            Visible = Info.Visible ~= false,
            AccentColor = Accent,
        }

        local Holder = New("Frame", {
            Name = "OxeProcessList",
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 0),
            Visible = Process.Visible,
            Parent = Groupbox.Container,
        })
        Process.Holder = Holder

        local Stack = New("UIListLayout", {
            Padding = UDim.new(0, math.max(10, tonumber(Info.ItemGap) or 17)),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = Holder,
        })
        Process.Stack = Stack

        local Header
        if typeof(Info.Title) == "string" and Info.Title ~= "" then
            Header = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 22),
                Text = Info.Title,
                TextColor3 = "FontColor",
                TextSize = tonumber(Info.TitleSize) or 14,
                TextXAlignment = Enum.TextXAlignment.Left,
                FontFace = Library.Scheme.Font,
                Parent = Holder,
            })
        end
        Process.Header = Header

        local EmptyPlaceholder
        local function ClearItems()
            for _, Entry in ipairs(Process.Items) do
                for _, Connection in ipairs(Entry.Connections or {}) do
                    if Connection and Connection.Connected then Connection:Disconnect() end
                end
                if Entry.Frame then
                    Entry.Frame:Destroy()
                end
            end
            table.clear(Process.Items)
            if EmptyPlaceholder then
                EmptyPlaceholder:Destroy()
                EmptyPlaceholder = nil
            end
        end

        local function BuildItem(ItemData, Index)
            if typeof(ItemData) ~= "table" then
                ItemData = { Title = tostring(ItemData), Details = {} }
            end

            local StepFrame = New("Frame", {
                Name = "ProcessStep_" .. tostring(Index),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                LayoutOrder = Index,
                Size = UDim2.new(1, 0, 0, 0),
                Parent = Holder,
            })
            local Heading = New("TextButton", {
                AutoButtonColor = false,
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 28),
                Text = "",
                Parent = StepFrame,
            })
            local Number = New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(0, -1),
                Size = UDim2.fromOffset(37, 29),
                Text = string.format("%d", Index),
                TextColor3 = Process.AccentColor,
                TextSize = 27,
                TextXAlignment = Enum.TextXAlignment.Left,
                FontFace = Font.fromEnum(Enum.Font.GothamBold),
                Parent = Heading,
            })
            local StepTitle = New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(43, 0),
                Size = UDim2.new(1, -43, 1, 0),
                Text = string.upper(tostring(ItemData.Title or ItemData.Name or ("STEP " .. Index))),
                TextColor3 = "FontColor",
                TextSize = tonumber(ItemData.TitleSize) or 17,
                TextXAlignment = Enum.TextXAlignment.Left,
                FontFace = Font.fromEnum(Enum.Font.GothamBold),
                TextTruncate = Enum.TextTruncate.AtEnd,
                Parent = Heading,
            })

            local DetailsHolder = New("Frame", {
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(15, 30),
                Size = UDim2.new(1, -15, 0, 0),
                Parent = StepFrame,
            })
            local DetailLayout = New("UIListLayout", {
                Padding = UDim.new(0, 3),
                SortOrder = Enum.SortOrder.LayoutOrder,
                Parent = DetailsHolder,
            })
            local Branch = New("Frame", {
                BackgroundColor3 = Info.BranchColor or Color3.fromRGB(73, 79, 90),
                BackgroundTransparency = 0.24,
                BorderSizePixel = 0,
                Position = UDim2.fromOffset(15, 30),
                Size = UDim2.fromOffset(1, 0),
                ZIndex = 1,
                Parent = StepFrame,
            })

            local Details = ItemData.Details or ItemData.Lines or {}
            if typeof(Details) == "string" then
                Details = { Details }
            end
            if typeof(Details) ~= "table" then
                Details = {}
            end

            local DetailRows = {}
            for DetailIndex, DetailData in ipairs(Details) do
                local DetailText
                if typeof(DetailData) == "table" then
                    DetailText = tostring(DetailData.Text or DetailData.Label or DetailData.Value or "")
                    if DetailData.Status ~= nil and DetailData.Status ~= "" then
                        DetailText ..= "   " .. tostring(DetailData.Status)
                    end
                else
                    DetailText = tostring(DetailData)
                end

                local Row = New("Frame", {
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    LayoutOrder = DetailIndex,
                    Size = UDim2.new(1, 0, 0, 0),
                    Parent = DetailsHolder,
                })
                New("Frame", {
                    AnchorPoint = Vector2.new(0, 0),
                    BackgroundColor3 = Info.BranchColor or Color3.fromRGB(73, 79, 90),
                    BackgroundTransparency = 0.24,
                    BorderSizePixel = 0,
                    Position = UDim2.fromOffset(0, 11),
                    Size = UDim2.fromOffset(19, 1),
                    Parent = Row,
                })
                local DetailLabel = New("TextLabel", {
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    Position = UDim2.fromOffset(25, 0),
                    Size = UDim2.new(1, -25, 0, 0),
                    Text = DetailText,
                    TextColor3 = (typeof(DetailData) == "table" and DetailData.Color) or Info.DetailColor or "FontColor",
                    TextSize = tonumber(typeof(DetailData) == "table" and DetailData.Size) or tonumber(Info.DetailSize) or 14,
                    TextTransparency = tonumber(typeof(DetailData) == "table" and DetailData.Transparency) or 0.04,
                    TextWrapped = true,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextYAlignment = Enum.TextYAlignment.Top,
                    FontFace = Library.Scheme.Font,
                    Parent = Row,
                })
                table.insert(DetailRows, { Frame = Row, Label = DetailLabel })
            end

            -- Use a deterministic spine height. Measuring the auto-sized detail
            -- layout and writing that height back into a sibling of the same
            -- auto-sized StepFrame caused an AbsoluteSizeChanged feedback loop.
            local BranchHeight = #DetailRows > 0
                and ((#DetailRows * 18) + (math.max(0, #DetailRows - 1) * 3))
                or 0
            Branch.Size = UDim2.fromOffset(1, BranchHeight)

            local Entry = {
                Frame = StepFrame,
                Connections = {},
                Heading = Heading,
                Number = Number,
                Title = StepTitle,
                DetailsHolder = DetailsHolder,
                DetailRows = DetailRows,
                Data = ItemData,
            }
            table.insert(Process.Items, Entry)

            Heading.Activated:Connect(function()
                if typeof(ItemData.Callback) == "function" then
                    local Success, ErrorMessage = pcall(ItemData.Callback, Index, ItemData, Process)
                    if not Success then
                        warn("Oxe: ProcessList callback failed: " .. tostring(ErrorMessage))
                    end
                elseif typeof(Data.Callback) == "function" then
                    local Success, ErrorMessage = pcall(Data.Callback, Index, ItemData, Process)
                    if not Success then
                        warn("Oxe: ProcessList callback failed: " .. tostring(ErrorMessage))
                    end
                end
            end)
        end

        local function Render()
            if Process.Destroyed then return end
            ClearItems()
            for Index, ItemData in ipairs(Data.Items) do
                BuildItem(ItemData, Index)
            end
            if #Data.Items == 0 and Data.EmptyText then
                EmptyPlaceholder = New("TextLabel", {
                    BackgroundTransparency = 1,
                    AutomaticSize = Enum.AutomaticSize.Y,
                    Size = UDim2.new(1, 0, 0, 0),
                    Text = tostring(Data.EmptyText),
                    TextColor3 = "FontColor",
                    TextTransparency = 0.45,
                    TextSize = 13,
                    TextWrapped = true,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = Holder,
                })
            end
            QueueResize(Groupbox)
        end

        function Process:SetItems(NewItems)
            assert(typeof(NewItems) == "table", "ProcessList:SetItems expects a table")
            Data.Items = table.clone(NewItems)
            Render()
            return self
        end

        function Process:AddStep(StepData)
            assert(typeof(StepData) == "table" or typeof(StepData) == "string", "ProcessList:AddStep expects a table or string")
            table.insert(Data.Items, StepData)
            Render()
            return self
        end

        function Process:SetStep(Index, StepData)
            assert(typeof(Index) == "number" and typeof(StepData) == "table", "ProcessList:SetStep expects an index and table")
            if Index < 1 or Index > #Data.Items then return self end
            Data.Items[Index] = StepData
            Render()
            return self
        end

        function Process:SetTitle(Text)
            Data.Title = tostring(Text or "")
            if Header then
                Header.Text = Data.Title
                Header.Visible = Data.Title ~= ""
            end
            return self
        end

        function Process:SetAccentColor(Color)
            assert(typeof(Color) == "Color3", "ProcessList accent must be a Color3")
            Process.AccentColor = Color
            for _, Entry in ipairs(Process.Items) do
                Entry.Number.TextColor3 = Color
            end
            return self
        end

        function Process:SetVisible(Visible)
            Process.Visible = Visible == true
            Holder.Visible = Process.Visible
            QueueResize(Groupbox)
            return self
        end

        function Process:Show() return self:SetVisible(true) end
        function Process:Hide() return self:SetVisible(false) end

        function Process:Destroy()
            if Process.Destroyed then return end
            Process.Destroyed = true
            for _, Connection in ipairs(Process.Connections) do
                if Connection and Connection.Connected then Connection:Disconnect() end
            end
            table.clear(Process.Connections)
            ClearItems()
            if Holder then Holder:Destroy() end
            local ElementIndex = table.find(Groupbox.Elements, Process)
            if ElementIndex then table.remove(Groupbox.Elements, ElementIndex) end
            if Idx and Options[Idx] == Process then Options[Idx] = nil end
            QueueResize(Groupbox)
        end

        Render()
        table.insert(Groupbox.Elements, Process)
        if Idx then Options[Idx] = Process end
        QueueResize(Groupbox)
        return Process
    end

    local function CopyHistogramArray(Source)
        local Result = {}
        if typeof(Source) ~= "table" then return Result end
        for Index, Value in ipairs(Source) do
            Result[Index] = Value
        end
        return Result
    end

    local function HistogramPercentile(SortedValues, Percentile)
        local Count = #SortedValues
        if Count == 0 then return 0 end
        local Position = math.clamp((Count - 1) * Percentile + 1, 1, Count)
        local Lower = math.floor(Position)
        local Upper = math.ceil(Position)
        if Lower == Upper then return SortedValues[Lower] end
        local Alpha = Position - Lower
        return SortedValues[Lower] * (1 - Alpha) + SortedValues[Upper] * Alpha
    end

    local function BuildHistogramModel(Input, Options, DefaultMode)
        Options = typeof(Options) == "table" and Options or {}
        local InputTable = typeof(Input) == "table" and Input or {}
        if typeof(InputTable.Data) == "table" and #InputTable.Data == 0 then
            local NestedData = InputTable.Data
            if NestedData.Values ~= nil or NestedData.Samples ~= nil or NestedData.Bins ~= nil or NestedData.Mode ~= nil then
                local MergedData = table.clone(NestedData)
                for Key, Value in pairs(InputTable) do
                    if Key ~= "Data" and MergedData[Key] == nil then
                        MergedData[Key] = Value
                    end
                end
                InputTable = MergedData
            end
        end
        local IsArray = InputTable == Input and #InputTable > 0
        local Mode = tostring(InputTable.Mode or Options.Mode or DefaultMode or "samples"):lower()
        local RawSamples
        local SourceBins

        if typeof(InputTable.Samples) == "table" then
            Mode = "samples"
            RawSamples = InputTable.Samples
        elseif typeof(InputTable.Bins) == "table" then
            Mode = "bins"
            SourceBins = InputTable.Bins
        elseif Mode == "samples" then
            RawSamples = InputTable.Values or InputTable.Data or (IsArray and InputTable)
        else
            SourceBins = InputTable.Values or InputTable.Data or (IsArray and InputTable)
        end

        local Minimum = tonumber(InputTable.Min or InputTable.Minimum or Options.Min or Options.Minimum)
        local Maximum = tonumber(InputTable.Max or InputTable.Maximum or Options.Max or Options.Maximum)
        local BinCount = math.clamp(math.floor(tonumber(InputTable.BinCount or Options.BinCount) or 12), 3, 64)
        local Bins = {}
        local Stats = {
            Count = 0,
            Min = nil,
            Max = nil,
            Mean = 0,
            Median = 0,
            StdDev = 0,
            P95 = 0,
            Total = 0,
        }

        if Mode == "samples" and typeof(RawSamples) == "table" then
            local Samples = {}
            for _, Value in ipairs(RawSamples) do
                local Number = tonumber(Value)
                if Number and Number == Number and math.abs(Number) < 1e12 then
                    Samples[#Samples + 1] = Number
                end
            end
            if #Samples > 0 then
                table.sort(Samples)
                Minimum = Minimum or Samples[1]
                Maximum = Maximum or Samples[#Samples]
                if Maximum <= Minimum then
                    local Padding = math.max(math.abs(Minimum) * 0.05, 0.5)
                    Minimum -= Padding
                    Maximum += Padding
                end
                for Index = 1, BinCount do
                    local StartValue = Minimum + (Maximum - Minimum) * ((Index - 1) / BinCount)
                    local EndValue = Minimum + (Maximum - Minimum) * (Index / BinCount)
                    Bins[Index] = {
                        Index = Index,
                        Count = 0,
                        Min = StartValue,
                        Max = EndValue,
                        Mid = (StartValue + EndValue) * 0.5,
                        Label = string.format("%g–%g", StartValue, EndValue),
                    }
                end
                for _, Value in ipairs(Samples) do
                    local Index = math.clamp(math.floor(((Value - Minimum) / (Maximum - Minimum)) * BinCount) + 1, 1, BinCount)
                    Bins[Index].Count += 1
                end
                Stats.Count = #Samples
                Stats.Min = Samples[1]
                Stats.Max = Samples[#Samples]
                local Sum = 0
                for _, Value in ipairs(Samples) do Sum += Value end
                Stats.Mean = Sum / #Samples
                Stats.Median = HistogramPercentile(Samples, 0.5)
                Stats.P95 = HistogramPercentile(Samples, 0.95)
                local Variance = 0
                for _, Value in ipairs(Samples) do
                    Variance += (Value - Stats.Mean) ^ 2
                end
                Stats.StdDev = math.sqrt(Variance / #Samples)
                Stats.Total = Sum
            end
        else
            Mode = "bins"
            local RawBins = typeof(SourceBins) == "table" and SourceBins or {}
            local BinTotal = 0
            local WeightedSum = 0
            local WeightedSquares = 0
            local RunningCount = 0
            for Index, BinData in ipairs(RawBins) do
                local Count
                local Label
                if typeof(BinData) == "table" then
                    Count = tonumber(BinData.Count or BinData.Value or BinData.Amount or BinData.Frequency) or 0
                    Label = BinData.Label or BinData.Name
                else
                    Count = tonumber(BinData) or 0
                end
                Count = math.max(0, Count)
                Bins[Index] = { Index = Index, Count = Count, Label = Label and tostring(Label) or nil }
                BinTotal += Count
            end
            local CountBins = #Bins
            Minimum = Minimum or 0
            Maximum = Maximum or math.max(1, CountBins)
            if Maximum <= Minimum then Maximum = Minimum + math.max(1, CountBins) end
            for Index, BinData in ipairs(Bins) do
                local StartValue = Minimum + (Maximum - Minimum) * ((Index - 1) / math.max(1, CountBins))
                local EndValue = Minimum + (Maximum - Minimum) * (Index / math.max(1, CountBins))
                local MidValue = (StartValue + EndValue) * 0.5
                BinData.Min = StartValue
                BinData.Max = EndValue
                BinData.Mid = MidValue
                BinData.Label = BinData.Label or string.format("%g–%g", StartValue, EndValue)
                WeightedSum += MidValue * BinData.Count
                WeightedSquares += MidValue * MidValue * BinData.Count
                if BinData.Count > 0 and Stats.Min == nil then Stats.Min = StartValue end
                if BinData.Count > 0 then Stats.Max = EndValue end
            end
            Stats.Count = BinTotal
            Stats.Total = BinTotal
            Stats.Mean = BinTotal > 0 and WeightedSum / BinTotal or 0
            Stats.StdDev = BinTotal > 0 and math.sqrt(math.max(0, WeightedSquares / BinTotal - Stats.Mean * Stats.Mean)) or 0
            local MedianTarget = BinTotal * 0.5
            local P95Target = BinTotal * 0.95
            local MedianSet, P95Set = false, false
            if BinTotal > 0 then
                for _, BinData in ipairs(Bins) do
                    RunningCount += BinData.Count
                    if not MedianSet and RunningCount >= MedianTarget then
                        Stats.Median = BinData.Mid
                        MedianSet = true
                    end
                    if not P95Set and RunningCount >= P95Target then
                        Stats.P95 = BinData.Mid
                        P95Set = true
                    end
                end
            end
            Stats.Min = Stats.Min or Minimum
            Stats.Max = Stats.Max or Maximum
        end

        local MaximumCount = 0
        for _, BinData in ipairs(Bins) do
            MaximumCount = math.max(MaximumCount, tonumber(BinData.Count) or 0)
        end
        Stats.MaximumBin = MaximumCount
        Stats.Mode = Mode
        Stats.RangeMin = Minimum or 0
        Stats.RangeMax = Maximum or math.max(1, #Bins)
        return Bins, Stats
    end

    local function BuildHistogramChart(Parent, Input, Options, OnBinClick, DefaultMode)
        Options = typeof(Options) == "table" and Options or {}
        local Bins, Stats = BuildHistogramModel(Input, Options, DefaultMode)
        local PlotHeight = math.clamp(math.floor(tonumber(Options.Height) or 112), 64, 220)
        local GraphHeight = PlotHeight + 42
        local Chart = New("Frame", {
            Name = "OxeHistogramChart",
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, GraphHeight),
            Parent = Parent,
        })
        Chart:SetAttribute("GraphHeight", GraphHeight)
        local Plot = New("Frame", {
            BackgroundTransparency = 1,
            ClipsDescendants = true,
            Position = UDim2.fromOffset(31, 5),
            Size = UDim2.new(1, -39, 0, PlotHeight),
            Parent = Chart,
        })
        local MaxCount = math.max(1, Stats.MaximumBin)
        local GridColor = Options.GridColor or Color3.fromRGB(76, 82, 94)
        for Tick = 0, 4 do
            local Ratio = Tick / 4
            if Options.ShowGrid ~= false then
                New("Frame", {
                    BackgroundColor3 = GridColor,
                    BackgroundTransparency = Tick == 0 and 0.22 or math.clamp(tonumber(Options.GridTransparency) or 0.72, 0, 1),
                    BorderSizePixel = 0,
                    Position = UDim2.new(0, 0, 1 - Ratio, 0),
                    Size = UDim2.new(1, 0, 0, 1),
                    Parent = Plot,
                })
            end
            if Options.ShowYAxis ~= false then
                New("TextLabel", {
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 0, 1 - Ratio, -6),
                    Size = UDim2.fromOffset(27, 12),
                    Text = tostring(math.floor(MaxCount * Ratio + 0.5)),
                    TextColor3 = Options.AxisTextColor or "FontColor",
                    TextTransparency = 0.48,
                    TextSize = 8,
                    TextXAlignment = Enum.TextXAlignment.Right,
                    Parent = Chart,
                })
            end
        end

        local BinCount = #Bins
        local Gap = math.clamp(math.floor(tonumber(Options.BarGap) or 3), 0, 8)
        local Bars = {}
        local HoverLabel
        for Index, BinData in ipairs(Bins) do
            local Slot = New("TextButton", {
                Name = "HistogramBin_" .. tostring(Index),
                AutoButtonColor = false,
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Position = UDim2.new((Index - 1) / math.max(1, BinCount), Gap * 0.5, 0, 0),
                Size = UDim2.new(1 / math.max(1, BinCount), -Gap, 1, 0),
                Text = "",
                ZIndex = 2,
                Parent = Plot,
            })
            local Ratio = (tonumber(BinData.Count) or 0) / MaxCount
            local TargetHeight = math.max(BinData.Count > 0 and 2 or 0, math.floor(PlotHeight * Ratio + 0.5))
            local Bar = New("Frame", {
                AnchorPoint = Vector2.new(0, 1),
                BackgroundColor3 = Options.BarColor or Options.Color or Color3.fromRGB(218, 124, 28),
                BorderSizePixel = 0,
                Position = UDim2.new(0, 0, 1, 0),
                Size = UDim2.new(1, 0, 0, 0),
                ZIndex = 3,
                Parent = Slot,
            })
            task.delay(math.min((Index - 1) * 0.007, 0.14), function()
                if Bar.Parent then
                    TweenService:Create(Bar, TweenInfo.new(0.26, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                        Size = UDim2.new(1, 0, 0, TargetHeight),
                    }):Play()
                end
            end)
            if Options.BarGradient == true then
                local GradientStart = typeof(Options.BarGradientStart) == "Color3" and Options.BarGradientStart
                    or (typeof(Options.BarColor) == "Color3" and Options.BarColor)
                    or (typeof(Options.Color) == "Color3" and Options.Color)
                    or Color3.fromRGB(255, 169, 59)
                local GradientEnd = typeof(Options.BarGradientEnd) == "Color3" and Options.BarGradientEnd or Color3.fromRGB(213, 91, 22)
                New("UIGradient", {
                    Color = ColorSequence.new(GradientStart, GradientEnd),
                    Rotation = 90,
                    Parent = Bar,
                })
            end
            Bars[Index] = { Slot = Slot, Bar = Bar, Data = BinData }
            local function Hovering(IsHovering)
                if IsHovering then
                    Bar.BackgroundColor3 = Options.HoverColor or Options.BarHoverColor or Color3.fromRGB(245, 166, 65)
                    if HoverLabel then
                        HoverLabel.Text = string.format("%s  ·  %s %s", tostring(BinData.Label or Index), tostring(BinData.Count), tostring(Options.CountUnit or "samples"))
                    end
                else
                    Bar.BackgroundColor3 = Options.BarColor or Options.Color or Color3.fromRGB(218, 124, 28)
                    if HoverLabel then HoverLabel.Text = "" end
                end
            end
            Slot.MouseEnter:Connect(function() Hovering(true) end)
            Slot.MouseLeave:Connect(function() Hovering(false) end)
            if typeof(OnBinClick) == "function" then
                Slot.Activated:Connect(function()
                    local Success, ErrorMessage = pcall(OnBinClick, Index, table.clone(BinData), Stats)
                    if not Success then warn("Oxe: histogram bin callback failed: " .. tostring(ErrorMessage)) end
                end)
            end
            if Options.ShowCounts == true and BinData.Count > 0 then
                local CountLabel = New("TextLabel", {
                    AnchorPoint = Vector2.new(0.5, 1),
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0.5, 0, 1, -math.max(2, math.floor(PlotHeight * Ratio + 0.5)) - 1),
                    Size = UDim2.new(1, 6, 0, 11),
                    Text = tostring(BinData.Count),
                    TextColor3 = Options.CountColor or "FontColor",
                    TextSize = 8,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    Parent = Slot,
                })
            end
        end

        local function AddMarker(Value, Color, Visible, Text)
            if Visible ~= true or typeof(Value) ~= "number" then return end
            local Range = Stats.RangeMax - Stats.RangeMin
            if Range <= 0 then return end
            local Ratio = math.clamp((Value - Stats.RangeMin) / Range, 0, 1)
            local Marker = New("Frame", {
                BackgroundColor3 = Color,
                BorderSizePixel = 0,
                Position = UDim2.new(Ratio, 0, 0, 0),
                Size = UDim2.new(0, 1, 1, 0),
                ZIndex = 5,
                Parent = Plot,
            })
            if Text then
                New("TextLabel", {
                    BackgroundColor3 = Options.MarkerLabelBackground or Color3.fromRGB(18, 20, 24),
                    BackgroundTransparency = 0.12,
                    Position = UDim2.new(Ratio, 3, 0, 2),
                    Size = UDim2.fromOffset(46, 13),
                    Text = Text,
                    TextColor3 = Color,
                    TextSize = 8,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    Parent = Plot,
                })
            end
        end
        AddMarker(Stats.Mean, Options.MeanColor or Color3.fromRGB(235, 239, 245), Options.ShowMean == true, "MEAN")
        AddMarker(Stats.Median, Options.MedianColor or Color3.fromRGB(54, 207, 226), Options.ShowMedian == true, "MEDIAN")

        local MinLabel = tostring(Options.MinLabel or string.format("%g", Stats.RangeMin))
        local MidLabel = tostring(Options.MidLabel or string.format("%g", (Stats.RangeMin + Stats.RangeMax) * 0.5))
        local MaxLabel = tostring(Options.MaxLabel or string.format("%g %s", Stats.RangeMax, tostring(Options.Unit or ""))):gsub("%s+$", "")
        if Options.ShowXAxis ~= false then
            local AxisLabels = {
                { Text = MinLabel, Anchor = Vector2.new(0, 0), Position = UDim2.new(0, 31, 0, PlotHeight + 7), Align = Enum.TextXAlignment.Left },
                { Text = MidLabel, Anchor = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, PlotHeight + 7), Align = Enum.TextXAlignment.Center },
                { Text = MaxLabel, Anchor = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, PlotHeight + 7), Align = Enum.TextXAlignment.Right },
            }
            for _, Item in ipairs(AxisLabels) do
                New("TextLabel", {
                    BackgroundTransparency = 1,
                    AnchorPoint = Item.Anchor,
                    Position = Item.Position,
                    Size = UDim2.fromOffset(58, 12),
                    Text = Item.Text,
                    TextColor3 = Options.AxisTextColor or "FontColor",
                    TextTransparency = 0.5,
                    TextSize = 8,
                    TextXAlignment = Item.Align,
                    Parent = Chart,
                })
            end
        end

        if Options.ShowStats ~= false then
            New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(31, PlotHeight + 22),
                Size = UDim2.new(1, -170, 0, 14),
                Text = string.format("N %s   ·   μ %s   ·   σ %s", tostring(math.floor(Stats.Count + 0.5)), string.format("%0.2f", Stats.Mean), string.format("%0.2f", Stats.StdDev)),
                TextColor3 = Options.StatsColor or "FontColor",
                TextTransparency = 0.25,
                TextSize = 9,
                FontFace = Library.Scheme.Font,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Parent = Chart,
            })
        end
        HoverLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, -7, 0, PlotHeight + 22),
            Size = UDim2.fromOffset(124, 14),
            Text = "",
            TextColor3 = Options.HoverTextColor or "FontColor",
            TextTransparency = 0.1,
            TextSize = 8,
            TextXAlignment = Enum.TextXAlignment.Right,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = Chart,
        })
        return Chart, { Bins = Bins, Stats = Stats, Mode = Stats.Mode, Bars = Bars, Plot = Plot, HoverLabel = HoverLabel }
    end

    function Funcs:AddHistogram(Idx, Info)
        if self.Destroyed then return nil end
        if typeof(Idx) == "table" and Info == nil then
            Info = Idx
            Idx = Info.Id
        end
        Info = typeof(Info) == "table" and Info or {}
        local Groupbox = self
        local Data = table.clone(Info)
        local Histogram = {
            Type = "Histogram",
            Idx = Idx,
            Parent = Groupbox,
            Data = Data,
            Connections = {},
            Destroyed = false,
            Visible = Info.Visible ~= false,
            Chart = nil,
            Model = nil,
        }
        local Holder = New("Frame", {
            Name = "OxeHistogram",
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = tonumber(Info.BackgroundTransparency) or 1,
            BackgroundColor3 = Info.BackgroundColor or "BackgroundColor",
            Size = UDim2.new(1, 0, 0, 0),
            Visible = Histogram.Visible,
            Parent = Groupbox.Container,
        })
        Histogram.Holder = Holder
        New("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder, Parent = Holder })
        local Header
        if tostring(Info.Title or "") ~= "" then
            Header = New("TextLabel", {
                BackgroundTransparency = 1,
                LayoutOrder = 1,
                Size = UDim2.new(1, 0, 0, tonumber(Info.TitleHeight) or 18),
                Text = tostring(Info.Title),
                TextColor3 = Info.TitleColor or "FontColor",
                TextSize = tonumber(Info.TitleSize) or 12,
                TextXAlignment = Enum.TextXAlignment.Left,
                FontFace = Library.Scheme.Font,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Parent = Holder,
            })
        end
        local Subtitle
        if tostring(Info.Subtitle or "") ~= "" then
            Subtitle = New("TextLabel", {
                BackgroundTransparency = 1,
                LayoutOrder = 2,
                Size = UDim2.new(1, 0, 0, tonumber(Info.SubtitleHeight) or 15),
                Text = tostring(Info.Subtitle),
                TextColor3 = Info.SubtitleColor or "FontColor",
                TextTransparency = 0.42,
                TextSize = tonumber(Info.SubtitleSize) or 10,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Parent = Holder,
            })
        end
        local ChartHolder = New("Frame", {
            BackgroundTransparency = 1,
            LayoutOrder = 3,
            Size = UDim2.new(1, 0, 0, 0),
            Parent = Holder,
        })
        Histogram.ChartHolder = ChartHolder
        local function Render()
            if Histogram.Destroyed then return end
            if Histogram.Chart and Histogram.Chart.Parent then Histogram.Chart:Destroy() end
            local ChartData = Data.Data or Data.Samples or Data.Bins or Data.Values or Data
            local ChartOptions = table.clone(Data)
            ChartOptions.DataMode = Data.Mode or Data.DataMode or (Data.Samples and "samples") or (Data.Bins and "bins") or "samples"
            local Chart, Model = BuildHistogramChart(ChartHolder, ChartData, ChartOptions, function(Index, Bin, Stats)
                if typeof(Data.OnBinClick) == "function" then
                    Library:SafeCallback(Data.OnBinClick, Index, Bin, Stats, Histogram)
                end
            end, ChartOptions.DataMode)
            Histogram.Chart = Chart
            Histogram.Model = Model
            ChartHolder.Size = UDim2.new(1, 0, 0, Chart.Size.Y.Offset)
            QueueResize(Groupbox)
        end
        local function ClearHistogramSources()
            Data.Values = nil
            Data.Samples = nil
            Data.Bins = nil
            Data.Data = nil
        end
        local function ApplyHistogramUpdate(NewData)
            if typeof(NewData) ~= "table" then return end
            local HasNewSource = NewData.Values ~= nil or NewData.Samples ~= nil or NewData.Bins ~= nil or NewData.Data ~= nil
            if HasNewSource then ClearHistogramSources() end
            for Key, Value in pairs(NewData) do
                Data[Key] = Value
            end
        end

        function Histogram:SetValues(Values, Mode)
            assert(typeof(Values) == "table", "Histogram:SetValues expects a table")
            ClearHistogramSources()
            Data.Values = CopyHistogramArray(Values)
            Data.Mode = tostring(Mode or "samples"):lower()
            assert(Data.Mode == "samples" or Data.Mode == "bins", "Histogram:SetValues mode must be 'samples' or 'bins'")
            Render()
            return self
        end
        function Histogram:SetSamples(Values)
            return self:SetValues(Values, "samples")
        end
        function Histogram:SetBins(Bins, Minimum, Maximum)
            assert(typeof(Bins) == "table", "Histogram:SetBins expects a table")
            ClearHistogramSources()
            Data.Bins = CopyHistogramArray(Bins)
            Data.Mode = "bins"
            if Minimum ~= nil then Data.Min = tonumber(Minimum) end
            if Maximum ~= nil then Data.Max = tonumber(Maximum) end
            Render()
            return self
        end
        function Histogram:AddValue(Value)
            local Nested = typeof(Data.Data) == "table" and Data.Data or nil
            local NestedMode = Nested and tostring(Nested.Mode or ""):lower() or ""
            local CurrentMode = tostring(Data.Mode or NestedMode or ""):lower()
            assert((CurrentMode == "" or CurrentMode == "samples") and not Data.Bins and NestedMode ~= "bins" and not (Nested and Nested.Bins), "Histogram:AddValue only accepts raw samples; call SetSamples before appending to a binned histogram")
            local Values = Data.Samples or Data.Values
            if typeof(Values) ~= "table" and Nested then
                Values = Nested.Samples or Nested.Values or ( #Nested > 0 and Nested or nil )
            end
            if typeof(Values) ~= "table" and #Data > 0 then Values = Data end
            if typeof(Values) ~= "table" then Values = {} end
            Values = CopyHistogramArray(Values)
            local Number = tonumber(Value)
            assert(Number ~= nil and Number == Number and math.abs(Number) < 1e12, "Histogram:AddValue expects a finite numeric sample")
            Values[#Values + 1] = Number
            ClearHistogramSources()
            Data.Values = Values
            Data.Mode = "samples"
            Render()
            return self
        end
        function Histogram:SetData(NewData)
            assert(typeof(NewData) == "table", "Histogram:SetData expects a table")
            if #NewData > 0 and NewData.Values == nil and NewData.Samples == nil and NewData.Bins == nil and NewData.Data == nil then
                ClearHistogramSources()
                Data.Values = CopyHistogramArray(NewData)
                Data.Mode = "samples"
            else
                ApplyHistogramUpdate(NewData)
            end
            Render()
            return self
        end
        function Histogram:SetOptions(NewOptions)
            assert(typeof(NewOptions) == "table", "Histogram:SetOptions expects a table")
            ApplyHistogramUpdate(NewOptions)
            Render()
            return self
        end
        function Histogram:SetStyle(NewStyle)
            return self:SetOptions(NewStyle)
        end
        function Histogram:SetOnBinClick(Callback)
            assert(Callback == nil or typeof(Callback) == "function", "Histogram:SetOnBinClick expects a function or nil")
            Data.OnBinClick = Callback
            Render()
            return self
        end
        function Histogram:SetBinCount(Count)
            local CurrentMode = tostring(Data.Mode or "samples"):lower()
            if CurrentMode ~= "samples" then
                warn("Oxe: Histogram:SetBinCount only applies to raw sample data; use SetSamples before changing the bin count")
                return self
            end
            Data.BinCount = math.clamp(math.floor(tonumber(Count) or 12), 3, 64)
            Render()
            return self
        end
        function Histogram:SetUnit(Unit)
            Data.Unit = tostring(Unit or "")
            Render()
            return self
        end
        function Histogram:Clear()
            Data.Values = {}
            Data.Samples = nil
            Data.Bins = nil
            Data.Mode = "samples"
            Render()
            return self
        end
        function Histogram:SetRange(Minimum, Maximum)
            assert(typeof(Minimum) == "number" and typeof(Maximum) == "number" and Maximum > Minimum, "Histogram:SetRange expects Minimum < Maximum")
            Data.Min, Data.Max = Minimum, Maximum
            Render()
            return self
        end
        function Histogram:SetColor(Color)
            assert(typeof(Color) == "Color3", "Histogram:SetColor expects a Color3")
            Data.Color, Data.BarColor = Color, Color
            Render()
            return self
        end
        function Histogram:SetTitle(Text)
            Data.Title = tostring(Text or "")
            if not Header and Data.Title ~= "" then
                Header = New("TextLabel", {
                    BackgroundTransparency = 1,
                    LayoutOrder = 1,
                    Size = UDim2.new(1, 0, 0, tonumber(Data.TitleHeight) or 18),
                    Text = Data.Title,
                    TextColor3 = Data.TitleColor or "FontColor",
                    TextSize = tonumber(Data.TitleSize) or 12,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    FontFace = Library.Scheme.Font,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    Parent = Holder,
                })
            elseif Header then
                Header.Text = Data.Title
                Header.Visible = Data.Title ~= ""
            end
            QueueResize(Groupbox)
            return self
        end
        function Histogram:SetSubtitle(Text)
            Data.Subtitle = tostring(Text or "")
            if not Subtitle and Data.Subtitle ~= "" then
                Subtitle = New("TextLabel", {
                    BackgroundTransparency = 1,
                    LayoutOrder = 2,
                    Size = UDim2.new(1, 0, 0, tonumber(Data.SubtitleHeight) or 15),
                    Text = Data.Subtitle,
                    TextColor3 = Data.SubtitleColor or "FontColor",
                    TextTransparency = 0.42,
                    TextSize = tonumber(Data.SubtitleSize) or 10,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    Parent = Holder,
                })
            elseif Subtitle then
                Subtitle.Text = Data.Subtitle
                Subtitle.Visible = Data.Subtitle ~= ""
            end
            QueueResize(Groupbox)
            return self
        end
        function Histogram:GetData()
            local Snapshot = table.clone(Data)
            if typeof(Data.Values) == "table" then Snapshot.Values = CopyHistogramArray(Data.Values) end
            if typeof(Data.Samples) == "table" then Snapshot.Samples = CopyHistogramArray(Data.Samples) end
            if typeof(Data.Bins) == "table" then Snapshot.Bins = CopyHistogramArray(Data.Bins) end
            if typeof(Data.Data) == "table" then
                Snapshot.Data = #Data.Data > 0 and CopyHistogramArray(Data.Data) or table.clone(Data.Data)
            end
            return Snapshot
        end
        function Histogram:GetStats()
            return self.Model and table.clone(self.Model.Stats) or nil
        end
        function Histogram:GetBins()
            return self.Model and CopyHistogramArray(self.Model.Bins) or {}
        end
        function Histogram:SetVisible(Visible)
            Histogram.Visible = Visible == true
            Holder.Visible = Histogram.Visible
            QueueResize(Groupbox)
            return self
        end
        function Histogram:Show() return self:SetVisible(true) end
        function Histogram:Hide() return self:SetVisible(false) end
        function Histogram:Destroy()
            if Histogram.Destroyed then return end
            Histogram.Destroyed = true
            for _, Connection in ipairs(Histogram.Connections) do
                if Connection and Connection.Connected then Connection:Disconnect() end
            end
            table.clear(Histogram.Connections)
            if Holder and Holder.Parent then Holder:Destroy() end
            local Index = table.find(Groupbox.Elements, Histogram)
            if Index then table.remove(Groupbox.Elements, Index) end
            if Idx and Options[Idx] == Histogram then Options[Idx] = nil end
            QueueResize(Groupbox)
        end
        Render()
        table.insert(Groupbox.Elements, Histogram)
        if Idx then Options[Idx] = Histogram end
        QueueResize(Groupbox)
        return Histogram
    end

    function Funcs:AddAnalyticsDashboard(Idx, Info)
        if self.Destroyed then return nil end
        if typeof(Idx) == "table" and Info == nil then
            Info = Idx
            Idx = Info.Id
        end
        Info = typeof(Info) == "table" and Info or {}

        local Groupbox = self
        local Data = table.clone(Info)
        Data.Sections = typeof(Data.Sections) == "table" and table.clone(Data.Sections) or {}
        local DefaultPalette = {
            Color3.fromRGB(42, 181, 235),
            Color3.fromRGB(35, 218, 145),
            Color3.fromRGB(246, 142, 43),
            Color3.fromRGB(246, 197, 63),
            Color3.fromRGB(238, 67, 102),
            Color3.fromRGB(159, 125, 245),
        }
        local function DashboardColor(Value, FallbackKey, DefaultColor)
            if typeof(Value) == "Color3" then
                return Value
            end
            if typeof(Value) == "string" then
                local ThemeValue = GetSchemeValue(Value)
                if typeof(ThemeValue) == "Color3" then
                    return ThemeValue
                end
            end
            if FallbackKey then
                local Fallback = Library.Scheme[FallbackKey]
                if typeof(Fallback) == "Color3" then
                    return Fallback
                end
            end
            return DefaultColor
        end

        local function NormalizeDashboardPalette(Source)
            local Result = {}
            if typeof(Source) == "table" then
                for _, Color in ipairs(Source) do
                    local Resolved = DashboardColor(Color)
                    if Resolved then
                        Result[#Result + 1] = Resolved
                    end
                end
            end
            if #Result == 0 then
                Result = CopyHistogramArray(DefaultPalette)
            end
            return Result
        end

        local PaletteInput = typeof(Data.Palette) == "table" and CopyHistogramArray(Data.Palette) or CopyHistogramArray(DefaultPalette)
        local Palette = NormalizeDashboardPalette(PaletteInput)

        local Dashboard = {
            Type = "AnalyticsDashboard",
            Idx = Idx,
            Parent = Groupbox,
            Data = Data,
            Connections = {},
            RowViews = {},
            SectionViews = {},
            ExpandedHistograms = {},
            Destroyed = false,
            Visible = Data.Visible ~= false,
        }

        local Holder = New("Frame", {
            Name = "OxeAnalyticsDashboard",
            AutomaticSize = Enum.AutomaticSize.None,
            BackgroundColor3 = DashboardColor(Data.BackgroundColor, "BackgroundColor", Color3.fromRGB(18, 18, 20)),
            BackgroundTransparency = tonumber(Data.BackgroundTransparency) or 0.06,
            BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, 0),
            Visible = Dashboard.Visible,
            Parent = Groupbox.Container,
        })
        Dashboard.Holder = Holder
        New("UIListLayout", {
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = Holder,
        })
        New("UICorner", {
            CornerRadius = UDim.new(0, math.clamp(math.floor((tonumber(Library.CornerRadius) or 8) / 2), 3, 6)),
            Parent = Holder,
        })
        local Border = New("UIStroke", {
            Color = DashboardColor(Data.OutlineColor, "OutlineColor", Color3.fromRGB(58, 62, 70)),
            Transparency = tonumber(Data.OutlineTransparency) or 0.12,
            Thickness = 1,
            Parent = Holder,
        })
        Dashboard.Border = Border

        local DashboardHeader = New("Frame", {
            BackgroundColor3 = DashboardColor(Data.HeaderColor, "MainColor", Color3.fromRGB(26, 28, 33)),
            LayoutOrder = 1,
            BackgroundTransparency = tonumber(Data.HeaderTransparency) or 0.04,
            BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, tonumber(Data.HeaderHeight) or 34),
            Parent = Holder,
        })
        local HeaderTitle = New("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(11, 0),
            Size = UDim2.new(1, -22, 1, 0),
            Text = Data.UppercaseTitle == false and tostring(Data.Title or "THIS RUN") or string.upper(tostring(Data.Title or "THIS RUN")),
            TextColor3 = DashboardColor(Data.TitleColor, "FontColor", Color3.fromRGB(240, 241, 244)),
            TextSize = tonumber(Data.TitleSize) or 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            FontFace = Library.Scheme.Font,
            Parent = DashboardHeader,
        })
        Dashboard.Header = HeaderTitle
        local HeaderSubtitle
        if tostring(Data.Subtitle or "") ~= "" then
            HeaderSubtitle = New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(11, 21),
                Size = UDim2.new(1, -22, 0, 12),
                Text = tostring(Data.Subtitle),
                TextColor3 = DashboardColor(Data.SubtitleColor, "FontColor", Color3.fromRGB(190, 194, 202)),
                TextTransparency = 0.46,
                TextSize = tonumber(Data.SubtitleSize) or 9,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Parent = DashboardHeader,
            })
            Dashboard.HeaderSubtitle = HeaderSubtitle
        end

        local Content = New("Frame", {
            AutomaticSize = Enum.AutomaticSize.None,
            BackgroundTransparency = 1,
            LayoutOrder = 2,
            Size = UDim2.new(1, 0, 0, 0),
            Parent = Holder,
        })
        Dashboard.Content = Content
        local ContentLayout = New("UIListLayout", {
            Padding = UDim.new(0, tonumber(Data.SectionGap) or 8),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = Content,
        })
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 9),
            PaddingLeft = UDim.new(0, 9),
            PaddingRight = UDim.new(0, 9),
            PaddingTop = UDim.new(0, 8),
            Parent = Content,
        })

        local DashboardSizeQueued = false
        local function QueueDashboardSize()
            if DashboardSizeQueued or Dashboard.Destroyed then
                return
            end
            DashboardSizeQueued = true
            task.spawn(function()
                RunService.Heartbeat:Wait()
                DashboardSizeQueued = false
                if Dashboard.Destroyed or not Holder.Parent or not Content.Parent then
                    return
                end
                local ContentHeight = math.max(0, ContentLayout.AbsoluteContentSize.Y) + 17
                Content.Size = UDim2.new(1, 0, 0, ContentHeight)
                Holder.Size = UDim2.new(1, 0, 0, (Dashboard.HeaderHeight or tonumber(Data.HeaderHeight) or 34) + ContentHeight)
                QueueResize(Groupbox)
            end)
        end
        table.insert(Dashboard.Connections, ContentLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(QueueDashboardSize))

        local function FormatValue(RowData)
            if typeof(RowData.Formatter) == "function" then
                local Success, Result = pcall(RowData.Formatter, RowData.Value, RowData)
                if Success then return tostring(Result) end
            end
            if RowData.ValueText ~= nil then return tostring(RowData.ValueText) end
            local Value = RowData.Value
            if Value == nil then return tostring(RowData.DisplayValue or "—") end
            local Decimals = tonumber(RowData.Decimals)
            if typeof(Value) == "number" and Decimals ~= nil then
                Value = string.format("%0." .. tostring(math.clamp(math.floor(Decimals), 0, 6)) .. "f", Value)
            end
            return tostring(RowData.Prefix or "") .. tostring(Value) .. (RowData.Unit and (" " .. tostring(RowData.Unit)) or "") .. tostring(RowData.Suffix or "")
        end

        local function ClearContent()
            for _, Child in ipairs(Content:GetChildren()) do
                if not Child:IsA("UIListLayout") and not Child:IsA("UIPadding") then
                    Child:Destroy()
                end
            end
            table.clear(Dashboard.RowViews)
            table.clear(Dashboard.SectionViews)
        end

        local function BuildHistogram(Parent, HistogramInput, Color, SectionIndex, RowIndex, RowData)
            local HistogramKey = tostring(SectionIndex) .. ":" .. tostring(RowIndex)
            local HistogramOptions = typeof(HistogramInput) == "table" and table.clone(HistogramInput) or {}
            if typeof(HistogramInput) == "table" and #HistogramInput > 0 then
                HistogramOptions = { Values = HistogramInput, Mode = "bins" }
            end
            HistogramOptions.Mode = HistogramOptions.Mode or "bins"
            HistogramOptions.Height = tonumber(HistogramOptions.Height) or tonumber(Data.HistogramHeight) or 84
            HistogramOptions.Color = DashboardColor(HistogramOptions.Color or HistogramOptions.BarColor, nil, Color)
            HistogramOptions.BarColor = DashboardColor(HistogramOptions.BarColor or HistogramOptions.Color, nil, Color)
            HistogramOptions.ShowMean = HistogramOptions.ShowMean == true
            HistogramOptions.ShowMedian = HistogramOptions.ShowMedian == true
            local IsExpanded = Dashboard.ExpandedHistograms[HistogramKey] == true
            local Graph, Model = BuildHistogramChart(Parent, HistogramInput, HistogramOptions, function(BinIndex, BinData, Stats)
                if typeof(HistogramOptions.OnBinClick) == "function" then
                    Library:SafeCallback(HistogramOptions.OnBinClick, BinIndex, BinData, Stats, RowData, Dashboard)
                elseif typeof(RowData.OnBinClick) == "function" then
                    Library:SafeCallback(RowData.OnBinClick, BinIndex, BinData, Stats, RowData, Dashboard)
                end
            end, "bins")
            Graph.Visible = IsExpanded
            Graph.Size = UDim2.new(1, 0, 0, IsExpanded and Graph:GetAttribute("GraphHeight") or 0)
            return Graph, Model
        end

        local function BuildTable(Parent, SectionData)
            local Columns = SectionData.Columns
            local TableRows = SectionData.TableRows or SectionData.Table
            if typeof(Columns) ~= "table" or typeof(TableRows) ~= "table" or #TableRows == 0 then return end

            local TableHolder = New("Frame", {
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 0),
                Parent = Parent,
            })
            New("UIListLayout", {
                Padding = UDim.new(0, 2),
                SortOrder = Enum.SortOrder.LayoutOrder,
                Parent = TableHolder,
            })

            local function AddTableLine(RowData, IsHeader, Order)
                local Values = IsHeader and Columns or (RowData.Values or RowData.Cells or {})
                local Row = New("Frame", {
                    BackgroundColor3 = DashboardColor(IsHeader and Data.TableHeaderColor or "BackgroundColor", IsHeader and "MainColor" or "BackgroundColor", Color3.fromRGB(24, 25, 29)),
                    BackgroundTransparency = IsHeader and 0.03 or (Order % 2 == 0 and 0.78 or 0.9),
                    BorderSizePixel = 0,
                    LayoutOrder = Order,
                    Size = UDim2.new(1, 0, 0, IsHeader and 23 or 28),
                    Parent = TableHolder,
                })
                local Count = #Columns + 1
                local FirstWidth = 0.34
                local CellWidth = (1 - FirstWidth) / math.max(1, #Columns)
                local FirstText = IsHeader and tostring(SectionData.RowHeading or "ACTION") or tostring(RowData.Label or RowData.Name or "")
                New("TextLabel", {
                    BackgroundTransparency = 1,
                    Position = UDim2.fromScale(0, 0),
                    Size = UDim2.new(FirstWidth, -4, 1, RowData.Subtext and -10 or 0),
                    Text = FirstText,
                    TextColor3 = "FontColor",
                    TextTransparency = IsHeader and 0.38 or 0.04,
                    TextSize = IsHeader and 9 or 11,
                    FontFace = Library.Scheme.Font,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    Parent = Row,
                })
                for CellIndex = 1, #Columns do
                    local CellValue = IsHeader and Columns[CellIndex] or Values[CellIndex]
                    New("TextLabel", {
                        BackgroundTransparency = 1,
                        Position = UDim2.new(FirstWidth + CellWidth * (CellIndex - 1), 0, 0, 0),
                        Size = UDim2.new(CellWidth, -3, 1, 0),
                        Text = tostring(CellValue == nil and "—" or CellValue),
                        TextColor3 = "FontColor",
                        TextTransparency = IsHeader and 0.4 or 0.02,
                        TextSize = IsHeader and 9 or 11,
                        FontFace = Library.Scheme.Font,
                        TextXAlignment = Enum.TextXAlignment.Center,
                        TextTruncate = Enum.TextTruncate.AtEnd,
                        Parent = Row,
                    })
                end
                if not IsHeader and RowData.Subtext then
                    local Subtext = New("TextLabel", {
                        BackgroundTransparency = 1,
                        Position = UDim2.fromOffset(0, 16),
                        Size = UDim2.new(FirstWidth, -4, 0, 10),
                        Text = tostring(RowData.Subtext),
                        TextColor3 = "FontColor",
                        TextTransparency = 0.56,
                        TextSize = 9,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        Parent = Row,
                    })
                end
                return Row
            end

            AddTableLine({}, true, 1)
            for RowIndex, RowData in ipairs(TableRows) do
                AddTableLine(RowData, false, RowIndex + 1)
            end
        end

        local function BuildSection(SectionData, SectionIndex)
            SectionData = typeof(SectionData) == "table" and SectionData or { Title = tostring(SectionData) }
            local Section = New("Frame", {
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                LayoutOrder = SectionIndex,
                Size = UDim2.new(1, 0, 0, 0),
                Parent = Content,
            })
            New("UIListLayout", {
                Padding = UDim.new(0, 5),
                SortOrder = Enum.SortOrder.LayoutOrder,
                Parent = Section,
            })
            local TitleBar = New("Frame", {
                BackgroundColor3 = DashboardColor(SectionData.HeaderColor, "MainColor", Color3.fromRGB(26, 28, 33)),
                BackgroundTransparency = 0.04,
                BorderSizePixel = 0,
                Size = UDim2.new(1, 0, 0, tonumber(SectionData.HeaderHeight) or 25),
                Parent = Section,
            })
            New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(10, 0),
                Size = UDim2.new(1, -20, 1, 0),
                Text = string.upper(tostring(SectionData.Title or ("SECTION " .. SectionIndex))),
                TextColor3 = DashboardColor(SectionData.TitleColor, "FontColor", Color3.fromRGB(240, 241, 244)),
                TextTransparency = 0.12,
                TextSize = tonumber(SectionData.TitleSize) or 11,
                TextXAlignment = Enum.TextXAlignment.Left,
                FontFace = Library.Scheme.Font,
                Parent = TitleBar,
            })

            local SegmentBar
            local SegmentLegend
            if typeof(SectionData.Segments) == "table" and #SectionData.Segments > 0 then
                local SegmentData = SectionData.Segments
                local Total = 0
                for _, Segment in ipairs(SegmentData) do
                    Total += math.max(0, tonumber(Segment.Value or Segment.Amount or Segment.Percent) or 0)
                end
                Total = math.max(Total, 0.0001)
                SegmentBar = New("Frame", {
                    BackgroundColor3 = DashboardColor(Data.BarBackground, nil, Color3.fromRGB(35, 39, 47)),
                    BorderSizePixel = 0,
                    ClipsDescendants = true,
                    Size = UDim2.new(1, 0, 0, tonumber(SectionData.BarHeight) or 9),
                    Parent = Section,
                })
                New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = SegmentBar })
                SegmentLegend = New("Frame", {
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 0),
                    Visible = SectionData.ShowLegend ~= false and Data.ShowLegend ~= false,
                    Parent = Section,
                })
                New("UIListLayout", {
                    Padding = UDim.new(0, 1),
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    Parent = SegmentLegend,
                })
                for SegmentIndex, Segment in ipairs(SegmentData) do
                    local Value = math.max(0, tonumber(Segment.Value or Segment.Amount or Segment.Percent) or 0)
                    local Color = typeof(Segment.Color) == "Color3" and Segment.Color or Palette[((SegmentIndex - 1) % #Palette) + 1]
                    local SegmentFrame = New("Frame", {
                        BackgroundColor3 = Color,
                        BorderSizePixel = 0,
                        LayoutOrder = SegmentIndex,
                        Size = UDim2.new(0, 0, 1, 0),
                        Parent = SegmentBar,
                    })
                    task.delay(math.min((SegmentIndex - 1) * 0.035, 0.2), function()
                        if SegmentFrame.Parent then
                            TweenService:Create(SegmentFrame, TweenInfo.new(0.32, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                                Size = UDim2.new(Value / Total, 0, 1, 0),
                            }):Play()
                        end
                    end)
                    local LegendRow = New("Frame", {
                        BackgroundTransparency = 1,
                        LayoutOrder = SegmentIndex,
                        Size = UDim2.new(1, 0, 0, 22),
                        Parent = SegmentLegend,
                    })
                    New("Frame", {
                        AnchorPoint = Vector2.new(0, 0.5),
                        BackgroundColor3 = Color,
                        BorderSizePixel = 0,
                        Position = UDim2.new(0, 2, 0.5, 0),
                        Size = UDim2.fromOffset(7, 7),
                        Parent = LegendRow,
                    })
                    New("TextLabel", {
                        BackgroundTransparency = 1,
                        Position = UDim2.fromOffset(16, 0),
                        Size = UDim2.new(1, -145, 1, 0),
                        Text = tostring(Segment.Label or Segment.Name or "Segment"),
                        TextColor3 = "FontColor",
                        TextTransparency = 0.2,
                        TextSize = 11,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        TextTruncate = Enum.TextTruncate.AtEnd,
                        Parent = LegendRow,
                    })
                    New("TextLabel", {
                        AnchorPoint = Vector2.new(1, 0),
                        BackgroundTransparency = 1,
                        Position = UDim2.new(1, 0, 0, 0),
                        Size = UDim2.fromOffset(126, 22),
                        Text = tostring(Segment.ValueText or Segment.DisplayValue or (Segment.Percent and (tostring(Segment.Percent) .. "%") or FormatValue({ Value = Value, Unit = Segment.Unit }))),
                        TextColor3 = "FontColor",
                        TextTransparency = 0.08,
                        TextSize = 11,
                        FontFace = Library.Scheme.Font,
                        TextXAlignment = Enum.TextXAlignment.Right,
                        TextTruncate = Enum.TextTruncate.AtEnd,
                        Parent = LegendRow,
                    })
                end
            end

            local Rows = SectionData.Rows or SectionData.Metrics or {}
            local RowContainer = New("Frame", {
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 0),
                Parent = Section,
            })
            New("UIListLayout", {
                Padding = UDim.new(0, 1),
                SortOrder = Enum.SortOrder.LayoutOrder,
                Parent = RowContainer,
            })
            for RowIndex, RowData in ipairs(Rows) do
                if typeof(RowData) ~= "table" then RowData = { Label = tostring(RowData) } end
                local MetricEntry = New("Frame", {
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    LayoutOrder = RowIndex,
                    Size = UDim2.new(1, 0, 0, 0),
                    Parent = RowContainer,
                })
                New("UIListLayout", {
                    Padding = UDim.new(0, 2),
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    Parent = MetricEntry,
                })
                local RowHolder = New("Frame", {
                    BackgroundTransparency = 1,
                    LayoutOrder = 1,
                    Size = UDim2.new(1, 0, 0, math.clamp(math.floor(tonumber(RowData.Height) or tonumber(Data.RowHeight) or 24), 18, 38)),
                    Parent = MetricEntry,
                })
                local RowColor = typeof(RowData.Color) == "Color3" and RowData.Color or Palette[((RowIndex - 1) % #Palette) + 1]
                if RowData.Color then
                    New("Frame", {
                        AnchorPoint = Vector2.new(0, 0.5),
                        BackgroundColor3 = RowColor,
                        BorderSizePixel = 0,
                        Position = UDim2.new(0, 2, 0.5, 0),
                        Size = UDim2.fromOffset(6, 6),
                        Parent = RowHolder,
                    })
                end
                local Label = New("TextLabel", {
                    BackgroundTransparency = 1,
                    Position = UDim2.fromOffset(RowData.Color and 14 or 2, 0),
                    Size = UDim2.new(1, -150, 1, 0),
                    Text = tostring(RowData.Label or RowData.Name or "Metric"),
                    TextColor3 = "FontColor",
                    TextTransparency = 0.16,
                    TextSize = math.clamp(tonumber(RowData.LabelSize) or tonumber(Data.LabelSize) or 11, 8, 16),
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    Parent = RowHolder,
                })
                local ValueLabel = New("TextLabel", {
                    AnchorPoint = Vector2.new(1, 0),
                    BackgroundTransparency = 1,
                    Position = UDim2.new(1, -82, 0, 0),
                    Size = UDim2.fromOffset(78, 24),
                    Text = FormatValue(RowData),
                    TextColor3 = "FontColor",
                    TextTransparency = 0.04,
                    TextSize = math.clamp(tonumber(RowData.ValueSize) or tonumber(Data.ValueSize) or 11, 8, 16),
                    FontFace = Library.Scheme.Font,
                    TextXAlignment = Enum.TextXAlignment.Right,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    Parent = RowHolder,
                })
                local HistogramButton
                local HistogramFrame
                local HistogramModel
                local HistogramKey = tostring(SectionIndex) .. ":" .. tostring(RowIndex)
                local HistogramValues = RowData.Histogram
                if typeof(HistogramValues) == "table" then
                    local HistogramSource = HistogramValues.Values or HistogramValues.Samples or HistogramValues.Bins
                    if HistogramSource == nil and typeof(HistogramValues.Data) == "table" then
                        local NestedHistogram = HistogramValues.Data
                        HistogramSource = NestedHistogram.Values or NestedHistogram.Samples or NestedHistogram.Bins
                        if HistogramSource == nil and #NestedHistogram > 0 then HistogramSource = NestedHistogram end
                    end
                    HistogramValues = HistogramSource or HistogramValues
                end
                if typeof(HistogramValues) == "table" and #HistogramValues > 0 then
                    HistogramButton = New("TextButton", {
                        AnchorPoint = Vector2.new(1, 0.5),
                        AutoButtonColor = false,
                        BackgroundColor3 = "MainColor",
                        BackgroundTransparency = 0.52,
                        BorderSizePixel = 0,
                        Position = UDim2.new(1, 0, 0.5, 0),
                        Size = UDim2.fromOffset(74, 19),
                        Text = Dashboard.ExpandedHistograms[HistogramKey] and tostring(RowData.HistogramOpenText or Data.HistogramOpenText or "HISTOGRAM  ▴") or tostring(RowData.HistogramClosedText or Data.HistogramClosedText or "HISTOGRAM  ▾"),
                        TextColor3 = "FontColor",
                        TextTransparency = 0.16,
                        TextSize = 9,
                        FontFace = Library.Scheme.Font,
                        Parent = RowHolder,
                    })
                    New("UICorner", { CornerRadius = UDim.new(0, 3), Parent = HistogramButton })
                    HistogramButton.MouseEnter:Connect(function()
                        TweenService:Create(HistogramButton, Library.TweenInfo, { BackgroundTransparency = 0.22 }):Play()
                    end)
                    HistogramButton.MouseLeave:Connect(function()
                        TweenService:Create(HistogramButton, Library.TweenInfo, { BackgroundTransparency = 0.52 }):Play()
                    end)
                    HistogramFrame, HistogramModel = BuildHistogram(MetricEntry, RowData.Histogram, RowColor, SectionIndex, RowIndex, RowData)
                    HistogramFrame.LayoutOrder = 2
                    HistogramButton.Activated:Connect(function()
                        local Open = not Dashboard.ExpandedHistograms[HistogramKey]
                        Dashboard.ExpandedHistograms[HistogramKey] = Open
                        HistogramFrame.Visible = Open
                        HistogramFrame.Size = UDim2.new(1, 0, 0, Open and (HistogramFrame:GetAttribute("GraphHeight") or 126) or 0)
                        HistogramButton.Text = Open and tostring(RowData.HistogramOpenText or Data.HistogramOpenText or "HISTOGRAM  ▴") or tostring(RowData.HistogramClosedText or Data.HistogramClosedText or "HISTOGRAM  ▾")
                        QueueResize(Groupbox)
                    end)
                end
                Dashboard.RowViews[RowData] = {
                    Holder = RowHolder,
                    Label = Label,
                    Value = ValueLabel,
                    Histogram = HistogramFrame,
                    HistogramButton = HistogramButton,
                    HistogramModel = HistogramModel,
                }
            end

            BuildTable(Section, SectionData)
            Dashboard.SectionViews[SectionIndex] = {
                Holder = Section,
                Header = TitleBar,
                Bar = SegmentBar,
                Legend = SegmentLegend,
                Rows = RowContainer,
            }
        end

        local function Render()
            if Dashboard.Destroyed then return end
            local HasSubtitle = tostring(Data.Subtitle or "") ~= ""
            local HeaderHeightNow = math.clamp(math.floor(tonumber(Data.HeaderHeight) or (HasSubtitle and 42 or 34)), 22, 56)
            if HasSubtitle then
                HeaderHeightNow = math.max(HeaderHeightNow, 39)
            end
            Dashboard.HeaderHeight = HeaderHeightNow
            Holder.BackgroundColor3 = DashboardColor(Data.BackgroundColor, "BackgroundColor", Color3.fromRGB(18, 18, 20))
            Holder.BackgroundTransparency = tonumber(Data.BackgroundTransparency) or 0.06
            HeaderTitle.Text = Data.UppercaseTitle == false and tostring(Data.Title or "THIS RUN") or string.upper(tostring(Data.Title or "THIS RUN"))
            HeaderTitle.TextColor3 = DashboardColor(Data.TitleColor, "FontColor", Color3.fromRGB(240, 241, 244))
            HeaderTitle.TextSize = math.clamp(tonumber(Data.TitleSize) or 12, 9, 18)
            HeaderTitle.Position = UDim2.fromOffset(11, HasSubtitle and 1 or 0)
            HeaderTitle.Size = UDim2.new(1, -22, 0, HasSubtitle and 17 or HeaderHeightNow)
            ContentLayout.Padding = UDim.new(0, math.clamp(tonumber(Data.SectionGap) or 8, 0, 30))
            DashboardHeader.BackgroundColor3 = DashboardColor(Data.HeaderColor, "MainColor", Color3.fromRGB(26, 28, 33))
            DashboardHeader.BackgroundTransparency = tonumber(Data.HeaderTransparency) or 0.04
            DashboardHeader.Size = UDim2.new(1, 0, 0, HeaderHeightNow)
            if not HeaderSubtitle and tostring(Data.Subtitle or "") ~= "" then
                HeaderSubtitle = New("TextLabel", {
                    BackgroundTransparency = 1,
                    Position = UDim2.fromOffset(11, 21),
                    Size = UDim2.new(1, -22, 0, 12),
                    Text = tostring(Data.Subtitle),
                    TextColor3 = DashboardColor(Data.SubtitleColor, "FontColor", Color3.fromRGB(190, 194, 202)),
                    TextTransparency = 0.46,
                    TextSize = tonumber(Data.SubtitleSize) or 9,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    Parent = DashboardHeader,
                })
                Dashboard.HeaderSubtitle = HeaderSubtitle
            end
            if HeaderSubtitle then
                HeaderSubtitle.Text = tostring(Data.Subtitle or "")
                HeaderSubtitle.Position = UDim2.fromOffset(11, 21)
                HeaderSubtitle.Visible = HeaderSubtitle.Text ~= ""
            end
            Border.Color = DashboardColor(Data.OutlineColor, "OutlineColor", Color3.fromRGB(58, 62, 70))
            Border.Transparency = tonumber(Data.OutlineTransparency) or 0.12
            ClearContent()
            for SectionIndex, SectionData in ipairs(Data.Sections) do
                BuildSection(SectionData, SectionIndex)
            end
            if #Data.Sections == 0 and Data.EmptyText then
                New("TextLabel", {
                    BackgroundTransparency = 1,
                    AutomaticSize = Enum.AutomaticSize.Y,
                    Size = UDim2.new(1, 0, 0, 0),
                    Text = tostring(Data.EmptyText),
                    TextColor3 = "FontColor",
                    TextTransparency = 0.45,
                    TextSize = 12,
                    TextWrapped = true,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = Content,
                })
            end
            QueueDashboardSize()
        end

        function Dashboard:SetTitle(Text)
            Data.Title = tostring(Text or "")
            HeaderTitle.Text = Data.UppercaseTitle == false and Data.Title or string.upper(Data.Title)
            return self
        end

        function Dashboard:SetSubtitle(Text)
            Data.Subtitle = tostring(Text or "")
            if not HeaderSubtitle and Data.Subtitle ~= "" then
                HeaderSubtitle = New("TextLabel", {
                    BackgroundTransparency = 1,
                    Position = UDim2.fromOffset(11, 21),
                    Size = UDim2.new(1, -22, 0, 12),
                    Text = Data.Subtitle,
                    TextColor3 = DashboardColor(Data.SubtitleColor, "FontColor", Color3.fromRGB(190, 194, 202)),
                    TextTransparency = 0.46,
                    TextSize = tonumber(Data.SubtitleSize) or 9,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    Parent = DashboardHeader,
                })
                Dashboard.HeaderSubtitle = HeaderSubtitle
            end
            if HeaderSubtitle then HeaderSubtitle.Text = Data.Subtitle; HeaderSubtitle.Visible = Data.Subtitle ~= "" end
            Render()
            return self
        end

        function Dashboard:SetData(NewData)
            assert(typeof(NewData) == "table", "AnalyticsDashboard:SetData expects a table")
            if typeof(NewData.Sections) == "table" then
                for Key, Value in pairs(NewData) do
                    if Key ~= "Sections" then Data[Key] = Value end
                end
                Data.Sections = table.clone(NewData.Sections)
            else
                Data.Sections = table.clone(NewData)
            end
            if typeof(Data.Palette) == "table" and #Data.Palette > 0 then
                Palette = NormalizeDashboardPalette(Data.Palette)
                Data.Palette = CopyHistogramArray(Palette)
            end
            Render()
            return self
        end

        function Dashboard:SetValue(SectionRef, RowRef, Value, DisplayValue)
            local SectionIndex = typeof(SectionRef) == "number" and SectionRef or nil
            if not SectionIndex then
                for Index, SectionData in ipairs(Data.Sections) do
                    if SectionData.Key == SectionRef or SectionData.Id == SectionRef or SectionData.Title == SectionRef then
                        SectionIndex = Index
                        break
                    end
                end
            end
            local SectionData = SectionIndex and Data.Sections[SectionIndex]
            if not SectionData then return self end
            local Rows = SectionData.Rows or SectionData.Metrics or {}
            local RowIndex = typeof(RowRef) == "number" and RowRef or nil
            if not RowIndex then
                for Index, RowData in ipairs(Rows) do
                    if RowData.Key == RowRef or RowData.Id == RowRef or RowData.Label == RowRef or RowData.Name == RowRef then
                        RowIndex = Index
                        break
                    end
                end
            end
            local RowData = RowIndex and Rows[RowIndex]
            if not RowData then return self end
            local PreviousValue = RowData.Value
            RowData.Value = Value
            if DisplayValue ~= nil then RowData.ValueText = tostring(DisplayValue) end
            if typeof(RowData.OnChanged) == "function" then
                Library:SafeCallback(RowData.OnChanged, Value, PreviousValue, RowData, Dashboard)
            end
            local View = Dashboard.RowViews[RowData]
            if View and View.Value then
                View.Value.Text = FormatValue(RowData)
            end
            QueueResize(Groupbox)
            return self
        end

        function Dashboard:SetMetric(SectionRef, RowRef, Value, DisplayValue)
            return self:SetValue(SectionRef, RowRef, Value, DisplayValue)
        end

        function Dashboard:SetSegments(SectionRef, Segments)
            assert(typeof(Segments) == "table", "AnalyticsDashboard:SetSegments expects a table")
            local SectionIndex = typeof(SectionRef) == "number" and SectionRef or nil
            if not SectionIndex then
                for Index, SectionData in ipairs(Data.Sections) do
                    if SectionData.Key == SectionRef or SectionData.Id == SectionRef or SectionData.Title == SectionRef then
                        SectionIndex = Index
                        break
                    end
                end
            end
            if SectionIndex and Data.Sections[SectionIndex] then
                Data.Sections[SectionIndex].Segments = table.clone(Segments)
                Render()
            end
            return self
        end

        function Dashboard:AddSection(SectionData)
            assert(typeof(SectionData) == "table", "AnalyticsDashboard:AddSection expects a table")
            table.insert(Data.Sections, SectionData)
            Render()
            return self
        end

        local function ResolveSection(SectionRef)
            if typeof(SectionRef) == "number" then return Data.Sections[SectionRef], SectionRef end
            for Index, SectionData in ipairs(Data.Sections) do
                if SectionData.Key == SectionRef or SectionData.Id == SectionRef or SectionData.Title == SectionRef then
                    return SectionData, Index
                end
            end
            return nil, nil
        end

        local function ResolveRow(SectionData, RowRef)
            if not SectionData then return nil, nil end
            local Rows = SectionData.Rows or SectionData.Metrics or {}
            if typeof(RowRef) == "number" then return Rows[RowRef], RowRef end
            for Index, RowData in ipairs(Rows) do
                if RowData.Key == RowRef or RowData.Id == RowRef or RowData.Label == RowRef or RowData.Name == RowRef then
                    return RowData, Index
                end
            end
            return nil, nil
        end

        function Dashboard:GetData()
            local Copy = table.clone(Data)
            Copy.Sections = {}
            for Index, SectionData in ipairs(Data.Sections) do
                Copy.Sections[Index] = table.clone(SectionData)
                Copy.Sections[Index].Rows = CopyHistogramArray(SectionData.Rows or SectionData.Metrics or {})
                Copy.Sections[Index].Metrics = nil
                Copy.Sections[Index].Segments = CopyHistogramArray(SectionData.Segments or {})
                Copy.Sections[Index].TableRows = CopyHistogramArray(SectionData.TableRows or SectionData.Table or {})
                Copy.Sections[Index].Table = nil
            end
            return Copy
        end

        function Dashboard:SetStyle(Style)
            assert(typeof(Style) == "table", "AnalyticsDashboard:SetStyle expects a table")
            for Key, Value in pairs(Style) do Data[Key] = Value end
            if typeof(Data.Palette) == "table" and #Data.Palette > 0 then
                Palette = CopyHistogramArray(Data.Palette)
            end
            Render()
            return self
        end

        function Dashboard:SetPalette(NewPalette)
            assert(typeof(NewPalette) == "table" and #NewPalette > 0, "AnalyticsDashboard:SetPalette expects a non-empty Color3 array")
            for _, Color in ipairs(NewPalette) do
                assert(typeof(Color) == "Color3", "AnalyticsDashboard palette entries must be Color3 values")
            end
            Palette = CopyHistogramArray(NewPalette)
            Data.Palette = CopyHistogramArray(NewPalette)
            Render()
            return self
        end

        function Dashboard:SetSection(SectionRef, SectionData)
            assert(typeof(SectionData) == "table", "AnalyticsDashboard:SetSection expects a table")
            local _, Index = ResolveSection(SectionRef)
            if not Index then return self end
            Data.Sections[Index] = table.clone(SectionData)
            Render()
            return self
        end

        function Dashboard:RemoveSection(SectionRef)
            local _, Index = ResolveSection(SectionRef)
            if Index then
                table.remove(Data.Sections, Index)
                Render()
            end
            return self
        end

        function Dashboard:AddRow(SectionRef, RowData)
            assert(typeof(RowData) == "table", "AnalyticsDashboard:AddRow expects a table")
            local SectionData = ResolveSection(SectionRef)
            if not SectionData then return self end
            SectionData.Rows = SectionData.Rows or SectionData.Metrics or {}
            SectionData.Metrics = nil
            table.insert(SectionData.Rows, RowData)
            Render()
            return self
        end

        function Dashboard:SetRow(SectionRef, RowRef, RowData)
            assert(typeof(RowData) == "table", "AnalyticsDashboard:SetRow expects a table")
            local SectionData = ResolveSection(SectionRef)
            local _, RowIndex = ResolveRow(SectionData, RowRef)
            if not SectionData or not RowIndex then return self end
            SectionData.Rows = SectionData.Rows or SectionData.Metrics or {}
            SectionData.Metrics = nil
            SectionData.Rows[RowIndex] = table.clone(RowData)
            Render()
            return self
        end

        function Dashboard:RemoveRow(SectionRef, RowRef)
            local SectionData = ResolveSection(SectionRef)
            local Rows = SectionData and (SectionData.Rows or SectionData.Metrics) or nil
            local _, RowIndex = ResolveRow(SectionData, RowRef)
            if Rows and RowIndex then
                table.remove(Rows, RowIndex)
                SectionData.Rows = Rows
                SectionData.Metrics = nil
                Render()
            end
            return self
        end

        function Dashboard:SetHistogram(SectionRef, RowRef, HistogramData)
            local SectionData = ResolveSection(SectionRef)
            local RowData = ResolveRow(SectionData, RowRef)
            if not RowData then return self end
            RowData.Histogram = HistogramData
            Render()
            return self
        end

        function Dashboard:SetTableData(SectionRef, Columns, Rows, RowHeading)
            assert(typeof(Columns) == "table" and typeof(Rows) == "table", "AnalyticsDashboard:SetTableData expects columns and rows")
            local SectionData = ResolveSection(SectionRef)
            if not SectionData then return self end
            SectionData.Columns = CopyHistogramArray(Columns)
            SectionData.TableRows = CopyHistogramArray(Rows)
            SectionData.Table = nil
            if RowHeading ~= nil then SectionData.RowHeading = tostring(RowHeading) end
            Render()
            return self
        end

        function Dashboard:AddTableRow(SectionRef, RowData)
            assert(typeof(RowData) == "table", "AnalyticsDashboard:AddTableRow expects a table")
            local SectionData = ResolveSection(SectionRef)
            if not SectionData then return self end
            SectionData.TableRows = SectionData.TableRows or SectionData.Table or {}
            SectionData.Table = nil
            table.insert(SectionData.TableRows, RowData)
            Render()
            return self
        end

        function Dashboard:Clear()
            Data.Sections = {}
            table.clear(Dashboard.ExpandedHistograms)
            Render()
            return self
        end

        function Dashboard:SetVisible(Visible)
            Dashboard.Visible = Visible == true
            Holder.Visible = Dashboard.Visible
            QueueResize(Groupbox)
            return self
        end

        function Dashboard:Show() return self:SetVisible(true) end
        function Dashboard:Hide() return self:SetVisible(false) end

        function Dashboard:Destroy()
            if Dashboard.Destroyed then return end
            Dashboard.Destroyed = true
            for _, Connection in ipairs(Dashboard.Connections) do
                if Connection and Connection.Connected then Connection:Disconnect() end
            end
            table.clear(Dashboard.Connections)
            if Holder then Holder:Destroy() end
            table.clear(Dashboard.RowViews)
            table.clear(Dashboard.SectionViews)
            local ElementIndex = table.find(Groupbox.Elements, Dashboard)
            if ElementIndex then table.remove(Groupbox.Elements, ElementIndex) end
            if Idx and Options[Idx] == Dashboard then Options[Idx] = nil end
            QueueResize(Groupbox)
        end

        Render()
        table.insert(Groupbox.Elements, Dashboard)
        if Idx then Options[Idx] = Dashboard end
        QueueResize(Groupbox)
        return Dashboard
    end

    Funcs.AddProcessTimeline = Funcs.AddProcessList
    Funcs.AddDiagnosticSteps = Funcs.AddProcessList
    Funcs.AddAnalyticsPanel = Funcs.AddAnalyticsDashboard
    Funcs.AddRunAnalytics = Funcs.AddAnalyticsDashboard

    function Funcs:AddLabel(...)
        if self.Destroyed then return nil end

        local Data = {}
        local Addons = {}

        local First = select(1, ...)
        local Second = select(2, ...)

        if typeof(First) == "table" or typeof(Second) == "table" then
            local Params = typeof(First) == "table" and First or Second

            Data.Text = Params.Text or ""
            Data.DoesWrap = Params.DoesWrap or false
            Data.Size = Params.Size or 14
            Data.Visible = if typeof(Params.Visible) == "boolean" then Params.Visible else true
            Data.Idx = typeof(Second) == "table" and First or nil
        else
            Data.Text = First or ""
            Data.DoesWrap = Second or false
            Data.Size = 14
            Data.Visible = true
            Data.Idx = select(3, ...) or nil
        end

        local Groupbox = self
        local Container = Groupbox.Container

        local Label = {
            Connections = {},
            Destroyed = false,

            Text = Data.Text,
            DoesWrap = Data.DoesWrap,

            Addons = Addons,

            Visible = Data.Visible,
            Type = "Label",

            Parent = Groupbox,
        }

        local TextLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 18),
            Text = Label.Text,
            TextSize = Data.Size,
            TextWrapped = Label.DoesWrap,
            TextXAlignment = Groupbox.IsKeyTab and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left,
            Visible = Label.Visible,
            Parent = Container,
        })

        function Label:Display()
            if not Label.DoesWrap then
                return
            end

            local Width = TextLabel.AbsoluteSize.X / Library.DPIScale
            if Width <= 0 then return end

            local _, Y = Library:GetTextBounds(Label.Text, TextLabel.FontFace, TextLabel.TextSize, Width)
            TextLabel.Size = UDim2.new(1, 0, 0, Y + 4)
        end

        function Label:SetVisible(Visible: boolean)
            Label.Visible = Visible

            TextLabel.Visible = Label.Visible
            QueueResize(Groupbox)
        end

        function Label:SetText(Text: string)
            Label.Text = Text
            TextLabel.Text = Text

            Label:Display()
            QueueResize(Groupbox)
        end

        if Label.DoesWrap then
            Label:Display()

            local Last = TextLabel.AbsoluteSize
            table.insert(Label.Connections, TextLabel:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
                if TextLabel.AbsoluteSize == Last then
                    return
                end

                Label:Display()
                Last = TextLabel.AbsoluteSize

                QueueResize(Groupbox)
            end))
        else
            New("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                HorizontalAlignment = Enum.HorizontalAlignment.Right,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                Padding = UDim.new(0, 6),
                Parent = TextLabel,
            })
        end

        QueueResize(Groupbox)

        Label.TextLabel = TextLabel
        Label.Container = Container
        if not Data.DoesWrap then
            setmetatable(Label, BaseAddons)
        end

        Label.Holder = TextLabel
        table.insert(Groupbox.Elements, Label)

        if Data.Idx then
            Labels[Data.Idx] = Label
        else
            table.insert(Labels, Label)
        end

        function Label:Destroy()
            Label.Destroyed = true

            if Label.Connections then
                for _, Connection in Label.Connections do
                    Connection:Disconnect()
                end
            end

            if Label.Addons then
                for Index = #Label.Addons, 1, -1 do
                    local Addon = table.remove(Label.Addons, Index)
                    if Addon and Addon.Destroy then
                        Addon:Destroy()
                    end
                end
            end

            if TextLabel then
                TextLabel:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Label)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            QueueResize(Groupbox)

            if Data.Idx then
                Labels[Data.Idx] = nil
            else
                local LblIdx = table.find(Labels, Label)

                if LblIdx then
                    table.remove(Labels, LblIdx)
                end
            end
        end

        return Label
    end

    function Funcs:AddButton(...)
        if self.Destroyed then return nil end

        local function GetInfo(...)
            local Info = {}

            local First = select(1, ...)
            local Second = select(2, ...)

            if typeof(First) == "table" or typeof(Second) == "table" then
                local Params = typeof(First) == "table" and First or Second

                Info.Text = Params.Text or ""
                Info.Func = Params.Func or Params.Callback or function() end
                Info.DoubleClick = Params.DoubleClick
                Info.Icon = Params.Icon or Params.IconName

                Info.Tooltip = Params.Tooltip
                Info.DisabledTooltip = Params.DisabledTooltip

                Info.Risky = Params.Risky or false
                Info.Disabled = Params.Disabled or false
                Info.Visible = if typeof(Params.Visible) == "boolean" then Params.Visible else true
                Info.Idx = typeof(Second) == "table" and First or nil
            else
                Info.Text = First or ""
                Info.Func = Second or function() end
                Info.DoubleClick = false
                Info.Icon = nil

                Info.Tooltip = nil
                Info.DisabledTooltip = nil

                Info.Risky = false
                Info.Disabled = false
                Info.Visible = true
                Info.Idx = select(3, ...) or nil
            end

            return Info
        end
        local Info = GetInfo(...)

        local Groupbox = self
        local Container = Groupbox.Container

        local Button = {
            Connections = {},
            Destroyed = false,

            Text = Info.Text,
            Func = Info.Func,
            DoubleClick = Info.DoubleClick,
            Icon = Info.Icon,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Risky = Info.Risky,
            Disabled = Info.Disabled,
            Visible = Info.Visible,
            Locked = false,

            Base = nil,
            Stroke = nil,
            Content = nil,
            Label = nil,
            IconImage = nil,

            Addons = {},

            Tween = nil,
            Type = "Button",

            Parent = Groupbox,
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 21),
            Parent = Container,
        })

        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalFlex = Enum.UIFlexAlignment.Fill,
            Padding = UDim.new(0, 6),
            Parent = Holder,
        })

        local function ApplyButtonIcon(Button, IconName)
            local Content = Button.Content
            if not Content then
                return
            end

            local ParsedIcon = Library:GetCustomIcon(IconName)
            if ParsedIcon then
                Button.IconImage = if Button.IconImage then Library:ApplyIcon(Button.IconImage, ParsedIcon) else Library:CreateIcon(ParsedIcon, {
                    LayoutOrder = 0,
                    Size = UDim2.fromOffset(14, 14),
                    Parent = Content,
                })

                Button.IconImage.Visible = true
                SetIconProperties(Button.IconImage, {
                    ImageColor3 = if Button.Risky then "RedColor" elseif ParsedIcon.Custom then "WhiteColor" else "FontColor",
                    ImageTransparency = Button.Disabled and 0.8 or 0.4,
                })
            elseif Button.IconImage then
                Button.IconImage.Visible = false
            end

            if Button.Label then
                local HasVisibleIcon = Button.IconImage ~= nil and Button.IconImage.Visible
                Button.Label.Size = UDim2.new(1, HasVisibleIcon and -20 or 0, 1, 0)
            end
        end

        local function CreateButton(Button)
            local Base = New("TextButton", {
                Active = not Button.Disabled,
                BackgroundColor3 = Button.Disabled and "BackgroundColor" or "MainColor",
                LayoutOrder = Button.Type == "SubButton" and 2 or 0,
                Size = UDim2.fromScale(1, 1),
                Text = "",
                Visible = Button.Visible,
                Parent = Holder,
            })

            local Stroke = New("UIStroke", {
                Color = "OutlineColor",
                Transparency = Button.Disabled and 0.5 or 0,
                Parent = Base,
            })

            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                    Parent = Base,
                })
            )

            local Content = New("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                BackgroundTransparency = 1,
                Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.new(1, -12, 0, 16),
                Parent = Base,
            })
            New("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                HorizontalAlignment = Enum.HorizontalAlignment.Center,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                Padding = UDim.new(0, 6),
                Parent = Content,
            })
            New("UIPadding", {
                PaddingLeft = UDim.new(0, 8),
                PaddingRight = UDim.new(0, 8),
                Parent = Content,
            })

            Button.Content = Content
            Button.Label = New("TextLabel", {
                BackgroundTransparency = 1,
                LayoutOrder = 1,
                Size = UDim2.new(1, (Button.Icon and -20 or 0), 1, 0),
                Text = Button.Text,
                TextSize = 13,
                TextTruncate = Enum.TextTruncate.AtEnd,
                TextWrapped = false,
                TextXAlignment = Enum.TextXAlignment.Center,
                TextTransparency = Button.Disabled and 0.8 or 0.4,
                Visible = Button.Text ~= "",
                Parent = Content,
            })

            if Button.Risky then
                Button.Label.TextColor3 = Library.Scheme.RedColor
                Library.Registry[Button.Label].TextColor3 = "RedColor"
            end

            ApplyButtonIcon(Button, Button.Icon)

            return Base, Stroke
        end

        local function InitEvents(Button)
            table.insert(Button.Connections, Button.Base.MouseEnter:Connect(function()
                if Button.Disabled then
                    return
                end

                Button.Tween = TweenService:Create(Button.Label, Library.TweenInfo, {
                    TextTransparency = 0,
                })
                Button.Tween:Play()
                TweenService:Create(Button.Stroke, Library.TweenInfo, {
                    Color = Library.Scheme.AccentColor,
                }):Play()

                if Button.IconImage and Button.IconImage.Visible then
                    TweenIcon(Button.IconImage, { ImageTransparency = 0 })
                end
            end))
            table.insert(Button.Connections, Button.Base.MouseLeave:Connect(function()
                if Button.Disabled then
                    return
                end

                Button.Tween = TweenService:Create(Button.Label, Library.TweenInfo, {
                    TextTransparency = 0.4,
                })
                Button.Tween:Play()
                TweenService:Create(Button.Stroke, Library.TweenInfo, {
                    Color = Library.Scheme.OutlineColor,
                }):Play()

                if Button.IconImage and Button.IconImage.Visible then
                    TweenIcon(Button.IconImage, { ImageTransparency = 0.4 })
                end
            end))

            table.insert(Button.Connections, Button.Base.Activated:Connect(function()
                if Button.Disabled or Button.Locked then
                    return
                end

                if Button.DoubleClick then
                    Button.Locked = true

                    local IconWasVisible = false
                    if Button.IconImage then
                        IconWasVisible = Button.IconImage.Visible
                        Button.IconImage.Visible = false
                    end

                    Button.Label.Text = "Are you sure?"
                    Button.Label.Visible = true
                    Button.Label.TextColor3 = Library.Scheme.AccentColor
                    Library.Registry[Button.Label].TextColor3 = "AccentColor"

                    local Clicked = WaitForEvent(Button.Base.Activated, 0.5)

                    Button.Label.Text = Button.Text
                    Button.Label.Visible = Button.Text ~= ""
                    Button.Label.TextColor3 = Button.Risky and Library.Scheme.RedColor or Library.Scheme.FontColor
                    Library.Registry[Button.Label].TextColor3 = Button.Risky and "RedColor" or "FontColor"

                    if Button.IconImage then
                        Button.IconImage.Visible = IconWasVisible
                    end

                    if Clicked then
                        Library:SafeCallback(Button.Func)
                    end

                    RunService.RenderStepped:Wait()
                    Button.Locked = false
                    return
                end

                Library:SafeCallback(Button.Func)
            end))
        end

        Button.Base, Button.Stroke = CreateButton(Button)
        InitEvents(Button)

        function Button:AddButton(...)
            local Info = GetInfo(...)

            local SubButton = {
                Connections = {},
                Destroyed = false,

                Text = Info.Text,
                Func = Info.Func,
                DoubleClick = Info.DoubleClick,
                Icon = Info.Icon,

                Tooltip = Info.Tooltip,
                DisabledTooltip = Info.DisabledTooltip,
                TooltipTable = nil,

                Risky = Info.Risky,
                Disabled = Info.Disabled,
                Visible = Info.Visible,
                Locked = false,

                Base = nil,
                Stroke = nil,
                Content = nil,
                Label = nil,
                IconImage = nil,

                Addons = {},

                Tween = nil,
                Type = "SubButton",
            }

            Button.SubButton = SubButton
            SubButton.Base, SubButton.Stroke = CreateButton(SubButton)
            InitEvents(SubButton)

            function SubButton:UpdateColors()
                if Library.Unloaded then
                    return
                end

                StopTween(SubButton.Tween)

                SubButton.Base.BackgroundColor3 = SubButton.Disabled and Library.Scheme.BackgroundColor or Library.Scheme.MainColor
                SubButton.Label.TextTransparency = SubButton.Disabled and 0.8 or 0.4
                SubButton.Stroke.Color = Library.Scheme.OutlineColor
                SubButton.Stroke.Transparency = SubButton.Disabled and 0.5 or 0

                if SubButton.IconImage and SubButton.IconImage.Visible then
                    SetIconProperties(SubButton.IconImage, { ImageTransparency = SubButton.Disabled and 0.8 or 0.4 })
                end

                Library.Registry[SubButton.Base].BackgroundColor3 = SubButton.Disabled and "BackgroundColor"
                    or "MainColor"
            end

            function SubButton:SetDisabled(Disabled: boolean)
                SubButton.Disabled = Disabled

                if SubButton.TooltipTable then
                    SubButton.TooltipTable.Disabled = SubButton.Disabled
                end

                SubButton.Base.Active = not SubButton.Disabled
                SubButton:UpdateColors()
                Library:UpdateAddons(SubButton)
            end

            function SubButton:SetVisible(Visible: boolean)
                SubButton.Visible = Visible

                SubButton.Base.Visible = SubButton.Visible
                QueueResize(Groupbox)
            end

            function SubButton:SetText(Text: string)
                SubButton.Text = Text
                SubButton.Label.Text = Text
                SubButton.Label.Visible = Text ~= ""
            end

            function SubButton:SetIcon(Icon: string?)
                SubButton.Icon = Icon
                ApplyButtonIcon(SubButton, Icon)
            end

            if typeof(SubButton.Tooltip) == "string" or typeof(SubButton.DisabledTooltip) == "string" then
                SubButton.TooltipTable =
                    Library:AddTooltip(SubButton.Tooltip, SubButton.DisabledTooltip, SubButton.Base)
                SubButton.TooltipTable.Disabled = SubButton.Disabled
            end

            SubButton:UpdateColors()

            if Info.Idx then
                Buttons[Info.Idx] = SubButton
            else
                table.insert(Buttons, SubButton)
            end

            SubButton.AddKeyPicker = BaseAddons.__index.AddKeyPicker
            SubButton.AddSettings = BaseAddons.__index.AddSettings

            function SubButton:Destroy()
                SubButton.Destroyed = true

                if SubButton.Connections then
                    for _, Connection in SubButton.Connections do
                        Connection:Disconnect()
                    end
                end

                if SubButton.Addons then
                    for Index = #SubButton.Addons, 1, -1 do
                        local Addon = table.remove(SubButton.Addons, Index)
                        if Addon and Addon.Destroy then
                            Addon:Destroy()
                        end
                    end
                end

                if SubButton.TooltipTable then
                    SubButton.TooltipTable:Destroy()
                end

                if SubButton.Tween then
                    SubButton.Tween:Destroy()
                end

                if SubButton.Base then
                    SubButton.Base:Destroy()
                end

                if Info.Idx then
                    Buttons[Info.Idx] = nil
                else
                    local BIdx = table.find(Buttons, SubButton)

                    if BIdx then
                        table.remove(Buttons, BIdx)
                    end
                end
            end

            return SubButton
        end

        function Button:UpdateColors()
            if Library.Unloaded then
                return
            end

            StopTween(Button.Tween)

            Button.Base.BackgroundColor3 = Button.Disabled and Library.Scheme.BackgroundColor or Library.Scheme.MainColor
            Button.Label.TextTransparency = Button.Disabled and 0.8 or 0.4
            Button.Stroke.Color = Library.Scheme.OutlineColor
            Button.Stroke.Transparency = Button.Disabled and 0.5 or 0

            if Button.IconImage and Button.IconImage.Visible then
                SetIconProperties(Button.IconImage, { ImageTransparency = Button.Disabled and 0.8 or 0.4 })
            end

            Library.Registry[Button.Base].BackgroundColor3 = Button.Disabled and "BackgroundColor" or "MainColor"
        end

        function Button:SetDisabled(Disabled: boolean)
            Button.Disabled = Disabled

            if Button.TooltipTable then
                Button.TooltipTable.Disabled = Button.Disabled
            end

            Button.Base.Active = not Button.Disabled
            Button:UpdateColors()
            Library:UpdateAddons(Button)
        end

        function Button:SetVisible(Visible: boolean)
            Button.Visible = Visible

            Holder.Visible = Button.Visible
            QueueResize(Groupbox)
        end

        function Button:SetText(Text: string)
            Button.Text = Text
            Button.Label.Text = Text
            Button.Label.Visible = Text ~= ""
        end

        function Button:SetIcon(Icon: string?)
            Button.Icon = Icon
            ApplyButtonIcon(Button, Icon)
        end

        if typeof(Button.Tooltip) == "string" or typeof(Button.DisabledTooltip) == "string" then
            Button.TooltipTable = Library:AddTooltip(Button.Tooltip, Button.DisabledTooltip, Button.Base)
            Button.TooltipTable.Disabled = Button.Disabled
        end

        Button:UpdateColors()
        QueueResize(Groupbox)

        Button.Holder = Holder
        table.insert(Groupbox.Elements, Button)

        if Info.Idx then
            Buttons[Info.Idx] = Button
        else
            table.insert(Buttons, Button)
        end

        Button.AddKeyPicker = BaseAddons.__index.AddKeyPicker
        Button.AddSettings = BaseAddons.__index.AddSettings

        function Button:Destroy()
            Button.Destroyed = true

            if Button.Connections then
                for _, Connection in Button.Connections do
                    Connection:Disconnect()
                end
            end

            if Button.Addons then
                for Index = #Button.Addons, 1, -1 do
                    local Addon = table.remove(Button.Addons, Index)
                    if Addon and Addon.Destroy then
                        Addon:Destroy()
                    end
                end
            end

            if Button.TooltipTable then
                Button.TooltipTable:Destroy()
            end

            if Button.Tween then
                Button.Tween:Destroy()
            end

            if Button.SubButton then
                Button.SubButton:Destroy()
            end

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Button)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            QueueResize(Groupbox)

            if Info.Idx then
                Buttons[Info.Idx] = nil
            else
                local BIdx = table.find(Buttons, Button)

                if BIdx then
                    table.remove(Buttons, BIdx)
                end
            end
        end

        return Button
    end

    function Funcs:AddCheckbox(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.Toggle)

        local Groupbox = self
        local Container = Groupbox.Container

        local Toggle = {
            Connections = {},
            Destroyed = false,

            Text = Info.Text,
            Value = Info.Default,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Callback = Info.Callback,
            Changed = Info.Changed,

            Risky = Info.Risky,
            Disabled = Info.Disabled,
            Visible = Info.Visible,

            Addons = {},
            AnyKeyPickerPicking = false,

            Variant = "Checkbox",
            Type = "Toggle",

            Parent = Groupbox,
        }

        local Button = New("TextButton", {
            Active = not Toggle.Disabled,
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 18),
            Text = "",
            Visible = Toggle.Visible,
            Parent = Container,
        })

        local Label = New("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(26, 0),
            Size = UDim2.new(1, -26, 1, 0),
            Text = Toggle.Text,
            TextSize = 13,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextWrapped = false,
            TextTransparency = 0.4,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = Button,
        })

        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Right,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 6),
            Parent = Label,
        })

        local Checkbox = New("Frame", {
            BackgroundColor3 = "MainColor",
            Size = UDim2.fromScale(1, 1),
            SizeConstraint = Enum.SizeConstraint.RelativeYY,
            Parent = Button,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = Checkbox,
            })
        )

        local CheckboxStroke = New("UIStroke", {
            Color = "OutlineColor",
            Parent = Checkbox,
        })

        local CheckImage = Library:CreateIcon(CheckIcon, {
            ImageColor3 = "FontColor",
            ImageTransparency = 1,
            Position = UDim2.fromOffset(2, 2),
            Size = UDim2.new(1, -4, 1, -4),
            Parent = Checkbox,
        })

        function Toggle:UpdateColors()
            Toggle:Display()
        end

        function Toggle:Display()
            if Library.Unloaded then
                return
            end

            CheckboxStroke.Transparency = Toggle.Disabled and 0.5 or 0

            if Toggle.Disabled then
                Label.TextTransparency = 0.8
                SetIconProperties(CheckImage, { ImageTransparency = Toggle.Value and 0.8 or 1 })

                Checkbox.BackgroundColor3 = Library.Scheme.BackgroundColor
                Library.Registry[Checkbox].BackgroundColor3 = "BackgroundColor"

                return
            end

            TweenService:Create(Label, Library.TweenInfo, {
                TextTransparency = Toggle.Value and 0 or 0.4,
            }):Play()
            TweenIcon(CheckImage, { ImageTransparency = Toggle.Value and 0 or 1 })

            Checkbox.BackgroundColor3 = Library.Scheme.MainColor
            Library.Registry[Checkbox].BackgroundColor3 = "MainColor"
        end

        function Toggle:OnChanged(Func)
            Toggle.Changed = Func
        end

        function Toggle:RunChanged()
            if Toggle.Disabled then
                return
            end

            Library:SafeCallback(Toggle.Callback, Toggle.Value)
            Library:SafeCallback(Toggle.Changed, Toggle.Value)
        end

        function Toggle:SetValue(Value)
            Toggle.Value = Value
            Toggle:Display()

            for _, Addon in Toggle.Addons do
                if Addon.Type == "KeyPicker" and Addon.SyncToggleState then
                    Addon.Toggled = Toggle.Value
                    Addon:Update()
                end
            end

            if not Toggle.Disabled then
                Library:UpdateDependencyBoxes()
            end

            if not Toggle.AnyKeyPickerPicking then
                Toggle:RunChanged()
            end
        end

        function Toggle:SetDisabled(Disabled: boolean)
            Toggle.Disabled = Disabled

            if Toggle.TooltipTable then
                Toggle.TooltipTable.Disabled = Toggle.Disabled
            end

            Library:UpdateAddons(Toggle)

            Button.Active = not Toggle.Disabled
            Toggle:Display()

            Library:UpdateDependencyBoxes()
        end

        function Toggle:SetVisible(Visible: boolean)
            Toggle.Visible = Visible

            Button.Visible = Toggle.Visible
            QueueResize(Groupbox)
        end

        function Toggle:SetText(Text: string)
            Toggle.Text = Text
            Label.Text = Text
        end

        table.insert(Toggle.Connections, Button.Activated:Connect(function()
            if Toggle.Disabled then
                return
            end

            Toggle:SetValue(not Toggle.Value)
        end))

        if typeof(Toggle.Tooltip) == "string" or typeof(Toggle.DisabledTooltip) == "string" then
            Toggle.TooltipTable = Library:AddTooltip(Toggle.Tooltip, Toggle.DisabledTooltip, Button)
            Toggle.TooltipTable.Disabled = Toggle.Disabled
        end

        if Toggle.Risky then
            Label.TextColor3 = Library.Scheme.RedColor
            Library.Registry[Label].TextColor3 = "RedColor"
        end

        Toggle:Display()
        QueueResize(Groupbox)

        Toggle.TextLabel = Label
        Toggle.Container = Container
        setmetatable(Toggle, BaseAddons)

        Toggle.Holder = Button
        table.insert(Groupbox.Elements, Toggle)

        Toggle.Default = Toggle.Value

        Toggles[Idx] = Toggle

        function Toggle:Destroy()
            Toggle.Destroyed = true

            if Toggle.Connections then
                for _, Connection in Toggle.Connections do
                    Connection:Disconnect()
                end
            end

            if Toggle.TooltipTable then
                Toggle.TooltipTable:Destroy()
            end

            if Button then
                Button:Destroy()
            end

            if Toggle.Addons then
                for Index = #Toggle.Addons, 1, -1 do
                    local Addon = table.remove(Toggle.Addons, Index)
                    if Addon and Addon.Destroy then
                        Addon:Destroy()
                    end
                end
            end

            local ElemIdx = table.find(Groupbox.Elements, Toggle)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            QueueResize(Groupbox)
            Toggles[Idx] = nil
        end

        return Toggle
    end

    function Funcs:AddToggle(Idx, Info)
        if self.Destroyed then return nil end

        if Library.ForceCheckbox then
            return Funcs.AddCheckbox(self, Idx, Info)
        end

        Info = Library:Validate(Info, Templates.Toggle)

        local Groupbox = self
        local Container = Groupbox.Container

        local Toggle = {
            Connections = {},
            Destroyed = false,

            Text = Info.Text,
            Value = Info.Default,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Callback = Info.Callback,
            Changed = Info.Changed,

            Risky = Info.Risky,
            Disabled = Info.Disabled,
            Visible = Info.Visible,

            Addons = {},
            AnyKeyPickerPicking = false,

            Variant = "Switch",
            Type = "Toggle",

            Parent = Groupbox,
        }

        local Button = New("TextButton", {
            Active = not Toggle.Disabled,
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 18),
            Text = "",
            Visible = Toggle.Visible,
            Parent = Container,
        })

        local Label = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, -38, 1, 0),
            Text = Toggle.Text,
            TextSize = 13,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextWrapped = false,
            TextTransparency = 0.4,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = Button,
        })

        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Right,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 6),
            Parent = Label,
        })

        local Switch = New("Frame", {
            AnchorPoint = Vector2.new(1, 0),
            BackgroundColor3 = "MainColor",
            Position = UDim2.fromScale(1, 0),
            Size = UDim2.fromOffset(32, 18),
            Parent = Button,
        })
        New("UICorner", {
            CornerRadius = UDim.new(1, 0),
            Parent = Switch,
        })
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 2),
            PaddingLeft = UDim.new(0, 2),
            PaddingRight = UDim.new(0, 2),
            PaddingTop = UDim.new(0, 2),
            Parent = Switch,
        })
        local SwitchStroke = New("UIStroke", {
            Color = "OutlineColor",
            Parent = Switch,
        })

        local Ball = New("Frame", {
            BackgroundColor3 = "FontColor",
            Size = UDim2.fromScale(1, 1),
            SizeConstraint = Enum.SizeConstraint.RelativeYY,
            Parent = Switch,
        })
        New("UICorner", {
            CornerRadius = UDim.new(1, 0),
            Parent = Ball,
        })

        function Toggle:UpdateColors()
            Toggle:Display()
        end

        function Toggle:Display()
            if Library.Unloaded then
                return
            end

            local Offset = Toggle.Value and 1 or 0

            Switch.BackgroundTransparency = Toggle.Disabled and 0.75 or 0
            SwitchStroke.Transparency = Toggle.Disabled and 0.75 or 0

            Switch.BackgroundColor3 = Toggle.Value and Library.Scheme.AccentColor or Library.Scheme.MainColor
            SwitchStroke.Color = Toggle.Value and Library.Scheme.AccentColor or Library.Scheme.OutlineColor

            Library.Registry[Switch].BackgroundColor3 = Toggle.Value and "AccentColor" or "MainColor"
            Library.Registry[SwitchStroke].Color = Toggle.Value and "AccentColor" or "OutlineColor"

            if Toggle.Disabled then
                Label.TextTransparency = 0.8
                Ball.AnchorPoint = Vector2.new(Offset, 0)
                Ball.Position = UDim2.fromScale(Offset, 0)

                Ball.BackgroundColor3 = Library:GetDarkerColor(Library.Scheme.FontColor)
                Library.Registry[Ball].BackgroundColor3 = function()
                    return Library:GetDarkerColor(Library.Scheme.FontColor)
                end

                return
            end

            TweenService:Create(Label, Library.TweenInfo, {
                TextTransparency = Toggle.Value and 0 or 0.4,
            }):Play()
            TweenService:Create(Ball, Library.TweenInfo, {
                AnchorPoint = Vector2.new(Offset, 0),
                Position = UDim2.fromScale(Offset, 0),
            }):Play()

            Ball.BackgroundColor3 = Library.Scheme.FontColor
            Library.Registry[Ball].BackgroundColor3 = "FontColor"
        end

        function Toggle:OnChanged(Func)
            Toggle.Changed = Func
        end

        function Toggle:RunChanged()
            if Toggle.Disabled then
                return
            end

            Library:SafeCallback(Toggle.Callback, Toggle.Value)
            Library:SafeCallback(Toggle.Changed, Toggle.Value)
        end

        function Toggle:SetValue(Value)
            Toggle.Value = Value
            Toggle:Display()

            for _, Addon in Toggle.Addons do
                if Addon.Type == "KeyPicker" and Addon.SyncToggleState then
                    Addon.Toggled = Toggle.Value
                    Addon:Update()
                end
            end

            if not Toggle.Disabled then
                Library:UpdateDependencyBoxes()
            end

            if not Toggle.AnyKeyPickerPicking then
                Toggle:RunChanged()
            end
        end

        function Toggle:SetDisabled(Disabled: boolean)
            Toggle.Disabled = Disabled

            if Toggle.TooltipTable then
                Toggle.TooltipTable.Disabled = Toggle.Disabled
            end

            Library:UpdateAddons(Toggle)

            Button.Active = not Toggle.Disabled
            Toggle:Display()

            Library:UpdateDependencyBoxes()
        end

        function Toggle:SetVisible(Visible: boolean)
            Toggle.Visible = Visible

            Button.Visible = Toggle.Visible
            QueueResize(Groupbox)
        end

        function Toggle:SetText(Text: string)
            Toggle.Text = Text
            Label.Text = Text
        end

        table.insert(Toggle.Connections, Button.Activated:Connect(function()
            if Toggle.Disabled then
                return
            end

            Toggle:SetValue(not Toggle.Value)
        end))

        if typeof(Toggle.Tooltip) == "string" or typeof(Toggle.DisabledTooltip) == "string" then
            Toggle.TooltipTable = Library:AddTooltip(Toggle.Tooltip, Toggle.DisabledTooltip, Button)
            Toggle.TooltipTable.Disabled = Toggle.Disabled
        end

        if Toggle.Risky then
            Label.TextColor3 = Library.Scheme.RedColor
            Library.Registry[Label].TextColor3 = "RedColor"
        end

        Toggle:Display()
        QueueResize(Groupbox)

        Toggle.TextLabel = Label
        Toggle.Container = Container
        setmetatable(Toggle, BaseAddons)

        Toggle.Holder = Button
        table.insert(Groupbox.Elements, Toggle)

        Toggle.Default = Toggle.Value

        Toggles[Idx] = Toggle

        function Toggle:Destroy()
            Toggle.Destroyed = true

            if Toggle.Connections then
                for _, Connection in Toggle.Connections do
                    Connection:Disconnect()
                end
            end

            if Toggle.TooltipTable then
                Toggle.TooltipTable:Destroy()
            end

            if Button then
                Button:Destroy()
            end

            if Toggle.Addons then
                for Index = #Toggle.Addons, 1, -1 do
                    local Addon = table.remove(Toggle.Addons, Index)
                    if Addon and Addon.Destroy then
                        Addon:Destroy()
                    end
                end
            end

            local ElemIdx = table.find(Groupbox.Elements, Toggle)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            QueueResize(Groupbox)
            Toggles[Idx] = nil
        end

        return Toggle
    end

    function Funcs:AddInput(Idx, Info)
        if self.Destroyed then return nil end

        if typeof(Info) == "table" and (typeof(Info.VerifyValue) == "function" and Info.Finished ~= true) then
            Info.Finished = true
        end

        Info = Library:Validate(Info, Templates.Input)

        local Groupbox = self
        local Container = Groupbox.Container

        local Input = {
            Connections = {},
            Destroyed = false,

            Text = Info.Text,
            Value = Info.Default,

            Finished = Info.Finished,
            Numeric = Info.Numeric,
            ClearTextOnFocus = Info.ClearTextOnFocus,
            ClearTextOnBlur = Info.ClearTextOnBlur,
            Placeholder = Info.Placeholder,
            AllowEmpty = Info.AllowEmpty,
            EmptyReset = Info.EmptyReset,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Callback = Info.Callback,
            Changed = Info.Changed,
            VerifyValue = Info.VerifyValue,

            Disabled = Info.Disabled,
            Visible = Info.Visible,

            Addons = {},

            Holder = nil,
            Label = nil,
            Container = nil,

            Type = "Input",
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 39),
            Visible = Input.Visible,
            Parent = Container,
        })

        local Label = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 14),
            Text = Input.Text,
            TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = Holder,
        })

        local Box = New("TextBox", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = "MainColor",
            ClearTextOnFocus = not Input.Disabled and Input.ClearTextOnFocus,
            PlaceholderText = Input.Placeholder,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, 21),
            Text = Input.Value,
            TextEditable = not Input.Disabled,
            TextScaled = true,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = Holder,
        })

        New("UIPadding", {
            PaddingBottom = UDim.new(0, 3),
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 8),
            PaddingTop = UDim.new(0, 4),
            Parent = Box,
        })

        local BoxStroke = New("UIStroke", {
            Color = "OutlineColor",
            Parent = Box,
        })

        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = Box,
            })
        )

        function Input:UpdateColors()
            if Library.Unloaded then
                return
            end

            Label.TextTransparency = Input.Disabled and 0.8 or 0
            Box.TextTransparency = Input.Disabled and 0.8 or 0
            BoxStroke.Transparency = Input.Disabled and 0.5 or 0

            Box.BackgroundColor3 = Input.Disabled and Library.Scheme.BackgroundColor or Library.Scheme.MainColor
            Library.Registry[Box].BackgroundColor3 = Input.Disabled and "BackgroundColor" or "MainColor"
        end

        function Input:OnChanged(Func)
            Input.Changed = Func
        end

        function Input:RunChanged()
            if Input.Disabled then
                return
            end

            Library:SafeCallback(Input.Callback, Input.Value)
            Library:SafeCallback(Input.Changed, Input.Value)
        end

        function Input:SetValue(Text)
            if not Input.AllowEmpty and Trim(Text) == "" then
                Text = Input.EmptyReset
            end

            if Info.MaxLength and #Text > Info.MaxLength then
                Text = Text:sub(1, Info.MaxLength)
            end

            if Input.Numeric then
                if #tostring(Text) > 0 and not tonumber(Text) then
                    Text = Input.Value
                end
            end

            if typeof(Info.VerifyValue) == "function" and (Text ~= Input.EmptyReset and Info.VerifyValue(Text) ~= true) then
                Text = Input.EmptyReset
            end

            Input.Value = Text
            Box.Text = Text

            Input:RunChanged()
        end

        function Input:SetDisabled(Disabled: boolean)
            Input.Disabled = Disabled

            if Input.TooltipTable then
                Input.TooltipTable.Disabled = Input.Disabled
            end

            Box.ClearTextOnFocus = not Input.Disabled and Input.ClearTextOnFocus
            Box.TextEditable = not Input.Disabled
            Input:UpdateColors()

            Library:UpdateAddons(Input)
        end

        function Input:SetVisible(Visible: boolean)
            Input.Visible = Visible

            Holder.Visible = Input.Visible
            QueueResize(Groupbox)
        end

        function Input:SetText(Text: string)
            Input.Text = Text
            Label.Text = Text
        end

        if Input.Finished then
            table.insert(Input.Connections, Box.FocusLost:Connect(function(Enter)
                if not Enter then
                    if Input.ClearTextOnBlur then
                        Box.Text = Input.Value
                    end

                    return
                end

                Input:SetValue(Box.Text)
            end))
        else
            table.insert(Input.Connections, Box:GetPropertyChangedSignal("Text"):Connect(function()
                if Box.Text == Input.Value then return end

                Input:SetValue(Box.Text)
            end))
        end

        table.insert(Input.Connections, Box.Focused:Connect(function()
            if Input.Disabled then
                return
            end

            Library.Registry[BoxStroke].Color = "AccentColor"
            TweenService:Create(BoxStroke, Library.TweenInfo, {
                Color = Library.Scheme.AccentColor,
            }):Play()
        end))

        table.insert(Input.Connections, Box.FocusLost:Connect(function()
            if Input.Disabled then
                return
            end

            Library.Registry[BoxStroke].Color = "OutlineColor"
            TweenService:Create(BoxStroke, Library.TweenInfo, {
                Color = Library.Scheme.OutlineColor,
            }):Play()
        end))

        if typeof(Input.Tooltip) == "string" or typeof(Input.DisabledTooltip) == "string" then
            Input.TooltipTable = Library:AddTooltip(Input.Tooltip, Input.DisabledTooltip, Box)
            Input.TooltipTable.Disabled = Input.Disabled
        end

        QueueResize(Groupbox)

        Input.Holder = Holder
        Input.Label = Label
        Input.Container = Box

        Input.AddSettings = BaseAddons.__index.AddSettings
        table.insert(Groupbox.Elements, Input)

        Input.Default = Input.Value
        if typeof(Info.VerifyValue) == "function" and (Input.Default ~= Input.EmptyReset and Info.VerifyValue(Input.Default) ~= true) then
            Input:SetValue(Input.EmptyReset)
            Input.Default = Input.EmptyReset
        end

        Input:UpdateColors()
        Options[Idx] = Input

        function Input:Destroy()
            Input.Destroyed = true

            if Input.Connections then
                for _, Connection in Input.Connections do
                    Connection:Disconnect()
                end
            end

            if Input.Addons then
                for Index = #Input.Addons, 1, -1 do
                    local Addon = table.remove(Input.Addons, Index)
                    if Addon and Addon.Destroy then
                        Addon:Destroy()
                    end
                end
            end

            if Input.TooltipTable then
                Input.TooltipTable:Destroy()
            end

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Input)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            QueueResize(Groupbox)
            Options[Idx] = nil
        end

        return Input
    end

    function Funcs:AddSlider(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.Slider)

        local Groupbox = self
        local Container = Groupbox.Container

        local Slider = {
            Connections = {},
            Destroyed = false,

            Text = Info.Text,
            Value = Info.Default,

            Min = Info.Min,
            Max = Info.Max,

            Prefix = Info.Prefix,
            Suffix = Info.Suffix,
            Compact = Info.Compact,
            Rounding = Info.Rounding,
            HideMax = Info.HideMax,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Callback = Info.Callback,
            Changed = Info.Changed,

            Disabled = Info.Disabled,
            Visible = Info.Visible,

            AllowRightClickInput = Info.AllowRightClickInput,

            Bar = nil,
            Fill = nil,
            InputTextBox = nil,
            DisplayLabel = nil,
            Type = "Slider",
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, Info.Compact and 15 or 33),
            Visible = Slider.Visible,
            Parent = Container,
        })

        local SliderLabel
        if not Info.Compact then
            SliderLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 14),
                Text = Slider.Text,
                TextSize = 14,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = Holder,
            })
        end

        local Bar = New("TextButton", {
            Active = not Slider.Disabled,
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = "MainColor",
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, 15),
            Text = "",
            Parent = Holder,
        })

        New("UIStroke", {
            Color = "OutlineColor",
            Parent = Bar,
        })

        local DisplayLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Text = "",
            TextSize = 14,
            ZIndex = Bar.ZIndex + 2,
            Parent = Bar,
        })
        New("UIStroke", {
            ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
            Color = GetTextStrokeColor,
            LineJoinMode = Enum.LineJoinMode.Miter,
            Parent = DisplayLabel,
        })

        local InputTextBox
        if Info.AllowRightClickInput then
            InputTextBox = New("TextBox", {
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Text = "",
                TextSize = 14,
                ZIndex = Bar.ZIndex + 3,
                Visible = false,
                ClearTextOnFocus = false,
                Parent = Bar,
            })
            New("UIStroke", {
                ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
                Color = GetTextStrokeColor,
                LineJoinMode = Enum.LineJoinMode.Miter,
                Parent = InputTextBox,
            })
        end

        local Fill = New("Frame", {
            BackgroundColor3 = "AccentColor",
            Size = UDim2.fromScale(0.5, 1),
            ZIndex = Bar.ZIndex + 1,
            Parent = Bar,
        })

        Slider.Bar = Bar
        Slider.Fill = Fill
        Slider.InputTextBox = InputTextBox
        Slider.DisplayLabel = DisplayLabel

        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = Bar,
            })
        )

        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = Fill,
            })
        )

        function Slider:UpdateColors()
            if Library.Unloaded then
                return
            end

            if SliderLabel then
                SliderLabel.TextTransparency = Slider.Disabled and 0.8 or 0
            end
            DisplayLabel.TextTransparency = Slider.Disabled and 0.8 or 0

            if Info.AllowRightClickInput then
                InputTextBox.TextTransparency = Slider.Disabled and 0.8 or 0
            end

            Fill.BackgroundColor3 = Slider.Disabled and Library.Scheme.OutlineColor or Library.Scheme.AccentColor
            Library.Registry[Fill].BackgroundColor3 = Slider.Disabled and "OutlineColor" or "AccentColor"
        end

        function Slider:Display()
            if Library.Unloaded then
                return
            end

            local CustomDisplayText = nil
            if Info.FormatDisplayValue then
                CustomDisplayText = Info.FormatDisplayValue(Slider, Slider.Value)
            end

            if CustomDisplayText then
                DisplayLabel.Text = tostring(CustomDisplayText)
            else
                if Info.Compact then
                    DisplayLabel.Text =
                        string.format("%s: %s%s%s", Slider.Text, Slider.Prefix, Slider.Value, Slider.Suffix)
                elseif Info.HideMax then
                    DisplayLabel.Text = string.format("%s%s%s", Slider.Prefix, Slider.Value, Slider.Suffix)
                else
                    DisplayLabel.Text = string.format(
                        "%s%s%s/%s%s%s",
                        Slider.Prefix,
                        Slider.Value,
                        Slider.Suffix,
                        Slider.Prefix,
                        Slider.Max,
                        Slider.Suffix
                    )
                end
            end

            local X = (Slider.Value - Slider.Min) / (Slider.Max - Slider.Min)
            Fill.Size = UDim2.fromScale(X, 1)
        end

        function Slider:OnChanged(Func)
            Slider.Changed = Func
        end

        function Slider:SetMax(Value)
            assert(Value > Slider.Min, "Max value cannot be less than the current min value.")

            Slider:SetValue(math.clamp(Slider.Value, Slider.Min, Value))
            Slider.Max = Value
            Slider:Display()
        end

        function Slider:SetMin(Value)
            assert(Value < Slider.Max, "Min value cannot be greater than the current max value.")

            Slider:SetValue(math.clamp(Slider.Value, Value, Slider.Max))
            Slider.Min = Value
            Slider:Display()
        end

        function Slider:RunChanged()
            if Slider.Disabled then
                return
            end

            Library:SafeCallback(Slider.Callback, Slider.Value)
            Library:SafeCallback(Slider.Changed, Slider.Value)
        end

        function Slider:SetValue(Str)
            local Num = tonumber(Str)
            if not Num or Num == Slider.Value then
                return
            end

            Num = math.clamp(Num, Slider.Min, Slider.Max)

            Slider.Value = Num
            Slider:Display()

            Slider:RunChanged()
        end

        function Slider:SetDisabled(Disabled: boolean)
            Slider.Disabled = Disabled

            if Slider.TooltipTable then
                Slider.TooltipTable.Disabled = Slider.Disabled
            end

            Bar.Active = not Slider.Disabled
            Slider:UpdateColors()
        end

        function Slider:SetVisible(Visible: boolean)
            Slider.Visible = Visible

            Holder.Visible = Slider.Visible
            QueueResize(Groupbox)
        end

        function Slider:SetText(Text: string)
            Slider.Text = Text
            if SliderLabel then
                SliderLabel.Text = Text
                return
            end
            Slider:Display()
        end

        function Slider:SetPrefix(Prefix: string)
            Slider.Prefix = Prefix
            Slider:Display()
        end

        function Slider:SetSuffix(Suffix: string)
            Slider.Suffix = Suffix
            Slider:Display()
        end

        if Info.AllowRightClickInput then
            local LastValidText = ""
            table.insert(Slider.Connections, InputTextBox:GetPropertyChangedSignal("Text"):Connect(function()
                local Text = InputTextBox.Text
                local AsNum = tonumber(Text)

                if #tostring(Text) > 0 and not AsNum and Text ~= "-" then
                    InputTextBox.Text = LastValidText
                else
                    if Slider.Rounding == 0 and Text:find("%.") then
                        InputTextBox.Text = LastValidText
                        return
                    end

                    local DecimalPos = Text:find("%.")
                    if DecimalPos and Slider.Rounding > 0 then
                        local Decimals = #Text - DecimalPos
                        if Decimals > Slider.Rounding then
                            InputTextBox.Text = LastValidText
                            return
                        end
                    end

                    LastValidText = Text
                end
            end))

            table.insert(Slider.Connections, InputTextBox.FocusLost:Connect(function()
                InputTextBox.Visible = false
                DisplayLabel.Visible = true

                local Num = tonumber(InputTextBox.Text)
                if not Num then
                    return
                end

                Num = Round(Num, Slider.Rounding)
                Slider:SetValue(Num)
            end))
        end

        local LastTap = 0
        table.insert(Slider.Connections, Bar.InputBegan:Connect(function(Input: InputObject)
            local ValidInput = IsClickInput(Input) or Input.UserInputType == Enum.UserInputType.MouseButton2
            if not ValidInput or Slider.Disabled then
                return
            end

            if Info.AllowRightClickInput then
                local IsRightClick = Input.UserInputType == Enum.UserInputType.MouseButton2
                local IsDoubleTap = false

                if Library.IsMobile and Input.UserInputType == Enum.UserInputType.Touch then
                    if tick() - LastTap < 0.3 then
                        IsDoubleTap = true
                    end

                    LastTap = tick()
                end

                if IsRightClick or IsDoubleTap then
                    InputTextBox.Text = tostring(Slider.Value)
                    InputTextBox.Visible = true
                    DisplayLabel.Visible = false

                    task.spawn(InputTextBox.CaptureFocus, InputTextBox)
                    return
                end
            end

            if not IsClickInput(Input) then
                return
            end

            if Library.ActiveTab then
                for _, Side in Library.ActiveTab.Sides do
                    Side.ScrollingEnabled = false
                end
            end

            if Library.ActiveLoading and Library.ActiveLoading.Sidebar then
                Library.ActiveLoading.Sidebar.Container.ScrollingEnabled = false
            end

            while IsDragInput(Input) and not Slider.Destroyed do
                local Location = Mouse.X
                local Scale = math.clamp((Location - Bar.AbsolutePosition.X) / Bar.AbsoluteSize.X, 0, 1)

                local OldValue = Slider.Value
                Slider.Value = Round(Slider.Min + ((Slider.Max - Slider.Min) * Scale), Slider.Rounding)

                Slider:Display()
                if Slider.Value ~= OldValue then
                    Slider:RunChanged()
                end

                RunService.RenderStepped:Wait()
            end

            if Library.ActiveTab then
                for _, Side in Library.ActiveTab.Sides do
                    Side.ScrollingEnabled = true
                end
            end

            if Library.ActiveLoading and Library.ActiveLoading.Sidebar then
                Library.ActiveLoading.Sidebar.Container.ScrollingEnabled = true
            end
        end))

        if typeof(Slider.Tooltip) == "string" or typeof(Slider.DisabledTooltip) == "string" then
            Slider.TooltipTable = Library:AddTooltip(Slider.Tooltip, Slider.DisabledTooltip, Bar)
            Slider.TooltipTable.Disabled = Slider.Disabled
        end

        Slider:UpdateColors()
        Slider:Display()
        QueueResize(Groupbox)

        Slider.Holder = Holder
        table.insert(Groupbox.Elements, Slider)

        Slider.Default = Slider.Value

        Options[Idx] = Slider

        function Slider:Destroy()
            Slider.Destroyed = true

            if Slider.Connections then
                for _, Connection in Slider.Connections do
                    Connection:Disconnect()
                end
            end

            if Slider.TooltipTable then
                Slider.TooltipTable:Destroy()
            end

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Slider)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            QueueResize(Groupbox)
            Options[Idx] = nil
        end

        return Slider
    end

    function Funcs:AddDropdown(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.Dropdown)

        local Groupbox = self
        local Container = Groupbox.Container

        if Info.SpecialType == "Player" then
            Info.Values = GetPlayers(Info.ExcludeLocalPlayer)
            Info.AllowNull = true
        elseif Info.SpecialType == "Team" then
            Info.Values = GetTeams()
            Info.AllowNull = true
        end

        local Dropdown = {
            Connections = {},
            Destroyed = false,

            Text = typeof(Info.Text) == "string" and Info.Text or nil,

            Value = Info.Multi and {} or nil,
            Values = Info.Values,
            DisabledValues = Info.DisabledValues,
            ValueImages = Info.ValueImages,
            FormatValue = Info.FormatValue,
            FormatDisplayValue = Info.FormatDisplayValue,
            FormatListValue = Info.FormatListValue,

            Multi = Info.Multi,
            DragSelect = Info.Multi and not Library.IsMobile and Info.DragSelect == true,
            KeepDisabledValuePosition = Info.KeepDisabledValuePosition == true,

            SpecialType = Info.SpecialType,
            ExcludeLocalPlayer = Info.ExcludeLocalPlayer,
            EnablePlayerImages = Info.EnablePlayerImages,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Callback = Info.Callback,
            Changed = Info.Changed,

            Disabled = Info.Disabled,
            Visible = Info.Visible,

            Addons = {},

            Holder = nil,
            Label = nil,
            Container = nil,

            Type = "Dropdown",
            AllowNull = Info.AllowNull == true,
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, Dropdown.Text and 39 or 21),
            Visible = Dropdown.Visible,
            Parent = Container,
        })

        local Label = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 14),
            Text = Dropdown.Text,
            TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Left,
            Visible = not not Info.Text,
            ZIndex = 3,
            Parent = Holder,
        })

        local DisplayContainer = New("TextButton", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = "MainColor",
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, 21),
            Text = "",
            TextTransparency = 1,
            ZIndex = 2,
            Parent = Holder,
        })

        New("UIPadding", {
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 4),
            Parent = DisplayContainer,
        })

        local DisplayStroke = New("UIStroke", {
            Color = "OutlineColor",
            Parent = DisplayContainer,
        })

        local DropdownCorner = New("UICorner", {
            TopLeftRadius = UDim.new(0, Library.CornerRadius / 2),
            TopRightRadius = UDim.new(0, Library.CornerRadius / 2),
            BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
            BottomLeftRadius = UDim.new(0, Library.CornerRadius / 2),
            Parent = DisplayContainer,
        }); table.insert(Library.SpecificCorners, DropdownCorner)

        local DisplayImage = Library:CreateIcon(nil, {
            Position = UDim2.fromOffset(-4, 3),
            Size = UDim2.fromOffset(16, 16),
            ImageTransparency = 1,
            ZIndex = 2,
            Parent = DisplayContainer,
        })

        local DisplayButton = New("TextButton", {
            Active = not Dropdown.Disabled,
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 21),
            Text = "---",
            TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 2,
            Parent = DisplayContainer,
        })

        local ArrowImage = Library:CreateIcon(ArrowIcon, {
            AnchorPoint = Vector2.new(1, 0.5),
            ImageColor3 = "FontColor",
            ImageTransparency = 0.5,
            Position = UDim2.fromScale(1, 0.5),
            Size = UDim2.fromOffset(16, 16),
            Parent = DisplayContainer,
        })

        local SearchBox
        if Info.Searchable then
            SearchBox = New("TextBox", {
                BackgroundTransparency = 1,
                PlaceholderText = "Search...",
                Position = UDim2.fromOffset(-8, 0),
                Size = UDim2.new(1, -12, 1, 0),
                TextSize = 14,
                TextXAlignment = Enum.TextXAlignment.Left,
                Visible = false,
                Parent = DisplayButton,
            })
            New("UIPadding", {
                PaddingLeft = UDim.new(0, 8),
                Parent = SearchBox,
            })

            table.insert(Dropdown.Connections, SearchBox.Focused:Connect(function()
                Library.Registry[DisplayStroke].Color = "AccentColor"
                TweenService:Create(DisplayStroke, Library.TweenInfo, {
                    Color = Library.Scheme.AccentColor,
                }):Play()
            end))

            table.insert(Dropdown.Connections, SearchBox.FocusLost:Connect(function()
                Library.Registry[DisplayStroke].Color = "OutlineColor"
                TweenService:Create(DisplayStroke, Library.TweenInfo, {
                    Color = Library.Scheme.OutlineColor,
                }):Play()
            end))
        end

        local GetValueImage = function(Value, RawValue)
            if not Value then
                return nil
            end

            local ValueImage = nil
            if Dropdown.SpecialType == "Player" and Dropdown.EnablePlayerImages == true then
                local PlayerValue = Value
                if typeof(PlayerValue) ~= "Instance" and RawValue ~= nil then
                    PlayerValue = RawValue
                end

                if typeof(PlayerValue) == "Instance" and PlayerValue:IsA("Player") then
                    ValueImage = { Url = string.format("rbxthumb://type=AvatarHeadShot&id=%s&w=48&h=48", tostring(PlayerValue.UserId)) }
                end
            end

            if Dropdown.ValueImages then
                local IconRef = Dropdown.ValueImages[Value]
                if IconRef == nil and RawValue ~= nil then
                    IconRef = Dropdown.ValueImages[RawValue]
                end

                if IconRef then
                    ValueImage = Library:GetCustomIcon(IconRef)
                end
            end

            return ValueImage
        end

        local MenuTable
        MenuTable = Library:AddContextMenu(
            DisplayContainer,
            function()
                return UDim2.fromOffset((DisplayContainer.AbsoluteSize.X / Library.DPIScale), 0)
            end,
            function()
                return { 0.5, DisplayContainer.AbsoluteSize.Y + 1.5 }
            end,
            2,
            function(Active: boolean)
                DisplayButton.TextTransparency = (Active and SearchBox) and 1 or 0

                SetIconProperties(ArrowImage, { ImageTransparency = Active and 0 or 0.5, Rotation = Active and 180 or 0 })

                if SearchBox then
                    SearchBox.Text = ""
                    SearchBox.Visible = Active
                end

                local Half = UDim.new(0, Library.CornerRadius / 2)
                local Zero = UDim.new(0, 0)

                DropdownCorner.TopLeftRadius = Half
                DropdownCorner.TopRightRadius = Half
                DropdownCorner.BottomRightRadius = Active and Zero or Half
                DropdownCorner.BottomLeftRadius = Active and Zero or Half

                local MenuCorner = MenuTable and MenuTable.Corner
                if MenuCorner then
                    MenuCorner.TopLeftRadius = Zero
                    MenuCorner.TopRightRadius = Zero
                    MenuCorner.BottomRightRadius = Half
                    MenuCorner.BottomLeftRadius = Half
                end
            end,
            false,
            "bottom",
            "Dropdown"
        )
        Dropdown.Menu = MenuTable
        Dropdown.MirrorControls = {
            Holder = DisplayContainer,
            DisplayButton = DisplayButton,
            SearchBox = SearchBox,
            Menu = MenuTable.Menu,
        }

        local ItemHeight = 21
        local PoolSize = math.max(1, Info.MaxVisibleDropdownItems + 2)
        local Pool = {}
        Dropdown.MirrorPool = Pool
        local FilteredEntries = {}
        local TextWidths = {}

        local function GetListWidth()
            local Width = DisplayContainer.AbsoluteSize.X / Library.DPIScale
            if not Info.AutoWidth then
                return Width
            end

            for _, Entry in FilteredEntries do
                local TextWidth = TextWidths[Entry.FormattedValue]
                if not TextWidth then
                    TextWidth = Library:GetTextBounds(Entry.FormattedValue, Library.Scheme.Font, 14)
                    TextWidths[Entry.FormattedValue] = TextWidth
                end

                local Extra = 16
                if Entry.ValueImage then
                    Extra += 18
                end

                if Entry.IsDivider and Entry.Title then
                    Extra += 40
                end

                Width = math.max(Width, TextWidth + Extra)
            end

            return math.ceil(Width)
        end

        function Dropdown:RecalculateListSize(Count)
            local ItemCount = Count or #FilteredEntries
            local Y = math.clamp(ItemCount * ItemHeight, 0, Info.MaxVisibleDropdownItems * ItemHeight)

            MenuTable.Menu.CanvasSize = UDim2.fromOffset(0, ItemCount * ItemHeight)

            MenuTable:SetSize(function()
                return UDim2.fromOffset(GetListWidth(), Y)
            end)
        end

        function Dropdown:UpdateColors()
            if Library.Unloaded then
                return
            end

            Label.TextTransparency = Dropdown.Disabled and 0.8 or 0
            DisplayButton.TextTransparency = Dropdown.Disabled and 0.8 or 0
            SetIconProperties(DisplayImage, { ImageTransparency = Dropdown.Disabled and 0.8 or 0 })
            SetIconProperties(ArrowImage, { ImageTransparency = Dropdown.Disabled and 0.8 or MenuTable.Active and 0 or 0.5 })
        end

        function Dropdown:Display()
            if Library.Unloaded then
                return
            end

            local Str = ""
            local ValueImage = nil
            local IsDictionary = not IsSequentialArray(Dropdown.Values)
            local FormatDisplayValue = Dropdown.FormatDisplayValue or Dropdown.FormatValue

            if Info.Multi then
                for Key, RawValue in Dropdown.Values do
                    local Value = IsDictionary and Key or RawValue

                    if not IsDropdownDivider(RawValue) and Dropdown.Value[Value] then
                        if not ValueImage then
                            ValueImage = GetValueImage(Value, RawValue)
                        end

                        Str = Str
                            .. (FormatDisplayValue and tostring(FormatDisplayValue(RawValue)) or tostring(RawValue))
                            .. ", "
                    end
                end

                Str = Str:sub(1, #Str - 2)
            else
                local DisplayValue = Dropdown.Value
                if IsDictionary and Dropdown.Value ~= nil then
                    DisplayValue = Dropdown.Values[Dropdown.Value]
                end

                ValueImage = GetValueImage(Dropdown.Value, DisplayValue)
                Str = DisplayValue and tostring(DisplayValue) or ""

                if Str ~= "" and FormatDisplayValue then
                    Str = tostring(FormatDisplayValue(Str))
                end
            end

            local PlainStr = Str:gsub("<[^>]*>", "")
            if utf8.len(PlainStr) and utf8.len(PlainStr) > 25 then
                Str = PlainStr:sub(1, utf8.offset(PlainStr, 23) - 1) .. "..."
            end

            DisplayButton.Text = (Str == "" and "---" or Str)

            DisplayImage = Library:ApplyIcon(DisplayImage, ValueImage)
            SetIconProperties(DisplayImage, { ImageTransparency = if ValueImage then 0 else 1 })

            DisplayButton.Size = ValueImage and UDim2.new(1, -8, 0, 21) or UDim2.new(1, 0, 0, 21)
            DisplayButton.Position = ValueImage and UDim2.fromOffset(14, 0) or UDim2.fromOffset(0, 0)
        end

        function Dropdown:OnChanged(Func)
            Dropdown.Changed = Func
        end

        function Dropdown:GetActiveValues(ReturnCount)
            local Table = {}

            if Info.Multi then
                for Value, _ in Dropdown.Value do
                    table.insert(Table, Value)
                end
            else
                if Dropdown.Value then
                    table.insert(Table, Dropdown.Value)
                end
            end

            return ReturnCount == true and GetTableSize(Table) or Table
        end

        local DragSelecting = false
        local DragStartIndex = nil
        local DragPrevMin = nil
        local DragPrevMax = nil
        local DragLastIndex = nil
        local DragInitialValues = {}
        local DragInputEndedConn = nil
        local DragInputChangedConn = nil

        local function RecomputeFilteredEntries()
            local Values = Dropdown.Values
            local DisabledValues = Dropdown.DisabledValues
            local IsDictionary = not IsSequentialArray(Values)
            local FormatListValue = Dropdown.FormatListValue or Dropdown.FormatValue

            --// Fuzzy-match dropdown values the same way the sidebar search
            --// does, so e.g. "clr" can find "Clear Inventory" in a list \\--
            local SearchQuery = SearchBox and NormalizeSearch(LowerText(SearchBox.Text)) or ""
            local IsSearching = SearchQuery ~= ""

            local Keys = {}
            for Key in Values do
                table.insert(Keys, Key)
            end

            if not IsDictionary then
                table.sort(Keys)
            end

            local Groups = { { Items = {} } }
            local Count = 0

            for _, Key in Keys do
                local RawValue = Values[Key]

                if IsDropdownDivider(RawValue) then
                    if not IsDictionary then
                        local Title = RawValue.Title and tostring(RawValue.Title) or nil

                        table.insert(Groups, {
                            Divider = {
                                IsDivider = true,
                                Title = Title,
                                FormattedValue = Title or "",
                            },
                            Items = {},
                        })
                    end

                    continue
                end

                local Value = IsDictionary and Key or RawValue
                local FormattedValue = tostring(FormatListValue and FormatListValue(RawValue) or RawValue)

                local MatchScore = 0
                if IsSearching then
                    local Matched, Score = FuzzyScore(LowerText((FormattedValue:gsub("<[^>]*>", ""))), SearchQuery)
                    if not Matched then
                        continue
                    end
                    MatchScore = Score
                end

                local IsDisabled = table.find(DisabledValues, Value) ~= nil
                    or (RawValue ~= nil and RawValue ~= Value and table.find(DisabledValues, RawValue) ~= nil)

                local Entry = {
                    Value = Value,
                    RawValue = RawValue,
                    FormattedValue = FormattedValue,
                    IsDisabled = IsDisabled,
                    ValueImage = GetValueImage(Value, RawValue),
                    MatchScore = MatchScore,
                    Order = Count + 1,
                }

                Count += 1
                table.insert(Groups[#Groups].Items, Entry)
            end

            table.clear(FilteredEntries)

            for _, Group in Groups do
                local Items = Group.Items
                if IsSearching then
                    if #Items == 0 then
                        continue
                    end

                    --// Best matches first; ties fall back to original order \\--
                    table.sort(Items, function(A, B)
                        if A.MatchScore ~= B.MatchScore then
                            return A.MatchScore > B.MatchScore
                        end
                        return A.Order < B.Order
                    end)
                end

                if Group.Divider then
                    table.insert(FilteredEntries, Group.Divider)
                end

                if Dropdown.KeepDisabledValuePosition then
                    for _, Entry in Items do
                        table.insert(FilteredEntries, Entry)
                    end

                    continue
                end

                for _, Entry in Items do
                    if not Entry.IsDisabled then
                        table.insert(FilteredEntries, Entry)
                    end
                end

                for _, Entry in Items do
                    if Entry.IsDisabled then
                        table.insert(FilteredEntries, Entry)
                    end
                end
            end
        end

        local function GetFirstVisibleIndex()
            local Total = #FilteredEntries
            if Total <= PoolSize then
                return 1
            end

            local MaxFirst = Total - PoolSize + 1
            local ScrollY = MenuTable.Menu.CanvasPosition.Y / Library.DPIScale
            local Index = math.floor(ScrollY / ItemHeight) + 1
            return math.clamp(Index, 1, MaxFirst)
        end

        function Dropdown:RefreshPool()
            local Total = #FilteredEntries
            local First = GetFirstVisibleIndex()

            for SlotIndex, Row in Pool do
                local DataIndex = First + SlotIndex - 1
                local Entry = FilteredEntries[DataIndex]

                Row.Entry = Entry
                Row.Index = Entry and DataIndex or nil

                if not Entry then
                    Row.Container.Visible = false
                    continue
                end

                Row.Container.Visible = true
                Row.Container.Position = UDim2.fromOffset(0, (DataIndex - 1) * ItemHeight)

                local IsLast = DataIndex == Total
                Row.Corner.BottomRightRadius = IsLast and UDim.new(0, Library.CornerRadius / 2) or UDim.new(0, 0)
                Row.Corner.BottomLeftRadius = IsLast and UDim.new(0, Library.CornerRadius / 2) or UDim.new(0, 0)

                Row.Button.Text = Entry.FormattedValue
                Row.Button.TextXAlignment = Entry.IsDivider and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left
                Row.LeftLine.Visible = Entry.IsDivider == true
                Row.RightLine.Visible = Entry.IsDivider == true and Entry.Title ~= nil

                if Entry.IsDivider then
                    Row.Image.Visible = false
                    Row.Button.Size = UDim2.new(1, 0, 0, ItemHeight - 1)
                    Row.Button.Position = UDim2.fromOffset(0, 0)

                    if Entry.Title then
                        local TitleWidth = Library:GetTextBounds(Entry.Title, Library.Scheme.Font, 14)
                        local HalfWidth = TitleWidth // 2 + 10

                        Row.LeftLine.Size = UDim2.new(0.5, -7 - HalfWidth, 0, 2)
                        Row.RightLine.Size = UDim2.new(0.5, -7 - HalfWidth, 0, 2)
                    else
                        Row.LeftLine.Size = UDim2.new(1, -14, 0, 2)
                    end

                    Row:UpdateButton()
                    continue
                end

                if Entry.ValueImage then
                    Row.Image = Library:ApplyIcon(Row.Image, Entry.ValueImage)
                    Row.Image.Visible = true
                    Row.Button.Size = UDim2.new(1, -18, 0, ItemHeight)
                    Row.Button.Position = UDim2.fromOffset(18, 0)
                else
                    Row.Image.Visible = false
                    Row.Button.Size = UDim2.new(1, 0, 0, ItemHeight)
                    Row.Button.Position = UDim2.fromOffset(0, 0)
                end

                Row:UpdateButton()
            end
        end

        function Dropdown:RunChanged()
            if Dropdown.Disabled then
                return
            end

            Library:SafeCallback(Dropdown.Callback, Dropdown.Value)
            Library:SafeCallback(Dropdown.Changed, Dropdown.Value)
        end

        local function StopDragSelect()
            DragSelecting = false
            DragStartIndex = nil
            DragPrevMin = nil
            DragPrevMax = nil
            DragLastIndex = nil
            table.clear(DragInitialValues)

            if DragInputEndedConn then
                DragInputEndedConn:Disconnect()
                DragInputEndedConn = nil
            end

            if DragInputChangedConn then
                DragInputChangedConn:Disconnect()
                DragInputChangedConn = nil
            end
        end

        local DragActiveCount = 0

        local function ApplyDragIndex(Index, InRange)
            local Entry = FilteredEntries[Index]
            if not Entry or Entry.IsDisabled or Entry.IsDivider then
                return
            end

            local Try = DragInitialValues[Entry.Value]
            if InRange then
                Try = not Try
            end

            local WantActive = Try and true or false
            local IsActive = Dropdown.Value[Entry.Value] and true or false
            if WantActive == IsActive then
                return
            end

            if not WantActive and DragActiveCount == 1 and not Info.AllowNull then
                return
            end

            Dropdown.Value[Entry.Value] = WantActive and true or nil
            DragActiveCount += WantActive and 1 or -1
        end

        local function ApplyDragRange(From, To, InRange)
            for Index = From, To do
                ApplyDragIndex(Index, InRange)
            end
        end

        local function UpdateDrag(CurrentIndex)
            if CurrentIndex == nil or CurrentIndex == DragLastIndex then
                return
            end

            DragLastIndex = CurrentIndex

            local Min = math.min(DragStartIndex, CurrentIndex)
            local Max = math.max(DragStartIndex, CurrentIndex)
            DragActiveCount = Dropdown:GetActiveValues(true)

            if DragPrevMin == nil then
                ApplyDragRange(Min, Max, true)
            else
                if DragPrevMin < Min then
                    ApplyDragRange(DragPrevMin, Min - 1, false)
                end
                if DragPrevMax > Max then
                    ApplyDragRange(Max + 1, DragPrevMax, false)
                end
                if Min < DragPrevMin then
                    ApplyDragRange(Min, DragPrevMin - 1, true)
                end
                if Max > DragPrevMax then
                    ApplyDragRange(DragPrevMax + 1, Max, true)
                end
            end

            DragPrevMin = Min
            DragPrevMax = Max

            for _, OtherRow in Pool do
                OtherRow:UpdateButton()
            end
        end

        local function CreatePoolRow()
            local Row = {
                Entry = nil,
                Index = nil
            }

            local Container = New("Frame", {
                BackgroundColor3 = "MainColor",
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, ItemHeight),
                Visible = false,
                Parent = MenuTable.Menu,
            })

            local Corner = New("UICorner", {
                TopLeftRadius = UDim.new(0, 0),
                TopRightRadius = UDim.new(0, 0),
                BottomRightRadius = UDim.new(0, 0),
                BottomLeftRadius = UDim.new(0, 0),
                Parent = Container,
            }); table.insert(Library.SpecificCorners, Corner)

            local Image = Library:CreateIcon(nil, {
                ImageTransparency = 0.5,
                Size = UDim2.fromOffset(16, 16),
                Position = UDim2.fromOffset(4, 3),
                Visible = false,
                Parent = Container,
            })

            local Button = New("TextButton", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, ItemHeight),
                RichText = true,
                Text = "",
                TextSize = 14,
                TextTransparency = 0.5,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = Container,
            })
            New("UIPadding", {
                PaddingLeft = UDim.new(0, 7),
                PaddingRight = UDim.new(0, 7),
                Parent = Button,
            })

            local LeftLine = New("Frame", {
                BackgroundColor3 = "MainColor",
                BorderColor3 = "OutlineColor",
                BorderSizePixel = 1,
                Position = UDim2.fromOffset(7, (ItemHeight - 1) / 2 - 1),
                Visible = false,
                Parent = Container,
            })

            local RightLine = New("Frame", {
                AnchorPoint = Vector2.new(1, 0),
                BackgroundColor3 = "MainColor",
                BorderColor3 = "OutlineColor",
                BorderSizePixel = 1,
                Position = UDim2.new(1, -7, 0, (ItemHeight - 1) / 2 - 1),
                Visible = false,
                Parent = Container,
            })

            Row.Container = Container
            Row.Corner = Corner
            Row.Image = Image
            Row.Button = Button
            Row.LeftLine = LeftLine
            Row.RightLine = RightLine

            function Row:UpdateButton()
                local Entry = Row.Entry
                if not Entry then
                    return
                end

                if Entry.IsDivider then
                    Row.Selected = false
                    Container.BackgroundTransparency = 1
                    Button.TextTransparency = 0.5
                    return
                end

                local Selected
                if Info.Multi then
                    Selected = Dropdown.Value[Entry.Value]
                else
                    Selected = Dropdown.Value == Entry.Value
                end

                Row.Selected = Selected and true or false

                Container.BackgroundTransparency = Selected and 0 or 1
                Button.TextTransparency = Entry.IsDisabled and 0.8 or Selected and 0 or 0.5

                if Entry.ValueImage then
                    SetIconProperties(Row.Image, { ImageTransparency = Entry.IsDisabled and 0.8 or Selected and 0 or 0.5 })
                end
            end

            table.insert(Dropdown.Connections, Button.Activated:Connect(function()
                local Entry = Row.Entry
                if not Entry or Entry.IsDisabled or Entry.IsDivider or DragSelecting then
                    return
                end

                local Selected
                if Info.Multi then
                    Selected = Dropdown.Value[Entry.Value]
                else
                    Selected = Dropdown.Value == Entry.Value
                end

                local Try = not Selected
                if not (Dropdown:GetActiveValues(true) == 1 and not Try and not Info.AllowNull) then
                    Selected = Try
                    if Info.Multi then
                        Dropdown.Value[Entry.Value] = Selected and true or nil
                    else
                        Dropdown.Value = Selected and Entry.Value or nil
                    end

                    for _, OtherRow in Pool do
                        OtherRow:UpdateButton()
                    end
                end

                Row:UpdateButton()
                Dropdown:Display()

                Library:UpdateDependencyBoxes()
                Dropdown:RunChanged()
            end))

            table.insert(Dropdown.Connections, Button.MouseEnter:Connect(function()
                local Entry = Row.Entry
                if not Entry or Entry.IsDisabled or Entry.IsDivider then
                    return
                end

                if Row.Selected then
                    return
                end

                TweenService:Create(Container, Library.TweenInfo, {
                    BackgroundTransparency = 0.85,
                }):Play()
                TweenService:Create(Button, Library.TweenInfo, {
                    TextTransparency = 0.25,
                }):Play()

                TweenIcon(Row.Image, { ImageTransparency = 0.25 })
            end))

            table.insert(Dropdown.Connections, Button.MouseLeave:Connect(function()
                local Entry = Row.Entry
                if not Entry or Entry.IsDisabled or Entry.IsDivider then
                    return
                end

                if Row.Selected then
                    return
                end

                TweenService:Create(Container, Library.TweenInfo, {
                    BackgroundTransparency = 1,
                }):Play()
                TweenService:Create(Button, Library.TweenInfo, {
                    TextTransparency = 0.5,
                }):Play()

                TweenIcon(Row.Image, { ImageTransparency = 0.5 })
            end))

            table.insert(Dropdown.Connections, Button.InputBegan:Connect(function(StartInput)
                if not (Info.Multi and Dropdown.DragSelect and not Library.IsMobile) then
                    return
                end

                local Entry = Row.Entry
                if not Entry or Entry.IsDisabled or Entry.IsDivider then
                    return
                end

                if not IsMouseInput(StartInput) then
                    return
                end

                DragSelecting = true
                DragStartIndex = Row.Index
                table.clear(DragInitialValues)

                for _, FilteredEntry in FilteredEntries do
                    if FilteredEntry.IsDivider then continue end
                    DragInitialValues[FilteredEntry.Value] = Dropdown.Value[FilteredEntry.Value]
                end

                UpdateDrag(Row.Index)

                if DragInputEndedConn then DragInputEndedConn:Disconnect() end
                if DragInputChangedConn then DragInputChangedConn:Disconnect() end

                DragInputChangedConn = Library:GiveSignal(UserInputService.InputChanged:Connect(function(ChangeInput)
                    if not IsMovementInput(ChangeInput) and ChangeInput ~= StartInput then
                        return
                    end

                    local Pos = ChangeInput.Position
                    for _, OtherRow in Pool do
                        if OtherRow.Entry and Library:MouseIsOverFrame(OtherRow.Button, Pos) then
                            UpdateDrag(OtherRow.Index)
                            break
                        end
                    end
                end))

                DragInputEndedConn = Library:GiveSignal(UserInputService.InputEnded:Connect(function(EndInput)
                    if EndInput ~= StartInput and not (IsMouseInput(EndInput) and EndInput.UserInputType == StartInput.UserInputType) then
                        return
                    end

                    Dropdown:Display()
                    Library:UpdateDependencyBoxes()
                    Dropdown:RunChanged()

                    StopDragSelect()
                end))

                table.insert(Dropdown.Connections, DragInputEndedConn)
                table.insert(Dropdown.Connections, DragInputChangedConn)
            end))

            return Row
        end

        function Dropdown:BuildDropdownList()
            StopDragSelect()

            RecomputeFilteredEntries()

            if MenuTable.Menu.CanvasPosition ~= Vector2.zero then
                MenuTable.Menu.CanvasPosition = Vector2.zero
            end

            Dropdown:RefreshPool()
            Dropdown:RecalculateListSize(#FilteredEntries)
        end

        local EnsurePool = function()
            if #Pool > 0 then
                return
            end

            for _ = 1, PoolSize do
                table.insert(Pool, CreatePoolRow())
            end

            Dropdown:RefreshPool()
        end
        function Dropdown:EnsureMirrorPool()
            EnsurePool()
        end

        table.insert(Dropdown.Connections, MenuTable.Menu:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
            Dropdown:RefreshPool()
        end))

        local function ValueExists(Val)
            if IsDropdownDivider(Val) then
                return false
            end

            if IsSequentialArray(Dropdown.Values) then
                for _, Existing in Dropdown.Values do
                    if Existing == Val then
                        return true
                    end
                end

                return false
            end

            return Dropdown.Values[Val] ~= nil
        end

        function Dropdown:SetValue(Value)
            if Info.Multi then
                if typeof(Value) == "string" then
                    Value = if Value == "" then {} else { [Value] = true }
                end

                local Table = {}

                for Val, Active in Value or {} do
                    if typeof(Active) ~= "boolean" then
                        Table[Active] = true
                    elseif Active and ValueExists(Val) then
                        Table[Val] = true
                    end
                end

                Dropdown.Value = Table
            else
                if ValueExists(Value) then
                    Dropdown.Value = Value
                elseif not Value then
                    Dropdown.Value = nil
                end
            end

            Dropdown:Display()
            for _, Row in Pool do
                Row:UpdateButton()
            end

            if not Dropdown.Disabled then
                Library:UpdateDependencyBoxes()
            end

            Dropdown:RunChanged()
        end

        function Dropdown:SetValues(Values)
            Dropdown.Values = Values

            local Changed = false
            if Info.Multi then
                for Val in Dropdown.Value do
                    if not ValueExists(Val) then
                        Dropdown.Value[Val] = nil
                        Changed = true
                    end
                end

            elseif Dropdown.Value ~= nil and not ValueExists(Dropdown.Value) then
                Dropdown.Value = nil
                Changed = true
            end

            Dropdown:BuildDropdownList()
            Dropdown:Display()

            if Changed and not Dropdown.Disabled then
                Library:UpdateDependencyBoxes()
            end

            if Changed then
                Dropdown:RunChanged()
            end
        end

        function Dropdown:AddValues(Values)
            if typeof(Values) ~= "table" and typeof(Values) ~= "string" then
                return
            end

            local IsDictionary = not IsSequentialArray(Dropdown.Values)
            if IsDictionary then
                if typeof(Values) == "string" then
                    Dropdown.Values[Values] = Values

                elseif IsSequentialArray(Values) then
                    for _, Val in Values do
                        Dropdown.Values[Val] = Val
                    end

                else
                    for Key, Val in Values do
                        Dropdown.Values[Key] = Val
                    end
                end
            else
                if typeof(Values) == "table" then
                    for _, Val in Values do
                        table.insert(Dropdown.Values, Val)
                    end
                else
                    table.insert(Dropdown.Values, Values)
                end
            end

            Dropdown:BuildDropdownList()
        end

        function Dropdown:SetDisabledValues(DisabledValues)
            Dropdown.DisabledValues = DisabledValues
            Dropdown:BuildDropdownList()
        end

        function Dropdown:AddDisabledValues(DisabledValues)
            if typeof(DisabledValues) == "table" then
                for _, val in DisabledValues do
                    table.insert(Dropdown.DisabledValues, val)
                end
            elseif typeof(DisabledValues) == "string" then
                table.insert(Dropdown.DisabledValues, DisabledValues)
            else
                return
            end

            Dropdown:BuildDropdownList()
        end

        function Dropdown:SetValueImages(ValueImages)
            if typeof(ValueImages) ~= "table" then
                return
            end

            Dropdown.ValueImages = ValueImages
            Dropdown:BuildDropdownList()
        end

        function Dropdown:AddValueImages(ValueImages)
            if typeof(ValueImages) ~= "table" then
                return
            end

            for key, val in ValueImages do
                Dropdown.ValueImages[key] = val
            end

            Dropdown:BuildDropdownList()
        end

        function Dropdown:SetDisabled(Disabled: boolean)
            Dropdown.Disabled = Disabled

            if Dropdown.TooltipTable then
                Dropdown.TooltipTable.Disabled = Dropdown.Disabled
            end

            MenuTable:Close()
            DisplayButton.Active = not Dropdown.Disabled
            Dropdown:UpdateColors()
            Library:UpdateAddons(Dropdown)

            Library:UpdateDependencyBoxes()
        end

        function Dropdown:SetVisible(Visible: boolean)
            Dropdown.Visible = Visible

            Holder.Visible = Dropdown.Visible
            QueueResize(Groupbox)
        end

        function Dropdown:SetText(Text: string)
            Dropdown.Text = Text
            Holder.Size = UDim2.new(1, 0, 0, Text and 39 or 21)

            Label.Text = Text and Text or ""
            Label.Visible = not not Text
        end

        function Dropdown:SetDragSelect(Value: boolean)
            if not Info.Multi or Library.IsMobile then
                Value = false
            end

            Dropdown.DragSelect = Value == true
            Dropdown:BuildDropdownList()
        end

        local ToggleDropdown = function()
            if Dropdown.Disabled then
                return
            end

            EnsurePool()
            MenuTable:Toggle()
        end

        table.insert(Dropdown.Connections, DisplayContainer.Activated:Connect(ToggleDropdown))
        table.insert(Dropdown.Connections, DisplayButton.Activated:Connect(ToggleDropdown))

        if SearchBox then
            table.insert(Dropdown.Connections, SearchBox:GetPropertyChangedSignal("Text"):Connect(Dropdown.BuildDropdownList))
        end

        local Defaults = (function()
            local Resolved = {}
            local Default = Info.Default
            if Default == nil then
                return Resolved
            end

            local IsDictionary = not IsSequentialArray(Dropdown.Values)
            local function ResolveOne(Candidate)
                if IsDictionary then
                    return Dropdown.Values[Candidate] ~= nil and Candidate or nil
                end

                for _, Existing in Dropdown.Values do
                    if Existing == Candidate then
                        return Existing
                    end
                end

                return nil
            end

            local DefaultType = typeof(Default)
            if DefaultType == "string" then
                local Value = ResolveOne(Default)
                if Value ~= nil then
                    table.insert(Resolved, Value)
                end

            elseif DefaultType == "table" then
                for _, Candidate in Default do
                    local Value = ResolveOne(Candidate)
                    if Value ~= nil then
                        table.insert(Resolved, Value)
                    end
                end

            elseif Dropdown.Values[Default] ~= nil and not IsDropdownDivider(Dropdown.Values[Default]) then
                table.insert(Resolved, IsDictionary and Default or Dropdown.Values[Default])
            end

            return Resolved
        end)()

        for _, SelectValue in Defaults do
            if Info.Multi then
                Dropdown.Value[SelectValue] = true
            else
                Dropdown.Value = SelectValue
                break
            end
        end

        if typeof(Dropdown.Tooltip) == "string" or typeof(Dropdown.DisabledTooltip) == "string" then
            Dropdown.TooltipTable = Library:AddTooltip(Dropdown.Tooltip, Dropdown.DisabledTooltip, DisplayContainer)
            Dropdown.TooltipTable.Disabled = Dropdown.Disabled
        end

        Dropdown:UpdateColors()
        Dropdown:Display()
        Dropdown:BuildDropdownList()
        QueueResize(Groupbox)

        Dropdown.Holder = Holder
        Dropdown.Label = Label
        Dropdown.Container = DisplayContainer

        Dropdown.AddSettings = BaseAddons.__index.AddSettings
        table.insert(Groupbox.Elements, Dropdown)

        Dropdown.Default = Defaults
        Dropdown.DefaultValues = Dropdown.Values

        Options[Idx] = Dropdown

        function Dropdown:Destroy()
            Dropdown.Destroyed = true

            StopDragSelect()

            if Dropdown.Connections then
                for _, Connection in Dropdown.Connections do
                    Connection:Disconnect()
                end
            end

            if Dropdown.Addons then
                for Index = #Dropdown.Addons, 1, -1 do
                    local Addon = table.remove(Dropdown.Addons, Index)
                    if Addon and Addon.Destroy then
                        Addon:Destroy()
                    end
                end
            end

            if Dropdown.TooltipTable then
                Dropdown.TooltipTable:Destroy()
            end

            if MenuTable then
                MenuTable:Destroy()
            end

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Dropdown)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            QueueResize(Groupbox)
            Options[Idx] = nil
        end

        return Dropdown
    end

    function Funcs:AddViewport(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.Viewport)

        local Groupbox = self
        local Container = Groupbox.Container

        local Dragging, Pinching = false, false
        local LastMousePos, LastPinchDist = nil, 0

        local ViewportObject = Info.Object
        if Info.Clone and typeof(Info.Object) == "Instance" then
            if Info.Object.Archivable then
                ViewportObject = ViewportObject:Clone()
            else
                Info.Object.Archivable = true
                ViewportObject = ViewportObject:Clone()
                Info.Object.Archivable = false
            end
        end

        local Viewport = {
            Connections = {},
            Destroyed = false,

            Object = ViewportObject :: PVInstance,
            Camera = if not Info.Camera then Instance.new("Camera") else Info.Camera,
            Interactive = Info.Interactive,
            AutoFocus = Info.AutoFocus,
            Visible = Info.Visible,
            Type = "Viewport",
        }

        assert(
            typeof(Viewport.Object) == "Instance" and (Viewport.Object:IsA("BasePart") or Viewport.Object:IsA("Model")),
            "Instance must be a BasePart or Model."
        )

        assert(
            typeof(Viewport.Camera) == "Instance" and Viewport.Camera:IsA("Camera"),
            "Camera must be a valid Camera instance."
        )

        local function GetModelSize(model)
            if model:IsA("BasePart") then
                return model.Size
            end

            return select(2, model:GetBoundingBox())
        end

        local function FocusCamera()
            local ModelSize = GetModelSize(Viewport.Object)
            local MaxExtent = math.max(ModelSize.X, ModelSize.Y, ModelSize.Z)
            local CameraDistance = MaxExtent * 2
            local ModelPosition = (Viewport.Object :: PVInstance):GetPivot().Position

            Viewport.Camera.CFrame = CFrame.new(ModelPosition + Vector3.new(0, MaxExtent / 2, CameraDistance), ModelPosition)
        end

        local function GetPivotPosition()
            return (Viewport.Object :: PVInstance):GetPivot().Position
        end

        local function OrbitCamera(Yaw: number, Pitch: number)
            local Position = GetPivotPosition()
            local Camera = Viewport.Camera

            local RotationY = CFrame.fromAxisAngle(Vector3.new(0, 1, 0), Yaw)
            Camera.CFrame = CFrame.new(Position) * RotationY * CFrame.new(-Position) * Camera.CFrame

            local RotationX = CFrame.fromAxisAngle(Camera.CFrame.RightVector, Pitch)
            local PitchedCFrame = CFrame.new(Position) * RotationX * CFrame.new(-Position) * Camera.CFrame

            if PitchedCFrame.UpVector.Y > 0.1 then
                Camera.CFrame = PitchedCFrame
            end
        end

        local function ZoomCamera(Amount: number)
            Viewport.Camera.CFrame += Viewport.Camera.CFrame.LookVector * Amount
        end

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, Info.Height),
            Visible = Viewport.Visible,
            Parent = Container,
        })

        local Box = New("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = "MainColor",
            BorderColor3 = "OutlineColor",
            BorderSizePixel = 1,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.fromScale(1, 1),
            Parent = Holder,
        })

        New("UIPadding", {
            PaddingBottom = UDim.new(0, 3),
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 8),
            PaddingTop = UDim.new(0, 4),
            Parent = Box,
        })

        local ViewportFrame = New("ViewportFrame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Parent = Box,
            CurrentCamera = Viewport.Camera,
            Active = Viewport.Interactive,
        })
        Viewport.ViewportFrame = ViewportFrame

        table.insert(Viewport.Connections, ViewportFrame.MouseEnter:Connect(function()
            if not Viewport.Interactive then
                return
            end

            for _, Side in Groupbox.Tab.Sides do
                Side.ScrollingEnabled = false
            end
        end))

        table.insert(Viewport.Connections, ViewportFrame.MouseLeave:Connect(function()
            if not Viewport.Interactive then
                return
            end

            for _, Side in Groupbox.Tab.Sides do
                Side.ScrollingEnabled = true
            end
        end))

        table.insert(Viewport.Connections, ViewportFrame.InputBegan:Connect(function(input)
            if not Viewport.Interactive then
                return
            end

            if input.UserInputType == Enum.UserInputType.MouseButton2 or (input.UserInputType == Enum.UserInputType.Touch and not Pinching) then
                Dragging = true
                LastMousePos = input.Position
            end
        end))

        table.insert(Viewport.Connections, UserInputService.InputEnded:Connect(function(input)
            if Library.Unloaded then
                return
            end

            if not Viewport.Interactive then
                return
            end

            if input.UserInputType == Enum.UserInputType.MouseButton2 or input.UserInputType == Enum.UserInputType.Touch then
                Dragging = false
            end
        end))

        table.insert(Viewport.Connections, UserInputService.InputChanged:Connect(function(input)
            if Library.Unloaded then
                return
            end

            if not Viewport.Interactive or not Dragging or Pinching then
                return
            end

            if
                input.UserInputType == Enum.UserInputType.MouseMovement
                or input.UserInputType == Enum.UserInputType.Touch
            then
                local MouseDelta = input.Position - LastMousePos
                LastMousePos = input.Position

                OrbitCamera(-MouseDelta.X * 0.01, -MouseDelta.Y * 0.01)
            end
        end))

        table.insert(Viewport.Connections, ViewportFrame.InputChanged:Connect(function(input)
            if not Viewport.Interactive then
                return
            end

            if input.UserInputType == Enum.UserInputType.MouseWheel then
                ZoomCamera(input.Position.Z * 2)
            end
        end))

        table.insert(Viewport.Connections, UserInputService.TouchPinch:Connect(function(touchPositions, _, _, state)
            if Library.Unloaded then
                return
            end

            if not Viewport.Interactive or not Library:MouseIsOverFrame(ViewportFrame, touchPositions[1]) then
                return
            end

            if state == Enum.UserInputState.Begin then
                Pinching = true
                Dragging = false
                LastPinchDist = (touchPositions[1] - touchPositions[2]).Magnitude
            elseif state == Enum.UserInputState.Change then
                local currentDist = (touchPositions[1] - touchPositions[2]).Magnitude
                local delta = (currentDist - LastPinchDist) * 0.1
                LastPinchDist = currentDist
                ZoomCamera(delta)
            elseif state == Enum.UserInputState.End or state == Enum.UserInputState.Cancel then
                Pinching = false
            end
        end))

        ;(Viewport.Object :: PVInstance).Parent = ViewportFrame
        if Viewport.AutoFocus then
            FocusCamera()
        end

        function Viewport:SetObject(Object: Instance, Clone: boolean?)
            assert(Object, "Object cannot be nil.")

            if Clone then
                Object = Object:Clone()
            end

            if Viewport.Object then
                Viewport.Object:Destroy()
            end

            Viewport.Object = Object
            ;(Viewport.Object :: PVInstance).Parent = ViewportFrame

            QueueResize(Groupbox)
        end

        function Viewport:SetHeight(Height: number)
            assert(Height > 0, "Height must be greater than 0.")

            Holder.Size = UDim2.new(1, 0, 0, Height)
            QueueResize(Groupbox)
        end

        function Viewport:Focus()
            if not Viewport.Object then
                return
            end

            FocusCamera()
        end

        function Viewport:SetCamera(Camera: Instance)
            assert(
                Camera and typeof(Camera) == "Instance" and Camera:IsA("Camera"),
                "Camera must be a valid Camera instance."
            )

            Viewport.Camera = Camera
            ViewportFrame.CurrentCamera = Camera
        end

        function Viewport:SetCameraCFrame(NewCFrame: CFrame)
            assert(typeof(NewCFrame) == "CFrame", "CFrame must be a valid CFrame.")

            Viewport.Camera.CFrame = NewCFrame
        end

        function Viewport:GetCameraCFrame(): CFrame
            return Viewport.Camera.CFrame
        end

        function Viewport:Rotate(Yaw: number, Pitch: number?)
            if not Viewport.Object then
                return
            end

            OrbitCamera(math.rad(Yaw or 0), math.rad(Pitch or 0))
        end

        function Viewport:Zoom(Amount: number)
            assert(typeof(Amount) == "number", "Amount must be a number.")

            ZoomCamera(Amount)
        end

        function Viewport:LookAt(Target: Vector3?)
            if not Target and not Viewport.Object then
                return
            end

            Viewport.Camera.CFrame = CFrame.lookAt(Viewport.Camera.CFrame.Position, Target or GetPivotPosition())
        end

        function Viewport:SetDistance(Distance: number)
            assert(typeof(Distance) == "number" and Distance > 0, "Distance must be greater than 0.")
            if not Viewport.Object then
                return
            end

            local Position = GetPivotPosition()
            local Offset = Viewport.Camera.CFrame.Position - Position
            local Direction = Offset.Magnitude > 0 and Offset.Unit or -Viewport.Camera.CFrame.LookVector

            Viewport.Camera.CFrame = CFrame.lookAt(Position + Direction * Distance, Position)
        end

        function Viewport:GetDistance(): number
            if not Viewport.Object then
                return 0
            end

            return (Viewport.Camera.CFrame.Position - GetPivotPosition()).Magnitude
        end

        function Viewport:SetFieldOfView(FieldOfView: number)
            assert(typeof(FieldOfView) == "number", "FieldOfView must be a number.")

            Viewport.Camera.FieldOfView = math.clamp(FieldOfView, 1, 120)
        end

        function Viewport:SetInteractive(Interactive: boolean)
            Viewport.Interactive = Interactive
            ViewportFrame.Active = Interactive
        end

        function Viewport:SetVisible(Visible: boolean)
            Viewport.Visible = Visible

            Holder.Visible = Viewport.Visible
            QueueResize(Groupbox)
        end

        QueueResize(Groupbox)

        Viewport.Holder = Holder
        table.insert(Groupbox.Elements, Viewport)

        Options[Idx] = Viewport

        function Viewport:Destroy()
            Viewport.Destroyed = true

            if Viewport.Connections then
                for _, Connection in Viewport.Connections do
                    Connection:Disconnect()
                end
            end

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Viewport)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            QueueResize(Groupbox)
            Options[Idx] = nil
        end

        return Viewport
    end

    function Funcs:AddPreviewer(Idx, Info)
        if self.Destroyed then
            return nil
        end

        if typeof(Idx) == "table" and Info == nil then
            Info = Idx
            Idx = nil
        end
        assert(typeof(Info) == "table", "Previewer info must be a table")

        local Config = table.clone(Info)
        Config.ControlParent = Config.ControlParent or self
        Config.Id = Config.Id or Idx

        local ActiveWindow = Library.Window
        assert(ActiveWindow and typeof(ActiveWindow.AddPreviewer) == "function", "Oxe Previewer requires an active window")
        return ActiveWindow:AddPreviewer(Config)
    end

    function Funcs:AddImage(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.Image)

        local Groupbox = self
        local Container = Groupbox.Container

        local Image = {
            Connections = {},
            Destroyed = false,

            Image = Info.Image,
            Color = Info.Color,
            RectOffset = Info.RectOffset,
            RectSize = Info.RectSize,
            Height = Info.Height,
            ScaleType = Info.ScaleType,
            Transparency = Info.Transparency,
            BackgroundTransparency = Info.BackgroundTransparency,

            Visible = Info.Visible,
            Type = "Image",
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, Info.Height),
            Visible = Image.Visible,
            Parent = Container,
        })

        local Box = New("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = "MainColor",
            BackgroundTransparency = Image.BackgroundTransparency,
            ClipsDescendants = true,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.fromScale(1, 1),
            Parent = Holder,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = Box,
            })
        )
        New("UIStroke", {
            Color = "OutlineColor",
            Parent = Box,
        })

        New("UIPadding", {
            PaddingBottom = UDim.new(0, 3),
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 8),
            PaddingTop = UDim.new(0, 4),
            Parent = Box,
        })

        local Icon = Library:GetCustomIcon(Image.Image)
        assert(Icon, "Image must be a valid Roblox asset or a valid URL or a valid lucide icon.")

        local ImageLabel = New("ImageLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            ImageTransparency = Image.Transparency,
            ImageColor3 = Image.Color,
            ScaleType = Image.ScaleType,
            Parent = Box,
        })
        FillInstance(ImageContent(Icon), ImageLabel)

        function Image:SetHeight(Height: number)
            assert(Height > 0, "Height must be greater than 0.")

            Image.Height = Height
            Holder.Size = UDim2.new(1, 0, 0, Height)
            QueueResize(Groupbox)
        end

        function Image:SetImage(NewImage: string)
            assert(typeof(NewImage) == "string", "Image must be a string.")

            local Icon = Library:GetCustomIcon(NewImage)
            assert(Icon, "Image must be a valid Roblox asset or a valid URL or a valid lucide icon.")

            Image.RectOffset = Icon.ImageRectOffset
            Image.RectSize = Icon.ImageRectSize

            FillInstance(ImageContent(Icon), ImageLabel)
            Image.Image = Icon.Url
        end

        function Image:SetColor(Color: Color3)
            assert(typeof(Color) == "Color3", "Color must be a Color3 value.")

            ImageLabel.ImageColor3 = Color
            Image.Color = Color
        end

        function Image:SetRectOffset(RectOffset: Vector2)
            assert(typeof(RectOffset) == "Vector2", "RectOffset must be a Vector2 value.")

            ImageLabel.ImageRectOffset = RectOffset
            Image.RectOffset = RectOffset
        end

        function Image:SetRectSize(RectSize: Vector2)
            assert(typeof(RectSize) == "Vector2", "RectSize must be a Vector2 value.")

            ImageLabel.ImageRectSize = RectSize
            Image.RectSize = RectSize
        end

        function Image:SetScaleType(ScaleType: Enum.ScaleType)
            assert(
                typeof(ScaleType) == "EnumItem" and ScaleType:IsA("ScaleType"),
                "ScaleType must be a valid Enum.ScaleType."
            )

            ImageLabel.ScaleType = ScaleType
            Image.ScaleType = ScaleType
        end

        function Image:SetTransparency(Transparency: number)
            assert(typeof(Transparency) == "number", "Transparency must be a number between 0 and 1.")
            assert(Transparency >= 0 and Transparency <= 1, "Transparency must be between 0 and 1.")

            ImageLabel.ImageTransparency = Transparency
            Image.Transparency = Transparency
        end

        function Image:SetVisible(Visible: boolean)
            Image.Visible = Visible

            Holder.Visible = Image.Visible
            QueueResize(Groupbox)
        end

        QueueResize(Groupbox)

        Image.Holder = Holder
        table.insert(Groupbox.Elements, Image)

        Options[Idx] = Image

        function Image:Destroy()
            Image.Destroyed = true

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Image)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            QueueResize(Groupbox)
            Options[Idx] = nil
        end

        return Image
    end

    function Funcs:AddVideo(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.Video)

        local Groupbox = self
        local Container = Groupbox.Container

        local Video = {
            Connections = {},
            Destroyed = false,

            Video = Info.Video,
            Looped = Info.Looped,
            Playing = Info.Playing,
            Volume = Info.Volume,
            Height = Info.Height,
            Visible = Info.Visible,

            Type = "Video",
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, Info.Height),
            Visible = Video.Visible,
            Parent = Container,
        })

        local Box = New("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = "MainColor",
            BorderColor3 = "OutlineColor",
            BorderSizePixel = 1,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.fromScale(1, 1),
            Parent = Holder,
        })

        New("UIPadding", {
            PaddingBottom = UDim.new(0, 3),
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 8),
            PaddingTop = UDim.new(0, 4),
            Parent = Box,
        })

        local VideoFrameInstance = New("VideoFrame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Video = Video.Video,
            Looped = Video.Looped,
            Volume = Video.Volume,
            Parent = Box,
        })

        VideoFrameInstance.Playing = Video.Playing

        function Video:SetHeight(Height: number)
            assert(Height > 0, "Height must be greater than 0.")

            Video.Height = Height
            Holder.Size = UDim2.new(1, 0, 0, Height)
            QueueResize(Groupbox)
        end

        function Video:SetVideo(NewVideo: string)
            assert(typeof(NewVideo) == "string", "Video must be a string.")

            VideoFrameInstance.Video = NewVideo
            Video.Video = NewVideo
        end

        function Video:SetLooped(Looped: boolean)
            assert(typeof(Looped) == "boolean", "Looped must be a boolean.")

            VideoFrameInstance.Looped = Looped
            Video.Looped = Looped
        end

        function Video:SetVolume(Volume: number)
            assert(typeof(Volume) == "number", "Volume must be a number between 0 and 10.")

            VideoFrameInstance.Volume = Volume
            Video.Volume = Volume
        end

        function Video:SetPlaying(Playing: boolean)
            assert(typeof(Playing) == "boolean", "Playing must be a boolean.")

            VideoFrameInstance.Playing = Playing
            Video.Playing = Playing
        end

        function Video:Play()
            VideoFrameInstance.Playing = true
            Video.Playing = true
        end

        function Video:Pause()
            VideoFrameInstance.Playing = false
            Video.Playing = false
        end

        function Video:SetVisible(Visible: boolean)
            Video.Visible = Visible

            Holder.Visible = Video.Visible
            QueueResize(Groupbox)
        end

        QueueResize(Groupbox)

        Video.Holder = Holder
        Video.VideoFrame = VideoFrameInstance
        table.insert(Groupbox.Elements, Video)

        Options[Idx] = Video

        function Video:Destroy()
            Video.Destroyed = true

            if Video.Connections then
                for _, Connection in Video.Connections do
                    Connection:Disconnect()
                end
            end

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Video)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            QueueResize(Groupbox)
            Options[Idx] = nil
        end

        return Video
    end

    function Funcs:AddUIPassthrough(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.UIPassthrough)

        local Groupbox = self
        local Container = Groupbox.Container

        assert(Info.Instance, "Instance must be provided.")
        assert(
            typeof(Info.Instance) == "Instance" and Info.Instance:IsA("GuiBase2d"),
            "Instance must inherit from GuiBase2d."
        )
        assert(typeof(Info.Height) == "number" and Info.Height > 0, "Height must be a number greater than 0.")

        local Passthrough = {
            Connections = {},
            Destroyed = false,

            Instance = Info.Instance,
            Height = Info.Height,
            Visible = Info.Visible,

            Type = "UIPassthrough",
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, Info.Height),
            Visible = Passthrough.Visible,
            Parent = Container,
        })

        Passthrough.Instance.Parent = Holder

        QueueResize(Groupbox)

        function Passthrough:SetHeight(Height: number)
            assert(typeof(Height) == "number" and Height > 0, "Height must be a number greater than 0.")

            Passthrough.Height = Height
            Holder.Size = UDim2.new(1, 0, 0, Height)
            QueueResize(Groupbox)
        end

        function Passthrough:SetInstance(Instance: Instance)
            assert(Instance, "Instance must be provided.")
            assert(
                typeof(Instance) == "Instance" and Instance:IsA("GuiBase2d"),
                "Instance must inherit from GuiBase2d."
            )

            if Passthrough.Instance then
                Passthrough.Instance.Parent = nil
            end

            Passthrough.Instance = Instance
            Passthrough.Instance.Parent = Holder
        end

        function Passthrough:SetVisible(Visible: boolean)
            Passthrough.Visible = Visible

            Holder.Visible = Passthrough.Visible
            QueueResize(Groupbox)
        end

        Passthrough.Holder = Holder
        table.insert(Groupbox.Elements, Passthrough)

        Options[Idx] = Passthrough

        function Passthrough:Destroy()
            Passthrough.Destroyed = true

            if Passthrough.Connections then
                for _, Connection in Passthrough.Connections do
                    Connection:Disconnect()
                end
            end

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Passthrough)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            QueueResize(Groupbox)
            Options[Idx] = nil
        end

        return Passthrough
    end

    function Funcs:AddDependencyBox()
        if self.Destroyed then return nil end

        local Groupbox = self
        local Container = Groupbox.Container

        local DepboxContainer
        local DepboxList

        do
            DepboxContainer = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Visible = false,
                Parent = Container,
            })

            DepboxList = New("UIListLayout", {
                Padding = UDim.new(0, 8),
                Parent = DepboxContainer,
            })
        end

        local Depbox = {
            Connections = {},
            Destroyed = false,

            Visible = false,
            Dependencies = {},

            Holder = DepboxContainer,
            Container = DepboxContainer,

            Elements = {},
            DependencyBoxes = {}
        }

        function Depbox:Resize()
            DepboxContainer.Size = UDim2.new(1, 0, 0, DepboxList.AbsoluteContentSize.Y / Library.DPIScale)
            QueueResize(Groupbox)
        end

        function Depbox:Update(CancelSearch)
            for _, Dependency in Depbox.Dependencies do
                local Element = Dependency[1]
                local Value = Dependency[2]

                if Element.Disabled then
                    DepboxContainer.Visible = false
                    Depbox.Visible = false
                    return
                end

                if Element.Type == "Toggle" and Element.Value ~= Value then
                    DepboxContainer.Visible = false
                    Depbox.Visible = false
                    return
                elseif Element.Type == "Dropdown" then
                    if typeof(Element.Value) == "table" then
                        if not Element.Value[Value] then
                            DepboxContainer.Visible = false
                            Depbox.Visible = false
                            return
                        end
                    else
                        if Element.Value ~= Value then
                            DepboxContainer.Visible = false
                            Depbox.Visible = false
                            return
                        end
                    end
                end
            end

            Depbox.Visible = true
            DepboxContainer.Visible = true
            if not Library.Searching then
                QueueResize(Depbox)
            elseif not CancelSearch then
                QueueSearchUpdate()
            end
        end

        table.insert(Depbox.Connections, DepboxList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            if not Depbox.Visible then
                return
            end

            QueueResize(Depbox)
        end))

        function Depbox:SetupDependencies(Dependencies)
            for _, Dependency in Dependencies do
                assert(typeof(Dependency) == "table", "Dependency should be a table.")
                assert(Dependency[1] ~= nil, "Dependency is missing element.")
                assert(Dependency[2] ~= nil, "Dependency is missing expected value.")
            end

            Depbox.Dependencies = Dependencies
            Depbox:Update()
        end

        table.insert(Depbox.Connections, DepboxContainer:GetPropertyChangedSignal("Visible"):Connect(function()
            QueueResize(Depbox)
        end))

        setmetatable(Depbox, BaseGroupbox)

        table.insert(Groupbox.DependencyBoxes, Depbox)
        table.insert(Library.DependencyBoxes, Depbox)

        function Depbox:Destroy()
            Depbox.Destroyed = true

            if Depbox.Connections then
                for _, Connection in Depbox.Connections do
                    Connection:Disconnect()
                end
            end

            for Index = #Depbox.Elements, 1, -1 do
                local Element = Depbox.Elements[Index]
                if Element and Element.Destroy then
                    pcall(Element.Destroy, Element)
                end
            end
            table.clear(Depbox.Elements)

            for Index = #Depbox.DependencyBoxes, 1, -1 do
                local SubDepbox = Depbox.DependencyBoxes[Index]
                if SubDepbox and SubDepbox.Destroy then
                    pcall(SubDepbox.Destroy, SubDepbox)
                end
            end
            table.clear(Depbox.DependencyBoxes)

            if DepboxContainer then
                DepboxContainer:Destroy()
            end

            local ElemIdx = table.find(Groupbox.DependencyBoxes, Depbox)
            if ElemIdx then
                table.remove(Groupbox.DependencyBoxes, ElemIdx)
            end

            local LibIdx = table.find(Library.DependencyBoxes, Depbox)
            if LibIdx then
                table.remove(Library.DependencyBoxes, LibIdx)
            end
        end

        return Depbox
    end

    function Funcs:AddDependencyGroupbox()
        if self.Destroyed then return nil end

        local Groupbox = self
        local Tab = Groupbox.Tab
        local BoxHolder = Groupbox.BoxHolder

        local DepGroupboxContainer
        local DepGroupboxList

        do
            DepGroupboxContainer = New("Frame", {
                BackgroundColor3 = "BackgroundColor",
                Size = UDim2.fromScale(1, 0),
                Visible = false,
                Parent = BoxHolder,
            })
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius),
                    Parent = DepGroupboxContainer,
                })
            )
            Library:AddOutline(DepGroupboxContainer)

            DepGroupboxList = New("UIListLayout", {
                Padding = UDim.new(0, 8),
                Parent = DepGroupboxContainer,
            })
            New("UIPadding", {
                PaddingBottom = UDim.new(0, 7),
                PaddingLeft = UDim.new(0, 7),
                PaddingRight = UDim.new(0, 7),
                PaddingTop = UDim.new(0, 7),
                Parent = DepGroupboxContainer,
            })
        end

        local DepGroupbox = {
            Connections = {},
            Destroyed = false,

            Visible = false,
            Dependencies = {},

            BoxHolder = BoxHolder,
            Holder = DepGroupboxContainer,
            Container = DepGroupboxContainer,

            Tab = Tab,
            Elements = {},
            DependencyBoxes = {},
        }

        function DepGroupbox:Resize()
            DepGroupboxContainer.Size = UDim2.new(1, 0, 0, (DepGroupboxList.AbsoluteContentSize.Y / Library.DPIScale) + 18)
            if Groupbox.RefreshBoxHolderLayout then
                Groupbox.RefreshBoxHolderLayout()
            end
        end

        function DepGroupbox:Update(CancelSearch)
            for _, Dependency in DepGroupbox.Dependencies do
                local Element = Dependency[1]
                local Value = Dependency[2]

                if Element.Disabled then
                    DepGroupboxContainer.Visible = false
                    DepGroupbox.Visible = false
                    return
                end

                if Element.Type == "Toggle" and Element.Value ~= Value then
                    DepGroupboxContainer.Visible = false
                    DepGroupbox.Visible = false
                    return
                elseif Element.Type == "Dropdown" then
                    if typeof(Element.Value) == "table" then
                        if not Element.Value[Value] then
                            DepGroupboxContainer.Visible = false
                            DepGroupbox.Visible = false
                            return
                        end
                    else
                        if Element.Value ~= Value then
                            DepGroupboxContainer.Visible = false
                            DepGroupbox.Visible = false
                            return
                        end
                    end
                end
            end

            DepGroupbox.Visible = true
            if not Library.Searching then
                DepGroupboxContainer.Visible = true
                DepGroupbox:Resize()
            elseif not CancelSearch then
                QueueSearchUpdate()
            end
        end

        function DepGroupbox:SetupDependencies(Dependencies)
            for _, Dependency in Dependencies do
                assert(typeof(Dependency) == "table", "Dependency should be a table.")
                assert(Dependency[1] ~= nil, "Dependency is missing element.")
                assert(Dependency[2] ~= nil, "Dependency is missing expected value.")
            end

            DepGroupbox.Dependencies = Dependencies
            DepGroupbox:Update()
        end

        setmetatable(DepGroupbox, BaseGroupbox)

        table.insert(Tab.DependencyGroupboxes, DepGroupbox)
        table.insert(Library.DependencyBoxes, DepGroupbox :: any)

        function DepGroupbox:Destroy()
            DepGroupbox.Destroyed = true

            if DepGroupbox.Connections then
                for _, Connection in DepGroupbox.Connections do
                    Connection:Disconnect()
                end
            end

            for Index = #DepGroupbox.Elements, 1, -1 do
                local Element = DepGroupbox.Elements[Index]
                if Element and Element.Destroy then
                    pcall(Element.Destroy, Element)
                end
            end
            table.clear(DepGroupbox.Elements)

            for Index = #DepGroupbox.DependencyBoxes, 1, -1 do
                local SubDepbox = DepGroupbox.DependencyBoxes[Index]
                if SubDepbox and SubDepbox.Destroy then
                    pcall(SubDepbox.Destroy, SubDepbox)
                end
            end
            table.clear(DepGroupbox.DependencyBoxes)

            if DepGroupboxContainer then
                DepGroupboxContainer:Destroy()
            end

            local ElemIdx = table.find(Tab.DependencyGroupboxes, DepGroupbox)
            if ElemIdx then
                table.remove(Tab.DependencyGroupboxes, ElemIdx)
            end

            local LibIdx = table.find(Library.DependencyBoxes, DepGroupbox)
            if LibIdx then
                table.remove(Library.DependencyBoxes, LibIdx)
            end
        end

        return DepGroupbox
    end

    BaseGroupbox.__index = Funcs
    BaseGroupbox.__namecall = function(_, Key, ...)
        return Funcs[Key](...)
    end
end

function Library:SetFont(FontFace)
    if typeof(FontFace) == "EnumItem" then
        FontFace = Font.fromEnum(FontFace :: any)
    end

    Library.Scheme.Font = FontFace
    Library:UpdateColorsUsingRegistry()

    for _, Label in Labels do
        if Label.DoesWrap then
            Label:Display()
            Label.Parent:Resize()
        end
    end

    if Library.Window and Library.Window.RefreshTitleSize then
        Library.Window:RefreshTitleSize()
    end
end

function Library:SetBackgroundImage(Image: string | number)
    assert(typeof(Image) == "string" or typeof(Image) == "number", "Expected string/number got " .. typeof(Image))

    Library.Scheme.BackgroundImage = Image
    if Library.Window then
        Library.Window:SetBackgroundImage(Image)
    end

    Library:UpdateColorsUsingRegistry()
end

local function GetNotifySide(): (boolean, boolean)
    local Side = tostring(Library.NotifySide):lower()
    return Side:find("left") ~= nil, Side:find("bottom") ~= nil
end

function Library:UpdateNotificationPositions(Snap: boolean?)
    local IsLeft, IsBottom = GetNotifySide()
    local XScale, YScale, YSign = IsLeft and 0 or 1, IsBottom and 1 or 0, IsBottom and -1 or 1
    local RunningY = 0

    for _, FakeBackground in NotifyOrder do
        local Data = Library.Notifications[FakeBackground]
        if not (Data and FakeBackground.Parent) then continue end

        local Target = UDim2.new(XScale, 0, YScale, RunningY * YSign)
        if Snap or not Data.PositionInitialized then
            FakeBackground.Position = Target
            Data.PositionInitialized = true

        elseif FakeBackground.Position ~= Target then
            TweenService:Create(FakeBackground, Library.NotifyTweenInfo, {
                Position = Target,
            }):Play()
        end

        RunningY = RunningY + FakeBackground.AbsoluteSize.Y / Library.DPIScale + 8
    end
end

function Library:SetNotifySide(Side: "Left" | "Right" | "TopLeft" | "TopRight" | "BottomLeft" | "BottomRight" | string)
    Library.NotifySide = Side

    local IsLeft, IsBottom = GetNotifySide()
    local Anchor = Vector2.new(IsLeft and 0 or 1, IsBottom and 1 or 0)
    NotificationArea.AnchorPoint = Anchor
    NotificationArea.Position = UDim2.new(Anchor.X, IsLeft and 6 or -6, Anchor.Y, IsBottom and -6 or 6)

    for FakeBackground in Library.Notifications do
        if not (FakeBackground and FakeBackground.Parent) then continue end
        FakeBackground.AnchorPoint = Anchor
    end

    if Library.UpdateNotificationPositions then
        Library:UpdateNotificationPositions(true)
    end
end

function Library:Notify(...)
    local Info = select(1, ...)
    local Data
    if typeof(Info) == "table" then
        Data = table.clone(Info)
        Data.Title = tostring(Info.Title or "Notification")
        Data.Description = Info.Description and tostring(Info.Description) or nil
        Data.Time = Info.Time or 5
        Data.Callback = typeof(Info.Callback) == "function" and Info.Callback or nil
    else
        Data = {
            Title = "Notification",
            Description = tostring(Info),
            Time = select(2, ...) or 5,
            SoundId = select(3, ...),
            Volume = select(4, ...),
        }
    end
    Data.Destroyed = false

    local HEAD, WIDTH = 30, 270
    local Motion = TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    local IsLeft, IsBottom = GetNotifySide()
    local Offscreen = UDim2.fromScale(IsLeft and -1.1 or 1.1, 0)

    local FakeBackground = New("Frame", {
        AnchorPoint = Vector2.new(IsLeft and 0 or 1, IsBottom and 1 or 0),
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(WIDTH, HEAD),
        Parent = NotificationArea,
    })
    local Holder = New("Frame", {
        BackgroundColor3 = "BackgroundColor",
        ClipsDescendants = true,
        Position = Offscreen,
        Size = UDim2.fromScale(1, 1),
        ZIndex = 5,
        Parent = FakeBackground,
    })
    New("UICorner", { CornerRadius = UDim.new(0, 3), Parent = Holder })
    local Stroke = New("UIStroke", { Color = "OutlineColor", Parent = Holder })

    local ParsedIcon = (Data.Icon or Data.BigIcon) and Library:GetCustomIcon(Data.BigIcon or Data.Icon)
    ParsedIcon = ParsedIcon or Library:GetIcon("bell") or Library:GetIcon("info")
    if ParsedIcon then
        Library:CreateIcon(ParsedIcon, {
            AnchorPoint = Vector2.new(0.5, 0.5),
            ImageColor3 = Data.IconColor or "AccentColor",
            Position = UDim2.fromOffset(15, HEAD / 2),
            Size = UDim2.fromOffset(14, 14),
            Parent = Holder,
        })
    end

    local Title = New("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(28, 0),
        Size = UDim2.new(1, -54, 0, HEAD),
        Text = Data.Title,
        TextColor3 = Data.TitleColor or "FontColor",
        TextSize = 14,
        TextTruncate = Enum.TextTruncate.AtEnd,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = Holder,
    })
    local Divider = New("Frame", {
        BackgroundColor3 = "OutlineColor",
        Position = UDim2.fromOffset(0, HEAD),
        Size = UDim2.new(1, 0, 0, 1),
        Visible = Data.Description ~= nil,
        Parent = Holder,
    })
    local Desc = New("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(10, HEAD + 8),
        Size = UDim2.new(1, -20, 0, 0),
        Text = Data.Description or "",
        TextColor3 = Data.DescriptionColor or "FontColor",
        TextSize = 13,
        TextTransparency = 1,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
        Parent = Holder,
    })
    local Track = New("Frame", {
        AnchorPoint = Vector2.new(0, 1),
        BackgroundTransparency = 1,
        Position = UDim2.fromScale(0, 1),
        Size = UDim2.new(1, 0, 0, 2),
        Parent = Holder,
    })
    local TimerFill = New("Frame", {
        BackgroundColor3 = "AccentColor",
        Size = UDim2.fromScale(typeof(Data.Time) == "Instance" and 0 or 1, 1),
        Visible = not Data.Persist or typeof(Data.Steps) == "number",
        Parent = Track,
    })

    local Open = false
    local TimerTween, DeleteConnection
    local DeletedInstance = false

    local function FullHeight()
        if not Data.Description then
            return HEAD
        end
        local _, Y = Library:GetTextBounds(Desc.Text, Desc.FontFace, Desc.TextSize, WIDTH - 20)
        Desc.Size = UDim2.new(1, -20, 0, Y)
        return HEAD + Y + 18
    end

    function Data:Resize()
        if Data.Destroyed then
            return
        end
        local Height = FullHeight()
        TweenService:Create(FakeBackground, Motion, {
            Size = UDim2.fromOffset(WIDTH, Open and Height or HEAD),
        }):Play()
    end

    function Data:ChangeTitle(Text)
        Data.Title = tostring(Text)
        Title.Text = Data.Title
    end

    function Data:ChangeDescription(Text)
        Data.Description = tostring(Text)
        Desc.Text = Data.Description
        Divider.Visible = true
        TweenService:Create(Desc, Motion, { TextTransparency = 0.3 }):Play()
        Data:Resize()
    end

    function Data:ChangeStep(NewStep)
        if Data.Steps then
            TimerFill.Size = UDim2.fromScale(math.clamp(NewStep or 0, 0, Data.Steps) / Data.Steps, 1)
        end
    end

    function Data:Destroy(Reason)
        if Data.Destroyed then
            return
        end
        Data.Destroyed = true
        if Data.Callback then
            pcall(Data.Callback, Reason or "script")
        end
        if DeleteConnection then
            DeleteConnection:Disconnect()
        end
        if typeof(Data.Time) == "Instance" then
            pcall(Data.Time.Destroy, Data.Time)
        end
        if TimerTween then
            TimerTween:Cancel()
        end

        -- fold back into a bar, then leave
        TweenService:Create(Desc, TweenInfo.new(0.1), { TextTransparency = 1 }):Play()
        TweenService:Create(FakeBackground, Motion, { Size = UDim2.fromOffset(WIDTH, HEAD) }):Play()
        task.delay(0.18, function()
            TweenService:Create(Holder, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {
                Position = Offscreen,
            }):Play()
            task.wait(0.22)
            local Index = table.find(NotifyOrder, FakeBackground)
            if Index then
                table.remove(NotifyOrder, Index)
            end
            Library.Notifications[FakeBackground] = nil
            FakeBackground:Destroy()
            Library:UpdateNotificationPositions()
        end)
    end

    if Data.Closable then
        local Close = New("TextButton", {
            AnchorPoint = Vector2.new(1, 0),
            BackgroundTransparency = 1,
            Position = UDim2.new(1, -4, 0, 4),
            Size = UDim2.fromOffset(22, 22),
            Text = "×",
            TextSize = 18,
            TextTransparency = 0.5,
            Parent = Holder,
        })
        Close.MouseEnter:Connect(function() Close.TextTransparency = 0 end)
        Close.MouseLeave:Connect(function() Close.TextTransparency = 0.5 end)
        Close.Activated:Connect(function() Data:Destroy("user") end)
    end

    Holder.MouseEnter:Connect(function()
        if Data.Destroyed then
            return
        end
        if TimerTween then
            TimerTween:Pause()
        end
        TweenService:Create(Stroke, Motion, { Color = Library.Scheme.AccentColor }):Play()
    end)
    Holder.MouseLeave:Connect(function()
        if Data.Destroyed then
            return
        end
        if TimerTween then
            TimerTween:Play()
        end
        TweenService:Create(Stroke, Motion, { Color = Library.Scheme.OutlineColor }):Play()
    end)

    if typeof(Data.Time) == "Instance" then
        DeleteConnection = Data.Time.Destroying:Connect(function()
            DeletedInstance = true
        end)
    end

    if Data.SoundId then
        local SoundId = Data.SoundId
        if typeof(SoundId) == "number" then
            SoundId = string.format("rbxassetid://%d", SoundId)
        end
        New("Sound", {
            SoundId = SoundId,
            Volume = tonumber(Data.Volume) or 3,
            PlayOnRemove = true,
            Parent = SoundService,
        }):Destroy()
    end

    Data.Holder = Holder
    table.insert(NotifyOrder, FakeBackground)
    Library.Notifications[FakeBackground] = Data
    -- keep the stack moving with each toast as it unfolds
    FakeBackground:GetPropertyChangedSignal("Size"):Connect(function()
        Library:UpdateNotificationPositions(true)
    end)
    Library:UpdateNotificationPositions(true)

    TweenService:Create(Holder, Motion, { Position = UDim2.fromScale(0, 0) }):Play()
    if Square then
        Square.Rotation = -90
        TweenService:Create(Square, TweenInfo.new(0.5, Enum.EasingStyle.Quint), { Rotation = 45 }):Play()
    end

    task.spawn(function()
        task.wait(0.2)
        if Data.Destroyed then
            return
        end
        Open = true
        Data:Resize()
        TweenService:Create(Desc, Motion, { TextTransparency = 0.3 }):Play()

        if typeof(Data.Time) == "Instance" then
            repeat
                task.wait()
            until DeletedInstance or Data.Destroyed
        elseif Data.Persist then
            return
        else
            TimerTween = TweenService:Create(TimerFill, TweenInfo.new(Data.Time, Enum.EasingStyle.Linear), {
                Size = UDim2.fromScale(0, 1),
            })
            TimerTween:Play()
            TimerTween.Completed:Wait()
        end
        Data:Destroy("timer")
    end)

    return Data
end

function Library:CreateWindow(WindowInfo)
    WindowInfo = Library:Validate(WindowInfo, Templates.Window)
    local ViewportSize: Vector2 = workspace.CurrentCamera.ViewportSize
    if RunService:IsStudio() and ViewportSize.X <= 5 and ViewportSize.Y <= 5 then
        repeat
            ViewportSize = workspace.CurrentCamera.ViewportSize
            task.wait()
        until ViewportSize.X > 5 and ViewportSize.Y > 5
    end

    local MaxX = ViewportSize.X - 64
    local MaxY = ViewportSize.Y - 64

    Library.OriginalMinSize =
        Vector2.new(math.min(Library.OriginalMinSize.X, MaxX), math.min(Library.OriginalMinSize.Y, MaxY))
    Library.MinSize = Vector2.new(math.min(WindowInfo.MinContainerWidth, MaxX), Library.OriginalMinSize.Y)

    WindowInfo.Size = UDim2.fromOffset(
        math.clamp(WindowInfo.Size.X.Offset, Library.MinSize.X, MaxX),
        math.clamp(WindowInfo.Size.Y.Offset, Library.MinSize.Y, MaxY)
    )
    if typeof(WindowInfo.Font) == "EnumItem" then
        WindowInfo.Font = Font.fromEnum(WindowInfo.Font :: any)
    end
    WindowInfo.CornerRadius = math.min(WindowInfo.CornerRadius, 20)

    local TabButtonsStyle = WindowInfo.TabButtonsStyle

    --// Old Naming \\--
    if WindowInfo.Compact ~= nil then
        WindowInfo.SidebarCompacted = WindowInfo.Compact
    end
    if WindowInfo.SidebarMinWidth ~= nil then
        WindowInfo.MinSidebarWidth = WindowInfo.SidebarMinWidth
    end
    WindowInfo.MinSidebarWidth = math.max(64 + TabButtonsStyle.Padding * 2, WindowInfo.MinSidebarWidth)
    WindowInfo.SidebarCompactWidth = math.max(40 + TabButtonsStyle.Padding * 2, WindowInfo.SidebarCompactWidth)
    WindowInfo.SidebarCollapseThreshold = math.clamp(WindowInfo.SidebarCollapseThreshold, 0.1, 0.9)
    WindowInfo.CompactWidthActivation = math.max(40 + TabButtonsStyle.Padding * 2, WindowInfo.CompactWidthActivation)
    WindowInfo.SnapDistance = math.max(0, WindowInfo.SnapDistance)
    WindowInfo.SnapMargin = math.max(0, WindowInfo.SnapMargin)

    Library.CornerRadius = WindowInfo.CornerRadius
    Library:SetNotifySide(WindowInfo.NotifySide)
    Library.ShowCustomCursor = false
    Library.Scheme.Font = WindowInfo.Font
    Library.ToggleKeybind = WindowInfo.ToggleKeybind
    Library.GlobalSearch = WindowInfo.GlobalSearch

    Library.Animations = WindowInfo.Animations
    Library.TabTransitionInfo = TweenInfo.new(
        math.clamp(WindowInfo.TabTransitionTime or 0.16, 0.12, 0.5),
        Enum.EasingStyle.Quad,
        Enum.EasingDirection.Out
    )
    Library.TabTransitionMaxOffset = math.clamp(tonumber(WindowInfo.TabTransitionMaxOffset) or 20, 0, 36)
    Library.TabTransitionMinScale = math.clamp(tonumber(WindowInfo.TabTransitionMinScale) or 0.985, 0.94, 1)
    Library.TabSwipeOffset = math.clamp(tonumber(WindowInfo.TabSwipeOffset) or 14, 0, Library.TabTransitionMaxOffset)
    Library.TabSwipeFrom = WindowInfo.TabSwipeFrom or "bottom"

    local IsDefaultSearchbarSize = WindowInfo.SearchbarSize == UDim2.fromScale(1, 1)
    local MainFrame
    local MainFrameScale
    local OxeMascot
    local UpdateOxeMascot
    local MobileReopenButton
    local AnimateReopenButton
    local MobileToggleButton
    local MobileLockButton
    local DividerLine
    local TitleHolder
    local WindowTitle
    local WindowIcon
    local RightWrapper
    local SearchBox
    local CurrentTabInfo
    local CurrentTabLabel
    local CurrentTabDescription
    local ResizeButton
    local Tabs
    local Container
    local BackgroundImage
    local HasBackgroundImage = false
    local BottomBackground
    local BottomBackgroundCorner
    local FooterLabel
    local TopBar
    local WindowSnapConfig = {
        Enabled = WindowInfo.Snapping,
        Distance = WindowInfo.SnapDistance,
        Margin = WindowInfo.SnapMargin,
        AvoidCoreGui = WindowInfo.SnapAvoidCoreGui,
    }

    local InitialLeftWidth = math.ceil(WindowInfo.Size.X.Offset * 0.3)
    local IsCompact = WindowInfo.SidebarCompacted
    local LastExpandedWidth = InitialLeftWidth
    local RefreshWindowTitleSize

    do
        local KeybindFrame, KeybindContainer, _, KeybindDivider, KeybindLabelPadding = Library:AddDraggableMenu("Keybinds")
        KeybindFrame.AnchorPoint = Vector2.new(0, 0.5)
        KeybindFrame.Position = UDim2.new(0, 6, 0.5, 0)
        KeybindFrame.Visible = false
        KeybindLabelPadding.PaddingRight = UDim.new(0, 34)

        local HeaderButtons = New("Frame", {
            AnchorPoint = Vector2.new(1, 0.5),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            Position = UDim2.new(1, -8, 0, 17),
            Size = UDim2.fromOffset(0, 22),
            ZIndex = 2,
            Parent = KeybindFrame,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Right,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 4),
            Parent = HeaderButtons,
        })

        local SettingsButton = Library:CreateIcon(SettingsIcon, {
            ImageColor3 = "FontColor",
            LayoutOrder = 1,
            Size = UDim2.fromOffset(18, 18),
            Visible = false,
            ZIndex = 2,
            Parent = HeaderButtons,
        }, true)

        local CollapseButton = Library:CreateIcon(ArrowIcon, {
            ImageColor3 = "FontColor",
            LayoutOrder = 2,
            Rotation = 180,
            Size = UDim2.fromOffset(18, 18),
            ZIndex = 2,
            Parent = HeaderButtons,
        }, true)

        local SettingsFrame, SettingsContainer, _, _, SettingsLabelPadding = Library:AddDraggableMenu("Visible Keybinds")
        SettingsFrame.Visible = false
        SettingsLabelPadding.PaddingRight = UDim.new(0, 34)

        local CloseSettingsButton = Library:CreateIcon(CloseIcon, {
            AnchorPoint = Vector2.new(1, 0.5),
            ImageColor3 = "FontColor",
            Position = UDim2.new(1, -8, 0, 17),
            Size = UDim2.fromOffset(18, 18),
            ZIndex = 2,
            Parent = SettingsFrame,
        }, true)

        local KeybindMenu = {
            VisibilityControl = false,
            Collapsed = false,
            SettingsOpen = false,
            Frame = KeybindFrame,
            Container = KeybindContainer,
            SettingsFrame = SettingsFrame,
            SettingsContainer = SettingsContainer,
        }

        function KeybindMenu:RefreshSettings()
            for _, Child in SettingsContainer:GetChildren() do
                if Child:IsA("GuiObject") and not Child:IsA("UIListLayout") and not Child:IsA("UIPadding") then
                    Child:Destroy()
                end
            end

            for Idx, Option in Options do
                if Option.Type ~= "KeyPicker" or Option.NoUI == true then
                    continue
                end

                local Holder = New("TextButton", {
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 16),
                    Text = "",
                    Parent = SettingsContainer,
                })

                local Visible = Option.MenuVisible ~= false
                New("TextLabel", {
                    AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundTransparency = 1,
                    Position = UDim2.fromOffset(21, 0),
                    Size = UDim2.fromScale(0, 1),
                    Text = ("[%s] %s (%s)"):format(
                        Option.DisplayValue or Option.Value or "None",
                        Option.Text or tostring(Idx),
                        Option.Mode or "Toggle"
                    ),
                    TextSize = 14,
                    TextTransparency = Visible and 0 or 0.5,
                    Parent = Holder,
                })

                local Checkbox = New("Frame", {
                    AnchorPoint = Vector2.new(0, 0.5),
                    BackgroundColor3 = "MainColor",
                    Position = UDim2.fromScale(0, 0.5),
                    Size = UDim2.fromOffset(14, 14),
                    Parent = Holder,
                })
                table.insert(
                    Library.Corners,
                    New("UICorner", {
                        CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                        Parent = Checkbox,
                    })
                )
                New("UIStroke", {
                    Color = "OutlineColor",
                    Parent = Checkbox,
                })

                Library:CreateIcon(CheckIcon, {
                    ImageColor3 = "FontColor",
                    ImageTransparency = Visible and 0 or 1,
                    Position = UDim2.fromOffset(2, 2),
                    Size = UDim2.new(1, -4, 1, -4),
                    Parent = Checkbox,
                })

                Holder.Activated:Connect(function()
                    local Picker = Options[Idx]
                    if not (Picker and Picker.Type == "KeyPicker" and Picker.SetMenuVisibility) then
                        return
                    end

                    Picker:SetMenuVisibility(Picker.MenuVisible == false)
                end)
            end
        end

        function KeybindMenu:SetCollapsed(Collapsed: boolean)
            Collapsed = Collapsed == true
            KeybindMenu.Collapsed = Collapsed

            KeybindContainer.Visible = not Collapsed
            KeybindDivider.Visible = not Collapsed

            if Collapsed then
                local Width = math.max(160, KeybindFrame.AbsoluteSize.X / Library.DPIScale)
                KeybindFrame.AutomaticSize = Enum.AutomaticSize.None
                KeybindFrame.Size = UDim2.fromOffset(Width, 34)
                CollapseButton.Rotation = 0
            else
                KeybindFrame.AutomaticSize = Enum.AutomaticSize.XY
                KeybindFrame.Size = UDim2.fromOffset(0, 0)
                CollapseButton.Rotation = 180
            end
        end

        function KeybindMenu:ToggleCollapsed()
            KeybindMenu:SetCollapsed(not KeybindMenu.Collapsed)
        end

        function KeybindMenu:SetSettingsOpen(Open: boolean)
            Open = Open == true
            if Open and not KeybindMenu.VisibilityControl then
                return
            end

            KeybindMenu.SettingsOpen = Open
            SettingsFrame.Visible = Open

            if Open then
                KeybindMenu:RefreshSettings()

                local Bounds = Floats.AbsoluteSize
                local Pos = KeybindFrame.AbsolutePosition - Floats.AbsolutePosition
                local Size = KeybindFrame.AbsoluteSize
                local SettingsSize = SettingsFrame.AbsoluteSize

                local X = Pos.X + Size.X + 8
                if X + SettingsSize.X > Bounds.X then
                    X = Pos.X - SettingsSize.X - 8
                end

                SettingsFrame.Position = UDim2.fromOffset(
                    math.clamp(X, 0, math.max(0, Bounds.X - SettingsSize.X)),
                    math.clamp(Pos.Y, 0, math.max(0, Bounds.Y - SettingsSize.Y))
                )
            end
        end

        function KeybindMenu:ToggleSettings()
            KeybindMenu:SetSettingsOpen(not KeybindMenu.SettingsOpen)
        end

        function KeybindMenu:SetVisibilityControl(Enabled: boolean)
            Enabled = Enabled == true
            KeybindMenu.VisibilityControl = Enabled
            SettingsButton.Visible = Enabled
            KeybindLabelPadding.PaddingRight = UDim.new(0, Enabled and 56 or 34)

            if not Enabled then
                KeybindMenu:SetSettingsOpen(false)
            end
        end

        function KeybindMenu:Destroy()
            local DraggableIndex = table.find(Library.DraggableElements, SettingsFrame)
            if DraggableIndex then
                table.remove(Library.DraggableElements, DraggableIndex)
            end

            SettingsFrame:Destroy()
            KeybindMenu.SettingsFrame = nil
            KeybindMenu.SettingsContainer = nil
            KeybindMenu.SettingsOpen = false
            Library.KeybindMenu = nil
        end

        SettingsButton.Activated:Connect(function()
            KeybindMenu:ToggleSettings()
        end)
        CollapseButton.Activated:Connect(function()
            KeybindMenu:ToggleCollapsed()
        end)
        CloseSettingsButton.Activated:Connect(function()
            KeybindMenu:SetSettingsOpen(false)
        end)

        Library.KeybindFrame = KeybindFrame
        Library.KeybindContainer = KeybindContainer
        Library.KeybindMenu = KeybindMenu

        MainFrame = New("TextButton", {
            BackgroundColor3 = function()
                return Library:GetBetterColor(Library.Scheme.BackgroundColor, -1)
            end,
            Name = "Main",
            Text = "",
            Position = WindowInfo.Position,
            Size = WindowInfo.Size,
            Visible = false,
            Parent = ScreenGui,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                Parent = MainFrame,
            })
        )
        MainFrameScale = New("UIScale", {
            Parent = MainFrame,
        })
        table.insert(Library.Scales, MainFrameScale)
        Library:AddOutline(MainFrame)
        local TopAccent = New("Frame", {
            BackgroundColor3 = "AccentColor",
            Position = UDim2.fromOffset(6, 0),
            Size = UDim2.new(1, -12, 0, 1),
            ZIndex = 5,
            Parent = MainFrame,
        })
        New("UIGradient", {
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 1),
                NumberSequenceKeypoint.new(0.5, 0),
                NumberSequenceKeypoint.new(1, 1),
            }),
            Parent = TopAccent,
        })

        local MascotSource = WindowInfo.MascotImage or OxeMascotAsset
        local MascotIcon = WindowInfo.ShowMascot ~= false and MascotSource and Library:GetCustomIcon(MascotSource) or nil
        if WindowInfo.ShowMascot ~= false then
            OxeMascot = New("ImageLabel", {
                AnchorPoint = Vector2.new(0.5, 1),
                BackgroundTransparency = 1,
                Image = MascotIcon and MascotIcon.Url or "",
                ImageRectOffset = MascotIcon and MascotIcon.ImageRectOffset or Vector2.zero,
                ImageRectSize = MascotIcon and MascotIcon.ImageRectSize or Vector2.zero,
                ScaleType = Enum.ScaleType.Fit,
                Size = UDim2.fromOffset(142, 105),
                Position = UDim2.fromOffset(0, 0),
                Active = false,
                Selectable = false,
                Visible = MascotIcon ~= nil,
                ZIndex = MainFrame.ZIndex + 12,
                Parent = ScreenGui,
            })

            UpdateOxeMascot = function()
                if not OxeMascot or not MainFrame then
                    return
                end
                if not MascotIcon then
                    MascotSource = WindowInfo.MascotImage or OxeMascotAsset
                    MascotIcon = MascotSource and Library:GetCustomIcon(MascotSource) or nil
                    if MascotIcon then
                        OxeMascot.Image = MascotIcon.Url or MascotSource
                        OxeMascot.ImageRectOffset = MascotIcon.ImageRectOffset or Vector2.zero
                        OxeMascot.ImageRectSize = MascotIcon.ImageRectSize or Vector2.zero
                        OxeMascot.ImageTransparency = 0
                    elseif typeof(OxeMascotAsset) == "string" then
                        MascotIcon = {
                            Url = OxeMascotAsset,
                            ImageRectOffset = Vector2.zero,
                            ImageRectSize = Vector2.zero,
                        }
                        OxeMascot.Image = OxeMascotAsset
                        OxeMascot.ImageRectOffset = Vector2.zero
                        OxeMascot.ImageRectSize = Vector2.zero
                        OxeMascot.ImageTransparency = 0
                    end
                end

                local FrameSize = MainFrame.AbsoluteSize
                if FrameSize.X <= 0 or FrameSize.Y <= 0 then
                    return
                end

                -- The fennec perches on the upper-right edge. Its face points inward
                -- across the top, while its tail curls down the right side. Size is
                -- clamped both by configuration and viewport.
                local MascotAspect = 1536 / 1024
                local MaxWidth = math.clamp(tonumber(WindowInfo.MascotMaxWidth) or 440, 48, 560)
                local MinWidth = math.clamp(tonumber(WindowInfo.MascotMinWidth) or 120, 40, MaxWidth)
                local MaxHeight = math.clamp(tonumber(WindowInfo.MascotMaxHeight) or 300, 40, 360)
                local DesiredWidth = math.clamp(tonumber(WindowInfo.MascotWidth) or 360, MinWidth, MaxWidth)
                local Width = math.min(DesiredWidth, FrameSize.X * 0.78)
                local Height = math.min(Width / MascotAspect, MaxHeight, FrameSize.Y * 0.55)
                Width = math.min(Width, Height * MascotAspect)

                OxeMascot.Size = UDim2.fromOffset(Width, Height)
                OxeMascot.Position = UDim2.fromOffset(
                    MainFrame.AbsolutePosition.X + FrameSize.X - (Width * 0.5) + (tonumber(WindowInfo.MascotOffsetX) or 0),
                    MainFrame.AbsolutePosition.Y + (Height * 0.25) + (tonumber(WindowInfo.MascotOffsetY) or 0)
                )
                OxeMascot.Visible = WindowInfo.ShowMascot ~= false and MascotIcon ~= nil and Library.Toggled
            end

            task.spawn(function()
                for Attempt = 1, 6 do
                    if MascotIcon or Library.Unloaded or not OxeMascot or not OxeMascot.Parent then
                        break
                    end

                    task.wait(if Attempt == 1 then 0.2 else math.min(Attempt * 1.1, 5))
                    if MascotIcon or Library.Unloaded then
                        break
                    end

                    local LoadedAsset = GetOxeMascotAsset()
                    if LoadedAsset then
                        OxeMascotAsset = LoadedAsset
                        MascotIcon = {
                            Url = LoadedAsset,
                            ImageRectOffset = Vector2.zero,
                            ImageRectSize = Vector2.zero,
                        }
                        OxeMascot.Image = LoadedAsset
                        OxeMascot.ImageRectOffset = Vector2.zero
                        OxeMascot.ImageRectSize = Vector2.zero
                        OxeMascot.ImageTransparency = 0
                        OxeMascot.Visible = WindowInfo.ShowMascot ~= false and Library.Toggled
                        pcall(function()
                            game:GetService("ContentProvider"):PreloadAsync({ OxeMascot })
                        end)
                        if UpdateOxeMascot then
                            UpdateOxeMascot()
                        end
                        break
                    end
                end
            end)

            Library:GiveSignal(MainFrame:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
                if UpdateOxeMascot then UpdateOxeMascot() end
            end))
            Library:GiveSignal(MainFrame:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
                if UpdateOxeMascot then UpdateOxeMascot() end
            end))
            Library:GiveSignal(MainFrame:GetPropertyChangedSignal("Visible"):Connect(function()
                if UpdateOxeMascot then UpdateOxeMascot() end
            end))
        end

        Library:MakeLine(MainFrame, {
            Position = UDim2.fromOffset(0, 48),
            Size = UDim2.new(1, 0, 0, 1),
        })

        DividerLine = New("Frame", {
            BackgroundColor3 = "OutlineColor",
            Position = UDim2.fromOffset(InitialLeftWidth, 0),
            Size = UDim2.new(0, 1, 1, -21),
            Parent = MainFrame,
            ZIndex = 2
        })

        local BackgroundIcon = Library:GetCustomIcon(WindowInfo.BackgroundImage)
        HasBackgroundImage = BackgroundIcon ~= nil
        BackgroundImage = New("ImageLabel", {
            Active = false,
            Position = UDim2.fromScale(0, 0),
            Size = UDim2.fromScale(1, 1),
            ScaleType = Enum.ScaleType.Stretch,
            ZIndex = Overlay.ZIndex + 1,
            BackgroundTransparency = 1,
            ImageTransparency = 0.75,
            Visible = false,
            Parent = ScreenGui,
        })
        FillInstance(ImageContent(BackgroundIcon), BackgroundImage)

        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                Parent = BackgroundImage,
            })
        )

        Library:GiveSignal(RunService.RenderStepped:Connect(function()
            if not (BackgroundImage and MainFrame) then
                return
            end

            local ShouldShow = HasBackgroundImage and MainFrame.Visible
            BackgroundImage.Visible = ShouldShow

            if not ShouldShow then
                return
            end

            BackgroundImage.Position = UDim2.fromOffset(
                MainFrame.AbsolutePosition.X,
                MainFrame.AbsolutePosition.Y
            )
            BackgroundImage.Size = UDim2.fromOffset(
                MainFrame.AbsoluteSize.X,
                MainFrame.AbsoluteSize.Y
            )
        end))

        if WindowInfo.Center then
            MainFrame.Position = UDim2.new(0.5, -MainFrame.Size.X.Offset / 2, 0.5, -MainFrame.Size.Y.Offset / 2)
        end

        --// Top Bar \\-
        TopBar = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 48),
            Parent = MainFrame,
        })
        Library:MakeDraggable(MainFrame, TopBar, false, true, WindowSnapConfig)

        --// Title \\--
        TitleHolder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(0, InitialLeftWidth, 1, 0),
            Parent = TopBar,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Center,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 6),
            Parent = TitleHolder,
        })

        local HeaderProfileImage = WindowInfo.ProfileImage or WindowInfo.Icon
        if HeaderProfileImage == nil and WindowInfo.ShowProfileImage ~= false then
            HeaderProfileImage = string.format(
                "rbxthumb://type=AvatarHeadShot&id=%s&w=150&h=150",
                tostring(LocalPlayer.UserId)
            )
        end

        if HeaderProfileImage then
            local HeaderIcon = Library:GetCustomIcon(HeaderProfileImage)
            if HeaderIcon then
                WindowIcon = Library:CreateIcon(HeaderIcon, {
                    Size = WindowInfo.IconSize,
                    ImageColor3 = "WhiteColor",
                    Parent = TitleHolder,
                })
                New("UICorner", {
                    CornerRadius = UDim.new(1, 0),
                    Parent = WindowIcon,
                })
                New("UIStroke", {
                    Color = "OutlineColor",
                    Transparency = 0.15,
                    Parent = WindowIcon,
                })
            else
                WindowIcon = New("TextLabel", {
                    BackgroundColor3 = "MainColor",
                    Size = WindowInfo.IconSize,
                    Text = WindowInfo.Title:sub(1, 1),
                    TextScaled = true,
                    Parent = TitleHolder,
                })
                New("UICorner", {
                    CornerRadius = UDim.new(1, 0),
                    Parent = WindowIcon,
                })
                New("UIStroke", {
                    Color = "OutlineColor",
                    Parent = WindowIcon,
                })
            end
        end

        WindowTitle = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.fromOffset(0, 0),
            Text = WindowInfo.Title,
            TextSize = 20,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Center,
            Parent = TitleHolder,
        })

        RefreshWindowTitleSize = function()
            local IconWidth = 0
            if WindowIcon and WindowIcon.Visible then
                IconWidth = WindowIcon.Size.X.Offset + 6
            end

            local MaxWidth = math.max(0, (TitleHolder.AbsoluteSize.X / Library.DPIScale) - IconWidth - 12)
            local NaturalWidth = Library:GetTextBounds(WindowTitle.Text, Library.Scheme.Font, WindowTitle.TextSize)
            WindowTitle.Size = UDim2.new(0, math.min(NaturalWidth, MaxWidth), 1, 0)
        end
        RefreshWindowTitleSize()

        --// Top Right Bar \\--
        RightWrapper = New("Frame", {
            AnchorPoint = Vector2.new(1, 0.5),
            BackgroundTransparency = 1,
            Position = UDim2.new(1, -49, 0.5, 0),
            Size = UDim2.new(1, -InitialLeftWidth - 57 - 1, 1, -16),
            Parent = TopBar,
        })

        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Left,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 8),
            Parent = RightWrapper,
        })

        CurrentTabInfo = New("Frame", {
            Size = UDim2.fromScale(WindowInfo.DisableSearch and 1 or 0.5, 1),
            Visible = false,
            BackgroundTransparency = 1,
            Parent = RightWrapper,
        })

        New("UIFlexItem", {
            FlexMode = Enum.UIFlexMode.Grow,
            Parent = CurrentTabInfo,
        })

        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Vertical,
            HorizontalAlignment = Enum.HorizontalAlignment.Left,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Parent = CurrentTabInfo,
        })

        New("UIPadding", {
            PaddingBottom = UDim.new(0, 1),
            PaddingLeft = UDim.new(0, 5),
            PaddingRight = UDim.new(0, 5),
            PaddingTop = UDim.new(0, 1),
            Parent = CurrentTabInfo,
        })

        CurrentTabLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 15),
            Text = "",
            TextSize = 13,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextWrapped = false,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = CurrentTabInfo,
        })

        CurrentTabDescription = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 11),
            Text = "",
            TextWrapped = false,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextSize = 10,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTransparency = 0.52,
            Parent = CurrentTabInfo,
        })

        SearchBox = New("TextBox", {
            BackgroundColor3 = "MainColor",
            PlaceholderText = "Search",
            Size = WindowInfo.SearchbarSize,
            TextScaled = true,
            Visible = not (WindowInfo.DisableSearch or false),
            Parent = RightWrapper,
        })
        New("UIFlexItem", {
            FlexMode = Enum.UIFlexMode.Shrink,
            Parent = SearchBox,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                Parent = SearchBox,
            })
        )
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 8),
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 8),
            PaddingTop = UDim.new(0, 8),
            Parent = SearchBox,
        })
        local SearchBoxStroke = New("UIStroke", {
            Color = "OutlineColor",
            Parent = SearchBox,
        })

        Library:GiveSignal(SearchBox.Focused:Connect(function()
            Library.Registry[SearchBoxStroke].Color = "AccentColor"
            TweenService:Create(SearchBoxStroke, Library.TweenInfo, {
                Color = Library.Scheme.AccentColor,
            }):Play()
        end))

        Library:GiveSignal(SearchBox.FocusLost:Connect(function()
            Library.Registry[SearchBoxStroke].Color = "OutlineColor"
            TweenService:Create(SearchBoxStroke, Library.TweenInfo, {
                Color = Library.Scheme.OutlineColor,
            }):Play()
        end))

        local SearchIcon = Library:GetIcon("search")
        if SearchIcon then
            Library:CreateIcon(SearchIcon, {
                ImageColor3 = "FontColor",
                ImageTransparency = 0.5,
                Size = UDim2.fromScale(1, 1),
                SizeConstraint = Enum.SizeConstraint.RelativeYY,
                Parent = SearchBox,
            })
        end

        if MoveIcon then
            Library:CreateIcon(MoveIcon, {
                AnchorPoint = Vector2.new(1, 0.5),
                ImageColor3 = "OutlineColor",
                Position = UDim2.new(1, -10, 0.5, 0),
                Size = UDim2.fromOffset(28, 28),
                SizeConstraint = Enum.SizeConstraint.RelativeYY,
                Parent = TopBar,
            })
        end

        --// Bottom Bar \\--
        local BottomClip = New("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundTransparency = 1,
            ClipsDescendants = true,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, 20),
            ZIndex = 3,
            Parent = MainFrame,
        })

        BottomBackground = New("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = function()
                return Library:GetBetterColor(Library.Scheme.BackgroundColor, 4)
            end,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, math.max(20, WindowInfo.CornerRadius * 2)),
            ZIndex = 3,
            Parent = BottomClip,
        })
        Library:MakeLine(MainFrame, {
            AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.new(0, 0, 1, -20),
            Size = UDim2.new(1, 0, 0, 1),
            ZIndex = 3,
        })

        local BottomBar = New("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundTransparency = 1,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, 20),
            ZIndex = 4,
            Parent = MainFrame,
        })
        BottomBackgroundCorner = New("UICorner", {
            TopLeftRadius = UDim.new(0, 0),
            TopRightRadius = UDim.new(0, 0),
            BottomLeftRadius = UDim.new(0, WindowInfo.CornerRadius),
            BottomRightRadius = UDim.new(0, WindowInfo.CornerRadius),
            Parent = BottomBackground,
        })

        --// Footer \\-
        FooterLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Text = WindowInfo.Footer,
            TextSize = 14,
            TextTransparency = 0.5,
            Parent = BottomBar,
        })

        --// Resize Button \\--
        if WindowInfo.Resizable then
            ResizeButton = New("TextButton", {
                AnchorPoint = Vector2.new(1, 0),
                BackgroundTransparency = 1,
                Position = UDim2.new(1, -WindowInfo.CornerRadius / 4, 0, 0),
                Size = UDim2.fromScale(1, 1),
                SizeConstraint = Enum.SizeConstraint.RelativeYY,
                Text = "",
                Parent = BottomBar,
            })

            Library:MakeResizable(MainFrame, ResizeButton, function()
                for _, Tab in Library.Tabs do
                    Tab:Resize(true)
                end
            end)
        end

        Library:CreateIcon(ResizeIcon, {
            ImageColor3 = "FontColor",
            ImageTransparency = 0.5,
            Position = UDim2.fromOffset(2, 2),
            Size = UDim2.new(1, -4, 1, -4),
            Parent = ResizeButton,
        })

        --// Tabs \\--
        Tabs = New("ScrollingFrame", {
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = "BackgroundColor",
            CanvasSize = UDim2.fromScale(0, 0),
            Position = UDim2.fromOffset(0, 49),
            ScrollBarImageTransparency = 1,
            ScrollBarThickness = 0,
            Size = UDim2.new(0, InitialLeftWidth, 1, -70),
            Parent = MainFrame,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, TabButtonsStyle.Gap),
            Parent = Tabs,
        })
        New("UIPadding", {
            PaddingBottom = UDim.new(0, TabButtonsStyle.Padding),
            PaddingLeft = UDim.new(0, TabButtonsStyle.Padding),
            PaddingRight = UDim.new(0, TabButtonsStyle.Padding),
            PaddingTop = UDim.new(0, TabButtonsStyle.Padding),
            Parent = Tabs,
        })

        --// Container \\--
        Container = New("Frame", {
            AnchorPoint = Vector2.new(1, 0),
            BackgroundColor3 = function()
                return Library:GetBetterColor(Library.Scheme.BackgroundColor, 1)
            end,
            ClipsDescendants = true,
            Name = "Container",
            Position = UDim2.new(1, 0, 0, 49),
            Size = UDim2.new(1, -InitialLeftWidth - 1, 1, -70),
            Parent = MainFrame,
        })
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 0),
            PaddingLeft = UDim.new(0, 6),
            PaddingRight = UDim.new(0, 6),
            PaddingTop = UDim.new(0, 0),
            Parent = Container,
        })

        Library.WindowContainer = Container
    end

    --// Window Table \\--
    local Window = {}
    local Fading = false

    local function SetUICorner(UICorner, Corner, HalfValue)
        local Current = UICorner[Corner]
        if Current.Offset == 0 and Current.Scale == 0 then
            return
        end

        UICorner[Corner] = HalfValue
    end

    function Window:ChangeTitle(title)
        assert(typeof(title) == "string", "Expected string for title got: " .. typeof(title))

        WindowTitle.Text = title
        WindowInfo.Title = title
        RefreshWindowTitleSize()
    end

    function Window:RefreshTitleSize()
        RefreshWindowTitleSize()
    end

    function Window:SetBackgroundImage(Image: string)
        local ValidIcon = false

        if typeof(Image) == "string" then
            local BackgroundIcon = Library:GetCustomIcon(Image)

            if BackgroundIcon then
                ValidIcon = true

                FillInstance(ImageContent(BackgroundIcon), BackgroundImage)
            elseif Image:match("http://") or Image:match("https://") then
                local RawFileName = Image:match("(.+)%..+$")
                local _, Domain = Image:match("^(https?://)([^/]+)");

                if RawFileName and Domain then
                    local Extention = string.sub(Image, #RawFileName + 1, #Image)
                    local FileNamePos = RawFileName:gsub("\\", "/"):find("/[^/]*$")
                    local FileName = FileNamePos and Image:sub(FileNamePos + 1) or nil

                    if FileName then
                        ValidIcon = true

                        local AssetName = Domain .. FileName
                        if #AssetName > 255 then
                            local NewLength = 255 - #Domain - #Extention
                            if NewLength < 0 then
                                AssetName = Domain .. Extention
                            else
                                AssetName = Domain .. string.sub(FileName:sub(1, #FileName - #Extention), 1, NewLength) .. Extention
                            end
                        end

                        if CustomImageManagerAssets[FileName] == nil then
                            CustomImageManager.AddAsset(FileName, 0, Image)
                        else
                            CustomImageManager.DownloadAsset(FileName, true)
                        end

                        FillInstance(ImageContent({ Url = CustomImageManager.GetAsset(FileName) }), BackgroundImage)
                    end
                end
            end
        end

        if not ValidIcon then
            FillInstance(ImageContent(nil), BackgroundImage)
        end

        HasBackgroundImage = ValidIcon
        WindowInfo.BackgroundImage = Image
    end

    function Window:SetFooter(Footer: string)
        assert(typeof(Footer) == "string", "Expected string for footer got: " .. typeof(Footer))

        FooterLabel.Text = Footer
        WindowInfo.Footer = Footer
    end

    function Window:SetAlwaysOnTop(Enabled: boolean)
        WindowInfo.AlwaysOnTop = Enabled == true
        SetAlwaysOnTop(Library.ScreenGui, WindowInfo.AlwaysOnTop)
    end

    function Window:SetSnapping(Enabled: boolean, Distance: number?, Margin: number?, AvoidCoreGui: boolean?)
        WindowInfo.Snapping = Enabled == true
        WindowSnapConfig.Enabled = WindowInfo.Snapping

        if Distance then
            WindowInfo.SnapDistance = math.max(0, Distance)
            WindowSnapConfig.Distance = WindowInfo.SnapDistance
        end

        if Margin then
            WindowInfo.SnapMargin = math.max(0, Margin)
            WindowSnapConfig.Margin = WindowInfo.SnapMargin
        end

        if AvoidCoreGui ~= nil then
            WindowInfo.SnapAvoidCoreGui = AvoidCoreGui == true
            WindowSnapConfig.AvoidCoreGui = WindowInfo.SnapAvoidCoreGui
        end
    end

    function Window:SetCornerRadius(Radius: number)
        assert(typeof(Radius) == "number", "Expected number for Radius got: " .. typeof(Radius))
        Radius = math.min(Radius, 20)

        local RadiusHalf = UDim.new(0, Radius / 2)
        local RadiusUDim = UDim.new(0, Radius)
        local HalfCurrent = Library.CornerRadius / 2

        for _, UICorner in Library.Corners do
            if math.abs(UICorner.CornerRadius.Offset - HalfCurrent) < 0.001 then
                UICorner.CornerRadius = RadiusHalf
            else
                UICorner.CornerRadius = RadiusUDim
            end
        end

        for _, UICorner in Library.SpecificCorners do
            SetUICorner(UICorner, "TopRightRadius", RadiusHalf)
            SetUICorner(UICorner, "TopLeftRadius", RadiusHalf)
            SetUICorner(UICorner, "BottomRightRadius", RadiusHalf)
            SetUICorner(UICorner, "BottomLeftRadius", RadiusHalf)
        end

        Library.CornerRadius = Radius
        WindowInfo.CornerRadius = Radius

        if ResizeButton then
            ResizeButton.Position = UDim2.new(1, -Radius / 4, 0, 0)
        end
        if BottomBackgroundCorner then
            BottomBackground.Size = UDim2.new(1, 0, 0, math.max(20, Radius * 2))
            BottomBackgroundCorner.BottomLeftRadius = RadiusUDim
            BottomBackgroundCorner.BottomRightRadius = RadiusUDim
        end

        for _, Menu in Library.ContextMenus do
            if Menu.Destroyed then
                continue
            end

            if typeof(Menu.ActiveCallback) ~= "function" then
                continue
            end

            if not Menu.Active then
                local HolderActive = false
                for _, Other in Library.ContextMenus do
                    if Other == Menu then 
                        continue
                    end
   
                    if Other.Active and Other.Holder == Menu.Holder then
                        HolderActive = true
                        break
                    end
                end

                if HolderActive then
                    continue
                end

                Menu.ActiveCallback(false)
                continue
            end

            Menu.ActiveCallback(true)
        end

        for _, Option in Options do
            if Option.Type == "Dropdown" and Option.RefreshPool then
                Option:RefreshPool()
            end
        end

        for _, Tab in Library.Tabs do
            if Tab.IsKeyTab then
                continue
            end

            for _, Tabbox in Tab.Tabboxes do
                Tabbox:UpdateCorners()
            end
        end
    end

    function Window:SetAnimations(Animations: { [string]: boolean }?, TabTransitionTime: number?, TabSwipeOffset: number?, TabSwipeFrom: ("left" | "right" | "top" | "bottom" | string)?)
        if typeof(Animations) == "table" then
            WindowInfo.Animations = Animations
            Library.Animations = Animations
        end

        if typeof(TabTransitionTime) == "number" then
            local SafeDuration = math.clamp(TabTransitionTime, 0.12, 0.5)
            local TweenInfo = TweenInfo.new(
                SafeDuration,
                Enum.EasingStyle.Quad,
                Enum.EasingDirection.Out
            )

            WindowInfo.TabTransitionTime = SafeDuration
            WindowInfo.TabTransitionInfo = TweenInfo
            Library.TabTransitionInfo = TweenInfo
        end

        if typeof(TabSwipeOffset) == "number" then
            TabSwipeOffset = math.clamp(TabSwipeOffset, 0, Library.TabTransitionMaxOffset)

            WindowInfo.TabSwipeOffset = TabSwipeOffset
            Library.TabSwipeOffset = TabSwipeOffset
        end

        if typeof(TabSwipeFrom) == "string" then
            TabSwipeFrom = string.lower(TabSwipeFrom)

            WindowInfo.TabSwipeFrom = TabSwipeFrom
            Library.TabSwipeFrom = TabSwipeFrom
        end
    end

    function Window:SetTabTransitionLimits(MaxOffset: number, MinimumScale: number?)
        assert(typeof(MaxOffset) == "number", "MaxOffset must be a number")
        local SafeMaxOffset = math.clamp(MaxOffset, 0, 36)
        Library.TabTransitionMaxOffset = SafeMaxOffset
        WindowInfo.TabTransitionMaxOffset = SafeMaxOffset
        Library.TabSwipeOffset = math.clamp(Library.TabSwipeOffset, 0, SafeMaxOffset)
        WindowInfo.TabSwipeOffset = Library.TabSwipeOffset

        if typeof(MinimumScale) == "number" then
            local SafeScale = math.clamp(MinimumScale, 0.94, 1)
            Library.TabTransitionMinScale = SafeScale
            WindowInfo.TabTransitionMinScale = SafeScale
        end
    end

    local function ApplyCompact()
        IsCompact = Window:GetSidebarWidth() == WindowInfo.SidebarCompactWidth
        if WindowInfo.DisableCompactingSnap then
            IsCompact = Window:GetSidebarWidth() <= WindowInfo.CompactWidthActivation
        end

        WindowTitle.Visible = not IsCompact
        if WindowIcon then
            WindowIcon.Visible = true
        end

        for _, Button in Library.TabButtons do
            if not Button.Icon then
                continue
            end

            Button.Label.Visible = not IsCompact
            Button.Padding.PaddingBottom = UDim.new(0, IsCompact and 6 or 11)
            Button.Padding.PaddingLeft = UDim.new(0, IsCompact and 6 or 12)
            Button.Padding.PaddingRight = UDim.new(0, IsCompact and 6 or 12)
            Button.Padding.PaddingTop = UDim.new(0, IsCompact and 6 or 11)
            Button.Icon.SizeConstraint = IsCompact and Enum.SizeConstraint.RelativeXY or Enum.SizeConstraint.RelativeYY
        end
    end

    function Window:IsSidebarCompacted()
        return IsCompact
    end

    function Window:SetCompact(State)
        Window:SetSidebarWidth(State and WindowInfo.SidebarCompactWidth or LastExpandedWidth)
    end

    local SidebarWidthRatio = Tabs.Size.X.Offset / math.max(MainFrame.Size.X.Offset, 1)
    local LastSidebarWindowWidth = MainFrame.Size.X.Offset

    function Window:GetSidebarWidth()
        return Tabs.Size.X.Offset
    end

    function Window:SetSidebarWidth(Width, PreserveResizeRatio)
        local MaxSidebarWidth = math.max(48, MainFrame.Size.X.Offset - WindowInfo.MinContainerWidth - 1)
        Width = math.clamp(tonumber(Width) or Tabs.Size.X.Offset, 48, MaxSidebarWidth)

        if not PreserveResizeRatio then
            SidebarWidthRatio = Width / math.max(MainFrame.Size.X.Offset, 1)
        end

        DividerLine.Position = UDim2.fromOffset(Width, 0)

        TitleHolder.Size = UDim2.new(0, Width, 1, 0)
        RightWrapper.Size = UDim2.new(1, -Width - 57 - 1, 1, -16)
        Tabs.Size = UDim2.new(0, Width, 1, -70)
        Container.Size = UDim2.new(1, -Width - 1, 1, -70)

        if WindowInfo.EnableCompacting then
            ApplyCompact()
        end
    
        RefreshWindowTitleSize()
        if not IsCompact then
            LastExpandedWidth = Width
        end
    end

    Library:GiveSignal(MainFrame:GetPropertyChangedSignal("Size"):Connect(function()
        if Library.Unloaded then
            return
        end
        local NewWindowWidth = MainFrame.Size.X.Offset
        if math.abs(NewWindowWidth - LastSidebarWindowWidth) < 0.5 then
            return
        end
        LastSidebarWindowWidth = NewWindowWidth
        local TargetSidebarWidth = NewWindowWidth * SidebarWidthRatio
        Window:SetSidebarWidth(TargetSidebarWidth, true)
    end))

    local function GetViewportSize(): Vector2
        local Camera = workspace.CurrentCamera
        return Camera and Camera.ViewportSize or Vector2.new(1920, 1080)
    end

    local function ResolveUDim(Value: UDim, AxisSize: number): number
        return Value.Scale * AxisSize + Value.Offset
    end

    function Window:GetPosition(): UDim2
        return MainFrame.Position
    end

    function Window:GetSize(): UDim2
        return MainFrame.Size
    end

    function Window:SetPosition(Position: UDim2 | Vector2)
        local Viewport = GetViewportSize()
        local X, Y

        if typeof(Position) == "UDim2" then
            X = ResolveUDim(Position.X, Viewport.X)
            Y = ResolveUDim(Position.Y, Viewport.Y)
        elseif typeof(Position) == "Vector2" then
            X, Y = Position.X, Position.Y
        else
            return false, "Position must be a UDim2 or Vector2"
        end

        local Size = MainFrame.AbsoluteSize
        X = math.clamp(X, 0, math.max(0, Viewport.X - Size.X))
        Y = math.clamp(Y, 0, math.max(0, Viewport.Y - Size.Y))
        MainFrame.Position = UDim2.fromOffset(math.floor(X + 0.5), math.floor(Y + 0.5))
        WindowInfo.Position = MainFrame.Position
        return true
    end

    function Window:SetSize(Size: UDim2 | Vector2)
        local Viewport = GetViewportSize()
        local Width, Height

        if typeof(Size) == "UDim2" then
            Width = ResolveUDim(Size.X, Viewport.X)
            Height = ResolveUDim(Size.Y, Viewport.Y)
        elseif typeof(Size) == "Vector2" then
            Width, Height = Size.X, Size.Y
        else
            return false, "Size must be a UDim2 or Vector2"
        end

        local MaxWidth = math.max(1, Viewport.X - 32)
        local MaxHeight = math.max(1, Viewport.Y - 32)
        local MinWidth = math.min(Library.MinSize.X, MaxWidth)
        local MinHeight = math.min(Library.MinSize.Y, MaxHeight)

        Width = math.clamp(Width, MinWidth, MaxWidth)
        Height = math.clamp(Height, MinHeight, MaxHeight)
        MainFrame.Size = UDim2.fromOffset(math.floor(Width + 0.5), math.floor(Height + 0.5))
        WindowInfo.Size = MainFrame.Size

        local SidebarMax = math.max(48, MainFrame.Size.X.Offset - WindowInfo.MinContainerWidth - 1)
        if Window:GetSidebarWidth() > SidebarMax then
            Window:SetSidebarWidth(SidebarMax)
        end

        Window:SetPosition(MainFrame.Position)
        task.defer(function()
            if Library.Unloaded then
                return
            end
            for _, Tab in Library.Tabs do
                if Tab and Tab.Resize then
                    Tab:Resize(true)
                end
            end
        end)
        return true
    end

    function Window:Center()
        local Viewport = GetViewportSize()
        local Size = MainFrame.AbsoluteSize
        return Window:SetPosition(Vector2.new(
            math.max(0, (Viewport.X - Size.X) / 2),
            math.max(0, (Viewport.Y - Size.Y) / 2)
        ))
    end

    local ViewportConnection
    local function BindViewportCamera(Camera: Camera?)
        if ViewportConnection then
            ViewportConnection:Disconnect()
            ViewportConnection = nil
        end
        if not Camera then
            return
        end

        ViewportConnection = Camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
            if Library.Unloaded then
                return
            end
            task.defer(function()
                if Library.Unloaded or not MainFrame or not MainFrame.Parent then
                    return
                end
                Window:SetSize(MainFrame.Size)
                Window:SetPosition(MainFrame.Position)
            end)
        end)
        Library:GiveSignal(ViewportConnection)
    end

    BindViewportCamera(workspace.CurrentCamera)
    Library:GiveSignal(workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
        BindViewportCamera(workspace.CurrentCamera)
    end))

    function Window:SaveState(ProfileName: string?)
        return Library:SaveWindowState(ProfileName, self)
    end

    function Window:LoadState(ProfileName: string?)
        return Library:LoadWindowState(ProfileName, self)
    end

    function Window:SetMascotVisible(Visible: boolean)
        WindowInfo.ShowMascot = Visible == true
        if OxeMascot then
            OxeMascot.Visible = WindowInfo.ShowMascot and Library.Toggled
        end
    end

    function Window:SetMascotSize(Width: number)
        assert(typeof(Width) == "number", "Mascot width must be a number")
        local Maximum = math.clamp(tonumber(WindowInfo.MascotMaxWidth) or 440, 48, 560)
        local Minimum = math.clamp(tonumber(WindowInfo.MascotMinWidth) or 120, 40, Maximum)
        WindowInfo.MascotWidth = math.clamp(Width, Minimum, Maximum)
        if UpdateOxeMascot then
            UpdateOxeMascot()
        end
    end

    function Window:ShowTabInfo(Name, Description)
        CurrentTabLabel.Text = Name
        CurrentTabDescription.Text = Description or ""
        CurrentTabDescription.Visible = typeof(Description) == "string" and Description ~= ""

        if IsDefaultSearchbarSize then
            SearchBox.Size = UDim2.fromScale(0.5, 1)
        end
        CurrentTabInfo.Visible = true
    end

    function Window:HideTabInfo()
        CurrentTabInfo.Visible = false
        if IsDefaultSearchbarSize then
            SearchBox.Size = UDim2.fromScale(1, 1)
        end
    end

    local function CreateTab(ParentTab, ...)
        local Name = nil
        local Icon = nil
        local Description = nil
        local Tooltip = nil
        local Order = nil
        local HasSubTabs = false

        if select("#", ...) == 1 and typeof(...) == "table" then
            local Info = select(1, ...)
            Name = Info.Name or "Tab"
            Icon = Info.Icon
            Description = Info.Description
            Tooltip = Info.Tooltip
            Order = Info.Order
            HasSubTabs = Info.SubTabs == true and ParentTab == nil
        else
            Name = select(1, ...)
            Icon = select(2, ...)
            Description = select(3, ...)
            Order = select(4, ...)
        end

        if not tonumber(Order) then
            Order = if ParentTab then ParentTab.SubTabCount + 1 else #Tabs:GetChildren()
        end

        local TabKey = if ParentTab then ParentTab.Name .. "/" .. Name else Name

        local TabButton: TextButton
        local TabIndicator
        local TabStroke
        local TabLabel
        local TabIcon

        local TabContainer
        local TabLeft
        local TabRight

        local SubTabBar
        local SubTabHolder

        if Icon == nil then
            Icon = GetOxeSemanticIcon(Name, ParentTab and "layers" or "layout-grid")
        end
        Icon = Library:GetCustomIcon(Icon)
        if ParentTab then
            TabButton = New("TextButton", {
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundColor3 = "MainColor",
                LayoutOrder = Order,
                Size = UDim2.fromScale(0, 1),
                Text = "",
                Parent = ParentTab.SubTabBar,
            })
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                    Parent = TabButton,
                })
            )

            TabStroke = New("UIStroke", {
                Color = "OutlineColor",
                Parent = TabButton,
            })
            Library:AddToRegistry(TabStroke, {
                Color = function()
                    return if ParentTab.ActiveSubTab and ParentTab.ActiveSubTab.Button == TabButton then Library.Scheme.AccentColor else Library.Scheme.OutlineColor
                end,
            })

            New("UIPadding", {
                PaddingLeft = UDim.new(0, 8),
                PaddingRight = UDim.new(0, 8),
                Parent = TabButton,
            })
            New("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                HorizontalAlignment = Enum.HorizontalAlignment.Center,
                Padding = UDim.new(0, 6),
                SortOrder = Enum.SortOrder.LayoutOrder,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                Parent = TabButton,
            })

            if Icon then
                TabIcon = Library:CreateIcon(Icon, {
                    ImageColor3 = Icon.Custom and "WhiteColor" or "AccentColor",
                    ImageTransparency = 0.5,
                    LayoutOrder = 1,
                    Size = UDim2.fromOffset(16, 16),
                    Parent = TabButton,
                })
            end

            TabLabel = New("TextLabel", {
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                LayoutOrder = 2,
                Size = UDim2.fromOffset(0, 16),
                Text = Name,
                TextSize = 14,
                TextTransparency = 0.5,
                Parent = TabButton,
            })
        else
            TabButton = New("TextButton", {
                BackgroundColor3 = "MainColor",
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 40),
                Text = "",
                LayoutOrder = Order,
                Parent = Tabs,
            })
            New("UICorner", {
                CornerRadius = UDim.new(0, TabButtonsStyle.CornerRadius),
                Parent = TabButton,
            })

            if TabButtonsStyle.Indicator then
                TabIndicator = New("Frame", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    BackgroundColor3 = "AccentColor",
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, -2, 0.5, 0),
                    Size = UDim2.fromOffset(TabButtonsStyle.IndicatorWidth, TabButtonsStyle.IndicatorHeight),
                    Parent = TabButton,
                })

                New("UICorner", {
                    CornerRadius = UDim.new(1, 0),
                    Parent = TabIndicator,
                })
            end

            local ButtonHolder = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Parent = TabButton,
            })
            local ButtonPadding = New("UIPadding", {
                PaddingBottom = UDim.new(0, IsCompact and 6 or 11),
                PaddingLeft = UDim.new(0, IsCompact and 6 or 12),
                PaddingRight = UDim.new(0, IsCompact and 6 or 12),
                PaddingTop = UDim.new(0, IsCompact and 6 or 11),
                Parent = ButtonHolder,
            })
            TabLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(30, 0),
                Size = UDim2.new(1, -30, 1, 0),
                Text = Name,
                TextSize = 16,
                TextTransparency = 0.5,
                TextXAlignment = Enum.TextXAlignment.Left,
                Visible = not IsCompact,
                Parent = ButtonHolder,
            })

            if Icon then
                TabIcon = Library:CreateIcon(Icon, {
                    ImageColor3 = Icon.Custom and "WhiteColor" or "AccentColor",
                    ImageTransparency = 0.5,
                    Size = UDim2.fromScale(1, 1),
                    SizeConstraint = IsCompact and Enum.SizeConstraint.RelativeXY or Enum.SizeConstraint.RelativeYY,
                    Parent = ButtonHolder,
                })
            end

            table.insert(Library.TabButtons, {
                Label = TabLabel,
                Padding = ButtonPadding,
                Icon = TabIcon,
            })
        end

        --// Tab Container \\--
        TabContainer = New("CanvasGroup", {
            BackgroundTransparency = 1,
            GroupTransparency = 1,
            Position = UDim2.fromScale(0, 0),
            Size = UDim2.fromScale(1, 1),
            Visible = false,
            Parent = if ParentTab then ParentTab.SubTabHolder else Container,
        })
        local TabTransitionScale = New("UIScale", {
            Scale = 1,
            Parent = TabContainer,
        })

        if HasSubTabs then
            SubTabBar = New("ScrollingFrame", {
                AutomaticCanvasSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                CanvasSize = UDim2.fromScale(0, 0),
                Position = UDim2.fromOffset(2, 5),
                ScrollBarThickness = 0,
                ScrollingDirection = Enum.ScrollingDirection.X,
                Size = UDim2.new(1, -4, 0, 30),
                Parent = TabContainer,
            })
            New("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                Padding = UDim.new(0, 8),
                SortOrder = Enum.SortOrder.LayoutOrder,
                Parent = SubTabBar,
            })
            New("UIPadding", {
                PaddingBottom = UDim.new(0, 3),
                PaddingLeft = UDim.new(0, 1),
                PaddingRight = UDim.new(0, 1),
                PaddingTop = UDim.new(0, 3),
                Parent = SubTabBar,
            })

            Library:MakeLine(TabContainer, {
                Position = UDim2.fromOffset(-6, 40),
                Size = UDim2.new(1, 12, 0, 1),
            })

            SubTabHolder = New("Frame", {
                BackgroundTransparency = 1,
                ClipsDescendants = true,
                Position = UDim2.fromOffset(0, 41),
                Size = UDim2.new(1, 0, 1, -41),
                Parent = TabContainer,
            })
        else
            TabLeft = New("ScrollingFrame", {
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                CanvasSize = UDim2.fromScale(0, 0),
                ScrollBarImageTransparency = 1,
                ScrollBarThickness = 0,
                Size = UDim2.new(0.5, -3, 1, 0),
                Parent = TabContainer,
            })
            New("UIListLayout", {
                Padding = UDim.new(0, 2),
                Parent = TabLeft,
            })
            New("UIPadding", {
                PaddingBottom = UDim.new(0, 2),
                PaddingLeft = UDim.new(0, 2),
                PaddingRight = UDim.new(0, 2),
                PaddingTop = UDim.new(0, 2),
                Parent = TabLeft,
            })
            do
                New("Frame", {
                    BackgroundTransparency = 1,
                    LayoutOrder = -1,
                    Parent = TabLeft,
                })
                New("Frame", {
                    BackgroundTransparency = 1,
                    LayoutOrder = 1,
                    Parent = TabLeft,
                })
            end

            TabRight = New("ScrollingFrame", {
                AnchorPoint = Vector2.new(1, 0),
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                CanvasSize = UDim2.fromScale(0, 0),
                Position = UDim2.fromScale(1, 0),
                ScrollBarImageTransparency = 1,
                ScrollBarThickness = 0,
                Size = UDim2.new(0.5, -3, 1, 0),
                Parent = TabContainer,
            })
            New("UIListLayout", {
                Padding = UDim.new(0, 2),
                Parent = TabRight,
            })
            New("UIPadding", {
                PaddingBottom = UDim.new(0, 2),
                PaddingLeft = UDim.new(0, 2),
                PaddingRight = UDim.new(0, 2),
                PaddingTop = UDim.new(0, 2),
                Parent = TabRight,
            })
            do
                New("Frame", {
                    BackgroundTransparency = 1,
                    LayoutOrder = -1,
                    Parent = TabRight,
                })
                New("Frame", {
                    BackgroundTransparency = 1,
                    LayoutOrder = 1,
                    Parent = TabRight,
                })
            end
        end

        --// Tab Table \\--
        local Tab = {
            Name = Name,
            Description = Description,

            Tooltip = Tooltip,
            TooltipTable = nil,

            Connections = {},
            Destroyed = false,

            Window = Window,
            ParentTab = ParentTab,
            IsSubTab = ParentTab ~= nil,

            Button = TabButton,
            Container = TabContainer,
            TransitionScale = TabTransitionScale,
            Sides = {
                TabLeft,
                TabRight,
            },
            WarningBox = {
                IsNormal = false,
                LockSize = false,
                Visible = false,
                Title = "WARNING",
                Text = "",
            },

            Groupboxes = {},
            Tabboxes = {},
            DependencyGroupboxes = {},

            --// Sub Tabs \\--
            HasSubTabs = HasSubTabs,
            SubTabBar = SubTabBar,
            SubTabHolder = SubTabHolder,

            SubTabs = {},
            SubTabCount = 0,
            ActiveSubTab = nil,
            PreviousSubTab = nil,
        }

        --// Warning Box \\--
        local WarningBoxHolder = New("Frame", {
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(0, 7),
            Size = UDim2.fromScale(1, 0),
            Visible = false,
            Parent = TabContainer,
        })

        Tab.WarningBoxHolder = WarningBoxHolder

        local WarningBox
        local WarningBoxOutline
        local WarningBoxShadowOutline
        local WarningBoxScrollingFrame
        local WarningTitle
        local WarningStroke
        local WarningText
        do
            WarningBox = New("Frame", {
                BackgroundColor3 = Color3.fromRGB(127, 0, 0),
                Position = UDim2.fromOffset(2, 0),
                Size = UDim2.new(1, -5, 0, 0),
                Parent = WarningBoxHolder,
            })
            Library:AddToRegistry(WarningBox, {
                BackgroundColor3 = function()
                    return Tab.WarningBox.IsNormal == true and Library.Scheme.BackgroundColor or Color3.fromRGB(127, 0, 0)
                end
            })
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                    Parent = WarningBox,
                })
            )
            WarningBoxOutline, WarningBoxShadowOutline = Library:AddOutline(WarningBox)
            Library:AddToRegistry(WarningBoxOutline, {
                Color = function()
                    return Tab.WarningBox.IsNormal == true and Library.Scheme.OutlineColor or Color3.fromRGB(255, 50, 50)
                end
            })
            Library:AddToRegistry(WarningBoxShadowOutline, {
                Color = function()
                    return Tab.WarningBox.IsNormal == true and Library.Scheme.DarkColor or Color3.fromRGB(85, 0, 0)
                end
            })

            WarningBoxScrollingFrame = New("ScrollingFrame", {
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Size = UDim2.fromScale(1, 1),
                CanvasSize = UDim2.new(0, 0, 0, 0),
                ScrollBarThickness = 3,
                ScrollingDirection = Enum.ScrollingDirection.Y,
                Parent = WarningBox,
            })
            New("UIPadding", {
                PaddingBottom = UDim.new(0, 4),
                PaddingLeft = UDim.new(0, 6),
                PaddingRight = UDim.new(0, 6),
                PaddingTop = UDim.new(0, 4),
                Parent = WarningBoxScrollingFrame,
            })

            WarningTitle = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, -4, 0, 14),
                Text = "",
                TextColor3 = Color3.fromRGB(255, 50, 50),
                TextSize = 14,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = WarningBoxScrollingFrame,
            })
            Library:AddToRegistry(WarningTitle, {
                TextColor3 = function()
                    return Tab.WarningBox.IsNormal == true and Library.Scheme.FontColor or Color3.fromRGB(255, 50, 50)
                end
            })

            WarningStroke = New("UIStroke", {
                ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
                Color = Color3.fromRGB(169, 0, 0),
                LineJoinMode = Enum.LineJoinMode.Miter,
                Parent = WarningTitle,
            })
            Library:AddToRegistry(WarningStroke, {
                Color = function()
                    return Tab.WarningBox.IsNormal == true and Library.Scheme.OutlineColor or Color3.fromRGB(169, 0, 0)
                end
            })

            WarningText = New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(0, 16),
                Size = UDim2.new(1, -4, 0, 0),
                Text = "",
                TextSize = 14,
                TextWrapped = true,
                Parent = WarningBoxScrollingFrame,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Top,
            })

            New("UIStroke", {
                ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
                Color = GetTextStrokeColor,
                LineJoinMode = Enum.LineJoinMode.Miter,
                Parent = WarningText,
            })
        end

        --// Tab Handlers \\--
        function Tab:UpdateWarningBox(Info)
            if HasSubTabs then
                error(string.format("Tab '%s' uses SubTabs, update the warning box of a subtab instead", Name))
            end

            if typeof(Info.IsNormal) == "boolean" then
                Tab.WarningBox.IsNormal = Info.IsNormal
            end
            if typeof(Info.LockSize) == "boolean" then
                Tab.WarningBox.LockSize = Info.LockSize
            end
            if typeof(Info.Visible) == "boolean" then
                Tab.WarningBox.Visible = Info.Visible
            end
            if typeof(Info.Title) == "string" then
                Tab.WarningBox.Title = Info.Title
            end
            if typeof(Info.Text) == "string" then
                Tab.WarningBox.Text = Info.Text
            end

            WarningBoxHolder.Visible = Tab.WarningBox.Visible
            WarningTitle.Text = Tab.WarningBox.Title
            WarningText.Text = Tab.WarningBox.Text
            Tab:Resize(true)

            WarningBox.BackgroundColor3 = Library.Registry[WarningBox].BackgroundColor3()
            WarningBoxShadowOutline.Color = Library.Registry[WarningBoxShadowOutline].Color()
            WarningBoxOutline.Color = Library.Registry[WarningBoxOutline].Color()
            WarningTitle.TextColor3 = Library.Registry[WarningTitle].TextColor3()
            WarningStroke.Color = Library.Registry[WarningStroke].Color()
        end

        function Tab:RefreshSides()
            if HasSubTabs then
                if Tab.ActiveSubTab then
                    Tab.ActiveSubTab:RefreshSides()
                end

                return
            end

            local Offset = WarningBoxHolder.Visible and WarningBox.Size.Y.Offset + 8 or 0
            local Width = TabContainer.AbsoluteSize.X / Library.DPIScale

            if Library.IsMobile then
                TabLeft.Visible = true
                TabLeft.Position = UDim2.fromOffset(0, Offset)
                TabLeft.Size = UDim2.new(1, 0, 1, -Offset)
                TabRight.Visible = false
                TabRight.Size = UDim2.fromOffset(0, 0)
                return
            end

            TabRight.Visible = true
            local LeftWidth = math.floor(Width / 2 - 3)
            TabLeft.Position = UDim2.fromOffset(0, Offset)
            TabLeft.Size = UDim2.new(0, LeftWidth, 1, -Offset)
            TabRight.Position = UDim2.new(1, 0, 0, Offset)
            TabRight.Size = UDim2.new(0, Width - LeftWidth - 6, 1, -Offset)
        end
        table.insert(Tab.Connections, TabContainer:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() Tab:RefreshSides() end))

        function Tab:Resize(ResizeWarningBox: boolean?)
            if ResizeWarningBox then
                local MaximumSize = math.floor((TabContainer.AbsoluteSize.Y / Library.DPIScale) / 3.25)
                local _, YText = Library:GetTextBounds(
                    WarningText.Text,
                    Library.Scheme.Font,
                    WarningText.TextSize,
                    WarningText.AbsoluteSize.X / Library.DPIScale
                )

                local YBox = 24 + YText
                if Tab.WarningBox.LockSize == true and YBox >= MaximumSize then
                    WarningBoxScrollingFrame.CanvasSize = UDim2.fromOffset(0, YBox)
                    YBox = MaximumSize
                else
                    WarningBoxScrollingFrame.CanvasSize = UDim2.fromOffset(0, 0)
                end

                WarningText.Size = UDim2.new(1, -4, 0, YText)
                WarningBox.Size = UDim2.new(1, -5, 0, YBox + 4)
            end

            Tab:RefreshSides()
        end

        local function AddTabbox(self, Info)
            Info = Library:Validate(Info, Templates.Tabbox)
            local ParentObj = self
            local IsNested = ParentObj.Type == "Groupbox" or ParentObj.Type == "SubTab"

            if typeof(Info.Side) == "string" then
                local lowerSide = string.lower(Info.Side)
                if not SideIndex[lowerSide] then
                    error(string.format("Invalid side: %s", Info.Side))
                end

                Info.Side = SideIndex[lowerSide]
            end

            local BoxHolder = New("Frame", {
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 0),
                Parent = if IsNested then ParentObj.Container else ((Library.IsMobile or Info.Side == 1) and TabLeft or TabRight),
            })
            New("UIListLayout", {
                Padding = UDim.new(0, 6),
                Parent = BoxHolder,
            })
            New("UIPadding", {
                PaddingBottom = UDim.new(0, 4),
                PaddingTop = UDim.new(0, 4),
                Parent = BoxHolder,
            })

            local TabboxHolder
            local TabboxButtons

            do
                TabboxHolder = New("Frame", {
                    BackgroundColor3 = "BackgroundColor",
                    Size = UDim2.fromScale(1, 0),
                    Parent = BoxHolder,
                })
                table.insert(
                    Library.Corners,
                    New("UICorner", {
                        CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                        Parent = TabboxHolder,
                    })
                )
                Library:AddOutline(TabboxHolder)

                TabboxButtons = New("Frame", {
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 31),
                    Parent = TabboxHolder,
                })
                New("UIListLayout", {
                    FillDirection = Enum.FillDirection.Horizontal,
                    HorizontalFlex = Enum.UIFlexAlignment.Fill,
                    Parent = TabboxButtons,
                })
            end

            local TotalTabs = 0
            local FirstTab
            local LastTab

            local Tabbox: any = {
                Type = "Tabbox",

                Connections = {},
                Destroyed = false,

                Visible = true,
                ActiveTab = nil,
                MaxHeight = Info.MaxHeight,

                BoxHolder = BoxHolder,
                Holder = TabboxHolder,
                Tabs = {},

                ParentBox = if IsNested then ParentObj else nil,
            }

            function Tabbox:UpdateCorners()
                for _, Tab in Tabbox.Tabs do
                    Tab:UpdateCorners()
                end
            end

            function Tabbox:Resize()
                if Tabbox.ActiveTab then
                    Tabbox.ActiveTab:Resize()
                end
            end

            function Tabbox:SetMaxHeight(MaxHeight: number?)
                if MaxHeight ~= nil then
                    assert(typeof(MaxHeight) == "number", "MaxHeight must be a number or nil")
                    assert(MaxHeight > 0, "MaxHeight must be higher than 0")
                end

                Tabbox.MaxHeight = MaxHeight
                Tabbox:Resize()
            end

            function Tabbox:AddTab(Name, IconName, MaxHeight)
                IconName = IconName or GetOxeSemanticIcon(Name, "layers")
                TotalTabs = TotalTabs + 1
                local TabIndex = TotalTabs

                LastTab = TabIndex
                if not FirstTab then
                    FirstTab = TabIndex
                end

                local IsNameEmpty = Name == nil or Trim(tostring(Name)) == ""
                local TabStoringIndex = IsNameEmpty and tostring(TabIndex) or Name

                local Button = New("TextButton", {
                    BackgroundColor3 = "MainColor",
                    BackgroundTransparency = 0,
                    Size = UDim2.fromOffset(0, 34),
                    Text = "",
                    Parent = TabboxButtons,
                })

                local ButtonCorner = New("UICorner", {
                    TopLeftRadius = UDim.new(0, WindowInfo.CornerRadius),
                    TopRightRadius = UDim.new(0, WindowInfo.CornerRadius),
                    BottomRightRadius = UDim.new(0, 0),
                    BottomLeftRadius = UDim.new(0, 0),
                    Parent = Button,
                }); table.insert(Library.SpecificCorners, ButtonCorner)

                local ButtonContent = New("Frame", {
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundTransparency = 1,
                    Position = UDim2.fromScale(0.5, 0.5),
                    Size = UDim2.fromOffset(0, 16),
                    Parent = Button,
                })
                New("UIListLayout", {
                    FillDirection = Enum.FillDirection.Horizontal,
                    HorizontalAlignment = Enum.HorizontalAlignment.Center,
                    VerticalAlignment = Enum.VerticalAlignment.Center,
                    Padding = UDim.new(0, 8),
                    Parent = ButtonContent,
                })

                local ButtonIcon
                local BoxIcon = Library:GetCustomIcon(IconName)
                if BoxIcon then
                    ButtonIcon = Library:CreateIcon(BoxIcon, {
                        ImageColor3 = BoxIcon.Custom and "WhiteColor" or "AccentColor",
                        ImageTransparency = 0.5,
                        Size = IsNameEmpty and UDim2.fromOffset(16, 16) or UDim2.fromOffset(18, 18),
                        Parent = ButtonContent,
                    })
                end

                local ButtonLabel
                if not IsNameEmpty then
                    ButtonLabel = New("TextLabel", {
                        AutomaticSize = Enum.AutomaticSize.X,
                        BackgroundTransparency = 1,
                        Size = UDim2.fromOffset(0, 16),
                        Text = Name,
                        TextSize = 15,
                        TextTransparency = 0.5,
                        Parent = ButtonContent,
                    })
                end

                local Line = Library:MakeLine(Button, {
                    AnchorPoint = Vector2.new(0, 1),
                    Position = UDim2.new(0, 0, 1, 1),
                    Size = UDim2.new(1, 0, 0, 1),
                })

                local Container = New("ScrollingFrame", {
                    AutomaticCanvasSize = Enum.AutomaticSize.None,
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    CanvasSize = UDim2.fromOffset(0, 0),
                    Position = UDim2.fromOffset(0, 35),
                    ScrollBarImageTransparency = 1,
                    ScrollBarThickness = 0,
                    ScrollingEnabled = false,
                    Size = UDim2.new(1, 0, 1, -35),
                    Visible = false,
                    Parent = TabboxHolder,
                })
                local List = New("UIListLayout", {
                    Padding = UDim.new(0, 8),
                    Parent = Container,
                })
                New("UIPadding", {
                    PaddingBottom = UDim.new(0, 7),
                    PaddingLeft = UDim.new(0, 7),
                    PaddingRight = UDim.new(0, 7),
                    PaddingTop = UDim.new(0, 7),
                    Parent = Container,
                })

                local Tab = {
                    Type = "SubTab",
                    Name = Name,
                    MaxHeight = MaxHeight,

                    Connections = {},
                    Destroyed = false,

                    ButtonHolder = Button,
                    Container = Container,
                    ButtonCorner = ButtonCorner,

                    Tab = Tab,
                    Tabbox = Tabbox,

                    Elements = {},
                    DependencyBoxes = {},
                }

                function Tab:Show()
                    if Tabbox.ActiveTab then
                        Tabbox.ActiveTab:Hide()
                    end

                    Button.BackgroundTransparency = 1

                    if ButtonLabel then
                        ButtonLabel.TextTransparency = 0
                    end
                    if ButtonIcon then
                        SetIconProperties(ButtonIcon, { ImageTransparency = 0 })
                    end

                    Line.Visible = false

                    Container.Visible = true

                    Tabbox.ActiveTab = Tab
                    Tab:Resize()
                    Tabbox:RefreshPopOutPlaceholder()
                end

                function Tab:Hide()
                    Button.BackgroundTransparency = 0

                    if ButtonLabel then
                        ButtonLabel.TextTransparency = 0.5
                    end
                    if ButtonIcon then
                        SetIconProperties(ButtonIcon, { ImageTransparency = 0.5 })
                    end
                    Line.Visible = true
                    Container.Visible = false

                    Tabbox.ActiveTab = nil
                end

                function Tab:Resize()
                    if Tabbox.ActiveTab ~= Tab then
                        return
                    end

                    local ContentSize = (List.AbsoluteContentSize.Y / Library.DPIScale) + 14
                    local FrameSize = ContentSize
                    local TabMaxHeight = Tab.MaxHeight or Tabbox.MaxHeight
                    if Tabbox.PoppedOut then
                        FrameSize = math.min(ContentSize, GetPopOutBodyMaxHeight(Tabbox, 35))
                    elseif typeof(TabMaxHeight) == "number" then
                        FrameSize = math.min(ContentSize, math.max(TabMaxHeight - 35, 0))
                    end

                    local NeedsScroll = ContentSize > FrameSize + 1
                    Container.CanvasSize = UDim2.fromOffset(0, if NeedsScroll then ContentSize else 0)
                    Container.ScrollingEnabled = NeedsScroll
                    TabboxHolder.Size = UDim2.new(1, 0, 0, FrameSize + 35)

                    if IsNested then
                        ParentObj:Resize()
                    end
                end

                function Tab:SetMaxHeight(NewMaxHeight: number?)
                    if NewMaxHeight ~= nil then
                        assert(typeof(NewMaxHeight) == "number", "MaxHeight must be a number or nil")
                        assert(NewMaxHeight > 0, "MaxHeight must be higher than 0")
                    end

                    Tab.MaxHeight = NewMaxHeight
                    Tab:Resize()
                end

                function Tab:UpdateCorners()
                    local Radius = WindowInfo.CornerRadius

                    ButtonCorner.TopLeftRadius = UDim.new(0, TabIndex == FirstTab and Radius or 0)
                    ButtonCorner.TopRightRadius = UDim.new(0, TabIndex == LastTab and Radius or 0)
                end

                function Tab:Destroy()
                    Tab.Destroyed = true

                    if Tab.Connections then
                        for _, Connection in Tab.Connections do
                            Connection:Disconnect()
                        end
                    end

                    for _, Element in Tab.Elements do
                        if Element.Destroy then
                            Element:Destroy()
                        end
                    end

                    for _, SubDepbox in Tab.DependencyBoxes do
                        if SubDepbox.Destroy then
                            SubDepbox:Destroy()
                        end
                    end

                    if Container then
                        Container:Destroy()
                    end

                    if Button then
                        Button:Destroy()
                    end
                end

                --// Execution \\--
                if not Tabbox.ActiveTab then
                    Tab:Show()
                end

                Button.Activated:Connect(Tab.Show)

                Tab.AddTabbox = AddTabbox
                setmetatable(Tab, BaseGroupbox)

                Tabbox.Tabs[TabStoringIndex] = Tab
                Tabbox:UpdateCorners()

                return Tab, TabStoringIndex
            end

            Library:MakeBoxPopOut(Tabbox, {
                Enabled = Info.PopOut ~= false,
                MaxPopOutHeight = Info.MaxPopOutHeight,
                PopOutWidth = Info.PopOutWidth,

                Header = TabboxButtons,
                Children = function()
                    return { TabboxHolder }
                end,

                After = function()
                    if Tabbox.ActiveTab then
                        Tabbox.ActiveTab:Resize()
                    end
                    if IsNested then
                        ParentObj:Resize()
                    end
                end,
            })

            function Tabbox:Destroy()
                if Tabbox.PoppedOut then
                    Tabbox:SetPoppedOut(false)
                end

                Tabbox.Destroyed = true

                if Tabbox.Connections then
                    for _, Connection in Tabbox.Connections do
                        Connection:Disconnect()
                    end
                end

                for _, Tab in Tabbox.Tabs do
                    if Tab.Destroy then
                        Tab:Destroy()
                    end
                end

                if TabboxHolder then
                    TabboxHolder:Destroy()
                end

                if BoxHolder then
                    BoxHolder:Destroy()
                end
            end

            if Info.Name then
                Tab.Tabboxes[Info.Name] = Tabbox
            else
                table.insert(Tab.Tabboxes, Tabbox)
            end

            return Tabbox
        end

        Tab.AddTabbox = function(self, Info)
            if HasSubTabs then
                error(string.format("Tab '%s' uses SubTabs, add tabboxes to a subtab instead", Name))
            end

            return AddTabbox(self, Info)
        end

        --// Deprecated - Use Tab:AddTabbox instead.
        function Tab:AddLeftTabbox(Name)
            return Tab:AddTabbox({ Side = 1, Name = Name })
        end

        --// Deprecated - Use Tab:AddTabbox instead.
        function Tab:AddRightTabbox(Name)
            return Tab:AddTabbox({ Side = 2, Name = Name })
        end

        function Tab:AddGroupbox(Info)
            if HasSubTabs then
                error(string.format("Tab '%s' uses SubTabs, add groupboxes to a subtab instead", Name))
            end

            Info = Library:Validate(Info, Templates.Groupbox)

            if typeof(Info.Side) == "string" then
                local lowerSide = string.lower(Info.Side)
                if not SideIndex[lowerSide] then
                    error(string.format("Invalid side: %s", Info.Side))
                end

                Info.Side = SideIndex[lowerSide]
            end

            local BoxHolder = New("Frame", {
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 0),
                Parent = (Library.IsMobile or Info.Side == 1) and TabLeft or TabRight,
            })
            local BoxHolderList = New("UIListLayout", {
                Padding = UDim.new(0, 6),
                Parent = BoxHolder,
            })
            New("UIPadding", {
                PaddingBottom = UDim.new(0, 4),
                PaddingTop = UDim.new(0, 4),
                Parent = BoxHolder,
            })

            local GroupboxHolder

            local GroupboxTop
            local GroupboxLabel
            local GroupboxDescription

            local GroupboxContainer
            local GroupboxList

            local GroupboxCollapseArrow
            local GroupboxLine

            do
                GroupboxHolder = New("Frame", {
                    BackgroundColor3 = "BackgroundColor",
                    ClipsDescendants = true,
                    Size = UDim2.fromScale(1, 0),
                    Parent = BoxHolder,
                })
                table.insert(
                    Library.Corners,
                    New("UICorner", {
                        CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                        Parent = GroupboxHolder,
                    })
                )
                New("UIListLayout", {
                    Parent = GroupboxHolder,
                })
                Library:AddOutline(GroupboxHolder)

                GroupboxTop = New("Frame", {
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    Size = UDim2.fromScale(1, 0),
                    Parent = GroupboxHolder,
                })
                New("UIPadding", {
                    PaddingBottom = UDim.new(0, 6),
                    PaddingLeft = UDim.new(0, 6),
                    PaddingRight = UDim.new(0, 6),
                    PaddingTop = UDim.new(0, 6),
                    Parent = GroupboxTop,
                })

                Info.IconName = Info.IconName or GetOxeSemanticIcon(Info.Name, "list")
                local BoxIcon = Library:GetCustomIcon(Info.IconName)
                if BoxIcon then
                    Library:CreateIcon(BoxIcon, {
                        AnchorPoint = Vector2.new(0, 0.5),
                        ImageColor3 = BoxIcon.Custom and "WhiteColor" or "AccentColor",
                        Position = UDim2.fromScale(0, 0.5),
                        Size = UDim2.fromOffset(22, 22),
                        Parent = GroupboxTop,
                    })
                end

                local RightInset = if Info.DisableCollapsing ~= true then 22 else 0
                local TextsFrame = New("Frame", {
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    Position = UDim2.fromOffset(BoxIcon and 24 or 0, 0),
                    Size = UDim2.new(1, -RightInset - (BoxIcon and 24 or 0), 0, 0),
                    Parent = GroupboxTop,
                })
                New("UIListLayout", {
                    Parent = TextsFrame,
                })
                New("UIPadding", {
                    PaddingBottom = UDim.new(0, 3),
                    PaddingLeft = UDim.new(0, 6),
                    PaddingRight = UDim.new(0, 6),
                    PaddingTop = UDim.new(0, 3),
                    Parent = TextsFrame,
                })

                GroupboxLabel = New("TextLabel", {
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    Size = UDim2.fromScale(1, 0),
                    Text = Info.Name,
                    TextSize = 15,
                    TextWrapped = true,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = TextsFrame,
                })
                New("UIPadding", {
                    PaddingBottom = UDim.new(0, 1),
                    Parent = GroupboxLabel,
                })

                GroupboxDescription = New("TextLabel", {
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    Size = UDim2.fromScale(1, 0),
                    Text = Info.Description or "",
                    TextSize = 14,
                    TextTransparency = 0.5,
                    TextWrapped = true,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Visible = (Info.Description ~= nil),
                    Parent = TextsFrame,
                })

                GroupboxCollapseArrow = Library:CreateIcon(ArrowIcon, {
                    Visible = Info.DisableCollapsing ~= true,
                    AnchorPoint = Vector2.new(1, 0.5),
                    ImageColor3 = "WhiteColor",
                    Position = UDim2.fromScale(1, 0.5),
                    Rotation = 180,
                    Size = UDim2.fromOffset(22, 22),
                    Parent = GroupboxTop,
                }, true)

                GroupboxLine = Library:MakeLine(GroupboxHolder, {
                    LayoutOrder = 1,
                    Size = UDim2.new(1, 0, 0, 1),
                })

                GroupboxContainer = New("ScrollingFrame", {
                    AutomaticCanvasSize = Enum.AutomaticSize.None,
                    BackgroundTransparency = 1,
                    ClipsDescendants = true,
                    BorderSizePixel = 0,
                    CanvasSize = UDim2.fromOffset(0, 0),
                    LayoutOrder = 2,
                    ScrollBarImageTransparency = 1,
                    ScrollBarThickness = 0,
                    ScrollingEnabled = false,
                    Size = UDim2.fromScale(1, 0),
                    Parent = GroupboxHolder,
                })

                GroupboxList = New("UIListLayout", {
                    Padding = UDim.new(0, 8),
                    Parent = GroupboxContainer,
                })
                New("UIPadding", {
                    PaddingBottom = UDim.new(0, 7),
                    PaddingLeft = UDim.new(0, 7),
                    PaddingRight = UDim.new(0, 7),
                    PaddingTop = UDim.new(0, 7),
                    Parent = GroupboxContainer,
                })
            end

            local Groupbox: any = {
                Type = "Groupbox",

                Name = Info.Name,
                Description = Info.Description,

                Connections = {},
                Destroyed = false,

                Visible = true,
                Collapsed = false,
                MaxHeight = Info.MaxHeight,

                BoxHolder = BoxHolder,
                Holder = GroupboxHolder,
                Top = GroupboxTop,
                Container = GroupboxContainer,
                List = GroupboxList,
                Line = GroupboxLine,
                CollapseButton = GroupboxCollapseArrow,

                Tab = Tab,
                DependencyBoxes = {},
                Elements = {}
            }

            local ResizeTween
            local CollapseArrowTween

            local function RefreshBoxHolderLayout()
                -- BoxHolder already uses AutomaticSize.Y. Let its UIListLayout measure
                -- the animated GroupboxHolder directly; toggling AutomaticSize here
                -- creates an AbsoluteContentSize -> Resize -> AbsoluteContentSize loop.
                return
            end
            Groupbox.RefreshBoxHolderLayout = RefreshBoxHolderLayout

            function Groupbox:Resize(Instant: boolean?)
                if ResizeTween then
                    StopTween(ResizeTween, true)
                    ResizeTween = nil
                end

                local CanAnimate = not Instant and Groupbox.LaidOut and (Groupbox.PoppedOut or IsTabShown(Tab))
                Groupbox.LaidOut = true

                local TopSize = (GroupboxTop.AbsoluteSize.Y / Library.DPIScale)
                local ContentSize = (GroupboxList.AbsoluteContentSize.Y / Library.DPIScale) + 14
                local ContainerSize = ContentSize
                if Groupbox.PoppedOut then
                    ContainerSize = math.min(ContainerSize, GetPopOutBodyMaxHeight(Groupbox, TopSize + 1))
                elseif typeof(Groupbox.MaxHeight) == "number" then
                    ContainerSize = math.min(ContainerSize, math.max(Groupbox.MaxHeight - TopSize - 1, 0))
                end

                local NeedsScroll = ContentSize > ContainerSize + 1
                GroupboxContainer.CanvasSize = UDim2.fromOffset(0, if NeedsScroll then ContentSize else 0)
                GroupboxContainer.ScrollingEnabled = NeedsScroll

                local TargetSize = UDim2.new(1, 0, 0, if Groupbox.Collapsed then TopSize else (TopSize + 1 + ContainerSize))
                GroupboxContainer.Size = UDim2.new(1, 0, 0, ContainerSize)

                if not Groupbox.Collapsed then
                    GroupboxContainer.Visible = true
                    GroupboxLine.Visible = true
                end

                if CanAnimate and Library.Animations and Library.Animations.Groupbox and GroupboxHolder.Size ~= TargetSize then
                    local TweenInfo = Library.GroupboxTweenInfo or TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
                    local Tween = TweenService:Create(GroupboxHolder, TweenInfo, { Size = TargetSize })
                    ResizeTween = Tween

                    Tween.Completed:Once(function(PlaybackState)
                        if ResizeTween == Tween then
                            StopTween(ResizeTween, true)
                            ResizeTween = nil
                        end

                        if PlaybackState == Enum.PlaybackState.Completed then
                            GroupboxContainer.Visible = true
                            GroupboxLine.Visible = true
                        end

                        RefreshBoxHolderLayout()
                    end)

                    Tween:Play()
                else
                    GroupboxHolder.Size = TargetSize
                    GroupboxContainer.Visible = true
                    GroupboxLine.Visible = true
                    RefreshBoxHolderLayout()
                end
            end

            table.insert(Groupbox.Connections, GroupboxList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
                if Groupbox.Visible == false or Groupbox.Destroyed then
                    return
                end

                QueueResize(Groupbox)
            end))

            function Groupbox:SetDescription(Description: string | nil)
                Groupbox.Description = Description
                GroupboxDescription.Text = Description or ""
                GroupboxDescription.Visible = (Description ~= nil)

                QueueResize(Groupbox)
            end

            function Groupbox:SetCollapsed(Collapsed: boolean)
                if Info.DisableCollapsing == true then return end
                Groupbox.Collapsed = Collapsed

                if CollapseArrowTween then
                    StopTween(CollapseArrowTween, true)
                    CollapseArrowTween = nil
                end

                local TargetRotation = if Collapsed then 0 else 180

                GroupboxContainer.Visible = true
                GroupboxLine.Visible = true
                if Library.Animations and Library.Animations.Groupbox then
                    local TweenInfo = Library.GroupboxTweenInfo or TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
                    local Tween = TweenService:Create(GroupboxCollapseArrow, TweenInfo, { Rotation = TargetRotation })
                    CollapseArrowTween = Tween

                    Tween.Completed:Once(function()
                        if CollapseArrowTween == Tween then
                            StopTween(CollapseArrowTween, true)
                            CollapseArrowTween = nil
                        end
                    end)

                    Tween:Play()
                else
                    GroupboxCollapseArrow.Rotation = TargetRotation
                end

                QueueResize(Groupbox)
            end

            function Groupbox:ToggleCollapsed()
                if Info.DisableCollapsing == true then return end
                Groupbox:SetCollapsed(not Groupbox.Collapsed)
            end

            function Groupbox:SetMaxHeight(MaxHeight: number?)
                if MaxHeight ~= nil then
                    assert(typeof(MaxHeight) == "number", "MaxHeight must be a number or nil")
                    assert(MaxHeight > 0, "MaxHeight must be higher than 0")
                end

                Groupbox.MaxHeight = MaxHeight
                QueueResize(Groupbox)
            end

            Library:MakeBoxPopOut(Groupbox, {
                Enabled = Info.PopOut ~= false,
                MaxPopOutHeight = Info.MaxPopOutHeight,
                PopOutWidth = Info.PopOutWidth,

                Header = GroupboxTop,
                Children = function()
                    local Children = {}
                    for _, Child in BoxHolder:GetChildren() do
                        if Child:IsA("GuiObject") and Child ~= Groupbox.PopOutPlaceholder then
                            table.insert(Children, Child)
                        end
                    end
                    return Children
                end,

                Before = function()
                    GroupboxCollapseArrow.Visible = false
                end,
                After = function()
                    GroupboxCollapseArrow.Visible = Info.DisableCollapsing ~= true
                    QueueResize(Groupbox)
                end
            })

            function Groupbox:Destroy()
                if Groupbox.PoppedOut then
                    Groupbox:SetPoppedOut(false)
                end

                Groupbox.Destroyed = true

                if ResizeTween then
                    StopTween(ResizeTween, true)
                    ResizeTween = nil
                end

                if CollapseArrowTween then
                    StopTween(CollapseArrowTween, true)
                    CollapseArrowTween = nil
                end

                if Groupbox.Connections then
                    for _, Connection in Groupbox.Connections do
                        Connection:Disconnect()
                    end
                end

                for Index = #Groupbox.Elements, 1, -1 do
                    local Element = Groupbox.Elements[Index]
                    if Element and Element.Destroy then
                        pcall(Element.Destroy, Element)
                    end
                end
                table.clear(Groupbox.Elements)

                for Index = #Groupbox.DependencyBoxes, 1, -1 do
                    local SubDepbox = Groupbox.DependencyBoxes[Index]
                    if SubDepbox and SubDepbox.Destroy then
                        pcall(SubDepbox.Destroy, SubDepbox)
                    end
                end
                table.clear(Groupbox.DependencyBoxes)

                if GroupboxHolder then
                    GroupboxHolder:Destroy()
                end

                if BoxHolder then
                    BoxHolder:Destroy()
                end
            end

            function Groupbox:SetVisible(Visible: boolean)
                Groupbox.Visible = Visible
                BoxHolder.Visible = Visible
                SyncPopOutVisibility(Groupbox)

                if Visible == true and Library.Searching then
                    QueueSearchUpdate()
                end
            end

            function Groupbox:Show()
                Groupbox:SetVisible(true)
            end

            function Groupbox:Hide()
                Groupbox:SetVisible(false)
            end

            if Info.DisableCollapsing ~= true then
                GroupboxCollapseArrow.Activated:Connect(function()
                    Groupbox:ToggleCollapsed()
                end)
            end

            Groupbox.AddTabbox = AddTabbox
            setmetatable(Groupbox, BaseGroupbox)

            QueueResize(Groupbox)
            Tab.Groupboxes[Info.Name] = Groupbox

            if Info.Visible == false then
                Groupbox:Hide()
            end

            if Info.DisableCollapsing ~= true and Info.Collapsed == true then
                Groupbox:SetCollapsed(true)
            end

            return Groupbox
        end

        --// Deprecated - Use Tab:AddGroupbox instead.
        function Tab:AddLeftGroupbox(Name, IconName, Visible, Collapsed, DisableCollapsing)
            return Tab:AddGroupbox({ Side = 1, Name = Name, IconName = IconName, Visible = Visible, Collapsed = Collapsed, DisableCollapsing = DisableCollapsing })
        end

        --// Deprecated - Use Tab:AddGroupbox instead.
        function Tab:AddRightGroupbox(Name, IconName, Visible, Collapsed, DisableCollapsing)
            return Tab:AddGroupbox({ Side = 2, Name = Name, IconName = IconName, Visible = Visible, Collapsed = Collapsed, DisableCollapsing = DisableCollapsing })
        end

        local function IsActive()
            if ParentTab then
                return ParentTab.ActiveSubTab == Tab
            end

            return Library.ActiveTab == Tab
        end

        function Tab:Hover(Hovering)
            if IsActive() then
                return
            end

            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextTransparency = Hovering and 0.25 or 0.5,
            }):Play()
            if TabIcon then
                TweenIcon(TabIcon, { ImageTransparency = Hovering and 0.25 or 0.5 })
            end
        end

        function Tab:UpdateTabInfo()
            local SubTab = Tab.ActiveSubTab
            if SubTab then
                local Title = string.format('<font transparency="0.5">%s /</font> <b>%s</b>', Name, SubTab.Name)
                Window:ShowTabInfo(Title, SubTab.Description or Description)
            elseif Description then
                Window:ShowTabInfo(Name, Description)
            else
                Window:HideTabInfo()
            end
        end

        local function SetButtonActive(Active: boolean)
            if TabStroke then
                local StrokeTween = TweenService:Create(TabStroke, Library.TweenInfo, {
                    Color = Active and Library.Scheme.AccentColor or Library.Scheme.OutlineColor,
                })

                local Connection; Connection = StrokeTween.Completed:Connect(function(PlaybackState)
                    Connection:Disconnect()
                    if PlaybackState ~= Enum.PlaybackState.Completed or not Library.Registry[TabStroke] then
                        return
                    end

                    TabStroke.Color = Library.Registry[TabStroke].Color()
                end)

                StrokeTween:Play()
            else
                TweenService:Create(TabButton, Library.TweenInfo, {
                    BackgroundTransparency = Active and 0 or 1,
                }):Play()
            end
            if TabIndicator then
                TweenService:Create(TabIndicator, Library.TweenInfo, {
                    BackgroundTransparency = Active and 0 or 1,
                }):Play()
            end
            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextTransparency = Active and 0 or 0.5,
            }):Play()
            if TabIcon then
                TweenIcon(TabIcon, { ImageTransparency = Active and 0 or 0.5 })
            end
        end

        function Tab:Show(KeepParent: boolean?)
            if ParentTab then
                if ParentTab.ActiveSubTab == Tab then
                    if not KeepParent and Library.ActiveTab ~= ParentTab then
                        ParentTab:Show()
                    end

                    return
                end

                local ParentActive = Library.ActiveTab == ParentTab
                if ParentTab.ActiveSubTab then
                    ParentTab.ActiveSubTab:Hide()
                end

                ParentTab.ActiveSubTab = Tab
                ParentTab.Sides = Tab.Sides
                SetButtonActive(true)

                if ParentActive then
                    FlushTabLayout(Tab)
                    Library:PlayTabAnimation(Tab, true, nil, ParentTab.PreviousSubTab)
                    Tab:RefreshSides()
                    ParentTab:UpdateTabInfo()

                    if Library.Searching then
                        Library:UpdateSearch(Library.SearchText)
                    end
                else
                    TabContainer.Position = UDim2.fromScale(0, 0)
                    TabContainer.GroupTransparency = 0
                    TabTransitionScale.Scale = 1
                    TabContainer.Visible = true
                    Tab:RefreshSides()

                    if not KeepParent then
                        ParentTab:Show()
                    end
                end

                return
            end

            if Library.ActiveTab == Tab then
                return
            end

            if Library.ActiveTab then
                Library.ActiveTab:Hide()
            end

            SetButtonActive(true)
            Tab:UpdateTabInfo()

            Library.ActiveTab = Tab
            FlushTabLayout(Tab)

            Library:PlayTabAnimation(Tab, true)
            Tab:RefreshSides()

            if Library.Searching then
                Library:UpdateSearch(Library.SearchText)
            end
        end

        function Tab:Hide()
            SetButtonActive(false)

            if ParentTab then
                Library:PlayTabAnimation(Tab, false)

                ParentTab.PreviousSubTab = Tab
                if ParentTab.ActiveSubTab == Tab then
                    ParentTab.ActiveSubTab = nil
                    ParentTab.Sides = {}
                end

                return
            end

            Library:PlayTabAnimation(Tab, false)
            Window:HideTabInfo()

            Library.PreviousTab = Tab
            Library.ActiveTab = nil
        end

        function Tab:SetVisible(Visible: boolean)
            TabButton.Visible = Visible

            if Visible or not IsActive() then
                return
            end

            Tab:Hide()

            if ParentTab then
                for _, SubTab in ParentTab.SubTabs do
                    if SubTab ~= Tab and SubTab.Button.Visible then
                        SubTab:Show()
                        break
                    end
                end
            end
        end

        function Tab:AddSubTab(...)
            if not HasSubTabs then
                error(string.format("Tab '%s' was not created with SubTabs = true", Name))
            end

            local SubTab = CreateTab(Tab, ...)
            Tab.SubTabCount += 1
            table.insert(Tab.SubTabs, SubTab)

            if not Tab.ActiveSubTab then
                SubTab:Show(true)
            end

            return SubTab
        end

        function Tab:SetOrder(NewOrder: number)
            Order = NewOrder
            TabButton.LayoutOrder = Order
        end

        function Tab:SetTooltip(Text: string?)
            Tab.Tooltip = Text

            if Tab.TooltipTable then
                Tab.TooltipTable:Destroy()
                Tab.TooltipTable = nil
            end

            if typeof(Text) == "string" then
                Tab.TooltipTable = Library:AddTooltip(Text, nil, TabButton)
            end
        end

        function Tab:Destroy()
            Tab.Destroyed = true

            local DetachedEntry = Library.DetachedTabs and Library.DetachedTabs[Tab]
            if DetachedEntry and DetachedEntry.Close then
                pcall(DetachedEntry.Close)
            end

            if Tab.Connections then
                for _, Connection in Tab.Connections do
                    Connection:Disconnect()
                end
            end

            if Tab.TooltipTable then
                Tab.TooltipTable:Destroy()
                Tab.TooltipTable = nil
            end

            for _, Groupbox in Tab.Groupboxes do
                if Groupbox.Destroy then
                    Groupbox:Destroy()
                end
            end
            table.clear(Tab.Groupboxes)

            for _, Tabbox in Tab.Tabboxes do
                if Tabbox.Destroy then
                    Tabbox:Destroy()
                end
            end
            table.clear(Tab.Tabboxes)

            for _, DepGroupbox in Tab.DependencyGroupboxes do
                if DepGroupbox.Destroy then
                    DepGroupbox:Destroy()
                end
            end

            for Index = #Tab.SubTabs, 1, -1 do
                local SubTab = Tab.SubTabs[Index]
                if SubTab and not SubTab.Destroyed then
                    SubTab:Destroy()
                end
            end
            table.clear(Tab.SubTabs)

            if ParentTab then
                local SubIndex = table.find(ParentTab.SubTabs, Tab)
                if SubIndex then
                    table.remove(ParentTab.SubTabs, SubIndex)
                end

                if ParentTab.ActiveSubTab == Tab then
                    ParentTab.ActiveSubTab = nil
                    ParentTab.Sides = {}

                    local NextSubTab = ParentTab.SubTabs[1]
                    if NextSubTab then
                        NextSubTab:Show(true)
                    end

                    if Library.ActiveTab == ParentTab then
                        ParentTab:UpdateTabInfo()
                    end
                end
            end

            if TabContainer then
                TabContainer:Destroy()
            end

            if TabButton then
                for Index, Entry in Library.TabButtons do
                    if typeof(Entry) == "table" and Entry.Button == TabButton then
                        table.remove(Library.TabButtons, Index)
                        break
                    end
                end

                TabButton:Destroy()
            end

            Library.Tabs[TabKey] = nil
            if Library.RefreshWindowDeck then
                task.defer(Library.RefreshWindowDeck)
            end
        end

        --// Execution \\--
        if typeof(Tooltip) == "string" then
            Tab.TooltipTable = Library:AddTooltip(Tooltip, nil, TabButton)
        end

        if not ParentTab and not Library.ActiveTab then
            Tab:Show()
        end

        TabButton.MouseEnter:Connect(function()
            Tab:Hover(true)
        end)
        TabButton.MouseLeave:Connect(function()
            Tab:Hover(false)
        end)
        TabButton.Activated:Connect(function()
            Tab:Show()
        end)

        Library.Tabs[TabKey] = Tab
        Library.QuickOrder = (Library.QuickOrder or 0) + 1
        Tab.QuickIndex, Tab.QuickName = Library.QuickOrder, Name
        Tab.QuickIcon = Icon
        if Library.RefreshWindowDeck then
            task.defer(Library.RefreshWindowDeck)
        end

        return Tab
    end

    function Window:AddPreviewer(Info)
        assert(typeof(Info) == "table", "Previewer info must be a table")
        assert(ScreenGui and MainFrame, "Previewer requires an active Oxe window")

        Library.StandalonePreviewers = Library.StandalonePreviewers or {}

        local Config = table.clone(Info)
        local Player = Config.Player
        if typeof(Player) == "string" then
            Player = Players:FindFirstChild(Player)
        end
        if Player == nil and Config.Object == nil and Config.UseLocalPlayer ~= false then
            Player = LocalPlayer
        end

        local Width = math.clamp(tonumber(Config.Width) or 244, 210, 520)
        local Height = math.clamp(tonumber(Config.Height) or 176, 160, 620)
        local HeaderHeight = math.clamp(tonumber(Config.HeaderHeight) or 26, 24, 42)
        local Dock = string.lower(tostring(Config.Dock or "right")):gsub("[%s_%-]", "")
        local FollowWindow = Config.FollowWindowVisibility ~= false
        local Mode = string.lower(tostring(Config.Mode or "default"))
        if Mode ~= "default" and Mode ~= "toggle" and Mode ~= "button" then
            Mode = "default"
        end

        local Preview = {
            Type = "Previewer",
            IsPreviewer = true,
            Destroyed = false,
            Visible = false,
            Player = Player,
            Model = nil,
            SourceObject = Config.Object,
            Connections = {},
            OverlayItems = {},
            TextItems = {},
            Badges = {},
            Images = {},
            Bars = {},
            CustomConnections = {},
            HealthConnections = {},
            SpinEnabled = Config.Spin ~= false,
            SpinSpeed = tonumber(Config.SpinSpeed) or 0.7,
            SpinAngle = 0,
            IdleAnimationId = Config.IdleAnimationId or "rbxassetid://180435571",
            Dock = Dock,
            Width = Width,
            Height = Height,
            Mode = Mode,
            FollowWindowVisibility = FollowWindow,
            WindowSyncToken = 0,
            WindowSyncTween = nil,
            WindowClosingForMain = false,
            LoadToken = 0,
            VisibilityToken = 0,
            VisibilityTween = nil,
            VisibilityScaleTween = nil,
            HealthDisplayTween = nil,
            HealthDemoToken = 0,
            HealthDemoActive = false,
            OverlayCount = 0,
            ESPEnabled = Config.ESPEnabled ~= false,
            BoxEnabled = Config.ShowBox ~= false,
            HealthEnabled = Config.ShowHealth ~= false,
            NameEnabled = Config.ShowName ~= false,
            DistanceEnabled = Config.ShowDistance == true,
            ProjectedVisible = false,
        }

        local PanelRadius = math.clamp(math.floor((tonumber(Library.CornerRadius) or 8) / 2), 3, 5)
        local Panel = New("CanvasGroup", {
            Name = "OxeStandalonePreview",
            AnchorPoint = Vector2.zero,
            BackgroundColor3 = "BackgroundColor",
            BackgroundTransparency = 0,
            BorderSizePixel = 0,
            ClipsDescendants = true,
            GroupTransparency = 1,
            Position = UDim2.fromOffset(16, 70),
            Size = UDim2.fromOffset(Width, Height),
            Visible = false,
            ZIndex = 12400,
            Parent = ScreenGui,
        })
        Preview.Frame = Panel
        New("UICorner", { CornerRadius = UDim.new(0, PanelRadius), Parent = Panel })
        local PanelOutline, PanelShadowOutline = Library:AddOutline(Panel)
        PanelOutline.Transparency = 1
        PanelShadowOutline.Transparency = 1
        Preview.PanelOutline = PanelOutline
        Preview.PanelShadowOutline = PanelShadowOutline
        local OutlineTweens = {}
        local function CancelOutlineTweens()
            for _, Tween in ipairs(OutlineTweens) do
                pcall(Tween.Cancel, Tween)
            end
            table.clear(OutlineTweens)
        end
        local function SetOutlineTransparency(Value)
            CancelOutlineTweens()
            PanelOutline.Transparency = Value
            PanelShadowOutline.Transparency = Value
        end
        local function TweenOutlineTransparency(Value, Motion)
            CancelOutlineTweens()
            for _, Stroke in ipairs({ PanelOutline, PanelShadowOutline }) do
                local Tween = TweenService:Create(Stroke, Motion, { Transparency = Value })
                table.insert(OutlineTweens, Tween)
                Tween.Completed:Once(function()
                    local Index = table.find(OutlineTweens, Tween)
                    if Index then table.remove(OutlineTweens, Index) end
                end)
                Tween:Play()
            end
        end
        Preview.CancelOutlineTweens = CancelOutlineTweens
        Preview.SetOutlineTransparency = SetOutlineTransparency
        Preview.TweenOutlineTransparency = TweenOutlineTransparency
        local PanelScale = New("UIScale", { Scale = 0.97, Parent = Panel })
        Preview.PanelScale = PanelScale

        local Header = New("Frame", {
            Active = true,
            BackgroundColor3 = "MainColor",
            BackgroundTransparency = 0.36,
            BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, HeaderHeight),
            ZIndex = 12401,
            Parent = Panel,
        })
        Preview.Header = Header
        local HeaderMark = New("Frame", {
            AnchorPoint = Vector2.new(0, 0.5),
            BackgroundColor3 = "AccentColor",
            BackgroundTransparency = 0.04,
            Position = UDim2.fromOffset(10, HeaderHeight / 2),
            Size = UDim2.fromOffset(5, 5),
            ZIndex = 12403,
            Parent = Header,
        })
        New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = HeaderMark })
        local HeaderTitle = New("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(22, 0),
            Size = UDim2.new(1, -62, 1, 0),
            Text = tostring(Config.Title or "ESP Preview"),
            TextColor3 = "FontColor",
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 12403,
            Parent = Header,
        })
        Preview.HeaderTitle = HeaderTitle

        local Close = New("TextButton", {
            AnchorPoint = Vector2.new(1, 0.5),
            AutoButtonColor = false,
            BackgroundColor3 = "MainColor",
            BackgroundTransparency = 1,
            Position = UDim2.new(1, -6, 0.5, 0),
            Size = UDim2.fromOffset(21, 21),
            Text = "×",
            TextColor3 = "FontColor",
            TextSize = 17,
            TextTransparency = 0.42,
            ZIndex = 12404,
            Parent = Header,
        })
        New("UICorner", { CornerRadius = UDim.new(0, 3), Parent = Close })
        Close.MouseEnter:Connect(function()
            TweenService:Create(Close, Library.TweenInfo, {
                BackgroundTransparency = 0.12,
                TextTransparency = 0,
            }):Play()
        end)
        Close.MouseLeave:Connect(function()
            TweenService:Create(Close, Library.TweenInfo, {
                BackgroundTransparency = 1,
                TextTransparency = 0.42,
            }):Play()
        end)

        local Body = New("Frame", {
            BackgroundColor3 = "MainColor",
            BackgroundTransparency = 0.08,
            BorderSizePixel = 0,
            ClipsDescendants = true,
            Position = UDim2.fromOffset(1, HeaderHeight),
            Size = UDim2.new(1, -2, 1, -HeaderHeight - 1),
            ZIndex = 12401,
            Parent = Panel,
        })
        Preview.Body = Body
        local Viewport = New("ViewportFrame", {
            BackgroundColor3 = Config.ViewportBackground or Color3.fromRGB(12, 13, 16),
            BackgroundTransparency = 0,
            BorderSizePixel = 0,
            Size = UDim2.fromScale(1, 1),
            Ambient = Config.Ambient or Color3.fromRGB(178, 178, 188),
            LightColor = Config.LightColor or Color3.fromRGB(255, 255, 255),
            LightDirection = Vector3.new(-1, -1, -1),
            ZIndex = 12402,
            Parent = Body,
        })
        Preview.ViewportFrame = Viewport
        local World = Instance.new("WorldModel")
        World.Name = "PreviewWorld"
        World.Parent = Viewport
        Preview.WorldModel = World

        local Camera = Instance.new("Camera")
        Camera.FieldOfView = math.clamp(tonumber(Config.FieldOfView) or 34, 20, 65)
        Camera.Parent = Viewport
        Viewport.CurrentCamera = Camera
        Preview.Camera = Camera

        local BuiltinOverlay = New("Frame", {
            Name = "LegacyBuiltinESPOverlay",
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Visible = false,
            ZIndex = 12420,
            Parent = Body,
        })
        local Overlay = New("Frame", {
            Name = "CustomESPOverlay",
            BackgroundTransparency = 1,
            ClipsDescendants = true,
            Size = UDim2.fromScale(1, 1),
            ZIndex = 12440,
            Parent = Body,
        })
        Preview.Overlay = Overlay
        Preview.CustomOverlay = Overlay
        Preview.BuiltinOverlay = BuiltinOverlay

        local BoxHeight = math.max(70, Height - HeaderHeight - 64)
        local BoxWidth = math.clamp(math.floor(BoxHeight * 0.43), 40, 82)
        local BoxX = UDim2.new(0.5, -math.floor(BoxWidth / 2), 0.5, 0)
        local BoxY = -math.floor(BoxHeight / 2)

        local ESPBox = New("Frame", {
            BackgroundTransparency = 1,
            Position = UDim2.new(BoxX.X.Scale, BoxX.X.Offset, BoxX.Y.Scale, BoxY),
            Size = UDim2.fromOffset(BoxWidth, BoxHeight),
            ZIndex = 12423,
            Parent = BuiltinOverlay,
        })
        local BoxStroke = New("UIStroke", {
            Color = Config.BoxColor or Color3.fromRGB(245, 246, 248),
            Transparency = math.clamp(tonumber(Config.BoxTransparency) or 0, 0, 1),
            Thickness = math.clamp(tonumber(Config.BoxThickness) or 1, 1, 2),
            Parent = ESPBox,
        })
        Preview.ESPBox = ESPBox
        Preview.BoxStroke = BoxStroke

        local HealthBack = New("Frame", {
            AnchorPoint = Vector2.new(1, 0),
            BackgroundColor3 = Color3.fromRGB(34, 36, 40),
            BackgroundTransparency = 0.06,
            Position = UDim2.new(BoxX.X.Scale, BoxX.X.Offset - 7, BoxX.Y.Scale, BoxY),
            Size = UDim2.fromOffset(4, BoxHeight),
            ZIndex = 12423,
            Parent = BuiltinOverlay,
        })
        local HealthFill = New("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = Color3.new(1, 1, 1),
            BorderSizePixel = 0,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.fromScale(1, 1),
            ZIndex = 12424,
            Parent = HealthBack,
        })
        New("UIGradient", {
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(74, 205, 119)),
                ColorSequenceKeypoint.new(0.5, Color3.fromRGB(239, 205, 75)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(226, 75, 79)),
            }),
            Rotation = 90,
            Parent = HealthFill,
        })
        Preview.HealthBack = HealthBack
        Preview.HealthFill = HealthFill
        local HealthDriver = Instance.new("NumberValue")
        HealthDriver.Name = "OxePreviewHealthValue"
        HealthDriver.Value = tonumber(Config.Health) or 100
        HealthDriver.Parent = Panel
        Preview.HealthDriver = HealthDriver

        local NameLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.new(BoxX.X.Scale, BoxX.X.Offset - 2, BoxX.Y.Scale, BoxY - 21),
            Size = UDim2.new(0, BoxWidth + 4, 0, 18),
            Text = tostring(Config.NameText or (Player and Player.DisplayName) or "Preview Player"),
            TextColor3 = Config.NameColor or Color3.fromRGB(245, 245, 248),
            TextSize = 11,
            TextStrokeColor3 = Color3.fromRGB(0, 0, 0),
            TextStrokeTransparency = 0.28,
            TextXAlignment = Enum.TextXAlignment.Center,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 12425,
            Parent = BuiltinOverlay,
        })
        Preview.NameLabel = NameLabel

        local HealthText = New("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.new(BoxX.X.Scale, BoxX.X.Offset - 2, BoxX.Y.Scale, BoxY + BoxHeight + 2),
            Size = UDim2.new(0, BoxWidth + 4, 0, 15),
            Text = "100 / 100",
            TextColor3 = Config.HealthTextColor or Color3.fromRGB(220, 224, 230),
            TextSize = 9,
            TextStrokeColor3 = Color3.new(0, 0, 0),
            TextStrokeTransparency = 0.3,
            TextXAlignment = Enum.TextXAlignment.Center,
            ZIndex = 12425,
            Parent = BuiltinOverlay,
        })
        Preview.HealthText = HealthText
        local HealthValueLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(2, 2),
            Size = UDim2.fromOffset(26, 12),
            Text = "100",
            TextColor3 = Config.HealthTextColor or Color3.fromRGB(225, 229, 235),
            TextSize = 8,
            TextStrokeColor3 = Color3.new(0, 0, 0),
            TextStrokeTransparency = 0.25,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 12425,
            Parent = BuiltinOverlay,
        })
        Preview.HealthValueLabel = HealthValueLabel

        local DistanceLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.new(BoxX.X.Scale, BoxX.X.Offset - 2, BoxX.Y.Scale, BoxY + BoxHeight + 16),
            Size = UDim2.new(0, BoxWidth + 4, 0, 14),
            Text = tostring(Config.DistanceText or ""),
            TextColor3 = Config.DistanceColor or Color3.fromRGB(192, 198, 207),
            TextSize = 9,
            TextStrokeColor3 = Color3.new(0, 0, 0),
            TextStrokeTransparency = 0.35,
            TextXAlignment = Enum.TextXAlignment.Center,
            ZIndex = 12425,
            Parent = BuiltinOverlay,
        })
        Preview.DistanceLabel = DistanceLabel

        local Hint = New("TextLabel", {
            BackgroundTransparency = 1,
            AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.new(0, 8, 1, -6),
            Size = UDim2.new(1, -16, 0, 14),
            Text = tostring(Config.Hint or ""),
            TextColor3 = "FontColor",
            TextSize = 9,
            TextTransparency = 0.58,
            TextXAlignment = Enum.TextXAlignment.Left,
            Visible = Config.Hint ~= nil and tostring(Config.Hint) ~= "",
            ZIndex = 12426,
            Parent = Overlay,
        })
        Preview.Hint = Hint

        local function SetESPVisibility()
            -- Oxe provides the viewport and an empty overlay host. It deliberately does
            -- not draw its own ESP; user ESP code is bound through Preview:BindESP().
            ESPBox.Visible = false
            HealthBack.Visible = false
            HealthText.Visible = false
            HealthValueLabel.Visible = false
            NameLabel.Visible = false
            DistanceLabel.Visible = false
            BuiltinOverlay.Visible = false
            Overlay.Visible = Preview.ESPEnabled ~= false
        end

        local function UpdateESPProjection()
            local Model = Preview.Model
            local ViewSize = Viewport.AbsoluteSize
            if not Model or not Model.Parent or ViewSize.X <= 1 or ViewSize.Y <= 1 then
                if Preview.ProjectedVisible then
                    Preview.ProjectedVisible = false
                    SetESPVisibility()
                end
                return
            end

            local Success, BoundsCFrame, BoundsSize = pcall(function()
                return Model:GetBoundingBox()
            end)
            if not Success then
                return
            end

            local Half = BoundsSize * 0.5
            local FocalLength = (ViewSize.Y * 0.5) / math.tan(math.rad(Camera.FieldOfView) * 0.5)
            local CenterX = ViewSize.X * 0.5
            local CenterY = ViewSize.Y * 0.5
            local MinX, MinY = math.huge, math.huge
            local MaxX, MaxY = -math.huge, -math.huge
            local VisibleCorners = 0

            for XSign = -1, 1, 2 do
                for YSign = -1, 1, 2 do
                    for ZSign = -1, 1, 2 do
                        local WorldCorner = BoundsCFrame:PointToWorldSpace(Vector3.new(
                            Half.X * XSign,
                            Half.Y * YSign,
                            Half.Z * ZSign
                        ))
                        local CameraPoint = Camera.CFrame:PointToObjectSpace(WorldCorner)
                        local Depth = -CameraPoint.Z
                        if Depth > 0.05 then
                            local ScreenX = CenterX + (CameraPoint.X / Depth) * FocalLength
                            local ScreenY = CenterY - (CameraPoint.Y / Depth) * FocalLength
                            MinX = math.min(MinX, ScreenX)
                            MinY = math.min(MinY, ScreenY)
                            MaxX = math.max(MaxX, ScreenX)
                            MaxY = math.max(MaxY, ScreenY)
                            VisibleCorners += 1
                        end
                    end
                end
            end

            if VisibleCorners == 0 or MinX == math.huge then
                if Preview.ProjectedVisible then
                    Preview.ProjectedVisible = false
                    SetESPVisibility()
                end
                return
            end

            if MaxX < 0 or MaxY < 0 or MinX > ViewSize.X or MinY > ViewSize.Y then
                if Preview.ProjectedVisible then
                    Preview.ProjectedVisible = false
                    SetESPVisibility()
                end
                return
            end
            local BoxPadding = math.clamp(tonumber(Config.BoxPadding) or 1, 0, 6)
            MinX = math.clamp(MinX - BoxPadding, 0, ViewSize.X)
            MinY = math.clamp(MinY - BoxPadding, 0, ViewSize.Y)
            MaxX = math.clamp(MaxX + BoxPadding, 0, ViewSize.X)
            MaxY = math.clamp(MaxY + BoxPadding, 0, ViewSize.Y)
            local WidthNow = math.max(2, MaxX - MinX)
            local HeightNow = math.max(2, MaxY - MinY)
            local LabelWidth = math.clamp(WidthNow + 12, 44, math.max(44, ViewSize.X - 8))
            local LabelX = math.clamp(MinX - (LabelWidth - WidthNow) * 0.5, 2, math.max(2, ViewSize.X - LabelWidth - 2))

            ESPBox.Position = UDim2.fromOffset(MinX, MinY)
            ESPBox.Size = UDim2.fromOffset(WidthNow, HeightNow)
            HealthBack.Position = UDim2.fromOffset(math.max(4, MinX - 6), MinY)
            HealthBack.Size = UDim2.fromOffset(4, HeightNow)
            HealthValueLabel.Position = UDim2.fromOffset(math.max(1, MinX - 33), math.max(0, MinY - 1))
            HealthValueLabel.Size = UDim2.fromOffset(25, 12)
            NameLabel.Position = UDim2.fromOffset(LabelX, math.max(1, MinY - 17))
            NameLabel.Size = UDim2.fromOffset(LabelWidth, 14)
            HealthText.Position = UDim2.fromOffset(LabelX, math.min(ViewSize.Y - 13, MaxY + 1))
            HealthText.Size = UDim2.fromOffset(LabelWidth, 12)
            DistanceLabel.Position = UDim2.fromOffset(LabelX, math.min(ViewSize.Y - 12, MaxY + 13))
            DistanceLabel.Size = UDim2.fromOffset(LabelWidth, 11)

            if not Preview.ProjectedVisible then
                Preview.ProjectedVisible = true
                SetESPVisibility()
            end
        end
        Preview.UpdateESPProjection = UpdateESPProjection

        local function UpdateName(Text)
            NameLabel.Text = tostring(Text or "")
        end

        function Preview:SetTitle(Text)
            HeaderTitle.Text = tostring(Text or "")
        end

        function Preview:SetName(Text)
            UpdateName(Text)
        end

        function Preview:SetDistance(Value)
            if typeof(Value) == "number" then
                DistanceLabel.Text = string.format("%d studs", math.max(0, math.floor(Value + 0.5)))
            else
                DistanceLabel.Text = tostring(Value or "")
            end
            self.DistanceEnabled = DistanceLabel.Text ~= ""
            SetESPVisibility()
        end

        function Preview:SetStatus(Text)
            Hint.Text = tostring(Text or "")
            Hint.Visible = Hint.Text ~= ""
            return self
        end

        local function ApplyHealthVisual(Value)
            local Maximum = math.max(tonumber(Preview.MaxHealth) or 100, 0.0001)
            local Current = math.clamp(tonumber(Value) or 0, 0, Maximum)
            local Ratio = Current / Maximum
            HealthFill.Size = UDim2.fromScale(1, Ratio)
            HealthText.Text = string.format("%d%%", math.floor(Ratio * 100 + 0.5))
            if Preview.HealthValueLabel then
                Preview.HealthValueLabel.Text = string.format("%d", math.floor(Current + 0.5))
            end
            -- Keep the preview dummy's Humanoid in sync so a user's own ESP can read it.
            local DummyHumanoid = Preview.Model and Preview.Model:FindFirstChildOfClass("Humanoid")
            if DummyHumanoid then
                pcall(function()
                    if math.abs(DummyHumanoid.MaxHealth - Maximum) > 0.001 then
                        DummyHumanoid.MaxHealth = Maximum
                    end
                    if math.abs(DummyHumanoid.Health - Current) > 0.05 then
                        DummyHumanoid.Health = Current
                    end
                end)
            end
        end
        local HealthDriverConnection = HealthDriver:GetPropertyChangedSignal("Value"):Connect(ApplyHealthVisual)
        table.insert(Preview.Connections, HealthDriverConnection)

        function Preview:SetHealth(Value, Maximum, AnimationOptions)
            if self.HealthDemoActive then
                self:StopHealthDemo(true)
            end
            Maximum = math.max(tonumber(Maximum) or 100, 0.0001)
            Value = math.clamp(tonumber(Value) or 0, 0, Maximum)
            self.Health = Value
            self.MaxHealth = Maximum
            if self.HealthDisplayTween then
                pcall(self.HealthDisplayTween.Cancel, self.HealthDisplayTween)
                self.HealthDisplayTween = nil
            end
            local Animate = Config.AnimateHealth ~= false
            local Duration = tonumber(Config.HealthTweenTime) or 0.32
            local EasingStyle = Enum.EasingStyle.Quart
            local EasingDirection = Enum.EasingDirection.Out
            if typeof(AnimationOptions) == "boolean" then
                Animate = AnimationOptions
            elseif typeof(AnimationOptions) == "number" then
                Duration = AnimationOptions
            elseif typeof(AnimationOptions) == "table" then
                if AnimationOptions.Animate ~= nil then Animate = AnimationOptions.Animate == true end
                Duration = tonumber(AnimationOptions.Duration) or Duration
                if typeof(AnimationOptions.EasingStyle) == "EnumItem" then EasingStyle = AnimationOptions.EasingStyle end
                if typeof(AnimationOptions.EasingDirection) == "EnumItem" then EasingDirection = AnimationOptions.EasingDirection end
            end
            Duration = math.clamp(Duration, 0.05, 4)
            HealthDriver.Value = math.clamp(HealthDriver.Value, 0, Maximum)
            if Animate and Panel and Panel.Parent then
                local Tween = TweenService:Create(HealthDriver, TweenInfo.new(Duration, EasingStyle, EasingDirection), { Value = Value })
                self.HealthDisplayTween = Tween
                Tween.Completed:Once(function()
                    if self.HealthDisplayTween == Tween then self.HealthDisplayTween = nil end
                end)
                Tween:Play()
            else
                HealthDriver.Value = Value
                ApplyHealthVisual(Value)
            end
            return self
        end

        function Preview:SetHealthAnimation(Enabled, Duration)
            Config.AnimateHealth = Enabled == true
            if Duration ~= nil then Config.HealthTweenTime = math.clamp(tonumber(Duration) or 0.32, 0.05, 4) end
            return self
        end

        function Preview:PlayHealthDemo(Options)
            Options = typeof(Options) == "table" and Options or {}
            -- Do not restore a live player's health while replacing the preview demo.
            self:StopHealthDemo(true)
            self.HealthDemoToken += 1
            local Token = self.HealthDemoToken
            self.HealthDemoActive = true

            local Maximum = math.max(tonumber(Options.MaxHealth) or tonumber(self.MaxHealth) or 100, 1)
            local StartValue = math.clamp(tonumber(Options.StartHealth) or Maximum, 0, Maximum)
            local DamageValue = math.clamp(tonumber(Options.DamageTo) or 0, 0, Maximum)
            local HealValue = math.clamp(tonumber(Options.HealTo) or Maximum, 0, Maximum)
            local DamageDuration = math.clamp(tonumber(Options.DamageDuration) or 0.72, 0.12, 4)
            local HealDuration = math.clamp(tonumber(Options.HealDuration) or 0.92, 0.12, 5)
            local Pause = math.clamp(tonumber(Options.Pause) or 0.10, 0, 2)
            local Repeat = Options.Repeat ~= false

            if self.HealthDisplayTween then
                pcall(self.HealthDisplayTween.Cancel, self.HealthDisplayTween)
                self.HealthDisplayTween = nil
            end
            self.MaxHealth = Maximum
            self.Health = StartValue
            HealthDriver.Value = StartValue
            ApplyHealthVisual(StartValue)

            local function IsCurrent()
                return not self.Destroyed and self.HealthDemoActive and self.HealthDemoToken == Token
            end

            local function WaitFor(seconds)
                local Elapsed = 0
                while Elapsed < seconds and IsCurrent() do
                    Elapsed += RunService.Heartbeat:Wait()
                end
            end

            local function AnimateHealthTo(Target, Duration)
                local From = math.clamp(HealthDriver.Value, 0, Maximum)
                local Started = os.clock()
                while IsCurrent() do
                    local Alpha = math.clamp((os.clock() - Started) / Duration, 0, 1)
                    -- Smoothstep interpolation is evaluated every Heartbeat, not by an
                    -- independently cancellable property tween.
                    local Eased = Alpha * Alpha * (3 - 2 * Alpha)
                    local Value = From + (Target - From) * Eased
                    self.Health = Value
                    HealthDriver.Value = Value
                    if Alpha >= 1 then
                        break
                    end
                    RunService.Heartbeat:Wait()
                end
                if IsCurrent() then
                    self.Health = Target
                    HealthDriver.Value = Target
                    ApplyHealthVisual(Target)
                end
            end

            task.spawn(function()
                repeat
                    if not IsCurrent() then break end
                    AnimateHealthTo(DamageValue, DamageDuration)
                    if not IsCurrent() then break end
                    WaitFor(Pause)
                    if not IsCurrent() then break end
                    AnimateHealthTo(HealValue, HealDuration)
                    if not IsCurrent() then break end
                    WaitFor(Pause)
                until not Repeat
                if self.HealthDemoToken == Token then
                    self.HealthDemoActive = false
                end
            end)
            return self
        end

        function Preview:StopHealthDemo(SkipRestore)
            self.HealthDemoActive = false
            self.HealthDemoToken += 1
            if self.HealthDisplayTween then
                pcall(self.HealthDisplayTween.Cancel, self.HealthDisplayTween)
                self.HealthDisplayTween = nil
            end
            if SkipRestore ~= true then
                local Character = self.Player and self.Player.Character
                local Humanoid = Character and Character:FindFirstChildOfClass("Humanoid")
                if Humanoid and not self.Destroyed then
                    self:SetHealth(Humanoid.Health, Humanoid.MaxHealth, false)
                end
            end
            return self
        end

        function Preview:SetESPEnabled(Enabled)
            self.ESPEnabled = Enabled == true
            Overlay.Visible = self.ESPEnabled
            return self
        end

        function Preview:SetBoxEnabled(Enabled)
            self.BoxEnabled = Enabled == true
            if typeof(self.ESPAdapter) == "table" then self.ESPAdapter.BoxEnabled = self.BoxEnabled end
            SetESPVisibility()
            return self
        end

        function Preview:SetHealthEnabled(Enabled)
            self.HealthEnabled = Enabled == true
            if typeof(self.ESPAdapter) == "table" then self.ESPAdapter.HealthEnabled = self.HealthEnabled end
            SetESPVisibility()
            return self
        end

        function Preview:SetNameEnabled(Enabled)
            self.NameEnabled = Enabled == true
            if typeof(self.ESPAdapter) == "table" then self.ESPAdapter.NameEnabled = self.NameEnabled end
            SetESPVisibility()
            return self
        end

        function Preview:SetDistanceEnabled(Enabled)
            self.DistanceEnabled = Enabled == true
            if typeof(self.ESPAdapter) == "table" then self.ESPAdapter.DistanceEnabled = self.DistanceEnabled end
            SetESPVisibility()
            return self
        end

        -- Public target bridge: the library supplies only the spinning R6 dummy and
        -- viewport. ESP visuals are supplied by the script author through BindESP.
        function Preview:GetPreviewTarget()
            local Model = self.Model
            local Humanoid = Model and Model:FindFirstChildOfClass("Humanoid")
            local RootPart = Model and (Model:FindFirstChild("HumanoidRootPart") or Model.PrimaryPart)
            return {
                Player = self.Player,
                Model = Model,
                Character = Model,
                Humanoid = Humanoid,
                RootPart = RootPart,
                Head = Model and Model:FindFirstChild("Head"),
            }
        end

        function Preview:GetModel()
            return self.Model
        end

        function Preview:GetHumanoid()
            local Model = self.Model
            return Model and Model:FindFirstChildOfClass("Humanoid") or nil
        end

        function Preview:GetRootPart()
            local Model = self.Model
            return Model and (Model:FindFirstChild("HumanoidRootPart") or Model.PrimaryPart) or nil
        end

        function Preview:GetViewportContext()
            local Target = self:GetPreviewTarget()
            return {
                Preview = self,
                Player = Target.Player,
                Model = Target.Model,
                Character = Target.Character,
                Humanoid = Target.Humanoid,
                RootPart = Target.RootPart,
                Head = Target.Head,
                Health = self.Health,
                MaxHealth = self.MaxHealth,
                ViewportFrame = Viewport,
                Viewport = Viewport,
                Camera = Camera,
                WorldModel = World,
                Overlay = Overlay,
                ViewportSize = Viewport.AbsoluteSize,
                OverlaySize = Overlay.AbsoluteSize,
                -- All returned screen points are LOCAL PIXELS relative to Overlay,
                -- not ScreenGui coordinates. Parent custom ESP objects to Overlay.
                WorldToViewport = function(_, WorldPosition)
                    return self:WorldToViewport(WorldPosition)
                end,
                WorldToOverlay = function(_, WorldPosition)
                    return self:WorldToOverlay(WorldPosition)
                end,
                GetProjectedBounds = function()
                    return self:GetProjectedBounds()
                end,
            }
        end

        function Preview:WorldToViewport(WorldPosition)
            assert(typeof(WorldPosition) == "Vector3", "WorldToViewport expects a Vector3")
            local Point, OnScreen = Camera:WorldToViewportPoint(WorldPosition)
            return Vector2.new(Point.X, Point.Y), OnScreen, Point.Z
        end

        function Preview:WorldToOverlay(WorldPosition)
            local Point, OnScreen, Depth = self:WorldToViewport(WorldPosition)
            local ViewSize = Viewport.AbsoluteSize
            local OverlaySize = Overlay.AbsoluteSize
            if ViewSize.X <= 0 or ViewSize.Y <= 0 then
                return Vector2.zero, false, Depth
            end
            -- ViewportFrame and Overlay are siblings; account for any future inset,
            -- padding, or scale difference rather than assuming identical origins.
            local OriginDelta = Viewport.AbsolutePosition - Overlay.AbsolutePosition
            local Local = Point + OriginDelta
            Local = Vector2.new(
                Local.X * (OverlaySize.X / ViewSize.X),
                Local.Y * (OverlaySize.Y / ViewSize.Y)
            )
            return Local, OnScreen, Depth
        end

        function Preview:GetProjectedBounds()
            local Model = self.Model
            if not Model or not Model.Parent then
                return nil
            end

            local ViewSize = Viewport.AbsoluteSize
            local OverlaySize = Overlay.AbsoluteSize
            if ViewSize.X <= 1 or ViewSize.Y <= 1 or OverlaySize.X <= 1 or OverlaySize.Y <= 1 then
                return nil
            end

            -- Project every actual BasePart corner, rather than one aggregate
            -- Model:GetBoundingBox(). This keeps the ESP attached to the rig's
            -- animated pose and avoids aggregate-bounds origin mismatches in a
            -- ViewportFrame / WorldModel.
            local OriginDelta = Viewport.AbsolutePosition - Overlay.AbsolutePosition
            local ScaleX = OverlaySize.X / ViewSize.X
            local ScaleY = OverlaySize.Y / ViewSize.Y
            local Focal = (ViewSize.Y * 0.5) / math.tan(math.rad(Camera.FieldOfView) * 0.5)
            local CenterX = ViewSize.X * 0.5
            local CenterY = ViewSize.Y * 0.5
            local MinX, MinY = math.huge, math.huge
            local MaxX, MaxY = -math.huge, -math.huge
            local PointCount = 0
            local Near = 0.05

            for _, Part in ipairs(Model:GetDescendants()) do
                if Part:IsA("BasePart") and Part.Transparency < 1 then
                    local Half = Part.Size * 0.5
                    for XSign = -1, 1, 2 do
                        for YSign = -1, 1, 2 do
                            for ZSign = -1, 1, 2 do
                                local WorldPoint = Part.CFrame:PointToWorldSpace(Vector3.new(
                                    Half.X * XSign,
                                    Half.Y * YSign,
                                    Half.Z * ZSign
                                ))
                                local CameraPoint = Camera.CFrame:PointToObjectSpace(WorldPoint)
                                local Depth = -CameraPoint.Z
                                if Depth > Near then
                                    -- Manual perspective projection is stable for
                                    -- ViewportFrame cameras and is already in the
                                    -- ViewportFrame's local pixel coordinate space.
                                    local ViewX = CenterX + (CameraPoint.X / Depth) * Focal
                                    local ViewY = CenterY - (CameraPoint.Y / Depth) * Focal
                                    local LocalX = (ViewX + OriginDelta.X) * ScaleX
                                    local LocalY = (ViewY + OriginDelta.Y) * ScaleY
                                    MinX = math.min(MinX, LocalX)
                                    MinY = math.min(MinY, LocalY)
                                    MaxX = math.max(MaxX, LocalX)
                                    MaxY = math.max(MaxY, LocalY)
                                    PointCount += 1
                                end
                            end
                        end
                    end
                end
            end

            if PointCount == 0 or MinX == math.huge then
                return nil
            end
            if MaxX < 0 or MaxY < 0 or MinX > OverlaySize.X or MinY > OverlaySize.Y then
                return nil
            end

            MinX = math.clamp(MinX, 0, OverlaySize.X)
            MinY = math.clamp(MinY, 0, OverlaySize.Y)
            MaxX = math.clamp(MaxX, 0, OverlaySize.X)
            MaxY = math.clamp(MaxY, 0, OverlaySize.Y)
            if MaxX - MinX < 1 or MaxY - MinY < 1 then
                return nil
            end

            return Vector2.new(MinX, MinY), Vector2.new(MaxX, MaxY), OverlaySize
        end

        function Preview:BindESP(Controller)
            assert(type(Controller) == "function" or typeof(Controller) == "table", "BindESP expects a function or controller table")
            self:UnbindESP()
            self.ESPAdapter = Controller
            self.ESPAdapterError = nil
            self.ESPAdapterFailed = false
            self.ESPEnabled = true
            if typeof(Controller) == "table" then
                if Controller.BoxEnabled == nil then Controller.BoxEnabled = self.BoxEnabled ~= false end
                if Controller.HealthEnabled == nil then Controller.HealthEnabled = self.HealthEnabled ~= false end
                if Controller.NameEnabled == nil then Controller.NameEnabled = self.NameEnabled ~= false end
                if Controller.DistanceEnabled == nil then Controller.DistanceEnabled = self.DistanceEnabled == true end
            end
            Overlay.Position = UDim2.fromScale(0, 0)
            Overlay.Size = UDim2.fromScale(1, 1)
            Overlay.AnchorPoint = Vector2.zero
            Overlay.ZIndex = math.max(Overlay.ZIndex, Viewport.ZIndex + 2)
            Overlay.Visible = true
            local Context = self:GetViewportContext()
            if typeof(Controller) == "table" and type(Controller.OnAttach) == "function" then
                local Success, ErrorMessage = pcall(Controller.OnAttach, Controller, Context)
                if not Success then
                    warn("Oxe: ESP adapter OnAttach failed: " .. tostring(ErrorMessage))
                end
            end
            return self
        end

        function Preview:UnbindESP()
            local Controller = self.ESPAdapter
            if Controller and typeof(Controller) == "table" and type(Controller.OnDetach) == "function" then
                pcall(Controller.OnDetach, Controller, self:GetViewportContext())
            end
            self.ESPAdapter = nil
            self.ESPAdapterError = nil
            self.ESPAdapterFailed = false
            Overlay.Visible = false
            return self
        end

        function Preview:SetESPController(Controller)
            return self:BindESP(Controller)
        end

        function Preview:GetESPOverlay()
            return Overlay
        end

        function Preview:ClearESPOverlay()
            for _, Child in ipairs(Overlay:GetChildren()) do
                Child:Destroy()
            end
            return self
        end

        function Preview:SetHealthGradient(TopColor, MiddleColor, BottomColor)
            assert(typeof(TopColor) == "Color3" and typeof(MiddleColor) == "Color3" and typeof(BottomColor) == "Color3", "Health gradient colors must be Color3 values")
            local Gradient = HealthFill:FindFirstChildOfClass("UIGradient")
            if Gradient then
                Gradient.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, TopColor),
                    ColorSequenceKeypoint.new(0.5, MiddleColor),
                    ColorSequenceKeypoint.new(1, BottomColor),
                })
            end
            return self
        end

        function Preview:SetESPThickness(Thickness)
            local Value = math.clamp(tonumber(Thickness) or 1, 1, 3)
            BoxStroke.Thickness = Value
            if typeof(self.ESPAdapter) == "table" then self.ESPAdapter.BoxThickness = Value end
            return self
        end

        function Preview:SetESPTransparency(Transparency)
            local Value = math.clamp(tonumber(Transparency) or 0, 0, 1)
            BoxStroke.Transparency = Value
            if typeof(self.ESPAdapter) == "table" then self.ESPAdapter.BoxTransparency = Value end
            return self
        end

        function Preview:SetBoxColor(Color)
            assert(typeof(Color) == "Color3", "Box color must be a Color3")
            BoxStroke.Color = Color
            if typeof(self.ESPAdapter) == "table" then self.ESPAdapter.BoxColor = Color end
            return self
        end

        function Preview:SetSpinEnabled(Enabled)
            self.SpinEnabled = Enabled == true
        end

        function Preview:SetSpinSpeed(Speed)
            assert(typeof(Speed) == "number", "Spin speed must be a number")
            self.SpinSpeed = math.clamp(Speed, -3, 3)
        end

        local function ClearHealthConnections()
            for _, Connection in ipairs(Preview.HealthConnections) do
                if Connection and Connection.Connected then
                    Connection:Disconnect()
                end
            end
            table.clear(Preview.HealthConnections)
        end

        local function StopIdleTrack()
            if Preview.IdleTrack then
                pcall(function()
                    Preview.IdleTrack:Stop(0.08)
                    Preview.IdleTrack:Destroy()
                end)
                Preview.IdleTrack = nil
            end
            if Preview.IdleAnimation then
                Preview.IdleAnimation:Destroy()
                Preview.IdleAnimation = nil
            end
        end

        local function PrepareModel(Model)
            for _, Descendant in ipairs(Model:GetDescendants()) do
                if Descendant:IsA("Script") or Descendant:IsA("LocalScript") then
                    Descendant:Destroy()
                elseif Descendant:IsA("BasePart") then
                    Descendant.CanCollide = false
                    Descendant.CanTouch = false
                    Descendant.CanQuery = false
                    Descendant.Massless = true
                end
            end
            local Humanoid = Model:FindFirstChildOfClass("Humanoid")
            if Humanoid then
                local RootPart = Model:FindFirstChild("HumanoidRootPart")
                if RootPart and RootPart:IsA("BasePart") then
                    RootPart.Anchored = true
                end
                Humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
                Humanoid.NameDisplayDistance = 0
                Humanoid.HealthDisplayDistance = 0
                Humanoid.AutoRotate = false
                Humanoid.BreakJointsOnDeath = false
                for _, State in ipairs({
                    Enum.HumanoidStateType.Running,
                    Enum.HumanoidStateType.Jumping,
                    Enum.HumanoidStateType.Freefall,
                    Enum.HumanoidStateType.FallingDown,
                    Enum.HumanoidStateType.Climbing,
                    Enum.HumanoidStateType.Swimming,
                }) do
                    pcall(Humanoid.SetStateEnabled, Humanoid, State, false)
                end
            end
            return Humanoid
        end

        local function MakeFallbackR6(TargetPlayer)
            local Model = Instance.new("Model")
            Model.Name = (TargetPlayer and TargetPlayer.Name or "Oxe") .. "_R6Preview"

            local Character = TargetPlayer and TargetPlayer.Character
            local BodyColors = Character and Character:FindFirstChildOfClass("BodyColors")
            local Colors = {
                Head = BodyColors and BodyColors.HeadColor3 or Color3.fromRGB(245, 205, 155),
                Torso = BodyColors and BodyColors.TorsoColor3 or Color3.fromRGB(80, 125, 190),
                LeftArm = BodyColors and BodyColors.LeftArmColor3 or Color3.fromRGB(245, 205, 155),
                RightArm = BodyColors and BodyColors.RightArmColor3 or Color3.fromRGB(245, 205, 155),
                LeftLeg = BodyColors and BodyColors.LeftLegColor3 or Color3.fromRGB(35, 35, 40),
                RightLeg = BodyColors and BodyColors.RightLegColor3 or Color3.fromRGB(35, 35, 40),
            }

            local function Part(Name, Size, Position, Color, Transparency)
                local Object = Instance.new("Part")
                Object.Name = Name
                Object.Size = Size
                Object.CFrame = CFrame.new(Position)
                Object.Color = Color
                Object.Material = Enum.Material.SmoothPlastic
                Object.Transparency = Transparency or 0
                Object.Anchored = false
                Object.CanCollide = false
                Object.CanTouch = false
                Object.CanQuery = false
                Object.Massless = true
                Object.TopSurface = Enum.SurfaceType.Smooth
                Object.BottomSurface = Enum.SurfaceType.Smooth
                Object.Parent = Model
                return Object
            end

            local Root = Part("HumanoidRootPart", Vector3.new(2, 2, 1), Vector3.new(0, 0, 0), Color3.new(1, 1, 1), 1)
            local Torso = Part("Torso", Vector3.new(2, 2, 1), Vector3.new(0, 0, 0), Colors.Torso)
            local HeadPart = Part("Head", Vector3.new(2, 1, 1), Vector3.new(0, 1.5, 0), Colors.Head)
            local LeftArm = Part("Left Arm", Vector3.new(1, 2, 1), Vector3.new(-1.5, 0, 0), Colors.LeftArm)
            local RightArm = Part("Right Arm", Vector3.new(1, 2, 1), Vector3.new(1.5, 0, 0), Colors.RightArm)
            local LeftLeg = Part("Left Leg", Vector3.new(1, 2, 1), Vector3.new(-0.5, -2, 0), Colors.LeftLeg)
            local RightLeg = Part("Right Leg", Vector3.new(1, 2, 1), Vector3.new(0.5, -2, 0), Colors.RightLeg)

            local function Motor(Name, Parent, Part0, Part1, C0, C1)
                local Joint = Instance.new("Motor6D")
                Joint.Name = Name
                Joint.Part0 = Part0
                Joint.Part1 = Part1
                Joint.C0 = C0
                Joint.C1 = C1
                Joint.Parent = Parent
            end

            Motor("RootJoint", Root, Root, Torso, CFrame.new(), CFrame.new())
            Motor("Neck", Torso, Torso, HeadPart, CFrame.new(0, 1, 0), CFrame.new(0, -0.5, 0))
            Motor("Left Shoulder", Torso, Torso, LeftArm, CFrame.new(-1, 0.5, 0), CFrame.new(0.5, 0.5, 0))
            Motor("Right Shoulder", Torso, Torso, RightArm, CFrame.new(1, 0.5, 0), CFrame.new(-0.5, 0.5, 0))
            Motor("Left Hip", Torso, Torso, LeftLeg, CFrame.new(-1, -1, 0), CFrame.new(0.5, 1, 0))
            Motor("Right Hip", Torso, Torso, RightLeg, CFrame.new(1, -1, 0), CFrame.new(-0.5, 1, 0))

            local Humanoid = Instance.new("Humanoid")
            Humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
            Humanoid.Parent = Model
            local Animator = Instance.new("Animator")
            Animator.Parent = Humanoid
            Model.PrimaryPart = Root

            if Character then
                for _, Child in ipairs(Character:GetChildren()) do
                    if Child:IsA("Shirt") or Child:IsA("Pants") or Child:IsA("ShirtGraphic") or Child:IsA("BodyColors") then
                        local Success, Copy = pcall(function() return Child:Clone() end)
                        if Success and Copy then
                            Copy.Parent = Model
                        end
                    elseif Child:IsA("Accessory") then
                        local Success, Copy = pcall(function() return Child:Clone() end)
                        if Success and Copy then
                            pcall(Humanoid.AddAccessory, Humanoid, Copy)
                        end
                    end
                end
            end
            return Model
        end

        local function CreateR6ForPlayer(TargetPlayer)
            local Description
            local Character = TargetPlayer and TargetPlayer.Character
            local ExistingHumanoid = Character and Character:FindFirstChildOfClass("Humanoid")
            if ExistingHumanoid and TargetPlayer == LocalPlayer then
                local Success, Result = pcall(function()
                    return ExistingHumanoid:GetAppliedDescription()
                end)
                if Success then
                    Description = Result
                end
            end
            if not Description and TargetPlayer then
                local Success, Result = pcall(function()
                    return Players:GetHumanoidDescriptionFromUserId(TargetPlayer.UserId)
                end)
                if Success then
                    Description = Result
                end
            end

            if Description then
                if typeof(Players.CreateHumanoidModelFromDescriptionAsync) == "function" then
                    local Success, Result = pcall(function()
                        return Players:CreateHumanoidModelFromDescriptionAsync(Description, Enum.HumanoidRigType.R6)
                    end)
                    if Success and typeof(Result) == "Instance" and Result:IsA("Model") then
                        return Result
                    end
                end
                if typeof(Players.CreateHumanoidModelFromDescription) == "function" then
                    local Success, Result = pcall(function()
                        return Players:CreateHumanoidModelFromDescription(Description, Enum.HumanoidRigType.R6)
                    end)
                    if Success and typeof(Result) == "Instance" and Result:IsA("Model") then
                        return Result
                    end
                end
            end

            if Character and ExistingHumanoid and ExistingHumanoid.RigType == Enum.HumanoidRigType.R6 then
                local Success, Result = pcall(function()
                    local Previous = Character.Archivable
                    Character.Archivable = true
                    local Copy = Character:Clone()
                    Character.Archivable = Previous
                    return Copy
                end)
                if Success and Result then
                    return Result
                end
            end

            return MakeFallbackR6(TargetPlayer)
        end

        local function LoadIdleAnimation(Model)
            StopIdleTrack()
            local Humanoid = Model and Model:FindFirstChildOfClass("Humanoid")
            if not Humanoid then
                return
            end
            local Animator = Humanoid:FindFirstChildOfClass("Animator")
            if not Animator then
                Animator = Instance.new("Animator")
                Animator.Parent = Humanoid
            end
            local Animation = Instance.new("Animation")
            Animation.AnimationId = tostring(Preview.IdleAnimationId or "rbxassetid://180435571")
            Preview.IdleAnimation = Animation
            local Success, Track = pcall(function()
                return Animator:LoadAnimation(Animation)
            end)
            if Success and Track then
                Track.Looped = true
                Track.Priority = Enum.AnimationPriority.Idle
                Preview.IdleTrack = Track
                pcall(function() Track:Play(0.18, 1, 1) end)
            else
                warn("Oxe: could not load the preview idle animation: " .. tostring(Track))
            end
        end

        local function FocusModel(Model)
            if not Model or not Model.Parent then
                return
            end
            local Success, BoxCFrame, BoxSize = pcall(function()
                return Model:GetBoundingBox()
            end)
            if not Success then
                return
            end
            local Extent = math.max(BoxSize.X, BoxSize.Y, BoxSize.Z)
            local VerticalFov = math.rad(Camera.FieldOfView)
            local Padding = math.clamp(tonumber(Config.CameraPadding) or 1.12, 1, 1.8)
            local Distance = math.max((BoxSize.Y * 0.68 * Padding) / math.tan(VerticalFov / 2), Extent * 1.75 * Padding, 6.2)
            local Focus = BoxCFrame.Position
            Camera.CFrame = CFrame.lookAt(Focus + Vector3.new(0, BoxSize.Y * 0.02, Distance), Focus)
            Camera.Focus = CFrame.new(Focus)
        end

        local function SetModel(Model, IsOwned, PreservePlayer)
            if Preview.Model and Preview.Model.Parent then
                Preview.Model:Destroy()
            end
            StopIdleTrack()
            Preview.Model = Model
            Preview.OwnsModel = IsOwned ~= false
            if Model then
                PrepareModel(Model)
                Model.Parent = World
                Preview.BasePivot = Model:GetPivot()
                Preview.SpinAngle = 0
                FocusModel(Model)
                LoadIdleAnimation(Model)
            end
            local Adapter = Preview.ESPAdapter
            if Adapter and typeof(Adapter) == "table" and type(Adapter.OnTargetChanged) == "function" then
                task.defer(function()
                    if not Preview.Destroyed and Preview.ESPAdapter == Adapter then
                        pcall(Adapter.OnTargetChanged, Adapter, Preview:GetViewportContext())
                    end
                end)
            end
            if not PreservePlayer then
                Preview.Player = nil
            end
        end

        function Preview:SetObject(Object, CloneObject)
            assert(typeof(Object) == "Instance", "SetObject expects a Model, BasePart, Tool or Accessory")
            if Object:IsA("Player") then
                return self:SetPlayer(Object, true)
            end
            local Copy
            if Object:IsA("Tool") or Object:IsA("Accessory") then
                local Source = Object
                Copy = Instance.new("Model")
                Copy.Name = tostring(Source.Name) .. "_Preview"
                local Clone = (CloneObject == false) and Source or Source:Clone()
                Clone.Parent = Copy
                local Handle = Clone:FindFirstChild("Handle") or Clone:FindFirstChildWhichIsA("BasePart", true)
                if Handle and Handle:IsA("BasePart") then
                    Copy.PrimaryPart = Handle
                end
            elseif Object:IsA("Model") then
                Copy = (CloneObject == false) and Object or Object:Clone()
            elseif Object:IsA("BasePart") then
                Copy = Instance.new("Model")
                Copy.Name = tostring(Object.Name) .. "_Preview"
                local Part = (CloneObject == false) and Object or Object:Clone()
                Part.Parent = Copy
                Copy.PrimaryPart = Part
            else
                error("SetObject supports Model, BasePart, Tool, Accessory or Player")
            end
            self.SourceObject = Object
            SetModel(Copy, CloneObject ~= false, false)
            return self
        end

        local BindPlayerHealth

        function Preview:SetPlayer(NewPlayer, TrackCharacter)
            if typeof(NewPlayer) == "string" then
                NewPlayer = Players:FindFirstChild(NewPlayer)
            end
            assert(typeof(NewPlayer) == "Instance" and NewPlayer:IsA("Player"), "SetPlayer expects a Player or player name")
            self.Player = NewPlayer
            self.TrackCharacter = TrackCharacter ~= false
            if self.PlayerCharacterConnection then
                self.PlayerCharacterConnection:Disconnect()
                self.PlayerCharacterConnection = nil
            end
            if self.TrackCharacter then
                self.PlayerCharacterConnection = NewPlayer.CharacterAdded:Connect(function()
                    if not self.Destroyed and self.Player == NewPlayer then
                        self:SetPlayer(NewPlayer, true)
                    end
                end)
                table.insert(self.Connections, self.PlayerCharacterConnection)
            end
            self.LoadToken += 1
            local ThisLoad = self.LoadToken
            task.spawn(function()
                local Success, Model = pcall(CreateR6ForPlayer, NewPlayer)
                if self.Destroyed or ThisLoad ~= self.LoadToken then
                    if Success and Model then Model:Destroy() end
                    return
                end
                if not Success or not Model then
                    warn("Oxe: failed to create R6 preview dummy: " .. tostring(Model))
                    Model = MakeFallbackR6(NewPlayer)
                end
                SetModel(Model, true, true)
                UpdateName(NewPlayer.DisplayName ~= "" and NewPlayer.DisplayName or NewPlayer.Name)
                local Humanoid = Model:FindFirstChildOfClass("Humanoid")
                if Humanoid and not self.HealthDemoActive then
                    self:SetHealth(Humanoid.Health, Humanoid.MaxHealth)
                elseif Humanoid and self.HealthDemoActive then
                    pcall(function()
                        Humanoid.MaxHealth = self.MaxHealth or 100
                        Humanoid.Health = HealthDriver.Value
                    end)
                end
                if Config.TrackHealth ~= false and Config.DemoHealth ~= true and NewPlayer.Character then
                    task.spawn(BindPlayerHealth, NewPlayer, NewPlayer.Character)
                end
            end)
            return self
        end

        function Preview:SetIdleAnimation(AnimationId)
            self.IdleAnimationId = tostring(AnimationId or "")
            if self.Model then
                LoadIdleAnimation(self.Model)
            end
        end

        function Preview:FitCamera()
            FocusModel(self.Model)
        end

        local UserRelativePosition
        local UpdateDock

        local function GetMainWindowMotion(IsOpening)
            if Library.Animations and Library.Animations.ToggleWindow == true then
                return Library.WindowAnimationInfo or TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), true
            end
            if IsOpening then
                return TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), false
            end
            return TweenInfo.new(0.18, Enum.EasingStyle.Quart, Enum.EasingDirection.In), false
        end

        function Preview:SetSize(NewWidth, NewHeight)
            self.Width = math.clamp(tonumber(NewWidth) or self.Width, 210, 520)
            self.Height = math.clamp(tonumber(NewHeight) or self.Height, 160, 620)
            Panel.Size = UDim2.fromOffset(self.Width, self.Height)
            BoxHeight = math.max(70, self.Height - HeaderHeight - 64)
            BoxWidth = math.clamp(math.floor(BoxHeight * 0.43), 40, 82)
            ESPBox.Position = UDim2.new(0.5, -math.floor(BoxWidth / 2), 0.5, -math.floor(BoxHeight / 2))
            ESPBox.Size = UDim2.fromOffset(BoxWidth, BoxHeight)
            HealthBack.Position = UDim2.new(0.5, -math.floor(BoxWidth / 2) - 7, 0.5, -math.floor(BoxHeight / 2))
            HealthBack.Size = UDim2.fromOffset(4, BoxHeight)
            HealthValueLabel.Position = UDim2.new(0.5, -math.floor(BoxWidth / 2) - 34, 0.5, -math.floor(BoxHeight / 2))
            HealthValueLabel.Size = UDim2.fromOffset(25, 12)
            NameLabel.Position = UDim2.new(0.5, -math.floor(BoxWidth / 2) - 2, 0.5, -math.floor(BoxHeight / 2) - 21)
            NameLabel.Size = UDim2.new(0, BoxWidth + 4, 0, 18)
            HealthText.Position = UDim2.new(0.5, -math.floor(BoxWidth / 2) - 2, 0.5, math.floor(BoxHeight / 2) + 2)
            HealthText.Size = UDim2.new(0, BoxWidth + 4, 0, 15)
            DistanceLabel.Position = UDim2.new(0.5, -math.floor(BoxWidth / 2) - 2, 0.5, math.floor(BoxHeight / 2) + 16)
            DistanceLabel.Size = UDim2.new(0, BoxWidth + 4, 0, 14)
            UpdateDock()
            FocusModel(self.Model)
            UpdateESPProjection()
            return self
        end

        local function GetViewportSize()
            local CurrentCamera = workspace.CurrentCamera
            return CurrentCamera and CurrentCamera.ViewportSize or Vector2.new(1280, 720)
        end

        UpdateDock = function()
            if not Panel or not Panel.Parent then
                return
            end
            local Screen = GetViewportSize()
            local PanelWidth = tonumber(Preview.Width) or tonumber(Config.Width) or tonumber(Width) or 268
            local PanelHeight = tonumber(Preview.Height) or tonumber(Config.Height) or tonumber(Height) or 350
            if PanelWidth <= 0 then PanelWidth = 268 end
            if PanelHeight <= 0 then PanelHeight = 350 end
            Preview.Width = PanelWidth
            Preview.Height = PanelHeight
            local MainPosition = MainFrame.AbsolutePosition
            local MainSize = MainFrame.AbsoluteSize
            if UserRelativePosition then
                local RelativeX = UserRelativePosition.X
                local RelativeY = UserRelativePosition.Y
                local X = math.clamp(MainPosition.X + RelativeX, 8, math.max(8, Screen.X - PanelWidth - 8))
                local Y = math.clamp(MainPosition.Y + RelativeY, 8, math.max(8, Screen.Y - PanelHeight - 8))
                Panel.Position = UDim2.fromOffset(X, Y)
                UserRelativePosition = Vector2.new(X - MainPosition.X, Y - MainPosition.Y)
                return
            end
            local Offset = Config.Offset
            local OffsetX = typeof(Offset) == "Vector2" and Offset.X or 0
            local OffsetY = typeof(Offset) == "Vector2" and Offset.Y or 0
            local Gap = math.max(6, tonumber(Config.Gap) or 10)
            local X
            if Dock == "left" or Dock == "topleft" or Dock == "bottomleft" then
                X = MainPosition.X - PanelWidth - Gap + OffsetX
                if X < 8 then
                    X = MainPosition.X + MainSize.X + Gap + OffsetX
                end
            else
                X = MainPosition.X + MainSize.X + Gap + OffsetX
                if X + PanelWidth > Screen.X - 8 then
                    X = MainPosition.X - PanelWidth - Gap + OffsetX
                end
            end
            local Y
            if Dock == "bottomleft" or Dock == "bottomright" then
                Y = MainPosition.Y + MainSize.Y - PanelHeight - 8 + OffsetY
            else
                Y = MainPosition.Y + 8 + OffsetY
            end
            X = math.clamp(X, 8, math.max(8, Screen.X - PanelWidth - 8))
            Y = math.clamp(Y, 8, math.max(8, Screen.Y - PanelHeight - 8))
            Panel.Position = UDim2.fromOffset(X, Y)
        end
        Preview.UpdateDock = UpdateDock

        function Preview:SetDock(NewDock, NewOffset)
            Dock = string.lower(tostring(NewDock or "right")):gsub("[%s_%-]", "")
            self.Dock = Dock
            if NewOffset ~= nil then
                Config.Offset = NewOffset
            end
            UserRelativePosition = nil
            UpdateDock()
            return self
        end

        function Preview:SetVisible(Visible)
            Visible = Visible == true
            self.Visible = Visible
            self.WindowClosingForMain = false
            self.WindowSyncToken += 1
            if self.WindowSyncTween then
                pcall(self.WindowSyncTween.Cancel, self.WindowSyncTween)
                self.WindowSyncTween = nil
            end
            self.VisibilityToken += 1
            local VisibilityToken = self.VisibilityToken
            if self.VisibilityTween then
                pcall(self.VisibilityTween.Cancel, self.VisibilityTween)
                self.VisibilityTween = nil
            end
            if self.VisibilityScaleTween then
                pcall(self.VisibilityScaleTween.Cancel, self.VisibilityScaleTween)
                self.VisibilityScaleTween = nil
            end
            if self.SyncingTrigger then
                return self
            end
            if self.Trigger then
                if self.Trigger.Type == "Toggle" and typeof(self.Trigger.SetValue) == "function" and self.Trigger.Value ~= Visible then
                    self.SyncingTrigger = true
                    pcall(self.Trigger.SetValue, self.Trigger, Visible)
                    self.SyncingTrigger = false
                elseif self.Trigger.Type == "Button" and typeof(self.Trigger.SetText) == "function" then
                    pcall(self.Trigger.SetText, self.Trigger, Visible and (Config.HideText or "Hide preview") or (Config.ShowText or "Show preview"))
                end
            end
            local ShouldDisplay = Visible and (not FollowWindow or MainFrame.Visible)
            if ShouldDisplay then
                UpdateDock()
                local TargetPosition = Panel.Position
                local Motion, UseFade = GetMainWindowMotion(true)
                Panel.Visible = true
                SetOutlineTransparency(1)
                TweenOutlineTransparency(0, Motion)
                if UseFade then
                    Panel.Position = TargetPosition
                    Panel.GroupTransparency = 1
                    PanelScale.Scale = 1
                    local OpenTween = TweenService:Create(Panel, Motion, {
                        GroupTransparency = 0,
                    })
                    self.VisibilityTween = OpenTween
                    OpenTween.Completed:Once(function()
                        if self.VisibilityTween == OpenTween then
                            self.VisibilityTween = nil
                        end
                    end)
                    OpenTween:Play()
                else
                    Panel.GroupTransparency = 0
                    Panel.Position = TargetPosition + UDim2.fromOffset(0, 10)
                    PanelScale.Scale = 0.972
                    local OpenTween = TweenService:Create(Panel, Motion, {
                        Position = TargetPosition,
                    })
                    self.VisibilityTween = OpenTween
                    self.VisibilityScaleTween = TweenService:Create(PanelScale, Motion, { Scale = 1 })
                    self.VisibilityScaleTween:Play()
                    OpenTween.Completed:Once(function()
                        if self.VisibilityTween == OpenTween then
                            self.VisibilityTween = nil
                        end
                        self.VisibilityScaleTween = nil
                    end)
                    OpenTween:Play()
                end
            else
                if Panel.Visible then
                    local Motion, UseFade = GetMainWindowMotion(false)
                    local RestorePosition = Panel.Position
                    TweenOutlineTransparency(1, Motion)
                    local TargetProperties
                    if UseFade then
                        TargetProperties = { GroupTransparency = 1 }
                    else
                        TargetProperties = { Position = RestorePosition + UDim2.fromOffset(0, 8) }
                        self.VisibilityScaleTween = TweenService:Create(PanelScale, Motion, { Scale = 0.972 })
                        self.VisibilityScaleTween:Play()
                    end
                    local CloseTween = TweenService:Create(Panel, Motion, TargetProperties)
                    self.VisibilityTween = CloseTween
                    CloseTween.Completed:Once(function(State)
                        if State == Enum.PlaybackState.Completed and VisibilityToken == self.VisibilityToken and not self.Visible then
                            Panel.Visible = false
                            Panel.GroupTransparency = 1
                            Panel.Position = RestorePosition
                            PanelScale.Scale = 1
                        end
                        if self.VisibilityTween == CloseTween then
                            self.VisibilityTween = nil
                        end
                        self.VisibilityScaleTween = nil
                    end)
                    CloseTween:Play()
                end
            end
            return self
        end

        function Preview:SyncMainWindowVisibility(IsOpen, MotionInfo, UseFade)
            if self.Destroyed or not FollowWindow or not self.Visible then
                return self
            end

            self.WindowSyncToken += 1
            local Token = self.WindowSyncToken
            if self.WindowSyncTween then
                pcall(self.WindowSyncTween.Cancel, self.WindowSyncTween)
                self.WindowSyncTween = nil
            end
            if self.VisibilityTween then
                pcall(self.VisibilityTween.Cancel, self.VisibilityTween)
                self.VisibilityTween = nil
            end
            if self.VisibilityScaleTween then
                pcall(self.VisibilityScaleTween.Cancel, self.VisibilityScaleTween)
                self.VisibilityScaleTween = nil
            end
            if self.CancelOutlineTweens then self:CancelOutlineTweens() end

            local Motion = MotionInfo
            if typeof(Motion) ~= "TweenInfo" then
                local Duration = tonumber(MotionInfo)
                if Duration then
                    Motion = TweenInfo.new(math.clamp(Duration, 0.05, 1), Enum.EasingStyle.Quart, IsOpen and Enum.EasingDirection.Out or Enum.EasingDirection.In)
                else
                    Motion = IsOpen
                        and TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
                        or TweenInfo.new(0.18, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
                end
            end

            local function ApplyVisibility()
                if self.Destroyed or self.WindowSyncToken ~= Token then return end
                if IsOpen then
                    self.WindowClosingForMain = false
                    UpdateDock()
                    local TargetPosition = Panel.Position
                    Panel.Visible = true
                    SetOutlineTransparency(1)
                    TweenOutlineTransparency(0, Motion)

                    if UseFade == true then
                        Panel.Position = TargetPosition
                        Panel.GroupTransparency = 1
                        PanelScale.Scale = 1
                        local FadeTween = TweenService:Create(Panel, Motion, { GroupTransparency = 0 })
                        self.WindowSyncTween = FadeTween
                        FadeTween.Completed:Once(function(State)
                            if self.WindowSyncToken ~= Token or self.WindowSyncTween ~= FadeTween then return end
                            self.WindowSyncTween = nil
                            if State == Enum.PlaybackState.Completed then
                                SetOutlineTransparency(0)
                            end
                        end)
                        FadeTween:Play()
                    else
                        Panel.GroupTransparency = 0
                        Panel.Position = TargetPosition + UDim2.fromOffset(0, 10)
                        PanelScale.Scale = 0.972
                        local PositionTween = TweenService:Create(Panel, Motion, { Position = TargetPosition })
                        local ScaleTween = TweenService:Create(PanelScale, Motion, { Scale = 1 })
                        self.WindowSyncTween = PositionTween
                        self.VisibilityScaleTween = ScaleTween
                        ScaleTween:Play()
                        PositionTween.Completed:Once(function(State)
                            if self.WindowSyncToken ~= Token or self.WindowSyncTween ~= PositionTween then return end
                            self.WindowSyncTween = nil
                            self.VisibilityScaleTween = nil
                            if State == Enum.PlaybackState.Completed then
                                SetOutlineTransparency(0)
                            end
                        end)
                        PositionTween:Play()
                    end
                    return
                end

                if not Panel.Visible then
                    self.WindowClosingForMain = false
                    SetOutlineTransparency(1)
                    return
                end

                self.WindowClosingForMain = true
                local RestorePosition = Panel.Position
                TweenOutlineTransparency(1, Motion)
                local ExitTween
                if UseFade == true then
                    ExitTween = TweenService:Create(Panel, Motion, { GroupTransparency = 1 })
                else
                    ExitTween = TweenService:Create(Panel, Motion, {
                        Position = RestorePosition + UDim2.fromOffset(0, 8),
                    })
                    self.VisibilityScaleTween = TweenService:Create(PanelScale, Motion, { Scale = 0.972 })
                    self.VisibilityScaleTween:Play()
                end
                self.WindowSyncTween = ExitTween
                ExitTween.Completed:Once(function(State)
                    if self.WindowSyncToken ~= Token or self.WindowSyncTween ~= ExitTween then return end
                    self.WindowSyncTween = nil
                    self.VisibilityScaleTween = nil
                    self.WindowClosingForMain = false
                    if State == Enum.PlaybackState.Completed and not Library.Toggled and self.Visible then
                        Panel.Visible = false
                        Panel.GroupTransparency = 1
                        Panel.Position = RestorePosition
                        PanelScale.Scale = 1
                        SetOutlineTransparency(1)
                    end
                end)
                ExitTween:Play()
            end

            -- The main CanvasGroup toggle intentionally waits two Heartbeats before
            -- starting its own fade. Start the preview on that same frame so even its
            -- outer UIStroke highlight enters/exits in lockstep with the main UI.
            if UseFade == true then
                task.spawn(function()
                    RunService.Heartbeat:Wait()
                    RunService.Heartbeat:Wait()
                    ApplyVisibility()
                end)
            else
                ApplyVisibility()
            end
            return self
        end

        function Preview:Show()
            return self:SetVisible(true)
        end

        function Preview:Hide()
            return self:SetVisible(false)
        end

        function Preview:Toggle()
            return self:SetVisible(not self.Visible)
        end

        local function AddOverlayItem(Key, InstanceObject)
            Preview.OverlayCount += 1
            Key = tostring(Key or ("item_" .. tostring(Preview.OverlayCount)))
            local Previous = Preview.OverlayItems[Key]
            if Previous and Previous.Parent then
                Previous:Destroy()
            end
            Preview.OverlayItems[Key] = InstanceObject
            return Key
        end

        function Preview:AddText(Key, Text, Options)
            Options = typeof(Options) == "table" and Options or {}
            local Label = New("TextLabel", {
                BackgroundTransparency = 1,
                Position = Options.Position or UDim2.fromOffset(8, 34 + (Preview.OverlayCount * 16)),
                Size = Options.Size or UDim2.new(1, -16, 0, 15),
                Text = tostring(Text or ""),
                TextColor3 = Options.Color or "FontColor",
                TextSize = math.clamp(tonumber(Options.TextSize) or 10, 8, 20),
                TextTransparency = math.clamp(tonumber(Options.Transparency) or 0, 0, 1),
                TextWrapped = Options.Wrapped == true,
                TextXAlignment = Options.Align or Enum.TextXAlignment.Left,
                ZIndex = 12430,
                Parent = Options.Parent or Overlay,
            })
            Key = AddOverlayItem(Key, Label)
            Preview.TextItems[Key] = Label
            return Label
        end

        function Preview:SetText(Key, Text)
            local Label = self.TextItems[tostring(Key)]
            if Label and Label.Parent then Label.Text = tostring(Text or "") end
        end

        function Preview:AddBadge(Key, Text, Options)
            Options = typeof(Options) == "table" and Options or {}
            local Badge = New("TextLabel", {
                BackgroundColor3 = Options.BackgroundColor or "MainColor",
                BackgroundTransparency = tonumber(Options.BackgroundTransparency) or 0.08,
                Position = Options.Position or UDim2.fromOffset(8, 36),
                Size = Options.Size or UDim2.fromOffset(64, 18),
                Text = tostring(Text or ""),
                TextColor3 = Options.Color or "FontColor",
                TextSize = math.clamp(tonumber(Options.TextSize) or 9, 8, 16),
                TextXAlignment = Enum.TextXAlignment.Center,
                ZIndex = 12430,
                Parent = Options.Parent or Overlay,
            })
            New("UICorner", { CornerRadius = UDim.new(0, 3), Parent = Badge })
            New("UIStroke", { Color = Options.StrokeColor or "OutlineColor", Transparency = 0.58, Parent = Badge })
            Key = AddOverlayItem(Key, Badge)
            Preview.Badges[Key] = Badge
            return Badge
        end

        function Preview:SetBadge(Key, Text)
            local Badge = self.Badges[tostring(Key)]
            if Badge and Badge.Parent then Badge.Text = tostring(Text or "") end
        end

        function Preview:AddImage(Key, Image, Options)
            Options = typeof(Options) == "table" and Options or {}
            local Picture = New("ImageLabel", {
                BackgroundTransparency = 1,
                Position = Options.Position or UDim2.fromOffset(8, 58),
                Size = Options.Size or UDim2.fromOffset(28, 28),
                Image = tostring(Image or ""),
                ImageColor3 = Options.ImageColor or Color3.new(1, 1, 1),
                ScaleType = Options.ScaleType or Enum.ScaleType.Fit,
                ZIndex = 12430,
                Parent = Options.Parent or Overlay,
            })
            Key = AddOverlayItem(Key, Picture)
            Preview.Images[Key] = Picture
            return Picture
        end

        function Preview:AddBar(Key, LabelText, Value, Maximum, Options)
            Options = typeof(Options) == "table" and Options or {}
            local HolderBar = New("Frame", {
                BackgroundColor3 = Options.BackgroundColor or "MainColor",
                BackgroundTransparency = 0.1,
                Position = Options.Position or UDim2.new(0, 8, 1, -25),
                Size = Options.Size or UDim2.new(1, -16, 0, 15),
                ZIndex = 12430,
                Parent = Options.Parent or Overlay,
            })
            New("UICorner", { CornerRadius = UDim.new(0, 3), Parent = HolderBar })
            local Fill = New("Frame", {
                BackgroundColor3 = Options.FillColor or "AccentColor",
                BorderSizePixel = 0,
                Size = UDim2.fromScale(0, 1),
                ZIndex = 12431,
                Parent = HolderBar,
            })
            New("UICorner", { CornerRadius = UDim.new(0, 3), Parent = Fill })
            local Label = New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(5, 0),
                Size = UDim2.new(1, -10, 1, 0),
                Text = tostring(LabelText or Key),
                TextColor3 = Options.TextColor or "FontColor",
                TextSize = math.clamp(tonumber(Options.TextSize) or 9, 8, 15),
                ZIndex = 12432,
                Parent = HolderBar,
            })
            local Bar = { Holder = HolderBar, Fill = Fill, Label = Label, Value = 0, Maximum = 1 }
            function Bar:SetValue(NewValue, NewMaximum)
                self.Maximum = math.max(tonumber(NewMaximum) or self.Maximum, 0.0001)
                self.Value = math.clamp(tonumber(NewValue) or 0, 0, self.Maximum)
                TweenService:Create(self.Fill, TweenInfo.new(0.16, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                    Size = UDim2.fromScale(self.Value / self.Maximum, 1),
                }):Play()
            end
            function Bar:SetText(NewText) self.Label.Text = tostring(NewText or "") end
            Bar:SetValue(Value or 0, Maximum or 1)
            Key = AddOverlayItem(Key, HolderBar)
            Preview.Bars[Key] = Bar
            return Bar
        end

        function Preview:SetBarValue(Key, Value, Maximum)
            local Bar = self.Bars[tostring(Key)]
            if Bar then Bar:SetValue(Value, Maximum) end
        end

        function Preview:AddButton(Key, Text, Callback, Options)
            if typeof(Key) == "string" and typeof(Text) == "function" then
                Options = Callback
                Callback = Text
                Text = Key
                Key = nil
            end
            Options = typeof(Options) == "table" and Options or {}
            local Button = New("TextButton", {
                AutoButtonColor = false,
                BackgroundColor3 = Options.BackgroundColor or "MainColor",
                BackgroundTransparency = 0.08,
                Position = Options.Position or UDim2.new(1, -80, 1, -26),
                Size = Options.Size or UDim2.fromOffset(72, 19),
                Text = tostring(Text or "Action"),
                TextColor3 = Options.Color or "FontColor",
                TextSize = math.clamp(tonumber(Options.TextSize) or 9, 8, 15),
                ZIndex = 12433,
                Parent = Options.Parent or Overlay,
            })
            New("UICorner", { CornerRadius = UDim.new(0, 3), Parent = Button })
            New("UIStroke", { Color = "OutlineColor", Transparency = 0.55, Parent = Button })
            Button.MouseEnter:Connect(function()
                TweenService:Create(Button, Library.TweenInfo, { BackgroundTransparency = 0 }):Play()
            end)
            Button.MouseLeave:Connect(function()
                TweenService:Create(Button, Library.TweenInfo, { BackgroundTransparency = 0.08 }):Play()
            end)
            local Connection = Button.Activated:Connect(function()
                if not Preview.Destroyed and typeof(Callback) == "function" then
                    Library:SafeCallback(Callback, Preview, Button)
                end
            end)
            table.insert(Preview.CustomConnections, Connection)
            Key = AddOverlayItem(Key, Button)
            return Button
        end

        function Preview:RemoveItem(Key)
            Key = tostring(Key)
            local Item = self.OverlayItems[Key]
            if Item and Item.Parent then Item:Destroy() end
            self.OverlayItems[Key] = nil
            self.TextItems[Key] = nil
            self.Badges[Key] = nil
            self.Images[Key] = nil
            self.Bars[Key] = nil
        end

        BindPlayerHealth = function(TargetPlayer, Character)
            ClearHealthConnections()
            local Humanoid = Character and Character:FindFirstChildOfClass("Humanoid")
            if not Humanoid and Character then Humanoid = Character:WaitForChild("Humanoid", 5) end
            if not Humanoid or Preview.Destroyed then return end
            if not Preview.HealthDemoActive then Preview:SetHealth(Humanoid.Health, Humanoid.MaxHealth) end
            table.insert(Preview.HealthConnections, Humanoid.HealthChanged:Connect(function(Value)
                if not Preview.Destroyed and not Preview.HealthDemoActive then Preview:SetHealth(Value, Humanoid.MaxHealth) end
            end))
            table.insert(Preview.HealthConnections, Humanoid:GetPropertyChangedSignal("MaxHealth"):Connect(function()
                if not Preview.Destroyed and not Preview.HealthDemoActive then Preview:SetHealth(Humanoid.Health, Humanoid.MaxHealth) end
            end))
        end

        function Preview:SetESPStyle(ESP)
            ESP = typeof(ESP) == "table" and ESP or {}
            if ESP.Enabled ~= nil then self.ESPEnabled = ESP.Enabled == true end
            if ESP.Box ~= nil then self.BoxEnabled = ESP.Box == true end
            if ESP.Health ~= nil then self.HealthEnabled = ESP.Health == true end
            if ESP.Name ~= nil then self.NameEnabled = ESP.Name == true end
            if ESP.Distance ~= nil then self.DistanceEnabled = ESP.Distance == true end
            if typeof(ESP.BoxColor) == "Color3" then BoxStroke.Color = ESP.BoxColor end
            if ESP.NameColor then NameLabel.TextColor3 = ESP.NameColor end
            if ESP.HealthTextColor then HealthText.TextColor3 = ESP.HealthTextColor; HealthValueLabel.TextColor3 = ESP.HealthTextColor end
            if ESP.HealthTopColor and ESP.HealthMiddleColor and ESP.HealthBottomColor then
                self:SetHealthGradient(ESP.HealthTopColor, ESP.HealthMiddleColor, ESP.HealthBottomColor)
            end
            if ESP.BoxThickness then self:SetESPThickness(ESP.BoxThickness) end
            if ESP.BoxTransparency then self:SetESPTransparency(ESP.BoxTransparency) end
            if typeof(self.ESPAdapter) == "table" then
                if ESP.Box ~= nil then self.ESPAdapter.BoxEnabled = ESP.Box == true end
                if ESP.Health ~= nil then self.ESPAdapter.HealthEnabled = ESP.Health == true end
                if ESP.Name ~= nil then self.ESPAdapter.NameEnabled = ESP.Name == true end
                if ESP.Distance ~= nil then self.ESPAdapter.DistanceEnabled = ESP.Distance == true end
                if ESP.BoxColor then self.ESPAdapter.BoxColor = ESP.BoxColor end
                if ESP.BoxThickness then self.ESPAdapter.BoxThickness = ESP.BoxThickness end
                if ESP.BoxTransparency then self.ESPAdapter.BoxTransparency = ESP.BoxTransparency end
                if type(self.ESPAdapter.SetStyle) == "function" then
                    pcall(self.ESPAdapter.SetStyle, self.ESPAdapter, ESP)
                end
            end
            Overlay.Visible = self.ESPEnabled
            SetESPVisibility()
            return self
        end

        function Preview:Destroy()
            if self.Destroyed then return end
            self.Destroyed = true
            self.LoadToken += 1
            for _, Connection in ipairs(self.Connections) do
                if Connection and Connection.Connected then Connection:Disconnect() end
            end
            for _, Connection in ipairs(self.CustomConnections) do
                if Connection and Connection.Connected then Connection:Disconnect() end
            end
            ClearHealthConnections()
            self:StopHealthDemo(true)
            self:UnbindESP()
            if self.CancelOutlineTweens then self:CancelOutlineTweens() end
            if self.HealthDisplayTween then
                pcall(self.HealthDisplayTween.Cancel, self.HealthDisplayTween)
                self.HealthDisplayTween = nil
            end
            StopIdleTrack()
            if self.Trigger and self.Trigger.Destroy then
                pcall(self.Trigger.Destroy, self.Trigger)
                self.Trigger = nil
            end
            if self.Model and self.Model.Parent then self.Model:Destroy() end
            if Panel and Panel.Parent then Panel:Destroy() end
            local Index = table.find(Library.StandalonePreviewers, self)
            if Index then table.remove(Library.StandalonePreviewers, Index) end
        end

        local ControlParent = Config.ControlParent
        if Mode == "toggle" or Mode == "button" then
            if not ControlParent or typeof(ControlParent) ~= "table" then
                warn("Oxe: Previewer Mode '" .. Mode .. "' requires ControlParent; using default visibility")
                Mode = "default"
                Preview.Mode = Mode
            elseif Mode == "toggle" then
                local StartVisible = Config.DefaultVisible == true
                local TriggerId = Config.Id and (tostring(Config.Id) .. "_PreviewToggle") or nil
                local ToggleInfo = {
                    Text = Config.TriggerText or "Show ESP preview",
                    Default = StartVisible,
                    Callback = function(Value)
                        if not Preview.SyncingTrigger then
                            Preview:SetVisible(Value)
                        end
                    end,
                }
                Preview.Trigger = TriggerId and ControlParent:AddToggle(TriggerId, ToggleInfo) or ControlParent:AddToggle(ToggleInfo)
                Preview.Trigger.Type = "Toggle"
            else
                local TriggerId = Config.Id and (tostring(Config.Id) .. "_PreviewButton") or nil
                local ButtonInfo = {
                    Text = Config.ShowText or "Show ESP preview",
                    Func = function()
                        Preview:Toggle()
                    end,
                }
                Preview.Trigger = TriggerId and ControlParent:AddButton(TriggerId, ButtonInfo) or ControlParent:AddButton(ButtonInfo)
                Preview.Trigger.Type = "Button"
            end
        end

        Close.Activated:Connect(function() Preview:Hide() end)

        local Dragging = false
        local DragInput
        local DragStart
        local StartRelativePosition
        Header.InputBegan:Connect(function(Input)
            if Config.Draggable ~= true then return end
            if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                if Library:MouseIsOverFrame(Close, Input.Position) then return end
                Dragging = true
                DragStart = Input.Position
                local MainPosition = MainFrame.AbsolutePosition
                StartRelativePosition = Vector2.new(
                    Panel.AbsolutePosition.X - MainPosition.X,
                    Panel.AbsolutePosition.Y - MainPosition.Y
                )
                DragInput = Input
            end
        end)
        table.insert(Preview.Connections, UserInputService.InputChanged:Connect(function(Input)
            if not Dragging then return end
            if Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch then
                local Delta = Input.Position - DragStart
                UserRelativePosition = StartRelativePosition + Delta
                UpdateDock()
            end
        end))
        table.insert(Preview.Connections, UserInputService.InputEnded:Connect(function(Input)
            if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                Dragging = false
                DragInput = nil
            end
        end))

        table.insert(Preview.Connections, MainFrame:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
            UpdateDock()
        end))
        table.insert(Preview.Connections, MainFrame:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
            UpdateDock()
        end))
        table.insert(Preview.Connections, MainFrame:GetPropertyChangedSignal("Visible"):Connect(function()
            if not FollowWindow or not Preview.Visible then
                return
            end
            if MainFrame.Visible then
                if not Panel.Visible and not Preview.WindowSyncTween then
                    local Motion, UseFade = GetMainWindowMotion(true)
                    Preview:SyncMainWindowVisibility(true, Motion, UseFade)
                end
            elseif not Preview.WindowClosingForMain and not Preview.WindowSyncTween then
                Panel.Visible = false
                Panel.GroupTransparency = 1
                PanelScale.Scale = 1
                SetOutlineTransparency(1)
            end
        end))

        table.insert(Preview.Connections, RunService.RenderStepped:Connect(function(Delta)
            if Preview.Destroyed or not Preview.Model or not Preview.Model.Parent then return end
            if Preview.SpinEnabled and Preview.BasePivot then
                Preview.SpinAngle = (Preview.SpinAngle + Delta * Preview.SpinSpeed) % (math.pi * 2)
                local Base = Preview.BasePivot
                local Rotation = Base - Base.Position
                pcall(function()
                    Preview.Model:PivotTo(CFrame.new(Base.Position) * CFrame.Angles(0, Preview.SpinAngle, 0) * Rotation)
                end)
            end
            -- The base library never draws ESP. A user-supplied adapter receives the
            -- cloned R6 dummy, viewport camera and overlay every frame.
            local Adapter = Preview.ESPAdapter
            if Adapter and Preview.ESPEnabled and not Preview.ESPAdapterFailed then
                local Context = Preview:GetViewportContext()
                local Success, ErrorMessage
                if type(Adapter) == "function" then
                    Success, ErrorMessage = pcall(Adapter, Context, Delta)
                elseif typeof(Adapter) == "table" then
                    local Render = Adapter.Render or Adapter.Update
                    if type(Render) == "function" then
                        Success, ErrorMessage = pcall(Render, Adapter, Context, Delta)
                    end
                end
                if Success == false then
                    Preview.ESPAdapterErrorCount = (Preview.ESPAdapterErrorCount or 0) + 1
                    if not Preview.ESPAdapterError then
                        Preview.ESPAdapterError = tostring(ErrorMessage)
                        warn("Oxe: custom ESP adapter render error (will retry): " .. Preview.ESPAdapterError)
                    end
                    -- A transient first-frame / viewport-layout error must not
                    -- permanently disable the adapter. Clear the visible error
                    -- after a successful frame below.
                elseif Success == true then
                    Preview.ESPAdapterErrorCount = 0
                    Preview.ESPAdapterError = nil
                    Preview.ESPAdapterFailed = false
                end
            end
            if Preview.Player and Preview.DistanceEnabled then
                local TargetCharacter = Preview.Player.Character
                local LocalCharacter = LocalPlayer and LocalPlayer.Character
                local TargetRoot = TargetCharacter and TargetCharacter:FindFirstChild("HumanoidRootPart")
                local LocalRoot = LocalCharacter and LocalCharacter:FindFirstChild("HumanoidRootPart")
                if TargetRoot and LocalRoot then
                    Preview:SetDistance((TargetRoot.Position - LocalRoot.Position).Magnitude)
                end
            end
        end))

        if Config.Object then
            Preview:SetObject(Config.Object, Config.Clone ~= false)
            if Player then
                Preview.Player = Player
                if Config.TrackHealth ~= false and Config.DemoHealth ~= true and Player.Character then
                    task.spawn(BindPlayerHealth, Player, Player.Character)
                end
            end
        elseif Player then
            Preview:SetPlayer(Player, Config.TrackCharacter ~= false)
        end
        if not Config.Object and not Player then
            Preview:SetStatus("No player or object selected")
        end
        if typeof(Config.Build) == "function" then
            local Success, ErrorMessage = pcall(Config.Build, Preview, Overlay)
            if not Success then
                warn("Oxe: previewer build callback failed: " .. tostring(ErrorMessage))
            end
        end

        ApplyHealthVisual(HealthDriver.Value)
        SetESPVisibility()
        if Config.ESPEnabled == false then
            Preview.ESPEnabled = false
            Overlay.Visible = false
        else
            -- The overlay starts empty; user ESP code may attach through BindESP().
            Overlay.Visible = true
        end
        if Config.Health ~= nil then
            Preview:SetHealth(Config.Health, Config.MaxHealth or 100, false)
        else
            Preview:SetHealth(100, 100, false)
        end
        if Config.DemoHealth == true then
            Preview:PlayHealthDemo(typeof(Config.DemoHealthOptions) == "table" and Config.DemoHealthOptions or {})
        end
        UpdateDock()
        table.insert(Library.StandalonePreviewers, Preview)

        local StartVisible = if Mode == "default" then Config.DefaultVisible ~= false else Config.DefaultVisible == true
        Preview:SetVisible(StartVisible)
        return Preview
    end

    Library.AddPreviewer = function(SelfOrConfig, Config)
        return Window:AddPreviewer(Config or SelfOrConfig)
    end

    function Window:AddTab(...)
        return CreateTab(nil, ...)
    end

    function Window:AddKeyTab(...)
        local Name = nil
        local Icon = nil
        local Description = nil
        local Tooltip = nil
        local Order = nil

        if select("#", ...) == 1 and typeof(...) == "table" then
            local Info = select(1, ...)
            Name = Info.Name or "Tab"
            Icon = Info.Icon
            Description = Info.Description
            Tooltip = Info.Tooltip
            Order = Info.Order
        else
            Name = select(1, ...) or "Tab"
            Icon = select(2, ...)
            Description = select(3, ...)
            Order = select(4, ...)
        end

        if not tonumber(Order) then
            Order = #Tabs:GetChildren()
        end

        Icon = Icon or "key"

        local TabButton: TextButton
        local TabIndicator
        local TabLabel
        local TabIcon

        local TabContainer

        Icon = if Icon == "key" then KeyIcon else Library:GetCustomIcon(Icon)
        do
            TabButton = New("TextButton", {
                BackgroundColor3 = "MainColor",
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 40),
                Text = "",
                LayoutOrder = Order,
                Parent = Tabs,
            })
            New("UICorner", {
                CornerRadius = UDim.new(0, TabButtonsStyle.CornerRadius),
                Parent = TabButton,
            })

            if TabButtonsStyle.Indicator then
                TabIndicator = New("Frame", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    BackgroundColor3 = "AccentColor",
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, -2, 0.5, 0),
                    Size = UDim2.fromOffset(TabButtonsStyle.IndicatorWidth, TabButtonsStyle.IndicatorHeight),
                    Parent = TabButton,
                })

                New("UICorner", {
                    CornerRadius = UDim.new(1, 0),
                    Parent = TabIndicator,
                })
            end

            local ButtonHolder = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Parent = TabButton,
            })
            local ButtonPadding = New("UIPadding", {
                PaddingBottom = UDim.new(0, IsCompact and 6 or 11),
                PaddingLeft = UDim.new(0, IsCompact and 6 or 12),
                PaddingRight = UDim.new(0, IsCompact and 6 or 12),
                PaddingTop = UDim.new(0, IsCompact and 6 or 11),
                Parent = ButtonHolder,
            })

            TabLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(30, 0),
                Size = UDim2.new(1, -30, 1, 0),
                Text = Name,
                TextSize = 16,
                TextTransparency = 0.5,
                TextXAlignment = Enum.TextXAlignment.Left,
                Visible = not IsCompact,
                Parent = ButtonHolder,
            })

            if Icon then
                TabIcon = Library:CreateIcon(Icon, {
                    ImageColor3 = Icon.Custom and "WhiteColor" or "AccentColor",
                    ImageTransparency = 0.5,
                    Size = UDim2.fromScale(1, 1),
                    SizeConstraint = IsCompact and Enum.SizeConstraint.RelativeXY or Enum.SizeConstraint.RelativeYY,
                    Parent = ButtonHolder,
                })
            end

            table.insert(Library.TabButtons, {
                Label = TabLabel,
                Padding = ButtonPadding,
                Icon = TabIcon,
            })

            --// Tab Container \\--
            TabContainer = New("ScrollingFrame", {
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                CanvasSize = UDim2.fromScale(0, 0),
                ScrollBarThickness = 0,
                Position = UDim2.fromScale(0, 0),
                Size = UDim2.fromScale(1, 1),
                Visible = false,
                Parent = Container,
            })
            New("UIListLayout", {
                HorizontalAlignment = Enum.HorizontalAlignment.Center,
                Padding = UDim.new(0, 8),
                VerticalAlignment = Enum.VerticalAlignment.Center,
                Parent = TabContainer,
            })
            New("UIPadding", {
                PaddingLeft = UDim.new(0, 1),
                PaddingRight = UDim.new(0, 1),
                Parent = TabContainer,
            })
        end

        --// Tab Table \\--
        local Tab = {
            Description = Description,
            IsKeyTab = true,

            Tooltip = Tooltip,
            TooltipTable = nil,

            Elements = {},

            Window = Window,
            Button = TabButton,
            Container = TabContainer
        }

        function Tab:AddKeyBox(Callback)
            assert(typeof(Callback) == "function", "Callback must be a function")

            local Holder = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.new(0.75, 0, 0, 21),
                Parent = TabContainer,
            })

            local Box = New("TextBox", {
                BackgroundColor3 = "MainColor",
                PlaceholderText = "Key",
                Size = UDim2.new(1, -71, 1, 0),
                TextSize = 14,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = Holder,
            })
            New("UIPadding", {
                PaddingLeft = UDim.new(0, 8),
                PaddingRight = UDim.new(0, 8),
                Parent = Box,
            })
            local BoxStroke = New("UIStroke", {
                Color = "OutlineColor",
                Parent = Box,
            })
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                    Parent = Box,
                })
            )

            Box.Focused:Connect(function()
                Library.Registry[BoxStroke].Color = "AccentColor"
                TweenService:Create(BoxStroke, Library.TweenInfo, {
                    Color = Library.Scheme.AccentColor,
                }):Play()
            end)

            Box.FocusLost:Connect(function()
                Library.Registry[BoxStroke].Color = "OutlineColor"
                TweenService:Create(BoxStroke, Library.TweenInfo, {
                    Color = Library.Scheme.OutlineColor,
                }):Play()
            end)

            local Button = New("TextButton", {
                AnchorPoint = Vector2.new(1, 0),
                BackgroundColor3 = "MainColor",
                Position = UDim2.fromScale(1, 0),
                Size = UDim2.new(0, 63, 1, 0),
                Text = "Execute",
                TextSize = 14,
                TextTransparency = 0.4,
                Parent = Holder,
            })
            New("UIStroke", {
                Color = "OutlineColor",
                Parent = Button,
            })
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                    Parent = Button,
                })
            )

            Button.MouseEnter:Connect(function()
                TweenService:Create(Button, Library.TweenInfo, {
                    TextTransparency = 0,
                }):Play()
            end)

            Button.MouseLeave:Connect(function()
                TweenService:Create(Button, Library.TweenInfo, {
                    TextTransparency = 0.4,
                }):Play()
            end)

            Button.InputBegan:Connect(function(Input)
                if not IsClickInput(Input) then
                    return
                end

                if not Library:MouseIsOverFrame(Button, Input.Position) then
                    return
                end

                Callback(Box.Text)
            end)
        end

        function Tab:Destroy()
            if TabContainer then
                TabContainer:Destroy()
            end

            if TabButton then
                for Index, Entry in Library.TabButtons do
                    if typeof(Entry) == "table" and Entry.Button == TabButton then
                        table.remove(Library.TabButtons, Index)
                        break
                    end
                end

                TabButton:Destroy()
            end

            Library.Tabs[Name] = nil
            if Library.RefreshWindowDeck then
                task.defer(Library.RefreshWindowDeck)
            end
        end

        function Tab:SetOrder(NewOrder: number)
            Order = NewOrder
            TabButton.LayoutOrder = Order
        end

        function Tab:RefreshSides() end
        function Tab:Resize() end
        function Tab:UpdateCorners() end

        function Tab:Hover(Hovering)
            if Library.ActiveTab == Tab then
                return
            end

            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextTransparency = Hovering and 0.25 or 0.5,
            }):Play()
            if TabIcon then
                TweenIcon(TabIcon, { ImageTransparency = Hovering and 0.25 or 0.5 })
            end
        end

        function Tab:Show()
            if Library.ActiveTab == Tab then
                return
            end

            if Library.ActiveTab then
                Library.ActiveTab:Hide()
            end

            TweenService:Create(TabButton, Library.TweenInfo, {
                BackgroundTransparency = 0,
            }):Play()

            if TabIndicator then
                TweenService:Create(TabIndicator, Library.TweenInfo, {
                    BackgroundTransparency = 0,
                }):Play()
            end

            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextTransparency = 0,
            }):Play()

            if TabIcon then
                TweenIcon(TabIcon, { ImageTransparency = 0 })
            end

            Library:PlayTabAnimation(Tab, true)

            if Description then
                Window:ShowTabInfo(Name, Description)
            end

            Tab:RefreshSides()

            Library.ActiveTab = Tab

            if Library.Searching then
                Library:UpdateSearch(Library.SearchText)
            end
        end

        function Tab:Hide()
            TweenService:Create(TabButton, Library.TweenInfo, {
                BackgroundTransparency = 1,
            }):Play()

            if TabIndicator then
                TweenService:Create(TabIndicator, Library.TweenInfo, {
                    BackgroundTransparency = 1,
                }):Play()
            end

            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextTransparency = 0.5,
            }):Play()

            if TabIcon then
                TweenIcon(TabIcon, { ImageTransparency = 0.5 })
            end

            Library:PlayTabAnimation(Tab, false)
            Window:HideTabInfo()

            Library.PreviousTab = Tab
            Library.ActiveTab = nil
        end

        function Tab:SetVisible(Visible: boolean)
            TabButton.Visible = Visible

            if not Visible and Library.ActiveTab == Tab then
                Tab:Hide()
            end
        end

        function Tab:SetTooltip(Text: string?)
            Tab.Tooltip = Text

            if Tab.TooltipTable then
                Tab.TooltipTable:Destroy()
                Tab.TooltipTable = nil
            end

            if typeof(Text) == "string" then
                Tab.TooltipTable = Library:AddTooltip(Text, nil, TabButton)
            end
        end

        --// Execution \\--
        if typeof(Tooltip) == "string" then
            Tab.TooltipTable = Library:AddTooltip(Tooltip, nil, TabButton)
        end

        if not Library.ActiveTab then
            Tab:Show()
        end

        TabButton.MouseEnter:Connect(function()
            Tab:Hover(true)
        end)
        TabButton.MouseLeave:Connect(function()
            Tab:Hover(false)
        end)
        TabButton.Activated:Connect(Tab.Show)

        Tab.Container = TabContainer
        setmetatable(Tab, BaseGroupbox)

        Library.Tabs[Name] = Tab
        Library.QuickOrder = (Library.QuickOrder or 0) + 1
        Tab.QuickIndex, Tab.QuickName = Library.QuickOrder, Name
        Tab.QuickIcon = Icon
        if Library.RefreshWindowDeck then
            task.defer(Library.RefreshWindowDeck)
        end

        return Tab
    end

    function Window:AddCustomTab(...)
        local Name = nil
        local Icon = nil
        local Description = nil
        local Tooltip = nil
        local Order = nil

        if select("#", ...) == 1 and typeof(...) == "table" then
            local Info = select(1, ...)
            Name = Info.Name or "Tab"
            Icon = Info.Icon
            Description = Info.Description
            Tooltip = Info.Tooltip
            Order = Info.Order
        else
            Name = select(1, ...) or "Tab"
            Icon = select(2, ...)
            Description = select(3, ...)
            Order = select(4, ...)
        end

        if not tonumber(Order) then
            Order = #Tabs:GetChildren()
        end

        local TabButton: TextButton
        local TabIndicator
        local TabLabel
        local TabIcon

        local TabContainer

        Icon = Library:GetCustomIcon(Icon)
        do
            TabButton = New("TextButton", {
                BackgroundColor3 = "MainColor",
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 40),
                Text = "",
                LayoutOrder = Order,
                Parent = Tabs,
            })
            New("UICorner", {
                CornerRadius = UDim.new(0, TabButtonsStyle.CornerRadius),
                Parent = TabButton,
            })

            if TabButtonsStyle.Indicator then
                TabIndicator = New("Frame", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    BackgroundColor3 = "AccentColor",
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, -2, 0.5, 0),
                    Size = UDim2.fromOffset(TabButtonsStyle.IndicatorWidth, TabButtonsStyle.IndicatorHeight),
                    Parent = TabButton,
                })

                New("UICorner", {
                    CornerRadius = UDim.new(1, 0),
                    Parent = TabIndicator,
                })
            end

            local ButtonHolder = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Parent = TabButton,
            })
            local ButtonPadding = New("UIPadding", {
                PaddingBottom = UDim.new(0, IsCompact and 6 or 11),
                PaddingLeft = UDim.new(0, IsCompact and 6 or 12),
                PaddingRight = UDim.new(0, IsCompact and 6 or 12),
                PaddingTop = UDim.new(0, IsCompact and 6 or 11),
                Parent = ButtonHolder,
            })

            TabLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(30, 0),
                Size = UDim2.new(1, -30, 1, 0),
                Text = Name,
                TextSize = 16,
                TextTransparency = 0.5,
                TextXAlignment = Enum.TextXAlignment.Left,
                Visible = not IsCompact,
                Parent = ButtonHolder,
            })

            if Icon then
                TabIcon = Library:CreateIcon(Icon, {
                    ImageColor3 = Icon.Custom and "WhiteColor" or "AccentColor",
                    ImageTransparency = 0.5,
                    Size = UDim2.fromScale(1, 1),
                    SizeConstraint = IsCompact and Enum.SizeConstraint.RelativeXY or Enum.SizeConstraint.RelativeYY,
                    Parent = ButtonHolder,
                })
            end

            table.insert(Library.TabButtons, {
                Label = TabLabel,
                Padding = ButtonPadding,
                Icon = TabIcon,
            })

            --// Tab Container \\--
            TabContainer = New("Frame", {
                BackgroundTransparency = 1,
                Position = UDim2.fromScale(0, 0),
                Size = UDim2.fromScale(1, 1),
                Visible = false,
                Parent = Container,
            })
        end

        --// Tab Table \\--
        local Tab = {
            Name = Name,
            Description = Description,
            IsCustomTab = true,

            Tooltip = Tooltip,
            TooltipTable = nil,

            Connections = {},
            Destroyed = false,

            Window = Window,
            Button = TabButton,
            Container = TabContainer,
            Sides = {},

            Groupboxes = {},
            Tabboxes = {},
            DependencyGroupboxes = {},
        }

        function Tab:RefreshSides() end
        function Tab:Resize() end
        function Tab:UpdateCorners() end

        function Tab:Hover(Hovering)
            if Library.ActiveTab == Tab then
                return
            end

            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextTransparency = Hovering and 0.25 or 0.5,
            }):Play()
            if TabIcon then
                TweenIcon(TabIcon, { ImageTransparency = Hovering and 0.25 or 0.5 })
            end
        end

        function Tab:Show()
            if Library.ActiveTab == Tab then
                return
            end

            if Library.ActiveTab then
                Library.ActiveTab:Hide()
            end

            TweenService:Create(TabButton, Library.TweenInfo, {
                BackgroundTransparency = 0,
            }):Play()

            if TabIndicator then
                TweenService:Create(TabIndicator, Library.TweenInfo, {
                    BackgroundTransparency = 0,
                }):Play()
            end

            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextTransparency = 0,
            }):Play()

            if TabIcon then
                TweenIcon(TabIcon, { ImageTransparency = 0 })
            end

            Library:PlayTabAnimation(Tab, true)

            if Description then
                Window:ShowTabInfo(Name, Description)
            end

            Library.ActiveTab = Tab

            if Library.Searching then
                Library:UpdateSearch(Library.SearchText)
            end
        end

        function Tab:Hide()
            TweenService:Create(TabButton, Library.TweenInfo, {
                BackgroundTransparency = 1,
            }):Play()

            if TabIndicator then
                TweenService:Create(TabIndicator, Library.TweenInfo, {
                    BackgroundTransparency = 1,
                }):Play()
            end

            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextTransparency = 0.5,
            }):Play()

            if TabIcon then
                TweenIcon(TabIcon, { ImageTransparency = 0.5 })
            end

            Library:PlayTabAnimation(Tab, false)
            Window:HideTabInfo()

            Library.PreviousTab = Tab
            Library.ActiveTab = nil
        end

        function Tab:SetVisible(Visible: boolean)
            TabButton.Visible = Visible

            if not Visible and Library.ActiveTab == Tab then
                Tab:Hide()
            end
        end

        function Tab:SetOrder(NewOrder: number)
            Order = NewOrder
            TabButton.LayoutOrder = Order
        end

        function Tab:SetTooltip(Text: string?)
            Tab.Tooltip = Text

            if Tab.TooltipTable then
                Tab.TooltipTable:Destroy()
                Tab.TooltipTable = nil
            end

            if typeof(Text) == "string" then
                Tab.TooltipTable = Library:AddTooltip(Text, nil, TabButton)
            end
        end

        function Tab:Destroy()
            Tab.Destroyed = true

            if Tab.Connections then
                for _, Connection in Tab.Connections do
                    Connection:Disconnect()
                end
            end

            if Tab.TooltipTable then
                Tab.TooltipTable:Destroy()
                Tab.TooltipTable = nil
            end

            if Library.ActiveTab == Tab then
                Tab:Hide()
            end

            if TabContainer then
                TabContainer:Destroy()
            end

            if TabButton then
                for Index, Entry in Library.TabButtons do
                    if typeof(Entry) == "table" and Entry.Button == TabButton then
                        table.remove(Library.TabButtons, Index)
                        break
                    end
                end

                TabButton:Destroy()
            end

            Library.Tabs[Name] = nil
            if Library.RefreshWindowDeck then
                task.defer(Library.RefreshWindowDeck)
            end
        end

        --// Execution \\--
        if typeof(Tooltip) == "string" then
            Tab.TooltipTable = Library:AddTooltip(Tooltip, nil, TabButton)
        end

        if not Library.ActiveTab then
            Tab:Show()
        end

        table.insert(Tab.Connections, TabButton.MouseEnter:Connect(function()
            Tab:Hover(true)
        end))
        table.insert(Tab.Connections, TabButton.MouseLeave:Connect(function()
            Tab:Hover(false)
        end))
        table.insert(Tab.Connections, TabButton.Activated:Connect(Tab.Show))

        Library.Tabs[Name] = Tab
        Library.QuickOrder = (Library.QuickOrder or 0) + 1
        Tab.QuickIndex, Tab.QuickName = Library.QuickOrder, Name
        Tab.QuickIcon = Icon
        if Library.RefreshWindowDeck then
            task.defer(Library.RefreshWindowDeck)
        end

        return TabContainer, Tab
    end

    function Window:AddDialog(Idx, Info)
        Info = Library:Validate(Info, Templates.Dialog)

        local DialogFrame
        local DialogOverlay
        local DialogContainer
        local ButtonsHolder
        local FooterButtonsList = {}

        DialogOverlay = New("TextButton", {
            AutoButtonColor = false,
            BackgroundColor3 = "DarkColor",
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Text = "",
            Active = false,
            ZIndex = 9000,
            Visible = true,
            Parent = MainFrame,
        })
        TweenService:Create(DialogOverlay, Library.TweenInfo, {
            BackgroundTransparency = 0.5,
        }):Play()

        DialogFrame = New("TextButton", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = "BackgroundColor",
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(300, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 1,
            Parent = DialogOverlay,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                Parent = DialogFrame,
            })
        )
        Library:AddOutline(DialogFrame)

        local InnerContainer = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            ZIndex = 2,
            Parent = DialogFrame,
        })
        local DialogScale = New("UIScale", {
            Scale = 0.95,
            Parent = DialogFrame,
        })
        TweenService:Create(DialogScale, Library.TweenInfo, {
            Scale = 1
        }):Play()
        local _InnerPadding = New("UIPadding", {
            PaddingBottom = UDim.new(0, 15),
            PaddingLeft = UDim.new(0, 15),
            PaddingRight = UDim.new(0, 15),
            PaddingTop = UDim.new(0, 15),
            Parent = InnerContainer,
        })
        local _InnerLayout = New("UIListLayout", {
            Padding = UDim.new(0, 10),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = InnerContainer,
        })

        local HeaderContainer = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            LayoutOrder = 1,
            ZIndex = 2,
            Parent = InnerContainer,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 6),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = HeaderContainer,
        })
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 5),
            Parent = HeaderContainer,
        })

        local TitleRow = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 20),
            AutomaticSize = Enum.AutomaticSize.Y,
            LayoutOrder = 1,
            ZIndex = 2,
            Parent = HeaderContainer,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 6),
            FillDirection = Enum.FillDirection.Horizontal,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = TitleRow,
        })

        if Info.Icon then
            local ParsedIcon = Library:GetCustomIcon(Info.Icon)
            if ParsedIcon then
                Library:CreateIcon(ParsedIcon, {
                    Size = UDim2.fromOffset(16, 16),
                    ImageColor3 = Info.TitleColor or "FontColor",
                    LayoutOrder = 1,
                    ZIndex = 2,
                    Parent = TitleRow,
                })
            end
        end

        local TitleLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 18),
            AutomaticSize = Enum.AutomaticSize.Y,
            Text = Info.Title,
            TextSize = 18,
            TextColor3 = Info.TitleColor or "FontColor",
            TextXAlignment = Enum.TextXAlignment.Left,
            LayoutOrder = 2,
            ZIndex = 2,
            Parent = TitleRow,
        })

        local DescriptionLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 14),
            AutomaticSize = Enum.AutomaticSize.Y,
            Text = Info.Description,
            TextSize = 14,
            TextTransparency = Info.DescriptionColor and 0 or 0.2,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextColor3 = Info.DescriptionColor or "FontColor",
            TextWrapped = true,
            LayoutOrder = 2,
            ZIndex = 2,
            Parent = HeaderContainer,
        })

        DialogContainer = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            LayoutOrder = 4,
            ZIndex = 2,
            Parent = InnerContainer,
        })
        local _DialogContainerLayout = New("UIListLayout", {
            Padding = UDim.new(0, 8),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = DialogContainer,
        })
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 5),
            Parent = DialogContainer,
        })

        local _Sep2 = New("Frame", {
            BackgroundColor3 = "OutlineColor",
            BackgroundTransparency = 0,
            BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, 1),
            LayoutOrder = 5,
            ZIndex = 2,
            Parent = InnerContainer,
        })

        ButtonsHolder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            LayoutOrder = 6,
            ZIndex = 2,
            Parent = InnerContainer,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 8),
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Right,
            Wraps = true,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = ButtonsHolder,
        })
        New("UIPadding", {
            PaddingTop = UDim.new(0, 5),
            Parent = ButtonsHolder,
        })

        local Dialog = {
            Destroyed = false,
            Elements = {},
            Container = DialogContainer,
            OutsideClickDismiss = Info.OutsideClickDismiss,
        }

        function Dialog:Resize()
            local MaxWidth = (MainFrame.AbsoluteSize.X / Library.DPIScale) * 0.75
            local MinWidth = 400

            local TotalButtonWidth = 0
            local ButtonCount = 0
            local HasButtons = false

            for _, BtnWrap in FooterButtonsList do
                HasButtons = true
                ButtonCount = ButtonCount + 1
                TotalButtonWidth = TotalButtonWidth + BtnWrap.Container.Size.X.Offset
            end

            local TargetWidth = MinWidth
            if HasButtons then
                local RequiredWidth = TotalButtonWidth + ((ButtonCount - 1) * 8) + 30
                TargetWidth = math.max(MinWidth, math.min(RequiredWidth, MaxWidth))
            end

            DialogFrame.Size = UDim2.fromOffset(TargetWidth, 0)

            local _DescX, DescY = Library:GetTextBounds(DescriptionLabel.Text, Library.Scheme.Font, 14, TargetWidth - 30)
            DescriptionLabel.Size = UDim2.new(1, 0, 0, DescY)

            local HasElements = false
            for _, v in DialogContainer:GetChildren() do
                if not v:IsA("UIListLayout") and not v:IsA("UIPadding") then
                    HasElements = true
                    break
                end
            end
            DialogContainer.Visible = HasElements

            ButtonsHolder.Visible = HasButtons
            _Sep2.Visible = HasButtons
        end

        function Dialog:SetTitle(Title)
            TitleLabel.Text = Title
            Dialog:Resize()
        end

        function Dialog:SetDescription(Description)
            DescriptionLabel.Text = Description
            Dialog:Resize()
        end

        function Dialog:Dismiss()
            if Dialog.Destroyed then
                return
            end

            Dialog.Destroyed = true

            if Library.ActiveDialog == Dialog then
                Library.ActiveDialog = nil
            end

            for Index = #Dialog.Elements, 1, -1 do
                local Element = Dialog.Elements[Index]
                if Element and Element.Destroy then
                    Element:Destroy()
                end
            end
            table.clear(Dialog.Elements)

            local CloseTween = TweenService:Create(DialogScale, Library.TweenInfo, { Scale = 0.95 })
            TweenService:Create(DialogOverlay, Library.TweenInfo, { BackgroundTransparency = 1 }):Play()
            CloseTween:Play()

            task.delay(Library.TweenInfo.Time, function()
                DialogOverlay:Destroy()
            end)
            Library.Dialogues[Idx] = nil
        end

        DialogOverlay.Activated:Connect(function()
            if Info.OutsideClickDismiss then
                Dialog:Dismiss()
            end
        end)

        function Dialog:RemoveFooterButton(ButtonIdx)
            if FooterButtonsList[ButtonIdx] then
                FooterButtonsList[ButtonIdx].Container:Destroy()
                FooterButtonsList[ButtonIdx] = nil
            end
        end

        function Dialog:SetButtonDisabled(ButtonIdx, Disabled)
            if FooterButtonsList[ButtonIdx] and type(FooterButtonsList[ButtonIdx].SetDisabled) == "function" then
                FooterButtonsList[ButtonIdx]:SetDisabled(Disabled)
            end
        end

        function Dialog:SetButtonOrder(ButtonIdx, Order)
            if FooterButtonsList[ButtonIdx] and FooterButtonsList[ButtonIdx].Container then
                FooterButtonsList[ButtonIdx].Container.LayoutOrder = Order
            end
        end

        function Dialog:AddFooterButton(ButtonIdx, ButtonInfo)
            Dialog:RemoveFooterButton(ButtonIdx)

            local WaitTime = ButtonInfo.WaitTime or 0

            local ButtonContainer = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.fromOffset(0, 26),
                LayoutOrder = ButtonInfo.Order or 0,
                ZIndex = 2,
                Parent = ButtonsHolder,
            })

            local BtnColor = "MainColor"
            local BtnOutline = "OutlineColor"
            local Variant = ButtonInfo.Variant or "Primary"

            if Variant == "Primary" then
                BtnColor = "FontColor"
                BtnOutline = "FontColor"
            elseif Variant == "Secondary" then
                BtnColor = "MainColor"
                BtnOutline = "OutlineColor"
            elseif Variant == "Destructive" then
                BtnColor = "DestructiveColor"
                BtnOutline = "DestructiveColor"
            elseif Variant == "Ghost" then
                BtnColor = "BackgroundColor"
                BtnOutline = "BackgroundColor"
            end

            local TextBtn = New("TextButton", {
                BackgroundColor3 = BtnColor,
                BorderColor3 = BtnOutline,
                BackgroundTransparency = WaitTime > 0 and 0.5 or 0,
                Size = UDim2.fromOffset(0, 26),
                Text = "",
                AutoButtonColor = false,
                ZIndex = 2,
                Parent = ButtonContainer,
            })
            Library:AddOutline(TextBtn)
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius),
                    Parent = TextBtn
                })
            )

            local _BtnPadding = New("UIPadding", {
                PaddingLeft = UDim.new(0, 15),
                PaddingRight = UDim.new(0, 15),
                Parent = TextBtn,
            })

            local TextColor = Library.Scheme.FontColor
            if Variant == "Primary" then
                TextColor = Library.Scheme.BackgroundColor
            elseif Variant == "Destructive" then
                TextColor = Color3.new(1, 1, 1)
            end

            local BtnLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Text = ButtonInfo.Title or ButtonIdx,
                TextColor3 = TextColor,
                TextTransparency = WaitTime > 0 and 0.5 or 0,
                TextSize = 14,
                ZIndex = 2,
                Parent = TextBtn,
            })

            local LabelX, _ = Library:GetTextBounds(BtnLabel.Text, Library.Scheme.Font, 14, 250)
            ButtonContainer.Size = UDim2.fromOffset(LabelX + 30, 26)
            TextBtn.Size = UDim2.fromOffset(LabelX + 30, 26)

            local ProgressBar
            if WaitTime > 0 then
                ProgressBar = New("Frame", {
                    BackgroundColor3 = "AccentColor",
                    BorderSizePixel = 0,
                    Position = UDim2.new(0, 0, 1, -2),
                    Size = UDim2.new(0, 0, 0, 2),
                    ZIndex = 2,
                    Parent = TextBtn,
                })
                table.insert(
                    Library.Corners,
                    New("UICorner", {
                        CornerRadius = UDim.new(0, Library.CornerRadius),
                        Parent = ProgressBar
                    })
                )
            end

            local IsActive = WaitTime <= 0

            local ButtonWrap = {
                Container = ButtonContainer,
                SetDisabled = function(self, Disabled)
                    IsActive = not Disabled
                    if Disabled then
                        TweenService:Create(TextBtn, Library.TweenInfo, { BackgroundTransparency = 0.5 }):Play()
                        TweenService:Create(BtnLabel, Library.TweenInfo, { TextTransparency = 0.5 }):Play()
                    else
                        TweenService:Create(TextBtn, Library.TweenInfo, { BackgroundTransparency = 0 }):Play()
                        TweenService:Create(BtnLabel, Library.TweenInfo, { TextTransparency = 0 }):Play()
                    end
                end
            }

            local ActiveColor = typeof(BtnColor) == "Color3" and BtnColor or Library.Scheme[BtnColor]
            local HoverColor = Variant == "Ghost" and Library.Scheme.MainColor or Library:GetBetterColor(ActiveColor, 10)

            TextBtn.MouseEnter:Connect(function()
                if not IsActive then return end
                TweenService:Create(TextBtn, Library.TweenInfo, {
                    BackgroundColor3 = HoverColor
                }):Play()
            end)
            TextBtn.MouseLeave:Connect(function()
                if not IsActive then return end
                TweenService:Create(TextBtn, Library.TweenInfo, {
                    BackgroundColor3 = ActiveColor
                }):Play()
            end)

            TextBtn.Activated:Connect(function()
                if not IsActive then return end
                if ButtonInfo.Callback then
                    ButtonInfo.Callback(Dialog)
                end
                if Info.AutoDismiss then
                    Dialog:Dismiss()
                end
            end)

            if WaitTime > 0 then
                TweenService:Create(ProgressBar, TweenInfo.new(WaitTime, Enum.EasingStyle.Linear), {
                    Size = UDim2.new(1, 0, 0, 2)
                }):Play()

                task.delay(WaitTime, function()
                    ButtonWrap:SetDisabled(false)
                    if ProgressBar then
                        TweenService:Create(ProgressBar, Library.TweenInfo, {
                            BackgroundTransparency = 1
                        }):Play()
                    end
                end)
            end

            FooterButtonsList[ButtonIdx] = ButtonWrap
        end

        for BIdx, BInfo in Info.FooterButtons do
            if type(BIdx) == "number" and BInfo.Id then BIdx = BInfo.Id end
            Dialog:AddFooterButton(BIdx, BInfo)
        end

        setmetatable(Dialog, BaseGroupbox)
        Library.Dialogues[Idx] = Dialog

        Dialog:Resize()

        Library.ActiveDialog = Dialog
        return Dialog
    end

    local DropTween, DropTarget, DropScaleTween
    local MainToggleMotionToken = 0
    local MainOpenMotion = TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    local MainCloseMotion = TweenInfo.new(0.18, Enum.EasingStyle.Quart, Enum.EasingDirection.In)

    local function SyncStandalonePreviewers(IsOpening)
        local UseFade = Library.Animations and Library.Animations.ToggleWindow == true
        local MotionInfo = UseFade and Library.WindowAnimationInfo or (IsOpening and MainOpenMotion or MainCloseMotion)
        for _, Preview in ipairs(Library.StandalonePreviewers or {}) do
            if Preview and not Preview.Destroyed and Preview.FollowWindowVisibility
                and typeof(Preview.SyncMainWindowVisibility) == "function" then
                pcall(Preview.SyncMainWindowVisibility, Preview, IsOpening, MotionInfo, UseFade)
            end
        end
    end

    function Window:Toggle(Value: boolean?)
        if Fading then
            return
        end

        if Library.ActiveLoading then
            if Value == true then
                return
            end

            if not Library.Toggled then
                return
            end
        end

        if typeof(Value) == "boolean" then
            Library.Toggled = Value
        else
            Library.Toggled = not Library.Toggled
        end

        SyncStandalonePreviewers(Library.Toggled)

        if Library.Animations and Library.Animations.ToggleWindow == true then
            local Toggled = Library.Toggled
            Fading = true

            local FadeGroup = New("CanvasGroup", {
                BackgroundTransparency = 1,
                GroupTransparency = Toggled and 1 or 0,
                Name = "MainFade",
                Size = UDim2.fromScale(1, 1),
                ZIndex = MainFrame.ZIndex,
                Parent = ScreenGui,
            })

            MainFrame.Visible = true
            MainFrame.Parent = FadeGroup

            task.spawn(function()
                RunService.Heartbeat:Wait()
                RunService.Heartbeat:Wait()

                TweenService:Create(FadeGroup, Library.WindowAnimationInfo, { GroupTransparency = Toggled and 0 or 1 }):Play()
                task.wait(Library.WindowAnimationInfo.Time)

                Fading = false
                if Library.Unloaded then
                    return
                end

                MainFrame.Visible = Library.Toggled
                MainFrame.Parent = ScreenGui
                FadeGroup:Destroy()
            end)
        else
            MainToggleMotionToken += 1
            local MotionToken = MainToggleMotionToken

            local WasPositionAnimating = DropTween ~= nil
            if DropTween then
                DropTween:Cancel()
                DropTween = nil
            end
            if DropScaleTween then
                DropScaleTween:Cancel()
                DropScaleTween = nil
            end
            if WasPositionAnimating and DropTarget then
                MainFrame.Position = DropTarget
            end

            local TargetPosition = MainFrame.Position
            local MainBaseScale = MainFrameScale
                and (Library.DPIScale - (tonumber(Library.ScalesOffset[MainFrameScale]) or 0))
                or 1
            if Library.Toggled then
                TargetPosition = MainFrame.Position
                DropTarget = TargetPosition
                MainFrame.Visible = true
                MainFrame.Position = TargetPosition + UDim2.fromOffset(0, 10)
                if MainFrameScale then
                    MainFrameScale.Scale = MainBaseScale * 0.972
                end

                local PositionTween = TweenService:Create(MainFrame, MainOpenMotion, {
                    Position = TargetPosition,
                })
                DropTween = PositionTween
                if MainFrameScale then
                    local ScaleTween = TweenService:Create(MainFrameScale, MainOpenMotion, { Scale = MainBaseScale })
                    DropScaleTween = ScaleTween
                    ScaleTween:Play()
                end
                PositionTween.Completed:Once(function()
                    if MotionToken ~= MainToggleMotionToken then
                        return
                    end
                    if DropTween == PositionTween then
                        DropTween = nil
                    end
                    if DropScaleTween then
                        DropScaleTween = nil
                    end
                    if not Library.Toggled then
                        MainFrame.Visible = false
                    end
                end)
                PositionTween:Play()
            else
                TargetPosition = MainFrame.Position
                DropTarget = TargetPosition
                local PositionTween = TweenService:Create(MainFrame, MainCloseMotion, {
                    Position = TargetPosition + UDim2.fromOffset(0, 8),
                })
                DropTween = PositionTween
                if MainFrameScale then
                    local ScaleTween = TweenService:Create(MainFrameScale, MainCloseMotion, { Scale = MainBaseScale * 0.972 })
                    DropScaleTween = ScaleTween
                    ScaleTween:Play()
                end
                PositionTween.Completed:Once(function(PlaybackState)
                    if MotionToken ~= MainToggleMotionToken then
                        return
                    end
                    if DropTween == PositionTween then
                        DropTween = nil
                    end
                    if DropScaleTween then
                        DropScaleTween = nil
                    end
                    if PlaybackState == Enum.PlaybackState.Completed and not Library.Toggled then
                        MainFrame.Visible = false
                        MainFrame.Position = TargetPosition
                        if MainFrameScale then
                            MainFrameScale.Scale = MainBaseScale
                        end
                    end
                end)
                PositionTween:Play()
            end
        end

        -- Mouse unlocking is opt-in and never overrides a locked first-person/shift-lock cursor.
        if WindowInfo.UnlockMouseWhileOpen == true
            and UserInputService.MouseBehavior ~= Enum.MouseBehavior.LockCenter then
            ModalElement.Modal = Library.Toggled
        else
            ModalElement.Modal = false
        end

        if MobileReopenButton then
            local ShouldShowRestore = WindowInfo.ShowMobileReopenButton ~= false and not Library.Toggled
            if AnimateReopenButton then
                AnimateReopenButton(ShouldShowRestore)
            else
                MobileReopenButton.Visible = ShouldShowRestore
            end
        end
        if MobileToggleButton and MobileToggleButton.Button then
            MobileToggleButton.Button.Visible = WindowInfo.ShowMobileButtons ~= false and Library.Toggled
        end
        if UpdateOxeMascot then
            UpdateOxeMascot()
        end

        if not Library.Toggled then
            TooltipLabel.Visible = false
            CloseMenus()
        end
    end

    function Library:Toggle(Value: boolean?)
        return Window:Toggle(Value)
    end

    if WindowInfo.EnableSidebarResize then
        local Threshold = (WindowInfo.MinSidebarWidth + WindowInfo.SidebarCompactWidth) * WindowInfo.SidebarCollapseThreshold
        local StartPos, StartWidth
        local Dragging = false
        local Changed

        local SidebarGrabber = New("TextButton", {
            AnchorPoint = Vector2.new(0.5, 0),
            BackgroundTransparency = 1,
            Position = UDim2.fromScale(0.5, 0),
            Size = UDim2.new(0, 8, 1, 0),
            Text = "",
            Parent = DividerLine,
        })
        SidebarGrabber.MouseEnter:Connect(function()
            TweenService:Create(DividerLine, Library.TweenInfo, {
                BackgroundColor3 = Library:GetLighterColor(Library.Scheme.OutlineColor),
            }):Play()
        end)
        SidebarGrabber.MouseLeave:Connect(function()
            if Dragging then
                return
            end
            TweenService:Create(DividerLine, Library.TweenInfo, {
                BackgroundColor3 = Library.Scheme.OutlineColor,
            }):Play()
        end)

        SidebarGrabber.InputBegan:Connect(function(Input: InputObject)
            if not IsClickInput(Input) then
                return
            end

            Library.CantDragForced = true

            StartPos = Input.Position
            StartWidth = Window:GetSidebarWidth()
            Dragging = true

            Changed = Input.Changed:Connect(function()
                if Input.UserInputState ~= Enum.UserInputState.End then
                    return
                end

                Library.CantDragForced = false
                TweenService:Create(DividerLine, Library.TweenInfo, {
                    BackgroundColor3 = Library.Scheme.OutlineColor,
                }):Play()

                Dragging = false
                if Changed and Changed.Connected then
                    Changed:Disconnect()
                    Changed = nil
                end
            end)
        end)

        Library:GiveSignal(UserInputService.InputChanged:Connect(function(Input: InputObject)
            if not Library.Toggled or not (ScreenGui and ScreenGui.Parent) then
                Dragging = false
                if Changed and Changed.Connected then
                    Changed:Disconnect()
                    Changed = nil
                end

                return
            end

            if Dragging and IsHoverInput(Input) then
                local Delta = Input.Position - StartPos
                local Width = StartWidth + Delta.X

                if WindowInfo.DisableCompactingSnap then
                    Window:SetSidebarWidth(Width)
                    return
                end

                if Width > Threshold then
                    Window:SetSidebarWidth(math.max(Width, WindowInfo.MinSidebarWidth))
                else
                    Window:SetSidebarWidth(WindowInfo.SidebarCompactWidth)
                end
            end
        end))
    end

    Window:SetAlwaysOnTop(WindowInfo.AlwaysOnTop)
    if WindowInfo.EnableCompacting and WindowInfo.SidebarCompacted then
        Window:SetSidebarWidth(WindowInfo.SidebarCompactWidth)
    end
    if WindowInfo.AutoShow and not Library.ActiveLoading then
        task.spawn(Library.Toggle)
    end

    if Library.IsMobile then
        MobileToggleButton = Library:AddDraggableButton("Toggle", function()
            Library:Toggle()
        end, true)

        MobileLockButton = Library:AddDraggableButton("Lock", function(self)
            Library.CantDragForced = not Library.CantDragForced
            self:SetText(Library.CantDragForced and "Unlock" or "Lock")
        end, true)

        if WindowInfo.MobileButtonsSide == "Right" then
            MobileToggleButton.Button.AnchorPoint = Vector2.new(1, 0)
            MobileToggleButton.Button.Position = UDim2.new(1, -6, 0, 6)

            MobileLockButton.Button.AnchorPoint = Vector2.new(1, 0)
            MobileLockButton.Button.Position = UDim2.new(1, -(MobileToggleButton.Button.Size.X.Offset + 12), 0, 6)
        else
            MobileToggleButton.Button.AnchorPoint = Vector2.new(0, 0)
            MobileToggleButton.Button.Position = UDim2.fromOffset(6, 6)

            MobileLockButton.Button.AnchorPoint = Vector2.new(0, 0)
            MobileLockButton.Button.Position = UDim2.fromOffset(MobileToggleButton.Button.Size.X.Offset + 12, 6)
        end

        if WindowInfo.ShowMobileButtons == false then
            MobileToggleButton.Button.Visible = false
            MobileLockButton.Button.Visible = false
        else
            MobileToggleButton.Button.Visible = Library.Toggled
        end
    end

    --// Floating library restore control (desktop + mobile) \\--
    if WindowInfo.ShowMobileReopenButton ~= false then
        local TabPanels = {}
        local PanelStates = setmetatable({}, { __mode = "k" })
        local KnownPanelTabs = setmetatable({}, { __mode = "k" })
        local RefreshWindowDeck
        local PANEL_HEADER_HEIGHT = 35
        local PanelSlideInMotion = TweenInfo.new(0.19, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
        local PanelUnfoldMotion = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
        local PanelFoldMotion = TweenInfo.new(0.17, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
        local PanelSlideOutMotion = TweenInfo.new(0.15, Enum.EasingStyle.Quart, Enum.EasingDirection.In)

        local function CancelPanelTweens(Entry)
            for _, TweenKey in ipairs({ "SlideTween", "UnfoldTween", "FoldTween", "LeaveTween" }) do
                local Tween = Entry[TweenKey]
                if Tween then
                    Tween:Cancel()
                    Entry[TweenKey] = nil
                end
            end
        end

        local function GetPanelViewport()
            local Camera = workspace.CurrentCamera
            return Camera and Camera.ViewportSize or Vector2.new(1280, 720)
        end

        local function GetPanelSize(Viewport, SavedSize)
            local WidthLimit = math.max(280, Viewport.X - 24)
            local HeightLimit = math.max(136, Viewport.Y - 24)
            local DefaultWidth = math.min(324, WidthLimit)
            local DefaultHeight = math.min(188, HeightLimit)

            if typeof(SavedSize) == "UDim2" then
                return UDim2.fromOffset(
                    math.clamp(SavedSize.X.Offset, math.min(248, WidthLimit), WidthLimit),
                    math.clamp(SavedSize.Y.Offset, math.min(124, HeightLimit), HeightLimit)
                )
            end

            return UDim2.fromOffset(DefaultWidth, DefaultHeight)
        end

        local function PanelPositionIsFree(Position, Size, IgnoreTab)
            local Left = Position.X.Offset
            local Top = Position.Y.Offset
            local Right = Left + Size.X.Offset + 16
            local Bottom = Top + Size.Y.Offset + 16

            for OtherTab, OtherEntry in TabPanels do
                local OtherFrame = OtherEntry.Frame
                if OtherTab ~= IgnoreTab and OtherFrame and OtherFrame.Parent and OtherFrame.Visible then
                    local OtherPosition = OtherFrame.AbsolutePosition
                    local OtherSize = OtherFrame.AbsoluteSize
                    local OtherLeft = OtherPosition.X - 16
                    local OtherTop = OtherPosition.Y - 16
                    local OtherRight = OtherPosition.X + OtherSize.X
                    local OtherBottom = OtherPosition.Y + OtherSize.Y

                    if Left < OtherRight and Right > OtherLeft and Top < OtherBottom and Bottom > OtherTop then
                        return false
                    end
                end
            end

            return true
        end

        local function FindPanelPosition(Viewport, Size, Preferred, IgnoreTab)
            local MaxX = math.max(12, Viewport.X - Size.X.Offset - 12)
            local MaxY = math.max(12, Viewport.Y - Size.Y.Offset - 12)

            if typeof(Preferred) == "UDim2" then
                local Candidate = UDim2.fromOffset(
                    math.clamp(Preferred.X.Offset, 12, MaxX),
                    math.clamp(Preferred.Y.Offset, 12, MaxY)
                )
                if PanelPositionIsFree(Candidate, Size, IgnoreTab) then
                    return Candidate
                end
            end

            local StartX = math.clamp(math.floor((Viewport.X - Size.X.Offset) / 2), 12, MaxX)
            local StartY = math.clamp(math.floor(Viewport.Y * 0.12), 12, MaxY)
            local Step = 30

            for Row = 0, math.ceil(MaxY / Step) do
                local Y = 12 + Row * Step
                if Y > MaxY then
                    break
                end
                for Column = 0, math.ceil(MaxX / Step) do
                    local X = 12 + Column * Step
                    if X > MaxX then
                        break
                    end
                    local Candidate = UDim2.fromOffset(X, Y)
                    if PanelPositionIsFree(Candidate, Size, IgnoreTab) then
                        return Candidate
                    end
                end
            end

            local OpenCount = 0
            for OtherTab, OtherEntry in TabPanels do
                if OtherTab ~= IgnoreTab and OtherEntry.Frame and OtherEntry.Frame.Parent then
                    OpenCount += 1
                end
            end
            local Cascade = (OpenCount % 9) * 28
            local CascadeX = math.clamp(14 + Cascade, 12, MaxX)
            local CascadeY = math.clamp(46 + Cascade, 12, MaxY)
            local CascadeCandidate = UDim2.fromOffset(CascadeX, CascadeY)
            if PanelPositionIsFree(CascadeCandidate, Size, IgnoreTab) then
                return CascadeCandidate
            end

            return UDim2.fromOffset(StartX, StartY)
        end

        local function SavePanelState(Entry)
            if not Entry or not Entry.Tab or not Entry.Frame then
                return
            end

            local SavedSize = Entry.TargetSize
                or UDim2.fromOffset(Entry.Frame.Size.X.Offset, Entry.Frame.Size.Y.Offset)
            local SavedPosition = Entry.TargetPosition or Entry.Frame.Position

            PanelStates[Entry.Tab] = {
                Size = UDim2.fromOffset(SavedSize.X.Offset, SavedSize.Y.Offset),
                Position = UDim2.fromOffset(SavedPosition.X.Offset, SavedPosition.Y.Offset),
            }
        end

        local function GetTabContentHeight(Tab)
            local ContentTab = Tab
            if Tab.HasSubTabs and Tab.ActiveSubTab then
                ContentTab = Tab.ActiveSubTab
            end

            local ContentHeight = 0
            local function MeasureSide(Side)
                if typeof(Side) ~= "Instance" or not Side:IsA("ScrollingFrame") then
                    return 0
                end

                local Height = math.max(Side.AbsoluteCanvasSize.Y, Side.CanvasSize.Y.Offset)
                local Layout = Side:FindFirstChildOfClass("UIListLayout")
                if Layout then
                    Height = math.max(Height, Layout.AbsoluteContentSize.Y)
                end

                local Padding = Side:FindFirstChildOfClass("UIPadding")
                if Padding then
                    Height += Padding.PaddingTop.Offset + Padding.PaddingBottom.Offset
                end

                return Height
            end

            local Sides = ContentTab.Sides
            if typeof(Sides) == "table" then
                for _, Side in pairs(Sides) do
                    ContentHeight = math.max(ContentHeight, MeasureSide(Side))
                end
            end

            if ContentHeight <= 0 and ContentTab.Container then
                for _, Child in ContentTab.Container:GetChildren() do
                    ContentHeight = math.max(ContentHeight, MeasureSide(Child))
                end
            end

            return ContentHeight
        end

        local function AnimatePanelOpen(Entry)
            if not Entry or not Entry.Frame or not Entry.Frame.Parent then
                return
            end

            CancelPanelTweens(Entry)
            Entry.Closing = false
            Entry.IsExpanded = false
            Entry.AnimatingPosition = true
            Entry.AnimatingSize = true

            local Frame = Entry.Frame
            local Position = Entry.TargetPosition
            local Width = Entry.TargetSize.X.Offset
            local CollapsedSize = UDim2.fromOffset(Width, PANEL_HEADER_HEIGHT + 2)

            Frame.Visible = true
            Frame.GroupTransparency = 0.12
            Frame.Size = CollapsedSize
            Frame.Position = UDim2.new(
                Position.X.Scale,
                Position.X.Offset,
                Position.Y.Scale,
                Position.Y.Offset + 16
            )

            Entry.SlideTween = TweenService:Create(Frame, PanelSlideInMotion, {
                Position = Position,
                GroupTransparency = 0,
            })
            Entry.SlideTween.Completed:Once(function(PlaybackState)
                if PlaybackState ~= Enum.PlaybackState.Completed
                    or Entry.Closing
                    or TabPanels[Entry.Tab] ~= Entry then
                    return
                end

                Entry.UnfoldTween = TweenService:Create(Frame, PanelUnfoldMotion, {
                    Size = Entry.TargetSize,
                })
                Entry.UnfoldTween.Completed:Once(function(UnfoldState)
                    if UnfoldState ~= Enum.PlaybackState.Completed
                        or Entry.Closing
                        or TabPanels[Entry.Tab] ~= Entry then
                        return
                    end

                    Entry.IsExpanded = true
                    Entry.AnimatingPosition = false
                    Entry.AnimatingSize = false
                    Entry.TargetPosition = Frame.Position
                    Entry.TargetSize = UDim2.fromOffset(Frame.Size.X.Offset, Frame.Size.Y.Offset)
                    SavePanelState(Entry)
                    if not Entry.Tab.Destroyed then
                        if Entry.Tab.RefreshSides then
                            pcall(Entry.Tab.RefreshSides, Entry.Tab)
                        end
                        if Entry.Tab.Resize then
                            pcall(Entry.Tab.Resize, Entry.Tab, true)
                        end
                        if Entry.ApplyLayout then
                            task.defer(Entry.ApplyLayout)
                        end
                    end
                end)
                Entry.UnfoldTween:Play()
            end)
            Entry.SlideTween:Play()
        end

        local function DisconnectList(List)
            for Index = #(List or {}), 1, -1 do
                local Connection = List[Index]
                if Connection and Connection.Connected then
                    Connection:Disconnect()
                end
                List[Index] = nil
            end
        end

        local function RestorePanelContainer(Tab, Entry)
            if Library.DetachedTabs and Library.DetachedTabs[Tab] == Entry then
                Library.DetachedTabs[Tab] = nil
            end

            DisconnectList(Entry.MirrorConnections)
            DisconnectList(Entry.SourceConnections)
            for _, MirrorCamera in ipairs(Entry.MirrorViewportCameras or {}) do
                if MirrorCamera and MirrorCamera.Parent then
                    MirrorCamera:Destroy()
                end
            end
            table.clear(Entry.MirrorViewportCameras or {})
            for _, Tween in pairs(Entry.MirrorGroupboxTweens or {}) do
                pcall(function() Tween:Cancel() end)
            end
            if Entry.MirrorGroupboxTweens then
                table.clear(Entry.MirrorGroupboxTweens)
            end
            for _, View in ipairs(Entry.OverlayViews or {}) do
                if View.Menu and View.Menu.Parent then
                    View.Menu:Destroy()
                end
            end
            table.clear(Entry.OverlayViews or {})

            if Entry.Container then
                Entry.Container:Destroy()
                Entry.Container = nil
            end
            Entry.MirrorMap = nil

            if not Tab.Destroyed then
                if Tab.RefreshSides then
                    pcall(Tab.RefreshSides, Tab)
                end
                if Tab.Resize then
                    pcall(Tab.Resize, Tab, true)
                end
            end
        end

        local function CollectTabObjects(Tab, Output, SeenTabs)
            if typeof(Tab) ~= "table" or SeenTabs[Tab] then
                return
            end
            SeenTabs[Tab] = true

            if typeof(Tab.Groupboxes) == "table" then
                for _, Groupbox in pairs(Tab.Groupboxes) do
                    if typeof(Groupbox) == "table" then
                        table.insert(Output.Groupboxes, Groupbox)
                        if typeof(Groupbox.Elements) == "table" then
                            for _, Element in ipairs(Groupbox.Elements) do
                                table.insert(Output.Elements, Element)
                                if typeof(Element.Addons) == "table" then
                                    for _, Addon in ipairs(Element.Addons) do
                                        if typeof(Addon) == "table" and Addon.Type then
                                            table.insert(Output.Elements, Addon)
                                        end
                                    end
                                end
                            end
                        end
                        if typeof(Groupbox.Tabboxes) == "table" then
                            for _, Tabbox in pairs(Groupbox.Tabboxes) do
                                if typeof(Tabbox) == "table" and typeof(Tabbox.Tabs) == "table" then
                                    for _, NestedTab in pairs(Tabbox.Tabs) do
                                        CollectTabObjects(NestedTab, Output, SeenTabs)
                                    end
                                end
                            end
                        end
                    end
                end
            end

            if typeof(Tab.SubTabs) == "table" then
                for _, SubTab in ipairs(Tab.SubTabs) do
                    CollectTabObjects(SubTab, Output, SeenTabs)
                end
            end
        end

        local MirrorProperties = {
            "Visible", "Size", "Position", "AnchorPoint", "BackgroundColor3", "BackgroundTransparency",
            "Text", "TextTransparency", "TextColor3", "TextSize", "TextWrapped", "TextXAlignment", "TextYAlignment",
            "TextEditable", "PlaceholderText", "ClearTextOnFocus", "Image", "ImageTransparency", "ImageColor3",
            "ImageRectOffset", "ImageRectSize", "Rotation", "CanvasSize", "ScrollBarImageTransparency",
            "ScrollBarThickness", "AutomaticCanvasSize", "ScrollingEnabled", "ClipsDescendants",
            "BorderSizePixel", "GroupTransparency", "Active", "Selectable",
        }

        local function BuildPanelMirror(Tab, Body, Entry)
            for _, OldCamera in ipairs(Entry.MirrorViewportCameras or {}) do
                if OldCamera and OldCamera.Parent then
                    OldCamera:Destroy()
                end
            end
            Entry.MirrorViewportCameras = {}

            local SourceContainer = Tab.Container
            if not SourceContainer or not SourceContainer.Parent then
                return nil, nil, {}
            end

            local Success, Mirror = pcall(function()
                return SourceContainer:Clone()
            end)
            if not Success or not Mirror then
                warn("Oxe: could not create an independent floating tab view for " .. tostring(Tab.Name))
                return nil, nil, {}
            end

            if Entry.OverlayViews then
                for _, View in ipairs(Entry.OverlayViews) do
                    if View.Menu and View.Menu.Parent then
                        View.Menu:Destroy()
                    end
                end
            end
            Entry.OverlayViews = {}

            Mirror.Name = "OxeFloatingTabView"
            Mirror.AnchorPoint = Vector2.zero
            Mirror.Position = UDim2.fromOffset(4, 4)
            Mirror.Size = UDim2.new(1, -8, 1, -8)
            Mirror.Visible = true
            if Mirror:IsA("CanvasGroup") then
                Mirror.GroupTransparency = 0
            end
            Mirror.Parent = Body
            RegisterPopOutClone(SourceContainer, Mirror)

            local Map = {}
            local function MapTree(SourceNode, MirrorNode)
                if not SourceNode or not MirrorNode then
                    return
                end
                Map[SourceNode] = MirrorNode

                local SourceChildren = SourceNode:GetChildren()
                local MirrorChildren = MirrorNode:GetChildren()
                local Used = {}
                for Index, SourceChild in ipairs(SourceChildren) do
                    local Match = MirrorChildren[Index]
                    if not Match or Match.ClassName ~= SourceChild.ClassName or Match.Name ~= SourceChild.Name then
                        Match = nil
                        for _, Candidate in ipairs(MirrorChildren) do
                            if not Used[Candidate]
                                and Candidate.ClassName == SourceChild.ClassName
                                and Candidate.Name == SourceChild.Name then
                                Match = Candidate
                                break
                            end
                        end
                    end
                    if Match then
                        Used[Match] = true
                        MapTree(SourceChild, Match)
                    end
                end
            end
            MapTree(SourceContainer, Mirror)
            for SourceNode, MirrorNode in pairs(Map) do
                if MirrorNode:IsA("GuiObject") then
                    local SourceZIndex = math.clamp(tonumber(SourceNode.ZIndex) or 1, 0, 70)
                    MirrorNode.ZIndex = 12110 + SourceZIndex
                    if MirrorNode:IsA("GuiButton") then
                        MirrorNode.Active = SourceNode.Active
                        MirrorNode.Selectable = true
                        MirrorNode.AutoButtonColor = false
                    end
                end
            end

            local Connections = {}
            local SyncingMirror = setmetatable({}, { __mode = "k" })
            local ExcludedNavigation = {}
            local ExcludedActivation = {}
            local ElementButtonOwners = {}
            local DropdownOptionOwners = {}
            local KeyPickerModeOwners = {}
            local TabboxButtonOwners = {}
            local ExcludedLayout = { [SourceContainer] = true }
            local OverlayRoots = {}
            local OverlayButtonOwners = {}
            local GroupboxCollapseOwners = {}
            local TabObjects = { Groupboxes = {}, Elements = {} }
            CollectTabObjects(Tab, TabObjects, {})
            for _, Groupbox in ipairs(TabObjects.Groupboxes) do
                for _, Tabbox in pairs(Groupbox.Tabboxes or {}) do
                    if typeof(Tabbox) == "table" and typeof(Tabbox.Tabs) == "table" then
                        if Tabbox.Holder then
                            ExcludedLayout[Tabbox.Holder] = true
                        end
                        for _, NestedTab in pairs(Tabbox.Tabs) do
                            if typeof(NestedTab) == "table" and NestedTab.ButtonHolder then
                                TabboxButtonOwners[NestedTab.ButtonHolder] = {
                                    Tabbox = Tabbox,
                                    Tab = NestedTab,
                                }
                                if NestedTab.Container then
                                    ExcludedLayout[NestedTab.Container] = true
                                end
                            end
                        end
                    end
                end
            end
            Entry.MirrorTabboxStates = Entry.MirrorTabboxStates or setmetatable({}, { __mode = "k" })
            Entry.MirrorGroupboxStates = Entry.MirrorGroupboxStates or setmetatable({}, { __mode = "k" })
            Entry.MirrorGroupboxTweens = Entry.MirrorGroupboxTweens or setmetatable({}, { __mode = "k" })

            if Tab.HasSubTabs and typeof(Tab.SubTabs) == "table" then
                for _, SubTab in ipairs(Tab.SubTabs) do
                    if SubTab.Button then
                        ExcludedNavigation[SubTab.Button] = true
                        for _, Descendant in ipairs(SubTab.Button:GetDescendants()) do
                            ExcludedNavigation[Descendant] = true
                        end
                    end
                    if SubTab.Container then
                        ExcludedNavigation[SubTab.Container] = true
                        ExcludedLayout[SubTab.Container] = true
                    end
                end
            end

            for _, Side in pairs(Tab.Sides or {}) do
                if Side then
                    ExcludedLayout[Side] = true
                end
            end

            for SourceButton in pairs(TabboxButtonOwners) do
                ExcludedActivation[SourceButton] = true
                ExcludedNavigation[SourceButton] = true
                for _, Descendant in ipairs(SourceButton:GetDescendants()) do
                    ExcludedNavigation[Descendant] = true
                end
            end

            for _, Groupbox in ipairs(TabObjects.Groupboxes) do
                if Groupbox.CollapseButton then
                    ExcludedNavigation[Groupbox.CollapseButton] = true
                    GroupboxCollapseOwners[Groupbox.CollapseButton] = Groupbox
                end
                if Entry.MirrorGroupboxStates[Groupbox] == nil then
                    Entry.MirrorGroupboxStates[Groupbox] = Groupbox.Collapsed == true
                end
            end

            for _, Element in ipairs(TabObjects.Elements) do
                local Controls = Element.MirrorControls
                if Controls and Controls.Holder and Map[Controls.Holder] then
                    if Element.Type == "Dropdown" and Element.EnsureMirrorPool then
                        pcall(Element.EnsureMirrorPool, Element)
                    end

                    local MenuSources = {}
                    if Controls.Menu then
                        table.insert(MenuSources, {
                            Kind = Element.Type,
                            Source = Controls.Menu,
                        })
                    end
                    if Element.Type == "ColorPicker" and Controls.ContextMenu then
                        table.insert(MenuSources, {
                            Kind = "ColorContext",
                            Source = Controls.ContextMenu,
                        })
                    end

                    for _, MenuInfo in ipairs(MenuSources) do
                        local MenuSource = MenuInfo.Source
                        local OverlaySuccess, MenuMirror = pcall(function()
                            return MenuSource:Clone()
                        end)
                        if OverlaySuccess and MenuMirror then
                            MenuMirror.Name = MenuInfo.Kind == "Dropdown" and "OxeFloatingDropdownMenu"
                                or (MenuInfo.Kind == "ColorContext" and "OxeFloatingColorContextMenu" or "OxeFloatingColorMenu")
                            MenuMirror.AnchorPoint = Vector2.zero
                            MenuMirror.Visible = false
                            MenuMirror.Parent = ScreenGui
                            for _, Node in ipairs({ MenuMirror, table.unpack(MenuMirror:GetDescendants()) }) do
                                if Node:IsA("GuiObject") then
                                    Node.ZIndex = 12300 + math.clamp(Node.ZIndex, 0, 40)
                                end
                            end
                            MapTree(MenuSource, MenuMirror)
                            OverlayRoots[MenuSource] = true
                            local View = {
                                Element = Element,
                                Kind = MenuInfo.Kind,
                                Source = MenuSource,
                                Menu = MenuMirror,
                                Holder = Map[Controls.Holder],
                                Controls = Controls,
                            }
                            table.insert(Entry.OverlayViews, View)
                            for SourceNode in pairs(Map) do
                                if SourceNode ~= MenuSource and SourceNode:IsDescendantOf(MenuSource) then
                                    OverlayButtonOwners[SourceNode] = View
                                end
                            end
                        end
                    end

                    ExcludedActivation[Controls.Holder] = true
                end
            end

            for _, Element in ipairs(TabObjects.Elements) do
                if Element.Type == "Button" or Element.Type == "SubButton" then
                    if Element.Base then
                        ElementButtonOwners[Element.Base] = Element
                    end
                    if Element.SubButton and Element.SubButton.Base then
                        ElementButtonOwners[Element.SubButton.Base] = Element.SubButton
                    end
                elseif Element.Type == "Toggle" and Element.Holder then
                    ElementButtonOwners[Element.Holder] = Element
                elseif Element.Type == "Dropdown" then
                    for _, PoolRow in ipairs(Element.MirrorPool or {}) do
                        if PoolRow.Button then
                            DropdownOptionOwners[PoolRow.Button] = {
                                Element = Element,
                                Row = PoolRow,
                            }
                        end
                    end
                elseif Element.Type == "KeyPicker" then
                    for _, ModeButton in pairs(Element.MirrorModeButtons or {}) do
                        if ModeButton.Button then
                            KeyPickerModeOwners[ModeButton.Button] = ModeButton
                        end
                    end
                elseif Element.Type == "ColorPicker" then
                    local Controls = Element.MirrorControls
                    if Controls then
                        if Controls.CopyButton then
                            ElementButtonOwners[Controls.CopyButton] = { Type = "ColorCopy", Element = Element }
                        end
                        if Controls.PasteButton then
                            ElementButtonOwners[Controls.PasteButton] = { Type = "ColorPaste", Element = Element }
                        end
                    end
                end
            end

            local function ActivateHiddenSourceButton(SourceNode)
                if not SourceNode or not SourceNode.Parent then
                    return
                end
                local ChangedVisibility = {}
                local Current = SourceNode
                while Current and Current ~= ScreenGui do
                    if Current:IsA("GuiObject") and not Current.Visible then
                        table.insert(ChangedVisibility, Current)
                        Current.Visible = true
                    end
                    Current = Current.Parent
                end
                pcall(function()
                    SourceNode:Activate()
                end)
                for Index = #ChangedVisibility, 1, -1 do
                    local Node = ChangedVisibility[Index]
                    if Node and Node.Parent then
                        Node.Visible = false
                    end
                end
            end

            local function BeginMirrorKeyCapture(KeyPicker)
                if not KeyPicker or KeyPicker.Destroyed or KeyPicker.MirrorPicking then
                    return
                end
                local ParentControl = KeyPicker.ParentControl
                if ParentControl and ParentControl.Disabled then
                    return
                end
                KeyPicker.MirrorPicking = true
                task.spawn(function()
                    local CapturedKey = nil
                    while not Library.Unloaded and not KeyPicker.Destroyed and not CapturedKey do
                        local Input = UserInputService.InputBegan:Wait()
                        if UserInputService:GetFocusedTextBox() then
                            continue
                        end
                        if Input.KeyCode == Enum.KeyCode.Escape then
                            CapturedKey = "None"
                        elseif Input.UserInputType == Enum.UserInputType.MouseButton1 then
                            CapturedKey = "MB1"
                        elseif Input.UserInputType == Enum.UserInputType.MouseButton2 then
                            CapturedKey = "MB2"
                        elseif Input.UserInputType == Enum.UserInputType.MouseButton3 then
                            CapturedKey = "MB3"
                        elseif Input.UserInputType == Enum.UserInputType.Keyboard and Input.KeyCode ~= Enum.KeyCode.Unknown then
                            local KeyName = Input.KeyCode.Name
                            local IsModifier = KeyName == "LeftAlt" or KeyName == "RightAlt"
                                or KeyName == "LeftControl" or KeyName == "RightControl"
                                or KeyName == "LeftShift" or KeyName == "RightShift"
                            if not IsModifier then
                                CapturedKey = KeyName
                            end
                        end
                    end
                    if CapturedKey and not KeyPicker.Destroyed and not Library.Unloaded then
                        local Modifiers = typeof(KeyPicker.Modifiers) == "table" and table.clone(KeyPicker.Modifiers) or {}
                        pcall(function()
                            KeyPicker:SetValue({ CapturedKey, KeyPicker.Mode, Modifiers })
                        end)
                    end
                    KeyPicker.MirrorPicking = false
                end)
            end

            local function ActivateMirrorElement(SourceNode)
                local Owner = ElementButtonOwners[SourceNode]
                if not Owner then
                    return false
                end
                if Owner.Type == "ColorCopy" then
                    local ColorPicker = Owner.Element
                    if ColorPicker and not ColorPicker.Destroyed then
                        Library.CopiedColor = { ColorPicker.Value, ColorPicker.Transparency }
                    end
                    return true
                elseif Owner.Type == "ColorPaste" then
                    local ColorPicker = Owner.Element
                    if ColorPicker and not ColorPicker.Destroyed and Library.CopiedColor then
                        ColorPicker:SetValueRGB(Library.CopiedColor[1], Library.CopiedColor[2])
                    end
                    return true
                elseif Owner.Type == "Toggle" then
                    if not Owner.Destroyed and not Owner.Disabled then
                        Owner:SetValue(not Owner.Value)
                    end
                    return true
                elseif Owner.Type == "Button" or Owner.Type == "SubButton" then
                    if Owner.Destroyed or Owner.Disabled or Owner.Locked then
                        return true
                    end
                    if Owner.DoubleClick then
                        Entry.MirrorDoubleClicks = Entry.MirrorDoubleClicks or setmetatable({}, { __mode = "k" })
                        if Entry.MirrorDoubleClicks[Owner] then
                            Entry.MirrorDoubleClicks[Owner] = nil
                            Library:SafeCallback(Owner.Func)
                        else
                            Entry.MirrorDoubleClicks[Owner] = true
                            task.delay(0.55, function()
                                if Entry.MirrorDoubleClicks then
                                    Entry.MirrorDoubleClicks[Owner] = nil
                                end
                            end)
                        end
                    else
                        Library:SafeCallback(Owner.Func)
                    end
                    return true
                end
                return false
            end

            local function PaintMirrorTabboxTab(NestedTab, Active)
                local Button = NestedTab and NestedTab.ButtonHolder and Map[NestedTab.ButtonHolder]
                if not Button then
                    return
                end
                Button.BackgroundTransparency = Active and 1 or 0
                for _, Child in ipairs(Button:GetDescendants()) do
                    if Child:IsA("TextLabel") then
                        Child.TextTransparency = Active and 0 or 0.5
                    elseif Child:IsA("ImageLabel") then
                        Child.ImageTransparency = Active and 0 or 0.5
                    end
                end
                for _, Child in ipairs(Button:GetChildren()) do
                    if Child:IsA("Frame") and Child.Size.Y.Offset <= 1 then
                        Child.Visible = not Active
                    end
                end
            end

            local function SelectMirrorTabboxTab(Tabbox, SelectedTab)
                if not Tabbox or not SelectedTab or not Map[SelectedTab.Container] then
                    return
                end
                Entry.MirrorTabboxStates[Tabbox] = SelectedTab
                local TabboxHolder = Tabbox.Holder and Map[Tabbox.Holder]
                for _, NestedTab in pairs(Tabbox.Tabs or {}) do
                    local IsActive = NestedTab == SelectedTab
                    local NestedContainer = NestedTab.Container and Map[NestedTab.Container]
                    if NestedContainer then
                        NestedContainer.Visible = IsActive
                        NestedContainer.Position = UDim2.fromOffset(0, 35)
                        NestedContainer.Size = UDim2.new(1, 0, 1, -35)
                        if NestedContainer:IsA("ScrollingFrame") then
                            NestedContainer.AutomaticCanvasSize = Enum.AutomaticSize.None
                        end
                    end
                    PaintMirrorTabboxTab(NestedTab, IsActive)
                end

                local SelectedContainer = Map[SelectedTab.Container]
                local SelectedList = SelectedContainer and SelectedContainer:FindFirstChildOfClass("UIListLayout")
                if TabboxHolder and SelectedContainer and SelectedList then
                    local ContentSize = (SelectedList.AbsoluteContentSize.Y / Library.DPIScale) + 14
                    local FrameSize = ContentSize
                    local Maximum = SelectedTab.MaxHeight or Tabbox.MaxHeight
                    if typeof(Maximum) == "number" then
                        FrameSize = math.min(ContentSize, math.max(Maximum - 35, 0))
                    end
                    local NeedsScroll = ContentSize > FrameSize + 1
                    if SelectedContainer:IsA("ScrollingFrame") then
                        SelectedContainer.CanvasSize = UDim2.fromOffset(0, NeedsScroll and ContentSize or 0)
                        SelectedContainer.ScrollingEnabled = NeedsScroll
                    end
                    TabboxHolder.Size = UDim2.new(1, 0, 0, FrameSize + 35)
                end
                if Entry.ApplyLayout then
                    task.defer(Entry.ApplyLayout)
                end
            end

            for SourceButton, Owner in pairs(TabboxButtonOwners) do
                local MirrorButton = Map[SourceButton]
                if MirrorButton and MirrorButton:IsA("GuiButton") then
                    table.insert(Connections, MirrorButton.Activated:Connect(function()
                        if Owner.Tab and not Owner.Tab.Destroyed then
                            SelectMirrorTabboxTab(Owner.Tabbox, Owner.Tab)
                        end
                    end))
                end
            end

            for Tabbox in pairs((function()
                local Set = {}
                for _, Owner in pairs(TabboxButtonOwners) do
                    Set[Owner.Tabbox] = true
                end
                return Set
            end)()) do
                local Selected = Entry.MirrorTabboxStates[Tabbox] or Tabbox.ActiveTab
                if not Selected then
                    for _, NestedTab in pairs(Tabbox.Tabs or {}) do
                        Selected = NestedTab
                        break
                    end
                end
                if Selected then
                    SelectMirrorTabboxTab(Tabbox, Selected)
                end
            end

            for SourceNode, MirrorNode in pairs(Map) do
                if SourceNode:IsA("GuiButton") and MirrorNode:IsA("GuiButton")
                    and not ExcludedNavigation[SourceNode] and not ExcludedActivation[SourceNode] then
                    table.insert(Connections, MirrorNode.Activated:Connect(function()
                        local ActionOK, ActionError = pcall(function()
                            local DropdownAction = DropdownOptionOwners[SourceNode]
                            local ModeAction = KeyPickerModeOwners[SourceNode]
                            local WasHandled = false

                            if DropdownAction then
                                local Dropdown = DropdownAction.Element
                                local Row = DropdownAction.Row
                                local Option = Row and Row.Entry
                                if Dropdown and not Dropdown.Destroyed and not Dropdown.Disabled
                                    and Option and not Option.IsDisabled and not Option.IsDivider then
                                    if Dropdown.Multi then
                                        local NewValue = table.clone(Dropdown.Value or {})
                                        NewValue[Option.Value] = not NewValue[Option.Value] or nil
                                        Dropdown:SetValue(NewValue)
                                    elseif Dropdown.Value == Option.Value then
                                        if Dropdown.AllowNull then
                                            Dropdown:SetValue(nil)
                                        end
                                    else
                                        Dropdown:SetValue(Option.Value)
                                    end
                                    WasHandled = true
                                    if not Dropdown.Multi then
                                        for _, View in ipairs(Entry.OverlayViews or {}) do
                                            if View.Element == Dropdown then
                                                View.Menu.Visible = false
                                            end
                                        end
                                    end
                                end
                            elseif ModeAction then
                                pcall(ModeAction.Select, ModeAction)
                                WasHandled = true
                                for _, View in ipairs(Entry.OverlayViews or {}) do
                                    if View.Kind == "KeyPicker" then
                                        View.Menu.Visible = false
                                    end
                                end
                            else
                                WasHandled = ActivateMirrorElement(SourceNode)
                            end

                            if not WasHandled and SourceNode.Parent then
                                ActivateHiddenSourceButton(SourceNode)
                            end

                            local OverlayOwner = OverlayButtonOwners[SourceNode]
                            if OverlayOwner then
                                if OverlayOwner.Kind == "Dropdown" and not OverlayOwner.Element.Multi then
                                    OverlayOwner.Menu.Visible = false
                                elseif OverlayOwner.Kind == "KeyPicker" or OverlayOwner.Kind == "ColorContext" then
                                    OverlayOwner.Menu.Visible = false
                                end
                            end
                        end)
                        if not ActionOK then
                            warn("Oxe: floating control action failed: " .. tostring(ActionError))
                        end
                    end))
                end

                if SourceNode:IsA("GuiObject") and MirrorNode:IsA("GuiObject") and not ExcludedNavigation[SourceNode] then
                    for _, Property in ipairs(MirrorProperties) do
                        local IsOverlayRoot = OverlayRoots[SourceNode] == true
                        local IsGroupboxLocal = false
                        for _, Groupbox in ipairs(TabObjects.Groupboxes) do
                            if (SourceNode == Groupbox.Holder and Property == "Size")
                                or (SourceNode == Groupbox.Container and (Property == "Visible" or Property == "Size"))
                                or (SourceNode == Groupbox.Line and Property == "Visible")
                                or (SourceNode == Groupbox.CollapseButton and Property == "Rotation") then
                                IsGroupboxLocal = true
                                break
                            end
                        end
                        if IsGroupboxLocal then
                            continue
                        end
                        if (ExcludedLayout[SourceNode] or IsOverlayRoot)
                            and (Property == "Size" or Property == "Position" or Property == "AnchorPoint") then
                            continue
                        end
                        if (SourceNode == SourceContainer or ExcludedLayout[SourceNode] or IsOverlayRoot)
                            and (Property == "Visible" or Property == "GroupTransparency") then
                            continue
                        end

                        local SignalSuccess, Signal = pcall(function()
                            return SourceNode:GetPropertyChangedSignal(Property)
                        end)
                        if SignalSuccess and Signal then
                            table.insert(Connections, Signal:Connect(function()
                                if not MirrorNode.Parent then
                                    return
                                end
                                pcall(function()
                                    SyncingMirror[MirrorNode] = true
                                    MirrorNode[Property] = SourceNode[Property]
                                    SyncingMirror[MirrorNode] = nil
                                end)
                            end))
                        end
                    end
                end
            end

            local function UpdateOverlayPosition(View)
                if not View or not View.Menu or not View.Menu.Parent or not View.Holder or not View.Holder.Parent then
                    return
                end
                local Viewport = GetPanelViewport()
                local HolderPosition = View.Holder.AbsolutePosition
                local HolderSize = View.Holder.AbsoluteSize
                local SourceSize = View.Source.AbsoluteSize
                local Width = SourceSize.X
                local Height = SourceSize.Y
                if View.Kind == "Dropdown" then
                    Width = math.max(HolderSize.X, math.min(SourceSize.X, Viewport.X - 16))
                    Height = math.max(72, SourceSize.Y)
                elseif View.Kind == "KeyPicker" then
                    Width = math.max(64, SourceSize.X)
                    Height = math.max(44, SourceSize.Y)
                end
                Width = math.clamp(Width, 64, math.max(64, Viewport.X - 16))
                Height = math.clamp(Height, 44, math.max(44, Viewport.Y - 16))

                local X = HolderPosition.X
                local Y = HolderPosition.Y + HolderSize.Y + 3
                if View.Kind == "KeyPicker" then
                    X = HolderPosition.X + HolderSize.X + 2
                    Y = HolderPosition.Y
                    if X + Width > Viewport.X - 8 then
                        X = HolderPosition.X - Width - 2
                    end
                end
                X = math.clamp(X, 8, math.max(8, Viewport.X - Width - 8))
                if Y + Height > Viewport.Y - 8 then
                    local Above = HolderPosition.Y - Height - 3
                    if Above >= 8 then
                        Y = Above
                    else
                        Height = math.max(44, Viewport.Y - Y - 8)
                    end
                end
                View.Menu.AnchorPoint = Vector2.zero
                View.Menu.Position = UDim2.fromOffset(X, Y)
                View.Menu.Size = UDim2.fromOffset(Width, Height)
            end

            Entry.UpdateOverlayPositions = function()
                for _, View in ipairs(Entry.OverlayViews or {}) do
                    UpdateOverlayPosition(View)
                end
            end

            local function ResizeMirrorGroupbox(Groupbox, Instant)
                local Holder = Groupbox.Holder and Map[Groupbox.Holder]
                local Top = Groupbox.Top and Map[Groupbox.Top]
                local Container = Groupbox.Container and Map[Groupbox.Container]
                local List = Groupbox.List and Map[Groupbox.List]
                local Line = Groupbox.Line and Map[Groupbox.Line]
                local Arrow = Groupbox.CollapseButton and Map[Groupbox.CollapseButton]
                if not (Holder and Top and Container and List) then
                    return
                end

                local TopHeight = math.max(Top.AbsoluteSize.Y / Library.DPIScale, 24)
                local ContentHeight = (List.AbsoluteContentSize.Y / Library.DPIScale) + 14
                local ContainerHeight = ContentHeight
                if typeof(Groupbox.MaxHeight) == "number" then
                    ContainerHeight = math.min(ContainerHeight, math.max(Groupbox.MaxHeight - TopHeight - 1, 0))
                end

                Container.Size = UDim2.new(1, 0, 0, ContainerHeight)
                Container.Visible = true
                Container.ClipsDescendants = true
                if Line then
                    Line.Visible = true
                end
                Holder.ClipsDescendants = true

                local Collapsed = Entry.MirrorGroupboxStates[Groupbox] == true
                local TargetSize = UDim2.new(1, 0, 0, Collapsed and TopHeight or (TopHeight + 1 + ContainerHeight))
                if Arrow then
                    Arrow.Rotation = Collapsed and 0 or 180
                end

                local ExistingTween = Entry.MirrorGroupboxTweens[Groupbox]
                if ExistingTween then
                    pcall(function() ExistingTween:Cancel() end)
                    Entry.MirrorGroupboxTweens[Groupbox] = nil
                end

                if Instant then
                    Holder.Size = TargetSize
                else
                    local Tween = TweenService:Create(Holder,
                        Library.GroupboxTweenInfo or TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
                        { Size = TargetSize }
                    )
                    Entry.MirrorGroupboxTweens[Groupbox] = Tween
                    Tween.Completed:Once(function(State)
                        if Entry.MirrorGroupboxTweens[Groupbox] == Tween then
                            Entry.MirrorGroupboxTweens[Groupbox] = nil
                        end
                    end)
                    Tween:Play()
                end
            end

            Entry.ResizeMirrorGroupbox = ResizeMirrorGroupbox

            for _, Groupbox in ipairs(TabObjects.Groupboxes) do
                local MirrorArrow = Groupbox.CollapseButton and Map[Groupbox.CollapseButton]
                if MirrorArrow then
                    table.insert(Connections, MirrorArrow.Activated:Connect(function()
                        if Groupbox.Destroyed then
                            return
                        end
                        Entry.MirrorGroupboxStates[Groupbox] = not (Entry.MirrorGroupboxStates[Groupbox] == true)
                        ResizeMirrorGroupbox(Groupbox, false)
                    end))
                end
                local MirrorList = Groupbox.List and Map[Groupbox.List]
                if MirrorList then
                    table.insert(Connections, MirrorList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
                        ResizeMirrorGroupbox(Groupbox, true)
                    end))
                end
            end

            for _, View in ipairs(Entry.OverlayViews) do
                local function ToggleMirrorMenu()
                    if View.Element.Disabled or View.Element.Destroyed then
                        return
                    end
                    local Opening = not View.Menu.Visible
                    for _, OtherView in ipairs(Entry.OverlayViews) do
                        OtherView.Menu.Visible = false
                    end
                    if Opening then
                        UpdateOverlayPosition(View)
                        View.Menu.Visible = true
                    end
                end

                if View.Kind == "KeyPicker" then
                    table.insert(Connections, View.Holder.InputBegan:Connect(function(Input)
                        if Input.UserInputType == Enum.UserInputType.MouseButton2 then
                            ToggleMirrorMenu()
                        end
                    end))
                    table.insert(Connections, View.Holder.Activated:Connect(function()
                        BeginMirrorKeyCapture(View.Element)
                    end))
                elseif View.Kind == "ColorContext" then
                    table.insert(Connections, View.Holder.InputBegan:Connect(function(Input)
                        if Input.UserInputType == Enum.UserInputType.MouseButton2 then
                            ToggleMirrorMenu()
                        end
                    end))
                elseif View.Kind == "ColorPicker" or View.Kind == "Dropdown" then
                    table.insert(Connections, View.Holder.Activated:Connect(ToggleMirrorMenu))
                end
                table.insert(Connections, View.Holder:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
                    if View.Menu.Visible then
                        UpdateOverlayPosition(View)
                    end
                end))
                table.insert(Connections, View.Holder:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
                    if View.Menu.Visible then
                        UpdateOverlayPosition(View)
                    end
                end))

                if View.Kind == "Dropdown" then
                    local SearchBox = View.Controls.SearchBox
                    local MirrorSearchBox = SearchBox and Map[SearchBox]
                    if MirrorSearchBox then
                        table.insert(Connections, MirrorSearchBox:GetPropertyChangedSignal("Text"):Connect(function()
                            if not SyncingMirror[MirrorSearchBox] and SearchBox.Text ~= MirrorSearchBox.Text then
                                SearchBox.Text = MirrorSearchBox.Text
                            end
                        end))
                    end
                elseif View.Kind == "ColorPicker" then
                    local ColorPicker = View.Element
                    local function ConnectColorDrag(SourceControl, Mode)
                        local MirrorControl = SourceControl and Map[SourceControl]
                        if not MirrorControl then
                            return
                        end
                        table.insert(Connections, MirrorControl.InputBegan:Connect(function(Input)
                            if ColorPicker.Destroyed or not IsClickInput(Input, true) then
                                return
                            end
                            while IsDragInput(Input) and not ColorPicker.Destroyed do
                                local Position = GetDragPointerPosition(Input)
                                if Mode == "SatMap" then
                                    local MinX = MirrorControl.AbsolutePosition.X
                                    local MaxX = MinX + math.max(MirrorControl.AbsoluteSize.X, 1)
                                    local MinY = MirrorControl.AbsolutePosition.Y
                                    local MaxY = MinY + math.max(MirrorControl.AbsoluteSize.Y, 1)
                                    ColorPicker.Sat = math.clamp((Position.X - MinX) / (MaxX - MinX), 0, 1)
                                    ColorPicker.Vib = 1 - math.clamp((Position.Y - MinY) / (MaxY - MinY), 0, 1)
                                else
                                    local MinY = MirrorControl.AbsolutePosition.Y
                                    local MaxY = MinY + math.max(MirrorControl.AbsoluteSize.Y, 1)
                                    local Amount = math.clamp((Position.Y - MinY) / (MaxY - MinY), 0, 1)
                                    if Mode == "Hue" then
                                        ColorPicker.Hue = Amount
                                    else
                                        ColorPicker.Transparency = Amount
                                    end
                                end
                                ColorPicker:SetValue({ ColorPicker.Hue, ColorPicker.Sat, ColorPicker.Vib }, ColorPicker.Transparency)
                                RunService.RenderStepped:Wait()
                            end
                        end))
                    end
                    ConnectColorDrag(View.Controls.SatMap, "SatMap")
                    ConnectColorDrag(View.Controls.HueSelector, "Hue")
                    ConnectColorDrag(View.Controls.TransparencySelector, "Transparency")

                    local HueBox = View.Controls.HueBox and Map[View.Controls.HueBox]
                    if HueBox then
                        table.insert(Connections, HueBox.FocusLost:Connect(function(EnterPressed)
                            if not EnterPressed or ColorPicker.Destroyed then
                                return
                            end
                            local SuccessHex, Color = pcall(Color3.fromHex, HueBox.Text:gsub("^#", ""))
                            if SuccessHex and typeof(Color) == "Color3" then
                                ColorPicker:SetValueRGB(Color, ColorPicker.Transparency)
                            end
                        end))
                    end

                    local RgbBox = View.Controls.RgbBox and Map[View.Controls.RgbBox]
                    if RgbBox then
                        table.insert(Connections, RgbBox.FocusLost:Connect(function(EnterPressed)
                            if not EnterPressed or ColorPicker.Destroyed then
                                return
                            end
                            local R, G, B = RgbBox.Text:match("(%d+),%s*(%d+),%s*(%d+)")
                            if R and G and B then
                                ColorPicker:SetValueRGB(Color3.fromRGB(R, G, B), ColorPicker.Transparency)
                            end
                        end))
                    end
                end
            end

            table.insert(Connections, UserInputService.InputBegan:Connect(function(Input)
                if not IsClickInput(Input, true) then
                    return
                end
                for _, View in ipairs(Entry.OverlayViews or {}) do
                    if View.Menu.Visible
                        and not Library:MouseIsOverFrame(View.Menu, Input.Position)
                        and not Library:MouseIsOverFrame(View.Holder, Input.Position) then
                        View.Menu.Visible = false
                    end
                end
            end))

            for _, Element in ipairs(TabObjects.Elements) do
                if Element.Type == "Viewport" and Element.Interactive and Element.ViewportFrame then
                    local MirrorViewportFrame = Map[Element.ViewportFrame]
                    local MirrorObject = Element.Object and Map[Element.Object]
                    if MirrorViewportFrame and MirrorViewportFrame:IsA("ViewportFrame") and MirrorObject then
                        local MirrorCamera = Instance.new("Camera")
                        MirrorCamera.Name = "OxeFloatingViewportCamera"
                        MirrorCamera.CFrame = Element.Camera and Element.Camera.CFrame or CFrame.new(0, 0, 10)
                        MirrorCamera.FieldOfView = Element.Camera and Element.Camera.FieldOfView or 70
                        MirrorCamera.Parent = MirrorViewportFrame
                        MirrorViewportFrame.CurrentCamera = MirrorCamera
                        table.insert(Entry.MirrorViewportCameras, MirrorCamera)

                        local Dragging = false
                        local Pinching = false
                        local LastPosition = nil
                        local LastPinchDistance = 0

                        local function GetMirrorPivot()
                            if not MirrorObject or not MirrorObject.Parent then
                                return Vector3.zero
                            end
                            return (MirrorObject :: any):GetPivot().Position
                        end

                        local function OrbitMirrorCamera(Yaw, Pitch)
                            local Pivot = GetMirrorPivot()
                            local RotationY = CFrame.fromAxisAngle(Vector3.new(0, 1, 0), Yaw)
                            MirrorCamera.CFrame = CFrame.new(Pivot) * RotationY * CFrame.new(-Pivot) * MirrorCamera.CFrame
                            local RotationX = CFrame.fromAxisAngle(MirrorCamera.CFrame.RightVector, Pitch)
                            local Pitched = CFrame.new(Pivot) * RotationX * CFrame.new(-Pivot) * MirrorCamera.CFrame
                            if Pitched.UpVector.Y > 0.1 then
                                MirrorCamera.CFrame = Pitched
                            end
                        end

                        local function ZoomMirrorCamera(Amount)
                            MirrorCamera.CFrame += MirrorCamera.CFrame.LookVector * Amount
                        end

                        table.insert(Connections, MirrorViewportFrame.InputBegan:Connect(function(Input)
                            if Input.UserInputType == Enum.UserInputType.MouseButton2
                                or (Input.UserInputType == Enum.UserInputType.Touch and not Pinching) then
                                Dragging = true
                                LastPosition = Input.Position
                            end
                        end))
                        table.insert(Connections, UserInputService.InputEnded:Connect(function(Input)
                            if Input.UserInputType == Enum.UserInputType.MouseButton2
                                or Input.UserInputType == Enum.UserInputType.Touch then
                                Dragging = false
                                if Input.UserInputType == Enum.UserInputType.Touch then
                                    Pinching = false
                                end
                            end
                        end))
                        table.insert(Connections, UserInputService.InputChanged:Connect(function(Input)
                            if not Dragging or Pinching or not LastPosition then
                                return
                            end
                            if Input.UserInputType == Enum.UserInputType.MouseMovement
                                or Input.UserInputType == Enum.UserInputType.Touch then
                                local Delta = Input.Position - LastPosition
                                LastPosition = Input.Position
                                OrbitMirrorCamera(-Delta.X * 0.01, -Delta.Y * 0.01)
                            end
                        end))
                        table.insert(Connections, MirrorViewportFrame.InputChanged:Connect(function(Input)
                            if Input.UserInputType == Enum.UserInputType.MouseWheel then
                                ZoomMirrorCamera(Input.Position.Z * 2)
                            end
                        end))
                        table.insert(Connections, UserInputService.TouchPinch:Connect(function(TouchPositions, _, _, State)
                            if #TouchPositions < 2 or not Library:MouseIsOverFrame(MirrorViewportFrame, TouchPositions[1]) then
                                return
                            end
                            if State == Enum.UserInputState.Begin then
                                Pinching = true
                                Dragging = false
                                LastPinchDistance = (TouchPositions[1] - TouchPositions[2]).Magnitude
                            elseif State == Enum.UserInputState.Change then
                                local CurrentDistance = (TouchPositions[1] - TouchPositions[2]).Magnitude
                                ZoomMirrorCamera((CurrentDistance - LastPinchDistance) * 0.1)
                                LastPinchDistance = CurrentDistance
                            elseif State == Enum.UserInputState.End or State == Enum.UserInputState.Cancel then
                                Pinching = false
                            end
                        end))
                    end
                elseif Element.Type == "Input" and Element.Container and Map[Element.Container] then
                    local MirrorInput = Map[Element.Container]
                    table.insert(Connections, MirrorInput:GetPropertyChangedSignal("Text"):Connect(function()
                        if SyncingMirror[MirrorInput] or Element.Destroyed or Element.Disabled or Element.Finished then
                            return
                        end
                        Element:SetValue(MirrorInput.Text)
                    end))
                    table.insert(Connections, MirrorInput.FocusLost:Connect(function(EnterPressed)
                        if Element.Destroyed or Element.Disabled then
                            return
                        end
                        if Element.Finished then
                            if EnterPressed then
                                Element:SetValue(MirrorInput.Text)
                            elseif Element.ClearTextOnBlur then
                                MirrorInput.Text = tostring(Element.Value or "")
                            end
                        end
                    end))
                elseif Element.Type == "Slider" and Element.Bar and Map[Element.Bar] then
                    local MirrorBar = Map[Element.Bar]
                    table.insert(Connections, MirrorBar.InputBegan:Connect(function(Input)
                        if Element.Disabled or not IsClickInput(Input, true) then
                            return
                        end

                        if Element.AllowRightClickInput and Input.UserInputType == Enum.UserInputType.MouseButton2 then
                            local MirrorInput = Element.InputTextBox and Map[Element.InputTextBox]
                            if MirrorInput then
                                MirrorInput.Text = tostring(Element.Value)
                                MirrorInput.Visible = true
                                local Display = Element.DisplayLabel and Map[Element.DisplayLabel]
                                if Display then
                                    Display.Visible = false
                                end
                                task.spawn(MirrorInput.CaptureFocus, MirrorInput)
                            end
                            return
                        end

                        while IsDragInput(Input) and not Element.Destroyed do
                            local Width = math.max(MirrorBar.AbsoluteSize.X, 1)
                            local PointerX = GetDragPointerPosition(Input).X
                            local Scale = math.clamp((PointerX - MirrorBar.AbsolutePosition.X) / Width, 0, 1)
                            local Value = Element.Min + ((Element.Max - Element.Min) * Scale)
                            Element:SetValue(Round(Value, Element.Rounding))
                            RunService.RenderStepped:Wait()
                        end
                    end))

                    if Element.AllowRightClickInput and Element.InputTextBox and Map[Element.InputTextBox] then
                        local MirrorInput = Map[Element.InputTextBox]
                        table.insert(Connections, MirrorInput.FocusLost:Connect(function()
                            local Number = tonumber(MirrorInput.Text)
                            if Number then
                                Element:SetValue(Round(Number, Element.Rounding))
                            end
                            MirrorInput.Visible = false
                            local Display = Element.DisplayLabel and Map[Element.DisplayLabel]
                            if Display then
                                Display.Visible = true
                            end
                        end))
                    end
                end
            end

            if Tab.HasSubTabs and typeof(Tab.SubTabs) == "table" then
                local function PaintMirrorSubTab(SubTab, Active)
                    local Button = Map[SubTab.Button]
                    if not Button then
                        return
                    end
                    Button.BackgroundTransparency = Active and 0.08 or 1
                    for _, Child in ipairs(Button:GetDescendants()) do
                        if Child:IsA("TextLabel") then
                            Child.TextTransparency = Active and 0.04 or 0.48
                        elseif Child:IsA("ImageLabel") then
                            Child.ImageTransparency = Active and 0.04 or 0.48
                        elseif Child:IsA("UIStroke") then
                            Child.Color = Active and Library.Scheme.AccentColor or Library.Scheme.OutlineColor
                        end
                    end
                end

                local function SelectMirrorSubTab(Selected)
                    if not Selected then
                        return
                    end
                    for _, SubTab in ipairs(Tab.SubTabs) do
                        local SubContainer = Map[SubTab.Container]
                        if SubContainer then
                            SubContainer.Visible = SubTab == Selected
                            if SubContainer:IsA("CanvasGroup") then
                                SubContainer.GroupTransparency = 0
                            end
                        end
                        PaintMirrorSubTab(SubTab, SubTab == Selected)
                    end
                    if Entry then
                        Entry.ActiveMirrorSubTab = Selected
                    end
                    if Entry and Entry.ApplyLayout then
                        task.defer(Entry.ApplyLayout)
                    end
                end

                for _, SubTab in ipairs(Tab.SubTabs) do
                    local MirrorButton = Map[SubTab.Button]
                    if MirrorButton and MirrorButton:IsA("GuiButton") then
                        table.insert(Connections, MirrorButton.Activated:Connect(function()
                            SelectMirrorSubTab(SubTab)
                        end))
                    end
                end

                local InitialSubTab = Entry and Entry.ActiveMirrorSubTab or Tab.ActiveSubTab or Tab.SubTabs[1]
                SelectMirrorSubTab(InitialSubTab)
            end

            if Entry then
                Entry.Groupboxes = TabObjects.Groupboxes
                Entry.Elements = TabObjects.Elements
                Entry.MirrorMap = Map
                Entry.MirrorConnections = Connections
                Entry.Container = Mirror
            end

            return Mirror, Map, Connections
        end

        local function ApplyPanelMirrorLayout(Entry)
            if not Entry or not Entry.Container or not Entry.MirrorMap then
                return
            end

            local Map = Entry.MirrorMap
            local Root = Entry.Container
            Root.Position = UDim2.fromOffset(4, 4)
            Root.Size = UDim2.new(1, -8, 1, -8)
            Root.Visible = true
            if Root:IsA("CanvasGroup") then
                Root.GroupTransparency = 0
            end

            local function LayoutTab(CurrentTab)
                if typeof(CurrentTab) ~= "table" then
                    return
                end
                if CurrentTab.HasSubTabs and typeof(CurrentTab.SubTabs) == "table" then
                    for _, SubTab in ipairs(CurrentTab.SubTabs) do
                        LayoutTab(SubTab)
                    end
                    return
                end

                local Sides = CurrentTab.Sides
                local Left = typeof(Sides) == "table" and Sides[1] and Map[Sides[1]] or nil
                local Right = typeof(Sides) == "table" and Sides[2] and Map[Sides[2]] or nil
                if not Left then
                    return
                end

                local Offset = 0
                if CurrentTab.WarningBox and CurrentTab.WarningBox.Visible and CurrentTab.WarningBoxHolder then
                    Offset = CurrentTab.WarningBoxHolder.AbsoluteSize.Y / Library.DPIScale + 8
                end
                Left.Position = UDim2.fromOffset(0, Offset)
                Left.Size = UDim2.new(1, 0, 1, -Offset)
                Left.AutomaticCanvasSize = Enum.AutomaticSize.Y
                Left.ScrollingEnabled = true
                Left.ScrollBarThickness = 2
                Left.ScrollBarImageTransparency = 0.58

                local CurrentGroupboxes = {}
                local GroupboxSet = {}
                for _, Groupbox in ipairs(Entry.Groupboxes or {}) do
                    if Groupbox.Tab == CurrentTab and Groupbox.BoxHolder then
                        local Parent = Groupbox.BoxHolder.Parent
                        if Parent == Sides[1] or Parent == Sides[2] then
                            table.insert(CurrentGroupboxes, Groupbox)
                            local MirrorBox = Map[Groupbox.BoxHolder]
                            if MirrorBox then
                                GroupboxSet[MirrorBox] = true
                            end
                        end
                    end
                end
                table.sort(CurrentGroupboxes, function(A, B)
                    local AOrder = A.BoxHolder.LayoutOrder
                    local BOrder = B.BoxHolder.LayoutOrder
                    if AOrder == BOrder then
                        local ALeft = A.BoxHolder.Parent == Sides[1]
                        local BLeft = B.BoxHolder.Parent == Sides[1]
                        if ALeft ~= BLeft then
                            return ALeft
                        end
                        return tostring(A.Name) < tostring(B.Name)
                    end
                    return AOrder < BOrder
                end)

                for _, Child in ipairs(Left:GetChildren()) do
                    if Child:IsA("Frame") and not GroupboxSet[Child] then
                        Child:Destroy()
                    end
                end
                if Right then
                    for _, Child in ipairs(Right:GetChildren()) do
                        if Child:IsA("Frame") and not GroupboxSet[Child] then
                            Child:Destroy()
                        end
                    end
                    Right.Visible = false
                    Right.Size = UDim2.fromOffset(0, 0)
                    Right.ScrollingEnabled = false
                end

                for Index, Groupbox in ipairs(CurrentGroupboxes) do
                    local MirrorBox = Map[Groupbox.BoxHolder]
                    if MirrorBox then
                        MirrorBox.Parent = Left
                        MirrorBox.AutomaticSize = Enum.AutomaticSize.Y
                        MirrorBox.Size = UDim2.new(1, 0, 0, 0)
                        MirrorBox.LayoutOrder = Index * 10
                    end
                end
            end

            LayoutTab(Entry.Tab)

            for _, Groupbox in ipairs(Entry.Groupboxes or {}) do
                local Holder = Groupbox.Holder and Map[Groupbox.Holder]
                local Top = Groupbox.Top and Map[Groupbox.Top]
                local Container = Groupbox.Container and Map[Groupbox.Container]
                local List = Groupbox.List and Map[Groupbox.List]
                local Line = Groupbox.Line and Map[Groupbox.Line]

                if Holder and Top and Container and List then
                    local TopHeight = Top.AbsoluteSize.Y / Library.DPIScale
                    local ContentHeight = (List.AbsoluteContentSize.Y / Library.DPIScale) + 14
                    local ContainerHeight = ContentHeight
                    if typeof(Groupbox.MaxHeight) == "number" then
                        ContainerHeight = math.min(ContainerHeight, math.max(Groupbox.MaxHeight - TopHeight - 1, 0))
                    end
                    Container.Size = UDim2.new(1, 0, 0, ContainerHeight)
                    Container.Visible = true
                    Container.ClipsDescendants = true
                    if Line then
                        Line.Visible = true
                    end
                    Holder.ClipsDescendants = true
                    local MirrorCollapsed = Entry.MirrorGroupboxStates[Groupbox]
                    if MirrorCollapsed == nil then
                        MirrorCollapsed = Groupbox.Collapsed == true
                        Entry.MirrorGroupboxStates[Groupbox] = MirrorCollapsed
                    end
                    Holder.Size = UDim2.new(1, 0, 0, MirrorCollapsed and TopHeight or (TopHeight + 1 + ContainerHeight))
                    local Arrow = Groupbox.CollapseButton and Map[Groupbox.CollapseButton]
                    if Arrow then
                        Arrow.Rotation = MirrorCollapsed and 0 or 180
                    end
                    if Entry.ResizeMirrorGroupbox then
                        Entry.ResizeMirrorGroupbox(Groupbox, true)
                    end
                end
            end
        end

        -- Opens a detached, movable, resizable window that shows one tab's contents.
        local function OpenTabPanel(Tab)
            local Open = TabPanels[Tab]
            if Open then
                if Open.Focus then
                    Open.Focus()
                else
                    Open.Frame.Parent = nil
                    Open.Frame.Parent = ScreenGui
                end
                if Open.Closing then
                    Open.TargetPosition = Open.TargetPosition or Open.Frame.Position
                    Open.TargetSize = Open.TargetSize or UDim2.fromOffset(Open.Frame.Size.X.Offset, Open.Frame.Size.Y.Offset)
                    AnimatePanelOpen(Open)
                end
                return
            end

            local Viewport = GetPanelViewport()
            local SavedPanelState = PanelStates[Tab]
            local RequestedSize = GetPanelSize(Viewport, SavedPanelState and SavedPanelState.Size)
            local PanelWidth = RequestedSize.X.Offset
            local MaxPanelHeight = math.min(380, math.max(PANEL_HEADER_HEIGHT + 76, Viewport.Y - 24))
            local TargetPosition = FindPanelPosition(
                Viewport,
                RequestedSize,
                SavedPanelState and SavedPanelState.Position,
                Tab
            )

            local SourceContainer = Tab.Container

            local PanelCornerRadius = math.clamp(math.floor((tonumber(Library.CornerRadius) or 8) / 2), 3, 5)
            local Frame = New("CanvasGroup", {
                BackgroundColor3 = function()
                    return Library:GetBetterColor(Library.Scheme.BackgroundColor, -1)
                end,
                BackgroundTransparency = 0,
                BorderSizePixel = 0,
                ClipsDescendants = true,
                GroupTransparency = 0,
                Position = UDim2.new(
                    TargetPosition.X.Scale,
                    TargetPosition.X.Offset,
                    TargetPosition.Y.Scale,
                    TargetPosition.Y.Offset + 12
                ),
                Size = UDim2.fromOffset(PanelWidth, PANEL_HEADER_HEIGHT + 1),
                ZIndex = 12100,
                Parent = ScreenGui,
            })
            Frame:SetAttribute("OxeMinWidth", math.min(248, PanelWidth))
            Frame:SetAttribute("OxeMinHeight", math.min(124, math.max(116, Viewport.Y - 24)))
            New("UICorner", {
                CornerRadius = UDim.new(0, PanelCornerRadius),
                Parent = Frame,
            })
            Library:AddOutline(Frame)

            local HeaderSurface = New("Frame", {
                BackgroundColor3 = "MainColor",
                BackgroundTransparency = 0.58,
                BorderSizePixel = 0,
                Size = UDim2.new(1, 0, 0, PANEL_HEADER_HEIGHT),
                ZIndex = 12101,
                Parent = Frame,
            })
            New("UICorner", {
                CornerRadius = UDim.new(0, PanelCornerRadius),
                Parent = HeaderSurface,
            })
            local Head = New("TextButton", {
                AutoButtonColor = false,
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, PANEL_HEADER_HEIGHT),
                Text = "",
                ZIndex = 12102,
                Parent = Frame,
            })

            local ParsedIcon = Tab.QuickIcon and Library:GetCustomIcon(Tab.QuickIcon)
            local TitleOffset = 14
            if ParsedIcon then
                Library:CreateIcon(ParsedIcon, {
                    AnchorPoint = Vector2.new(0, 0.5),
                    ImageColor3 = "FontColor",
                    ImageTransparency = 0.12,
                    Position = UDim2.fromOffset(12, PANEL_HEADER_HEIGHT / 2),
                    Size = UDim2.fromOffset(15, 15),
                    ZIndex = 12103,
                    Parent = Head,
                })
                TitleOffset = 36
            else
                New("Frame", {
                    AnchorPoint = Vector2.new(0, 0.5),
                    BackgroundColor3 = "AccentColor",
                    BackgroundTransparency = 0.12,
                    Position = UDim2.fromOffset(15, PANEL_HEADER_HEIGHT / 2),
                    Size = UDim2.fromOffset(4, 4),
                    ZIndex = 12103,
                    Parent = Head,
                })
                TitleOffset = 27
            end

            New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(TitleOffset, 0),
                Size = UDim2.new(1, -TitleOffset - 54, 1, 0),
                Text = tostring(Tab.QuickName),
                TextColor3 = "FontColor",
                TextSize = 14,
                TextTransparency = 0.02,
                TextTruncate = Enum.TextTruncate.AtEnd,
                TextXAlignment = Enum.TextXAlignment.Left,
                ZIndex = 12103,
                Parent = Head,
            })

            local Close = New("TextButton", {
                AnchorPoint = Vector2.new(1, 0.5),
                AutoButtonColor = false,
                BackgroundColor3 = "MainColor",
                BackgroundTransparency = 1,
                Position = UDim2.new(1, -9, 0, PANEL_HEADER_HEIGHT / 2),
                Size = UDim2.fromOffset(22, 22),
                Text = "×",
                TextSize = 18,
                TextColor3 = "FontColor",
                TextTransparency = 0.48,
                ZIndex = 12104,
                Parent = Head,
            })
            New("UICorner", {
                CornerRadius = UDim.new(0, 4),
                Parent = Close,
            })
            Close.MouseEnter:Connect(function()
                TweenService:Create(Close, TweenInfo.new(0.14, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                    BackgroundTransparency = 0.24,
                    TextTransparency = 0.02,
                }):Play()
            end)
            Close.MouseLeave:Connect(function()
                TweenService:Create(Close, TweenInfo.new(0.14, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                    BackgroundTransparency = 1,
                    TextTransparency = 0.48,
                }):Play()
            end)

            local Body = New("Frame", {
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ClipsDescendants = true,
                Position = UDim2.fromOffset(5, PANEL_HEADER_HEIGHT + 2),
                Size = UDim2.new(1, -10, 1, -(PANEL_HEADER_HEIGHT + 7)),
                ZIndex = 12100,
                Parent = Frame,
            })
            local Grip = New("TextButton", {
                AnchorPoint = Vector2.new(1, 1),
                AutoButtonColor = false,
                BackgroundTransparency = 1,
                Position = UDim2.fromScale(1, 1),
                Size = UDim2.fromOffset(16, 16),
                Text = "",
                ZIndex = 12105,
                Parent = Frame,
            })
            if ResizeIcon then
                Library:CreateIcon(ResizeIcon, {
                    AnchorPoint = Vector2.new(1, 1),
                    ImageColor3 = "FontColor",
                    ImageTransparency = 0.68,
                    Position = UDim2.new(1, -2, 1, -2),
                    Size = UDim2.fromOffset(10, 10),
                    ZIndex = 12106,
                    Parent = Grip,
                })
            else
                for Index = 1, 3 do
                    New("Frame", {
                        AnchorPoint = Vector2.new(1, 1),
                        BackgroundColor3 = "FontColor",
                        BackgroundTransparency = 0.62,
                        Position = UDim2.new(1, -2, 1, -2 - (Index - 1) * 4),
                        Size = UDim2.fromOffset(6 + (Index - 1) * 3, 1),
                        ZIndex = 12106,
                        Parent = Grip,
                    })
                end
            end
            Grip.MouseEnter:Connect(function()
                local Icon = Grip:FindFirstChildWhichIsA("ImageLabel")
                if Icon then
                    TweenService:Create(Icon, TweenInfo.new(0.12), { ImageTransparency = 0.2 }):Play()
                end
            end)
            Grip.MouseLeave:Connect(function()
                local Icon = Grip:FindFirstChildWhichIsA("ImageLabel")
                if Icon then
                    TweenService:Create(Icon, TweenInfo.new(0.12), { ImageTransparency = 0.68 }):Play()
                end
            end)
            local Entry = {
                Tab = Tab,
                Frame = Frame,
                SourceContainer = SourceContainer,
                Container = nil,
                Body = Body,
                MirrorConnections = {},
                MirrorViewportCameras = {},
                SourceConnections = {},
                Groupboxes = {},
                TargetPosition = TargetPosition,
                TargetSize = SavedPanelState and RequestedSize or UDim2.fromOffset(PanelWidth, math.min(164, MaxPanelHeight)),
                Closing = false,
                IsExpanded = false,
                AnimatingPosition = true,
                AnimatingSize = true,
            }
            local TabObjects = { Groupboxes = {}, Elements = {} }
            CollectTabObjects(Tab, TabObjects, {})
            Entry.Groupboxes = TabObjects.Groupboxes
            Entry.Elements = TabObjects.Elements
            Entry.ApplyLayout = function()
                ApplyPanelMirrorLayout(Entry)
            end
            BuildPanelMirror(Tab, Body, Entry)
            TabPanels[Tab] = Entry
            KnownPanelTabs[Tab] = true
            Library.DetachedTabs[Tab] = Entry
            Entry.Focus = function()
                if Entry.Frame and Entry.Frame.Parent and not Library.Unloaded then
                    Entry.Frame.Parent = nil
                    Entry.Frame.Parent = ScreenGui
                end
            end
            if SourceContainer then
                local function QueueMirrorRebuild()
                    if Entry.RebuildQueued or Entry.Closing or Tab.Destroyed then
                        return
                    end
                    Entry.RebuildQueued = true
                    task.defer(function()
                        Entry.RebuildQueued = false
                        if TabPanels[Tab] ~= Entry or Entry.Closing or Tab.Destroyed then
                            return
                        end
                        local OldMirror = Entry.Container
                        DisconnectList(Entry.MirrorConnections)
                        for _, MirrorCamera in ipairs(Entry.MirrorViewportCameras or {}) do
                            if MirrorCamera and MirrorCamera.Parent then
                                MirrorCamera:Destroy()
                            end
                        end
                        table.clear(Entry.MirrorViewportCameras or {})
                        for _, Tween in pairs(Entry.MirrorGroupboxTweens or {}) do
                            pcall(function() Tween:Cancel() end)
                        end
                        if Entry.MirrorGroupboxTweens then
                            table.clear(Entry.MirrorGroupboxTweens)
                        end
                        Entry.MirrorMap = nil
                        BuildPanelMirror(Tab, Body, Entry)
                        if OldMirror and OldMirror ~= Entry.Container then
                            OldMirror:Destroy()
                        end
                        task.defer(function()
                            if TabPanels[Tab] == Entry and not Entry.Closing then
                                ApplyPanelMirrorLayout(Entry)
                            end
                        end)
                    end)
                end
                table.insert(Entry.SourceConnections, SourceContainer.DescendantAdded:Connect(QueueMirrorRebuild))
                table.insert(Entry.SourceConnections, SourceContainer.DescendantRemoving:Connect(QueueMirrorRebuild))
            end
            if RefreshWindowDeck then
                task.defer(RefreshWindowDeck)
            end
            FlushTabLayout(Tab)

            Frame:GetPropertyChangedSignal("Position"):Connect(function()
                if not Entry.AnimatingPosition and not Entry.Closing then
                    Entry.TargetPosition = Frame.Position
                end
                if Entry.UpdateOverlayPositions then
                    task.defer(Entry.UpdateOverlayPositions)
                end
            end)
            Frame:GetPropertyChangedSignal("Size"):Connect(function()
                if not Entry.AnimatingSize and not Entry.Closing then
                    Entry.TargetSize = UDim2.fromOffset(Frame.Size.X.Offset, Frame.Size.Y.Offset)
                    task.defer(ApplyPanelMirrorLayout, Entry)
                end
                if Entry.UpdateOverlayPositions then
                    task.defer(Entry.UpdateOverlayPositions)
                end
            end)

            Library:MakeDraggable(Frame, Head, true)
            Library:MakeResizable(Frame, Grip, function()
                if not Entry.Closing then
                    Entry.TargetPosition = Frame.Position
                    Entry.TargetSize = UDim2.fromOffset(Frame.Size.X.Offset, Frame.Size.Y.Offset)
                    SavePanelState(Entry)
                end
                if Tab.Resize then
                    pcall(Tab.Resize, Tab, true)
                end
                task.defer(ApplyPanelMirrorLayout, Entry)
            end)

            local function ClosePanel()
                if TabPanels[Tab] ~= Entry or Entry.Closing then
                    return
                end

                if Entry.IsExpanded then
                    Entry.TargetPosition = Frame.Position
                    Entry.TargetSize = UDim2.fromOffset(Frame.Size.X.Offset, Frame.Size.Y.Offset)
                end
                if Entry.Frame and Entry.Frame.Parent then
                    if Entry.IsExpanded then
                        Entry.TargetPosition = Entry.Frame.Position
                        Entry.TargetSize = UDim2.fromOffset(Entry.Frame.Size.X.Offset, Entry.Frame.Size.Y.Offset)
                    end
                    SavePanelState(Entry)
                end
                Entry.Closing = true
                Entry.AnimatingPosition = true
                Entry.AnimatingSize = true
                CancelPanelTweens(Entry)
                if RefreshWindowDeck then
                    task.defer(RefreshWindowDeck)
                end

                Entry.FoldTween = TweenService:Create(Frame, PanelFoldMotion, {
                    Size = UDim2.fromOffset(Entry.TargetSize.X.Offset, PANEL_HEADER_HEIGHT + 2),
                })
                Entry.FoldTween.Completed:Once(function(FoldState)
                    if FoldState ~= Enum.PlaybackState.Completed
                        or not Entry.Closing
                        or TabPanels[Tab] ~= Entry then
                        return
                    end

                    local Position = Entry.TargetPosition
                    Entry.LeaveTween = TweenService:Create(Frame, PanelSlideOutMotion, {
                        Position = UDim2.new(
                            Position.X.Scale,
                            Position.X.Offset,
                            Position.Y.Scale,
                            Position.Y.Offset - 16
                        ),
                        GroupTransparency = 1,
                    })
                    Entry.LeaveTween.Completed:Once(function(LeaveState)
                        if LeaveState ~= Enum.PlaybackState.Completed
                            or not Entry.Closing
                            or TabPanels[Tab] ~= Entry then
                            return
                        end

                        if TabPanels[Tab] == Entry then
                            TabPanels[Tab] = nil
                        end
                        if Library.DetachedTabs[Tab] == Entry then
                            Library.DetachedTabs[Tab] = nil
                        end
                        RestorePanelContainer(Tab, Entry)
                        Frame:Destroy()
                        if RefreshWindowDeck then
                            task.defer(RefreshWindowDeck)
                        end
                    end)
                    Entry.LeaveTween:Play()
                end)
                Entry.FoldTween:Play()
            end

            Close.Activated:Connect(function()
                ClosePanel(false)
            end)
            Entry.Close = function()
                ClosePanel(false)
            end
            task.spawn(function()
                RunService.Heartbeat:Wait()
                RunService.Heartbeat:Wait()
                RunService.Heartbeat:Wait()

                if TabPanels[Tab] ~= Entry or Entry.Closing then
                    return
                end

                FlushTabLayout(Tab)
                if Tab.HasSubTabs and Tab.ActiveSubTab then
                    FlushTabLayout(Tab.ActiveSubTab)
                end

                if Tab.RefreshSides then
                    pcall(Tab.RefreshSides, Tab)
                end
                if Tab.Resize then
                    pcall(Tab.Resize, Tab, true)
                end

                local ContentHeight = GetTabContentHeight(Tab)
                if SavedPanelState and typeof(SavedPanelState.Size) == "UDim2" then
                    Entry.TargetSize = RequestedSize
                else
                    local DesiredHeight = ContentHeight > 0
                        and math.ceil(ContentHeight + PANEL_HEADER_HEIGHT + 12)
                        or math.min(180, MaxPanelHeight)
                    local MinimumHeight = math.min(136, MaxPanelHeight)
                    DesiredHeight = math.clamp(DesiredHeight, MinimumHeight, MaxPanelHeight)
                    Entry.TargetSize = UDim2.fromOffset(PanelWidth, DesiredHeight)
                end

                Entry.TargetPosition = FindPanelPosition(Viewport, Entry.TargetSize, Entry.TargetPosition, Tab)
                RunService.Heartbeat:Wait()
                RunService.Heartbeat:Wait()
                if TabPanels[Tab] == Entry and not Entry.Closing then
                    ApplyPanelMirrorLayout(Entry)
                end
                AnimatePanelOpen(Entry)
            end)
        end

        local HEAD, ROW, WIDTH = 30, 26, 168
        local Expanded, Token, TouchedAt = false, 0, 0
        local PressPosition
        local WasDragged = false
        local Motion = TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
        local ReopenBasePosition = UDim2.new(0.5, 0, 0, 10)
        local ReopenUIScale
        local ReopenVisibilityTween
        local ReopenVisibilityToken = 0
        local SetReopenExpanded

        MobileReopenButton = New("CanvasGroup", {
            AnchorPoint = Vector2.new(0.5, 0),
            BackgroundColor3 = "BackgroundColor",
            ClipsDescendants = true,
            GroupTransparency = 0,
            Position = ReopenBasePosition,
            Size = UDim2.fromOffset(WIDTH, HEAD),
            Visible = not Library.Toggled,
            ZIndex = 12000,
            Parent = ScreenGui,
        })
        New("UICorner", { CornerRadius = UDim.new(0, 4), Parent = MobileReopenButton })
        local ReopenStroke = New("UIStroke", { Color = "OutlineColor", Transparency = 0.18, Parent = MobileReopenButton })
        ReopenUIScale = New("UIScale", { Scale = 1, Parent = MobileReopenButton })

        local Head = New("TextButton", {
            AutoButtonColor = false,
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, HEAD),
            Text = "",
            Parent = MobileReopenButton,
        })
        local ReopenGlyphData = Library:GetIcon("app-window") or Library:GetIcon("panels-top-left") or Library:GetIcon("layout-grid")
        local ReopenGlyph
        if ReopenGlyphData then
            ReopenGlyph = Library:CreateIcon(ReopenGlyphData, {
                AnchorPoint = Vector2.new(0.5, 0.5),
                ImageColor3 = "AccentColor",
                ImageTransparency = 0.04,
                Position = UDim2.fromOffset(14, HEAD / 2),
                Size = UDim2.fromOffset(14, 14),
                Parent = Head,
            })
        else
            ReopenGlyph = New("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                BackgroundColor3 = "AccentColor",
                Position = UDim2.fromOffset(14, HEAD / 2),
                Size = UDim2.fromOffset(7, 7),
                Parent = Head,
            })
            New("UICorner", { CornerRadius = UDim.new(0, 2), Parent = ReopenGlyph })
        end
        New("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(26, 0),
            Size = UDim2.new(0, 80, 1, 0),
            Text = "Oxe",
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = Head,
        })
        local Key = WindowInfo.ToggleKeybind
        local RestHint = Library.IsMobile and "Tap" or (typeof(Key) == "EnumItem" and Key.Name or "Open")
        local Hint = New("TextLabel", {
            AnchorPoint = Vector2.new(1, 0),
            BackgroundTransparency = 1,
            Position = UDim2.new(1, -10, 0, 0),
            Size = UDim2.new(0, 84, 1, 0),
            Text = RestHint,
            TextSize = 12,
            TextTransparency = 0.5,
            TextXAlignment = Enum.TextXAlignment.Right,
            Parent = Head,
        })
        AnimateReopenButton = function(Show)
            if not MobileReopenButton or not MobileReopenButton.Parent then
                return
            end

            ReopenVisibilityToken += 1
            local MyToken = ReopenVisibilityToken
            if ReopenVisibilityTween then
                ReopenVisibilityTween:Cancel()
                ReopenVisibilityTween = nil
            end

            if Show then
                MobileReopenButton.Visible = true
                MobileReopenButton.GroupTransparency = 1
                MobileReopenButton.Position = ReopenBasePosition + UDim2.fromOffset(0, -7)
                ReopenUIScale.Scale = 0.94
                local Tween = TweenService:Create(MobileReopenButton, TweenInfo.new(0.23, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                    GroupTransparency = 0,
                    Position = ReopenBasePosition,
                })
                ReopenVisibilityTween = Tween
                TweenService:Create(ReopenUIScale, TweenInfo.new(0.26, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                    Scale = 1,
                }):Play()
                Tween.Completed:Once(function()
                    if ReopenVisibilityTween == Tween then
                        ReopenVisibilityTween = nil
                    end
                end)
                Tween:Play()
            else
                if Expanded then
                    SetReopenExpanded(false)
                end
                local Tween = TweenService:Create(MobileReopenButton, TweenInfo.new(0.15, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {
                    GroupTransparency = 1,
                    Position = ReopenBasePosition + UDim2.fromOffset(0, -5),
                })
                ReopenVisibilityTween = Tween
                TweenService:Create(ReopenUIScale, TweenInfo.new(0.15, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {
                    Scale = 0.96,
                }):Play()
                Tween.Completed:Once(function(PlaybackState)
                    if MyToken ~= ReopenVisibilityToken or ReopenVisibilityTween ~= Tween then
                        return
                    end
                    ReopenVisibilityTween = nil
                    if PlaybackState == Enum.PlaybackState.Completed and Library.Toggled then
                        MobileReopenButton.Visible = false
                    end
                end)
                Tween:Play()
            end
        end
        local List = New("ScrollingFrame", {
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Position = UDim2.fromOffset(0, HEAD + 5),
            ScrollBarThickness = 0,
            ScrollBarImageTransparency = 1,
            ScrollBarImageColor3 = Library.Scheme.AccentColor,
            ScrollingEnabled = true,
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            CanvasSize = UDim2.fromOffset(0, 0),
            Size = UDim2.new(1, 0, 0, 0),
            Parent = MobileReopenButton,
        })
        New("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Parent = List })

        local function AddRow(Tab, Index)
            local Row = New("TextButton", {
                AutoButtonColor = false,
                BackgroundColor3 = "MainColor",
                BackgroundTransparency = 1,
                LayoutOrder = Index,
                Size = UDim2.new(1, 0, 0, ROW),
                Text = "",
                Parent = List,
            })
            local Mark = New("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                BackgroundColor3 = "AccentColor",
                Position = UDim2.fromOffset(14, ROW / 2),
                Size = UDim2.fromOffset(0, 0),
                Parent = Row,
            })
            local MarkIcon
            local ParsedRowIcon = Tab.QuickIcon and Library:GetCustomIcon(Tab.QuickIcon)
            if ParsedRowIcon then
                MarkIcon = Library:CreateIcon(ParsedRowIcon, {
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    ImageColor3 = "FontColor",
                    ImageTransparency = 0.35,
                    Position = UDim2.fromOffset(14, ROW / 2),
                    Size = UDim2.fromOffset(12, 12),
                    Parent = Row,
                })
            end
            local Name = New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(18, 0),
                Size = UDim2.new(1, -30, 1, 0),
                Text = tostring(Tab.QuickName),
                TextSize = 13,
                TextTransparency = 1,
                TextTruncate = Enum.TextTruncate.AtEnd,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = Row,
            })
            -- rows arrive one after another
            task.delay(0.03 * Index, function()
                if Name.Parent then
                    TweenService:Create(Name, Motion, {
                        Position = UDim2.fromOffset(26, 0),
                        TextTransparency = 0.35,
                    }):Play()
                end
            end)
            local function Paint(On)
                TweenService:Create(Row, Motion, { BackgroundTransparency = On and 0 or 1 }):Play()
                if MarkIcon then
                    TweenService:Create(MarkIcon, Motion, {
                        ImageColor3 = On and Library.Scheme.AccentColor or Library.Scheme.FontColor,
                        ImageTransparency = On and 0 or 0.35,
                    }):Play()
                else
                    TweenService:Create(Mark, Motion, { Size = UDim2.fromOffset(On and 5 or 0, On and 5 or 0) }):Play()
                end
                TweenService:Create(Name, Motion, {
                    Position = UDim2.fromOffset(On and 30 or 26, 0),
                    TextTransparency = On and 0 or 0.35,
                }):Play()
            end
            Row.MouseEnter:Connect(function() Paint(true) end)
            Row.MouseLeave:Connect(function() Paint(false) end)
            Row.Activated:Connect(function()
                SetReopenExpanded(false)
                OpenTabPanel(Tab)
            end)
        end

        SetReopenExpanded = function(On: boolean)
            if Expanded == On then
                return
            end
            Expanded = On

            local Count = 0
            if On then
                for _, Child in List:GetChildren() do
                    if Child:IsA("GuiButton") then
                        Child:Destroy()
                    end
                end
                local Ordered = {}
                for _, Tab in Library.Tabs do
                    if Tab.QuickIndex then
                        table.insert(Ordered, Tab)
                    end
                end
                table.sort(Ordered, function(A, B) return A.QuickIndex < B.QuickIndex end)
                for Index, Tab in Ordered do
                    AddRow(Tab, Index)
                end
                Count = #Ordered
            end

            local ListHeight = math.min(Count, 7) * ROW
            if ListHeight > 0 then
                List.Size = UDim2.new(1, 0, 0, ListHeight)
            end
            TweenService:Create(MobileReopenButton, Motion, {
                Size = UDim2.fromOffset(WIDTH, ListHeight > 0 and HEAD + ListHeight + 10 or HEAD),
            }):Play()
            TweenService:Create(ReopenStroke, Motion, {
                Color = On and Library.Scheme.AccentColor or Library.Scheme.OutlineColor,
            }):Play()
            if ReopenGlyph:IsA("ImageLabel") or ReopenGlyph:IsA("ImageButton") then
                TweenService:Create(ReopenGlyph, Motion, {
                    ImageColor3 = On and Library.Scheme.FontColor or Library.Scheme.AccentColor,
                    ImageTransparency = On and 0 or 0.04,
                }):Play()
            else
                TweenService:Create(ReopenGlyph, Motion, {
                    BackgroundTransparency = On and 0 or 0.08,
                    Size = UDim2.fromOffset(On and 9 or 7, On and 9 or 7),
                }):Play()
            end
            TweenService:Create(Hint, Motion, { TextTransparency = On and 0 or 0.5 }):Play()
            TweenService:Create(ReopenUIScale, Motion, { Scale = On and 1.015 or 1 }):Play()
            TweenService:Create(ReopenStroke, Motion, { Transparency = On and 0.04 or 0.18 }):Play()

            if not On then
                Hint.Text = RestHint
                return
            end
            task.spawn(function()
                while Expanded and not Library.Unloaded do
                    local Delta = RunService.RenderStepped:Wait()
                    Hint.Text = string.format("%d fps", math.floor(1 / math.max(Delta, 0.001) + 0.5))
                    task.wait(0.5)
                    if Library.IsMobile and os.clock() - TouchedAt > 4 then
                        SetReopenExpanded(false)
                    end
                end
            end)
        end

        MobileReopenButton.MouseEnter:Connect(function()
            if Library.IsMobile then
                return
            end
            Token += 1
            SetReopenExpanded(true)
            TweenService:Create(ReopenUIScale, Motion, { Scale = 1.025 }):Play()
            TweenService:Create(ReopenStroke, Motion, { Transparency = 0.02 }):Play()
        end)
        MobileReopenButton.MouseLeave:Connect(function()
            if Library.IsMobile then
                return
            end
            Token += 1
            local Mine = Token
            task.delay(0.22, function()
                if Mine == Token then
                    SetReopenExpanded(false)
                    TweenService:Create(ReopenUIScale, Motion, { Scale = 1 }):Play()
                    TweenService:Create(ReopenStroke, Motion, { Transparency = 0.18 }):Play()
                end
            end)
        end)

        -- fold the drawer if the window is opened some other way (keybind, script)
        MobileReopenButton:GetPropertyChangedSignal("Visible"):Connect(function()
            if not MobileReopenButton.Visible then
                SetReopenExpanded(false)
            end
        end)

        -- The same drag handler supports mouse and touch. A drag should not trigger a reopen click.
        Head.InputBegan:Connect(function(Input: InputObject)
            if IsClickInput(Input) then
                PressPosition = Input.Position
                WasDragged = false
            end
        end)
        Library:GiveSignal(UserInputService.InputChanged:Connect(function(Input: InputObject)
            if PressPosition and IsHoverInput(Input)
                and (Input.Position - PressPosition).Magnitude > 10 then
                WasDragged = true
            end
        end))
        Library:MakeDraggable(MobileReopenButton, Head, true)

        Head.Activated:Connect(function()
            if WasDragged then
                WasDragged = false
                PressPosition = nil
                return
            end
            PressPosition = nil
            -- On touch the first tap unfolds the drawer, the second opens the window.
            if Library.IsMobile and not Expanded then
                TouchedAt = os.clock()
                SetReopenExpanded(true)
                return
            end
            SetReopenExpanded(false)
            Window:Toggle(true)
        end)

        --// Floating window deck: draggable, hover-expandable manager \\--
        local DeckWidth = 232
        local DeckPopupHeight = 238
        local DeckMotion = TweenInfo.new(0.23, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
        local DeckFoldMotion = TweenInfo.new(0.17, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
        local DeckRoot = New("CanvasGroup", {
            Active = true,
            AnchorPoint = Vector2.new(1, 1),
            BackgroundTransparency = 1,
            GroupTransparency = 0,
            ClipsDescendants = false,
            Position = UDim2.new(1, -18, 1, -62),
            Size = UDim2.fromOffset(DeckWidth, DeckPopupHeight + 32),
            Visible = false,
            ZIndex = 12200,
            Parent = ScreenGui,
        })
        local DeckRootScale = New("UIScale", { Scale = 1, Parent = DeckRoot })

        local DeckPopup = New("CanvasGroup", {
            Active = true,
            AnchorPoint = Vector2.new(1, 1),
            BackgroundColor3 = "BackgroundColor",
            BackgroundTransparency = 0,
            ClipsDescendants = true,
            GroupTransparency = 1,
            Position = UDim2.new(1, 0, 1, -31),
            Size = UDim2.fromOffset(DeckWidth, 0),
            Visible = false,
            ZIndex = 12201,
            Parent = DeckRoot,
        })
        New("UICorner", { CornerRadius = UDim.new(0, 3), Parent = DeckPopup })
        local DeckPopupScale = New("UIScale", { Scale = 1, Parent = DeckPopup })
        New("UIStroke", {
            Color = "OutlineColor",
            Transparency = 0.24,
            Thickness = 1,
            Parent = DeckPopup,
        })

        New("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(12, 9),
            Size = UDim2.new(1, -62, 0, 18),
            Text = "OPEN WINDOWS",
            TextSize = 12,
            TextTransparency = 0.05,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 12202,
            Parent = DeckPopup,
        })
        local DeckStatus = New("TextLabel", {
            BackgroundTransparency = 1,
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, -12, 0, 9),
            Size = UDim2.fromOffset(58, 18),
            Text = "0 OPEN",
            TextSize = 10,
            TextTransparency = 0.42,
            TextXAlignment = Enum.TextXAlignment.Right,
            ZIndex = 12202,
            Parent = DeckPopup,
        })
        local DeckActions = New("Frame", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(10, 34),
            Size = UDim2.new(1, -20, 0, 24),
            ZIndex = 12202,
            Parent = DeckPopup,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            Padding = UDim.new(0, 6),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = DeckActions,
        })

        local function MakeDeckAction(Text, Order)
            local Button = New("TextButton", {
                AutoButtonColor = false,
                BackgroundColor3 = "MainColor",
                BackgroundTransparency = 0.34,
                LayoutOrder = Order,
                Size = UDim2.new(0.5, -3, 1, 0),
                Text = Text,
                TextSize = 10,
                TextTransparency = 0.12,
                ZIndex = 12203,
                Parent = DeckActions,
            })
            New("UICorner", { CornerRadius = UDim.new(0, 3), Parent = Button })
            New("UIStroke", { Color = "OutlineColor", Transparency = 0.72, Parent = Button })
            Button.MouseEnter:Connect(function()
                TweenService:Create(Button, Library.TweenInfo, { BackgroundTransparency = 0.12 }):Play()
            end)
            Button.MouseLeave:Connect(function()
                TweenService:Create(Button, Library.TweenInfo, { BackgroundTransparency = 0.34 }):Play()
            end)
            return Button
        end

        local CloseAllButton = MakeDeckAction("Close all", 1)
        local ReopenAllButton = MakeDeckAction("Reopen all", 2)

        local DeckList = New("ScrollingFrame", {
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            CanvasPosition = Vector2.zero,
            CanvasSize = UDim2.fromOffset(0, 0),
            Position = UDim2.fromOffset(9, 66),
            ScrollBarImageTransparency = 1,
            ScrollBarThickness = 0,
            Size = UDim2.new(1, -18, 1, -74),
            ZIndex = 12202,
            Parent = DeckPopup,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 4),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = DeckList,
        })
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 4),
            PaddingLeft = UDim.new(0, 1),
            PaddingRight = UDim.new(0, 3),
            PaddingTop = UDim.new(0, 1),
            Parent = DeckList,
        })

        local DeckButton = New("TextButton", {
            AnchorPoint = Vector2.new(1, 1),
            AutoButtonColor = false,
            BackgroundColor3 = "BackgroundColor",
            BackgroundTransparency = 0.04,
            Position = UDim2.fromScale(1, 1),
            Size = UDim2.fromOffset(132, 32),
            Text = "",
            ZIndex = 12205,
            Parent = DeckRoot,
        })
        New("UICorner", { CornerRadius = UDim.new(0, 3), Parent = DeckButton })
        local DeckButtonStroke = New("UIStroke", {
            Color = "OutlineColor",
            Transparency = 0.24,
            Thickness = 1,
            Parent = DeckButton,
        })
        local DeckButtonScale = New("UIScale", { Scale = 1, Parent = DeckButton })

        -- Small connected-node glyph doubles as a subtle drag handle.
        local DeckIcon = Library:GetIcon("app-window") or Library:GetIcon("panels-top-left") or Library:GetIcon("layers")
        if DeckIcon then
            Library:CreateIcon(DeckIcon, {
                ImageColor3 = "AccentColor",
                ImageTransparency = 0.08,
                Position = UDim2.fromOffset(11, 9),
                Size = UDim2.fromOffset(14, 14),
                ZIndex = 12206,
                Parent = DeckButton,
            })
        else
            local DeckMark = New("Frame", {
                BackgroundColor3 = "AccentColor",
                BackgroundTransparency = 0.1,
                Position = UDim2.fromOffset(11, 9),
                Size = UDim2.fromOffset(12, 12),
                ZIndex = 12206,
                Parent = DeckButton,
            })
            New("UICorner", { CornerRadius = UDim.new(0, 2), Parent = DeckMark })
            New("UIStroke", { Color = "FontColor", Transparency = 0.38, Parent = DeckMark })
        end
        local DeckButtonLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(32, 0),
            Size = UDim2.new(1, -61, 1, 0),
            Text = "Windows",
            TextSize = 12,
            TextTransparency = 0.08,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 12206,
            Parent = DeckButton,
        })
        local DeckCountBadge = New("Frame", {
            AnchorPoint = Vector2.new(1, 0.5),
            BackgroundColor3 = "MainColor",
            BackgroundTransparency = 0.08,
            Position = UDim2.new(1, -6, 0.5, 0),
            Size = UDim2.fromOffset(21, 18),
            ZIndex = 12206,
            Parent = DeckButton,
        })
        New("UICorner", { CornerRadius = UDim.new(0, 3), Parent = DeckCountBadge })
        local DeckCountLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Text = "0",
            TextSize = 10,
            TextTransparency = 0.04,
            ZIndex = 12207,
            Parent = DeckCountBadge,
        })

        local DeckOpen = false
        local DeckEligible = false
        local DeckToken = 0
        local DeckRows = {}
        local DeckPressPosition
        local DeckWasDragged = false
        local DeckRootShown = false
        local DeckRootTween
        local DeckRootScaleTween
        local DeckRootVisibilityToken = 0

        local function GetDeckTabs()
            local Ordered = {}
            for Tab in pairs(KnownPanelTabs) do
                if typeof(Tab) == "table" and Tab.QuickIndex and not Tab.Destroyed then
                    table.insert(Ordered, Tab)
                end
            end
            table.sort(Ordered, function(A, B)
                return A.QuickIndex < B.QuickIndex
            end)
            return Ordered
        end

        local function GetDeckTabName(Tab)
            if Tab.ParentTab then
                return tostring(Tab.ParentTab.Name) .. " / " .. tostring(Tab.Name)
            end
            return tostring(Tab.QuickName or Tab.Name or "Tab")
        end

        local function GetDeckPreviewSections(Tab)
            local Source = Tab
            if Tab.HasSubTabs and Tab.ActiveSubTab then
                Source = Tab.ActiveSubTab
            end

            local Sections = {}
            if Source and typeof(Source.Groupboxes) == "table" then
                for Key, Groupbox in pairs(Source.Groupboxes) do
                    if typeof(Groupbox) == "table" and not Groupbox.Destroyed then
                        table.insert(Sections, tostring(Groupbox.Name or Key))
                    end
                end
            end
            table.sort(Sections)
            if #Sections == 0 and Source and typeof(Source.Tabboxes) == "table" then
                for Key, Tabbox in pairs(Source.Tabboxes) do
                    if typeof(Tabbox) == "table" and not Tabbox.Destroyed then
                        table.insert(Sections, tostring(Tabbox.Name or Key or "Tab group"))
                    end
                end
            end
            return Sections
        end

        local function SetDeckOpen(Open)
            Open = Open == true
            if Open and not DeckEligible then
                return
            end
            if DeckOpen == Open and ((Open and DeckPopup.Visible) or (not Open and not DeckPopup.Visible)) then
                return
            end

            DeckOpen = Open
            DeckToken += 1
            local TokenNow = DeckToken

            if Open then
                DeckRoot.Visible = true
                DeckPopup.Visible = true
                DeckPopup.Size = UDim2.fromOffset(DeckWidth, 0)
                DeckPopup.Position = UDim2.new(1, 0, 1, -32)
                DeckPopup.GroupTransparency = 1
                DeckPopupScale.Scale = 0.975
                TweenService:Create(DeckPopup, DeckMotion, {
                    Size = UDim2.fromOffset(DeckWidth, DeckPopupHeight),
                    Position = UDim2.new(1, 0, 1, -31),
                    GroupTransparency = 0,
                }):Play()
                TweenService:Create(DeckPopupScale, DeckMotion, { Scale = 1 }):Play()
                TweenService:Create(DeckButtonStroke, DeckMotion, { Color = Library.Scheme.AccentColor }):Play()
                TweenService:Create(DeckButtonScale, DeckMotion, { Scale = 1.025 }):Play()
            else
                local Tween = TweenService:Create(DeckPopup, DeckFoldMotion, {
                    Size = UDim2.fromOffset(DeckWidth, 0),
                    Position = UDim2.new(1, 0, 1, -32),
                    GroupTransparency = 1,
                })
                TweenService:Create(DeckPopupScale, DeckFoldMotion, { Scale = 0.985 }):Play()
                Tween.Completed:Once(function(PlaybackState)
                    if PlaybackState == Enum.PlaybackState.Completed and DeckToken == TokenNow and not DeckOpen then
                        DeckPopup.Visible = false
                        if not DeckEligible then
                            DeckRoot.Visible = false
                        end
                    end
                end)
                Tween:Play()
                TweenService:Create(DeckButtonStroke, DeckMotion, { Color = Library.Scheme.OutlineColor }):Play()
                TweenService:Create(DeckButtonScale, DeckMotion, { Scale = 1 }):Play()
            end
        end

        local function CreateDeckDiagram(Row, Tab)
            local Diagram = New("Frame", {
                BackgroundColor3 = "BackgroundColor",
                BackgroundTransparency = 0.12,
                ClipsDescendants = true,
                Position = UDim2.fromOffset(8, 38),
                Size = UDim2.fromOffset(152, 20),
                Visible = false,
                ZIndex = 12204,
                Parent = Row,
            })
            New("UICorner", { CornerRadius = UDim.new(0, 3), Parent = Diagram })
            New("UIStroke", { Color = "OutlineColor", Transparency = 0.68, Parent = Diagram })

            local Sections = GetDeckPreviewSections(Tab)
            local NodeCount = math.max(1, math.min(#Sections, 3))
            local RootNode = New("Frame", {
                BackgroundColor3 = "AccentColor",
                BackgroundTransparency = 0.08,
                Position = UDim2.fromOffset(6, 10),
                Size = UDim2.fromOffset(21, 6),
                ZIndex = 12206,
                Parent = Diagram,
            })
            New("UICorner", { CornerRadius = UDim.new(0, 2), Parent = RootNode })
            local Trunk = New("Frame", {
                BackgroundColor3 = "AccentColor",
                BackgroundTransparency = 0.18,
                Position = UDim2.fromOffset(27, 12),
                Size = UDim2.fromOffset(10, 1),
                ZIndex = 12205,
                Parent = Diagram,
            })
            New("Frame", {
                BackgroundColor3 = "AccentColor",
                BackgroundTransparency = 0.18,
                Position = UDim2.fromOffset(37, 7),
                Size = UDim2.fromOffset(1, 11),
                ZIndex = 12205,
                Parent = Diagram,
            })
            New("Frame", {
                BackgroundColor3 = "AccentColor",
                BackgroundTransparency = 0.18,
                Position = UDim2.fromOffset(37, 7),
                Size = UDim2.fromOffset(76, 1),
                ZIndex = 12205,
                Parent = Diagram,
            })

            for Index = 1, NodeCount do
                local X = 43 + (Index - 1) * 34
                New("Frame", {
                    BackgroundColor3 = "AccentColor",
                    BackgroundTransparency = 0.18,
                    Position = UDim2.fromOffset(X + 8, 7),
                    Size = UDim2.fromOffset(1, 5),
                    ZIndex = 12205,
                    Parent = Diagram,
                })
                local Node = New("Frame", {
                    BackgroundColor3 = "MainColor",
                    BackgroundTransparency = 0.02,
                    Position = UDim2.fromOffset(X, 12),
                    Size = UDim2.fromOffset(35, 9),
                    ZIndex = 12206,
                    Parent = Diagram,
                })
                New("UICorner", { CornerRadius = UDim.new(0, 2), Parent = Node })
                New("UIStroke", { Color = "OutlineColor", Transparency = 0.5, Parent = Node })
                New("Frame", {
                    BackgroundColor3 = "FontColor",
                    BackgroundTransparency = 0.42,
                    Position = UDim2.fromOffset(4, 4),
                    Size = UDim2.new(0.6, 0, 0, 1),
                    ZIndex = 12207,
                    Parent = Node,
                })
            end
            return Diagram
        end

        RefreshWindowDeck = function()
            if not DeckRoot or not DeckRoot.Parent then
                return
            end

            for _, Row in ipairs(DeckRows) do
                if Row and Row.Parent then
                    Row:Destroy()
                end
            end
            table.clear(DeckRows)

            local Ordered = GetDeckTabs()
            local OpenCount = 0
            for Tab, Entry in pairs(TabPanels) do
                if Entry and Entry.Frame and Entry.Frame.Parent and not Entry.Closing and not Tab.Destroyed then
                    OpenCount += 1
                end
            end

            DeckEligible = OpenCount >= 3
            DeckCountLabel.Text = tostring(OpenCount)
            DeckStatus.Text = string.format("%d OPEN", OpenCount)
            DeckButton.Visible = DeckEligible

            if DeckEligible and not DeckRootShown then
                DeckRootShown = true
                DeckRootVisibilityToken += 1
                local VisibilityToken = DeckRootVisibilityToken
                if DeckRootTween then
                    DeckRootTween:Cancel()
                end
                if DeckRootScaleTween then
                    DeckRootScaleTween:Cancel()
                end
                if not DeckRoot.Visible then
                    DeckRoot.Visible = true
                    DeckRoot.GroupTransparency = 1
                    DeckRootScale.Scale = 0.95
                end
                DeckRootTween = TweenService:Create(DeckRoot, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                    GroupTransparency = 0,
                })
                DeckRootScaleTween = TweenService:Create(DeckRootScale, TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                    Scale = 1,
                })
                DeckRootTween:Play()
                DeckRootScaleTween:Play()
            elseif not DeckEligible and DeckRootShown then
                DeckRootShown = false
                if DeckOpen or DeckPopup.Visible then
                    SetDeckOpen(false)
                end
                DeckRootVisibilityToken += 1
                local VisibilityToken = DeckRootVisibilityToken
                if DeckRootTween then
                    DeckRootTween:Cancel()
                end
                if DeckRootScaleTween then
                    DeckRootScaleTween:Cancel()
                end
                DeckRootTween = TweenService:Create(DeckRoot, TweenInfo.new(0.16, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {
                    GroupTransparency = 1,
                })
                DeckRootScaleTween = TweenService:Create(DeckRootScale, TweenInfo.new(0.16, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {
                    Scale = 0.97,
                })
                DeckRootTween.Completed:Once(function(PlaybackState)
                    if PlaybackState == Enum.PlaybackState.Completed
                        and DeckRootVisibilityToken == VisibilityToken and not DeckRootShown then
                        DeckRoot.Visible = false
                        DeckRoot.GroupTransparency = 0
                        DeckRootScale.Scale = 1
                    end
                end)
                DeckRootTween:Play()
                DeckRootScaleTween:Play()
            end

            if not DeckEligible then
                return
            end

            for Index, Tab in ipairs(Ordered) do
                local Entry = TabPanels[Tab]
                local IsOpen = Entry ~= nil and Entry.Frame ~= nil and Entry.Frame.Parent ~= nil and not Entry.Closing
                local Row = New("Frame", {
                    BackgroundColor3 = "MainColor",
                    BackgroundTransparency = 0.55,
                    ClipsDescendants = true,
                    LayoutOrder = Index,
                    Size = UDim2.new(1, 0, 0, 32),
                    ZIndex = 12203,
                    Parent = DeckList,
                })
                New("UICorner", { CornerRadius = UDim.new(0, 3), Parent = Row })

                local RowMark = New("Frame", {
                    AnchorPoint = Vector2.new(0, 0.5),
                    BackgroundColor3 = IsOpen and "AccentColor" or "OutlineColor",
                    BackgroundTransparency = IsOpen and 0.04 or 0.16,
                    Position = UDim2.fromOffset(9, 16),
                    Size = UDim2.fromOffset(5, 5),
                    ZIndex = 12204,
                    Parent = Row,
                })
                New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = RowMark })
                New("TextLabel", {
                    BackgroundTransparency = 1,
                    Position = UDim2.fromOffset(21, 0),
                    Size = UDim2.new(1, -94, 0, 32),
                    Text = GetDeckTabName(Tab),
                    TextSize = 11,
                    TextTransparency = 0.08,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    ZIndex = 12204,
                    Parent = Row,
                })

                local Action = New("TextButton", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    AutoButtonColor = false,
                    BackgroundColor3 = "BackgroundColor",
                    BackgroundTransparency = 0.22,
                    Position = UDim2.new(1, -7, 0, 16),
                    Size = UDim2.fromOffset(58, 20),
                    Text = IsOpen and "Close" or "Open",
                    TextSize = 10,
                    TextTransparency = 0.08,
                    ZIndex = 12205,
                    Parent = Row,
                })
                New("UICorner", { CornerRadius = UDim.new(0, 3), Parent = Action })
                local Diagram = CreateDeckDiagram(Row, Tab)

                Row.MouseEnter:Connect(function()
                    TweenService:Create(Row, DeckMotion, {
                        BackgroundTransparency = 0.28,
                        Size = UDim2.new(1, 0, 0, 60),
                    }):Play()
                    Diagram.Visible = true
                    Diagram.Size = UDim2.fromOffset(152, 0)
                    TweenService:Create(Diagram, DeckMotion, {
                        Size = UDim2.fromOffset(152, 20),
                    }):Play()
                end)
                Row.MouseLeave:Connect(function()
                    TweenService:Create(Row, DeckMotion, {
                        BackgroundTransparency = 0.55,
                        Size = UDim2.new(1, 0, 0, 32),
                    }):Play()
                    TweenService:Create(Diagram, DeckFoldMotion, {
                        Size = UDim2.fromOffset(152, 0),
                    }):Play()
                    task.delay(0.24, function()
                        if Diagram and Diagram.Parent and Row.Parent and Row.AbsoluteSize.Y <= 32 then
                            Diagram.Visible = false
                        end
                    end)
                end)
                Action.MouseEnter:Connect(function()
                    TweenService:Create(Action, Library.TweenInfo, { BackgroundTransparency = 0.06 }):Play()
                end)
                Action.MouseLeave:Connect(function()
                    TweenService:Create(Action, Library.TweenInfo, { BackgroundTransparency = 0.22 }):Play()
                end)
                Action.Activated:Connect(function()
                    if Tab.Destroyed then
                        return
                    end
                    local Current = TabPanels[Tab]
                    if Current and Current.Close and not Current.Closing then
                        Current.Close()
                    else
                        OpenTabPanel(Tab)
                    end
                    task.defer(RefreshWindowDeck)
                end)

                Row.InputBegan:Connect(function(Input)
                    if not IsClickInput(Input) or Library:MouseIsOverFrame(Action, Input.Position) then
                        return
                    end
                    local Current = TabPanels[Tab]
                    if Current and Current.Focus then
                        Current.Focus()
                    else
                        OpenTabPanel(Tab)
                    end
                end)

                table.insert(DeckRows, Row)
            end
        end

        Library.RefreshWindowDeck = RefreshWindowDeck
        Library.OpenFloatingTab = OpenTabPanel
        Library.CloseAllFloatingTabs = function()
            local OpenEntries = {}
            for _, Entry in pairs(TabPanels) do
                if Entry and Entry.Close and not Entry.Closing then
                    table.insert(OpenEntries, Entry)
                end
            end
            for _, Entry in ipairs(OpenEntries) do
                Entry.Close()
            end
            task.defer(RefreshWindowDeck)
        end
        Library.ReopenAllFloatingTabs = function()
            local Reopen = {}
            for Tab in pairs(KnownPanelTabs) do
                if Tab and not Tab.Destroyed then
                    table.insert(Reopen, Tab)
                end
            end
            table.sort(Reopen, function(A, B)
                return (A.QuickIndex or 0) < (B.QuickIndex or 0)
            end)
            for _, Tab in ipairs(Reopen) do
                local Entry = TabPanels[Tab]
                if not Entry or Entry.Closing then
                    OpenTabPanel(Tab)
                end
            end
            task.defer(RefreshWindowDeck)
        end

        CloseAllButton.Activated:Connect(function()
            Library.CloseAllFloatingTabs()
        end)
        ReopenAllButton.Activated:Connect(function()
            Library.ReopenAllFloatingTabs()
        end)

        local function ScheduleDeckClose()
            DeckToken += 1
            local MyToken = DeckToken
            task.delay(0.32, function()
                if DeckToken ~= MyToken then
                    return
                end
                local MousePosition = UserInputService:GetMouseLocation()
                local OverDeck = DeckRoot.Visible and Library:MouseIsOverFrame(DeckRoot, MousePosition)
                if not OverDeck then
                    SetDeckOpen(false)
                end
            end)
        end

        DeckButton.MouseEnter:Connect(function()
            if Library.IsMobile then
                return
            end
            DeckToken += 1
            SetDeckOpen(true)
            TweenService:Create(DeckButtonScale, DeckMotion, { Scale = 1.035 }):Play()
            TweenService:Create(DeckButtonStroke, DeckMotion, { Transparency = 0.04 }):Play()
        end)
        DeckButton.MouseLeave:Connect(function()
            if Library.IsMobile then
                return
            end
            ScheduleDeckClose()
            TweenService:Create(DeckButtonScale, DeckMotion, { Scale = 1.015 }):Play()
            TweenService:Create(DeckButtonStroke, DeckMotion, { Transparency = 0.24 }):Play()
        end)
        DeckPopup.MouseEnter:Connect(function()
            if Library.IsMobile then
                return
            end
            DeckToken += 1
        end)
        DeckPopup.MouseLeave:Connect(function()
            if Library.IsMobile then
                return
            end
            ScheduleDeckClose()
        end)

        DeckButton.InputBegan:Connect(function(Input: InputObject)
            if IsClickInput(Input) then
                DeckPressPosition = Input.Position
                DeckWasDragged = false
            end
        end)
        Library:GiveSignal(UserInputService.InputChanged:Connect(function(Input: InputObject)
            if DeckPressPosition and IsHoverInput(Input)
                and (Input.Position - DeckPressPosition).Magnitude > 9 then
                DeckWasDragged = true
            end
        end))
        Library:MakeDraggable(DeckRoot, DeckButton, true)
        DeckButton.Activated:Connect(function()
            if DeckWasDragged then
                DeckWasDragged = false
                DeckPressPosition = nil
                return
            end
            DeckPressPosition = nil
            if Library.IsMobile then
                SetDeckOpen(not DeckOpen)
            else
                SetDeckOpen(true)
            end
        end)

        RefreshWindowDeck()
    end

    if MobileReopenButton then
        local ShouldShowRestore = WindowInfo.ShowMobileReopenButton ~= false and not Library.Toggled
        if AnimateReopenButton then
            AnimateReopenButton(ShouldShowRestore)
        else
            MobileReopenButton.Visible = ShouldShowRestore
        end
    end

    if UpdateOxeMascot then
        UpdateOxeMascot()
    end

    --// Execution \\--
    Library:GiveSignal(SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
        Library:UpdateSearch(SearchBox.Text)
    end))

    Library:GiveSignal(UserInputService.InputBegan:Connect(function(Input: InputObject)
        if Library.Unloaded then
            return
        end

        if Input.KeyCode == Enum.KeyCode.Escape then
            -- Releasing focus from a text input takes priority and never toggles the window --
            local FocusedBox = UserInputService:GetFocusedTextBox()
            if FocusedBox then
                FocusedBox:ReleaseFocus()
                return
            end

            -- Dismiss the topmost dialog before closing any open menu --
            if Library.ActiveDialog and Library.ActiveDialog.OutsideClickDismiss ~= false then
                Library.ActiveDialog:Dismiss()
                return
            end

            if CurrentMenu then
                CurrentMenu:Close()
                return
            end

            return
        end

        if UserInputService:GetFocusedTextBox() then
            return
        end

        if Input.KeyCode == Library.ToggleKeybind then
            Library:Toggle()
        end
    end))

    Library:GiveSignal(UserInputService.WindowFocused:Connect(function()
        Library.IsRobloxFocused = true
    end))
    Library:GiveSignal(UserInputService.WindowFocusReleased:Connect(function()
        Library.IsRobloxFocused = false
    end))

    Window.MainFrame = MainFrame
    Library.Window = Window

    return Window
end

local function GetWindowStatePath(ProfileName: string?): string
    local SafeName = tostring(ProfileName or "default")
    SafeName = SafeName:gsub("[^%w_%-]", "_"):sub(1, 48)
    if SafeName == "" then
        SafeName = "default"
    end
    return "Oxe/window_states/" .. SafeName .. ".json"
end

local function EnsureWindowStateFolder(): (boolean, string?)
    if typeof(isfolder) ~= "function" or typeof(makefolder) ~= "function" then
        return false, "executor folder functions are unavailable"
    end

    local Success, ErrorMessage = pcall(function()
        if not isfolder("Oxe") then
            makefolder("Oxe")
        end
        if not isfolder("Oxe/window_states") then
            makefolder("Oxe/window_states")
        end
    end)

    return Success, ErrorMessage
end

local function IsFiniteNumber(Value: any): boolean
    return typeof(Value) == "number" and Value == Value and math.abs(Value) < 1000000
end

function Library:SaveWindowState(ProfileName: string?, WindowObject)
    WindowObject = WindowObject or Library.Window
    if not WindowObject or not WindowObject.MainFrame then
        return false, "window is unavailable"
    end
    if typeof(writefile) ~= "function" then
        return false, "writefile is unavailable"
    end

    local FolderReady, FolderError = EnsureWindowStateFolder()
    if not FolderReady then
        return false, FolderError or "could not create the Oxe state folder"
    end

    local Position = WindowObject.MainFrame.Position
    local Size = WindowObject.MainFrame.Size
    local State = {
        Version = 1,
        Position = {
            XScale = Position.X.Scale,
            XOffset = Position.X.Offset,
            YScale = Position.Y.Scale,
            YOffset = Position.Y.Offset,
        },
        Size = {
            XScale = Size.X.Scale,
            XOffset = Size.X.Offset,
            YScale = Size.Y.Scale,
            YOffset = Size.Y.Offset,
        },
        SidebarWidth = WindowObject:GetSidebarWidth(),
        SidebarCompacted = WindowObject:IsSidebarCompacted(),
    }

    local Encoded, Json = pcall(function()
        return HttpService:JSONEncode(State)
    end)
    if not Encoded then
        return false, Json
    end

    local Written, WriteError = pcall(writefile, GetWindowStatePath(ProfileName), Json)
    return Written, WriteError
end

function Library:LoadWindowState(ProfileName: string?, WindowObject)
    WindowObject = WindowObject or Library.Window
    if not WindowObject or not WindowObject.MainFrame then
        return false, "window is unavailable"
    end
    if typeof(isfile) ~= "function" or typeof(readfile) ~= "function" then
        return false, "executor file functions are unavailable"
    end

    local Path = GetWindowStatePath(ProfileName)
    local Exists, FileExists = pcall(isfile, Path)
    if not Exists or not FileExists then
        return false, "saved layout was not found"
    end

    local Read, Contents = pcall(readfile, Path)
    if not Read then
        return false, Contents
    end

    local Decoded, State = pcall(function()
        return HttpService:JSONDecode(Contents)
    end)
    if not Decoded or typeof(State) ~= "table" or State.Version ~= 1 then
        return false, "saved layout is invalid or uses an unsupported version"
    end

    local Position = State.Position
    local Size = State.Size
    if typeof(Position) ~= "table" or typeof(Size) ~= "table" then
        return false, "saved layout is missing position or size data"
    end

    if not (
        IsFiniteNumber(Position.XScale)
        and IsFiniteNumber(Position.XOffset)
        and IsFiniteNumber(Position.YScale)
        and IsFiniteNumber(Position.YOffset)
        and IsFiniteNumber(Size.XScale)
        and IsFiniteNumber(Size.XOffset)
        and IsFiniteNumber(Size.YScale)
        and IsFiniteNumber(Size.YOffset)
    ) then
        return false, "saved layout contains invalid coordinates"
    end

    local Applied, ApplyError = WindowObject:SetSize(UDim2.new(
        Size.XScale, Size.XOffset, Size.YScale, Size.YOffset
    ))
    if not Applied then
        return false, ApplyError
    end

    Applied, ApplyError = WindowObject:SetPosition(UDim2.new(
        Position.XScale, Position.XOffset, Position.YScale, Position.YOffset
    ))
    if not Applied then
        return false, ApplyError
    end

    if IsFiniteNumber(State.SidebarWidth) then
        WindowObject:SetSidebarWidth(State.SidebarWidth)
    end
    if typeof(State.SidebarCompacted) == "boolean" then
        WindowObject:SetCompact(State.SidebarCompacted)
    end

    return true
end

function Library:GetDiagnostics()
    local ActiveSignals = 0
    for _, Connection in Library.Signals do
        if Connection and Connection.Connected then
            ActiveSignals += 1
        end
    end

    return {
        Name = Library.Name,
        Version = Library.Version,
        Unloaded = Library.Unloaded,
        ScreenGuiAlive = Library.ScreenGui ~= nil and Library.ScreenGui.Parent ~= nil,
        TabCount = #Library.Tabs,
        OptionCount = GetTableSize(Options),
        ToggleCount = GetTableSize(Toggles),
        ButtonCount = GetTableSize(Buttons),
        LabelCount = GetTableSize(Labels),
        ActiveSignalCount = ActiveSignals,
        NotificationCount = GetTableSize(Library.Notifications),
    }
end

function Library:CreateLoading(LoadingInfo)
    if Library.ActiveLoading then
        warn("Loading GUI already exists, you cannot create multiple Loading GUIs.")
        return Library.ActiveLoading
    end

    LoadingInfo = Library:Validate(LoadingInfo, Templates.Loading)

    local Loading = {
        CurrentStep = LoadingInfo.CurrentStep,
        TotalSteps = LoadingInfo.TotalSteps,

        ShowSidebar = LoadingInfo.ShowSidebar,
        AutoResizeHeight = LoadingInfo.AutoResizeHeight,
        AlwaysOnTop = LoadingInfo.AlwaysOnTop,

        IsError = false,
        Destroyed = false,

        WindowWidth = LoadingInfo.WindowWidth,
        WindowHeight = LoadingInfo.WindowHeight,
        BaseWindowHeight = LoadingInfo.WindowHeight,
        WindowErrorHeight = LoadingInfo.WindowHeight,

        ContentWidth = LoadingInfo.ContentWidth,
        SidebarWidth = LoadingInfo.SidebarWidth,
    }

    --// ScreenGui \\--
    local ScreenGui = New("ScreenGui", {
        Name = "OxeLoading",
        DisplayOrder = 999,
        ResetOnSpawn = false
    })
    ParentUI(ScreenGui)
    Loading.ScreenGui = ScreenGui
    SetAlwaysOnTop(ScreenGui, LoadingInfo.AlwaysOnTop)

    ScreenGui.DescendantRemoving:Connect(function(Instance)
        task.defer(function()
            if Instance.Parent and Instance:IsDescendantOf(ScreenGui) then
                return
            end

            Library:RemoveFromRegistry(Instance)
        end)
    end)

    --// Main Frame \\--
    local MainFrame = New("TextButton", {
        Name = "Main",
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = function()
            return Library:GetBetterColor(Library.Scheme.BackgroundColor, -1)
        end,
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(Loading.ShowSidebar and (Loading.ContentWidth + Loading.SidebarWidth) or Loading.WindowWidth, Loading.WindowHeight),
        ClipsDescendants = true,
        Text = "",
        AutoButtonColor = false,
        Parent = ScreenGui,
    })
    Library:AddOutline(MainFrame)
    table.insert(Library.Corners, New("UICorner", { CornerRadius = UDim.new(0, Library.CornerRadius), Parent = MainFrame }))

    local MainScale = New("UIScale", {
        Scale = Library.IsMobile and 0.8 or 1,
        Parent = MainFrame
    })
    table.insert(Library.Scales, MainScale)
    Library.ScalesOffset[MainScale] = Library.IsMobile and 0.2 or 0

    --// Layout Containers \\--
    local Container = New("Frame", {
        Name = "Content",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.new(0, Loading.ContentWidth, 1, 0),
        Parent = MainFrame,
    })

    local SideBar = New("Frame", {
        Name = "SideBar",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(Loading.ContentWidth, 0),
        Size = UDim2.new(0, Loading.ShowSidebar and Loading.SidebarWidth or 0, 1, 0),
        ClipsDescendants = true,
        Visible = Loading.ShowSidebar,
        Parent = MainFrame,
    })
    local SidebarCorner = New("UICorner", { CornerRadius = UDim.new(0, Library.CornerRadius), Parent = SideBar })
    table.insert(Library.Corners, SidebarCorner)

    Library:AddOutline(SideBar)

    local SidebarDivider = New("Frame", {
        BackgroundColor3 = "OutlineColor",
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.new(0, 1, 1, 0),
        Visible = Loading.ShowSidebar,
        Parent = SideBar,
    })

    --// Top Bar \\--
    local TopBar = New("Frame", {
        Name = "TopBar",
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 48),
        ZIndex = 2,
        Parent = Container,
    })
    Library:MakeDraggable(MainFrame, TopBar, true, true)

    local TitleHolder = New("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 1, 0),
        Parent = TopBar,
    })
    New("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Left,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 6),
        Parent = TitleHolder,
    })
    New("UIPadding", {
        PaddingLeft = UDim.new(0, 12),
        Parent = TitleHolder,
    })

    if LoadingInfo.Icon then
        Library:CreateIcon(Library:GetCustomIcon(LoadingInfo.Icon), {
            Size = LoadingInfo.IconSize,
            Parent = TitleHolder,
        })
    else
        New("TextLabel", {
            BackgroundTransparency = 1,
            Size = LoadingInfo.IconSize,
            Text = LoadingInfo.Title:sub(1, 1),
            TextScaled = true,
            Visible = false,
            Parent = TitleHolder,
        })
    end

    local LoadingIconWidth = LoadingInfo.Icon and (LoadingInfo.IconSize.X.Offset + 6) or 0
    local LoadingMaxWidth = math.max(0, (TitleHolder.AbsoluteSize.X / Library.DPIScale) - LoadingIconWidth - 12)
    local LoadingTitleWidth = math.min(
        Library:GetTextBounds(LoadingInfo.Title, Library.Scheme.Font, 20),
        LoadingMaxWidth
    )
    local _WindowTitle = New("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.new(0, LoadingTitleWidth, 1, 0),
        Text = LoadingInfo.Title,
        TextSize = 20,
        TextTruncate = Enum.TextTruncate.AtEnd,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        Parent = TitleHolder,
    })

    Library:MakeLine(Container, {
        Position = UDim2.fromOffset(0, 48),
        Size = UDim2.new(1, 0, 0, 1),
    })

    --// Loading Content Elements \\--
    local InnerContent = New("Frame", {
        Name = "InnerContent",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 49),
        Size = UDim2.new(1, 0, 1, -49),
        Parent = Container,
    })

    New("UIListLayout", {
        FillDirection = Enum.FillDirection.Vertical,
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 12),
        Parent = InnerContent,
    })

    local IconHolder = New("Frame", {
        Name = "IconHolder",
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(64, 64),
        Parent = InnerContent,
    })

    local LoadingIcon = Library:CreateIcon(Library:GetCustomIcon(LoadingInfo.LoadingIcon), {
        Name = "LoaderIcon",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(1, 1),
        ImageColor3 = LoadingInfo.LoadingIconColor or ((LoadingInfo.LoadingIcon == Templates.Loading.LoadingIcon) and "AccentColor" or "WhiteColor"),
        Parent = IconHolder,
    })

    local RotationTween
    if LoadingInfo.LoadingIconTweenTime > 0 then
        RotationTween = TweenService:Create(
            LoadingIcon,
            TweenInfo.new(LoadingInfo.LoadingIconTweenTime, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1),
            { Rotation = 360 }
        )
        RotationTween:Play()
    end

    local MessageLabel = New("TextLabel", {
        BackgroundTransparency = 1,
        AutomaticSize = Loading.AutoResizeHeight and Enum.AutomaticSize.Y or Enum.AutomaticSize.XY,
        Size = Loading.AutoResizeHeight and UDim2.new(1, -60, 0, 0) or UDim2.fromOffset(0, 0),
        Text = "",
        TextSize = 18,
        TextWrapped = Loading.AutoResizeHeight,
        Parent = InnerContent,
    })

    local DescriptionLabel = New("TextLabel", {
        BackgroundTransparency = 1,
        AutomaticSize = Loading.AutoResizeHeight and Enum.AutomaticSize.Y or Enum.AutomaticSize.XY,
        Size = Loading.AutoResizeHeight and UDim2.new(1, -60, 0, 0) or UDim2.fromOffset(0, 0),
        Text = "",
        TextSize = 14,
        TextTransparency = 0.5,
        TextWrapped = Loading.AutoResizeHeight,
        Parent = InnerContent,
    })

    --// Progress Bar \\--
    local SliderBar = New("Frame", {
        BackgroundColor3 = "MainColor",
        Size = UDim2.new(0.7, 0, 0, 15),
        Parent = InnerContent,
    })
    Library:AddOutline(SliderBar)
    table.insert(Library.Corners, New("UICorner", { CornerRadius = UDim.new(0, Library.CornerRadius / 2), Parent = SliderBar }))

    local SliderFill = New("Frame", {
        BackgroundColor3 = "AccentColor",
        BorderSizePixel = 0,
        Size = UDim2.fromScale(0, 1),
        Parent = SliderBar,
    })
    table.insert(Library.Corners, New("UICorner", { CornerRadius = UDim.new(0, Library.CornerRadius / 2), Parent = SliderFill }))

    local ProgressLabel = New("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        Text = "",
        TextSize = 14,
        ZIndex = 2,
        Parent = SliderBar,
    })
    New("UIStroke", {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
        Color = GetTextStrokeColor,
        LineJoinMode = Enum.LineJoinMode.Miter,
        Parent = ProgressLabel,
    })

    --// Sidebar Object \\--
    local SidebarScrolling = New("ScrollingFrame", {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        Size = UDim2.fromScale(1, 1),
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = "OutlineColor",
        Parent = SideBar,
    })
    local SidebarList = New("UIListLayout", {
        Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = SidebarScrolling,
    })
    New("UIPadding", {
        PaddingBottom = UDim.new(0, 12),
        PaddingLeft = UDim.new(0, 12),
        PaddingRight = UDim.new(0, 12),
        PaddingTop = UDim.new(0, 12),
        Parent = SidebarScrolling,
    })

    local SidebarObject = {
        Elements = {},
        DependencyBoxes = {},
        Tabboxes = {},

        BoxHolder = SidebarScrolling,
        Container = SidebarScrolling,

        Resize = function(self)
            SidebarScrolling.CanvasSize = UDim2.fromOffset(0, SidebarList.AbsoluteContentSize.Y + 24)
        end,
        Tab = {
            Elements = {},
            DependencyBoxes = {},
            DependencyGroupboxes = {},
            Tabboxes = {},
        },
    }

    SidebarList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        SidebarObject:Resize()
    end)

    setmetatable(SidebarObject, BaseGroupbox)
    Loading.Sidebar = SidebarObject

    --// Error Frame \\--
    local ErrorFrame = New("Frame", {
        Name = "Error",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 49),
        Size = UDim2.new(1, 0, 1, -49),
        ClipsDescendants = true,
        Visible = false,
        Parent = Container,
    })

    local _ErrorTitle = New("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(15, 15),
        Size = UDim2.new(1, -30, 0, 18),
        Text = "Error",
        TextColor3 = "RedColor",
        TextSize = 18,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = ErrorFrame,
    })

    local ErrorLabel = New("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(15, 39),
        Size = UDim2.new(1, -30, 1, -90),
        Text = "Error Message",
        TextSize = 14,
        TextTransparency = 0.2,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
        Parent = ErrorFrame,
    })

    local ErrorButtonsDivider = New("Frame", {
        BackgroundColor3 = "OutlineColor",
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 1, -48),
        Size = UDim2.new(1, -30, 0, 1),
        Visible = false,
        Parent = ErrorFrame,
    })

    local ErrorButtonsHolder = New("Frame", {
        AnchorPoint = Vector2.new(0.5, 1),
        BackgroundTransparency = 1,
        Position = UDim2.new(0.5, 0, 1, 0),
        Size = UDim2.new(1, 0, 0, 42),
        Visible = false,
        Parent = ErrorFrame,
    })
    New("UIListLayout", {
        Padding = UDim.new(0, 8),
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = ErrorButtonsHolder,
    })
    New("UIPadding", {
        PaddingTop = UDim.new(0, 5),
        PaddingBottom = UDim.new(0, 15),
        PaddingRight = UDim.new(0, 15),
        Parent = ErrorButtonsHolder,
    })

    function Loading:UpdateLayout()
        if Loading.IsError then
            Loading:RecalculateErrorHeight()
        end

        local ShowSidebar = Loading.ShowSidebar
        local FinalWidth = ShowSidebar and (Loading.ContentWidth + Loading.SidebarWidth) or Loading.WindowWidth
        local FinalHeight = Loading.IsError and Loading.WindowErrorHeight or Loading.WindowHeight

        if ShowSidebar then
            SideBar.Visible = true
            SidebarDivider.Visible = true
        end

        TweenService:Create(MainFrame, Library.TweenInfo, { Size = UDim2.fromOffset(FinalWidth, FinalHeight) }):Play()
        TweenService:Create(SideBar, Library.TweenInfo, { Position = UDim2.fromOffset(Loading.ContentWidth, 0), Size = UDim2.new(0, ShowSidebar and Loading.SidebarWidth or 0, 1, 0) }):Play()
        TweenService:Create(Container, Library.TweenInfo, { Size = UDim2.new(0, ShowSidebar and Loading.ContentWidth or Loading.WindowWidth, 1, 0) }):Play()

        if not ShowSidebar then
            task.delay(Library.TweenInfo.Time, function()
                if not Loading.ShowSidebar then
                    SideBar.Visible = false
                    SidebarDivider.Visible = false
                end
            end)
        end
    end

    --// Content Page \\--
    function Loading:RecalculateLoadingHeight()
        if not Loading.AutoResizeHeight then
            return
        end

        local RequiredHeight =
              49 -- TopBar
            + 48 -- Padding
            + InnerContent.UIListLayout.AbsoluteContentSize.Y

        Loading.WindowHeight = math.max(Loading.BaseWindowHeight, RequiredHeight)
    end

    function Loading:SetMessage(Text)
        MessageLabel.Text = Text

        if Loading.AutoResizeHeight then
            Loading:RecalculateLoadingHeight()
            Loading:UpdateLayout()
        end
    end

    function Loading:SetDescription(Text)
        DescriptionLabel.Text = Text

        if Loading.AutoResizeHeight then
            Loading:RecalculateLoadingHeight()
            Loading:UpdateLayout()
        end
    end

    function Loading:SetLoadingIcon(Icon)
        local IconData = Library:GetCustomIcon(Icon)
        assert(IconData, "Image must be a valid Roblox asset or a valid URL or a valid lucide icon.")

        local Replacement = Library:ApplyIcon(LoadingIcon, IconData)
        if Replacement ~= LoadingIcon then
            LoadingIcon = Replacement
            Loading:SetLoadingIconTweenTime(LoadingInfo.LoadingIconTweenTime)
        end
    end

    function Loading:SetLoadingIconTweenTime(TweenTime)
        LoadingInfo.LoadingIconTweenTime = TweenTime

        if RotationTween then
            StopTween(RotationTween, true)
            RotationTween = nil
        end

        if TweenTime > 0 then
            RotationTween = TweenService:Create(
                LoadingIcon,
                TweenInfo.new(TweenTime, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1),
                { Rotation = 360 }
            )
            RotationTween:Play()
        else
            LoadingIcon.Rotation = 0
        end
    end

    function Loading:SetLoadingIconColor(Color)
        SetIconProperties(LoadingIcon, { ImageColor3 = Color })
    end

    function Loading:SetCurrentStep(Step)
        Loading.CurrentStep = math.clamp(Step, 0, Loading.TotalSteps)

        local Progress = Loading.CurrentStep / Loading.TotalSteps
        TweenService:Create(SliderFill, Library.TweenInfo, { Size = UDim2.fromScale(Progress, 1) }):Play()

        ProgressLabel.Text = string.format("%d/%d", Loading.CurrentStep, Loading.TotalSteps)
    end

    function Loading:SetTotalSteps(Steps)
        Loading.TotalSteps = Steps
        Loading:SetCurrentStep(Loading.CurrentStep)
    end

    --// Size \\--
    function Loading:SetWindowHeight(Height)
        Loading.WindowHeight = Height
        Loading:UpdateLayout()
    end

    function Loading:SetWindowWidth(Width)
        Loading.WindowWidth = Width
        Loading:UpdateLayout()
    end

    function Loading:SetContentWidth(Width)
        Loading.ContentWidth = Width
        Loading:UpdateLayout()
    end

    function Loading:SetSidebarWidth(Width)
        Loading.SidebarWidth = Width
        Loading:UpdateLayout()
    end

    --// Sidebar \\--
    function Loading:ShowSidebarPage(Bool)
        Loading.ShowSidebar = Bool
        Loading:UpdateLayout()
    end

    --// Error Page \\--
    function Loading:ShowErrorPage(Enabled)
        Loading.IsError = Enabled
        InnerContent.Visible = not Enabled
        ErrorFrame.Visible = Enabled

        if Loading.ShowSidebar then
            Loading:ShowSidebarPage(not Enabled)
        else
            Loading:UpdateLayout()
        end
    end

    function Loading:RecalculateErrorHeight()
        local TargetWidth = (Loading.ShowSidebar and Loading.ContentWidth or Loading.WindowWidth) - 30
        local _, ErrorY = Library:GetTextBounds(ErrorLabel.Text, Library.Scheme.Font, 14, TargetWidth)

        ErrorLabel.Size = UDim2.new(1, -30, 0, ErrorY)

        local HasButtons = ErrorButtonsHolder.Visible
        local RequiredHeight =
              49                        -- TopBar
            + 15                        -- Padding Top
            + 18                        -- Title Height
            + 6                         -- Padding between Title and Label
            + ErrorY                    -- Label Height
            + 15                        -- Padding between Label and Buttons
            + (HasButtons and 48 or 0)  -- Buttons Area

        Loading.WindowErrorHeight = RequiredHeight -- math.max(Loading.WindowHeight, RequiredHeight)
    end

    function Loading:SetErrorMessage(Text)
        ErrorLabel.Text = Text
        Loading:UpdateLayout()
    end

    function Loading:SetErrorButtons(Buttons)
        assert(typeof(Buttons) == "table", "Buttons must be a table")

        for _, button in ErrorButtonsHolder:GetChildren() do
            if button:IsA("Frame") then
                button:Destroy()
            end
        end

        local HasButtons = GetTableSize(Buttons) > 0
        ErrorButtonsHolder.Visible = HasButtons
        ErrorButtonsDivider.Visible = HasButtons

        for Idx, ButtonInfo in Buttons do
            local ButtonContainer = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.fromOffset(0, 26),
                Parent = ErrorButtonsHolder,
            })

            local BtnColor = "MainColor"
            local BtnOutline = "OutlineColor"
            local Variant = ButtonInfo.Variant or "Primary"

            if Variant == "Primary" then
                BtnColor = "FontColor"
                BtnOutline = "FontColor"
            elseif Variant == "Secondary" then
                BtnColor = "MainColor"
                BtnOutline = "OutlineColor"
            elseif Variant == "Destructive" then
                BtnColor = "DestructiveColor"
                BtnOutline = "DestructiveColor"
            elseif Variant == "Ghost" then
                BtnColor = "BackgroundColor"
                BtnOutline = "BackgroundColor"
            end

            local TextBtn = New("TextButton", {
                BackgroundColor3 = BtnColor,
                BorderColor3 = BtnOutline,
                Size = UDim2.fromOffset(0, 26),
                Text = "",
                AutoButtonColor = false,
                Parent = ButtonContainer,
            })
            Library:AddOutline(TextBtn)
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius),
                    Parent = TextBtn
                })
            )

            New("UIPadding", {
                PaddingLeft = UDim.new(0, 15),
                PaddingRight = UDim.new(0, 15),
                Parent = TextBtn,
            })

            local TextColor = Library.Scheme.FontColor
            if Variant == "Primary" then
                TextColor = Library.Scheme.BackgroundColor
            elseif Variant == "Destructive" then
                TextColor = Color3.new(1, 1, 1)
            end

            local BtnLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Text = ButtonInfo.Title or Idx,
                TextColor3 = TextColor,
                TextSize = 14,
                Parent = TextBtn,
            })

            local LabelX, _ = Library:GetTextBounds(BtnLabel.Text, Library.Scheme.Font, 14, 250)
            ButtonContainer.Size = UDim2.fromOffset(LabelX + 30, 26)
            TextBtn.Size = UDim2.fromOffset(LabelX + 30, 26)

            local ActiveColor = typeof(BtnColor) == "Color3" and BtnColor or Library.Scheme[BtnColor]
            local HoverColor = Variant == "Ghost" and Library.Scheme.MainColor or Library:GetBetterColor(ActiveColor, 10)

            TextBtn.MouseEnter:Connect(function()
                TweenService:Create(TextBtn, Library.TweenInfo, {
                    BackgroundColor3 = HoverColor
                }):Play()
            end)
            TextBtn.MouseLeave:Connect(function()
                TweenService:Create(TextBtn, Library.TweenInfo, {
                    BackgroundColor3 = ActiveColor
                }):Play()
            end)

            TextBtn.Activated:Connect(function()
                if ButtonInfo.Callback then
                    ButtonInfo.Callback(Loading)
                end
            end)
        end

        Loading:UpdateLayout()
    end

    --// Destroy/Continue \\--
    function Loading:Destroy()
        if RotationTween then
            StopTween(RotationTween, true)
            RotationTween = nil
        end

        ScreenGui:Destroy()
        Loading.Destroyed = true
        Library.ActiveLoading = nil

        if Library.Toggle and Library.Toggled == false and Library.Unloaded ~= true then
            Library:Toggle(true)
        end
    end

    Loading.Continue = Loading.Destroy;

    if Library.Toggle and Library.Toggled and Library.Unloaded ~= true then
        Library:Toggle(false)
    end

    Loading:SetCurrentStep(Loading.CurrentStep)

    Library.ActiveLoading = Loading
    return Loading
end

local function OnPlayerChange()
    if Library.Unloaded then
        return
    end

    local PlayerList, ExcludedPlayerList = GetPlayers(), GetPlayers(true)
    for _, Dropdown in Options do
        if Dropdown.Type == "Dropdown" and Dropdown.SpecialType == "Player" then
            Dropdown:SetValues(Dropdown.ExcludeLocalPlayer and ExcludedPlayerList or PlayerList)
        end
    end
end

local function OnTeamChange()
    if Library.Unloaded then
        return
    end

    local TeamList = GetTeams()
    for _, Dropdown in Options do
        if Dropdown.Type == "Dropdown" and Dropdown.SpecialType == "Team" then
            Dropdown:SetValues(TeamList)
        end
    end
end

Library:GiveSignal(Players.PlayerAdded:Connect(OnPlayerChange))
Library:GiveSignal(Players.PlayerRemoving:Connect(OnPlayerChange))

Library:GiveSignal(Teams.ChildAdded:Connect(OnTeamChange))
Library:GiveSignal(Teams.ChildRemoved:Connect(OnTeamChange))

function Library:Unload()
    Library.Unloaded = true

    --// Disconnect connections
    for Index = #Library.Signals, 1, -1 do
        local Connection = table.remove(Library.Signals, Index)

        if Connection and Connection.Connected then
            Connection:Disconnect()
        end
    end

    --// Run Unload Callbacks
    for _ = 1, #Library.UnloadSignals do
        local Callback = table.remove(Library.UnloadSignals, 1)

        if Callback then
            Library:SafeCallback(Callback)
        end
    end

    --// Destroy elements
    for Index = #Library.Tabs, 1, -1 do
        local Tab = table.remove(Library.Tabs, Index)

        if Tab and Tab.Destroy then
            Library:SafeCallback(Tab.Destroy, Tab)
        end
    end

    for Index = #Tooltips, 1, -1 do
        local Tooltip = table.remove(Tooltips, Index)

        if Tooltip and Tooltip.Destroy then
            Library:SafeCallback(Tooltip.Destroy, Tooltip)
        end
    end

    if Library.ActiveLoading then
        Library.ActiveLoading:Destroy()
    end

    if Library.KeybindMenu then
        Library.KeybindMenu:Destroy()
    end

    if Library.StandalonePreviewers then
        for Index = #Library.StandalonePreviewers, 1, -1 do
            local Preview = Library.StandalonePreviewers[Index]
            if Preview and Preview.Destroy then
                pcall(Preview.Destroy, Preview)
            end
        end
        table.clear(Library.StandalonePreviewers)
    end

    if ScreenGui then
        ScreenGui:Destroy()
    end

    --// Clear tables
    table.clear(Library.Registry)

    table.clear(Options)
    table.clear(Toggles)
    table.clear(Buttons)
    table.clear(Labels)
    table.clear(Tooltips)

    table.clear(Library.Tabs)
    table.clear(Library.TabButtons)

    table.clear(Library.Scales)
    table.clear(Library.ScalesOffset)

    table.clear(Library.Corners)
    table.clear(Library.SpecificCorners)
    table.clear(Library.ContextMenus)

    table.clear(Library.Notifications)
    table.clear(ActiveTabTweens)
    table.clear(Library.Dialogues)
    table.clear(Library.DraggableElements)
    table.clear(Library.KeybindToggles)
    table.clear(Library.DependencyBoxes)


    Library.Toggle = function(...) end
    Library.ScreenGui = nil
    Library.Floats = nil
    Library.Overlay = nil
    Library.WindowContainer = nil
    Library.KeybindFrame = nil
    Library.KeybindContainer = nil
    Library.KeybindMenu = nil

    if Environment.Oxe == Library then
        Environment.Oxe = nil
    end
    if Environment.Library == Library then
        Environment.Library = nil
    end
end

Environment.Oxe = Library
Environment.Library = Library
return Library
