# First prompt for Claude Code

Copy everything below the line and paste it as your first message in Claude Code, after putting this whole folder inside your new project folder.

---

I want to build an app called Kaam Mitra (काम मित्र): a simple job and labour-matching app for farmers, workers, drivers and small shop owners in the Vidarbha region of Maharashtra, India.

Everything is in the `kaam-mitra-build-kit` folder:
- `BUILD_GUIDE.md` is the full specification: users, design rules, all 23 screens, flows, business rules, data model, integrations, privacy rules and build phases.
- `designs/screens/` has a picture of every screen (numbered 01–23).
- `designs/source/` has the exact design source for each screen (layout, colours, sizes and Marathi text).

Please:
1. Read `BUILD_GUIDE.md` fully and look at every screen picture before writing any code.
2. Ask me any questions about things that are unclear, and tell me your recommended tech stack (Android first, plus a web version and an admin website) with a short reason.
3. Then make a step-by-step plan for **Phase 1 only** (section 10 of the guide) and wait for my OK before building.
4. While building, match the screen designs closely: same colours, font (Mukta), big buttons, Marathi text with the small English line, and the speaker button on every screen.
5. Keep all rule numbers (section 5) in a settings table, not hard-coded.
6. Never store Aadhaar numbers.

I am not a programmer, so explain each step simply and tell me exactly what I need to do myself (for example, creating accounts).
