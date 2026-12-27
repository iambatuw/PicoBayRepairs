# Studio test build

Open [PicoBayRepairs.rbxlx](../PicoBayRepairs.rbxlx) in Roblox Studio and press **Play**. Each new session starts at home with an empty wallet. The public GitHub repository contains a local place file. This build has no live checkout.

## Optional cosmetic passes

| Pass | Icon for Creator Dashboard | Player gets |
| --- | --- | --- |
| Sunset studio | [<img alt="Sunset studio" src="../art/passes/sunset.png" width="96">](../art/passes/sunset.png) | A plum work mat with peach and gold trim |
| Deep sea studio | [<img alt="Deep sea studio" src="../art/passes/deepsea.png" width="96">](../art/passes/deepsea.png) | A dark blue mat with turquoise trim |

Open **Themes** and choose **Try free** in Studio to preview the colors. No pass changes job income, repair timing, XP, pets or access to the shop.

1. Publish the intended experience under the owner's Roblox account when it is ready. Follow the [Roblox guide to passes](https://create.roblox.com/docs/production/monetization/passes).
2. Create a separate pass for each mat. Upload its icon, set the description and price, and put it on sale with trials disabled.
3. Copy the two pass IDs into [PassCatalog](../src/shared/PassCatalog.luau). Both IDs are zero in this build. Use distinct pass IDs from this experience.
4. Rebuild the place. Confirm that **Themes** displays Roblox's current price for each player. Check ownership on rejoin and verify that a cancelled purchase leaves the current mat in place.

The server confirms ownership through Roblox before equipping a paid style. Keep the zero IDs until the catalog is ready. A free Studio preview grants no ownership.

## Before opening the shop to players

- Verify the first ad, first repair and payment from a fresh profile. Test a rejoin mid-repair and a second visit after payment on a separate private experience with its own saved data.
- Check the map, ferry, equipment, Bug Box, resale and staff bonuses. Returning home should leave the shop staff on the pier.
- Run the Luau suites and compare the rebuilt place against its sources with [the repository checks](../tools/check.py).
- Check the release on the platforms you plan to support. Review the device names and art before public launch.
