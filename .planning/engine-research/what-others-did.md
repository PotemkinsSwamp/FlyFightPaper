# What other Roblox developers and staff did (research, 2026-12-21)

Marks: **[S]** Roblox staff or docs; **[M]** measured by a named developer; **[O]** unmeasured opinion. Read after `how-a-frame-is-made.md` (not repeated here).

## 1. SurfaceGui / BillboardGui / "Process GuiEffect"
- **Docs tag table [S]:** "Process GuiEffect": too many means cut UIGradient and UICorner on text labels. fillGuiVertices: "reduce the amount, density, and space taken by UI elements." https://create.roblox.com/docs/performance-optimization/microprofiler/tag-table.md
- **Static UI cache [S], Homeomorph, 2019-01-09:** GUI appearance is cached until it changes; a place with hundreds of unchanging SurfaceGuis saved about 1.9 ms on his laptop (more expected on mobile). The cache of a whole Gui is thrown away if any descendant is added, removed, or has any property change, or the Gui itself changes. Advice: keep mostly-static and mostly-moving UI in separate Guis. https://devforum.roblox.com/t/static-ui-performance-improvements/222557 (Old; may have changed.)
- **SurfaceGui.MaxDistance [S], Tiffblocks, 2023-09-01:** before it, SurfaceGuis always rendered at any distance. Old ones default to 0 (off); new ones 1000 studs. "Should help improve FPS." Staff also said decals beat SurfaceGuis for a static image because SurfaceGuis are "more costly to render". Distance is to the closest point of the gui. No numbers given. https://devforum.roblox.com/t/new-surfaceguimaxdistance-property/2574715
- **BillboardGui offscreen cull [S], stadium_parkour, 2024-02-22:** a fix means offscreen BillboardGuis are not rendered or laid out, **only if ClipsDescendants is true**. Test with MaxDistance 125: no UpdateUILayouts spikes. Reporter (CrazyCorrs, 2023-12-16) found MaxDistance billboards still updated TextScaled labels, but **Enabled=false avoided the cost** **[M, no ms]**. https://devforum.roblox.com/t/billboards-continue-to-update-and-render-whilst-out-of-range/2743567
- **8,000 ImageLabel SurfaceGuis [M], Fake_Bobcat, 2024-10-28:** RTX 4070 Super 10-20 FPS, laptop 5-10 FPS, iPhone 13 smooth 60. Stayed slow with scripts off; recovered when the camera looked away. No staff reply, no fix. So **desktop can be worse than phone for many SurfaceGuis** (one report). https://devforum.roblox.com/t/surface-guis-laggy-on-desktop-but-not-on-mobile/3231305
- **UI draw budget [M], MrChickenRocket (Peter McNeill), 2024-08-20:** "Draw (UI)" is a concern above about 150 drawcalls; SurfaceGuis/BillboardGuis eat drawcalls fast, so use built-in distance culling; his pet power-level SurfaceGui has a short MaxDistance. https://devforum.roblox.com/t/real-world-building-and-scripting-optimization-for-roblox/3127146
- **Thread, 2025-10 [O]:** CanvasGroups "cause a huge hit on memory" (towerscripter1386, no numbers); a counter-view says they are fine if careful. https://devforum.roblox.com/t/gui-optimization-tips/3986563
- Not found: any published before/after of baked images, 9-slice, or CanvasGroup caching versus UICorner/UIGradient with ms. A 2020 post "don't use UICorner for just rounding" is opinion only.

## 2. Moving many parts
- **Docs tag table [S]:** updateInvalidParts: "reduce the amount of property changes on the world", spread script work across frames. updateInstancedClusters: "reduce work that implicitly updates the bounding box"; **changing Bone.Transform instead of BasePart.CFrame can help.** (Docs have no entry named updateInstancedClusters2.)
- **BulkMoveTo [M], Downrest, 2025-12-26:** about 70% FPS gain moving 1,000 HumanoidRootParts on the client; he calls it "not a serious benchmark". https://devforum.roblox.com/t/how-we-are-developing-an-rts-game-with-good-performance-for-more-than-200-units/3281168
- **BulkMoveTo, counter-case [M], 2025-10-15:** same 5,000 anchored parts cost 5 ms on some frames, 31-32 ms on others (the author concluded 5 ms readings were misleading). Switching to Motor6D.Transform gave about 10 ms average for 5,000 parts. No staff. https://devforum.roblox.com/t/worldrootbulkmoveto-is-weirdly-inconsistent-with-seemingly-the-amount-same-parts-each-time/4008273
- **Effects request [O], OKrobloxian, 2026-03-20:** Motor6D.Transform is "much faster" than CFrame and "slightly faster" than BulkMoveTo, but still too heavy for detailed effects; asks for a render-only API. No staff answer. https://devforum.roblox.com/t/renderworld-render-only-instances-for-high-performance-visual-effects/4527362
- **RTS devs [O], 2024-12:** pivot the PrimaryPart instead of the Model, merged meshes, RenderFidelity performance, skip distant updates. No ms.

## 3. Idle ParticleEmitters
- **Docs [S]:** updateParticles / updateParticleBoundings: "reduce the number of ParticleEmitters, emission rates, lifetimes."
- **Emitter vs BillboardGui [M], 2025-03-12, Ryzen 3 3200G + RX 570:** 200-300 static particles dropped below 10 FPS; about 30k BillboardGuis reached 30 FPS. Another tester could not repeat it (20k particles at 120-144 FPS on a 1080 Ti). Disputed. https://devforum.roblox.com/t/improve-the-performance-of-particleemitters/3547121
- **MrChickenRocket [M], 2024:** each emitter is one draw call (40 on screen = 40), regardless of particle count.
- **Enabled=false:** the API says it only stops new spawning. **I found no source that says whether a disabled or idle emitter still pays "Emitter estimated boundings".** A forum workaround (Enabled false and Size 0) is unconfirmed.

## 4. Lightmap / Skylight copy
- **CopyTexture::LightMap & Skylight thread, 2025-09 to 2026-02 [S + M]:** staff measured the maximum at about 0.009 ms and "no major issue" (2025-10-02), then asked for a private repro. The thread's marked solution (2026-02-05) is a game server script that kept updating Lighting.ClockTime; stopping it made CopyTexture::LightMap vanish or shrink. Soft lighting removed about 200 shadow draws versus Realistic. **Check: do we change ClockTime or other Lighting properties during play?** https://devforum.roblox.com/t/copytexture-lightmap-skylight-causing-huge-performance-issues/3959233
- Docs: LightGridCPU (under computeLightingPerform) "updates voxel lighting used at lower quality levels" **[S]**.
- 2022 report: parts moving (an unanchored spinning propeller) made lighting recalculate; resolved by Aug 2022 with no explanation (https://devforum.roblox.com/t/parts-moving-causes-lighting-to-recalculate-resulting-in-significant-performance-impact/1878584). Cost on phones: no figure found. MrChickenRocket [O]: ShadowMap is "a touch more performant, especially on phones" than Future.

## 5. SLIM
- **Docs [S]:** example avatar crowd far away: about 170k triangles / 4k client instances with SLIM versus 2.6M / 60k without; near: 100k / 31k versus 670k / 60k. Inside the streaming radius the engine "uses the composite when more efficient"; the composite draws alone only when instances are streamed out. Excluded: Humanoids, runtime changes, animations, physics, ParticleEmitters. Needs StreamingEnabled and a cloud-saved place. https://create.roblox.com/docs/workspace/streaming/slim.md
- **Beta thread [S], FGmm_r2, 2025-10-30:** no draw-call/FPS numbers, "comparable performance" to old LoD; known issues: z-fighting (move parts apart about 0.01 studs), texture shifts on default materials, missing PartOperation geometry. https://devforum.roblox.com/t/client-beta-introducing-scalable-lightweight-interactive-models-slim/4034709
- Earlier helper's open item: `updateInstancedClusters2` cost rose with loaded SLIM models (2025-11 bug report, unanswered).
- **SIGGRAPH 2026 talk:** the PDF (a transcript of Sergey Makeev's talk) exceeds my reader's 10 MB limit; I could not read any numbers from it. A search snippet only confirms it covers why rendering on Roblox is hard and asset transcoding.

## 6. Phones and low-end PCs
- **Docs [S]:** automatic quality lowers draw distance and similar features; do not branch effects on SavedQualityLevel. Baseline example budget under 1,000 draw calls / 1M triangles; phones have hard memory limits. https://create.roblox.com/docs/performance-optimization/design.md
- MrChickenRocket **[M/O]:** budgets of 500k triangles and 500 drawcalls for 60 FPS on 90% of phones (mid-2024); a rule of thumb elsewhere says 60 FPS on a dev PC means 20-30 on an average phone (unmeasured).
- Which stage grows most on phones: **no source**. Per-level contents of the automatic mode are unpublished.
- **MicroProfiler capture [S]:** PC client: Ctrl+F6; Dump menu saves to `%LOCALAPPDATA%\Roblox\logs` (Microsoft Store app: `LocalState\logs` under `Packages\ROBLOXCORPORATION.ROBLOX_*`). Phone: Settings, turn MicroProfiler On, open the shown IP:port (example 1338) from a PC on the same network; default 30 frames, `/90` for more; Re-capture; "Save to file" gives an HTML file. https://create.roblox.com/docs/performance-optimization/microprofiler.md

## 7. Published frame-time work with numbers
Few exist. The best: MrChickenRocket's mobile guide (2024-08-20, budgets above, draw-call counts per effect); Downrest's BulkMoveTo test (+70% FPS, informal, 2025-12); the Roblox docs 1.9 ms static-UI example (2019). I found no named hit game's postmortem (Adopt Me, Blox Fruits, etc.) with before/after ms.

## Could not find
- Whether disabled emitters pay boundings cost; cost of idle emitters in ms.
- Any measured fix for updateInstancedClusters2 or updateInvalidParts at 10k+ moving parts.
- Cause of CopyTexture::LightMap beyond the ClockTime case; its phone cost; behaviour under LightingStyle Realistic specifically.
- SLIM real-game numbers; SIGGRAPH deck content.
- Per-stage phone growth; what automatic quality sheds first.
