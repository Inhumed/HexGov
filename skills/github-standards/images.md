# Repo images

Read before making or changing a banner, icon or link preview. Charts and diagrams follow `visual-standards`.

## The kit, in `assets/`
| File | Use | Standard |
|---|---|---|
| `<name>-social-preview.svg` | Master of the banner | Keep it, so the name or tagline can change later |
| `<name>-social-preview.png` | README banner and link preview | 1280×640, under 1 MB, solid background |
| `<name>-emblem.svg` | Master of the emblem | Reads at any size |
| `<name>-icon-512.png` | App or plugin icon | 512×512, clear on white and on dark |
| `<name>-icon-small.svg` | Small sizes | Simplified: one shape, few details |
| `<name>-favicon.ico` | Browser tab or shortcut | 16, 32 and 48 pixels in one file |

## Steps
1. **🎯 Brief first.** Agree on the name, a tagline of about six words, two or three symbols with what each means, and a palette. Show the brief before drawing.
2. **👪 Keep the family look.** Emblem on the left, name and tagline on the right, thin frame, dark background. Change the emblem's shape, the symbols and the colors for each repo, so they look related but not alike.
3. **✏ Draw in SVG,** then export the PNG and ICO from it. If fonts matter, turn the text in the exported copy into shapes. Can't draw or export: hand over the brief and say what is missing.
4. **👀 Look at the result.** Open the banner at full size and at about 400 pixels wide, and the icon at 16 pixels, on white and on dark.
5. **📌 Place it.** Under the README title, with a relative path and a text description:
   `![<Name> banner: <what it shows>](assets/<name>-social-preview.png)`
6. **🔗 Upload the link preview** by hand (`settings.md`, step 7). On a private repo this may not be offered.

## Rules
- 🛑 No real person's name, company or logo, and no other brand's artwork. On a public repo, check the words inside the image and the file's details too: a text search can't read them.
- Use fonts and art you have the right to share.
- Never put facts only in an image. The README says them in words.
