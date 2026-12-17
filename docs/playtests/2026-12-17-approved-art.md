# ThreeMaps asset and memory rehearsal

## How to try

In the isolated ThreeMaps FlightTest let background previews pass Wind-Up Rex and Cursed Plush, then launch the pair. Check again after banking, folding and relaunching. Watch for the violet cloth, two colored strands, cotton and stitched buttons. Verify the snow-covered city again after switching rooms. See the [approved art workflow](../../future/update-one/assets/README.md).

## What happened

The original menu held 44 Snow Day render meshes even in Lab. Copying them in small groups twice cost about 43 MiB. The Rex textures took 10 MiB and the Plush textures 20 MiB. With only 2.5 MiB free, the trail could not obtain its temporary construction space of about 10 MiB. It kept its three-line fallback until the next launch. Repeated staple print warnings were separate retries. Eight isolated starts and stops returned capacity to its starting value.

| Available editable memory in this Studio client | Before | After |
|---|---:|---:|
| Before Rex preview | 32.5 MiB | 79.25 MiB |
| After Rex | 22.5 MiB | 79.25 MiB |
| After Plush | 2.5 MiB | 79.25 MiB |
| Desk after all 47 background previews and eight further starts | Not sampled | 78.25 MiB |
| Solo in flight | Not sampled | 77.75 MiB |
| Twelve flying with Loose Threads | Not sampled | 67.75 MiB |

Tested one pilot plus 11 bots with the local trail override, observed 12 woven trails twice, no simple yarn, then cleared bots and override. An independent simultaneous 12-instance test returned 78.5 MiB after teardown. No unexpected editable allocation failures in the test. The optional [manual measurement](../../future/update-one/assets/MemoryCheck.luau) temporarily requests blank images until refused, then frees them. It deliberately generates empty-image warnings. Exclude those specific probe warnings from application counts. These numbers measure the editable pool only.

The post-load client fetched 95 images and created all 82 MeshParts from their IDs. Some texture representation warnings appeared during first load. The affected assets subsequently reported success. The uploaded Plush body matched 4,336 triangles, dimensions, orientation and UV moments. Snow Day became ready with no editable snow render meshes. For each of 44 snow objects, four triangle centers registered hits and four rays above missed. Both launches used the active phone simulation at 750 x 381. This run does not establish foreground FPS, a 12-client network result or a higher resolution screenshot review.
