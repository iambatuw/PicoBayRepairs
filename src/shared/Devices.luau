-- Stable save keys and historical captions are read only for migration.
-- All new labels and finishes come from the workshop's own catalogue below.
local Devices = { order = {}, models = {} }
local byName = {}
local old = {
	{ "iphone15", "Cove S", "Apple", "iPhone 15" },
	{ "xiaomi14", "Reef Mini", "Xiaomi", "14" },
	{ "galaxyS24", "Luma 8", "Samsung", "Galaxy S24" },
	{ "honor90", "Cove Air", "HONOR", "90" },
	{ "iphone13", "Reef Pro", "Apple", "iPhone 13" },
	{ "galaxyA55", "Luma 7", "Samsung", "Galaxy A55 5G" },
	{ "redmi13pro", "Tide X", "Xiaomi", "Redmi Note 13 Pro" },
	{ "honor200", "Cove Plus", "HONOR", "200" },
	{ "iphone17pro", nil, "Apple", "iPhone 17 Pro" },
	{ "galaxyS26ultra", nil, "Samsung", "Galaxy S26 Ultra" },
	{ "xiaomi17ultra", nil, "Xiaomi", "17 Ultra" },
	{ "magic8pro", nil, "HONOR", "Magic8 Pro" },
}

-- Coordinates are in the removable cartridge's plane. The different lens
-- diameters are specified in order for each camera assembly.
local assemblies = {
	diagonal = { points = { { -0.29, -0.45 }, { 0.29, 0.41 } }, flash = { 0.39, -0.49, 0.31 } },
	square = { points = { { -0.36, -0.44 }, { 0.36, -0.44 }, { -0.36, 0.36 } }, flash = { 0.36, 0.36, 0.28 } },
	stack = { points = { { -0.32, -0.62 }, { -0.32, 0 }, { -0.32, 0.62 } }, flash = { 0.26, -0.31, 0.26 } },
	twin = { cluster = "stack", points = { { -0.29, -0.43 }, { -0.29, 0.43 } }, flash = { 0.37, -0.39, 0.28 } },
	rings = { points = { { -0.31, -0.47 }, { 0.11, -0.47 }, { -0.23, 0.47 } }, flash = { 0.19, 0.47, 0.25 } },
	split = { points = { { -0.29, -0.44 }, { -0.29, 0.44 }, { 0.45, -0.25 } }, flash = { 0.45, 0.32, 0.3 } },
	capsule = { points = { { -0.25, -0.46 }, { 0.31, -0.1 }, { -0.22, 0.34 } }, flash = { 0.26, 0.48, 0.26 } },
	plateau = {
		points = { { -0.36, -0.435 }, { -0.36, 0.435 }, { 0.34, 0 } },
		flash = { 0.4, -0.59, 0.25 },
		cover = { x = -0.85, z = -2.79, scale = 1.44, extension = 1.7 },
	},
	spine = {
		points = { { -0.34, -0.61 }, { -0.34, 0 }, { -0.34, 0.61 }, { 0.29, -0.29 } },
		flash = { 0.29, -0.72, 0.23 },
		cover = { x = -0.86, z = -2.38, scale = 1.87 },
	},
	dial = {
		points = { { -0.34, -0.23 }, { 0.3, -0.22 }, { 0, 0.33 } },
		flash = { 0.55, -0.71, 0.22 },
		cover = { x = 0, z = -2.2, scale = 2.39 },
	},
	halo = {
		points = { { -0.275, -0.275 }, { 0.275, -0.275 }, { 0.275, 0.275 } },
		flash = { -0.275, 0.275, 0.34 },
		cover = { x = 0, z = -2.47, scale = 2.13 },
	},
}

-- Back-opening chassis share an upper board cover bonded to the receiver coil.
local rearClusters = { square = true, stack = true, rings = true, spine = true, dial = true, halo = true }
local makers = { "Merroway", "Solnari", "Veylark", "Kestora", "Orynth", "Briselle" }
local function add(key, layout, name, color, rim, radius, cutout, camera, sizes, raisedKeys)
	local brand = makers[layout]
	local assembly = assemblies[camera]
	local cluster = assembly.cluster or camera
	local rear = rearClusters[cluster] == true
	local lenses = {}
	for i, point in assembly.points do
		lenses[i] = { point[1], point[2], sizes[i] }
	end
	local legacy = old[#Devices.order + 1]
	if legacy then
		key = legacy[1]
	end
	local device = {
		key = key,
		rear = rear,
		fasteners = if rear then 5 else 3,
		layout = layout,
		brand = brand,
		name = name,
		title = brand .. " " .. name,
		color = color,
		rim = rim,
		radius = radius,
		cutout = cutout,
		raisedKeys = raisedKeys,
		cluster = cluster,
		lenses = lenses,
		flash = assembly.flash,
		cover = assembly.cover,
	}
	Devices.models[key] = device
	table.insert(Devices.order, key)
	byName[name] = device
	byName[device.title] = device
	if legacy then
		if legacy[2] then
			byName[legacy[2]] = device
		end
		byName[legacy[4]] = device
		byName[legacy[3] .. " " .. legacy[4]] = device
	end
end

-- Each run of six introduces a handset from each maker. The first two runs
-- retain the original save keys in slot order, even when a family changes.
add(nil, 1, "Cove S", "FA8261", "FFE1CE", 0.62, "pill", "diagonal", { 0.88, 0.87 })
add(nil, 2, "Ray Mini", "47C6D7", "B1EADB", 0.44, "corner", "square", { 0.66, 0.66, 0.68 })
add(nil, 3, "Kite 8", "7797F8", "C9D9FF", 0.36, "dot", "stack", { 0.57, 0.57, 0.57 })
add(nil, 4, "Vale Air", "F4B4CF", "FFE8B8", 0.56, "drop", "rings", { 0.38, 0.38, 0.5 })
add(nil, 5, "Cairn R", "F6B842", "F7C695", 0.54, "notch", "diagonal", { 0.76, 0.74 })
add(nil, 6, "Fleur 2", "A8A2F0", "E5CAFF", 0.5, "dual", "stack", { 0.5, 0.56, 0.5 }, true)

add(nil, 1, "Cove X", "80CCA4", "D2F0DF", 0.27, "corner", "split", { 0.82, 0.82, 0.49 })
add(nil, 2, "Ray Plus", "EA6C89", "FFE7AF", 0.64, "dot", "square", { 0.7, 0.64, 0.62 })
add(nil, 3, "Kite 9 Pro", "EF914D", "FFC59C", 0.6, "pill", "plateau", { 0.68, 0.68, 0.68 })
add(nil, 4, "Vale Max", "7867AE", "C9BFF8", 0.23, "dual", "spine", { 0.54, 0.56, 0.54, 0.41 }, true)
add(nil, 5, "Cairn XT", "526C63", "C6DFCF", 0.38, "dot", "dial", { 0.51, 0.58, 0.63 })
add(nil, 6, "Fleur 3 Pro", "E7C785", "FFE5AA", 0.57, "pill", "halo", { 0.49, 0.5, 0.54 })

add("coveMini", 1, "Cove Mini", "6BB6F1", "DBF3FF", 0.61, "notch", "twin", { 0.78, 0.66 })
add("raySport", 2, "Ray Sport", "A2CA44", "E9F6A7", 0.32, "corner", "split", { 0.81, 0.69, 0.46 }, true)
add("kite7", 3, "Kite 7", "5F779D", "DCE7FE", 0.37, "drop", "twin", { 0.68, 0.72 })
add("valeS", 4, "Vale S", "D36F56", "FFD4AD", 0.47, "dot", "rings", { 0.39, 0.34, 0.55 })
add("cairnR2", 5, "Cairn R2", "238C93", "86EBE3", 0.49, "notch", "square", { 0.7, 0.62, 0.59 })
add("fleurLite", 6, "Fleur Lite", "F292AB", "FFDCE4", 0.65, "drop", "diagonal", { 0.73, 0.64 })

add("coveStudio", 1, "Cove Studio", "3F647E", "97CEED", 0.5, "pill", "plateau", { 0.74, 0.65, 0.6 })
add("rayZoom", 2, "Ray Zoom", "F9CD51", "FFEB94", 0.4, "dot", "dial", { 0.49, 0.63, 0.56 })
add("kite9", 3, "Kite 9", "61D3B1", "C5F9EA", 0.41, "dot", "stack", { 0.56, 0.59, 0.49 })
add("valeDuo", 4, "Vale Duo", "BCC4EF", "F3F0FF", 0.53, "dual", "capsule", { 0.61, 0.49, 0.5 })
add(
	"cairnTrail",
	5,
	"Cairn Trail",
	"89995A",
	"D6E3AE",
	0.25,
	"corner",
	"spine",
	{ 0.51, 0.58, 0.47, 0.39 },
	true
)
add("fleur3", 6, "Fleur 3", "C773CF", "F8D9FC", 0.57, "dual", "rings", { 0.36, 0.4, 0.54 })

add("shoal1", 1, "Shoal 1", "309EBB", "B7E2F8", 0.46, "drop", "twin", { 0.8, 0.73 })
add("flareS", 2, "Flare S", "EC6544", "FFC3A8", 0.34, "corner", "square", { 0.65, 0.53, 0.67 })
add("rook5", 3, "Rook 5", "454C71", "ABB4E4", 0.29, "dot", "split", { 0.79, 0.68, 0.52 })
add("glenMini", 4, "Glen Mini", "FFB783", "FFE4D6", 0.58, "notch", "diagonal", { 0.81, 0.71 })
add("ridgeX", 5, "Ridge X", "BD895F", "F4DEB8", 0.33, "dual", "halo", { 0.54, 0.47, 0.51 }, true)
add("petalS", 6, "Petal S", "CDAAF2", "F4E6FA", 0.63, "drop", "capsule", { 0.58, 0.53, 0.56 })

add("shoal2", 1, "Shoal 2", "8AD8E7", "D8F7FF", 0.49, "dot", "stack", { 0.48, 0.58, 0.56 })
add("flareMax", 2, "Flare Max", "C45973", "FFB0B9", 0.37, "pill", "plateau", { 0.65, 0.71, 0.7 })
add("rook5Pro", 3, "Rook 5 Pro", "9DA8BD", "F6F7FE", 0.2, "dual", "spine", { 0.58, 0.57, 0.5, 0.46 }, true)
add("glenPlus", 4, "Glen Plus", "B5DFB3", "F8F3C6", 0.55, "pill", "halo", { 0.45, 0.53, 0.5 })
add("ridgeXR", 5, "Ridge XR", "496E4C", "BADEAD", 0.28, "corner", "dial", { 0.57, 0.51, 0.59 }, true)
add("petalMax", 6, "Petal Max", "EDB9A5", "FFF0D1", 0.54, "pill", "rings", { 0.4, 0.39, 0.52 })

function Devices.identify(job)
	return (job and (Devices.models[job.device] or byName[job.model])) or Devices.models[Devices.order[1]]
end

return Devices
