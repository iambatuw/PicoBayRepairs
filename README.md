# Pico Bay Repairs

**A Roblox repair sim by [iambatuw](https://github.com/iambatuw)**

Hana dropped her phone on the flower cart. There’s a crack through the lighthouse on her lock screen and one corner of the glass still won’t lift. Get the heat gun back over that last strip, save her phone and put the money toward a shop on the pier.

[Download the Studio place](https://github.com/iambatuw/PicoBayRepairs/raw/refs/heads/main/PicoBayRepairs.rbxlx) · [Art direction](DESIGN.md) · [Game design](PRODUCT.md) · [Launch notes](docs/LAUNCH.md)

![Your home workshop with a desk facing the bay.](docs/home.jpg)

*These screenshots include a Studio test profile with a shop and equipment. A new workshop starts at home with $0.*

## First shift

Download the raw **PicoBayRepairs.rbxlx** file, open it in Roblox Studio and press **Play**. The room in Edit mode is an editable preview. Use Play to start your workshop.

For a quick tour of later levels, run `python tools/showcase.py` in a checkout and open **build/PicoBayShowcase.rbxlx**. This separate local Studio copy starts with eight deliveries, level 9 and $5,400. Try **Map → Shop**, **Map → Supplies** or **Open computer → Programs**. The next customer brings an iPhone 17 Pro.

1. Choose **Open computer → Post listing**. Meet the neighbor at your door and take the phone.
2. Hold the left mouse button or a finger on the orange rim. Move slowly. Every strip has its own heat progress. A mint strip is ready.
3. Lift the glass, remove the shield, disconnect the battery and release the ribbon. The ticket shows the active tool and work area. For soldering, keep the tip on one pad and release in the green band.
4. Fit the replacement, reconnect the phone, roll a new seal and tap all three test points.
5. Choose **Open inbox → Send pickup message**. Wait for the customer, hand back the phone and collect the payment. A clean first job pays **$105 and 50 XP** including the $10 care bonus.

The bench is a simplified game. Use a suitable professional repair guide for real hardware.

![One orange strip still holds the glass at 15 out of 16.](docs/heat.jpg)

<details>
<summary>Inside an iPhone 17 Pro at the Pico Bay bench</summary>

![The display opens on its hinge to expose the ribbon and battery.](docs/inside.jpg)

</details>

## Work orders

| Fault | Work | Fee | XP |
| --- | --- | ---: | ---: |
| Cracked screen | Fit a display | $95 | 50 |
| Battery drain | Pull both tabs and fit a cell | $110 | 55 |
| Loose charging port | Desolder and resolder three pads | $145 | 70 |
| Faulty notch sensor | Replace the proximity module | $120 | 55 |
| Bent housing | Transfer the board, camera and battery | $175 | 80 |
| Silent speaker | Replace the speaker | $120 | 55 |
| Blurry rear lens | Swap the rear camera | $130 | 60 |
| Jammed side button | Solder a fresh flex cable | $155 | 75 |

After eight pickups, choose what to advertise on BayNet. The repair log counts completed tickets for each fault. Overheating a pad costs the care bonus for that ticket. You can retry the joint without losing your work.

![Soldering a connector on the work mat.](docs/solder.jpg)

## Phones on the bench

The phone album tracks the models you repair for neighbors and the ones you resell. Find it under **Logbook → Phone album**. Browse twelve phones across two pages and compare their camera layouts, screen cutouts and case details.

| Maker | Models |
| --- | --- |
| Apple | iPhone 15, iPhone 13, [iPhone 17 Pro](https://support.apple.com/en-ie/125090) |
| Samsung | Galaxy S24, Galaxy A55 5G, [Galaxy S26 Ultra](https://www.samsung.com/us/smartphones/galaxy-s26-ultra/) |
| Xiaomi | Xiaomi 14, Redmi Note 13 Pro, [Xiaomi 17 Ultra](https://www.mi.com/global/support/faq/details/KA-667490/) |
| HONOR | HONOR 90, HONOR 200, [HONOR Magic8 Pro](https://www.honor.com/global/phones/honor-magic8-pro/) |

These are original stylized models built from Roblox parts. The manufacturers have no affiliation with this project.

![A handset on the rotating display in the phone album.](docs/album.jpg)

## On the computer

Open **Programs** before posting a listing. Pay once with workshop cash.

| Program | Requirement | What it does |
| --- | --- | --- |
| Bug Box | First pickup and $45 | Install a fictional pixel virus on a lab phone and clear a 3×3 grid. Each tap flips a tile and its direct neighbors. Each pickup funds one bounty worth up to $65. Practice for free. |
| CheckPrint | Level 2 and $135 | Attach a diagnostic report to customer repairs for $14 extra. Unlock hints in Bug Box. |
| Trade Desk | Level 3 and $110 | Buy a damaged phone at the ferry, complete its repair and sell it to a buyer on BayNet. |

Choose **View report** in the pickup draft to check [the three results](docs/report.jpg). Your latest report stays in **Programs → CheckPrint** after payment.

The **Ferry market** lists the cost and base profit of three phones. The resale receipt breaks down your bonuses and subtracts what you paid. A sale restocks the ferry. Only customer pickups count toward the storefront, eggs and lab bounties.

![Three offers at the ferry with purchase price, expected sale price and profit.](docs/market.jpg)

## From home to the harbor

![The home workshop, storefront, supply counter and ferry market in Pico Bay.](docs/island.jpg)

Four deliveries, level 3 and $350 unlock the storefront. Open **Map → Shop** to buy it. Return home between jobs whenever you like. Tools work at either location. A better heat gun and driver halve the time their tasks take. A digital iron makes the release window wider.

At the shop, the case display earns $24 per sale. Bench lights add 20 XP. Hire Yui to shorten customer trips and add $18 to sales. Hire Sora to handle two of the four screws during disassembly and reassembly.

After your second, fourth and sixth jobs, hatch an egg. Each hatch picks from the buddies you have yet to meet. Miso earns $15 tips, Pip saves 20% on tools and Sunny adds 15 XP. One buddy works at a time.

Visit **Map → Supplies** for better parts. The **Precision kit** costs $240 at level 4 and adds $22 and 10 XP. At level 7 the **Master kit** costs $540 and replaces that bonus with $48 and 20 XP. The best kit you own speeds up fitting and sealing on new jobs.

![The staffed shop with lights, case display and the harbor outside.](docs/shop.jpg)

**Themes** lets you try two cosmetic mats for free in Studio. Robux checkout is disabled in this build. [Launch notes](docs/LAUNCH.md) cover the two optional passes.

![The eight neighbors, Yui and Sora, and three bench buddies. Blender render of the in-game models with enlarged companions.](docs/neighbors.png)

## Controls

| Action | Mouse or touch | Keyboard | Controller |
| --- | --- | --- | --- |
| Use the highlighted tool | Click, hold or sweep | Hold E or Space | Hold A or RT |
| Select a work point | Aim directly | Arrow keys | D-pad |
| Choose a menu item | Click or tap | Arrows, then Enter | D-pad, then A |
| Return from a menu | Close button | Q | B |

Open the sliders in the home view for sound and reduced motion. This build was playtested on desktop.

## Build and test

The standalone place includes the models and Luau scripts. To work on the source, install **Rojo 7.8.1**, **Luau 0.751** and **Python 3.12** or compatible versions. Run these commands from the repository root.

```sh
python tools/build.py
python tools/check.py
```

The build runs Rojo, places the home and harbor in `Workspace.BayPreview` and frames the Studio camera. At runtime the server moves those templates to `ReplicatedStorage.BayArt`. A plain `rojo build -o Game.rbxlx` also runs the game, without the Edit preview. Model files under `src/bay` are checked in. Regenerate them with `python art/bay/build.py` after editing the room, harbor or island.

The check script compiles and analyzes all Luau files, runs the test suites and compares the scripts inside the standalone place with their sources. It also checks the workshop models and imported module names.

For the geometry test, run [studio_bench.luau](tools/studio_bench.luau) in the Studio command bar in Edit mode. It exercises the first twelve tickets, two mat changes during a repair, and the final diagnostics. All test parts live in a detached folder.

| Path | Responsibility |
| --- | --- |
| [Catalog](src/shared/Catalog.luau) and [Repairs](src/shared/Repairs.luau) | Orders, prices, timing and steps |
| [Devices](src/shared/Devices.luau) and [Trade](src/client/Trade.luau) | Phone profiles, album and resale |
| [Programs](src/client/Programs.luau) and [Bug Box](src/shared/BugBox.luau) | Computer apps and puzzle rules |
| [Workshop](src/server/Workshop.luau) | Server-side actions, inventory and payment |
| [Service](src/server/Service.server.luau) and [Vault](src/server/Vault.luau) | Remotes, per-player state, retries and session ownership |
| [Game](src/client/Game.client.luau) and [Hand](src/client/Hand.luau) | Controls, camera, page changes and tool contacts |
| [BenchArt](src/client/BenchArt) and [Cast](src/client/Cast.luau) | Phone layers, tools, neighbors and pets |
| [Art source](art) | Room generators and character lineup |

### Persistence

Local Studio sessions start fresh and never write to a live profile. In a published Roblox experience the server uses `PicoBay_Workshops_v1` and one `User_<id>` key per player. Profiles include incomplete tickets and earned items. A failed load blocks the session to protect existing progress. Check live persistence on a separate private test experience before launch.

### Assets

The character lineup uses the game’s own geometry. To reproduce it on Windows, run `pwsh -File art/cast/ensemble.ps1` with Luau on PATH, then `blender --background --python art/cast/neighbors.py -- --final` with Blender 5.3 and Segoe UI Black installed. The game uses native Roblox objects and the free Roblox and ProSoundEffects effects referenced in [Foley](src/client/Foley.luau). Sound loads from Roblox during play.
