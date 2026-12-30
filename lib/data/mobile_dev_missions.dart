import '../models/mission.dart';

/// Authentic Mobile App Developer (Flutter) missions.
List<Mission> buildMobileDevMissions() {
  return const [
    Mission(
      id: 'md_1',
      order: 1,
      arenaIndex: 0,
      title: 'Fondasi Flutter & Widget Tree',
      estimatedDuration: '5 mnt',
      description:
          'Pelajari konsep dasar UI deklaratif Flutter di mana setiap komponen adalah widget.',
      learningMaterial: [
        'Everything is a Widget|Di Flutter, teks, tombol, gambar, layout (Row/Column), hingga halaman penuh dibangun sebagai widget yang tersusun membentuk pohon (Widget Tree).',
        'Stateless vs Stateful|StatelessWidget dipakai untuk UI yang tidak berubah sendiri. StatefulWidget menyimpan state yang bisa diperbarui melalui setState().',
        'Hot Reload & Hot Restart|Hot Reload (r) memperbarui UI dalam hitungan detik tanpa mereset state. Hot Restart (R) memuat ulang aplikasi dari awal.',
      ],
      quizQuestions: [
        QuizQuestion(
          question:
              'Amati gambar di atas! Blok puzzle warna-warni yang mengitari smartphone menggambarkan konsep Flutter bahwa...',
          options: [
            'Tampilan dibangun dari Widget modular yang disusun menjadi UI',
            'Aplikasi mobile hanya boleh menampilkan 1 gambar statis',
            'Seluruh layout wajib ditulis langsung di server SQL',
          ],
          correctIndex: 0,
          explanation: 'Di Flutter, setiap komponen UI (kartu, tombol, toggle) adalah widget.',
          imageAsset: 'assets/images/quiz/quiz_mobile_dev.jpg',
        ),
        QuizQuestion(
          question: 'Untuk menyusun beberapa widget sejajar secara horizontal di Flutter digunakan widget...',
          options: ['Row', 'Column', 'Scaffold'],
          correctIndex: 0,
          explanation: 'Row menata child secara mendatar dari kiri ke kanan.',
        ),
        QuizQuestion(
          question: 'Kapan sebaiknya melakukan Hot Restart (R) dibanding Hot Reload (r)?',
          options: [
            'Saat mengubah struktur class const atau menambah aset baru',
            'Saat mengganti satu warna teks saja',
            'Saat memindahkan spasi komentar kode',
          ],
          correctIndex: 0,
          explanation: 'Perubahan inisialisasi & aset membutuhkan rebuild state dari awal.',
        ),
      ],
      requirements: ['Bedakan StatelessWidget & StatefulWidget'],
      checkedRequirements: [false],
      status: MissionStatus.active,
      xpReward: 60,
    ),
    Mission(
      id: 'md_2',
      order: 2,
      arenaIndex: 0,
      title: 'Layout Responsif & SafeArea',
      estimatedDuration: '6 mnt',
      description:
          'Pastikan tampilan aplikasi tetap rapi di berbagai ukuran layar, notch, dan Dynamic Island.',
      learningMaterial: [
        'SafeArea|SafeArea memberi jarak otomatis agar konten penting tidak tertutup status bar, notch, atau home indicator di bagian bawah layar.',
        'Expanded & Flexible|Di dalam Row atau Column, Expanded membagi ruang tersisa secara proporsional sehingga meminimalkan error overflow.',
        'SingleChildScrollView|Ketika konten lebih tinggi dari layar HP kecil, bungkus dengan ListView atau SingleChildScrollView agar tetap nyaman di-scroll.',
      ],
      quizQuestions: [
        QuizQuestion(
          question:
              'Amati gambar di atas! Kartu, toggle switch, dan ikon navigasi di layar ponsel tersebut tersusun rapi karena memakai...',
          options: [
            'Layout responsif (Column/Row) & jarak aman SafeArea',
            'Hanya 1 warna background polos',
            'File audio MP3 berulang',
          ],
          correctIndex: 0,
          explanation: 'Kombinasi Column, Row, dan SafeArea menjaga UI tetap rapi di semua layar.',
          imageAsset: 'assets/images/quiz/quiz_mobile_dev.jpg',
        ),
        QuizQuestion(
          question: 'Error garis kuning-hitam "RenderFlex overflowed" di Row/Column paling mudah diatasi dengan...',
          options: [
            'Expanded / Flexible atau ScrollView',
            'Menghapus seluruh MaterialApp',
            'Menurunkan brightness layar',
          ],
          correctIndex: 0,
          explanation: 'Membatasi ukuran child atau memberi scroll mencegah overflow.',
        ),
        QuizQuestion(
          question: 'Untuk menampilkan daftar 100 kartu yang hemat memori saat di-scroll, sebaiknya gunakan...',
          options: ['ListView.builder', 'Row', 'Stack'],
          correctIndex: 0,
          explanation: 'ListView.builder hanya merender item yang terlihat di layar.',
        ),
      ],
      requirements: ['Atasi RenderFlex overflow dengan tepat'],
      checkedRequirements: [false],
      status: MissionStatus.locked,
      xpReward: 65,
    ),
    Mission(
      id: 'md_3',
      order: 3,
      arenaIndex: 0,
      title: 'Navigasi, Bottom Bar & Modal',
      estimatedDuration: '6 mnt',
      description:
          'Atur perpindahan antar halaman aplikasi mobile yang mulus dan mudah dipahami pengguna.',
      learningMaterial: [
        'Navigator Push & Pop|Navigator.push() membuka halaman baru di atas stack, sedangkan Navigator.pop() menutup halaman tersebut dan kembali ke sebelumnya.',
        'Bottom Navigation|Gunakan 3–5 menu utama di bottom navigation agar jempol pengguna mudah berpindah antar fitur inti aplikasi.',
        'Modal Sheet & Dialog|Gunakan modal bottom sheet atau dialog untuk alur singkat seperti filter, konfirmasi, atau toko pop up tanpa memutus konteks utama.',
      ],
      quizQuestions: [
        QuizQuestion(
          question: 'Perintah untuk menutup halaman/dialog aktif dan kembali ke layar sebelumnya adalah...',
          options: [
            'Navigator.of(context).pop()',
            'Navigator.exit()',
            'setState(() {})',
          ],
          correctIndex: 0,
          explanation: 'pop() menghapus route paling atas dari stack navigasi.',
        ),
        QuizQuestion(
          question: 'Jumlah tab ideal pada bottom navigation bar aplikasi mobile umumnya adalah...',
          options: ['3 sampai 5 menu utama', '12 menu penuh', '1 menu tersembunyi'],
          correctIndex: 0,
          explanation: 'Terlalu banyak tab membuat ikon sempit dan sulit disentuh.',
        ),
        QuizQuestion(
          question: 'Untuk menampilkan popup geser dari bawah seperti Leaderboard atau Toko, widget bawaan Flutter adalah...',
          options: ['showModalBottomSheet', 'CircularProgressIndicator', 'Spacer'],
          correctIndex: 0,
          explanation: 'Modal bottom sheet nyaman dijangkau jempol di layar ponsel.',
        ),
      ],
      requirements: ['Pahami stack navigasi push & pop'],
      checkedRequirements: [false],
      status: MissionStatus.locked,
      xpReward: 70,
    ),
    Mission(
      id: 'md_4',
      order: 4,
      arenaIndex: 0,
      title: 'Penyimpanan Lokal & REST API',
      estimatedDuration: '7 mnt',
      description:
          'Simpan progres pengguna secara lokal dan ambil data dinamis dari server dengan aman.',
      learningMaterial: [
        'SharedPreferences|SharedPreferences cocok untuk menyimpan data sederhana seperti profil ringan, tema, status login, atau tanggal reset energi harian.',
        'Async & Await|Operasi jaringan dan penyimpanan bersifat asynchronous (Future). Gunakan async/await dan cek mounted sebelum memanggil setState().',
        'Error Handling|Selalu bungkus pemanggilan API/storage dengan try/catch agar aplikasi tidak crash saat koneksi terputus.',
      ],
      quizQuestions: [
        QuizQuestion(
          question: 'Mengapa perlu mengecek `if (!mounted) return;` setelah `await` di StatefulWidget?',
          options: [
            'Mencegah error setState() jika pengguna sudah keluar dari halaman',
            'Memperbesar resolusi ikon aplikasi',
            'Mengubah warna tema otomatis',
          ],
          correctIndex: 0,
          explanation: 'Widget bisa saja sudah di-dispose saat proses async selesai.',
        ),
        QuizQuestion(
          question: 'Paket yang umum dipakai untuk menyimpan preferensi & data key-value ringan secara lokal di Flutter adalah...',
          options: ['shared_preferences', 'url_launcher', 'path_drawing'],
          correctIndex: 0,
          explanation: 'shared_preferences menyimpan data primitif persisten di perangkat.',
        ),
        QuizQuestion(
          question:
              'Amati gambar di atas! Panah bercahaya yang menghubungkan laptop, cloud server, dan tabung database menunjukkan alur...',
          options: [
            'Client → REST API Server → Database',
            'Kamera → Galeri → Bluetooth',
            'Speaker → Mikrofon → Layar',
          ],
          correctIndex: 0,
          explanation: 'Aplikasi (client) meminta data ke server API lalu server mengambil dari database.',
          imageAsset: 'assets/images/quiz/quiz_web_dev.jpg',
        ),
      ],
      requirements: ['Pahami async/await & error handling'],
      checkedRequirements: [false],
      status: MissionStatus.locked,
      xpReward: 75,
    ),
    Mission(
      id: 'md_5',
      order: 5,
      arenaIndex: 0,
      title: 'Animasi, Aksesibilitas & Rilis',
      estimatedDuration: '7 mnt',
      description:
          'Tambahkan transisi halus, pastikan aplikasi mudah digunakan, dan siapkan build rilis.',
      learningMaterial: [
        'Implicit Animation|Widget seperti AnimatedOpacity, AnimatedPositioned, dan AnimatedScale memudahkan pembuatan animasi halus dengan kode singkat.',
        'Aksesibilitas (Semantics)|Beri label Semantics pada tombol ikon agar pembaca layar dan automated test bisa mengenali fungsi tiap tombol.',
        'Verifikasi & Build|Sebelum rilis, jalankan `flutter analyze` untuk memastikan bebas error/warning lalu uji pada berbagai ukuran layar.',
      ],
      quizQuestions: [
        QuizQuestion(
          question: 'Widget yang otomatis menganimasikan perubahan skala tombol saat ditekan adalah...',
          options: ['AnimatedScale', 'SizedBox', 'Padding'],
          correctIndex: 0,
          explanation: 'AnimatedScale termasuk implicit animation bawaan Flutter.',
        ),
        QuizQuestion(
          question: 'Perintah untuk memeriksa potensi error dan warning kode Dart sebelum build adalah...',
          options: ['flutter analyze', 'flutter clean', 'flutter doctor'],
          correctIndex: 0,
          explanation: 'flutter analyze menjalankan static analysis pada proyek.',
        ),
        QuizQuestion(
          question: 'Manfaat membungkus tombol ikon tanpa teks dengan widget `Semantics` adalah...',
          options: [
            'Meningkatkan aksesibilitas pembaca layar & pengujian UI',
            'Menambah biaya memori gambar',
            'Mematikan animasi transisi',
          ],
          correctIndex: 0,
          explanation: 'Semantics menjelaskan fungsi tombol kepada pengguna screen reader.',
        ),
      ],
      requirements: ['Jalankan flutter analyze sebelum rilis'],
      checkedRequirements: [false],
      status: MissionStatus.locked,
      xpReward: 85,
    ),
  ];
}
