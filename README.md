# Pico Bay Repairs

**A Roblox repair sim by [iambatuw](https://github.com/iambatuw)**

## Art update and remaining checks

**Verification status.** The Rojo build, both local showcase builds and all 13 offline Luau suites passed. The Roblox Studio bench test passed across 36 models, covering 288 standard repairs, 36 overhauls and 16 mat swaps. A local Studio playtest completed Hana’s first repair and confirmed the $105 and 50 XP payout. The remaining visual review is tracked below. The lineup is a Blender render.

[See the Blender lineup](docs/neighbors.png) with all eight customers, both employees and three companions.

- [x] **Characters and hair.** Adjust head proportions and facial contours, add folds around the joints, vary the curls and sweep tapered locks away from the part.
- [x] **Harbor trees.** Increase trunk taper and vary the spread, tilt and density of the branches and leaf clusters.
- [x] **Phone screws and tools.** Fit slotted and cross bits to recessed, beveled heads. Align the shaft with the screw axis during turns and add grip ribs.
- [x] **Shop details.** Set the dial behind a raised rim, add lamp pivots and rubber feet, round the shelf fronts and raise the camera bezels on the case display.

## To do

- [ ] **Characters in motion.** Check the new finger positions as each customer offers and takes back the phone. Watch for gaps at the neck, clipping under hats and folds that collapse during walks. Compare with real-world photo references.
- [ ] **Studio review.** Compare doorway, counter and bench views with the previous build. Check the trees through the windows, shadows, remaining prop scale, frame time and fallback geometry with editable meshes disabled.
- [x] **Repair camera.** Ran [the Studio bench checks](tools/studio_bench.luau) and verified that all five Ray Mini fasteners, including both drive patterns, are visible at gameplay zoom on desktop.

## The game

Hana dropped her phone on the flower cart. There’s a crack through the lighthouse on her lock screen and one corner of the glass still won’t lift. Get the heat gun back over that last strip, save her phone and put the money toward a shop on the pier.

[Download the Studio place](https://github.com/iambatuw/PicoBayRepairs/raw/refs/heads/main/PicoBayRepairs.rbxlx) · [Art direction](DESIGN.md) · [Game design](PRODUCT.md) · [Launch notes](docs/LAUNCH.md)

![Your home workshop with a desk facing the bay.](docs/home.jpg)

*These screenshots include a Studio test profile with a shop and equipment. A new workshop starts at home with $0.*

## First shift

Download the raw **PicoBayRepairs.rbxlx** file, open it in Roblox Studio and press **Play**. The room in Edit mode is an editable preview. Use Play to start your workshop.

For a quick tour of later levels, run `python tools/showcase.py` in a checkout and open **build/PicoBayShowcase.rbxlx**. This separate local Studio copy starts with eight deliveries, level 9 and $5,400. Try **Map → Shop**, **Map → Supplies** or **Open computer → Programs**. The next customer brings a Veylark Kite 9 Pro.

1. Choose **Open computer → Post listing**. Meet the neighbor at your door and take the phone. Run the three tests, compare readings with targets, then choose the faulty part. Order an **Original** part for the example below.
2. Hold the left mouse button or a finger on the orange rim. Move slowly. Every strip has its own heat progress. A mint strip is ready.
3. Lift the glass, remove the shield, disconnect the battery and release the ribbon. The ticket shows the active tool and work area. For soldering, keep the tip on one pad and release in the green band.
4. Fit the replacement, reconnect the phone, roll a new seal and tap all three test points.
5. Choose **Open inbox → Send pickup message**. Wait for the customer, hand back the phone and collect the payment. A clean first job pays **$105 and 50 XP** including the $10 care bonus.

The bench is a simplified game. Use a suitable professional repair guide for real hardware.

## Overhaul and the Black Market

**[Open computer → Overhaul](docs/arrival.jpg)** brings in a soaked phone with shattered glass and a second fault. Run the three tests and mark both failed parts. Order them together, clean the contacts under the microscope and replace both parts before sealing the phone. The extra fault rotates between the battery, camera, speaker and port.

| Two bad readings | A shattered panel |
| --- | --- |
| ![Two faults on the diagnostic meter](docs/dual-diagnosis.jpg) | ![Two impact points and damaged pixels](docs/overhaul.jpg) |

[BayNet](docs/baynet.jpg) also has a **Black Market**. Spend earned workshop cash to buy Pinch Bit ($950), Lamp Moth ($1,650) or Ink Blink ($2,800). Choose **Open inbox → Install virus** after a customer repair. Each fictional virus adds an animated screen glitch and a different pickup line. You keep the purchase and can use one per eligible phone. Warranty jobs and ferry phones are excluded. The effects are drawn entirely inside the game.

![Three pixel creatures on the Black Market](docs/black-market.jpg)

## From symptom to invoice

| Find the fault | Choose a part |
| --- | --- |
| ![A touch grid detects 13 zones out of 24.](docs/diagnosis.jpg) | ![Three display offers with costs and return risks.](docs/supplier.jpg) |

The customer covers a fixed parts allowance. The supplier deducts its price at pickup, so you can order with $0 in the register. An original part uses the full allowance. A refurbished part leaves $10 with a 10% chance of a return. Economy leaves $20 with a 30% chance. If a part fails, the same neighbor calls back with the same phone. Fit a free original replacement under warranty. The return pays no cash or XP.

Choose **Water damage** on BayNet to add a $35 cleaning job. Disconnect the battery, scrub the three green deposits at 40×, then inspect the gold contact at C. Continue the repair and check the [pickup receipt](docs/service-receipt.jpg).

| Brush the contacts | Inspect the board |
| --- | --- |
| ![Three patches of corrosion around the chip.](docs/microscope.jpg) | ![Clean contacts ready for inspection.](docs/inspection.jpg) |

## At the bench

![One orange strip still holds the glass at 15 out of 16.](docs/heat.jpg)

<details>
<summary>Inside a Veylark Kite 9 Pro at the Pico Bay bench</summary>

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

The phone album tracks the models you repair for neighbors and the ones you resell. Find it under **Logbook → Phone album**. Select **Back**, **Front** or **Inside** to compare 36 phones on six pages. The same hardware profile positions each component and its repair target. A different family can move the battery tabs, power connector, speaker, shield screws, processor and solder pads.

| Maker | Models | Board |
| --- | --- | --- |
| Merroway | Cove S, Cove X, Cove Mini, Cove Studio, Shoal 1, Shoal 2 | M4 |
| Solnari | Ray Mini, Ray Plus, Ray Sport, Ray Zoom, Flare S, Flare Max | S7 |
| Veylark | Kite 8, Kite 9 Pro, Kite 7, Kite 9, Rook 5, Rook 5 Pro | V9 |
| Kestora | Vale Air, Vale Max, Vale S, Vale Duo, Glen Mini, Glen Plus | K2 |
| Orynth | Cairn R, Cairn XT, Cairn R2, Cairn Trail, Ridge X, Ridge XR | O6 |
| Briselle | Fleur 2, Fleur 3 Pro, Fleur Lite, Fleur 3, Petal S, Petal Max | B5 |

The workshop uses fictional names and original Roblox geometry. Six front camera designs include a [live capsule that expands during diagnostics](docs/capsule.jpg). Compare the [Cove S display](docs/front.jpg) and [Kite 8 internals](docs/interior.jpg).

### Kai's battery replacement

Kai brings a Ray Mini on your second job. To start there in Studio, run `python tools/showcase.py --rear`, open **build/PicoBayRearDemo.rbxlx** and post a listing. This local demo starts with one delivery, $105 and 50 XP.

| Under the back glass | Under the receiver coil |
| --- | --- |
| ![Ray Mini with five fasteners and the wireless charging coil.](docs/receiver.jpg) | ![The large cell, pull tabs, camera array and stacked board.](docs/ray-mini.jpg) |

Warm the rear seal, lift the glass and collect all five screws. The graphite cover and charging coil lift together. Disconnect power, pull the two strips and fit the new cell. Leave the display cable connected for this repair. Seat the cover before tightening the screws. The phone turns over for diagnostics after you seal the back.

Across all six makers, 24 phones open from the back and 12 open from the front with three shield screws. Compare **Coil** and **Inside** on a rear-opening handset in the album. Once the battery passes all three tests, message [Kai for pickup](docs/pickup.jpg).

The design draws on [WekiHome's Xiaomi 14 Pro teardown as reported by Notebookcheck](https://www.notebookcheck.net/Xiaomi-14-Pro-First-teardown-video-showcases-new-continuously-variable-aperture-camera-and-other-hardware-treats.763980.0.html), [EDN's board analysis](https://www.ednchina.com/news/a12390.html) and a [filmed screen replacement](https://www.youtube.com/watch?v=c14VBayMJkA). Fastener count, placement and timing are game design choices. This is a stylized simulation.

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

The upstairs **Studio** is yours. Post listings at the computer and repair phones overlooking the bay. Bench lights add 20 XP. Use the room selector to visit the **Showroom** for pickups and stock orders or the **Tech lab** to see the technician at work.

![The upstairs studio with a clear workbench and a view of the sailboat.](docs/shop.jpg)

In **Upgrades → Team**, hire Yui for $235 at level 4 to shorten customer trips and add $18 to sales. Hire Sora for $310 at level 5 to handle two screws per pass when free. Each hire has a separate confirmation.

**Tech lab → Sora’s bench** offers independent 45, 90 and 135 second repairs. Assign one before you take another phone. [Sora’s timer](docs/concurrent.jpg) stays on your work ticket. Collect the earnings at the shop between jobs.

**Salvage** unlocks one $35 donor crate per paid customer repair or ferry sale. Find a working board, battery and screen, fit each part, then power on the rebuilt phone. Sell it on BayNet for $92.

| Sora’s bench | Salvage |
| --- | --- |
| ![Three timed jobs for the technician.](docs/second-bench.jpg) | ![Choosing a working board for a Cove S.](docs/salvage.jpg) |

| Showroom · Yui | Tech lab · Sora |
| --- | --- |
| ![Yui at pickup, with the cases on a wall rack.](docs/showroom.jpg) | ![Sora working beside the microscope and parts drawers.](docs/lab.jpg) |

[See the hiring screen](docs/team.jpg)

After your second, fourth and sixth jobs, hatch an egg. Each hatch picks from the buddies you have yet to meet. Miso earns $15 tips, Pip saves 20% on tools and Sunny adds 15 XP. One buddy works at a time.

Visit **Map → Supplies** for better parts. The **Precision kit** costs $240 at level 4 and adds $22 and 10 XP. The **Master kit** requires level 7 and the Precision kit. It costs $540 and replaces the Precision bonus with $48 and 20 XP. The best kit you own speeds up fitting and sealing on new jobs.

### A last request before pickup

Select **Showroom → Add display** to buy the $155 fixture. It comes with one of each accessory. [Manage stock](docs/stock.jpg) orders one unit at a time, up to 12 of each. You can also order a missing item when a customer asks for it.

| Item | Order | Pickup | Fitting |
| --- | ---: | ---: | --- |
| [Coral case](docs/case.jpg) | $12 | $36 | Snap all four corners into place. |
| Clear glass | $8 | $26 | Align the top edge and smooth the bubbles down. |
| Privacy glass | $18 | $52 | Press the tinted sheet down to the bottom seal. |

Choose **Repair only** to skip the sale. Starting a fitting uses one item. Finish all four points, send the pickup message, then collect the [itemized payment](docs/bill.jpg). Home repairs and ferry resales do not include accessory requests.

![Fitting privacy glass on a customer's Cairn XT.](docs/privacy.jpg)

Open **Perks** for the optional passes. **2x Customers** halves the wait for customer arrivals and pickups. Turn on **Auto-post** to start a new listing when you close a receipt. **VIP** adds a $25 workshop tip to each paid customer repair and itemizes it on the receipt. The [Roblox beta](https://www.roblox.com/games/86112771401846#!/store) displays current prices in Robux.

Switch to **Themes** to preview the two cosmetic mats in Studio. [Launch notes](docs/LAUNCH.md) cover pass setup.

## Neighbors and harbor

![Eight visitors in the Studio character review](docs/customers.jpg)

The [harbor tree](docs/coastal-tree.jpg) uses bent branches and layered leaf sprays. Blender supplies the face, hair, cloth, leaves, bark and screw heads. [The generator](art/sculpt.py) writes the mesh data already included in the game. Blender is optional for playing. Studio uses a shared mesh for each shape. If editable meshes are unavailable, the game keeps the built-in models.

[Blender character lineup with both employees and the three buddies](docs/neighbors.png)

## Controls

| Action | Mouse or touch | Keyboard | Controller |
| --- | --- | --- | --- |
| Use the highlighted tool | Click, hold or sweep | Hold E, Space or Enter | Hold A or RT |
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

For the geometry test, run [studio_bench.luau](tools/studio_bench.luau) in the Studio command bar in Edit mode. It exercises all 288 standard phone and repair combinations plus a full overhaul on each model, album previews, mid-repair mat changes and the final diagnostics. All test parts live in a detached folder.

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

To rebuild the Blender assets and lineup from the repository root, run the following with Luau, Python and Blender on PATH. The renderer uses Segoe UI Black on Windows or DejaVu Sans Bold on Linux.

```sh
blender -b --python-exit-code 1 -P art/sculpt.py
python tools/lineup.py
blender -b --python-exit-code 1 -P art/cast/neighbors.py -- --sculpt --final --no-denoise
```

This writes the mesh data to `src/client/CoastalForms.luau`, editable scenes to `build/` and the lineup to `docs/neighbors.png`. Omit `--sculpt --final` to preview the fallback parts in `build/shelf.png`. Run `python art/bay/build.py` after changing the shop or harbor generators, then rebuild and check the place as above.

Run `blender -b --factory-startup --python-exit-code 1 -P art/receiver.py` to regenerate the rear charging coil. It writes `build/ReceiverCoil.blend` and `src/client/ReceiverWinding.luau`. Rebuild the place after changing the winding.

The game uses native Roblox objects and the free Roblox and ProSoundEffects effects referenced in [Foley](src/client/Foley.luau). Sound loads from Roblox during play.
