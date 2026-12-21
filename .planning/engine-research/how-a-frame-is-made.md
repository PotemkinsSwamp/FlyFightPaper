# How a Roblox frame is made (research, 2026-12-20)

Marks: **[R]** confirmed by Roblox (docs/staff/engineer talk); **[M]** measured by a named developer; **[F]** folklore. Dates are post dates.

## 1. Threads and stages
- Docs name the threads: Main ("RBX Main"), a render thread ("Main/Render" in the profiler) following Prepare, Perform, Present; and a GPU thread. Prepare = scene updated from main-thread data. Perform = rendering commands issued (incl. 2D UI). Present = sync with the GPU. [R] https://create.roblox.com/docs/performance-optimization/microprofiler (and tag-table)
- libmp scopes: `Prepare` "updates the scene graph before rendering" (coordinate frames, part invalidation, lighting prep, cluster updates); `Perform` "when actual rendering commands are created and issued"; `Present` may block on VSync/GPU; `waitUntilCompleted` = CPU waiting for the previous GPU frame, "a symptom, not a cost" (CPU idle; reducing CPU work will not help). [R] https://github.com/Roblox/libmp/blob/main/docs/ALL-SCOPES.md
- `TransferControlToRenderThread` hands work to the dedicated render thread; `WaitForRenderThread` (main thread) waits for it to finish its step. A user (5eri_n, 2024-05-31) noted it lines up with `Prepare`; a responder said "as designed... the thread must wait for the render thread to complete its step" (newtonmetre, 2025-01-13, role not shown). So Prepare is a serialization point: main thread is blocked while the render thread prepares. [R/partial] https://devforum.roblox.com/t/waitforrenderthread-wastes-2ms-of-performance/2996404
- Parallel parts (libmp): frustum culling (`SpawnCullJobs`, per-thread jobs, main waits), render-queue sorting on a worker, shadow caster culling (`ShadowCullJob`), `Parallel FastClusters`, `FillSubmitThreadData` ("multi-threaded GPU command submission"), humanoid/animation/broadphase parallel work. [R] libmp link above. Exact thread-by-thread timeline of a frame is **not published**.
- Occlusion culling runs on an async thread; the main thread can still stall on `waitOnGpu` if GPU-bound (CoastalStarlight, 2026-03-11, role not shown). [R-ish] https://devforum.roblox.com/t/high-visiblequery-usage-when-faced-with-a-high-volume-of-small-parts-onscreen/4463046

## Stats wording (docs, Stats class, fetched 2026-12-20)
- `RenderCPUFrameTime`: "how long it takes for the CPU to process all of its rendering tasks for a frame." `RenderGPUFrameTime`: how long the GPU takes for "all of its tasks required to render a frame." [R]
- `FrameTime`: client-only, "how long it took to render the most-recent frame in seconds." [R]
- `HeartbeatTime`: docs say it is the **server's** total time to update task-scheduler jobs. It is not a client script-time measure. [R] https://create.roblox.com/docs/reference/engine/classes/Stats.md
- `PhysicsStepTime`: time for the physics engine to update. `SceneDrawcallCount`, `ShadowsDrawcallCount` etc. are separate counters (shadow draws are counted apart from scene draws). [R]
- Whether RenderCPUFrameTime includes the wait for the GPU is **not stated** in docs.

## 2. Grouping parts for drawing
Staff: zeuxcg (Arseny Kapoulkine, Roblox engineer; title not shown), "Part Instancing - pre-release announcement", 2018-05-29..07-12. https://devforum.roblox.com/t/part-instancing-pre-release-announcement/130333 [R, 2018, may have changed]
- "Batch wreckers": MeshType, MeshId, TextureId, Material, stud config, **Transparency** (transparent parts = one instance per draw).
- Color, Size, Reflectance, CFrame "don't add batching costs" (fed from a per-instance buffer).
- CFrame change on meshes/blocks takes a "fast path"; other property changes beyond CFrame/Color/Size/Reflectance/Transparency(non-zero to non-zero) re-create internal graphics objects; Color/Size trigger part update plus cluster bounding box update.
- Clusters "work like chunks with size 128x64x128 studs" (2018-06-01); at launch instancing only within one cluster; 2018-07-12 update: objects from different clusters can merge into one draw call dynamically (desktop).
- Sept 2017 post: instancing for MeshParts and CSG first; the older "clustering" builds one mesh per cluster so any property change forces a rebuild; constantly moving parts go to a separate buffer. https://devforum.roblox.com/t/rendering-updates-september-2017/54148 [R]
- libmp: `FastCluster` = instanced batches; "when a part in a cluster changes, the cluster must be rebuilt" (invalidated by moved part, material change). `updateInvalidatedFastClusters` is described as preparing geometry for Humanoids and skinned MeshParts. Advice: avoid per-frame Color/Material/Size changes; reduce work that moves a bounding box (CFrame, Size, Motor6D.Transform). [R]
- libmp, Render scope: draw calls "each unique mesh x material combination is a separate call"; also "Decal and adornment count (each adds submissions)". [R]
- **Not documented anywhere I found**: whether MaterialVariant or SurfaceAppearance.Color/different SurfaceAppearance break a batch (docs/community say instancing needs same mesh + same SurfaceAppearance; that is the only claim); how Decals batch; whether CastShadow or Reflectance split batches today. Treat as unknown; test in Studio.
- Community: a Vulkan-mode test saw a new draw call roughly every 73 identical instances (74 rocks=2 draws, 147=3); D3D11 rendered 2,200 as 1 (miokazQQ, Oct 2025; not staff, unconfirmed cause). [M] https://devforum.roblox.com/t/why-does-the-same-mesh-use-more-than-1-draw-call-when-duped-a-lot/3988136
- **For our game**: ~9,000 mostly unique meshes/textures means instancing cannot help; each unique mesh x material is its own draw call, as the 1,650 draws suggest.

## 3. Cost of a draw call, API, threading
- Which API Windows uses: docs/staff say nothing definitive; a devforum staff reply says Vulkan is "not officially supported" on the Windows client (devforum crash thread, undated). Default is D3D11 by community report [F]. https://devforum.roblox.com/t/roblox-crashing-when-minimizing-with-vulkan/3548052
- Arseny's GDC 2018 slides (Roblox's own renderer, single core, test level 5,090 draws, NVIDIA): D3D11 10 ms; D3D11 with driver threading 4.5 ms; Vulkan 3.6 ms. AMD: 11.4 / 5.2 / 5.8. Intel: 25 / - / 12.8. That is about 2 us/draw D3D11 (about 0.9 us with driver threading), 2018 hardware, a test level. Scaled to 1,650 draws: roughly 1.5-3.3 ms of pure submission on that hardware, not 5-6 ms; so submission alone does not explain our RenderCPU time; per-object culling/prepare/sort/state work does. [M by Roblox engineer] https://zeux.io/data/gdc2018.pdf
- The renderer is an immediate-mode abstraction shared across D3D9/D3D11/GL/Metal/Vulkan; Roblox "did not rewrite the renderer to be Vulkan-friendly" (2019 slides). Multithreaded command recording is mentioned only as a possibility ("NxM command pools") in 2018. libmp's `FillSubmitThreadData` suggests some multithreaded submission exists; details **not published**. https://zeux.io/data/reboot2019.pdf

## 4. Shadows
- libmp: sun uses cascades; `invalidatePerformCascades/Lights` mark shadow data invalid when lights or geometry change; atlas "scrolls" with the camera, "only new regions need rendering"; `depthCachePass` = cached depth reuse; `TileClassification` + `Fill tiled casters` decide re-render vs reuse per tile; shadow work: preparation on main thread, culling/rendering on workers. "Parts cast shadows regardless of transparency." Shadows are "skipped or reduced at lower graphics quality levels." [R]
- TigerRabbit2 (staff, role not shown), 2026-01-26/29: sun cascades use "by and far most draw calls"; an object moving in the shadow volume regenerates that part of the map, often several cascades (one draw call per affected cascade); engine has no "static" concept ("Anchored != static"); caching is automatic with no creator control; updates throttled by objects touching each light. `Lighting.GlobalShadows=false` removes sun shadows. [R] https://devforum.roblox.com/t/shadow-draw-calls-are-broken/4045934
- NeoBuilder101 (staff, role not shown), 2019-05-11: cached shadow maps invalidated when sun direction changes; "never draw objects to the shadow map with CastShadow disabled"; static objects not re-rendered. [R, 2019] https://devforum.roblox.com/t/future-is-bright-phase-2-released/278531
- Moving a part with CastShadow=false inside a shadowed light still rebuilt that light's shadows (4.5 ms -> 8 ms, Radiakk, 2025-02-03); closed 2025-11-15 by staff (m0bsterlobster) as intended since non-casters still receive shadows. So CastShadow=false on a *moving* part does not avoid the rebuild; on static parts it removes them from the map. [R/M] https://devforum.roblox.com/t/shadow-recomputations-occur-regardless-of-castshadow-property/3439857
- Cost of the sun's cascades for our game: not published; our own measure needed (shadow draws are a separate counter).

## 5. Moving things
- libmp `updateDynamicParts`: updates world matrices for dynamic parts "including Beams, ParticleEmitters, Trails, Lights, Humanoids"; `performUpdateCoordinateFrame`: one matrix write per moving entity. Cost scales with visible dynamic parts. [R]
- Community measure: BulkMoveTo vs PivotTo saved only about 0.5-1 ms per frame on a large set; its gain is mostly avoiding per-part change events. [M, one developer] https://devforum.roblox.com/t/is-workspacebulktomove-better-than-cframes-and-physics/3090893
- An engineer quoted (Apr 2025): many small pieces that all move at once "does not play well with our caching system"; low priority fix. https://devforum.roblox.com/t/updateinstancedclusters-consuming-a-lot-of-cpu-time-because-of-a-lot-of-models-even-when-aprented-to-nil/3603599 (Mmm_Wafflez quoting; engineer unnamed) [R-hearsay]
- Public docs on how physics-simulated vs anchored assemblies differ in render cost: **not found**. Dozens of welded MeshParts per plane = dozens of dynamic entities each; reducing piece count (fused meshes) is the only source-backed lever.

## 6. Effects
- Highlight: first visible Highlight carries most cost (up to 1 ms GPU on mobile); extra ones add little; each highlighted object is drawn individually; add/remove can trigger geometry rebuild. [R docs] https://create.roblox.com/docs/effects/highlighting
- Beams/Trails/ParticleEmitters: updated in `updateDynamicParts` (main/prepare side); `updateEffectBoundings` for trails; `updateParticles`; `ParticleLighting`. Draw cost per effect not published. BillboardGuis/adornments: `Pass3dAdorn` (Humanoid labels raycast for occlusion). [R] libmp.

## 7. Frame Rate Manager and cap
- FRM "dynamically scales rendering quality, including view distance, block count, and quality level" to meet targets; modes Automatic (default), On, Off; Off forces block culling to the lowest-quality distance. [R, docs updated 2026-12-18] https://create.roblox.com/docs/reference/engine/enums/FramerateManagerMode.md
- Per-level contents of Level01-Level21: **not published** (devforum requests unanswered).
- Max Framerate setting: Default = fixed 60 (not refresh rate), 60/120/144/240; Windows (Dogekidd2012, 2024-05-30). **A default-60 cap means our 130 fps is invisible to most players; headroom matters only against that 16.7 ms line.** [R] https://devforum.roblox.com/t/introducing-the-maximum-framerate-setting/2995965

## 8. 2025-2026 changes
- Occlusion culling live Dec 2024, all platforms Jan 2025; terrain support June 2025 (708 -> 450 draws in an example). Not occluded: avatars, lights, VFX, UI, **shadow casters**; small/very detailed meshes and CSG are not occluders; "won't help much for arena scenes"; "sometimes draws occluded objects because faster". (ProgramDude, Rendering Team) [R] https://devforum.roblox.com/t/occlusion-culling-now-live-in-roblox-client/3300953
- Occlusion can cost CPU: a 75,000-part test showed VisibleQuery cost; disabling via an internal flag halved frame time in one test (Star_Mades, 2026-03-12). [M] (thread above)
- SLIM (Dec 2025): lightweight stand-ins, example draws 2,402 -> 1,454. Static models only; needs cloud-saved place; a bug report (Nov 2025) shows `updateInstancedClusters2` cost growing with loaded SLIM models, unanswered. https://create.roblox.com/docs/workspace/streaming/slim ; https://devforum.roblox.com/t/slim-scalable-lightweight-interactive-models-causes-major-performance-degradation-in-large-experience-with-updateinstancedclusters2/4070199
- Texture streaming (FGmm_r2, 2025-12-12, update 2026-03-23): memory and load time only; covers MeshPart, SurfaceAppearance, Decal, MaterialVariant; no CPU/draw-call claims. https://devforum.roblox.com/t/introducing-texture-streaming/4144855
- RDC26 list: minimum draw distance to 500 studs (late 2026), collision geometry; nothing on GPU-driven or multithreaded rendering. https://devforum.roblox.com/t/rdc26-what-we-announced/4865880
- SIGGRAPH 2026 "SLIM: Scaling User-Generated 3D Worlds on Roblox" (Sergey Makeev) slides exist but the PDF was too big to read here. https://www.advances.realtimerendering.com/s2026/content/SMAK_SIG26_SLIM-Scaling_User-Generated_3D_Worlds_on_Roblox_8_Aug_2026.pdf
- No public announcement found of GPU-driven rendering or multithreaded rendering.
