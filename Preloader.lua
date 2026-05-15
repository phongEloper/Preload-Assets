--!strict

-- v1.1

-- Wait until game loaded
if not game:IsLoaded() then
	game.Loaded:Wait()
end

-- [[ Services ]]
local ContentProvider = game:GetService("ContentProvider")

-- [[ Variables ]]
local StartupTime = os.clock()

local AllAssets = {} :: { [Instance | string | number]: any }
local RequireToLoadAssets = {} :: { Instance }
local TotalFailed = {} :: { string }

local NumberOfInstances = 0

-- All intances will be checked
local InstanceOnly = {
	game.Workspace,
	game.ReplicatedStorage,
	game.StarterGui,
	game.SoundService,
	game.StarterPack,
	game.Lighting
}

-- Loadable classes
local ClassOnly = {
	Decal = { "Texture" },
	Texture = { "Texture" },
	ImageLabel = { "Image" },
	ImageButton = { "Image" },
	MeshPart = { "MeshId", "TextureID" },
	SpecialMesh = { "MeshId", "TextureId" },
	Sound = { "SoundId" },
	VideoFrame = { "Video" },
	Animation = { "AnimationId" },
	ParticleEmitter = { "Texture" },
	Trail = { "Texture" },
	Beam = { "Texture" },
	Sky = { "SkyboxBk", "SkyboxDn", "SkyboxFt", "SkyboxLf", "SkyboxRt", "SkyboxUp", "MoonTextureId", "SunTextureId" },
	Shirt = { "ShirtTemplate" },
	Pants = { "PantsTemplate" },
	ShirtGraphic = { "Graphic" },
	Tool = { "TextureId" },
}

-- [[ Functions ]]
function GetAllAssets(container: Instance): ()
	for _, object: Instance in container:GetDescendants() do
		if ClassOnly[object.ClassName] then
			for i, property: string in ClassOnly[object.ClassName] do
				if object[property] ~= "" then
					AllAssets[ object[property] ] = object.Name
				end
			end
			RequireToLoadAssets[ #RequireToLoadAssets + 1 ] = object
			NumberOfInstances += 1
		end
	end
end

function ItemCallback(assetid: string, status: Enum.AssetFetchStatus): ()
	if status == Enum.AssetFetchStatus.Success or status == Enum.AssetFetchStatus.None or status == Enum.AssetFetchStatus.Loading then
		return nil
	end
	if AllAssets[assetid] then
		table.insert(TotalFailed, `{ AllAssets[assetid] } [{assetid}] -> {status.Name}`)
	end
end

-- Check assets
for _, instance in InstanceOnly do
	GetAllAssets(instance)
end

-- Load Assets
ContentProvider:PreloadAsync(RequireToLoadAssets, ItemCallback)

local LoadedCount = NumberOfInstances - #TotalFailed
print(`[Preloader] loaded {LoadedCount}/{NumberOfInstances} ({math.floor(LoadedCount/NumberOfInstances * 100)}%) assets in {os.clock() - StartupTime} ms.`)
if #TotalFailed > 0 then
	warn(`[Preloader] Total {#TotalFailed} asset(s) loaded failed`, TotalFailed)
end

-- Cleanup memory
RequireToLoadAssets = nil
AllAssets = nil
TotalFailed = nil
