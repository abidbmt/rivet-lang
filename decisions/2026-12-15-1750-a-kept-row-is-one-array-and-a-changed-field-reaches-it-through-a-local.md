2026-12-15  A kept row is one array that holds its item's fields, and a changed field reaches its row through a local
  before:  -- each row grows a table key by key, keeps a copy of its item, and a setter per property
           r = { item = table.clone(item), place = place }

           local _7 = Instance.new("TextLabel")

           local function _8(item: {any})
               _7.Text = `{item.price} coins`
           end

           _8(item)
           rivet_field(_4, _8, "price")

           -- items[i].price = price
           (items[i] or rivet_past_end(items, i)).price = price
           rivet_show(rivet_shows[1], items[i], "price")
  after:   -- one array at its size: copy or false, place, what it made, the item's fields, its labels
           r = table.create(9, false)

           local _6 = Instance.new("TextLabel")
           _6.Text = `{item.price} coins`
           _4[9] = _6

           -- one function a field, for the whole list
           rivet_rows(frame, _2, true, {"id", "name", "price"}, 9, {
               price = function(_14, _15)
                   return function(item)
                       local _16 = _14[item]

                       if _16 then
                           _16[7] = item.price
                           local _17 = _16[9]

                           if _17 then
                               _17.Text = `{item.price} coins`
                           end
                       else
                           _15()
                       end
                   end
               end,
           }, rivet_shows[1])

           -- items[i].price = price
           (items[i] or rivet_past_end(items, i)).price = price
           local _20 = items[i]

           if rivet_items_price ~= nil then
               rivet_items_price(_20)
           else
               rivet_show(rivet_shows[1], _20, "price")
           end
  why:     on Roblox a change costs what it reaches that the last frame left cold, so every table between
           the change and the label counts. A row grown key by key cost a shop 5% (one table made at its
           size: even); a copy of the item was one more table a price change wrote; a set's own table,
           read for the field's function, one more. Rivet over hand-written Luau on Roblox, nine
           tasks (bench/targets/screens/step12.out): a price 1.066, was 1.123; a shop 1.045, was
           1.129; a label 1.033, was 1.007; twelve more beside an identical copy of the target (0.99 a
           price): a price 1.048, main 1.105. A struct whose fields can be nil or tables keeps
           its copy in `[1]`, as before; a field read anywhere but a property of an Instance the row makes
           once, outside its loops and beside no name it declares, still runs the whole list.
  undo:    easy: runtime.rs ROWS and FOLLOW, luau.rs row_maker, row_patches, row_fields and fast_show
