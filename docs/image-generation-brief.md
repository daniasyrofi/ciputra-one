# Ciputra App — Image Generation Brief

Dokumen ini mengekspor konten dummy aplikasi menjadi arahan produksi gambar.
Semua gambar dibuat **tanpa teks, logo, watermark, badge, atau elemen UI** karena
copy dan overlay ditambahkan oleh Flutter.

## Arah visual umum

- Gaya: premium residential lifestyle photography, modern, hangat, natural,
  aspirational tetapi tetap terasa nyata di Indonesia.
- Lokasi: township Ciputra yang hijau, bersih, aman, dan ramah keluarga.
- Manusia: keluarga dan warga Indonesia/Asia Tenggara dengan ekspresi natural.
- Cahaya: natural daylight atau golden hour; hindari tampilan CGI berlebihan.
- Warna: hijau tropis, teal, biru lembut, warm neutral, sesuai brand Ciputra.
- Hindari: tulisan pada gambar, logo palsu, watermark, tangan/jari cacat,
  bangunan bergaya Amerika/Europe yang tidak relevan, dan keramaian berlebihan.

## Spesifikasi slot gambar

| Slot | Rasio produksi | Ukuran yang disarankan | Komposisi aman |
|---|---:|---:|---|
| Promo carousel | 3:1 | 1800 × 600 px | Subjek utama di 55–100% sisi kanan. Sisi kiri bersih untuk gradien dan copy. |
| Category card | 1:1 | 1200 × 1200 px | Fokus di tengah; jangan taruh wajah/detail penting di sudut atas. |
| Featured offer | 2.4:1 | 1800 × 750 px | Subjek di kanan; sisi kiri untuk gradien, badge, judul, dan subtitle. |
| Explore card | 0.9:1 | 1080 × 1200 px | Fokus tengah/atas; bagian bawah cukup gelap/tenang untuk judul putih. |
| Unit house cutout | ±16:9 transparan | 1600 × 900 px PNG | Bangunan di kanan, ruang transparan di kiri, tanpa background. |

> Flutter memakai `BoxFit.cover`, jadi sisakan ruang crop sekitar 10% pada semua sisi.

## Global negative prompt

```text
text, typography, letters, logo, watermark, signage in focus, UI, QR code,
poster layout, collage, split screen, frame, distorted hands, extra fingers,
deformed faces, duplicated people, fisheye lens, extreme HDR, oversaturated,
low resolution, blurry main subject, western suburban architecture
```

## Promo carousel — 3 banner

Ketiga banner ini muncul setelah kartu unit New Park Avenue. Sisi kiri akan
ditutup gradien dan teks oleh Flutter, sehingga gambar harus “berat” di kanan.

### 1. Smart Living Starts Here

- Copy UI: **Smart Living Starts Here**
- Caption UI: **Access your home and facilities in one app.**
- File target: `promo_smart_living.webp`
- Prompt:

```text
Ultra-wide premium lifestyle photograph for an Indonesian smart residential
app banner, a modern tropical Ciputra cluster house on the right side, an
Indonesian young couple arriving home and casually using a smartphone near a
smart gate, elegant landscaping, warm morning light, realistic architecture,
calm premium atmosphere, cinematic depth, left 45 percent intentionally clean
and low-detail for a dark teal gradient and white copy, no text, 3:1
```

### 2. Discover More Around You

- Copy UI: **Discover More Around You**
- Caption UI: **Nearby places and latest promos.**
- File target: `promo_discover_around_you.webp`
- Prompt:

```text
Ultra-wide lifestyle photograph of a lively green township destination in
Sentul, Indonesia, small curated outdoor cafe and community promenade on the
right, Indonesian family walking and discovering nearby places, lush tropical
landscape, friendly weekend mood, bright natural daylight, premium real-estate
campaign photography, left 45 percent intentionally clean and darker for navy
gradient and white copy, no text, 3:1
```

### 3. Connected to What Matters

- Copy UI: **Connected to What Matters**
- Caption UI: **Your home and surroundings.**
- File target: `promo_connected.webp`
- Prompt:

```text
Ultra-wide emotional residential lifestyle photograph, modern Indonesian
family spending time together in a green neighborhood park beside contemporary
tropical homes, parents and child grouped on the right, subtle view of the
township and community behind them, golden-hour light, authentic candid moment,
premium but natural, left 45 percent open and low-detail for a deep teal
gradient and white copy, no text, 3:1
```

## Citra Sentul Raya / New Park Avenue

Setiap item non-featured dapat memiliki dua gambar swipe. Produksi gambar
pertama sebagai hero wajib; gambar kedua adalah sudut alternatif opsional.

### Activity

#### Morning Yoga at Eco Club

- UI: `Today 07:00 · Eco Club` · badge `12 slots left`
- File: `csr_activity_morning_yoga_01.webp`
- Prompt:

```text
Square premium lifestyle photograph of a morning yoga class at a modern Eco
Club in a lush Sentul residential township, six Indonesian adult residents on
yoga mats on a timber deck beside tropical greenery, female instructor leading
a calm stretching pose, soft 7 AM sunlight, modern clubhouse subtly visible,
authentic active community, wide enough to show place and activity, clean top
corners for app overlays, no text, 1:1
```

- Alternatif: close-medium angle from behind the instructor, residents and the
  green Eco Club environment still clearly visible.

#### Kids Art Workshop

- UI: `Sat 10:00 · Amphitheater Park`
- File: `csr_activity_kids_art_01.webp`
- Prompt:

```text
Square candid lifestyle photograph of Indonesian children attending an outdoor
art workshop at Amphitheater Park, children painting colorful nature-themed
art at low tables, friendly facilitator, shaded tropical park and modern
amphitheater in the background, joyful but organized, natural Saturday morning
light, premium community photography, clean top corners, no readable text, 1:1
```

#### Evening Badminton Session

- UI: `Today 19:00 · Sport Center`
- File: `csr_activity_badminton_01.webp`
- Prompt:

```text
Square dynamic photograph of Indonesian residents playing doubles badminton
inside a clean modern residential sport center at 7 PM, one player executing a
smash, energetic movement, polished court, balanced warm indoor lighting,
premium community facility, realistic sports photography, clean top corners,
no text, 1:1
```

#### Sunday Fun Run 5K

- UI: `Sun 06:00 · River Park Boulevard`
- File: `csr_activity_fun_run_01.webp`
- Prompt:

```text
Square energetic lifestyle photograph of a Sunday 5K community fun run on
River Park Boulevard in a green Sentul township, diverse Indonesian residents
jogging together at sunrise, tree-lined boulevard, family-friendly atmosphere,
subtle hills in the distance, natural motion, premium campaign photography,
clean top corners, no text or race bib lettering, 1:1
```

### Facilities

#### Eco Club Swimming Pool

```text
Square architectural lifestyle photograph of a pristine resort-style swimming
pool at a modern tropical Eco Club in Sentul, a few Indonesian residents
swimming and relaxing, lush landscaping, elegant clubhouse, clear early-morning
light, inviting and available, premium real-estate photography, clean top
corners, no text, 1:1
```

#### Gym & Fitness Center

```text
Square photograph of a bright upscale residential gym at Eco Club, Indonesian
residents exercising on modern equipment, energetic but not overcrowded,
floor-to-ceiling windows facing tropical greenery, realistic morning light,
premium facility photography, clean top corners, no logos or text, 1:1
```

#### Amphitheater & Sport Center

```text
Square wide-angle architectural photograph of a landscaped outdoor
amphitheater connected to a modern residential sport center in Sentul, clean
seating terraces, a few residents using the space, lush tropical park,
bright natural afternoon light, premium township photography, no text, 1:1
```

#### Jogging Track & Parks

```text
Square lifestyle photograph of a winding jogging track through a lush river
park in an Indonesian premium township, two residents jogging and a family
walking farther behind, mature tropical trees, clean landscaped paths, fresh
early-morning light, calm and safe atmosphere, no text, 1:1
```

### Events

#### Weekend Community Market

```text
Square lively photograph of a curated weekend community market at an outdoor
amphitheater park in Sentul, Indonesian local vendors in tasteful small stalls,
families browsing produce and crafts, green park setting, warm Saturday morning
light, premium community atmosphere, no readable signs or text, 1:1
```

#### Sunset Cinema on the Lawn

```text
Square cinematic photograph of an outdoor movie night on the Eco Club lawn at
sunset, Indonesian families seated on picnic mats facing a tasteful projection
screen, string lights, tropical clubhouse surroundings, cozy blue-hour mood,
screen without visible movie content or text, 1:1
```

#### Independence Day Celebration

```text
Square documentary lifestyle photograph of an Indonesian Independence Day
community celebration at a landscaped amphitheater, families and children in
subtle red-and-white clothing enjoying traditional games, festive yet premium,
morning light, no banners, flags may be present without writing, no text, 1:1
```

#### Sentul Trail Walk

```text
Square outdoor lifestyle photograph of Indonesian residents on a guided trail
walk in Gunung Pancar, Sentul, tall pine forest, light hiking attire, fresh
6:30 AM mist and sun rays, approachable family-friendly adventure, authentic
West Java landscape, no text, 1:1
```

### Nearby

Untuk lokasi beridentitas kuat, utamakan foto resmi jika tersedia. Jika memakai
AI, hindari logo atau signage palsu.

| Item | Arahan gambar |
|---|---|
| AEON Mall Sentul City | Exterior mall modern pada blue hour, drop-off aktif tetapi rapi, keluarga Indonesia tiba; signage tidak perlu terlihat. |
| RS EMC Sentul | Exterior rumah sakit modern, bersih, terang, akses IGD jelas secara visual tanpa tulisan palsu. |
| Sirkuit Internasional Sentul | Mobil balap di lintasan Sentul dari sudut aman, grandstand dan perbukitan terlihat, tanpa logo sponsor. |
| Jungleland Adventure Park | Wahana keluarga dan roller coaster di lanskap hijau Sentul, ekspresi gembira, tanpa karakter berlisensi. |

### Offers

#### 20% Off Weekend Brunch — featured

- UI: `Eco Club Café · until 31 Aug` · badge `20% OFF`
- File: `csr_offer_weekend_brunch_featured.webp`
- Prompt:

```text
Ultra-wide premium food and lifestyle photograph of an elegant weekend brunch
at Eco Club Cafe, beautifully plated Indonesian-western brunch and coffee on a
table on the right, Indonesian couple softly visible enjoying the meal, lush
green clubhouse setting, warm daylight, appetizing natural colors, left 45
percent intentionally quiet and dark enough for teal gradient, badge and white
copy, no text or logos, 2.4:1
```

| Offer | Prompt ringkas untuk kartu 1:1 |
|---|---|
| Free Parking for 2 Hours | Mobil keluarga memasuki area parkir mall modern yang bersih, petugas ramah, pencahayaan siang, tanpa signage terbaca. |
| Buy 1 Get 1 Ticket | Keluarga Indonesia menikmati wahana theme park di Sentul, dua tiket generik di tangan boleh terlihat tanpa tulisan. |
| Free Gym Trial Class | Pelatih gym menyambut resident baru dalam small-group class di Eco Club, aktif dan premium. |

## CitraGrand Cibubur CBD / Cluster Achillea

Gunakan spesifikasi kartu `1:1` yang sama. Bangunan dan lanskap harus terasa
urban-modern, connected, dan lebih metropolitan daripada Sentul.

| Kategori | Item | Arahan visual utama |
|---|---|---|
| Activity | Morning Gym Class | Small-group functional training di CBD Clubhouse, 7 AM, trainer dan resident Indonesia. |
| Activity | Community Bike Ride | Grup pesepeda keluarga di bike lane hijau, sunrise, cluster modern di belakang. |
| Activity | Kids Basketball Clinic | Pelatih mengajari anak Indonesia dribbling di outdoor court modern. |
| Activity | Morning Jogging Club | Grup kecil jogging di landscaped main loop saat fajar. |
| Facilities | CitraGrand Clubhouse | Clubhouse kontemporer dengan pool dan gym terlihat, resort-like namun urban. |
| Facilities | Jogging Track & Bike Lane | Jalur sepeda dan jogging terpisah, aman, hijau, resident aktif. |
| Facilities | Basketball Court | Lapangan basket baru di dekat clubhouse, clean architectural visualization yang realistis. |
| Facilities | Masjid CitraGrand | Masjid modern tropis di central park, warga datang untuk salat, suasana damai. |
| Events | Weekend Farmers Market | Fresh produce market di clubhouse park, keluarga muda berbelanja. |
| Events | Fun Bike Cibubur | Community cycling di boulevard CBD, dinamis dan aman. |
| Events | Night Food Bazaar | Curated food bazaar di commercial row, warm string lights, ramai secukupnya. |
| Events | Independence Day Ceremony | Upacara komunitas di central park, merah-putih elegan tanpa tulisan. |
| Nearby | Trans Studio Mall Cibubur | Exterior mall modern saat sore, family arrival, hindari logo palsu. |
| Nearby | LRT Harjamukti Station | Kereta LRT dan stasiun modern, commuter Indonesia, clean urban mobility. |
| Nearby | RS Permata Cibubur | Exterior rumah sakit modern dan terpercaya, tanpa tulisan buatan AI. |
| Nearby | Taman Wiladatika | Keluarga berjalan di taman hijau luas, landmark taman secara natural. |
| Offer | 15% Off Weekend Brunch | Featured 2.4:1; brunch di clubhouse café di kanan, kiri kosong untuk copy. |
| Offer | Free Shuttle to LRT | Shuttle resident modern berhenti dekat stasiun LRT, penumpang naik. |
| Offer | 20% Off Family Rides | Keluarga Indonesia menikmati indoor amusement ride, tanpa IP berlisensi. |
| Offer | Buy 1 Get 1 Coffee | Dua specialty coffee di tenant CBD Walk, barista dan ambience modern. |

## CitraLand Surabaya / Tipe Canna Bukit Golf

Nuansa visual: resort township Surabaya Barat, mature landscape, warm tropical
sunlight, golf lifestyle, dan fasilitas keluarga.

| Kategori | Item | Arahan visual utama |
|---|---|---|
| Activity | Sunrise Golf Session | Golfer Indonesia melakukan tee-off saat sunrise di Ciputra Golf, fairway lebar dan embun pagi. |
| Activity | G-Walk Culinary Night | Keluarga menikmati al fresco dining di promenade saat malam, warm lights. |
| Activity | Tennis Practice | Dua resident latihan tenis pagi di Sports Club, action shot bersih. |
| Activity | Kids Water Playground | Anak-anak Indonesia bermain aman di splash pool warna-warni, orang tua mengawasi. |
| Facilities | Ciputra Golf, Club & Resto | Panoramic clubhouse dan fairway, golfer kecil sebagai skala. |
| Facilities | G-Walk Promenade | Pedestrian dining promenade yang rindang dan aktif pada blue hour. |
| Facilities | Fresh Market CitraLand | Pasar segar modern, produk tertata, shopper lokal, pagi hari. |
| Facilities | Sports Club | Exterior/interior sports club dengan pool/court, resident aktif. |
| Events | G-Walk Food Festival | Food festival outdoor premium, culinary stalls, keluarga, sore menjelang malam. |
| Events | UC Campus Expo | Mahasiswa Indonesia berdiskusi di expo kampus modern, tanpa banner terbaca. |
| Events | Golf Charity Tournament | Tournament tee-off, beberapa golfer dan caddy, premium documentary style. |
| Events | Car Free Day CitraLand | Boulevard penuh pesepeda, pelari, dan keluarga pada Minggu pagi. |
| Nearby | Pakuwon Mall | Mall exterior modern Surabaya Barat saat blue hour, tanpa signage palsu. |
| Nearby | National Hospital | Exterior rumah sakit premium, terang, bersih, akses kendaraan jelas. |
| Nearby | Universitas Ciputra | Kampus modern dengan mahasiswa berjalan, arsitektur dan plaza sebagai fokus. |
| Nearby | G-Walk | Promenade kuliner dengan outdoor seating dan pohon rindang. |
| Offer | 20% Off Green Fee | Featured 2.4:1; golfer dan golf cart di kanan, sunrise fairway, kiri kosong untuk copy. |
| Offer | Buy 1 Get 1 Bubble Tea | Dua gelas bubble tea premium di meja G-Walk, tanpa logo/tulisan. |
| Offer | Free Parking for 2 Hours | Mobil masuk parking mall modern, clean and convenient. |
| Offer | Rp25K Market Voucher | Keranjang fresh produce premium di pasar modern, tangan shopper Indonesia. |

## Explore

Explore memakai kartu portrait `1080 × 1200 px`. Judul putih berada di bagian
bawah, jadi area bawah perlu memiliki kontras cukup baik.

| File target | Judul UI | Arahan gambar |
|---|---|---|
| `explore_eco_club.webp` | Eco Club | Hero exterior clubhouse dan pool, portrait, lush, morning light. |
| `explore_cluster_rhine.webp` | Cluster Rhine | Gerbang/streetscape rumah modern tropis, portrait architectural photography. |
| `explore_new_park_avenue.webp` | New Park Avenue Show Unit | Show unit modern dengan facade dan landscape premium, golden hour. |
| `explore_tiber_highland.webp` | Tiber Highland | Rumah cluster di kontur hijau dengan view perbukitan Sentul, atmospheric. |

## Urutan produksi yang disarankan

1. Tiga promo carousel New Park Avenue.
2. Empat Activity Citra Sentul Raya.
3. Empat Explore cards.
4. Facilities dan featured offer Citra Sentul Raya.
5. CitraGrand Cibubur CBD.
6. CitraLand Surabaya.

Format delivery yang disarankan: WebP quality 82–88, sRGB, tanpa metadata
sensitif. Simpan master PNG/JPEG resolusi penuh sebelum konversi.
