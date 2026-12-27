-- A three-by-three lights puzzle drawn on a fictional practice handset.
-- Each tap flips a tile and its neighbors. Repeating the same tap undoes it.
local BugBox = {}

BugBox.strains = {
	{ key = "mite", name = "Pixel Mite", steps = 2, reward = 30, xp = 14, color = "FF7959" },
	{ key = "gull", name = "Glitch Gull", steps = 3, reward = 45, xp = 18, color = "FFCA4D" },
	{ key = "jelly", name = "Jam Jelly", steps = 5, reward = 65, xp = 24, color = "B69AF5" },
}
local masks = {}
function BugBox.lit(board, tile)
	return bit32.btest(board, bit32.lshift(1, tile - 1))
end
for i = 1, 9 do
	local set = 0
	for j = 1, 9 do
		if
			math.abs((i - 1) % 3 - (j - 1) % 3)
				+ math.abs(math.floor((i - 1) / 3) - math.floor((j - 1) / 3))
			<= 1
		then
			set += bit32.lshift(1, j - 1)
		end
	end
	masks[i] = set
end

function BugBox.flip(board, index)
	return bit32.bxor(board, masks[index])
end

function BugBox.start(which, serial, draw)
	local order = { 1, 2, 3, 4, 5, 6, 7, 8, 9 }
	local board, solution = 0, 0
	for _ = 1, BugBox.strains[which].steps do
		local tile = table.remove(order, draw(#order))
		board = BugBox.flip(board, tile)
		solution += bit32.lshift(1, tile - 1)
	end
	return { id = serial, which = which, board = board, solution = solution, turns = 0 }
end

function BugBox.hint(lab)
	for i = 1, 9 do
		if BugBox.lit(lab.solution, i) then
			return i
		end
	end
	return nil
end

function BugBox.press(lab, tile)
	lab.board = BugBox.flip(lab.board, tile)
	lab.solution = bit32.bxor(lab.solution, bit32.lshift(1, tile - 1))
	lab.turns += 1
end

-- The board may change between two presses. Encode its revision in the intent.
function BugBox.code(lab, tile)
	return lab.id .. "/" .. lab.turns .. "/" .. tile
end

return BugBox
