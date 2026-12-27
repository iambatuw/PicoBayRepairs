-- The same local lens coordinates drive the bench, handoff and showroom.
-- All measurements are stylized to fit the common removable camera cartridge.
local Devices = { order = {}, models = {} }
local byName = {}

local function add(key, legacy, brand, name, profile)
	profile.key = key
	profile.brand = brand
	profile.name = name
	profile.title = brand .. " " .. name
	Devices.models[key] = profile
	table.insert(Devices.order, key)
	if legacy then
		byName[legacy] = profile
	end
	byName[name] = profile
	byName[profile.title] = profile
end

-- Lenses and flash use { horizontal offset, vertical offset, diameter }.
add("iphone15", "Cove S", "Apple", "iPhone 15", {
	cutout = "pill",
	cluster = "diagonal",
	radius = 0.62,
	rim = "FFE1CE",
	lenses = { { -0.29, -0.45, 0.88 }, { 0.29, 0.41, 0.87 } },
	flash = { 0.39, -0.49, 0.31 },
})
add("xiaomi14", "Reef Mini", "Xiaomi", "14", {
	cutout = "dot",
	cluster = "square",
	radius = 0.44,
	rim = "B1EADB",
	lenses = { { -0.36, -0.44, 0.66 }, { 0.36, -0.44, 0.66 }, { -0.36, 0.36, 0.68 } },
	flash = { 0.36, 0.36, 0.28 },
})
add("galaxyS24", "Luma 8", "Samsung", "Galaxy S24", {
	cutout = "dot",
	cluster = "stack",
	radius = 0.36,
	rim = "C9D9FF",
	lenses = { { -0.32, -0.62, 0.57 }, { -0.32, 0, 0.57 }, { -0.32, 0.62, 0.57 } },
	flash = { 0.26, -0.31, 0.26 },
})
add("honor90", "Cove Air", "HONOR", "90", {
	cutout = "dot",
	cluster = "rings",
	radius = 0.56,
	rim = "FFE8B8",
	lenses = { { -0.31, -0.47, 0.38 }, { 0.11, -0.47, 0.38 }, { -0.23, 0.47, 0.5 } },
	flash = { 0.19, 0.47, 0.25 },
})
add("iphone13", "Reef Pro", "Apple", "iPhone 13", {
	cutout = "notch",
	cluster = "diagonal",
	radius = 0.54,
	rim = "F7C695",
	lenses = { { -0.32, -0.41, 0.76 }, { 0.32, 0.41, 0.76 } },
	flash = { 0.36, -0.43, 0.32 },
})
add("galaxyA55", "Luma 7", "Samsung", "Galaxy A55 5G", {
	cutout = "dot",
	cluster = "stack",
	radius = 0.5,
	rim = "E5CAFF",
	raisedKeys = true,
	lenses = { { -0.28, -0.65, 0.5 }, { -0.28, 0, 0.56 }, { -0.28, 0.65, 0.5 } },
	flash = { 0.34, -0.54, 0.29 },
})
add("redmi13pro", "Tide X", "Xiaomi", "Redmi Note 13 Pro", {
	cutout = "dot",
	cluster = "split",
	radius = 0.27,
	rim = "D2F0DF",
	lenses = { { -0.29, -0.44, 0.82 }, { -0.29, 0.44, 0.82 }, { 0.45, -0.25, 0.49 } },
	flash = { 0.45, 0.32, 0.3 },
})
add("honor200", "Cove Plus", "HONOR", "200", {
	cutout = "dot",
	cluster = "capsule",
	radius = 0.64,
	rim = "FFE7AF",
	lenses = { { -0.25, -0.46, 0.55 }, { 0.31, -0.1, 0.56 }, { -0.22, 0.34, 0.62 } },
	flash = { 0.26, 0.48, 0.26 },
})

add("iphone17pro", nil, "Apple", "iPhone 17 Pro", {
	cutout = "pill",
	cluster = "plateau",
	radius = 0.6,
	rim = "FFC59C",
	lenses = { { -0.36, -0.435, 0.68 }, { -0.36, 0.435, 0.68 }, { 0.34, 0, 0.68 } },
	flash = { 0.4, -0.59, 0.25 },
	cover = { x = -0.85, z = -2.79, scale = 1.44, extension = 1.7 },
})
add("galaxyS26ultra", nil, "Samsung", "Galaxy S26 Ultra", {
	cutout = "dot",
	cluster = "spine",
	radius = 0.23,
	rim = "C9BFF8",
	lenses = { { -0.34, -0.61, 0.54 }, { -0.34, 0, 0.56 }, { -0.34, 0.61, 0.54 }, { 0.29, -0.29, 0.41 } },
	flash = { 0.29, -0.72, 0.23 },
	cover = { x = -0.86, z = -2.38, scale = 1.87 },
})
add("xiaomi17ultra", nil, "Xiaomi", "17 Ultra", {
	cutout = "dot",
	cluster = "dial",
	radius = 0.38,
	rim = "C6DFCF",
	lenses = { { -0.34, -0.23, 0.51 }, { 0.3, -0.22, 0.58 }, { 0, 0.33, 0.63 } },
	flash = { 0.55, -0.71, 0.22 },
	cover = { x = 0, z = -2.2, scale = 2.39 },
})
add("magic8pro", nil, "HONOR", "Magic8 Pro", {
	cutout = "pill",
	cluster = "halo",
	radius = 0.57,
	rim = "FFE5AA",
	lenses = { { -0.275, -0.275, 0.49 }, { 0.275, -0.275, 0.5 }, { 0.275, 0.275, 0.54 } },
	flash = { -0.275, 0.275, 0.34 },
	cover = { x = 0, z = -2.47, scale = 2.13 },
})

function Devices.identify(job)
	return (job and (Devices.models[job.device] or byName[job.model])) or Devices.models[Devices.order[1]]
end

return Devices
