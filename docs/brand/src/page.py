"""The identity page: problem, idea, directions tried, construction, use."""

from marks import *

P, F, W, S = "pass", "fail", "review", "skip"

CHECKS = [
    ("Akurasi GPS", "Seberapa tepat posisi yang dilaporkan ponsel."),
    ("Keaslian lokasi", "Posisi berasal dari GPS, bukan aplikasi lokasi palsu."),
    ("Area kerja", "Pegawai berada di dalam batas lokasi kerjanya."),
    ("Perangkat", "Ponsel dalam keadaan utuh, tidak dibobol."),
    ("Tantangan gerak", "Kedip dan tengok sesuai permintaan acak."),
    ("Wajah asli", "Bukan foto, bukan video di layar lain."),
    ("Kecocokan wajah", "Sama dengan templat pemilik akun."),
]

TRIED = [
    ("Bingkai dan token polos", draft(INK, LAPIS),
     "Sudah tenang dan rapi, tetapi tengahnya kosong. Tanda ini bisa milik aplikasi pemindai apa pun, dan tidak ada yang menyebut Tessera."),
    ("T tinggi dari ubin", tall(INK, LAPIS),
     "Huruf T terbaca dan jumlah ubinnya sudah tujuh. Sayangnya T yang kurus tenggelam di antara dua belas ubin bingkai, dan tokennya hilang."),
    ("T lebar dari ubin", wide(INK, LAPIS),
     "Lebih stabil daripada T tinggi, tetapi kakinya terlalu pendek. Pada 32 px terbaca sebagai pesawat atau salib."),
    ("T padat", solid(INK, LAPIS),
     "Paling mudah dibaca. Akan tetapi ubinnya menyatu, jadi cerita pemeriksaan satu per satu ikut hilang."),
    ("T tanpa bingkai", laid(INK, LAPIS),
     "Sederhana dan kuat di ukuran kecil. Tanpa bingkai tidak ada lagi hubungan dengan memindai wajah, dan bentuknya umum."),
    ("Token berhuruf T", mark(INK, LAPIS),
     "Dipilih. Bingkai dan token dari draf tetap ada, huruf T memberi nama, dan tujuh ubinnya punya arti masing-masing."),
]

LIVING = [
    ("Diterima", [P] * 7, True, "Tujuh pemeriksaan lulus. Token menjadi biru, persis seperti logo."),
    ("Foto ditolak", [P, P, P, P, P, F, S], False, "Gerakannya benar, tetapi gambar berasal dari layar. Wajah tidak dicocokkan."),
    ("Di luar area", [P, P, F, S, S, S, S], False, "Posisi asli, tetapi di luar pagar. Kamera tidak perlu dinilai."),
    ("Perlu tinjau", [P, P, P, P, P, P, W], False, "Skor wajah sedikit di bawah ambang. Supervisor yang memutuskan."),
]

COLOURS = [("Tinta", INK, "Bingkai, teks, pita kepala"), ("Lapis", LAPIS, "Token di latar terang, aksi utama"),
           ("Lapis terang", LIGHT, "Token di latar tinta"), ("Porselen", "#F1F3F6", "Latar halaman"),
           ("Ubin terang", PAPER, "Bingkai di latar tinta"), ("Lembar", "#FFFFFF", "Panel dan tanda terima")]

CSS = """
@font-face{font-family:"Instrument Sans";src:url(../../apps/tessera/assets/fonts/InstrumentSans_600.ttf);font-weight:600}
@font-face{font-family:"Hanken Grotesk";src:url(../../apps/tessera/assets/fonts/HankenGrotesk_400Regular.ttf);font-weight:400}
@font-face{font-family:"Hanken Grotesk";src:url(../../apps/tessera/assets/fonts/HankenGrotesk_600SemiBold.ttf);font-weight:600}
@font-face{font-family:"IBM Plex Mono";src:url(../../apps/tessera/assets/fonts/IBMPlexMono_400Regular.ttf)}
:root{--ink:#0F1B2D;--lapis:#2449C4;--light:#7D97FF;--on:#E9EDF5;--soft:#A9B5C9;--bg:#F1F3F6;--rule:#DDE1E8;--muted:#566073;--g:clamp(20px,5vw,96px)}
*{box-sizing:border-box}
body{margin:0;background:var(--bg);color:var(--ink);font:400 17px/1.6 "Hanken Grotesk",system-ui,sans-serif}
h1,h2,h3{font-family:"Instrument Sans",system-ui,sans-serif;font-weight:600;margin:0;text-wrap:balance}
h1{font-size:clamp(36px,4.6vw,76px);line-height:1.05;letter-spacing:-.03em}
h2{font-size:clamp(27px,2.7vw,42px);line-height:1.14;letter-spacing:-.022em}
h3{font-size:19px;line-height:1.3;letter-spacing:-.008em}
p{margin:0;max-width:66ch;text-wrap:pretty}svg{display:block;max-width:100%}
.w{max-width:1680px;margin:0 auto;padding:0 var(--g)}
.dark{background:var(--ink);color:var(--on)}.dark p{color:var(--on)}.dark .q,.dark .q p{color:var(--soft)}
.q{color:var(--muted);font-size:16px}
.hero{padding:clamp(28px,4vw,60px) 0 clamp(56px,7vw,110px)}
.hero .w{display:grid;grid-template-columns:minmax(0,1.15fr) minmax(0,.85fr);gap:clamp(32px,6vw,120px);align-items:center}
.hero p{margin-top:24px;font-size:clamp(17px,1.25vw,21px)}
.hero .big{width:min(100%,540px);justify-self:end}
section{padding:clamp(56px,6.5vw,112px) 0}
.two{display:grid;grid-template-columns:minmax(0,1fr) minmax(0,1fr);gap:clamp(28px,5vw,96px);align-items:center}
.stack>*+*{margin-top:18px}
.cards{display:grid;gap:clamp(14px,1.4vw,24px);margin-top:clamp(28px,3vw,48px)}
.c3{grid-template-columns:repeat(3,minmax(0,1fr))}.c4{grid-template-columns:repeat(4,minmax(0,1fr))}.c6{grid-template-columns:repeat(6,minmax(0,1fr))}
.try{background:#fff;border:1px solid var(--rule);border-radius:6px;padding:28px;display:grid;grid-template-columns:112px minmax(0,1fr);gap:26px}
.try p{margin-top:8px;font-size:15.5px;line-height:1.5}.try.win{border:2px solid var(--lapis);padding:27px}
.checks{list-style:none;margin:0;padding:0;border-top:1px solid #33445F}
.checks li{display:grid;grid-template-columns:44px 170px minmax(0,1fr);gap:16px;align-items:center;padding:13px 0;border-bottom:1px solid #33445F}
.checks b{font-weight:600;color:#fff}.checks span{color:var(--soft);font-size:15.5px;line-height:1.45}
.live h3{margin:20px 0 6px}.live p{font-size:15.5px;line-height:1.5}
.box{border-radius:6px;border:1px solid var(--rule);background:#fff;display:grid;place-items:center;min-height:210px;padding:32px}
.box.d{background:var(--ink);border-color:var(--ink)}figure{margin:0}figcaption{margin-top:10px;font-size:15px;color:var(--muted)}
.sizes{display:flex;align-items:end;gap:28px;flex-wrap:wrap}.sizes div{text-align:center;font:13px "IBM Plex Mono",monospace;color:var(--muted)}.sizes svg{margin:0 auto 10px}
.sw i{display:block;height:92px;border-radius:6px;border:1px solid var(--rule);margin-bottom:12px}.sw b{display:block;font-weight:600}.sw code{font:14px "IBM Plex Mono",monospace;color:var(--muted)}.sw p{font-size:15px;line-height:1.4;color:var(--muted);margin-top:4px}
table{width:100%;border-collapse:collapse;margin-top:28px}td,th{text-align:left;padding:13px 16px 13px 0;border-top:1px solid var(--rule);vertical-align:top;font-weight:400}th{white-space:nowrap}code{font:15px "IBM Plex Mono",monospace}
.type p{max-width:none}.type .q{margin-bottom:6px}.type>div{padding:22px 0;border-top:1px solid var(--rule)}
ul.no{margin:20px 0 0;padding-left:20px}ul.no li{margin:9px 0;max-width:62ch}
footer{padding:36px 0 52px;color:var(--soft);font-size:15px}footer .w{display:flex;justify-content:space-between;gap:24px;flex-wrap:wrap;align-items:center}
.lay rect,.lay path{animation:lay .5s cubic-bezier(.2,.8,.3,1) backwards;transform-box:fill-box;transform-origin:center}
@keyframes lay{from{opacity:0;transform:scale(.4)}}
@media(max-width:1180px){.c3,.c4{grid-template-columns:repeat(2,minmax(0,1fr))}.c6{grid-template-columns:repeat(3,minmax(0,1fr))}}
@media(max-width:820px){.hero .w,.two,.c3{grid-template-columns:minmax(0,1fr)}.hero .big{justify-self:start;width:260px}.checks li{grid-template-columns:36px minmax(0,1fr);gap:4px 14px}.checks span{grid-column:2}.try{grid-template-columns:76px minmax(0,1fr);gap:18px;padding:20px}.try.win{padding:19px}.c6{grid-template-columns:repeat(2,minmax(0,1fr))}th{white-space:normal}}
@media(max-width:520px){.c4{grid-template-columns:minmax(0,1fr)}}
@media(prefers-reduced-motion:reduce){.lay rect,.lay path{animation:none}}
"""


def _hero():
    """Tiles land one by one: frame first, then the token, then the T."""
    parts = frame(PAPER).split("/>")[:-1]
    out = "".join(f'{p} style="animation-delay:{i * 45}ms"/>' for i, p in enumerate(parts))
    o = 48 - SIDE / 2
    out += rect(o, o, SIDE, SIDE, SIDE_R, LIGHT).replace("/>", ' style="animation-delay:580ms"/>')
    for i, b in enumerate(seven()):
        out += rect(*b, R, INK).replace("/>", f' style="animation-delay:{820 + i * 90}ms"/>')
    return f'<div class="lay">{svg(out, label="Tanda Tessera")}</div>'


def _one(i):
    """The T with a single tile lit, used as the bullet of its check."""
    return svg("".join(rect(*b, R, LIGHT if j == i else "#33445F") for j, b in enumerate(seven())), 44, box="32 32 32 32")


def _ingredient(kind):
    pale = "#D3D9E4"
    if kind == "frame":
        return svg(frame(INK) + token(pale, small=False).replace('fill-rule="evenodd" ', ""), 132)
    if kind == "token":
        o = 48 - SIDE / 2
        return svg(frame(pale) + rect(o, o, SIDE, SIDE, SIDE_R, LAPIS), 132)
    return svg(frame(pale) + "".join(rect(*b, R, LAPIS) for b in seven()), 132)


def page(files):
    tried = "".join(
        f'<article class="try{" win" if n == len(TRIED) - 1 else ""}">{svg(m)}<div><h3>{t}</h3><p>{d}</p></div></article>'
        for n, (t, m, d) in enumerate(TRIED))
    checks = "".join(f"<li>{_one(i)}<b>{t}</b><span>{d}</span></li>" for i, (t, d) in enumerate(CHECKS))
    living = "".join(f'<div>{svg(seal(r, ok, True), box="24 24 48 48", label=t)}<h3>{t}</h3><p class="q">{d}</p></div>'
                     for t, r, ok, d in LIVING)
    swatches = "".join(f'<div class="sw"><i style="background:{c}"></i><b>{n}</b><code>{c}</code><p>{u}</p></div>' for n, c, u in COLOURS)
    sizes = "".join(f"<div>{svg(mark(INK, LAPIS, small=s <= 40), s)}{s} px</div>" for s in (96, 64, 40, 24))
    fav = files["favicon.svg"].replace("<svg ", '<svg width="16" height="16" ')

    def box(name, cap, dark=False, w=None):
        size = f' width="{w}"' if w else ""
        return (f'<figure><div class="box{" d" if dark else ""}"><img src="{name}" alt=""{size} style="max-width:100%"></div>'
                f"<figcaption>{cap}</figcaption></figure>")

    return f"""<!DOCTYPE html>
<html lang="id">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Cerita logo Tessera</title>
<link rel="icon" type="image/svg+xml" href="favicon.svg">
<style>{CSS}</style>
</head>
<body>
<header class="hero dark"><div class="w">
  <div><h1>Logo Tessera adalah gambar satu absen yang lulus semua pemeriksaan.</h1>
  <p>Halaman ini menjelaskan masalah yang harus dijawab logo, enam arah yang digambar, alasan satu arah dipilih, dan cara memakainya.</p></div>
  <div class="big">{_hero()}</div>
</div></header>

<section><div class="w two">
  <div class="stack"><h2>Masalahnya: absensi wajah mudah dicurigai</h2>
  <p>Pegawai bertanya ke mana foto wajahnya pergi. HR bertanya kenapa seseorang ditolak. Kebanyakan aplikasi hanya menjawab berhasil atau gagal.</p>
  <p>Tessera menjawab dengan tanda terima: tujuh pemeriksaan, masing-masing dengan hasilnya. Logonya harus membawa sikap yang sama, yaitu bisa dibuka dan dijelaskan.</p></div>
  <div class="stack"><h3>Yang harus dipenuhi logo</h3>
  <ul class="no"><li>Pantas dipasang perusahaan di gerbang gudang dan di layar HR.</li><li>Tidak memakai gambar wajah, karena Tessera tidak menyimpan foto wajah.</li><li>Menyebut namanya sendiri tanpa bantuan tulisan.</li><li>Tetap terbaca sebagai ikon ponsel, favicon, dan cap satu warna.</li></ul></div>
</div></section>

<section style="padding-top:0"><div class="w">
  <h2>Tiga bahan dari produknya sendiri</h2>
  <div class="cards c3">
    <article class="stack">{_ingredient("frame")}<h3>Bingkai pemindai</h3><p>Empat sudut yang mengunci wajah saat absen. Dua belas ubin kecil menggantikan garis siku yang dipakai hampir semua aplikasi pemindai.</p></article>
    <article class="stack">{_ingredient("token")}<h3>Token</h3><p>Tessera berarti kepingan mosaik. Di Romawi kuno kata yang sama dipakai untuk keping tanda masuk, jadi token berada di tengah sebagai bukti hadir.</p></article>
    <article class="stack">{_ingredient("t")}<h3>Tujuh ubin</h3><p>Huruf T disusun dari tujuh ubin karena setiap absen wajah melewati tujuh pemeriksaan. Tidak ada ubin yang hanya hiasan.</p></article>
  </div>
</div></section>

<section class="dark"><div class="w two">
  <div class="stack"><h2>Setiap ubin punya tugas</h2>
  <p>Palang T memeriksa tempat: tiga ubin untuk lokasi. Batangnya memeriksa ponsel dan orang: empat ubin, dari perangkat sampai wajah.</p>
  <p class="q">Urutannya sama dengan urutan di mesin verifikasi, dari kiri ke kanan lalu ke bawah.</p></div>
  <ol class="checks">{checks}</ol>
</div></section>

<section><div class="w">
  <h2>Enam arah yang digambar</h2>
  <p style="margin-top:14px">Penilaiannya ditulis apa adanya, termasuk kekurangan draf pertama.</p>
  <div class="cards c3">{tried}</div>
</div></section>

<section class="dark"><div class="w">
  <h2>Logo yang berubah mengikuti absennya</h2>
  <p style="margin-top:14px">Di aplikasi, token muncul di setiap tanda terima. Ubinnya diwarnai oleh hasil pemeriksaan yang sebenarnya, sehingga orang bisa mengenali alasan penolakan dari bentuknya.</p>
  <div class="cards c4 live">{living}</div>
</div></section>

<section><div class="w two">
  <div class="stack"><h2>Konstruksi</h2>
  <p>Kanvas 96 satuan. Ubin bingkai 13, nat 2,5, tepi 8. Token 46 dengan sudut 2,8. Ketebalan palang dan batang T sama, yaitu 8, supaya huruf terbaca sebagai satu bentuk.</p>
  <p>Ubin batang lebih pipih daripada ubin palang. Bila keempatnya dibuat persegi, T menjadi terlalu tinggi dan keluar dari token.</p>
  <p>Huruf T adalah lubang, bukan lapisan putih. Warna latar terlihat melaluinya, jadi tanda yang sama bisa dicetak di atas warna apa pun.</p></div>
  <img src="explore/construction.svg" alt="Gambar konstruksi: ubin 13, nat 2,5, tepi 8, token 46, palang 3 kali 8, batang 4 kali 4,75" style="width:100%;border-radius:6px">
</div></section>

<section style="padding-top:0"><div class="w">
  <h2>Bentuk yang tersedia</h2>
  <div class="cards c3">
    {box("tessera-lockup.svg", "Lockup di latar terang. Tulisan sudah menjadi garis.", w=300)}
    {box("tessera-lockup-reverse.svg", "Lockup di latar tinta.", True, 300)}
    {box("tessera-app-icon.svg", "Ikon aplikasi. Sudutnya dipotong oleh sistem.", w=132)}
    {box("tessera-mark.svg", "Tanda di latar terang.", w=120)}
    {box("tessera-mark-reverse.svg", "Tanda di latar tinta.", True, 120)}
    {box("tessera-mark-mono.svg", "Satu warna, untuk cap, ukiran, dan faks.", w=120)}
  </div>
  <div class="two" style="margin-top:clamp(40px,5vw,80px)">
    <div class="stack"><h3>Ukuran kecil digambar ulang</h3><p>Di bawah 40 px nat di dalam T menjadi buram, jadi ketujuh ubin disatukan. Pada 16 px bingkai dilepas dan yang tersisa hanya token.</p></div>
    <div class="sizes">{sizes}<div>{fav}16 px</div></div>
  </div>
</div></section>

<section style="padding-top:0"><div class="w">
  <h2>Warna dan huruf</h2>
  <div class="cards c6">{swatches}</div>
  <p class="q" style="margin-top:28px">Hijau, kuning tua, dan merah hanya untuk hasil pemeriksaan. Ketiganya tidak pernah menjadi warna logo.</p>
  <div class="type" style="margin-top:36px">
    <div><p class="q">Instrument Sans SemiBold, judul dan tulisan logo</p><p style="font:600 clamp(26px,3vw,44px)/1.15 'Instrument Sans';letter-spacing:-.02em">Selamat pagi, Dewi. Kamu di dalam area.</p></div>
    <div><p class="q">Hanken Grotesk, isi dan tombol</p><p style="font-size:20px">Gambar kamera hanya ada di memori perangkat dan tidak disimpan.</p></div>
    <div><p class="q">IBM Plex Mono, angka tanda terima</p><p style="font:20px 'IBM Plex Mono'">06.52.40&nbsp;&nbsp; 0,64&nbsp;&nbsp; 9 m</p></div>
  </div>
</div></section>

<section style="padding-top:0"><div class="w two" style="align-items:start">
  <div><h2>Aturan pakai</h2>
  <table>
    <tr><th>Ruang kosong</th><td>Selebar satu ubin bingkai di setiap sisi.</td></tr>
    <tr><th>Ukuran minimum</th><td>Lockup tinggi 24 px, tanda lengkap 41 px, versi kecil 20 px, favicon 16 px.</td></tr>
    <tr><th>Latar</th><td>Putih, porselen, atau tinta. Di atas foto pakai versi satu warna.</td></tr>
    <tr><th>Token hasil absen</th><td>Hanya untuk absen yang benar-benar ada. Jangan dipakai sebagai hiasan.</td></tr>
  </table></div>
  <div><h2>Yang dihindari</h2>
  <ul class="no"><li>Mengganti jumlah ubin. Dua belas untuk bingkai, tujuh untuk T.</li><li>Mewarnai logo dengan hijau atau merah. Warna itu milik hasil pemeriksaan.</li><li>Menaruh wajah atau siluet orang di dalam bingkai.</li><li>Memberi gradien, bayangan, atau memiringkan tanda.</li><li>Memakai bingkai tanpa token. Bingkai sendirian adalah pemindai biasa.</li></ul></div>
</div></section>

<footer class="dark"><div class="w"><img src="tessera-lockup-small-reverse.svg" alt="Tessera" height="34"><span>Dirancang oleh SCRIPTA Team. Semua bentuk digambar sendiri, dengan huruf berlisensi OFL.</span></div></footer>
</body>
</html>
"""
