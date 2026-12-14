import '../../models/mission.dart';

List<Mission> buildUiUxMissions() {
  return const [
    // ================= ARENA 1: LEMBAH PEMULA (Misi 1.1 - 1.3) =================
    Mission(
      id: 'uiux_1_1',
      order: 1,
      groupOrder: 1,
      partOrder: 1,
      arenaIndex: 0,
      arenaName: 'Lembah Pemula',
      title: 'Audit Heuristic Halaman Login',
      estimatedDuration: '1 Hari',
      xpReward: 60,
      description:
          'Studi Kasus 1: Pilih satu aplikasi/website UMKM lokal yang alur login-nya membingungkan. Lakukan audit heuristic (kontras warna, ukuran tombol, pesan error) lalu buat desain ulang versi mobile yang bersih dan mudah dipahami.',
      learningMaterial: [
        'Visibility of System Status|Pengguna harus selalu tahu apa yang sedang terjadi. Saat tombol Masuk ditekan, tampilkan indikator loading agar pengguna tidak menekan berkali-kali.',
        'Match Between System and Real World|Gunakan bahasa manusia yang akrab seperti "Email atau Kata Sandi Salah" daripada kode teknis "Error 401 Unauthorized".',
        'Error Prevention|Nonaktifkan tombol atau tampilkan petunjuk format sebelum pengguna melakukan kesalahan, misalnya tanda syarat minimal 8 karakter di bawah kolom password.',
        'Consistency & Standards|Letakkan ikon mata (lihat password) di sisi kanan dalam kolom input dan link "Lupa Password?" tepat di bawahnya sesuai kebiasaan pengguna mobile.',
      ],
      quizQuestions: [
        QuizQuestion(
          question:
              'Ketika pengguna menekan tombol "Masuk" dan server membutuhkan waktu 2 detik, prinsip heuristic apa yang harus diterapkan?',
          options: [
            'Biarkan layar diam tanpa perubahan agar terlihat minimalis',
            'Tampilkan spinner loading pada tombol untuk memberi tahu status sistem',
            'Langsung kembalikan pengguna ke halaman splash screen',
          ],
          correctIndex: 1,
          explanation:
              'Visibility of System Status menuntut antarmuka memberi umpan balik instan atas setiap aksi pengguna.',
        ),
        QuizQuestion(
          question:
              'Pesan error manakah yang paling sesuai dengan prinsip "Match Between System and Real World"?',
          options: [
            'AuthException: Invalid credentials payload (code 401)',
            'Email atau kata sandi yang kamu masukkan belum cocok. Coba periksa kembali.',
            'NullPointerException at LoginController.dart:42',
          ],
          correctIndex: 1,
          explanation:
              'Bahasa yang ramah dan jelas membantu pengguna awam langsung memahami masalahnya.',
        ),
        QuizQuestion(
          question:
              'Mengapa ikon mata (show/hide password) penting pada halaman login mobile?',
          options: [
            'Mengurangi risiko typo saat mengetik di keyboard layar sentuh yang kecil',
            'Hanya sebagai hiasan agar kolom input terlihat penuh',
            'Supaya password tersimpan otomatis di galeri foto',
          ],
          correctIndex: 0,
          explanation:
              'Keyboard mobile rawan salah ketik; fitur intip password mencegah kegagalan login berulang.',
        ),
      ],
      requirements: [
        'Dokumentasikan minimal 3 temuan masalah UX pada halaman login lama',
        'Buat wireframe & desain high-fidelity halaman login baru (Figma)',
        'Pastikan ukuran target sentuh tombol minimal 48dp dan kontras teks jelas',
      ],
      checkedRequirements: [false, false, false],
      status: MissionStatus.active,
    ),
    Mission(
      id: 'uiux_1_2',
      order: 2,
      groupOrder: 1,
      partOrder: 2,
      arenaIndex: 0,
      arenaName: 'Lembah Pemula',
      title: 'Kontras Warna & Tipografi Mobile',
      estimatedDuration: '1 Hari',
      xpReward: 70,
      description: 'Bagian 2 dari Studi Kasus Audit & Redesign Login UMKM.',
      learningMaterial: [
        'Rasio Kontras WCAG AA|Teks normal wajib memiliki rasio kontras minimal 4.5:1 terhadap latar belakangnya. Hindari teks abu-abu muda (#CBD5E1) di atas latar putih.',
        'Ukuran Font Minimal|Gunakan ukuran minimal 14–16 sp untuk teks isi (body) dan label input agar pengguna tidak perlu menyipitkan mata.',
        'Hierarki Visual|Bedakan judul utama, subjudul penjelas, dan teks bantuan menggunakan ketebalan (font weight) dan warna yang kontras.',
        'Aksesibilitas Buta Warna|Jangan hanya mengandalkan warna merah untuk menandakan error—tambahkan ikon peringatan dan teks penjelasan di bawah input.',
      ],
      quizQuestions: [
        QuizQuestion(
          question:
              'Berapakah rasio kontras minimal menurut standar WCAG AA untuk teks ukuran normal?',
          options: ['1.5 : 1', '4.5 : 1', '10 : 1'],
          correctIndex: 1,
          explanation:
              'WCAG AA menetapkan minimal 4.5:1 untuk teks normal dan 3:1 untuk teks besar.',
        ),
        QuizQuestion(
          question:
              'Mengapa menandai error hanya dengan garis tepi merah saja kurang aksesibel?',
          options: [
            'Pengguna dengan gangguan penglihatan warna bisa melewatkannya tanpa ikon & teks',
            'Warna merah tidak bisa dirender di layar AMOLED',
            'Garis merah memperlambat koneksi internet',
          ],
          correctIndex: 0,
          explanation:
              'Menggabungkan warna, ikon, dan pesan teks memastikan semua pengguna memahami error.',
        ),
        QuizQuestion(
          question:
              'Ukuran font yang paling nyaman untuk teks input dan body di aplikasi mobile adalah...',
          options: ['8 sp - 10 sp', '14 sp - 16 sp', '32 sp - 40 sp'],
          correctIndex: 1,
          explanation:
              'Ukuran 14–16 sp memberikan keterbacaan optimal di jarak pandang normal ponsel.',
        ),
      ],
      requirements: [],
      checkedRequirements: [],
      status: MissionStatus.locked,
    ),
    Mission(
      id: 'uiux_1_3',
      order: 3,
      groupOrder: 1,
      partOrder: 3,
      arenaIndex: 0,
      arenaName: 'Lembah Pemula',
      title: 'Ergonomi Tombol & Thumb Zone',
      estimatedDuration: '1 Hari',
      xpReward: 80,
      description: 'Bagian 3 dari Studi Kasus Audit & Redesign Login UMKM.',
      learningMaterial: [
        'Target Sentuh 48dp|Area klik tombol primer di mobile minimal berukuran 48x48 dp (atau tinggi 48–52 px) agar ujung jari tidak meleset.',
        'Thumb Zone (Zona Jempol)|Sebagian besar pengguna memegang HP dengan satu tangan. Letakkan tombol CTA utama di area bawah-tengah yang mudah dijangkau jempol.',
        'Jarak Antar Elemen|Beri jarak minimal 8–12 dp antar tombol yang berdekatan agar pengguna tidak salah menekan tombol "Daftar" saat ingin menekan "Masuk".',
        'Single Primary Action|Dalam satu layar login, cukup tampilkan 1 tombol utama berwarna solid (Indigo/Primer) agar fokus pengguna tidak terpecah.',
      ],
      quizQuestions: [
        QuizQuestion(
          question:
              'Di area layar ponsel manakah tombol CTA utama paling nyaman ditempatkan untuk penggunaan satu tangan?',
          options: [
            'Pojok kiri paling atas',
            'Area bawah-tengah yang mudah dijangkau oleh jempol (Thumb Zone)',
            'Tepat di pinggir kanan atas dekat baterai',
          ],
          correctIndex: 1,
          explanation:
              'Jempol paling mudah menjangkau area bawah dan tengah layar tanpa mengubah genggaman.',
        ),
        QuizQuestion(
          question:
              'Apa risiko jika dua tombol ("Masuk" dan "Batal") diletakkan terlalu rapat tanpa jarak?',
          options: [
            'Pengguna berisiko salah tekan (fat-finger error)',
            'Ukuran APK menjadi dua kali lipat',
            'Font berubah menjadi miring',
          ],
          correctIndex: 0,
          explanation:
              'Jarak minimal 8–12 dp mencegah sentuhan tidak disengaja pada tombol di sebelahnya.',
        ),
        QuizQuestion(
          question:
              'Mengapa sebaiknya hanya ada satu tombol solid berwarna primer pada layar login?',
          options: [
            'Menjaga hierarki visual sehingga mata pengguna langsung tertuju pada aksi utama',
            'Karena Flutter hanya mendukung satu warna per halaman',
            'Agar pengguna bingung memilih aksi',
          ],
          correctIndex: 0,
          explanation:
              'Satu tombol primer memperjelas jalur aksi utama dan mengurangi keraguan.',
        ),
      ],
      requirements: [],
      checkedRequirements: [],
      status: MissionStatus.locked,
    ),

    // ================= ARENA 2: HUTAN STRATEGI (Misi 2.1 - 2.3) =================
    Mission(
      id: 'uiux_2_1',
      order: 4,
      groupOrder: 2,
      partOrder: 1,
      arenaIndex: 1,
      arenaName: 'Hutan Strategi',
      title: 'Pemetaan User Flow Checkout',
      estimatedDuration: '1 Hari',
      xpReward: 70,
      description:
          'Studi Kasus 2: Rancang alur checkout e-commerce yang ringkas dalam 3 langkah: (1) Keranjang & Alamat, (2) Pengiriman & Pembayaran, (3) Konfirmasi. Fokus pada pengurangan beban kognitif pengguna agar tidak batal membeli.',
      learningMaterial: [
        'Happy Path vs Edge Case|Selain alur normal hingga pembayaran sukses, petakan juga skenario voucher tidak berlaku, stok habis, atau alamat belum diisi.',
        'Mengurangi Langkah Tak Perlu|Hilangkan form yang tidak relevan saat checkout (seperti meminta tanggal lahir atau ulangi email) demi mempercepat konversi.',
        'Simpan Alamat Otomatis|Untuk pengguna berulang, langsung tampilkan alamat utama terpilih dengan tombol "Ubah" daripada menyuruh mengetik ulang.',
        'Guest Checkout|Pertimbangkan opsi beli cepat tanpa paksaan membuat akun panjang di awal agar pembeli baru tidak kabur.',
      ],
      quizQuestions: [
        QuizQuestion(
          question:
              'Manakah yang merupakan contoh Edge Case dalam perancangan User Flow checkout?',
          options: [
            'Pengguna berhasil membayar dan melihat halaman terima kasih',
            'Stok barang tiba-tiba habis atau kode promo kedaluwarsa saat mau bayar',
            'Pengguna melihat logo toko di beranda',
          ],
          correctIndex: 1,
          explanation:
              'Edge case adalah kondisi tidak ideal yang tetap harus dirancang solusinya agar user tidak buntu.',
        ),
        QuizQuestion(
          question:
              'Mengapa formulir checkout sebaiknya tidak meminta data yang tidak berhubungan dengan pengiriman/pembayaran?',
          options: [
            'Setiap kolom tambahan meningkatkan risiko pengguna batal belanja (drop-off)',
            'Database tidak mampu menyimpan teks',
            'Agar halaman terlihat kosong',
          ],
          correctIndex: 0,
          explanation:
              'Semakin ringkas formulir, semakin tinggi tingkat penyelesaian checkout.',
        ),
        QuizQuestion(
          question:
              'Fitur apa yang sangat membantu pengguna berulang pada langkah alamat checkout?',
          options: [
            'Mengharuskan isi ulang kode pos setiap kali belanja',
            'Menampilkan alamat utama tersimpan secara otomatis dengan opsi Ubah',
            'Menghapus seluruh isi keranjang',
          ],
          correctIndex: 1,
          explanation:
              'Default alamat tersimpan memangkas waktu checkout secara signifikan.',
        ),
      ],
      requirements: [
        'Susun user flow dari keranjang belanja hingga halaman sukses pembayaran',
        'Buat komponen progress stepper 3 tahap yang konsisten di tiap layar',
        'Sertakan state validasi form dan ringkasan biaya yang transparan',
      ],
      checkedRequirements: [false, false, false],
      status: MissionStatus.locked,
    ),
    Mission(
      id: 'uiux_2_2',
      order: 5,
      groupOrder: 2,
      partOrder: 2,
      arenaIndex: 1,
      arenaName: 'Hutan Strategi',
      title: 'Progress Stepper & Beban Kognitif',
      estimatedDuration: '1 Hari',
      xpReward: 80,
      description: 'Bagian 2 dari Studi Kasus Alur Checkout 3 Langkah.',
      learningMaterial: [
        'Hukum Miller (Chunking)|Otak manusia lebih nyaman memproses 3–5 potongan informasi sekaligus. Pecah checkout panjang menjadi 3 tahap jelas.',
        'Desain Stepper Jelas|Bedakan 3 state pada stepper: Selesai (centang hijau), Aktif (lingkaran terisi + label tebal), dan Belum (abu-abu).',
        'Navigasi Kembali Aman|Pastikan jika pengguna menekan "Kembali" ke langkah 1, data yang sudah diisi di langkah 2 tidak hilang.',
        'Microcopy Menenangkan|Tambahkan teks kecil seperti "Langkah 2 dari 3 • Data aman terenkripsi" untuk membangun rasa percaya.',
      ],
      quizQuestions: [
        QuizQuestion(
          question:
              'Apa manfaat utama menerapkan prinsip Chunking (memecah menjadi 3 langkah) pada checkout?',
          options: [
            'Mengurangi beban kognitif sehingga form terasa lebih ringan dan cepat',
            'Membuat pengguna harus mengklik lebih banyak iklan',
            'Menghilangkan rincian harga',
          ],
          correctIndex: 0,
          explanation:
              'Langkah kecil yang terstruktur membuat proses terasa jauh lebih mudah diselesaikan.',
        ),
        QuizQuestion(
          question:
              'Tiga status visual yang wajib ada pada komponen Progress Stepper adalah...',
          options: [
            'Selesai, Aktif, dan Belum/Akan Datang',
            'Besar, Sedang, dan Kecil',
            'Pagi, Siang, dan Malam',
          ],
          correctIndex: 0,
          explanation:
              'Ketiga status ini memberi orientasi posisi yang jelas bagi pengguna.',
        ),
        QuizQuestion(
          question:
              'Apa yang harus terjadi saat pengguna kembali ke langkah sebelumnya di checkout?',
          options: [
            'Data yang sudah diisi tetap tersimpan agar tidak perlu mengetik ulang',
            'Semua input langsung direset menjadi kosong',
            'Aplikasi langsung keluar',
          ],
          correctIndex: 0,
          explanation:
              'Menjaga state input mencegah frustrasi dan pembatalan transaksi.',
        ),
      ],
      requirements: [],
      checkedRequirements: [],
      status: MissionStatus.locked,
    ),
    Mission(
      id: 'uiux_2_3',
      order: 6,
      groupOrder: 2,
      partOrder: 3,
      arenaIndex: 1,
      arenaName: 'Hutan Strategi',
      title: 'Ringkasan Biaya & Konfirmasi Aman',
      estimatedDuration: '1 Hari',
      xpReward: 90,
      description: 'Bagian 3 dari Studi Kasus Alur Checkout 3 Langkah.',
      learningMaterial: [
        'Transparansi Harga Total|Tampilkan Subtotal, Ongkos Kirim, Diskon, dan Total Bayar dengan jelas sebelum tombol "Bayar Sekarang" ditekan.',
        'Sticky Bottom Summary|Pada layar ponsel, sematkan total bayar dan tombol aksi di bagian bawah layar agar tetap terlihat saat user scroll.',
        'Konfirmasi Pembayaran|Setelah berhasil, tampilkan nomor pesanan, estimasi tiba, dan tombol "Lacak Pesanan" atau "Kembali Belanja".',
        'Pencegahan Double Payment|Nonaktifkan tombol bayar segera setelah ditekan pertama kali hingga proses selesai.',
      ],
      quizQuestions: [
        QuizQuestion(
          question:
              'Mengapa biaya pengiriman dan layanan harus terlihat jelas sebelum pengguna menekan tombol Bayar?',
          options: [
            'Biaya tersembunyi di akhir adalah alasan nomor satu pengguna membatalkan checkout',
            'Agar total harga terlihat lebih mahal',
            'Supaya pengguna tidak jadi memilih kurir',
          ],
          correctIndex: 0,
          explanation:
              'Transparansi biaya membangun kepercayaan dan menekan angka cart abandonment.',
        ),
        QuizQuestion(
          question:
              'Apa fungsi Sticky Bottom Bar pada halaman ringkasan checkout mobile?',
          options: [
            'Memastikan total tagihan dan tombol Bayar selalu mudah dijangkau tanpa scroll ulang',
            'Menutupi daftar barang yang dibeli',
            'Menambah iklan pop-up',
          ],
          correctIndex: 0,
          explanation:
              'Sticky CTA memudahkan pengguna mengeksekusi pembayaran kapan saja mereka siap.',
        ),
        QuizQuestion(
          question:
              'Informasi penting apa yang harus ada di halaman sukses pembayaran?',
          options: [
            'Nomor pesanan, rincian ringkas, estimasi pengiriman, dan tombol langkah selanjutnya',
            'Hanya teks "OK" tanpa konteks',
            'Formulir pendaftaran ulang dari awal',
          ],
          correctIndex: 0,
          explanation:
              'Halaman sukses yang informatif memberi kepastian bahwa transaksi tercatat aman.',
        ),
      ],
      requirements: [],
      checkedRequirements: [],
      status: MissionStatus.locked,
    ),

    // ================= ARENA 3: NGARAI TANTANGAN (Misi 3.1 - 3.3) =================
    Mission(
      id: 'uiux_3_1',
      order: 7,
      groupOrder: 3,
      partOrder: 1,
      arenaIndex: 2,
      arenaName: 'Ngarai Tantangan',
      title: 'Token Warna & Semantic Palette',
      estimatedDuration: '1 Hari',
      xpReward: 80,
      description:
          'Studi Kasus 3: Bangun fondasi Mini Design System agar desain produk konsisten dan siap diserahkan ke developer. Susun token warna, skala tipografi, serta komponen tombol dan input.',
      learningMaterial: [
        'Aturan 60-30-10|Gunakan 60% warna netral/latar (#F8FAFC / #FFFFFF), 30% warna sekunder/teks, dan 10% warna aksen utama (#4F46E5) agar UI bersih.',
        'Naming Token Semantik|Beri nama token berdasarkan fungsi (misal `color-primary`, `surface-card`, `text-danger`), bukan nama warna mentah (`blue-500`).',
        'Status Colors|Siapkan warna khusus untuk Success (Hijau), Warning (Kuning/Emas), dan Error (Merah) beserta versi background lembutnya.',
        'Handoff ke Developer|Dokumentasikan kode HEX setiap token agar programmer bisa langsung menyalinnya ke tema aplikasi.',
      ],
      quizQuestions: [
        QuizQuestion(
          question:
              'Manakah penamaan Design Token yang paling tepat untuk kebutuhan Design System?',
          options: [
            'color-biru-langit-cerah',
            'color-surface-card dan color-action-primary',
            'warna-tombol-123',
          ],
          correctIndex: 1,
          explanation:
              'Penamaan semantik menjelaskan fungsi elemen sehingga mudah dikelola jika tema berubah.',
        ),
        QuizQuestion(
          question:
              'Dalam aturan 60-30-10, porsi terbesar (60%) sebaiknya diisi oleh...',
          options: [
            'Warna latar dan ruang netral yang menenangkan mata',
            'Warna merah menyala di seluruh layar',
            'Gradien warna-warni neon',
          ],
          correctIndex: 0,
          explanation:
              'Dominasi warna netral membuat elemen aksi utama (10%) langsung menonjol.',
        ),
        QuizQuestion(
          question:
              'Mengapa warna status Error perlu memiliki versi background lembut (misal #FEE2E2) dan teks gelap (#DC2626)?',
          options: [
            'Agar kotak peringatan nyaman dibaca sekaligus memiliki kontras teks yang tinggi',
            'Supaya teks error tidak terlihat oleh pengguna',
            'Untuk menghemat baterai',
          ],
          correctIndex: 0,
          explanation:
              'Kombinasi soft tint + dark text menjaga keterbacaan tanpa menyilaukan mata.',
        ),
      ],
      requirements: [
        'Tentukan palet warna utama, netral, dan status (sukses, error, peringatan)',
        'Buat skala tipografi minimal 5 level (Heading, Title, Body, Label, Caption)',
        'Buat komponen Button & TextField dengan state Default, Focus, dan Disabled',
      ],
      checkedRequirements: [false, false, false],
      status: MissionStatus.locked,
    ),
    Mission(
      id: 'uiux_3_2',
      order: 8,
      groupOrder: 3,
      partOrder: 2,
      arenaIndex: 2,
      arenaName: 'Ngarai Tantangan',
      title: 'Skala Tipografi & Spacing 8pt Grid',
      estimatedDuration: '1 Hari',
      xpReward: 90,
      description: 'Bagian 2 dari Studi Kasus Mini Design System.',
      learningMaterial: [
        'Skala Tipografi 5 Level|Definisikan Display/Heading (22-24sp), Title (16-18sp), Body (14sp), Label (12sp), dan Caption (11sp) dengan line-height 1.3–1.5x.',
        'Sistem 8pt Grid|Gunakan kelipatan 4 atau 8 (4, 8, 12, 16, 24, 32 dp) untuk seluruh padding, margin, dan jarak antar kartu agar tata letak selalu rapi.',
        'Line Length Nyaman|Pada mobile, jaga panjang baris paragraf tetap ringkas dan beri jarak antar paragraf agar tidak seperti "tembok teks".',
        'Konsistensi Border Radius|Samakan lengkungan sudut kartu (misal 16dp) dan tombol (12–14dp) di seluruh aplikasi.',
      ],
      quizQuestions: [
        QuizQuestion(
          question:
              'Dalam sistem 8pt Grid, nilai spacing manakah yang konsisten untuk padding kartu dan jarak antar elemen?',
          options: ['7 dp, 13 dp, 19 dp', '8 dp, 16 dp, 24 dp', '1 dp, 3 dp, 5 dp'],
          correctIndex: 1,
          explanation:
              'Kelipatan 8 (dan 4 untuk jarak mikro) menciptakan ritme visual yang harmonis.',
        ),
        QuizQuestion(
          question:
              'Berapa line-height (jarak antar baris) yang ideal untuk teks paragraf Body di aplikasi mobile?',
          options: ['0.8x', '1.4x - 1.5x', '3.0x'],
          correctIndex: 1,
          explanation:
              'Line-height 1.4x–1.5x memberi ruang napas antar baris sehingga teks mudah dibaca.',
        ),
        QuizQuestion(
          question:
              'Mengapa skala tipografi harus dibatasi (misal 5 level saja) dalam Design System?',
          options: [
            'Mencegah ukuran font acak yang merusak konsistensi dan hierarki informasi',
            'Karena Figma hanya mengizinkan 5 teks per file',
            'Agar semua teks berukuran sama persis',
          ],
          correctIndex: 0,
          explanation:
              'Skala yang terdefinisi mempercepat desain sekaligus mempermudah implementasi kode.',
        ),
      ],
      requirements: [],
      checkedRequirements: [],
      status: MissionStatus.locked,
    ),
    Mission(
      id: 'uiux_3_3',
      order: 9,
      groupOrder: 3,
      partOrder: 3,
      arenaIndex: 2,
      arenaName: 'Ngarai Tantangan',
      title: 'Komponen Interaktif & State UI',
      estimatedDuration: '2 Hari',
      xpReward: 100,
      description: 'Bagian 3 dari Studi Kasus Mini Design System.',
      learningMaterial: [
        'Variants di Figma|Gunakan fitur Component Properties/Variants untuk menyatukan ukuran (Small, Medium, Large) dan tipe tombol (Primary, Secondary, Outline).',
        'State Komponen Lengkap|Setiap TextField dan Button minimal harus memiliki tampilan Default, Focus/Pressed, Error, dan Disabled.',
        'Auto Layout|Terapkan Auto Layout pada komponen tombol dan kartu agar ukuran otomatis menyesuaikan panjang teks tanpa berantakan.',
        'Empty & Loading State|Komponen daftar/katalog juga perlu disertai desain saat data kosong atau sedang memuat.',
      ],
      quizQuestions: [
        QuizQuestion(
          question:
              'Fitur Figma apa yang paling membantu menjaga tombol tetap rapi saat teks di dalamnya berubah panjangnya?',
          options: ['Auto Layout', 'Flatten Image', 'Masking'],
          correctIndex: 0,
          explanation:
              'Auto Layout otomatis menyesuaikan padding dan lebar tombol mengikuti isi teksnya.',
        ),
        QuizQuestion(
          question:
              'Empat state wajib pada komponen TextField di Design System adalah...',
          options: [
            'Default, Focus, Error, dan Disabled',
            'Atas, Bawah, Kiri, Kanan',
            'Bulat, Kotak, Segitiga, Bintang',
          ],
          correctIndex: 0,
          explanation:
              'Keempat state tersebut mencakup seluruh interaksi pengguna saat mengisi formulir.',
        ),
        QuizQuestion(
          question:
              'Apa kegunaan merancang Component Variants sebelum handoff ke programmer?',
          options: [
            'Memastikan programmer melihat semua variasi ukuran dan status komponen dalam satu tempat',
            'Membuat file Figma lebih berat dibuka',
            'Menghilangkan kebutuhan warna',
          ],
          correctIndex: 0,
          explanation:
              'Dokumentasi variants yang rapi meminimalkan miskomunikasi antara desainer dan engineer.',
        ),
      ],
      requirements: [],
      checkedRequirements: [],
      status: MissionStatus.locked,
    ),

    // ================= ARENA 4: PUNCAK SALJU (Misi 4.1 - 4.3) =================
    Mission(
      id: 'uiux_4_1',
      order: 10,
      groupOrder: 4,
      partOrder: 1,
      arenaIndex: 3,
      arenaName: 'Puncak Salju',
      title: 'Menyusun Skenario Usability Testing',
      estimatedDuration: '1 Hari',
      xpReward: 80,
      description:
          'Studi Kasus 4: Uji prototipe alur checkout atau login yang sudah kamu buat kepada 3 orang target pengguna. Amati di mana mereka ragu-ragu atau salah klik tanpa membantu secara langsung.',
      learningMaterial: [
        'Skenario Tanpa Bocoran|Tulis skenario berbasis tujuan nyata ("Kamu ingin mengirim paket ke rumah temanmu..."), hindari kata-kata yang ada di tombol ("Klik tombol Lanjut").',
        'Kriteria Partisipan|Pilih 3–5 partisipan yang mendekati profil pengguna asli aplikasi UMKM/e-commerce.',
        'Warm-up & Consent|Jelaskan di awal bahwa yang diuji adalah desain aplikasinya, bukan kepintaran partisipan, agar mereka rileks dan jujur.',
        'Metrik Sederhana|Siapkan lembar catat: Task Success (Berhasil/Gagal), Time on Task, dan Jumlah Salah Klik.',
      ],
      quizQuestions: [
        QuizQuestion(
          question:
              'Mengapa fasilitator perlu menegaskan "Yang kami uji adalah desainnya, bukan kemampuan Anda" sebelum sesi testing?',
          options: [
            'Agar partisipan tidak takut salah dan berani memberi masukan jujur',
            'Supaya partisipan tidak usah menyelesaikan tugas',
            'Karena prototipe tidak bisa diklik',
          ],
          correctIndex: 0,
          explanation:
              'Rasa aman membuat partisipan bertindak alami dan mengungkapkan kebingungan sebenarnya.',
        ),
        QuizQuestion(
          question:
              'Contoh instruksi Task Scenario yang BEBAS dari bias petunjuk tombol adalah...',
          options: [
            '"Klik ikon keranjang di pojok kanan lalu tekan Checkout"',
            '"Kamu sudah memilih 1 kopi di keranjang. Coba selesaikan pembelian dengan kurir termurah."',
            '"Tekan tombol hijau besar di bawah layar"',
          ],
          correctIndex: 1,
          explanation:
              'Skenario yang baik memberi konteks tujuan tanpa membocorkan nama tombol.',
        ),
        QuizQuestion(
          question:
              'Berapa jumlah partisipan minimal yang menurut riset Jakob Nielsen sudah mampu mengungkap ~80% masalah usability utama?',
          options: ['3–5 partisipan', '500 partisipan', '1 partisipan saja'],
          correctIndex: 0,
          explanation:
              'Pengujian ke 3–5 orang sudah sangat efektif menemukan mayoritas masalah alur utama.',
        ),
      ],
      requirements: [
        'Siapkan skenario tugas (task scenario) tertulis sebelum sesi dimulai',
        'Lakukan sesi uji coba ke 3 partisipan dan catat waktu serta kendala mereka',
        'Buat rangkuman poin perbaikan prioritas berdasarkan temuan uji coba',
      ],
      checkedRequirements: [false, false, false],
      status: MissionStatus.locked,
    ),
    Mission(
      id: 'uiux_4_2',
      order: 11,
      groupOrder: 4,
      partOrder: 2,
      arenaIndex: 3,
      arenaName: 'Puncak Salju',
      title: 'Moderasi Sesi & Think-Aloud',
      estimatedDuration: '1 Hari',
      xpReward: 90,
      description: 'Bagian 2 dari Studi Kasus Usability Testing ke 3 Pengguna.',
      learningMaterial: [
        'Metode Think-Aloud|Minta partisipan mengucapkan apa yang sedang mereka pikirkan saat melihat layar ("Saya kira tombol ini untuk...").',
        'Aturan Tahan Diri|Jika partisipan diam kebingungan, tunggu 10–15 detik sebelum bertanya "Apa yang sedang Anda cari?"—jangan langsung memberi tahu jawabannya.',
        'Pertanyaan Terbuka|Hindari pertanyaan Ya/Tidak seperti "Apakah layarnya bagus?". Ganti dengan "Bagaimana pendapat Anda tentang alur langkah ini?".',
        'Catat Ekspresi & Keraguan|Momen ketika jari melayang ragu atau mengklik elemen yang bukan tombol adalah temuan emas.',
      ],
      quizQuestions: [
        QuizQuestion(
          question: 'Apa inti dari metode Think-Aloud dalam Usability Testing?',
          options: [
            'Partisipan menyuarakan isi pikiran mereka secara spontan saat mencoba prototipe',
            'Desainer membacakan seluruh isi materi presentasi dengan keras',
            'Partisipan dilarang berbicara selama sesi',
          ],
          correctIndex: 0,
          explanation:
              'Think-Aloud membantu desainer memahami ekspektasi mental pengguna di balik setiap klik.',
        ),
        QuizQuestion(
          question:
              'Manakah pertanyaan tindak lanjut yang paling netral dan tidak mengarahkan?',
          options: [
            '"Gampang banget kan pakai halaman ini?"',
            '"Menurut Anda, apa yang akan terjadi jika tombol ini ditekan?"',
            '"Bukankah warna birunya sangat bagus?"',
          ],
          correctIndex: 1,
          explanation:
              'Pertanyaan netral menggali pemahaman pengguna tanpa memaksa jawaban positif.',
        ),
        QuizQuestion(
          question:
              'Ketika partisipan berulang kali mengetuk teks yang sebenarnya bukan tombol, kesimpulannya adalah...',
          options: [
            'Visual teks tersebut terlalu mirip elemen interaktif dan perlu diperjelas hierarkinya',
            'Partisipan tidak bisa membaca',
            'Layar HP partisipan rusak',
          ],
          correctIndex: 0,
          explanation:
              'Kesalahan klik berulang menandakan masalah signifier/affordance pada desain.',
        ),
      ],
      requirements: [],
      checkedRequirements: [],
      status: MissionStatus.locked,
    ),
    Mission(
      id: 'uiux_4_3',
      order: 12,
      groupOrder: 4,
      partOrder: 3,
      arenaIndex: 3,
      arenaName: 'Puncak Salju',
      title: 'Sintesis Temuan & Matriks Prioritas',
      estimatedDuration: '1 Hari',
      xpReward: 100,
      description: 'Bagian 3 dari Studi Kasus Usability Testing ke 3 Pengguna.',
      learningMaterial: [
        'Severity Rating|Klasifikasikan temuan menjadi Critical (memblokir tugas), Major (menghambat signifikan), dan Minor (kosmetik).',
        'Actionable Recommendation|Setiap masalah harus diikuti solusi desain konkret, bukan sekadar keluhan.',
        'Matriks Dampak vs Usaha|Dahulukan perbaikan yang berdampak tinggi bagi pengguna namun cepat diterapkan (Quick Wins).',
        'Iterasi Desain|Terapkan perbaikan prioritas ke prototipe sebelum dipublikasikan ke portofolio.',
      ],
      quizQuestions: [
        QuizQuestion(
          question:
              'Temuan di mana 3 dari 3 partisipan gagal menyelesaikan pembayaran karena tombol tidak terlihat termasuk kategori...',
          options: ['Critical (Prioritas Utama)', 'Minor (Kosmetik)', 'Tidak penting'],
          correctIndex: 0,
          explanation:
              'Masalah yang memblokir alur utama harus segera diperbaiki sebelum rilis.',
        ),
        QuizQuestion(
          question: 'Apa yang dimaksud dengan "Quick Wins" dalam matriks prioritas perbaikan?',
          options: [
            'Perbaikan dengan dampak tinggi ke pengalaman pengguna dan usaha pengerjaan rendah',
            'Fitur paling sulit yang butuh waktu 6 bulan',
            'Menghapus seluruh halaman aplikasi',
          ],
          correctIndex: 0,
          explanation:
              'Quick Wins memberikan peningkatan UX tercepat dengan biaya paling efisien.',
        ),
        QuizQuestion(
          question:
              'Mengapa hasil iterasi setelah Usability Testing sangat disukai rekruter di portofolio?',
          options: [
            'Membuktikan desainmu didasarkan pada validasi pengguna nyata, bukan asumsi pribadi',
            'Hanya untuk memperbanyak halaman PDF',
            'Supaya desain terlihat belum selesai',
          ],
          correctIndex: 0,
          explanation:
              'Kemampuan beriterasi berdasarkan data testing adalah ciri Product Designer profesional.',
        ),
      ],
      requirements: [],
      checkedRequirements: [],
      status: MissionStatus.locked,
    ),

    // ================= ARENA 5: BENTENG PUNCAK (Misi 5.1 - 5.3) =================
    Mission(
      id: 'uiux_5_1',
      order: 13,
      groupOrder: 5,
      partOrder: 1,
      arenaIndex: 4,
      arenaName: 'Benteng Puncak',
      title: 'Struktur Storytelling Studi Kasus',
      estimatedDuration: '2 Hari',
      xpReward: 110,
      description:
          'Studi Kasus 5: Gabungkan seluruh proses Misi 1–4 menjadi satu studi kasus portofolio yang terstruktur (Masalah, Riset/Audit, Solusi Desain, Hasil Testing, dan Refleksi) di Notion, Behance, atau Medium.',
      learningMaterial: [
        'Hook & Ringkasan Proyek|Buka studi kasus dengan konteks singkat: Peranmu, Durasi, Masalah Utama, dan Ringkasan Dampak.',
        'Alur Problem → Process → Solution → Impact|Rekruter hanya punya 1–2 menit; gunakan subjudul tebal agar mudah di-skim.',
        'Rasionalisasi Keputusan|Jelaskan "Mengapa memilih bottom sheet/3 langkah", bukan hanya memajang gambar akhir.',
        'Refleksi Jujur|Ceritakan 1 hal yang kamu pelajari atau akan kamu lakukan berbeda di proyek berikutnya.',
      ],
      quizQuestions: [
        QuizQuestion(
          question:
              'Berapa rata-rata waktu awal rekruter memindai halaman studi kasus portofolio?',
          options: [
            '1–2 menit (skimming cepat)',
            '3 jam penuh',
            'Tidak pernah dilihat',
          ],
          correctIndex: 0,
          explanation:
              'Karena waktu skimming singkat, subjudul yang jelas dan ringkasan di awal sangat krusial.',
        ),
        QuizQuestion(
          question:
              'Mengapa menjelaskan "alasan memilih komponen" lebih bernilai daripada hanya memajang mockup cantik?',
          options: [
            'Menunjukkan pola pikir pemecahan masalah dan pertimbangan UX di balik visual',
            'Karena gambar tidak bisa diunggah ke Notion',
            'Untuk menyembunyikan hasil desain',
          ],
          correctIndex: 0,
          explanation:
              'Rekruter merekrut pemecah masalah (problem solver), bukan sekadar peniru visual Dribbble.',
        ),
        QuizQuestion(
          question: 'Menulis bagian "Refleksi & Pembelajaran" di akhir studi kasus menunjukkan...',
          options: [
            'Kedewasaan profesional dan growth mindset untuk terus berkembang',
            'Bahwa proyek tersebut gagal total',
            'Ketidaktahuan terhadap tools',
          ],
          correctIndex: 0,
          explanation:
              'Refleksi menunjukkan kemampuan mengevaluasi karya secara objektif.',
        ),
      ],
      requirements: [
        'Tulis narasi studi kasus dengan struktur Problem → Process → Solution → Impact',
        'Sertakan visual perbandingan Before-After dan insight dari Usability Testing',
        'Pastikan tautan portofolio dapat diakses publik tanpa perlu meminta izin akses',
      ],
      checkedRequirements: [false, false, false],
      status: MissionStatus.locked,
    ),
    Mission(
      id: 'uiux_5_2',
      order: 14,
      groupOrder: 5,
      partOrder: 2,
      arenaIndex: 4,
      arenaName: 'Benteng Puncak',
      title: 'Visual Before-After & Bukti Riset',
      estimatedDuration: '2 Hari',
      xpReward: 120,
      description: 'Bagian 2 dari Studi Kasus Portofolio Lengkap.',
      learningMaterial: [
        'Anotasi Desain|Tambahkan panah dan keterangan singkat pada gambar Before-After agar pembaca langsung melihat perubahannya.',
        'Resolusi Tajam|Ekspor gambar minimal 2x dari Figma supaya teks di dalam mockup tidak pecah saat diperbesar.',
        'Bukti Proses Nyata|Sertakan foto sketsa, wireframe kasar, atau tabel temuan Usability Testing sebagai bukti autentisitas.',
        'Mockup Bersih|Hindari bingkai HP yang terlalu miring/3D berlebihan jika membuat detail UI sulit dibaca.',
      ],
      quizQuestions: [
        QuizQuestion(
          question:
              'Cara terbaik menyajikan gambar Before-After agar perubahannya langsung dipahami pembaca adalah...',
          options: [
            'Berikan anotasi/label singkat menunjuk poin perbaikan spesifik',
            'Tampilkan gambar beresolusi rendah tanpa teks',
            'Sembunyikan gambar Before',
          ],
          correctIndex: 0,
          explanation:
              'Anotasi memandu mata pembaca langsung ke inti solusi desainmu.',
        ),
        QuizQuestion(
          question:
              'Mengapa menampilkan wireframe kasar atau tabel temuan testing penting di portofolio?',
          options: [
            'Membuktikan kamu benar-benar melalui proses riset dan iterasi',
            'Membuat portofolio terlihat berantakan',
            'Menggantikan desain akhir',
          ],
          correctIndex: 0,
          explanation:
              'Artefak proses memberi kredibilitas tinggi terhadap kualitas karyamu.',
        ),
        QuizQuestion(
          question:
              'Kapan bingkai mockup 3D miring sebaiknya dihindari dalam studi kasus?',
          options: [
            'Saat membuat teks dan detail komponen UI menjadi terlalu kecil atau sulit dibaca',
            'Selalu wajib dipakai di setiap gambar',
            'Saat ukuran layar desktop besar',
          ],
          correctIndex: 0,
          explanation:
              'Keterbacaan antarmuka selalu lebih penting daripada efek dekoratif.',
        ),
      ],
      requirements: [],
      checkedRequirements: [],
      status: MissionStatus.locked,
    ),
    Mission(
      id: 'uiux_5_3',
      order: 15,
      groupOrder: 5,
      partOrder: 3,
      arenaIndex: 4,
      arenaName: 'Benteng Puncak',
      title: 'Publikasi Publik & Audit Link Final',
      estimatedDuration: '1 Hari',
      xpReward: 150,
      description: 'Bagian 3 dari Studi Kasus Portofolio Lengkap.',
      learningMaterial: [
        'Uji Mode Incognito|Selalu buka link Notion/Behance/Figma/Drive kamu di browser mode Incognito untuk memastikan tidak meminta login.',
        'Custom URL / Ringkas|Rapikan tautan portofolio dan pastikan judul tab serta thumbnail preview-nya rapi saat dibagikan.',
        'Integrasi ke CV|Sematkan tautan portofolio yang bisa diklik langsung di bagian atas CV ATS-friendly kamu.',
        'Siap Presentasi|Latih cerita 3 menit untuk mempresentasikan studi kasus ini saat wawancara user!',
      ],
      quizQuestions: [
        QuizQuestion(
          question:
              'Cara paling akurat mengecek apakah link portofoliomu sudah benar-benar bisa diakses oleh HR adalah...',
          options: [
            'Membuka link tersebut di jendela Incognito / Private Browser tanpa login',
            'Mengeceknya sambil tetap login di akun sendiri',
            'Menanyakan ke diri sendiri',
          ],
          correctIndex: 0,
          explanation:
              'Mode Incognito mensimulasikan pengalaman rekruter yang belum memiliki akses akunmu.',
        ),
        QuizQuestion(
          question:
              'Di bagian mana link portofolio sebaiknya diletakkan pada CV?',
          options: [
            'Di bagian header kontak atas bersama email dan LinkedIn agar mudah diklik',
            'Disembunyikan di halaman paling akhir dengan font putih',
            'Tidak perlu dicantumkan',
          ],
          correctIndex: 0,
          explanation:
              'Header kontak adalah area pertama yang dilihat rekruter sebelum membaca pengalaman.',
        ),
        QuizQuestion(
          question:
              'Apa persiapan terbaik setelah portofolio terbit agar siap menghadapi wawancara user?',
          options: [
            'Berlatih mempresentasikan alur studi kasus secara ringkas dalam 3 menit',
            'Menghapus seluruh file Figma',
            'Menunggu tanpa latihan',
          ],
          correctIndex: 0,
          explanation:
              'Latihan pitch 3 menit membuatmu percaya diri menjawab pertanyaan pendalaman user.',
        ),
      ],
      requirements: [],
      checkedRequirements: [],
      status: MissionStatus.locked,
    ),
  ];
}
