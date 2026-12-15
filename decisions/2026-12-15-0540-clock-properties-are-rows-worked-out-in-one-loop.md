2026-12-15  A property that follows the clock is a row of its line's columns, worked out in one loop a frame
  before:  -- each label made a function of its own, which rivet_show ran every frame
           local _12

           local function _13()
               local _14
               _14 = `{row.name} {clock_since(row.started, 1)}`

               if _14 ~= _12 then
                   _12 = _14
                   _11.Text = _14
               end
           end

           rivet_follow(_11, _13, rivet_shows[3])
  after:   -- where the label is made: its value, set once, and its row
           local _25 = row.name .. " " .. clock_since(row.started, 1)
           _24.Text = _25
           rivet_tick(rivet_ticks[2], _24, _25, row)

           -- once for the line, beside the functions it calls: the loop each frame runs
           table.insert(rivet_tick_runs, @native function()
               local _9 = rivet_ticks[2]
               local _10, _11, _13 = _9[1], _9[2], _9[4]

               for _12 = #_10, 1, -1 do
                   local _14: {any} = _13[_12]
                   local _15 = _14.name .. " " .. clock_since(_14.started, 1)

                   if _15 ~= _11[_12] then
                       _11[_12] = _15
                       _10[_12].Text = _15
                   end
               end
           end)
  why:     the brief from game 22 (PR 133, plan step 12): the clocks job cost 1.12x the hand-written target interpreted and 1.25x native, one closure called through rivet_show per property per frame. Now a line's rows are columns (its Instances, the values set last, the rows' handles, and each name it reads that never changes), so a frame walks arrays as the target does, and the loop, the frame's handler and every function a clock property calls are @native. A row leaves when its Instance or its block goes: the last row takes its place, and that row's handle says where. A property that reads a function's `var`, leaves with return, break or continue, or makes an Instance stays a function of its own; one that follows something else too keeps a function for those changes, which finds its last value through the handle. On bench/targets/clocks (off.out): 1.04x the target interpreted, 1.03x native, by time; by instructions (callgrind) 1.03x and 0.99x, and half of the interpreted rest is Rivet's whole-number checks in `clock`. Checked on a real server by tests/cases/clock-rows and clocktower's 11 tests.
  undo:    easy: `plan_ticks` in luau.rs plans no rows, and every property is a function again
