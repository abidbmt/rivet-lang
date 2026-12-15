2026-12-15  A changed field sets its row where it changes, when one kept list shows that list
  before:  -- items[i].price = price
           (items[i] or rivet_past_end(items, i)).price = price
           local _20 = items[i]

           if rivet_items_price ~= nil then
               rivet_items_price(_20)
           else
               rivet_show(rivet_shows[1], _20, "price")
           end
  after:   -- items[i].price = price
           (items[i] or rivet_past_end(items, i)).price = price

           do
               local item: {any} = items[i]
               local _20 = if rivet_items_rows ~= nil then rivet_items_rows[item] else nil

               if _20 then
                   _20[7] = item.price
                   local _21 = _20[9]

                   if _21 then
                       _21.Text = `{item.price} coins`
                   end
               else
                   rivet_show(rivet_shows[1], item, "price")
               end
           end
  why:     the call of the list's function was a closure, its code and its constants that the frame
           before left cold. Written by hand both ways, in the same 12 Luau execution tasks on Roblox,
           a price was 1.036 of the target with the call and 1.023 without; as the compiler writes it,
           1.040 and 1.024, and 1.018 in the bench of record (bench/targets/screens/step12.out, was
           1.066). Only when one kept list on
           the side follows the set, and every property that reads the field reads only the item and
           plain values (no other name, no call), so the lines mean the same where the change is; any
           other list, or two shown at once, or a label following the whole list, takes the call as
           before. The module is written twice when such a change comes before its list.
  undo:    easy: luau.rs inline_layout, the ShowItem arm and write_module's second pass
