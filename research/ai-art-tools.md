# AI art and animation tools — candidates to evaluate

Status: **not verified**. Each candidate goes through ADR 0005 gates and `docs/tech/tool-verification.md`
before use. Pixel-art-only tools are out of scope.

| Candidate | Claimed capability | Source | First check |
| --- | --- | --- | --- |
| Scenario | Custom character models trained on 5-15 references; sprite sheets via image models or image-to-video then frame extraction | [Scenario blog, Apr 2026](https://www.scenario.com/blog/ai-sprite-generator) | Commercial terms; on-model 3/4 views; frame consistency |
| Ludo.ai sprite generator | Sprite animation generation | [App Developer Magazine](https://appdevelopermagazine.com/ludo.ai-debuts-sprite-generator-for-instant-2d-animation-creation/) | Quality at HD anime scale; licence |
| SpriteCook (Claude plugin) | Sprites, UI kits, short animations, Godot skill | Anthropic plugin directory | Same gates; already reachable from Claude |
| Higgsfield (full connector) | Image/video generation (current connector is read-only) | Higgsfield | Video-to-frames for cut-ins |
| Image-to-video models (e.g. Veo, Seedance) | Animate a character still, extract frames | Scenario article above | Consistency across directions; licence |

Test protocol (M1 style test, AI variant): one original character, 3/4 front and back views, idle + run +
attack, baked to frames (ADR 0007 option B), shown in the PoC arena next to a hand-made reference.
Record time spent, cost, failures and the gates result.
