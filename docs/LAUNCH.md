# Studio test build

Open [PicoBayRepairs.rbxlx](../PicoBayRepairs.rbxlx) in Roblox Studio and press **Play**. Each new Studio session starts at home with an empty wallet. The [published Roblox beta](https://www.roblox.com/games/86112771401846) uses its own saved profiles and Roblox checkout.

## Blender models

Play in Studio to inspect the sculpted faces, fabric, bark and foliage. Edit mode uses the original Roblox primitives for the set preview. The procedural geometry is bundled with the place. For a published experience, review Roblox's [EditableMesh requirements](https://create.roblox.com/docs/reference/engine/classes/EditableMesh) before opting into mesh access. With access disabled or a full mesh budget, the simpler models remain visible. No experience settings were changed for this build.

## Optional passes

| Live pass | Base price | Player gets |
| --- | ---: | --- |
| [2x Customers](https://www.roblox.com/game-pass/2134335072/2x-Customers) | 99 Robux | Half the customer travel time and the option to post a new listing when a receipt closes |
| [VIP](https://www.roblox.com/game-pass/2134311308/VIP) | 149 Robux | A separate $25 workshop tip on every paid customer repair |

Studio previews both benefits without a purchase. In the live game, open **Perks** to see the current price Roblox returns for the account. Warranty jobs and ferry sales do not pay a VIP tip.

### Cosmetic mats

| Pass | Icon for Creator Dashboard | Player gets |
| --- | --- | --- |
| Sunset studio | [<img alt="Sunset studio" src="../art/passes/sunset.png" width="96">](../art/passes/sunset.png) | A plum work mat with peach and gold trim |
| Deep sea studio | [<img alt="Deep sea studio" src="../art/passes/deepsea.png" width="96">](../art/passes/deepsea.png) | A dark blue mat with turquoise trim |

Open **Themes** and choose **Try free** in Studio to preview the colors. No pass changes job income, repair timing, XP, pets or access to the shop.

1. Publish the intended experience under the owner's Roblox account when it is ready. Follow the [Roblox guide to passes](https://create.roblox.com/docs/production/monetization/passes).
2. Create a separate pass for each mat. Upload its icon, set the description and price, and put it on sale with trials disabled.
3. Copy the two cosmetic pass IDs into [PassCatalog](../src/shared/PassCatalog.luau). The mat IDs are zero in this build. Use distinct pass IDs from this experience.
4. Rebuild the place. Confirm that **Themes** displays Roblox's current price for each player. Check ownership on rejoin and verify that a cancelled purchase leaves the current mat in place.

The server confirms ownership through Roblox before equipping a paid style. Keep the zero IDs until the catalog is ready. A free Studio preview grants no ownership.

## Shop playtest

1. Open the harbor shop and check the owner’s upstairs ocean studio, the customer showroom and the tech lab. Both staff stations should start vacant. Hire Yui for $235 and Sora for $310 separately. Verify each wallet deduction and check that Yui works at the showroom counter and Sora works in the tech lab.
2. Buy the $155 accessory display. Check for one of each item in the showroom. An existing display owner should receive that starter stock once when loading an older save. Order a single item and verify the cost and count. Each type holds up to 12 units.
3. Complete a customer repair and skip the accessory. On the computer, choose **Send pickup message**. Verify that stock stays unchanged and the customer pays only the repair and applicable bonuses.
4. On another repair, order the requested item directly if it is missing. Start fitting, press two marked points, then rejoin in a private experience with saves enabled. Check that two points remain and only one item was used. Finish the four presses in order, then send the pickup message from the computer. Check that the receipt includes the accessory price exactly once.
5. Confirm that home repairs and ferry resales never offer or pay for accessories.
6. On BayNet, choose Water damage. Try an incorrect diagnosis, compare all three readings and retry. Order a refurbished part. Clean three contacts under the microscope, inspect C and finish the job. Expect $35 cleaning and $10 parts margin.
7. Choose Salvage. Buy a $35 crate, fit three working parts and boot the phone before selling it for $92.
8. Choose Overhaul. Identify both faults, order two parts and perform only one opening and reseal. Both stamps should advance and the delivery counter should advance once.
9. In the Studio showcase, buy one Black Market item. Complete a customer job, choose Install virus in the pickup draft and check the handset at payment. Duplicate purchases and repeated installation on the same phone should be blocked.
10. Hire Sora and assign a job in the lab. Start another repair. Check the timer and collect the two payments separately. Run Intake.spec.luau for a guaranteed return under warranty.

| Accessory | Order cost | Customer price |
| --- | ---: | ---: |
| Case | $12 | $36 |
| Clear glass | $8 | $26 |
| Privacy glass | $18 | $52 |

## Before opening the shop to players

- Verify the first ad, first repair and payment from a fresh profile. Test a rejoin mid-repair and a second visit after payment on a separate private experience with its own saved data.
- Check the map, ferry, equipment, Bug Box, resale and staff bonuses. Returning home should leave the shop staff on the pier.
- Run the Luau suites and compare the rebuilt place against its sources with [the repository checks](../tools/check.py).
- Check the release on the platforms you plan to support. Review the device names and art before public launch.
