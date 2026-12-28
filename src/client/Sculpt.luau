-- One shared Blender mesh per shape. The ordinary Roblox models remain
-- usable when the experience disables editable assets or the budget is full.
local Assets = game:GetService("AssetService")
local forms = require(script.Parent.CoastalForms)
local Sculpt = {}
local function template(form, leaf)
	local mesh = Assets:CreateEditableMesh()
	if not mesh then
		return
	end
	local points, normals, colors = {}, {}, {}
	for _, rgb in { { 181, 202, 204 }, { 219, 231, 211 }, { 248, 252, 238 }, { 255, 255, 219 } } do
		table.insert(colors, mesh:AddColor(Color3.fromRGB(table.unpack(rgb)), 1))
	end
	for x, y, z in form.points:gmatch("(%-?%d+) (%-?%d+) (%-?%d+)") do
		table.insert(points, mesh:AddVertex(Vector3.new(tonumber(x), tonumber(y), tonumber(z)) * 0.0001))
		table.insert(normals, mesh:AddNormal())
	end
	for a, b, c, shade in form.faces:gmatch("(%d+) (%d+) (%d+) (%d+)") do
		local i, j, k = tonumber(a), tonumber(b), tonumber(c)
		local face = mesh:AddTriangle(points[i], points[j], points[k])
		mesh:SetFaceNormals(face, { normals[i], normals[j], normals[k] })
		if leaf then
			local color = colors[tonumber(shade)]
			mesh:SetFaceColors(face, { color, color, color })
		end
	end
	local part =
		Assets:CreateMeshPartAsync(Content.fromObject(mesh), { CollisionFidelity = Enum.CollisionFidelity.Box })
	part.Anchored = true
	part.CanCollide, part.CanQuery, part.CanTouch = false, false, false
	part.Material = Enum.Material.SmoothPlastic
	return part
end
local function load(form, leaf)
	local success, part = pcall(template, form, leaf)
	if success then
		return part
	end
	return nil
end
local canopy = load(forms.Spray, true)
local face = load(forms.Face, false)
local cloth = load(forms.Cloth, false)
local bark = load(forms.Bark, false)
local lock = load(forms.Lock, false)
local cross = load(forms.Fastener, false)
local blade = load(forms.Slotted, false)
local receiverForm = require(script.Parent.ReceiverWinding)
local receiver = load(receiverForm, false)
local wood = { Bark = true, Branch = true, Fork = true, Twig = true }
local leaves =
	{ ["Needle bed"] = true, Spray = true, ["New growth"] = true, Crown = true, ["Sunlit tips"] = true }
function Sculpt.trees(root)
	if not canopy then
		return
	end
	for _, item in root:GetDescendants() do
		local shape = if leaves[item.Name] then canopy elseif wood[item.Name] then bark else nil
		if shape and item:IsA("BasePart") and item:FindFirstAncestor("Coastal pine") then
			local spray = shape:Clone()
			spray.Name = item.Name
			spray.Color = item.Color
			spray.CastShadow = item.CastShadow
			spray.Size = item.Size
				* (if shape == bark then Vector3.new(1.19, 1.12, 1.12) else Vector3.one * 1.15)
			spray.CFrame = item.CFrame
			spray.Parent = item.Parent
			item:Destroy()
		end
	end
end
local function fit(base, prototype)
	if not prototype then
		return
	end
	local part = prototype:Clone()
	part.Name = base.Name
	part.Size = base.Size
	part.CFrame = base.CFrame
	part.Color = base.Color
	part.Parent = base.Parent
	base:Destroy()
end
function Sculpt.fastener(parent, frame, slotted)
	local fastener = if slotted then blade else cross
	if not fastener then
		return false
	end
	local part = fastener:Clone()
	part.Name = "Screw head"
	part.Material = Enum.Material.Metal
	part.Color = Color3.fromRGB(191, 206, 213)
	part.Size = Vector3.new(0.329, 0.1, 0.329)
	part.CFrame = frame
	part.Parent = parent
	return true
end
function Sculpt.receiver(parent, frame)
	if not receiver then
		return false
	end
	local winding = receiver:Clone()
	winding.Name = "Copper winding"
	winding.Material = Enum.Material.Metal
	winding.Color = Color3.fromRGB(206, 132, 82)
	winding.Size = receiverForm.size
	winding.CFrame = frame * CFrame.new(receiverForm.offset)
	winding.CastShadow = false
	winding.Parent = parent
	return true
end
function Sculpt.lock(base)
	fit(base, lock)
end
function Sculpt.face(head)
	fit(head.Face, face)
end
function Sculpt.clothes(upper, thigh, calf)
	fit(upper.Sleeve, cloth)
	fit(thigh.Pants, cloth)
	fit(calf.Trouser, cloth)
end
return Sculpt
