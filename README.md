# myportfolio_mobile

[![CI](https://github.com/ntcapslmao/myportfolio-mobile/actions/workflows/main.yaml/badge.svg)](https://github.com/ntcapslmao/myportfolio-mobile/actions/workflows/main.yaml)

* Nama    : Muhammad Ghazi ALfisyahri Latief
* NPM     : 2506537751
* Kelas   : PBP D

## Backend & Deployment Links

* **Backend Repository (Django + DRF)**: https://github.com/ntcapslmao/myportfolio
* **Deployed API Base URL (PWS)**: https://muhammad-ghazi51-myportfolio.pws.cs.ui.ac.id

## Setup & Menjalankan Aplikasi

1. **Clone repositori dan pasang dependensi Flutter:**
   ```bash
   git clone https://github.com/ntcapslmao/myportfolio-mobile.git
   cd myportfolio_mobile
   flutter pub get
   ```

2. **Generate berkas serialisasi JSON (`*.g.dart`):**
   Karena berkas `*.g.dart` dikecualikan di `.gitignore`, jalankan `build_runner` terlebih dahulu sebelum menjalankan atau menganalisis aplikasi:
   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```

3. **Jalankan aplikasi dengan `--dart-define=API_BASE_URL`:**
   - **Android Emulator** (terhubung ke Django lokal; `lib/config.dart` memakai default `http://10.0.2.2:8000`):
     ```bash
     flutter run
     ```
   - **Web Browser (Chrome / Edge)** terhadap Django lokal (`python manage.py runserver`):
     ```bash
     flutter run -d edge --dart-define=API_BASE_URL=http://localhost:8000
     ```
   - **Terhadap server produksi (PWS):**
     ```bash
     flutter run --dart-define=API_BASE_URL=https://muhammad-ghazi51-myportfolio.pws.cs.ui.ac.id
     ```

4. **Verifikasi format, analisis statis, dan unit test:**
   ```bash
   dart format --output=none --set-exit-if-changed .
   flutter analyze
   flutter test
   ```

# Individual Assignment 7: Basic Flutter

## 1. Jelaskan apa yang dimaksud dengan widget tree pada Flutter dan bagaimana hubungan induk-anak (parent-child) bekerja antar-widget!

Widget tree pada Flutter merupakan suatu struktur hierarkis berbentuk tree yang merepresentasikan susunan, konfigurasi, dan komposisi elemen *user interface* (UI). Flutter sendiri menganut filosofi "*everything is a widget*". Tree ini memiliki root widget (misal `MaterialApp`) yang bercabang ke widget-widget *layout* (seperti `Scaffold`, `Row`, dan `Column`) hingga berujung ke *leaf nodes* berupa konten visual konkret (seperti `Text` atau `Icon`). Widget tree bersifat *declarative* dan *immutable* sehingga Flutter akan mengevaluasi atau *rebuild* cabang pohon dengan efisien saat terjadi suatu update.

Hubungan *parent-child* bekerja dengan mekanisme komposisi (*parent* membungkus *child* dengan properti `child` atau `children`). Dalam penentuan *layout* di layar, hubungan ini menganut prinsip Flutter, yaitu "*constraints go down, sizes go up, parent sets position*", dalam artian parent memberikan batasan ukuran (lebar/tinggi min/max) ke *child*, *child* menentukan ukuran sendiri sesuai dengan batasan itu, dan *parent* bertugas menempatkan posisi koordinat fisik *child* di layar.

Selain *layout*, hubungan ini juga mengatur aliran data dan interaksi. *Configurations* dan data dialirkan ke bawah dari parent ke *child* dengan parameter *Constructor* atau `InheritedWidget` (misal `Theme.of(context)`), sedangkan user actions dialirkan ke atas dari *child* ke *parent* dengan callback (misal `onTap` di `InkWell`). Setiap kali widget *parent* di-*rebuild*, *child* branch di bawahnya otomatis dievaluasi kembali, kecuali *child* widget dioptimasi menggunakan keyword `const`.

## 2. Sebutkan semua widget yang kamu gunakan dalam proyek ini dan jelaskan fungsinya masing-masing!

*Custom widgets* yang digunakan:
1. `MyApp`, yaitu root widget aplikasi yang membungkus `MaterialApp` dan mengatur konfigurasi awal saat aplikasi dijalankan.
2. `MyHomePage`, yaitu widget halaman utama aplikasi yang menampung informasi profil pengguna dan daftar menu portofolio.
3. `InfoCard`, yaitu kartu khusus yang dirancang untuk menampilkan judul dan isi profil.
4. `ItemCard`, yaitu kartu tombol menu portofolio yang interaktif dan menampilkan ikon, nama menu, dan warna *background*.

*Built-in* Flutter *widgets* yang digunakan:
1. `MaterialApp`, yaitu root widget berbasis *Material Design* yang mengelola *global themes*, judul aplikasi, navigasi dasar, dan *homepage*.
2. `Scaffold`, untuk menyediakan kerangka layout standar halaman *Material Design*, seperti `AppBar`, `body`, dan `SnackBar`.
3. `AppBar`, untuk menampilkan *navbar* atau judul di bagian paling atas page (*header*).
4. `Padding`, untuk memberikan *padding* di sekeliling *child widgets* agar elemen tidak saling menempel satu sama lain atau menempel ke tepi wadah.
5. `Column`, untuk menyusun kumpulan *child widgets* secara vertikal, ibarat kolom dalam tabel.
6. `Row`, untuk menyusun kumpulan *child widgets* secara horizontal, ibarat baris dalam tabel.
7. `Center`, untuk menempatkan *child widget* tepat di tengah dari ruang yang tersedia.
8. `SizedBox`, untuk memberi *empty space* dengan ukuran lebar/tinggi yang tetap sebagai pemisah antar widget.
9. `GridView.count`, untuk menampilkan daftar kartu tombol dalam *grid layout* dengan jumlah kolom tetap (3 kolom).
10. `Card`, untuk menampilkan kotak bergaya Material dengan *elevation* dan sudut yang rounded untuk wadah `InfoCard`.
11. `Container`, yaitu widget pembungkus serbaguna untuk mengatur lebar *responsive* dan *padding* dalam `InfoCard` dan `ItemCard`.
12. `Material`, untuk memberikan permukaan dasar Material pada `ItemCard` untuk mengatur *background colour*, *border radius*, serta menjadi *animation canvas* `InkWell`.
13. `InkWell`, untuk implementasi `onTap` (aksi sentuhan) pada `Card` sekaligus menampilkan *ripple* dan *highlights* saat ditekan.
14. `SnackBar`, untuk menampilkan *temporary notification bar* di bawah layar sebagai respon *button click*.
15. `Expanded`, untuk mengatur widget `Text` dalam `Row` milik `SnackBar` agar bisa meluas memenuhi sisa lebar layar yang tersedia sehingga mencegah *overflow*.
16. `Icon`, untuk menampilkan *vector graphical icons* dari koleksi *Material Icons* pada *button* dan notifikasi.
17. `Text`, untuk menampilkan rangkaian teks di judul aplikasi, *profile*, *button labels*, dan `SnackBar` *message*.

## 3. Apa fungsi dari widget MaterialApp? Jelaskan mengapa widget ini umumnya digunakan sebagai root widget pada aplikasi Flutter!

`MaterialApp` adalah widget pembungkus tingkat atas yang memberikan fondasi sistem *Material Design* serta *global configurations* aplikasi, mulai dari *colour theme*/*typography* (`ThemeData`), judul aplikasi (`title`), *routing system*/*page navigation* (`Navigator`), *localisation*, dan penentuan *homepage*.

`MaterialApp` umumnya dipakai sebagai *root* widget karena `MaterialApp` menyediakan dependensi yang sifatnya wajib untuk widget yang ada di bawahnya. Widget-widget bawaan seperti `Scaffold`, `AppBar`, `InkWell`, dan `SnackBar` membutuhkan konteks dari `MaterialApp` (seperti `Theme`, `MediaQuery`, `Directionality`, `Navigator`, dan `ScaffoldMessenger`). Tanpa `MaterialApp` di *root* dari widget *tree*, widget-widget tersebut akan gagal dirender dan akan menghasilkan suatu error.

Selain itu, karena `MaterialApp` berada di *root* dari widget *tree*, aturan *theme*, ukuran layar, dan alur navigasi dapat diwariskan dan diakses secara seragam oleh seluruh halaman dalam aplikasi, sesuai dengan prinsip DRY (*Don't Repeat Yourself*) dalam pemrograman.

## 4. Jelaskan perbedaan antara StatelessWidget dan StatefulWidget! Kapan kita sebaiknya memilih StatelessWidget dan kapan harus menggunakan StatefulWidget?

`StatelessWidget` bersifat statis dan *immutable*. Tampilannya hanya bergantung pada konfigurasi/*arguments* yang diterima lewat *constructor* saat dibangun. Widget ini langsung memiliki *method* `build()` dan hanya akan di-*rebuild* jika widget *parent* me-*rebuild* dengan data baru. `StatelessWidget` semestinya digunakan ketika tampilan widget bersifat tetap dan tidak perlu mengubah data dirinya sendiri, misal `InfoCard`, `ItemCard`, atau *static page* seperti `MyHomePage`. Widget ini lebih ringan dan hemat dari segi *performance*.

Di sisi lain, `StatefulWidget` memiliki *state* internal yang dapat berubah secara dinamis selama aplikasi berjalan yang dikelola dalam kelas terpisah `State<T>`. Widget ini memiliki *lifecycle* seperti `initState()` dan `dispose()`, serta menyediakan *method* `setState()` untuk memberi tahu Flutter agar melakukan *rebuild* UI setiap kali terjadi perubahan data. `StatefulWidget` semestinya digunakan ketika tampilan UI harus merespons perubahan internal secara *real-time* seperti *form input* (*checkbox*, *text field*), animasi, *timer*, pengambilan data asinkron dari API, atau *counter*.

## 5. Apa itu BuildContext dan mengapa penting di Flutter? Bagaimana penggunaannya di dalam metode build?

`BuildContext` adalah *reference object* (*handle*) yang merepresentasikan lokasi spesifik suatu widget dalam *widget tree* (secara internal merujuk pada objek `Element` widget tersebut). Setiap widget memiliki `BuildContext`-nya sendiri. `BuildContext` sendiri berperan sebagai jembatan agar sebuah widget dapat berkomunikasi ke atas dan mengakses data dari widget leluhur (*ancestor*) di dalam *widget tree*, seperti tema, ukuran layar, *navigation systems*, atau `Scaffold`, secara langsung tanpa harus melempar parameter satu per satu dari *root tree* (*prop drilling*).

Flutter secara otomatis menyuntikkan parameter `BuildContext` *context* ke dalam `Widget build(BuildContext context)`. Di dalamnya, *context* umumnya diteruskan ke *method* `.of(context)` untuk mencari konfigurasi atau state leluhur terdekat. Pada proyek ini, `MediaQuery.of(context).size.width` di `InfoCard` bertugas untuk mengambil ukuran lebar layar *device* untuk menghitung lebar *card* secara *responsive*. Selain itu, `ScaffoldMessenger.of(context).showSnackBar(...)` di `ItemCard` bertugas untuk menelusuri *widget tree* ke atas untuk menemukan `Scaffold`/`ScaffoldMessenger` terdekat untuk menampilkan notifikasi `SnackBar`. Contoh lainnya adalah `Theme.of(context)` untuk mengakses *global colour themes* dan `Navigator.of(context)` untuk berpindah halaman.

## 6. Jelaskan konsep hot reload di Flutter dan apa perbedaannya dengan hot restart! Kapan kita tidak bisa hanya mengandalkan hot reload dan harus melakukan hot restart atau full restart?

*Hot reload* adalah fitur *development* Flutter (didukung *compiler* Just-In-Time/JIT) yang menyuntikkan Dart *code files* yang baru diubah langsung ke dalam Dart Virtual Machine (VM) yang sedang berjalan. Setelah kode dimasukkan, Flutter langsung memanggil ulang *method* `build()` untuk memperbarui tampilan *widget tree* dalam hitungan kurang dari satu detik tanpa menghancurkan *state* aplikasi saat ini.

*Hot reload* sendiri (`r` saja) memperbarui UI secara instan dengan mempertahankan *state* aplikasi (*variable*, *input form*, dan halaman aktif tidak hilang). Fungsi `main()` dan `initState()` tidak dijalankan ulang. Di sisi lain, *hot restart* (`R`, atau `Shift + R` lebih tepatnya) akan mengosongkan dan mereset seluruh *state* aplikasi kembali ke awal, lalu menjalankan ulang program mulai dari `main()` dan `initState()`. Waktunya akan sedikit lebih lama dari *hot reload* namun akan tetap jauh lebih cepat daripada *compile* ulang sepenuhnya.

Ketika kita tidak bisa mengandalkan *hot reload*, kita harus menjalankan *hot restart* ketika kita mengubah isi fungsi `main()`, *global*/*static variables*, atau logika *initialisation* di `initState()`, atau mengubah struktur tipe widget (misal dari `StatelessWidget` menjadi `StatefulWidget` atau sebaliknya) atau mengubah *constructor*/*schema* kelas model yang *instance*-nya sudah ada di *memory*.

*Hot restart* pun terkadang tidak bisa diandalkan, dan kita harus menjalankan *full restart* dengan menghentikan aplikasi (q) dan melakukan `flutter run` ulang ketika kita menambahkan atau mengubah dependensi, aset gambar atau *font* di dalam `pubspec.yaml`, atau mengubah kode/konfigurasi *native* spesifik platform (seperti file-file Android `build.gradle`, iOS `Info.plist`, atau C++ Windows).

## AI Disclosure and Reflections

Saya menggunakan *Generative AI* untuk membantu pengerjaan *Individual Assignment* 7 pekan ini, yaitu Gemini 3.8 Flash dan Gemini 4 Hydrogen melalui extension Antigravity di VSCode.

Karena permintaan utama tugas pekan ini cukup sederhana (dan petunjuk implementasinya sudah ada di dokumen *Individual Assignment* 7), saya lebih memanfaatkan AI untuk mempelajari sintaks serta dasar-dasar Dart, memahami perilaku widget Flutter lainnya (misalnya perilaku *ripple effect* pada `InkWell` dan menyesuaikan *colour scheme* dengan `myportfolio` versi website), serta memvalidasi pemahaman saya seputar pertanyaan reflektif dan menambah wawasan seputar Flutter dan Dart.

Untuk strategi *prompting*, saya tetap menerapkan batasan yang sama dengan pekan sebelumnya, yaitu dengan melarang Antigravity untuk mengubah *file* proyek secara langsung, sehingga saya tetap menulis seluruh perubahan program pada `main.dart` dan `menu.dart` secara mandiri. Saya juga mengarahkan *Generative AI* untuk memberikan penjelasan yang ringkas dan *to-the-point* agar diskusi tidak bertele-tele dan terasa lebih efektif sebagai sarana pembelajaran, bukan hanya menghasilkan kode yang tinggal saya *copy and paste* saja.

Keterbatasan yang saya temukan pada pekan ini adalah ketika saya mengimplementasikan `SnackBar` dan `SnackBarAction`. Pada awalnya, AI menyarankan saya untuk menambahkan ikon serta `SnackBarAction` 'Tutup' di dalam `SnackBar`. Ternyata, hasil dan perilakunya tidak sesuai ekspektasi saya, yaitu untuk `SnackBar` menutup dirinya sendiri setelah 2 detik tanpa harus ditutup secara manual. Karena saya menjalankan Flutter melalui Edge (saya tidak menggunakan Chrome, hanya Edge dan OperaGX; juga tidak memakai emulator karena keterbatasan *disk space* di laptop saya), `SnackBar` terus tertahan di layar dan tidak mau hilang otomatis, kecuali tombol tutup diklik secara manual. Setelah saya menghilangkan `SnackBarAction` itu, `SnackBar` muncul secara mulus, namun saat menghilang, `SnackBar` menghilang secara tiba-tiba tanpa animasi. Ketika saya mengembalikan *behaviour* kembali ke *fixed* agar animasi menghilangnya lebih mulus, `RoundedRectangleBorder` yang tersisa menimbulkan *white spot* aneh di bawah layar karena tetap terkena *rounding*. Pada akhirnya, saya memutuskan untuk kembali ke *fixed behaviour* sehingga tidak *floating* dan kembali menyerupai tutorial 8 (dengan *rounded edge* di bagian atas saja).

# Individual Assignment 8: Flutter Navigation, Layouts, Forms, and Input Elements

## 1. Jelaskan perbedaan antara Navigator.push(), Navigator.pushReplacement(), dan Navigator.pop(). Metode apa yang digunakan untuk membuka formulir dari kartu aksi? Jelaskan juga bagaimana opsi Home di drawer membawa pengguna kembali ke halaman utama.

`Navigator` pada Flutter sendiri mengelola perpindahan halaman dengan memakai struktur data Stack. `Navigator.push()` menambahkan *route* baru ke stack tanpa menghapus *route* sebelumnya, sedangkan `.pushReplacement()` langsung menggantikan *route* yang ada di *top of stack* dengan *route* baru. Sementara itu, `Navigator.pop()` mengambil dan menghapus *route* atau overlay (misal `AlertDialog`) paling atas stack agar tampilan kembali ke *route* di bawahnya. Seperti stack pada umumnya, `Navigator` bersifat *last in*, *first out* (LIFO).

Kartu aksi di ItemCard membuka halaman *forms* dengan memakai `Navigator.push()`. Hal ini membuat *homepage* tetap berada di stack (di bawah forms yang baru saja di-push) sehingga *user* bisa langsung kembali ke *home* dengan tombol *back* bawaan *device* tanpa harus membuka drawer dan menekan tombol *home*.

Sebaliknya, opsi *Home* pada `LeftDrawer` membawa user kembali ke homepage dengan memakai `Navigator.pushReplacement()` untuk kembali ke `MyHomePage`. Method ini mengganti halaman forms yang sedang aktif dengan `MyHomePage` sehingga alur navigasi tetap rapi tanpa adanya duplikat dalam stack.

## 2. Bagaimana susunan Scaffold, AppBar, dan Drawer membantu menjaga struktur halaman tetap konsisten? Berikan satu contoh penggunaan warna tema portofolio di lebih dari satu halaman.

Susunan tersebut menjaga struktur halaman agar tetap konsisten dengan menyediakan kerangka visual yang seragam di setiap halaman. `Scaffold` memisahkan *header* (`AppBar`), *sidebar* (`drawer`), dan isi dari halaman itu sendiri (`body`). `AppBar` memastikan setiap halaman selalu memiliki *navbar* dan *menu buttons* di posisi yang sama. Dengan memindahkan `LeftDrawer` menjadi widget sendiri dan memakainya berulang kali pada `MyHomePage` dan seluruh halaman *forms*, *list navigation* dan tampilan drawer akan sama di seluruh aplikasi.

Contoh dari penerapan *color theme* portfolio di lebih dari satu halaman adalah pada penggunaan warna `0xFF0C0E1A` (hitam tetapi tidak terlalu hitam) yang digunakan pada `backgroundColor` `AppBar` di `MyHomePage` dan seluruh halaman *forms*, serta pada `DrawerHeader` di `LeftDrawer`. Selain itu, warna utama `0xFF818CF8` (ungu pastel dari myportfolio versi web) juga digunakan pada tombol simpan di halaman *forms* dengan `Theme.of(context).colorScheme.primary`.

## 3. Mengapa tata letak tersebut dipilih untuk formulir? Jelaskan peran widget pengatur jarak dan widget penggulir ketika ruang layar terbatas.

Layout *forms* menggunakan `SingleChildScrollView` yang membungkus `Column` dengan `CrossAxisAlignment.stretch` karena susunan vertikal memudahkan *user* untuk mengisi *field* secara berurutan dari atas ke bawah. `Stretch` juga memastikan lebar setiap input *field* menyesuaikan lebar layar yang tersedia tanpa ukuran *static* yang bisa jadi terpotong pada device dengan layar yang lebih sempit. Hal ini ibarat mengatur `width: 100%` di CSS myportfolio versi web.

Saat ruang di layar terbatas, widget pengatur jarak seperti `Padding` dan `SizedBox` berperan menjaga keterbacaan *interface*. `Padding` memberikan jarak tepi agar elemen forms tidak saling menabrak dan tidak menempel ke pinggir layar, sedangkan `SizedBox` digunakan untuk menjaga jarak antar-*field* yang konsisten sehingga pesan *input validation* yang muncul tidak menimpa/berhimpitan dengan elemen selanjutnya.

Sementara itu, `SingleChildScrollView` berperan mencegah terjadinya *overflow* karena `Column` secara bawaan tidak bisa digulir. Saat layar berukuran kecil, ketika *item media* ditambahkan pada `CreativeProject` *forms*, atau saat *keyboard* muncul dan mempersempit tinggi tampilan, widget ini memastikan seluruh input dan tombol simpan/*save* tetap bisa dijangkau pengguna.

## 4. Apa peran GlobalKey<FormState>, validator, dan validate() saat tombol Simpan ditekan? Berikan satu contoh nilai yang ditolak oleh validasi dan jelaskan mengapa memilih jenis input atau papan ketik saja belum cukup.

Ketika tombol Simpan ditekan, `GlobalKey<FormState>` (`_formKey`) berperan sebagai penghubung agar tombol bisa mengakses `FormState` melalui `_formKey.currentState`. Dari situ, `validate()` dipanggil dan akan mengeksekusi `validator` untuk setiap kolom dalam `Form` serentak. Jika semua `validator` mengembalikan null, `validate()` mengembalikan true sehingga `AlertDialog` berisi ringkasan dapat ditampilkan. Sebaliknya, jika ada satu pun `validator` yang mengembalikan *error message*, dialog tidak akan dibuka dan *error message* langsung muncul untuk kolom yang bermasalah.

Contoh nilai yang ditolak oleh *input validation* adalah teks yang isinya hanya *whitespace* pada kolom wajib seperti nama institusi/proyek/posisi, karena dicek menggunakan `value.trim().isEmpty` (*whitespace* kena trim, dan *input field* berujung kosong). Contoh lainnya adalah teks seperti `github.com/...` pada kolom tautan/url karena tidak memiliki awalan `http://` atau `https://` yang valid; dan tanggal selesai yang lebih awal/duluan dari tanggal mulai.

Memilih jenis input atau keyboard (misal `TextInputType.url`) belum cukup karena hal itu hanya mempermudah tampilan keyboard dan tidak membatasi isi data secara ketat. Pengguna tetap bisa menempelkan teks yang salah format, membiarkan kolom wajib kosong, mengisi kolom dengan *whitespace*, atau melanggar aturan antarkolom dengan memasang tanggal selesai lebih dulu dari tanggal mulai, sehingga `validator` tetap harus ada.

## AI Disclosure and Reflections

Saya menggunakan *Generative AI* untuk membantu pengerjaan *Individual Assignment* 8 pekan ini, yaitu **Gemini 4 Hydrogen** melalui *extension* Antigravity di VSCode.

Pada tugas ini, bagian yang paling terbantu oleh AI adalah pengecekan serta penyusunan halaman formulir (`EducationFormPage`, `ExperienceFormPage`, dan `CreativeProjectFormPage`) agar konsisten mengikuti `project_form.dart` dari tutorial 9, penyeragaman *colour theme* dengan `myportfolio` versi web (`0xFF0C0E1A` dan `0xFF818CF8`), serta *input validation* yang sesuai dengan model aslinya di Django. Selain itu, AI juga membantu mengubah dan menerapkan relasi *1-to-Many* antara `CreativeProject` dan `PortfolioItem` di Django ke dalam bentuk *dynamic list* pada `StatefulWidget` (yang secara temporer dibatasi 3 item dulu sebelum implementasi DRF dan networking nantinya), serta me-*review* jawaban pertanyaan reflektif saya.

Untuk strategi *prompting*, saya tetap membatasi konteks yang diberikan serta mencegah Antigravity untuk mengubah file secara langsung, sama seperti pekan-pekan sebelumnya. Saya mengerjakannya secara bertahap per model (dimulai dari `Education`, merapikan `project_form.dart`, lalu `Experience`, hingga `CreativeProject`) sambil tetap memeriksa dan menyesuaikan detail kode secara manual.

Keterbatasan yang saya temukan pekan ini muncul pada tahap testing ketika AI melebihi cakupan pembelajaran sampai saat ini. AI sempat menginisiasi dan menyarankan untuk mengisi `test/widget_test.dart` dengan *widget test* untuk memverifikasi validasi serta navigasi formulir. Namun, karena materi *testing* pada Flutter/Dart belum dibahas di kelas maupun di tutorial apapun dan saya sendiri belum memahami konsep *widget testing* tersebut, saya memutuskan untuk tidak mengubah `widget_test.dart` dan hanya mengandalkan `flutter analyze` serta *manual testing* di *browser* sesuai arahan tugas.

# Individual Assignment 9: Flutter Backend Integration, Authentication, and CI/CD

## 1. Mengapa kita menggunakan `@JsonSerializable(fieldRename: FieldRename.snake)` dan `@JsonKey(includeToJson: false)` alih-alih mengirim objek `Map<String, dynamic>` mentah langsung dari widget? Jelaskan satu bug yang dicegah atau dapat dicegah oleh pendekatan ini pada model bagianmu.

`@JsonSerializable` digunakan daripada mengirim `Map<String, dynamic>` mentah langsung dari widget untuk menjaga type safety dan separation of concerns. Menulis `Map<String, dynamic>` secara manual di dalam widget sangat rentan terhadap typo pada nama key (misal hanya berupa string biasa) serta ketidakcocokan data type yang baru terdeteksi saat runtime. Dengan kelas model yang digenerasi oleh `json_serializable`, skema data terpusat di `lib/models/` dan diperiksa sejak compile-time, sementara lapisan UI cukup bekerja dengan objek Dart yang terstruktur.

Parameter `fieldRename: FieldRename.snake` secara otomatis menjembatani perbedaan naming convention antara Dart yang camelCase dengan serializer DRF yang snake_case tanpa harus menulis pemetaan manual satu per satu. Sementara itu, `@JsonKey(includeToJson: false)` memastikan field yang ditetapkan atau dihitung oleh server, seperti `id` di `Education`, `Experience`, dan `CreativeProject` maupun read-only field seperti `categoryDisplay` di `Experience` atau `dateAdded` dan `items` di `CreativeProject`, tetap di-deserialize saat menerima respon `GET`, tetapi tidak ikut di-serialize ke payload JSON saat mengirim request `POST`.

Salah satu bug yang dicegah oleh pendekatan ini pada model `Education` adalah kegagalan request `POST` akibat salah penamaan key (misal mengirim `startedAt` dan bukan `started_at` sehingga ditolak DRF dengan `400 Bad Request` karena `started_at` dianggap kosong) atau terkirimnya `"id": null` ke endpoint pembuatan entri baru. Selain itu, penggunaan model beserta `@JsonKey(defaultValue: '')` pada `description` di `Education` juga mencegah *runtime type error* (`type 'Null' is not a subtype of type 'String'`) ketika *backend* Django mengembalikan `"description": null` dalam respons JSON `GET /api/v1/education/`.

## 2. Mengapa Future yang diteruskan ke `FutureBuilder` harus diinisialisasi di dalam `initState()` alih-alih langsung di dalam `build()`, dan mengapa `ApiClient` sebaiknya melempar `ApiException` daripada mengembalikan null pada respons HTTP non-2xx?

`Future` yang diteruskan ke `FutureBuilder` harus diinisialisasi di dalam `initState()` (lalu disimpan dalam variabel *state* seperti `_educationsFuture`) daripada langsung memanggil metode `APIClient` di dalam `build()` karena `build()` dapat dipanggil berulang kali oleh Flutter setiap kali ada *rebuild*, misal karena `setState()`, kemunculan *keyboard*, animasi, atau perubahan orientasi/ukuran layar. Jika pemanggilan HTTP diletakkan langsung di dalam `build()`, setiap *rebuild* akan menciptakan objek `Future` baru dan memicu *request* ulang ke server terus-menerus, sehingga UI terus berkedip ke status *loading* dan memboroskan *bandwidth* maupun beban *backend*. Dengan menginisialisasinya di `initState()`, permintaan jaringan hanya dijalankan satu kali saat halaman dibuat, dan pembaruan ulang hanya terjadi secara terkontrol lewat `_reload()` ketika pengguna menarik `RefreshIndicator` atau menekan tombol *Retry*.

Sementara itu, `ApiClient` sebaiknya melempar `ApiException(statusCode, message)` pada respons HTTP non-2xx daripada mengembalikan `null` karena nilai `null` bersifat ambigu, yaitu pemanggil (*caller*) yang tidak dapat membedakan apakah operasi memang tidak memiliki data, gagal karena *server error* (`500`), atau gagal karena masalah autentikasi (`401`/`403`). Mengembalikan `null` juga memaksa setiap layar melakukan pengecekan `null` secara manual dan rentan terhadap *silent failure*.

Dengan melempar `ApiException` melalui `_ensureSuccess()`, kesalahan langsung terpropagasi ke `snapshot.hasError` pada `FutureBuilder` (untuk menampilkan pesan kesalahan beserta tombol *Retry* di *List Screen*) maupun ke blok `try-catch` pada *Form Screen*. Hal ini memungkinkan UI memeriksa `e.statusCode` secara eksplisit, yaitu misalnya menangani status `401` dengan menghapus sesi lewat `AuthState.logout()` dan meminta pengguna *login* ulang, serta menampilkan `SnackBar` informatif untuk error code lainnya.

## 3. Bandingkan `SessionAuthentication` milik Django (dari Tutorial 04/07) dengan `TokenAuthentication` milik DRF (dari Tutorial 10). Mengapa `myportfolio_mobile` menggunakan `TokenAuthentication` sementara `SessionAuthentication` tetap diaktifkan pada backend Django?

`SessionAuthentication` milik Django bekerja secara *stateful* berbasis *cookie* dan mekanisme browser web. Setelah pengguna *login*, server menyimpan data sesi dan mengirimkan *cookie* `sessionid` beserta CSRF token (`csrftoken`) yang otomatis disimpan serta dikirim kembali oleh *browser* pada setiap request berikutnya, sekaligus mewajibkan validasi CSRF pada metode ubah data (`POST`, `PUT`, `PATCH`, `DELETE`). Sebaliknya, `TokenAuthentication` milik DRF mengautentikasi client menggunakan token unik yang diperoleh setelah menukarkan *username* dan *password* pada endpoint `/api/v1/auth/token/`. Daripada mengandalkan cookie dan CSRF token, client cukup menyertakan header `Authorization: Token <key>` secara eksplisit pada setiap permintaan terproteksi.

`myportfolio_mobile` memilih `TokenAuthentication` karena client HTTP pada Flutter (`package:http` lewat `ApiClient`) tidak mengelola cookie jar dan mekanisme CSRF secara otomatis layaknya *browser* web. Dengan menyimpan token di dalam `AuthState` dan mengirimkannya melalui header `Authorization: Token <key>`, alur autentikasi menjadi jauh lebih sederhana, konsisten di berbagai *platform* (Android maupun Web), dan siklus hidup sesinya dapat dikendalikan langsung, baik saat logout melalui `/api/v1/auth/logout/` yang menghapus token di server maupun saat aplikasi mendeteksi status `401`.

Di sisi lain, `SessionAuthentication` tetap diaktifkan pada backend Django (terlihat pada `@authentication_classes([TokenAuthentication, SessionAuthentication])` di `main/api_views.py` serta rute web dan `/api-auth/`) agar aplikasi web `myportfolio` yang sudah dibangun pada tugas sebelumnya, termasuk halaman HTML, fitur *AJAX*, *Django Admin*, dan *DRF Browsable API*, tetap dapat digunakan oleh pengguna yang *login* lewat *browser* tanpa terganggu. Dengan menggabungkan keduanya, satu *backend* DRF yang sama dapat melayani *client* web berbasis sesi maupun *client* mobile berbasis token secara bersamaan.

## 4. Jelaskan peran job build (`very_good_workflows`) dan `build_apk` dalam pipeline `.github/workflows/main.yaml` milikmu (termasuk pemeriksaan apa saja yang dijalankan `very_good_workflows` di balik layar). Mengapa berkas `*.g.dart` dimasukkan ke `.gitignore` meskipun CI membutuhkannya untuk menganalisis dan membangun aplikasi?

Dalam pipeline `.github/workflows/main.yaml`, job `build` menggunakan *reusable workflow* `VeryGoodOpenSource/very_good_workflows/.github/workflows/flutter_package.yml@v2` sebagai gerbang verifikasi kualitas kode (*Continuous Integration*). Di balik layar, setelah memasang dependensi (`flutter pub get`) dan menjalankan perintah `setup` (d`art run build_runner build --delete-conflicting-outputs`), `very_good_workflows` secara otomatis menjalankan tiga pemeriksaan utama: pengecekan format kode (`dart format --output=none --set-exit-if-changed .`), analisis statis (`flutter analyze`), serta eksekusi seluruh pengujian otomatis (`flutter test`) beserta pengumpulan *code coverage* (dengan mengecualikan `**/*.g.dart` melalui `coverage_excludes`).

Sementara itu, job `build_apk` memiliki ketergantungan `needs: build`, sehingga hanya berjalan apabila seluruh pemeriksaan pada `build` lulus. Tugas utamanya adalah menghasilkan artefak rilis Android (*Continuous Delivery*): menyiapkan lingkungan Flutter (`subosito/flutter-action@v2`), mengambil dependensi, menjalankan ulang `build_runner`, lalu membangun APK rilis dengan `flutter build apk --release --dart-define=API_BASE_URL=https://muhammad-ghazi51-myportfolio.pws.cs.ui.ac.id` (atau `http://localhost:8000`) agar aplikasi terhubung ke *backend* PWS yang telah di-deploy. Berkas `app-release.apk` tersebut kemudian diunggah sebagai artefak `app-release-apk` melalui `actions/upload-artifact@v4` agar dapat diunduh langsung dari GitHub Actions.

Berkas `*.g.dart` tetap dimasukkan ke dalam `.gitignore` meskipun dibutuhkan oleh CI karena berkas tersebut merupakan *generated code* yang dapat dibuat ulang secara deterministik dari model sumbernya. Mengecualikan `*.g.dart` dari Git mencegah terjadinya *merge conflict* pada berkas hasil generasi, menjaga diff commit tetap bersih dan fokus pada kode yang ditulis manusia, serta menghindari risiko *stale code* akibat lupa menjalankan ulang build_runner sebelum commit. Karena baik build maupun build_apk sama-sama menjalankan `dart run build_runner build --delete-conflicting-outputs` sebelum menganalisis dan membangun aplikasi, CI tetap selalu memiliki berkas `*.g.dart` versi terbaru tanpa harus menyimpannya di repositori.

## AI Disclosure and Reflection

Saya menggunakan Generative AI untuk membantu pengerjaan Individual Assignment 9 pekan ini, yaitu Gemini 4 Hydrogen dan Gemini 4 Neon melalui extension Antigravity di VSCode.

Pada tugas ini, bagian yang paling terbantu oleh AI adalah pemahaman serta implementasi integrasi backend DRF untuk bagian portofolio selain `Project`, khususnya pada `CreativeProject` karena memiliki relasi *one-to-many* dengan `PortfolioItem` sehingga memerlukan penanganan *nested list* saat `GET` dan pengiriman item media secara berurutan ke `/api/v1/portfolio/<id>/items/` saat `POST`. Selain itu, AI juga membantu penyusunan unit test dasar menggunakan `MockClient` serta me-review jawaban pertanyaan reflektif.

Untuk strategi prompting, saya tetap menerapkan pendekatan yang sama seperti pekan-pekan sebelumnya, yaitu tidak membiarkan Antigravity mengubah file proyek secara langsung. Saya meminta AI mengadaptasi pola kode berbasis implementasi `Project` dari Tutorial 10, lalu mengadaptasi, memeriksa, dan menyesuaikan sendiri kode tersebut ke dalam proyek secara bertahap.

Adapun kendala kecil yang saya temukan saat implementasi adalah kesalahan `ClientException: Failed to fetch` ke `http://10.0.2.2:8000` ketika menjalankan aplikasi di browser Edge, serta perbedaan endpoint DRF yang menggunakan bentuk tunggal (`/api/v1/education/`, `/api/v1/experience/`, dan `/api/v1/portfolio/`). Hal ini saya sesuaikan secara manual dengan mencocokkan rute `api_urls.py` di backend Django dan menambahkan flag `--dart-define=API_BASE_URL=http://localhost:8000` saat pengujian di Edge.