--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from inner-waits.rivet at -O1. Edit the Rivet file, not this one.
@native local function total(gaps: {any})
	local waited: number = 0

	local function pause(seconds: number)
		task.wait(seconds)
		waited += seconds
	end

	for _, gap: number in gaps do
		pause(gap)
	end

	return waited
end

print("started")
print(total({0.25, 0.5}))
print("done")
return nil
