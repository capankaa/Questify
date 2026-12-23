import '../models/challenge_item.dart';
import '../models/user_profile.dart';

class ChallengeData {
  static List<ScenarioChallenge> scenariosFor(CareerProfession profession) {
    switch (profession) {
      case CareerProfession.uiux:
        return const [
          ScenarioChallenge(
            id: 'uiux_sc_1',
            requiredLevel: 1,
            requiredCompletedMissions: 0,
            topicTag: 'Heuristic & Login',
            title: 'Halaman Login Bikin Bingung',
            scenario:
                'Aplikasi warung kopi lokal punya halaman login yang hanya menampilkan "Error 401" saat password salah, tanpa ikon lihat password, dan tombol Masuk tidak berubah saat loading.',
            question:
                'Jelaskan minimal 2 perbaikan UX beserta alasannya berdasarkan prinsip heuristic yang sudah kamu pelajari!',
            expectedKeywords: [
              'loading',
              'status',
              'pesan',
              'error',
              'bahasa',
              'mata',
              'password',
              'kontras',
              'tombol',
            ],
            rubricPoints: [
              'Menjelaskan indikator loading (Visibility of System Status)',
              'Mengubah pesan teknis menjadi bahasa ramah pengguna',
              'Menambahkan ikon show/hide password atau pencegahan error',
            ],
            sampleAnswer:
                'Tambahkan indikator loading di tombol Masuk agar pengguna tahu sistem sedang memproses. Ubah pesan "Error 401" menjadi "Email atau kata sandi salah" supaya mudah dipahami, lalu tambahkan ikon mata agar pengguna tidak salah ketik password.',
            rewardCoins: 65,
            rewardGems: 5,
          ),
          ScenarioChallenge(
            id: 'uiux_sc_2',
            requiredLevel: 2,
            requiredCompletedMissions: 3,
            topicTag: 'Aksesibilitas & Warna',
            title: 'Teks Promo Tidak Terbaca',
            scenario:
                'Tim marketing ingin memakai teks abu-abu muda di atas kartu putih dan hanya memberi garis tepi merah tipis ketika email tidak valid.',
            question:
                'Apa masalah aksesibilitas dari desain tersebut dan bagaimana solusinya?',
            expectedKeywords: [
              'kontras',
              'wcag',
              '4.5',
              'ikon',
              'buta warna',
              'teks',
              'ukuran',
              'baca',
            ],
            rubricPoints: [
              'Menyebut rasio kontras minimal WCAG AA (4.5:1)',
              'Menjelaskan dampak bagi pengguna buta warna',
              'Menambahkan ikon peringatan + teks bantuan jelas',
            ],
            sampleAnswer:
                'Teks abu-abu muda melanggar rasio kontras WCAG AA (minimal 4.5:1) sehingga sulit dibaca. Untuk error, jangan hanya mengandalkan warna merah—tambahkan ikon peringatan dan pesan teks agar ramah bagi pengguna buta warna.',
            rewardCoins: 80,
            rewardGems: 6,
          ),
          ScenarioChallenge(
            id: 'uiux_sc_3',
            requiredLevel: 3,
            requiredCompletedMissions: 8,
            topicTag: 'User Flow & Checkout',
            title: 'User Kabur Saat Checkout',
            scenario:
                'Dari 100 pengguna yang masuk ke halaman pembayaran, 70 orang langsung menutup aplikasi karena form alamat terlalu panjang dan biaya ongkir baru muncul di langkah terakhir.',
            question:
                'Rancang strategi penyederhanaan alur checkout agar tingkat konversi meningkat!',
            expectedKeywords: [
              'ringkas',
              'step',
              'transparan',
              'ongkir',
              'progress',
              'simpan',
              'autofill',
              'trust',
            ],
            rubricPoints: [
              'Menampilkan estimasi ongkir & total lebih awal',
              'Memecah form menjadi langkah pendek dengan progress indicator',
              'Menyederhanakan field wajib & menyediakan autosave',
            ],
            sampleAnswer:
                'Tampilkan rincian ongkir dan total biaya sejak keranjang agar user tidak kaget. Bagi form menjadi 2-3 langkah singkat dengan indikator progres, kurangi field opsional, dan simpan alamat secara otomatis.',
            rewardCoins: 100,
            rewardGems: 8,
          ),
        ];

      case CareerProfession.programmer:
        return const [
          ScenarioChallenge(
            id: 'dev_sc_1',
            requiredLevel: 1,
            requiredCompletedMissions: 0,
            topicTag: 'Clean Code & Git',
            title: 'Commit Raksasa Sebelum Deadline',
            scenario:
                'Rekan tim mengirim 1 commit bernama "fix" yang mengubah 25 file sekaligus tanpa pesan jelas, dan menaruh seluruh logika login, UI, serta API di 1 fungsi sepanjang 300 baris.',
            question:
                'Bagaimana kamu memperbaiki workflow Git dan struktur kode tersebut?',
            expectedKeywords: [
              'commit',
              'branch',
              'refactor',
              'fungsi',
              'modular',
              'pesan',
              'tanggung jawab',
              'review',
            ],
            rubricPoints: [
              'Memecah commit kecil dengan pesan deskriptif',
              'Memisahkan fungsi sesuai tanggung jawab (single responsibility)',
              'Menggunakan branch & pull request untuk code review',
            ],
            sampleAnswer:
                'Gunakan branch terpisah dan buat commit kecil dengan pesan jelas per fitur/perbaikan. Refactor fungsi 300 baris menjadi modul terpisah (UI, service API, validasi) agar mudah dites dan direview.',
            rewardCoins: 65,
            rewardGems: 5,
          ),
          ScenarioChallenge(
            id: 'dev_sc_2',
            requiredLevel: 2,
            requiredCompletedMissions: 3,
            topicTag: 'REST API & Error Handling',
            title: 'Aplikasi Freeze Saat Internet Putus',
            scenario:
                'Saat user menekan "Simpan" ketika sinyal lemah, aplikasi langsung hang lalu crash tanpa menampilkan pesan apa pun karena exception jaringan tidak ditangani.',
            question:
                'Jelaskan penanganan error & state UI yang tepat pada pemanggilan API!',
            expectedKeywords: [
              'try',
              'catch',
              'timeout',
              'loading',
              'retry',
              'error',
              'state',
              'pesan',
            ],
            rubricPoints: [
              'Menambahkan try-catch & timeout pada request HTTP',
              'Menampilkan state loading saat request berjalan',
              'Memberi pesan ramah + tombol Coba Lagi (retry)',
            ],
            sampleAnswer:
                'Bungkus request dengan try-catch dan set timeout yang wajar. Tampilkan indikator loading saat menunggu, dan jika gagal tampilkan pesan yang jelas beserta tombol Coba Lagi tanpa membuat aplikasi crash.',
            rewardCoins: 80,
            rewardGems: 6,
          ),
        ];

      case CareerProfession.dataAnalyst:
        return const [
          ScenarioChallenge(
            id: 'data_sc_1',
            requiredLevel: 1,
            requiredCompletedMissions: 0,
            topicTag: 'Data Cleaning',
            title: 'Angka Penjualan Dobel!',
            scenario:
                'Laporan penjualan bulan ini naik 200%, padahal tidak ada promo. Setelah dicek, ada ratusan baris duplikat dan nilai tanggal yang formatnya bercampur (DD/MM dan MM/DD).',
            question:
                'Langkah data cleaning apa saja yang harus kamu lakukan sebelum membuat grafik?',
            expectedKeywords: [
              'duplikat',
              'format',
              'tanggal',
              'null',
              'standar',
              'validasi',
              'cek',
              'bersih',
            ],
            rubricPoints: [
              'Menghapus/menggabungkan baris duplikat berdasarkan ID transaksi',
              'Menyeragamkan format tanggal ke standar ISO (YYYY-MM-DD)',
              'Mengecek nilai kosong (null) dan anomali outlier',
            ],
            sampleAnswer:
                'Identifikasi dan hapus data duplikat memakai ID transaksi unik, seragamkan format tanggal ke YYYY-MM-DD, cek nilai kosong atau ekstrem, lalu validasi total ulang terhadap data sumber.',
            rewardCoins: 65,
            rewardGems: 5,
          ),
        ];

      case CareerProfession.qaEngineer:
        return const [
          ScenarioChallenge(
            id: 'sec_sc_1',
            requiredLevel: 1,
            requiredCompletedMissions: 0,
            topicTag: 'CIA Triad & Password',
            title: 'Password Admin di Spreadsheet',
            scenario:
                'Sebuah tim menyimpan seluruh password server produksi dalam file Excel di folder bersama yang bisa diakses semua karyawan magang, tanpa MFA.',
            question:
                'Risiko keamanan apa yang muncul dan bagaimana langkah mitigasinya?',
            expectedKeywords: [
              'password manager',
              'mfa',
              'least privilege',
              'enkripsi',
              'akses',
              'bocor',
              'rotasi',
              'ganti',
            ],
            rubricPoints: [
              'Menjelaskan risiko kebocoran kredensial & penyalahgunaan akses',
              'Memindahkan kredensial ke password manager terenkripsi',
              'Menerapkan MFA & prinsip least privilege',
            ],
            sampleAnswer:
                'Risikonya adalah kebocoran kredensial dan akses tidak sah. Segera rotasi semua password, pindahkan ke password manager terenkripsi, batasi akses sesuai prinsip least privilege, dan aktifkan MFA.',
            rewardCoins: 65,
            rewardGems: 5,
          ),
        ];

      case CareerProfession.cybersecurity:
        return const [
          ScenarioChallenge(
            id: 'qa_sc_1',
            requiredLevel: 1,
            requiredCompletedMissions: 0,
            topicTag: 'Bug Report',
            title: 'Bug Report Tidak Bisa Direproduksi',
            scenario:
                'Seorang tester hanya menulis bug report: "Tombol bayar error di HP saya, tolong benerin." Developer kebingungan karena di komputernya tombol bekerja normal.',
            question:
                'Komponen apa saja yang wajib ditambahkan pada bug report agar cepat diperbaiki?',
            expectedKeywords: [
              'langkah',
              'reproduce',
              'expected',
              'actual',
              'screenshot',
              'device',
              'versi',
              'severity',
            ],
            rubricPoints: [
              'Steps to reproduce yang urut & jelas',
              'Expected result vs Actual result',
              'Detail environment (device, OS, versi app) & bukti screenshot/video',
            ],
            sampleAnswer:
                'Tambahkan judul jelas, environment (tipe HP, OS, versi aplikasi), langkah reproduksi urut, expected vs actual result, severity/priority, serta lampiran screenshot atau rekaman layar.',
            rewardCoins: 65,
            rewardGems: 5,
          ),
        ];
      default:
        return const [];
    }
  }

  static List<FindMistakeChallenge> findMistakesFor(
    CareerProfession profession,
  ) {
    switch (profession) {
      case CareerProfession.uiux:
        return const [
          FindMistakeChallenge(
            id: 'uiux_fm_1',
            requiredLevel: 1,
            requiredCompletedMissions: 0,
            topicTag: 'Heuristic Login',
            title: 'Cari Kesalahan Layar Login!',
            contextHint:
                'Ketuk 1 baris keputusan desain yang MELANGGAR prinsip UX mobile:',
            lines: [
              MistakeLine(
                label: 'A',
                content: 'Tampilkan indikator loading saat tombol Masuk ditekan.',
              ),
              MistakeLine(
                label: 'B',
                content:
                    'Tampilkan pesan "Error 401: AuthPayloadException" saat sandi salah.',
              ),
              MistakeLine(
                label: 'C',
                content: 'Sediakan ikon mata untuk melihat atau menyembunyikan password.',
              ),
              MistakeLine(
                label: 'D',
                content: 'Buat tinggi tombol minimal 48dp agar mudah ditekan jempol.',
              ),
            ],
            mistakeIndex: 1,
            explanation:
                'Kode teknis "Error 401: AuthPayloadException" membingungkan pengguna biasa dan melanggar prinsip Match Between System and Real World.',
            fixSuggestion:
                'Ganti menjadi bahasa manusia yang ramah: "Email atau kata sandi belum cocok. Yuk cek lagi!"',
            rewardCoins: 50,
            rewardGems: 4,
          ),
          FindMistakeChallenge(
            id: 'uiux_fm_2',
            requiredLevel: 2,
            requiredCompletedMissions: 2,
            topicTag: 'Kontras & Aksesibilitas',
            title: 'Cari Kesalahan Aksesibilitas!',
            contextHint:
                'Ketuk 1 baris yang membuat layar SULIT dibaca sebagian pengguna:',
            lines: [
              MistakeLine(
                label: 'A',
                content: 'Gunakan ukuran font 15sp untuk teks isi agar nyaman dibaca.',
              ),
              MistakeLine(
                label: 'B',
                content: 'Bedakan judul dan deskripsi memakai ukuran & ketebalan font.',
              ),
              MistakeLine(
                label: 'C',
                content:
                    'Pakai teks abu-abu muda (#CBD5E1) di atas kartu putih agar terlihat kalem.',
              ),
              MistakeLine(
                label: 'D',
                content: 'Tambahkan ikon peringatan + teks singkat di bawah field error.',
              ),
            ],
            mistakeIndex: 2,
            explanation:
                'Teks #CBD5E1 di atas latar putih memiliki kontras sangat rendah (~1.5:1), jauh di bawah standar WCAG AA 4.5:1.',
            fixSuggestion:
                'Gunakan warna teks lebih gelap (misal #334155 atau #475569) agar rasio kontras ≥ 4.5:1.',
            rewardCoins: 60,
            rewardGems: 5,
          ),
          FindMistakeChallenge(
            id: 'uiux_fm_3',
            requiredLevel: 3,
            requiredCompletedMissions: 6,
            topicTag: 'Formulir & UX Writing',
            title: 'Cari Kesalahan Tombol CTA!',
            contextHint:
                'User sedang ingin menghapus akun permanen. Ketuk keputusan yang BERBAHAYA:',
            lines: [
              MistakeLine(
                label: 'A',
                content: 'Tampilkan dialog konfirmasi sebelum akun benar-benar dihapus.',
              ),
              MistakeLine(
                label: 'B',
                content:
                    'Langsung hapus akun permanen saat user menekan ikon sampah tanpa konfirmasi.',
              ),
              MistakeLine(
                label: 'C',
                content: 'Jelaskan data apa saja yang akan hilang setelah penghapusan.',
              ),
              MistakeLine(
                label: 'D',
                content: 'Bedakan warna tombol Batal dan tombol Hapus secara jelas.',
              ),
            ],
            mistakeIndex: 1,
            explanation:
                'Aksi destruktif tanpa konfirmasi sangat rawan salah sentuh dan melanggar prinsip Error Prevention.',
            fixSuggestion:
                'Selalu berikan dialog konfirmasi atau opsi Undo untuk aksi permanen!',
            rewardCoins: 70,
            rewardGems: 6,
          ),
        ];

      case CareerProfession.programmer:
        return const [
          FindMistakeChallenge(
            id: 'dev_fm_1',
            requiredLevel: 1,
            requiredCompletedMissions: 0,
            topicTag: 'Null Safety & Error',
            title: 'Cari Bug pada Potongan Kode!',
            contextHint:
                'Ketuk 1 baris yang berpotensi membuat aplikasi CRASH:',
            lines: [
              MistakeLine(
                label: '1',
                content: 'final name = profile?.name?.trim() ?? "Petualang";',
              ),
              MistakeLine(
                label: '2',
                content: 'final total = items.isEmpty ? 0 : items.length;',
              ),
              MistakeLine(
                label: '3',
                content: 'final score = data["score"]! + 10; // tanpa cek null',
              ),
              MistakeLine(
                label: '4',
                content: 'if (!mounted) return; setState(() => loading = false);',
              ),
            ],
            mistakeIndex: 2,
            explanation:
                'Operator force-unwrap `!` pada map JSON tanpa pengecekan null akan melempar runtime crash jika key "score" kosong atau hilang.',
            fixSuggestion:
                'Gunakan fallback aman: `final score = (data["score"] as int? ?? 0) + 10;`',
            rewardCoins: 50,
            rewardGems: 4,
          ),
        ];

      case CareerProfession.dataAnalyst:
        return const [
          FindMistakeChallenge(
            id: 'data_fm_1',
            requiredLevel: 1,
            requiredCompletedMissions: 0,
            topicTag: 'SQL & KPI',
            title: 'Cari Kesalahan Analisis Data!',
            contextHint:
                'Ketuk 1 baris query/langkah yang menghasilkan angka SALAH:',
            lines: [
              MistakeLine(
                label: 'A',
                content: 'Hapus transaksi batal (status = "cancelled") sebelum hitung omzet.',
              ),
              MistakeLine(
                label: 'B',
                content: 'Gunakan DISTINCT order_id untuk menghitung jumlah pesanan unik.',
              ),
              MistakeLine(
                label: 'C',
                content:
                    'Langsung rata-ratakan nilai dengan outlier Rp999 miliar tanpa dicek.',
              ),
              MistakeLine(
                label: 'D',
                content: 'Seragamkan format tanggal transaksi ke YYYY-MM-DD.',
              ),
            ],
            mistakeIndex: 2,
            explanation:
                'Outlier ekstrem merusak nilai rata-rata (mean) secara drastis dan menghasilkan insight bisnis yang menyesatkan.',
            fixSuggestion:
                'Investigasi outlier terlebih dahulu dan pertimbangkan median bila data sangat miring (skewed).',
            rewardCoins: 50,
            rewardGems: 4,
          ),
        ];

      case CareerProfession.qaEngineer:
        return const [
          FindMistakeChallenge(
            id: 'sec_fm_1',
            requiredLevel: 1,
            requiredCompletedMissions: 0,
            topicTag: 'Auth & Hashing',
            title: 'Cari Celah Keamanan Fatal!',
            contextHint:
                'Ketuk 1 baris praktik yang PALING berbahaya bagi data user:',
            lines: [
              MistakeLine(
                label: 'A',
                content: 'Aktifkan HTTPS (TLS) pada seluruh endpoint login & API.',
              ),
              MistakeLine(
                label: 'B',
                content: 'Simpan password user dalam bentuk teks biasa (plaintext) di database.',
              ),
              MistakeLine(
                label: 'C',
                content: 'Terapkan rate limit untuk mencegah serangan brute force.',
              ),
              MistakeLine(
                label: 'D',
                content: 'Gunakan parameterized query agar aman dari SQL Injection.',
              ),
            ],
            mistakeIndex: 1,
            explanation:
                'Menyimpan password plaintext membuat seluruh akun langsung terekspos jika database bocor.',
            fixSuggestion:
                'Selalu hash password dengan algoritma kuat seperti Argon2 atau bcrypt!',
            rewardCoins: 50,
            rewardGems: 4,
          ),
        ];

      case CareerProfession.cybersecurity:
        return const [
          FindMistakeChallenge(
            id: 'qa_fm_1',
            requiredLevel: 1,
            requiredCompletedMissions: 0,
            topicTag: 'Test Case',
            title: 'Cari Kesalahan Pengujian!',
            contextHint:
                'Ketuk 1 baris keputusan QA yang BERISIKO meloloskan bug kritis:',
            lines: [
              MistakeLine(
                label: 'A',
                content: 'Uji skenario happy path dan negative path (input kosong/salah).',
              ),
              MistakeLine(
                label: 'B',
                content: 'Tulis expected result yang terukur pada setiap test case.',
              ),
              MistakeLine(
                label: 'C',
                content:
                    'Langsung tandai fitur "Siap Rilis" tanpa regression test setelah bug besar diperbaiki.',
              ),
              MistakeLine(
                label: 'D',
                content: 'Lampirkan screenshot & log saat melaporkan bug prioritas tinggi.',
              ),
            ],
            mistakeIndex: 2,
            explanation:
                'Perbaikan bug sering memicu efek samping pada fitur lain. Melewatkan regression test bisa meloloskan bug baru ke produksi.',
            fixSuggestion:
                'Jalankan regression test pada area terkait sebelum memberi sign-off rilis!',
            rewardCoins: 50,
            rewardGems: 4,
          ),
        ];
      default:
        return const [];
    }
  }
}
