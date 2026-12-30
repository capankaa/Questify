import '../models/mission.dart';

/// Authentic Game Developer missions with logically paired 3D quiz illustrations.
List<Mission> buildGameDevMissions() {
  return const [
    Mission(
      id: 'gd_1',
      order: 1,
      arenaIndex: 0,
      title: 'Game Loop & Frame Rate (FPS)',
      estimatedDuration: '5 mnt',
      description:
          'Pahami siklus utama game dari input pemain, update logika, hingga render frame ke layar.',
      learningMaterial: [
        'Apa itu Game Loop?|Game loop adalah siklus berulang yang terus berjalan selama game aktif: baca input pemain, perbarui logika/posisi karakter (update), lalu gambar ulang ke layar (render).',
        'Frame Rate (FPS)|FPS (Frames Per Second) menunjukkan berapa kali layar digambar per detik. Game kasual umumnya menargetkan 60 FPS agar animasi terasa mulus dan responsif.',
        'Delta Time (dt)|Delta time adalah selisih waktu antar frame. Dengan mengalikan kecepatan gerak karakter dengan dt, kecepatan lari hero tetap konsisten di HP cepat maupun lambat.',
      ],
      quizQuestions: [
        QuizQuestion(
          question:
              'Amati gambar di atas! Panah melingkar yang mengitari stopwatch dan gear melambangkan konsep...',
          options: [
            'Game Loop (siklus berulang yang terus berjalan tiap detik)',
            'Layar splash statis yang berhenti setelah dibuka',
            'Backup database ke penyimpanan awan',
          ],
          correctIndex: 0,
          explanation: 'Panah melingkar + stopwatch menggambarkan siklus berulang (Input → Update → Render).',
          imageAsset: 'assets/images/quiz/quiz_game_dev_2.jpg',
        ),
        QuizQuestion(
          question: 'Fungsi utama delta time (dt) dalam pergerakan karakter adalah...',
          options: [
            'Menjaga kecepatan gerak tetap konsisten di berbagai FPS',
            'Menghapus tekstur karakter dari memori',
            'Mengunci tombol suara di HP',
          ],
          correctIndex: 0,
          explanation: 'Mengalikan kecepatan dengan dt mencegah gerak lebih cepat di FPS tinggi.',
        ),
        QuizQuestion(
          question: 'Target FPS standar agar game mobile terasa mulus adalah...',
          options: ['60 FPS', '5 FPS', '12 FPS'],
          correctIndex: 0,
          explanation: '60 FPS memberikan transisi animasi yang halus dan nyaman di mata.',
        ),
      ],
      requirements: ['Pahami urutan Input → Update → Render'],
      checkedRequirements: [false],
      status: MissionStatus.active,
      xpReward: 60,
    ),
    Mission(
      id: 'gd_2',
      order: 2,
      arenaIndex: 0,
      title: 'Fisika Game & Hitbox Collision',
      estimatedDuration: '6 mnt',
      description:
          'Pelajari cara mendeteksi tabrakan objek, mengambil koin, dan mengatur gravitasi di dalam game.',
      learningMaterial: [
        'Hitbox & Collider|Hitbox adalah bentuk geometris tak terlihat (kotak/lingkaran/kapsul) yang membungkus objek untuk menghitung tabrakan secara cepat dan ringan.',
        'Collision Detection|Saat hitbox hero menyentuh hitbox koin atau musuh, game memicu event seperti menambah skor, memantul, atau mengurangi HP.',
        'Gravitasi & Velocity|Pada game platformer, gravitasi menarik velocity vertikal (vy) ke bawah setiap frame sehingga lompatan terasa membentuk lengkungan alami.',
      ],
      quizQuestions: [
        QuizQuestion(
          question:
              'Amati gambar di atas! Percikan emas saat kubus transparan menyentuh bola menunjukkan proses...',
          options: [
            'Collision Detection (deteksi tabrakan antar hitbox)',
            'Kompresi audio latar belakang',
            'Penggantian bahasa antarmuka',
          ],
          correctIndex: 0,
          explanation: 'Kubus transparan adalah hitbox yang memicu event saat bersentuhan.',
          imageAsset: 'assets/images/quiz/quiz_game_dev_3.jpg',
        ),
        QuizQuestion(
          question: 'Saat hitbox hero menyentuh koin emas, event yang paling tepat dipicu adalah...',
          options: [
            'Trigger pickup koin & tambah saldo skor',
            'Menutup aplikasi game seketika',
            'Mengubah bahasa aplikasi',
          ],
          correctIndex: 0,
          explanation: 'Koin umumnya memakai trigger collider agar hero tidak terpental.',
        ),
        QuizQuestion(
          question: 'Agar lompatan karakter membentuk lengkungan alami, gaya yang bekerja terus ke bawah adalah...',
          options: ['Gravitasi', 'Resolusi layar', 'Anti-aliasing'],
          correctIndex: 0,
          explanation: 'Gravitasi mengurangi kecepatan vertikal secara bertahap.',
        ),
      ],
      requirements: ['Bedakan trigger collider & solid collider'],
      checkedRequirements: [false],
      status: MissionStatus.locked,
      xpReward: 65,
    ),
    Mission(
      id: 'gd_3',
      order: 3,
      arenaIndex: 0,
      title: 'Rigging & Animasi Karakter',
      estimatedDuration: '6 mnt',
      description:
          'Kenali tulang digital (bones), keyframe, dan transisi animasi agar karakter terasa hidup.',
      learningMaterial: [
        'Rigging & Skeleton|Rigging memasang kerangka tulang virtual pada karakter sehingga tangan, kaki, dan kepala bisa digerakkan tanpa menggambar ulang seluruh tubuh.',
        'Keyframe & Interpolasi|Animator menentukan pose penting (keyframe), lalu engine menghitung gerakan di antaranya (in-betweening) agar animasi mulus.',
        'State Machine Animasi|Animator menggunakan state seperti Idle, Run, Jump, dan Attack agar karakter berpindah pose secara alami sesuai aksi pemain.',
      ],
      quizQuestions: [
        QuizQuestion(
          question:
              'Amati gambar di atas! Bola cahaya pada bahu, siku, dan lutut boneka kayu berfungsi sebagai...',
          options: [
            'Joint/sendi pada sistem Rigging animasi',
            'Ikon notifikasi chat pemain',
            'Penanda lokasi toko di peta dunia',
          ],
          correctIndex: 0,
          explanation: 'Joint menghubungkan tulang skeleton agar karakter bisa bergerak luwes.',
          imageAsset: 'assets/images/quiz/quiz_game_dev_4.jpg',
        ),
        QuizQuestion(
          question: 'Pose utama yang ditetapkan animator sebagai patokan gerakan disebut...',
          options: ['Keyframe', 'Shader', 'Breakpoint'],
          correctIndex: 0,
          explanation: 'Engine melakukan interpolasi halus di antara dua keyframe.',
        ),
        QuizQuestion(
          question: 'State animasi yang diputar ketika hero tidak menerima input sama sekali adalah...',
          options: ['Idle', 'Game Over', 'Respawn'],
          correctIndex: 0,
          explanation: 'Idle menjaga karakter tetap tampak hidup saat berdiri diam.',
        ),
      ],
      requirements: ['Pahami konsep rigging & keyframe'],
      checkedRequirements: [false],
      status: MissionStatus.locked,
      xpReward: 70,
    ),
    Mission(
      id: 'gd_4',
      order: 4,
      arenaIndex: 0,
      title: 'Lighting, Bayangan & Shader',
      estimatedDuration: '7 mnt',
      description:
          'Atur suasana dunia game dengan pencahayaan, material 3D, dan efek shader yang ringan.',
      learningMaterial: [
        'Directional vs Point Light|Directional light meniru matahari (sinar sejajar), sedangkan point light meniru lampu atau obor yang memancar ke segala arah.',
        'Material & Tekstur|Material menggabungkan warna, tekstur, roughness, dan kilau metalik sehingga permukaan kayu, kaca, dan emas terlihat berbeda.',
        'Shader & Optimasi|Shader adalah program kecil di GPU yang menghitung warna piksel. Di mobile, baked lighting jauh lebih ringan daripada bayangan dinamis berat.',
      ],
      quizQuestions: [
        QuizQuestion(
          question:
              'Amati gambar di atas! Mengapa keempat bola tampak memantulkan cahaya berbeda dari lampu yang sama?',
          options: [
            'Setiap bola memakai Material & Shader berbeda (kaca, logam, kayu, kristal)',
            'Ukuran layar pemain sedang diperkecil',
            'Koneksi internet pemain sedang terputus',
          ],
          correctIndex: 0,
          explanation: 'Material & shader mengatur kilau, transparansi, dan kekasaran permukaan.',
          imageAsset: 'assets/images/quiz/quiz_game_dev_5.jpg',
        ),
        QuizQuestion(
          question: 'Mengapa banyak game mobile memakai baked lighting dibanding real-time shadow penuh?',
          options: [
            'Lebih ringan di GPU dan menjaga baterai serta FPS tetap stabil',
            'Agar warna karakter selalu hitam putih',
            'Supaya pemain tidak bisa melompat',
          ],
          correctIndex: 0,
          explanation: 'Cahaya statis disimpan sebagai tekstur lightmap yang hemat daya.',
        ),
        QuizQuestion(
          question: 'Program kecil yang berjalan di GPU untuk menentukan tampilan warna dan kilau permukaan disebut...',
          options: ['Shader', 'JSON', 'Cron Job'],
          correctIndex: 0,
          explanation: 'Shader mengatur efek kaca, air, logam, hingga outline kartun.',
        ),
      ],
      requirements: ['Pahami fungsi baked lighting & shader'],
      checkedRequirements: [false],
      status: MissionStatus.locked,
      xpReward: 75,
    ),
    Mission(
      id: 'gd_5',
      order: 5,
      arenaIndex: 0,
      title: 'Level Design & Alur Platformer',
      estimatedDuration: '7 mnt',
      description:
          'Rancang rintangan yang adil, progresif, dan memandu pemain secara alami tanpa teks panjang.',
      learningMaterial: [
        'Visual Leading Lines|Susunan koin, jalan pasir, dan lentera memandu mata pemain melihat arah tujuan berikutnya secara alami.',
        'Kurva Kesulitan|Awali level dengan tantangan aman (teaching), lalu kombinasikan rintangan secara bertahap agar pemain merasa tertantang namun tidak frustrasi.',
        'Inventory & HUD Game|HUD (Health, Coin, XP) harus ringkas, jelas terbaca, dan tidak menutupi area aksi utama karakter.',
      ],
      quizQuestions: [
        QuizQuestion(
          question:
              'Amati gambar di atas! Pada arena platformer ini, bantalan pegas merah-kuning berfungsi untuk...',
          options: [
            'Memberi dorongan lompatan lebih tinggi ke platform atas',
            'Menghapus akun pemain secara permanen',
            'Menyimpan kata sandi ke server',
          ],
          correctIndex: 0,
          explanation: 'Spring pad menambah gaya vertikal (jump boost) saat diinjak.',
          imageAsset: 'assets/images/quiz/quiz_game_dev.jpg',
        ),
        QuizQuestion(
          question:
              'Amati gambar di atas! Dari 4 kartu item RPG tersebut, item mana yang digunakan untuk memulihkan HP?',
          options: [
            'Botol ramuan merah (Potion)',
            'Kunci emas',
            'Perisai kayu',
          ],
          correctIndex: 0,
          explanation: 'Potion merah adalah item konsumsi standar untuk memulihkan HP.',
          imageAsset: 'assets/images/quiz/quiz_game_dev_8.jpg',
        ),
        QuizQuestion(
          question:
              'Amati gambar di atas! Kaca pembesar yang memeriksa serangga mekanik di dekat kunci pas menggambarkan tahap...',
          options: [
            'Debugging & QA (melacak lalu memperbaiki bug)',
            'Membuat desain poster promosi',
            'Mengatur harga koin di toko',
          ],
          correctIndex: 0,
          explanation: 'Serangga melambangkan bug; kaca pembesar & kunci pas adalah proses debug.',
          imageAsset: 'assets/images/quiz/quiz_game_dev_10.jpg',
        ),
      ],
      requirements: ['Rancang kurva kesulitan level yang bertahap'],
      checkedRequirements: [false],
      status: MissionStatus.locked,
      xpReward: 85,
    ),
  ];
}
