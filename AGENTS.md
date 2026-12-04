# Plaag working guidance

Plaag is a game built with Godot 4.6 and GDScript, with the Colony simulation in a C++ GDExtension (native/). It is one game, Endless; the removed Candle and Prospect games live only in git history (docs/adr/0007). Its domain language is in GLOSSARY.md and its lasting decisions are in docs/adr/.

Load guidance progressively. Start with the task's subject, read the local AGENTS.md guidance in the directories you will work in, and open only the relevant supporting sections. The project documentation contains a Plaag knowledge index describing where to find decisions, implementation context and evidence. Discover files by subject and confirm their current contents; navigation guidance uses descriptions rather than direct links or fixed paths.

Before launching Godot in any way, through the engine executable, the test runner or the Godot MCP server, read the Godot tooling guidance in the documentation's guidance area. It names the engine version and executable, which godot-mcp tools are off limits, and how launches stay isolated and serialized.

Before any art is made or altered (a figure, mesh, pose, emblem, mark, plate, HUD drawing, blood, effect, texture or colour), read the woodcut-art skill among the project's skills; it says how Plaag's art is cut and how it is reviewed. Only Opus draws. Any other model, Astra and Codex included, builds behaviour with art that already exists, never draws a substitute, and lists in its handover what is to be drawn, with poses and sizes.

For implementation planning, gameplay changes or any validation run, first read the Gameplay verification policy in the documentation's guidance area. It preserves the minimal-test, real-game acceptance and isolated-execution requirements. The nearby testing guide supplies runnable commands.
