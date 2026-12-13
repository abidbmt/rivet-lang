-- The same inputs for the original and the port: each form defines `sha256` and `sha224`, which take a
-- buffer and give a buffer of 32 or 28 bytes. Every line it prints is checked against Python's hashlib by
-- port.py, and against expected.out by tools/test.py.

local function hex(b: buffer): string
	local parts = table.create(buffer.len(b))
	for i = 0, buffer.len(b) - 1 do
		parts[i + 1] = string.format("%02x", buffer.readu8(b, i))
	end
	return table.concat(parts)
end

local function bytes(n: number): buffer
	local b = buffer.create(n)
	for i = 0, n - 1 do
		buffer.writeu8(b, i, (i * 7 + 3) % 256)
	end
	return b
end

for _, text in {
	"",
	"abc",
	"abcdbcdecdefdefgefghfghighijhijkijkljklmklmnlmnomnopnopq",
	"abcdefghbcdefghicdefghijdefghijkefghijklfghijklmghijklmnhijklmnoijklmnopjklmnopqklmnopqrlmnopqrsmnopqrstnopqrstu",
	"The quick brown fox jumps over the lazy dog",
} do
	print(`sha256 "{text}" {hex(sha256(buffer.fromstring(text)))}`)
	print(`sha224 "{text}" {hex(sha224(buffer.fromstring(text)))}`)
end

-- Every length from 0 to 300: each padding edge (55, 56, 63, 64, 119, 120) and up to four full blocks.
for n = 0, 300 do
	print(`sha256 bytes({n}) {hex(sha256(bytes(n)))}`)
end
print(`sha224 bytes(1000) {hex(sha224(bytes(1000)))}`)
print(`sha256 a hundred thousand a {hex(sha256(buffer.fromstring(string.rep("a", 100000))))}`)
