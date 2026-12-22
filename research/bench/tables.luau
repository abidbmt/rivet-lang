-- Pain 6: every list, queue, heap, set and immutable-table library in the collection, on the jobs a
-- game gives one table. A scoreboard: from 1,000 players, the alive ones' scores, high to low, the
-- top 10 added up; the first player at 990 or more; the players in reverse. A queue: 1,000
-- waiting, then 100 frames of 100 in and 100 out. A heap: 2,000 keys, then 10,000 times the
-- smallest out and a larger one in. A set: 10,000 ids with repeats, then 10,000 lookups. A state:
-- 1,000 players' scores, and 1,000 changes, each giving a new state as a state manager wants. Each
-- library is used as its README uses it, beside the same by hand and in Anvil, and each answer is
-- checked against the one by hand. Then what each list library does with a hole.
-- Built and run by research/bench/tables.sh.

local roblox = not __standin
local TS = require(Packages.rbxts_include.RuntimeLib)
local function rbxts(name, path)
	local package = Packages.node_modules["@rbxts"][name]
	path = path or if package:FindFirstChild("out") then "out" elseif package:FindFirstChild("src") then "src" else nil
	return TS.import(Packages, if path then package[path] else package)
end
local anvil = require(Packages.AnvilTables)

local RUNS = 9

local function median(xs)
	table.sort(xs)
	return xs[(#xs + 1) // 2]
end

-- The middle of RUNS runs, in µs a call; a wait between runs on Roblox, untimed.
local function timed(reps, fn)
	local times = {}
	for r = 1, RUNS do
		local t = os.clock()
		for _ = 1, reps do
			fn()
		end
		times[r] = (os.clock() - t) / reps * 1e6
		if roblox then
			task.wait()
		end
	end
	return median(times)
end

local function line(job, name, us, answer, expected, note)
	local ok = answer == expected
	print(
		`{job} | {name} | {if ok then string.format("%.1f µs", us) else "wrong"} | {answer}{if ok then "" else ` (by hand: {expected})`}{if note then ` | {note}` else ""}`
	)
end

local guard -- checks that a form left its input as it was
local function run(job, forms, reps, expected)
	for _, f in forms do
		local ok, setup = pcall(f.setup)
		if not ok then
			print(`{job} | {f.name} | does not start: {string.gsub(tostring(setup), "\n.*", "")}`)
			continue
		end
		local fine, answer = pcall(setup)
		if not fine then
			print(`{job} | {f.name} | stops: {string.gsub(tostring(answer), "\n.*", "")}`)
			continue
		end
		local us = if answer == expected then timed(reps, setup) else 0
		line(job, f.name, us, answer, expected, f.note)
		if guard then
			guard(job, f.name)
		end
	end
end

local function add(list, name, setup, note)
	table.insert(list, { name = name, setup = setup, note = note })
end

---------------------------------------------------------------- the scoreboard

local players = {}
for i = 1, 1000 do
	players[i] = { name = `p{i}`, score = (i * 7919) % 1000, alive = i % 3 ~= 0 }
end
local pristine = table.clone(players)
guard = function(job, name)
	for i = 1, 1000 do
		if players[i] ~= pristine[i] then
			print(`{job} | {name} | changed the list it was given; put back`)
			table.clear(players)
			table.move(pristine, 1, 1000, 1, players)
			return
		end
	end
	if #players ~= 1000 then
		print(`{job} | {name} | changed the list it was given; put back`)
		table.clear(players)
		table.move(pristine, 1, 1000, 1, players)
	end
end
local function answer(sum, found, last)
	return `{sum}, {found}, {last}`
end
local byScore = function(a, b)
	return a > b
end

local board = {}
local function byHandBoard()
	local scores = {}
	for _, p in players do
		if p.alive then
			table.insert(scores, p.score)
		end
	end
	table.sort(scores, byScore)
	local sum = 0
	for i = 1, 10 do
		sum += scores[i]
	end
	local found
	for _, p in players do
		if p.score >= 990 then
			found = p.name
			break
		end
	end
	local reversed = table.create(#players)
	for i = #players, 1, -1 do
		table.insert(reversed, players[i])
	end
	return answer(sum, found, reversed[1].name)
end
add(board, "by hand: loops and table.sort", function()
	return byHandBoard
end)

add(board, "Anvil: `for`, `push`, `table.sort`", function()
	return function()
		return answer(anvil.top_sum(players), anvil.first_over(players, 990), anvil.reversed(players)[1].name)
	end
end)

local function siftLike(A, findWhere)
	return function()
		local alive = A.filter(players, function(p)
			return p.alive
		end)
		local scores = A.map(alive, function(p)
			return p.score
		end)
		local top = A.slice(A.sort(scores, byScore), 1, 10)
		local sum = A.reduce(top, function(acc, v)
			return acc + v
		end, 0)
		local i = A[findWhere](players, function(p)
			return p.score >= 990
		end)
		return answer(sum, players[i].name, A.reverse(players)[1].name)
	end
end
add(board, "sift 0.0.11: Array.filter, map, sort, slice, reduce, findWhere, reverse", function()
	return siftLike(rbxts("sift").Array, "findWhere")
end)
add(board, "llama 1.1.1: List.filter, map, sort, slice, reduce, findWhere, reverse", function()
	return siftLike(rbxts("llama").List, "findWhere")
end)

add(board, "Freeze 0.1.4: List.filter, map, sort, take, reduce, find, reverse", function()
	local L = require(Packages.Freeze).List
	return function()
		local scores = L.map(
			L.filter(players, function(p)
				return p.alive
			end),
			function(p)
				return p.score
			end
		)
		local sum = L.reduce(L.take(L.sort(scores, byScore), 10), function(acc, v)
			return acc + v
		end, 0)
		local found = L.find(players, function(p)
			return p.score >= 990
		end)
		return answer(sum, found.name, L.reverse(players)[1].name)
	end
end)

add(board, "phantom 0.7.0: Array.filter, map, slice, reduce, findWhere, reverse; table.sort by hand", function()
	local A = rbxts("phantom").Array
	return function()
		local scores = A.map(
			A.filter(players, function(p)
				return p.alive
			end),
			function(p)
				return p.score
			end
		)
		table.sort(scores, byScore)
		local sum = A.reduce(A.slice(scores, 0, 10), function(acc, v)
			return acc + v
		end, 0)
		local i = A.findWhere(players, function(p)
			return p.score >= 990
		end)
		return answer(sum, players[i + 1].name, A.reverse(table.clone(players))[1].name)
	end
end, "counts from 0, as TypeScript does, and reverses in place")

local function tableUtil(T, hasTruncate)
	return function()
		local scores = T.Map(
			T.Filter(players, function(p)
				return p.alive
			end),
			function(p)
				return p.score
			end
		)
		table.sort(scores, byScore)
		local top
		if hasTruncate then
			top = T.Truncate(scores, 10)
		else
			top = table.move(scores, 1, 10, 1, {})
		end
		local sum = T.Reduce(top, function(acc, v)
			return acc + v
		end, 0)
		local found = T.Find(players, function(p)
			return p.score >= 990
		end)
		return answer(sum, found.name, T.Reverse(players)[1].name)
	end
end
add(board, "TableUtil (RbxUtil): Filter, Map, Truncate, Reduce, Find, Reverse; table.sort by hand", function()
	return tableUtil(require(Packages.TableUtil), true)
end)
add(board, "tableutil 2.0.0 (OverHash): Filter, Map, Reduce, Find, Reverse; sort and first 10 by hand", function()
	return tableUtil(rbxts("tableutil"), false)
end)

add(board, "TableKit: Filter; the rest by hand", function()
	local TableKit = require(Packages.TableKit)
	return function()
		local alive = TableKit.Filter(players, function(p)
			return p.alive
		end)
		local scores = table.create(#alive)
		for i, p in alive do
			scores[i] = p.score
		end
		table.sort(scores, byScore)
		local sum = 0
		for i = 1, 10 do
			sum += scores[i]
		end
		local found
		for _, p in players do
			if p.score >= 990 then
				found = p.name
				break
			end
		end
		local reversed = table.create(#players)
		for i = #players, 1, -1 do
			table.insert(reversed, players[i])
		end
		return answer(sum, found, reversed[1].name)
	end
end)

add(board, "array (R-unic) 0.3.9: Array.new, Filter, Map, Sort, Truncate, Reduce, Find; reverse by hand", function()
	local Array = require(Packages.runic.array)
	return function()
		local list = Array.new("table", players)
		local scores = list:Filter(function(p)
			return p.alive
		end):Map(function(p)
			return p.score
		end, "number")
		local sum = scores:Sort(byScore):Truncate(10):Reduce(function(acc, v)
			return acc + v
		end, 0)
		local found = list:Find(function(p)
			return p.score >= 990
		end)
		local reversed = table.create(#players)
		for i = #players, 1, -1 do
			table.insert(reversed, players[i])
		end
		return answer(sum, found.name, reversed[1].name)
	end
end, "every Array.new checks each item's type")

add(board, "array-utils 1.0.2: slice, reverse; the rest by hand", function()
	local U = rbxts("array-utils")
	return function()
		local scores = {}
		for _, p in players do
			if p.alive then
				table.insert(scores, p.score)
			end
		end
		table.sort(scores, byScore)
		local sum = 0
		for _, v in U.slice(scores, 0, 10) do
			sum += v
		end
		local found
		for _, p in players do
			if p.score >= 990 then
				found = p.name
				break
			end
		end
		return answer(sum, found, U.reverse(players)[1].name)
	end
end)

add(board, "reverse-array 1.0.3: reverseArray; the rest by hand", function()
	local reverseArray = rbxts("reverse-array").reverseArray
	return function()
		local scores = {}
		for _, p in players do
			if p.alive then
				table.insert(scores, p.score)
			end
		end
		table.sort(scores, byScore)
		local sum = 0
		for i = 1, 10 do
			sum += scores[i]
		end
		local found
		for _, p in players do
			if p.score >= 990 then
				found = p.name
				break
			end
		end
		return answer(sum, found, reverseArray(players)[1].name)
	end
end)

add(board, "iter 0.1.4: asMut, filter, map, collectArray, take, fold, find; sort and reverse by hand", function()
	local iter = require(Packages.iter)
	return function()
		local scores = iter.new(players)
			:asMut()
			:filter(function(_, p)
				return p.alive
			end)
			:map(function(_, p)
				return p.score
			end)
			:collectArray()
		table.sort(scores, byScore)
		local sum = iter.new(scores):take(10):fold(0, function(acc, _, v)
			return acc + v
		end)
		local _, found = iter.new(players):find(function(_, p)
			return p.score >= 990
		end)
		local reversed = table.create(#players)
		for i = #players, 1, -1 do
			table.insert(reversed, players[i])
		end
		return answer(sum, found.name, reversed[1].name)
	end
end)

add(board, "lazy-iterator 1.0.5: fromArray, filter, map, sort, take, reduce, find; reverse by hand", function()
	local LazyIterator = rbxts("lazy-iterator").default
	return function()
		local sum = LazyIterator:fromArray(players)
			:filter(function(p)
				return p.alive
			end)
			:map(function(p)
				return p.score
			end)
			:sort(function(a, b)
				return a > b
			end)
			:take(10)
			:reduce(function(acc, v)
				return acc + v
			end)
		local found = LazyIterator:fromArray(players):find(function(p)
			return p.score >= 990
		end)
		local reversed = table.create(#players)
		for i = #players, 1, -1 do
			table.insert(reversed, players[i])
		end
		return answer(sum, found.name, reversed[1].name)
	end
end)

add(board, "rust-classes 0.13.0: Vec, iter, filter, map, take, fold, find, reverse; sort by hand", function()
	local R = rbxts("rust-classes")
	local Vec = R.Vec
	return function()
		local scores = Vec:fromPtr(players)
			:iter()
			:filter(function(p)
				return p.alive
			end)
			:map(function(p)
				return p.score
			end)
			:collect()
		local raw = scores:asPtr()
		table.sort(raw, byScore)
		local sum = Vec:fromPtr(raw):iter():take(10):fold(0, function(acc, v)
			return acc + v
		end)
		local found = Vec:fromPtr(players)
			:iter()
			:find(function(p)
				return p.score >= 990
			end)
			:unwrap()
		local reversed = Vec:fromPtr(table.clone(players))
		reversed:reverse()
		return answer(sum, found.name, reversed:asPtr()[1].name)
	end
end)

add(board, "libopen-sortingby 1.0.0: sortingBy for the sort; the rest by hand", function()
	local sortingBy = rbxts("libopen-sortingby")
	local highFirst = sortingBy(function(s)
		return { -s }
	end)
	return function()
		local scores = {}
		for _, p in players do
			if p.alive then
				table.insert(scores, p.score)
			end
		end
		table.sort(scores, highFirst)
		local sum = 0
		for i = 1, 10 do
			sum += scores[i]
		end
		local found
		for _, p in players do
			if p.score >= 990 then
				found = p.name
				break
			end
		end
		local reversed = table.create(#players)
		for i = #players, 1, -1 do
			table.insert(reversed, players[i])
		end
		return answer(sum, found, reversed[1].name)
	end
end)

run("scoreboard of 1,000", board, 50, byHandBoard())

---------------------------------------------------------------- the queue

local START, FRAMES, PER = 1000, 100, 100
local function queueAnswer(sum)
	return tostring(sum)
end
local queues = {}
local function byHandQueue()
	local q = {}
	local next = 0
	for _ = 1, START do
		next += 1
		table.insert(q, next)
	end
	local sum = 0
	for _ = 1, FRAMES do
		for _ = 1, PER do
			next += 1
			table.insert(q, next)
		end
		for _ = 1, PER do
			sum += table.remove(q, 1)
		end
	end
	return queueAnswer(sum)
end
add(queues, "by hand: table.insert, table.remove(q, 1)", function()
	return byHandQueue
end)
add(queues, "by hand: a list with a head index", function()
	return function()
		local q, head, tail = {}, 1, 0
		local next = 0
		for _ = 1, START do
			next += 1
			tail += 1
			q[tail] = next
		end
		local sum = 0
		for _ = 1, FRAMES do
			for _ = 1, PER do
				next += 1
				tail += 1
				q[tail] = next
			end
			for _ = 1, PER do
				sum += q[head]
				q[head] = nil
				head += 1
			end
		end
		return queueAnswer(sum)
	end
end)
add(queues, "Anvil: `push`, `remove(1)`", function()
	return function()
		return queueAnswer(anvil.queue_run(START, FRAMES, PER))
	end
end)

local function queueWith(make, push, pop)
	return function()
		local q = make()
		local next = 0
		for _ = 1, START do
			next += 1
			push(q, next)
		end
		local sum = 0
		for _ = 1, FRAMES do
			for _ = 1, PER do
				next += 1
				push(q, next)
			end
			for _ = 1, PER do
				sum += pop(q)
			end
		end
		return queueAnswer(sum)
	end
end
add(queues, "stacks-and-queues 1.0.5: Queue, push, pop", function()
	local Queue = rbxts("stacks-and-queues").Queue
	return queueWith(function()
		return Queue.new()
	end, function(q, v)
		q:push(v)
	end, function(q)
		return q:pop()
	end)
end)
add(queues, "linked-lists 1.0.4: DoublyLinkedList, pushToTail, popHeadValue", function()
	local DoublyLinkedList = rbxts("linked-lists").DoublyLinkedList
	return queueWith(function()
		return DoublyLinkedList.new()
	end, function(q, v)
		q:pushToTail(v)
	end, function(q)
		return q:popHeadValue()
	end)
end)
add(queues, "linked-lists 1.0.4: SinglyLinkedList, pushToTail, popHeadValue", function()
	local SinglyLinkedList = rbxts("linked-lists").SinglyLinkedList
	return queueWith(function()
		return SinglyLinkedList.new()
	end, function(q, v)
		q:pushToTail(v)
	end, function(q)
		return q:popHeadValue()
	end)
end)
add(queues, "linked-list 0.1.0 (LastTalon): Push, Shift", function()
	local LinkedList = require(Packages.LinkedList)
	return queueWith(function()
		return LinkedList.new()
	end, function(q, v)
		q:Push(v)
	end, function(q)
		return q:Shift()
	end)
end)
add(queues, "better-queue 0.1.1: enqueue, dequeue", function()
	local Queue = rbxts("better-queue").default or rbxts("better-queue").Queue
	return queueWith(function()
		return Queue.new()
	end, function(q, v)
		q:enqueue(v)
	end, function(q)
		return q:dequeue()
	end)
end)
add(queues, "datastructures 1.0.12 (Xuleos): Queue, Push, Pop", function()
	local Queue = rbxts("datastructures").Queue
	return queueWith(function()
		return Queue.new()
	end, function(q, v)
		q:Push(v)
	end, function(q)
		return q:Pop()
	end)
end)
add(queues, "collections 0.1.0 (PRMS-magnet): Ring of 1,100, Push, Pop", function()
	local Ring = require(Packages.Collections).Ring
	return queueWith(function()
		return Ring.new({ Capacity = START + PER, OnFull = "Error" })
	end, function(q, v)
		q:Push(v)
	end, function(q)
		return q:Pop()
	end)
end, "numbers in a buffer, its default")

run("queue, 10,000 in and out", queues, 3, byHandQueue())

---------------------------------------------------------------- the heap

local HEAP, STEPS = 2000, 10000
local keys, steps = table.create(HEAP), table.create(STEPS)
do
	local seed = 12345
	local function random()
		seed = (seed * 1103515245 + 12345) % 2147483648
		return seed / 2147483648
	end
	for i = 1, HEAP do
		keys[i] = math.floor(random() * 100000)
	end
	for i = 1, STEPS do
		steps[i] = math.floor(random() * 1000) + 1
	end
end
local function heapAnswer(sum)
	return string.format("%.0f", sum)
end

local heaps = {}
local function byHandHeap()
	local h = {}
	local function push(key)
		local i = #h + 1
		h[i] = key
		while i > 1 do
			local parent = i // 2
			if h[parent] <= key then
				break
			end
			h[i] = h[parent]
			i = parent
		end
		h[i] = key
	end
	local function pop()
		local top = h[1]
		local n = #h
		local last = h[n]
		h[n] = nil
		n -= 1
		if n > 0 then
			local i = 1
			while true do
				local c = i * 2
				if c > n then
					break
				end
				if c < n and h[c + 1] < h[c] then
					c += 1
				end
				if last <= h[c] then
					break
				end
				h[i] = h[c]
				i = c
			end
			h[i] = last
		end
		return top
	end
	for _, k in keys do
		push(k)
	end
	local sum = 0
	for _, s in steps do
		local low = pop()
		sum += low
		push(low + s)
	end
	return heapAnswer(sum)
end
add(heaps, "by hand: a binary heap in a list", function()
	return byHandHeap
end)
add(heaps, "Anvil: the same heap, in Anvil", function()
	return function()
		return heapAnswer(anvil.heap_run(keys, steps))
	end
end)

local function heapWith(make, push, pop)
	return function()
		local h = make()
		for _, k in keys do
			push(h, k)
		end
		local sum = 0
		for _, s in steps do
			local low = pop(h)
			sum += low
			push(h, low + s)
		end
		return heapAnswer(sum)
	end
end
add(heaps, "heap 1.0.0 (noahwillcrow): Heap.min, push, pop", function()
	local Heap = rbxts("heap").Heap
	return heapWith(function()
		return Heap.min(function(v)
			return v
		end)
	end, function(h, k)
		h:push(k)
	end, function(h)
		return h:pop()
	end)
end)
add(heaps, "priorityqueue 3.1.0: MinHeapPriorityQueue, enqueue, dequeue", function()
	local M = rbxts("priorityqueue")
	return heapWith(function()
		return M.MinHeapPriorityQueue.new(function(a, b)
			return a - b
		end)
	end, function(h, k)
		h:enqueue(k)
	end, function(h)
		return h:dequeue()
	end)
end)
add(heaps, "minheap 0.1.1: push(key, priority), pop", function()
	local MinHeap = rbxts("minheap").default or rbxts("minheap").MinHeap
	return function()
		local h = MinHeap.new()
		local priority = {}
		local id = 0
		local function push(k)
			id += 1
			priority[id] = k
			h:push(id, k)
		end
		for _, k in keys do
			push(k)
		end
		local sum = 0
		for _, s in steps do
			local low = priority[h:pop()]
			sum += low
			push(low + s)
		end
		return heapAnswer(sum)
	end
end, "a key for each entry, its priority beside it")
add(heaps, "datastructures 1.0.12 (Xuleos): BinaryHeap, Push, Pop", function()
	local package = Packages.node_modules["@rbxts"].datastructures.out
	local BinaryHeap = rbxts("datastructures").BinaryHeap or TS.import(Packages, package.BinaryHeap)
	return heapWith(function()
		return BinaryHeap.new()
	end, function(h, k)
		h:Push(k)
	end, function(h)
		return h:Pop()
	end)
end, if rbxts("datastructures").BinaryHeap then nil else "its types name BinaryHeap but the package leaves it out; reached by its own path")
add(heaps, "datastructures 1.0.12 (Xuleos): MinPriorityQueue, InsertWithPriority, PopElement", function()
	local MinPriorityQueue = rbxts("datastructures").MinPriorityQueue
	return heapWith(function()
		return MinPriorityQueue.new()
	end, function(h, k)
		h:InsertWithPriority(k, k)
	end, function(h)
		return h:PopElement(true)
	end)
end)
add(heaps, "data-structures 1.1.0 (howmanysmall): MinPriorityQueue, insert, popElement", function()
	local MinPriorityQueue = rbxts("data-structures").MinPriorityQueue
	return heapWith(function()
		return MinPriorityQueue.new()
	end, function(h, k)
		h:insert(k, k)
	end, function(h)
		return h:popElement(true)
	end)
end)
add(heaps, "collections 0.1.0 (PRMS-magnet): MinHeap, Push(key, value), Pop", function()
	local MinHeap = require(Packages.Collections).MinHeap
	return heapWith(function()
		return MinHeap.new({})
	end, function(h, k)
		h:Push(k, k)
	end, function(h)
		return (h:Pop())
	end)
end)

run("heap, 10,000 out and in", heaps, 1, byHandHeap())

---------------------------------------------------------------- the set

local values = table.create(10000)
for k = 1, 10000 do
	values[k] = (k * 7919) % 2000 + 1
end
local function setAnswer(hits, count)
	return `{hits} hits, {count} ids`
end
local sets = {}
local function byHandSet()
	local seen = {}
	local count = 0
	for _, v in values do
		if not seen[v] then
			seen[v] = true
			count += 1
		end
	end
	local hits = 0
	for _, v in values do
		if seen[v + 1] then
			hits += 1
		end
	end
	return setAnswer(hits, count)
end
add(sets, "by hand: { [id] = true } and a count", function()
	return byHandSet
end)
add(sets, "Anvil: `Set[int]`, `add`, `has`, `len`", function()
	return function()
		local n = anvil.set_run(values)
		return setAnswer(n - 2000, 2000)
	end
end, "Anvil's answer is hits + ids, split here")
local function immutableSet(S, from, size)
	return function()
		local seen = S[from](values)
		local hits = 0
		for _, v in values do
			if S.has(seen, v + 1) then
				hits += 1
			end
		end
		return setAnswer(hits, size(S, seen))
	end
end
local function countKeys(_, set)
	local n = 0
	for _ in set do
		n += 1
	end
	return n
end
add(sets, "sift 0.0.11: Set.fromArray, has, count", function()
	return immutableSet(rbxts("sift").Set, "fromArray", function(S, set)
		return S.count(set)
	end)
end)
add(sets, "llama 1.1.1: Set.fromList, has; count by hand", function()
	return immutableSet(rbxts("llama").Set, "fromList", countKeys)
end)
add(sets, "phantom 0.7.0: Set.fromArray, has; count by hand", function()
	return immutableSet(rbxts("phantom").Set, "fromArray", countKeys)
end)
add(sets, "distinct-array 1.1.0: create, has, push", function()
	local DistinctArray = rbxts("distinct-array").DistinctArray
	return function()
		local seen = DistinctArray.create()
		for _, v in values do
			if not seen:has(v) then
				seen:push(v)
			end
		end
		local hits = 0
		for _, v in values do
			if seen:has(v + 1) then
				hits += 1
			end
		end
		return setAnswer(hits, seen.size())
	end
end)
add(sets, "collections 0.1.0 (PRMS-magnet): SparseSet, Add, Has, Count", function()
	local SparseSet = require(Packages.Collections).SparseSet
	return function()
		local seen = SparseSet.new()
		for _, v in values do
			seen:Add(v)
		end
		local hits = 0
		for _, v in values do
			if seen:Has(v + 1) then
				hits += 1
			end
		end
		return setAnswer(hits, seen:Count())
	end
end, "whole numbers only")

run("set of 10,000 with repeats", sets, 20, byHandSet())

---------------------------------------------------------------- the state

local COUNT, CHANGES = 1000, 1000
local changes = table.create(CHANGES)
for k = 1, CHANGES do
	changes[k] = (k * 7) % COUNT + 1
end
local function fresh()
	local state = {}
	for id = 1, COUNT do
		state[id] = { score = 0 }
	end
	return state
end
local function stateAnswer(state, first)
	local sum = 0
	for _, s in state do
		sum += s.score
	end
	return `sum {sum}, first state untouched: {first[changes[1]].score == 0}`
end
local inPlace = {}
add(inPlace, "by hand: changed in place", function()
	return function()
		local state = fresh()
		for _, id in changes do
			state[id].score += 1
		end
		local sum = 0
		for _, s in state do
			sum += s.score
		end
		return `sum {sum}`
	end
end)
add(inPlace, "Anvil: a struct in a map, changed in place", function()
	return function()
		return `sum {anvil.state_run(COUNT, changes)}`
	end
end)
local states = {}
local function byHandState()
	local state = fresh()
	local first = state
	for _, id in changes do
		local new = table.clone(state)
		new[id] = { score = state[id].score + 1 }
		state = new
	end
	return stateAnswer(state, first)
end
add(states, "by hand: table.clone and a new entry", function()
	return byHandState
end)
local function viaUpdate(update)
	return function()
		local state = fresh()
		local first = state
		for _, id in changes do
			state = update(state, id)
		end
		return stateAnswer(state, first)
	end
end
add(states, "sift 0.0.11: Dictionary.update", function()
	local D = rbxts("sift").Dictionary
	return viaUpdate(function(state, id)
		return D.update(state, id, function(s)
			return { score = s.score + 1 }
		end)
	end)
end)
add(states, "llama 1.1.1: Dictionary.update", function()
	local D = rbxts("llama").Dictionary
	return viaUpdate(function(state, id)
		return D.update(state, id, function(s)
			return { score = s.score + 1 }
		end)
	end)
end)
add(states, "Freeze 0.1.4: Dictionary.update", function()
	local D = require(Packages.Freeze).Dictionary
	return viaUpdate(function(state, id)
		return D.update(state, id, function(s)
			return { score = s.score + 1 }
		end)
	end)
end)
add(states, "phantom 0.7.0: Map.merge", function()
	local M = rbxts("phantom").Map
	return viaUpdate(function(state, id)
		return M.merge(state, { [id] = { score = state[id].score + 1 } })
	end)
end)
add(states, "remap 0.2.2: Remap.update", function()
	local Remap = rbxts("remap").default or rbxts("remap")
	return viaUpdate(function(state, id)
		return Remap.update(state, id, function(s)
			return { score = s.score + 1 }
		end)
	end)
end)
add(states, "immut 0.4.4: produce", function()
	local produce = rbxts("immut").produce
	return viaUpdate(function(state, id)
		return produce(state, function(draft)
			draft[id].score += 1
		end)
	end)
end)
add(states, "better-immut 0.3.0: produce", function()
	local produce = rbxts("better-immut").produce
	return viaUpdate(function(state, id)
		return produce(state, function(draft)
			draft[id].score += 1
		end)
	end)
end)
local function deepCopied(copy)
	return viaUpdate(function(state, id)
		local new = copy(state)
		new[id].score += 1
		return new
	end)
end
add(states, "deepcopy 0.1.3: deepCopy, then changed", function()
	return deepCopied(rbxts("deepcopy").deepCopy)
end)
add(states, "TableKit: DeepCopy, then changed", function()
	return deepCopied(require(Packages.TableKit).DeepCopy)
end)
add(states, "TableUtil (RbxUtil): Copy(t, true), then changed", function()
	local T = require(Packages.TableUtil)
	return deepCopied(function(t)
		return T.Copy(t, true)
	end)
end)

run("state of 1,000, 1,000 changes in place", inPlace, 20, "sum 1000")
run("state of 1,000, 1,000 changes, each a new state", states, 1, byHandState())

---------------------------------------------------------------- holes

-- What each gives back for a map whose function gives nil for the second of three, and for a
-- filter that keeps all of a list with nothing at 2.
local function show(t)
	if type(t) ~= "table" then
		return tostring(t)
	end
	return `#{#t}: {tostring(t[1])}, {tostring(t[2])}, {tostring(t[3])}`
end
local function holed()
	local t = table.create(3)
	t[1] = "a"
	t[3] = "c"
	return t
end
local function probe(name, map, filter)
	local mapped = if map
		then select(2, pcall(map, { "a", "b", "c" }, function(v)
			return if v == "b" then nil else v
		end))
		else nil
	local filtered = if filter
		then select(2, pcall(filter, holed(), function()
			return true
		end))
		else nil
	print(
		`holes | {name} | map giving nil for "b": {if map then show(mapped) else "none"} | filter of a, nil, c: {if filter
			then show(filtered)
			else "none"}`
	)
end
probe("by hand: a loop with table.insert", function(t, f)
	local out = {}
	for _, v in t do
		table.insert(out, f(v))
	end
	return out
end, function(t, f)
	local out = {}
	for _, v in t do
		if f(v) then
			table.insert(out, v)
		end
	end
	return out
end)
probe("by hand: a loop with out[i]", function(t, f)
	local out = {}
	for i, v in t do
		out[i] = f(v)
	end
	return out
end, function(t, f)
	local out = {}
	for i = 1, #t do
		if f(t[i]) then
			out[#out + 1] = t[i]
		end
	end
	return out
end)
do
	local S = rbxts("sift").Array
	probe("sift", S.map, S.filter)
	local L = rbxts("llama").List
	probe("llama", L.map, L.filter)
	local F = require(Packages.Freeze).List
	probe("Freeze", F.map, F.filter)
	local P = rbxts("phantom").Array
	probe("phantom", P.map, P.filter)
	local T = require(Packages.TableUtil)
	probe("TableUtil (RbxUtil)", T.Map, T.Filter)
	local O = rbxts("tableutil")
	probe("tableutil (OverHash)", O.Map, O.Filter)
	local K = require(Packages.TableKit)
	probe("TableKit", nil, K.Filter)
	local iter = require(Packages.iter)
	probe("iter", function(t, f)
		return iter.new(t)
			:map(function(_, v)
				return f(v)
			end)
			:collectArray()
	end, function(t, f)
		return iter.new(t)
			:filter(function(_, v)
				return f(v)
			end)
			:collectArray()
	end)
	local LazyIterator = rbxts("lazy-iterator").default
	probe("lazy-iterator", function(t, f)
		return LazyIterator:fromArray(t):map(f):collect()
	end, function(t, f)
		return LazyIterator:fromArray(t):filter(f):collect()
	end)
	local Array = require(Packages.runic.array)
	probe("array (R-unic)", function(t, f)
		return Array.new("string", t):Map(f, "string"):ToTable()
	end, function(t, f)
		return Array.new("string", t):Filter(f):ToTable()
	end)
	local Vec = rbxts("rust-classes").Vec
	probe("rust-classes", function(t, f)
		return Vec:fromPtr(t):iter():map(f):collect():asPtr()
	end, function(t, f)
		return Vec:fromPtr(t):iter():filter(f):collect():asPtr()
	end)
end
