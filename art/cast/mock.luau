-- Isolated fake for pose review with Luau CLI, never shipped.
local cv = {}
local Vector3 = {}
local function v3(x,y,z) return setmetatable({X=x or 0,Y=y or 0,Z=z or 0},cv) end
Vector3.new=v3
Vector3.one=v3(1,1,1)
Vector3.xAxis=v3(1,0,0)
Vector3.yAxis=v3(0,1,0)
Vector3.zAxis=v3(0,0,1)
function cv.__mul(a,b)
 if type(a)=='number' then a,b=b,a end
 return v3(a.X*b,a.Y*b,a.Z*b)
end
function cv.__add(a,b) return v3(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end
function cv.__sub(a,b) return v3(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end
function cv.__unm(a) return v3(-a.X,-a.Y,-a.Z) end
function cv:Cross(b) return v3(self.Y*b.Z-self.Z*b.Y,self.Z*b.X-self.X*b.Z,self.X*b.Y-self.Y*b.X) end
function cv:Lerp(b,t) return self+(b-self)*t end
function cv:Dot(b) return self.X*b.X+self.Y*b.Y+self.Z*b.Z end
function cv.__index(a,key)
 if key=='Magnitude' then return math.sqrt(a:Dot(a)) end
 if key=='Unit' then return a*(1/a.Magnitude) end
 return cv[key]
end
local cc={}
local CFrame={}
function CFrame.fromMatrix(p,x,y,z)
 z=z or x:Cross(y).Unit
 local mag = p.Magnitude+x.Magnitude+y.Magnitude+z.Magnitude
 assert(mag<1000, 'Invalid transform')
 return setmetatable({Position=p,x=x,y=y,z=z},cc)
end
function CFrame.new(a,b,c) return CFrame.fromMatrix(if getmetatable(a)==cv then a else v3(a,b,c), Vector3.xAxis,Vector3.yAxis,Vector3.zAxis) end
CFrame.identity=CFrame.new()
function CFrame.Angles(x,y,z)
 local cx,cy,cz,sx,sy,sz=math.cos(x),math.cos(y),math.cos(z),math.sin(x),math.sin(y),math.sin(z)
 return CFrame.fromMatrix(v3(),v3(cy*cz,sx*sy*cz+cx*sz,-cx*sy*cz+sx*sz),v3(-cy*sz,-sx*sy*sz+cx*cz,cx*sy*sz+sx*cz),v3(sy,-sx*cy,cx*cy))
end
function CFrame.lookAt(a,b)
 local z=(a-b).Unit
 local y=if math.abs(z.Y)>.9999 then Vector3.zAxis else Vector3.yAxis
 local x=y:Cross(z).Unit
 return CFrame.fromMatrix(a,x,z:Cross(x),z)
end
local function mul(a,b) return a.x*b.X+a.y*b.Y+a.z*b.Z end
function cc.__mul(a,b)
 if getmetatable(b)==cv then return a.Position+mul(a,b) end
 return CFrame.fromMatrix(a.Position+mul(a,b.Position),mul(a,b.x),mul(a,b.y),mul(a,b.z))
end
local inst={}
local Instance={}
local Enum={Material={SmoothPlastic="plastic"}, MeshType={Sphere="ball"}, PartType={Cylinder="tube",Wedge="wedge"}}
local Color3={fromHex=function(x) assert(x:match("^%x%x%x%x%x%x$"),x) return x end,fromRGB=function(...) return {} end}
function Instance.new(class)
 local t=setmetatable({class=class,Name=class,children={},Transparency=0,Scale=Vector3.one,CFrame=CFrame.identity}, inst)
 return t
end
function inst.__index(a,key)
 if key=='Parent' then return rawget(a,'_parent') end
 for child in a.children do if child.Name==key then return child end end
 return inst[key]
end
function inst:ScaleTo(scale)
 for child in self.children do
  if child.class=="Part" then
   child.Size=child.Size*scale
   local f=child.CFrame
   child.CFrame=CFrame.fromMatrix(f.Position*scale,f.x,f.y,f.z)
  end
 end
end
function inst.__newindex(a,key,b)
 if key=='Parent' then
  local old=rawget(a,'_parent')
  if old then old.children[a]=nil end
  if b then b.children[a]=true end
  rawset(a,'_parent',b)
  return
 end
 rawset(a,key,b)
end
function inst:FindFirstChildOfClass(name)
 for key in self.children do if key.class==name then return key end end
end
function inst:IsA(class) return self.class==class end
function inst:PivotTo(cf) self.CFrame=cf end
function inst:Destroy() self.Parent=nil; self.destroyed=true end
function inst:IsDescendantOf(parent)
 if self.Parent==parent then return true end
 return self.Parent and self.Parent:IsDescendantOf(parent)
end
local game=Instance.new('DataModel')
local pre={}
function pre:Connect(callback)
 local sig={cb=callback}
 self.last=sig
 function sig:Disconnect() self.cb=nil end
 return sig
end
function game:GetService(service)
 if service=="ReplicatedStorage" then return {Shared={Devices="../../src/shared/Devices"}} end
 assert(service=="RunService")
 return {PreRender=pre}
end
local task={defer=function(r,...) return r(...) end}
local script={Parent={Sculpt="Sculpt",NightMarket="NightMarket",Paper="Paper"}}
local loadModule=require
local function require(module)
 if module=="Sculpt" then return nil end
 if module=="NightMarket" or module=="Paper" then return {} end
 return loadModule(module)
end
local function export(o,cf)
 cf=cf*o.CFrame
 if o.class=='Part' and o.Transparency<.99 then
  local sphere=o:FindFirstChildOfClass("SpecialMesh")
  local scale=if sphere then sphere.Scale else Vector3.one
  local function fmt(v) return string.format("%.6f %.6f %.6f",v.X,v.Y,v.Z) end
  assert(o.Size.X>0 and o.Size.Y>0 and o.Size.Z>0)
  print(table.concat({"SHAPE",if sphere then "ball" else o.Shape or "box",o.Color,string.format("%.6f",1-o.Transparency),fmt(v3(o.Size.X*scale.X,o.Size.Y*scale.Y,o.Size.Z*scale.Z)),fmt(cf.Position),fmt(cf.x),fmt(cf.y),fmt(cf.z),o.Name}," "))
 end
 for child in o.children do if child.class~='SpecialMesh' then export(child,cf) end end
end
