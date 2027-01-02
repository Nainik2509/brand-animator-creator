# Brand folders: keep every brand's work separate

Each brand has one private folder with its brief, files, research and videos. Anything that several brands can use goes in `common/` instead.

## When should I use it?

Before the first piece of work for any business, and again for each new video.

## How do I run it?

```bash
./studio brand new "Corner Cafe"
./studio brand video "Corner Cafe" "Summer menu"
./studio brand list
```

## What goes where?

```text
common/                          Shared by every brand
├── music/  sounds/  fonts/      Files you have the right to use for any client
├── looks/                       Color grades (.cube) and HDRI skies
├── models/                      Generic 3D models and props
└── templates/                   Title cards and layouts with no brand in them

brands/corner-cafe/              Only this brand
├── BRAND.md                     Brief, look, rules, what was made, what works
├── assets/                      Logo, photos, product models, voice recordings
├── research/                    Competitor ads, teardowns, content plans
└── videos/2027-03-01-summer-menu/
    ├── script.txt               Spoken words only
    ├── scenes/                  One clip per scene
    └── final/                   Finished reel, captions and description
```

- **Is it useful to two brands, with nothing private in it?** Put it in `common/`.
- **Does it show a logo, product, price, person, color set or result?** Keep it in the brand's folder.
- Never move files or lessons from one client's folder to another. To share something, make a neutral version in `common/` first.

## What are its limits?

Git does not track `brands/` or the files in `common/`, because this repository is public and client work and licensed files are not. Back both up yourself, for example with Time Machine.

## What comes before and after it?

Before: a name and permission to work for the business. After: the script, using the [story loop](../../docs/storytelling.md).
