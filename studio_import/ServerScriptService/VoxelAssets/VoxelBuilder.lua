-- Type: ModuleScript
local palette = require(script.Parent.PaletteModule)
local Builder = {}

-- Sparse occupancy, scanned in sorted order for reproducible merges.
function Builder.grid(width, height, depth)
	return {width = width, height = height, depth = depth, cells = {}}
end

local function pack(grid, x, y, z)
	return x + grid.width * (y + grid.height * z)
end

function Builder.box(grid, key, x0, y0, z0, x1, y1, z1)
	assert(key == nil or palette[key], "Unknown swatch: " .. tostring(key))
	assert(x0 >= 0 and y0 >= 0 and z0 >= 0 and x1 < grid.width and y1 < grid.height and z1 < grid.depth,
		"Voxel box outside grid")
	for z = z0, z1 do
		for y = y0, y1 do
			for x = x0, x1 do
				grid.cells[pack(grid, x, y, z)] = key
			end
		end
	end
end

-- Mirror the decorated half before merging, including empty cells along the silhouette.
function Builder.mirrorDepth(grid)
	local stride = grid.width * grid.height
	for z = 0, math.floor(grid.depth / 2) - 1 do
		local opposite = grid.depth - 1 - z
		for index = 0, stride - 1 do
			grid.cells[opposite * stride + index] = grid.cells[z * stride + index]
		end
	end
end

function Builder.merge(grid)
	local starts = {}
	local remaining = table.clone(grid.cells)
	for index in remaining do
		table.insert(starts, index)
	end
	table.sort(starts)

	local function matches(key, x0, y0, z0, x1, y1, z1)
		for z = z0, z1 do
			for y = y0, y1 do
				for x = x0, x1 do
					if remaining[pack(grid, x, y, z)] ~= key then
						return false
					end
				end
			end
		end
		return true
	end

	local merged = {}
	for _, index in starts do
		local key = remaining[index]
		if not key then
			continue
		end
		local x = index % grid.width
		local y = math.floor(index / grid.width) % grid.height
		local z = math.floor(index / (grid.width * grid.height))
		local lastX, lastY, lastZ = x, y, z
		while lastX + 1 < grid.width and matches(key, lastX + 1, y, z, lastX + 1, y, z) do
			lastX += 1
		end
		while lastY + 1 < grid.height and matches(key, x, lastY + 1, z, lastX, lastY + 1, z) do
			lastY += 1
		end
		while lastZ + 1 < grid.depth and matches(key, x, y, lastZ + 1, lastX, lastY, lastZ + 1) do
			lastZ += 1
		end
		for clearZ = z, lastZ do
			for clearY = y, lastY do
				for clearX = x, lastX do
					remaining[pack(grid, clearX, clearY, clearZ)] = nil
				end
			end
		end
		table.insert(merged, {
			key = key,
			min = Vector3.new(x, y, z),
			max = Vector3.new(lastX + 1, lastY + 1, lastZ + 1),
		})
	end
	return merged
end

function Builder.emit(grid, parent, origin, voxel, solid)
	local bounds = Builder.merge(grid)
	for _, box in bounds do
		local swatch = palette[box.key]
		local part = Instance.new("Part")
		part.Name = box.key
		part.Size = (box.max - box.min) * voxel
		part.CFrame = origin * CFrame.new((box.min + box.max) * (voxel / 2))
		part.Anchored = true
		part.CanCollide = solid == true
		part.CanQuery = solid == true
		part.CanTouch = false
		part.CastShadow = solid == true
		part.TopSurface = Enum.SurfaceType.Smooth
		part.BottomSurface = Enum.SurfaceType.Smooth
		part.Color = swatch.color
		part.Material = swatch.material
		part.Transparency = swatch.transparency
		part.Parent = parent
	end
	return #bounds
end

return Builder
