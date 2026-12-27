local Corrosion = require("../src/shared/Corrosion")

local job, other = {}, {}
assert(not Corrosion.act(job, "A1"))
Corrosion.init(job)
Corrosion.init(other)
for _, key in { false, 1, {}, "", "A", "A0", "A2", "A4", "B1 ", "C01", "D1", "inspect" } do
	assert(not Corrosion.act(job, key))
end
for _, key in { "B1", "B2", "A1", "B3", "C1", "A2", "C2", "C3", "A3" } do
	assert(not Corrosion.act(job, "inspect"))
	local accepted, finished = Corrosion.act(job, key)
	assert(accepted and finished == false)
	assert(not Corrosion.act(job, key))
end
assert(other.corrosion.B == 0 and not Corrosion.clean(other.corrosion))
assert(Corrosion.clean(job.corrosion))
local accepted, finished = Corrosion.act(job, "inspect")
assert(accepted and finished)
assert(not Corrosion.act(job, "inspect"))
assert(not Corrosion.act(job, "A1"))
print("PASS  Corrosion requires three strokes per contact and a final inspection")
