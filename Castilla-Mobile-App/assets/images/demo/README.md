# Demo sample photos

Pictures the in-app demo backend (`lib/demo/`) shows on the Home banners, Balita
posts, events and the demo resident's profile. They are served as `asset:` URLs
(`lib/utils/app_image.dart`); a real build loads every picture from the server.

**No file here shows a real, identifiable person.** This repository is public
(see `CLAUDE.md`, Privacy).

Every picture was AI-generated for Castilla (Figma AI, gpt-image-2.5-flare, 2026-12-03),
replacing the ones inherited from Pilar: rural and coastal Bicol scenes (rice fields,
coconut palms, Sorsogon Bay, bancas), people in the town's warm reds and creams, and
no text, logos or seals. None shows a real place's signage or a real official.
Resized to 1200 × 800 (the Paskuhan banner to 1480 × 634, the portrait to 640 × 640),
JPEG quality 82.

| File | Shows | Used for |
|---|---|---|
| `resident.jpg` | A synthetic man in his thirties, maroon polo | Juan Dela Cruz's profile and Digital ID photo |
| `medical.jpg` | A nurse taking an elderly woman's blood pressure | Medical mission event, post 103, banner 1 |
| `cleanup.jpg` | Volunteers clearing plastic from the bay shore at sunrise | Coastal clean-up event (upcoming) |
| `basketball.jpg` | A layup in a packed municipal court | Mayor's Cup event, post 108 |
| `jobfair.jpg` | Interviews under white tents on hall grounds | Job fair event, post 107 |
| `relief.jpg` | Family food packs handed out in a school gym | Post 99 (flood relief) |
| `rain.jpg` | Rain on the town's main road, hills in cloud | Post 102 (rainfall advisory) |
| `dokyu.jpg` | A father photographing a document to upload | Banner 2 (Dokyu) |
| `paskuhan.jpg` | The plaza's lit Christmas tree and parol lanterns | Paskuhan event, post 101, banner 3 |

Past events, each also on its Balita post where it has one:

| File | Used for |
|---|---|
| `brigada.jpg` | Brigada Eskwela at Poblacion Elementary School |
| `vaccination.jpg` | Catch-up vaccination for children under 5, post 87 |
| `jobfair-midyear.jpg` | Mid-year Job Fair, post 89 |
| `bloodletting.jpg` | Dugtong-Buhay Bloodletting Drive |
| `fish-processing.jpg` | Fish processing training for fisherfolk families |
| `cleanup-dao.jpg` | Coastal clean-up drive, Poblacion shoreline, post 95 |
| `fiesta-parade.jpg` | Fiesta civic and cultural parade, post 96 |
| `mangrove-planting.jpg` | Tree planting (mangroves), Macalaya, post 98 |
| `barangay-assembly.jpg` | Barangay Assembly Day |

Also AI-generated on the same day, outside this folder:

- `assets/images/welcome/page_2_bg.jpg` and `page_3_bg.jpg`: the second and third welcome
  pages (a resident at a window over rice fields; responders bringing a family into an
  evacuation centre in the rain). Page one stays the real Castilla Town Hall photo.
- `assets/images/Perlita Profile.png`, `Nicanor Sarmiento.png`, `Anacleto Dimaculangan.png`:
  the seeded demo accounts' portraits (512 × 512), each drawn at the account's age
  (25, 36 and 34).
