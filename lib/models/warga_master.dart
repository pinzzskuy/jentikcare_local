class WargaMaster {
  final String nama;
  final String rt;
  final String kepalaKeluarga;
  final String anggotaKeluarga;

  const WargaMaster({
    required this.nama,
    required this.rt,
    required this.kepalaKeluarga,
    required this.anggotaKeluarga,
  });

  Map<String, dynamic> toMap() {
    return {
      'nama': nama,
      'rt': rt,
      'kepalaKeluarga': kepalaKeluarga,
      'anggotaKeluarga': anggotaKeluarga,
    };
  }

  factory WargaMaster.fromMap(Map<String, dynamic> map) {
    return WargaMaster(
      nama: (map['nama'] as String?) ?? '',
      rt: (map['rt'] as String?) ?? 'RT 01',
      kepalaKeluarga: (map['kepalaKeluarga'] as String?) ?? '',
      anggotaKeluarga: (map['anggotaKeluarga'] as String?) ?? '',
    );
  }
}

const List<WargaMaster> daftarWargaDadapsari = [
  WargaMaster(
    nama: 'Siti Aminah',
    rt: 'RT 01',
    kepalaKeluarga: 'Hendra Wijaya',
    anggotaKeluarga: 'Hendra Wijaya, Siti Aminah, Raka Pratama',
  ),
  WargaMaster(
    nama: 'Budi Santoso',
    rt: 'RT 01',
    kepalaKeluarga: 'Budi Santoso',
    anggotaKeluarga: 'Budi Santoso, Hartini, Dimas Saputra',
  ),
  WargaMaster(
    nama: 'Dewi Lestari',
    rt: 'RT 01',
    kepalaKeluarga: 'Supriyadi',
    anggotaKeluarga: 'Supriyadi, Dewi Lestari, Nisa Aulia, Fikri Hakim',
  ),
  WargaMaster(
    nama: 'Agus Setiawan',
    rt: 'RT 01',
    kepalaKeluarga: 'Agus Setiawan',
    anggotaKeluarga: 'Agus Setiawan, Wulan Sari, Kevin Setiawan',
  ),
  WargaMaster(
    nama: 'Rina Wulandari',
    rt: 'RT 01',
    kepalaKeluarga: 'Bambang Susilo',
    anggotaKeluarga: 'Bambang Susilo, Rina Wulandari, Zahra Putri',
  ),
  WargaMaster(
    nama: 'Joko Prasetyo',
    rt: 'RT 02',
    kepalaKeluarga: 'Joko Prasetyo',
    anggotaKeluarga: 'Joko Prasetyo, Sulastri, Gilang Ramadhan',
  ),
  WargaMaster(
    nama: 'Nurhayati',
    rt: 'RT 02',
    kepalaKeluarga: 'Ahmad Fauzi',
    anggotaKeluarga: 'Ahmad Fauzi, Nurhayati, Salma Azizah, Farhan Maulana',
  ),
  WargaMaster(
    nama: 'Eko Purnomo',
    rt: 'RT 02',
    kepalaKeluarga: 'Eko Purnomo',
    anggotaKeluarga: 'Eko Purnomo, Tri Wahyuni, Arya Kusuma',
  ),
  WargaMaster(
    nama: 'Sri Wahyuni',
    rt: 'RT 02',
    kepalaKeluarga: 'Kurniawan',
    anggotaKeluarga: 'Kurniawan, Sri Wahyuni, Nadia Putri',
  ),
  WargaMaster(
    nama: 'Mulyono',
    rt: 'RT 02',
    kepalaKeluarga: 'Mulyono',
    anggotaKeluarga: 'Mulyono, Sumarni, Bagas Pratama',
  ),
  WargaMaster(
    nama: 'Fitri Handayani',
    rt: 'RT 03',
    kepalaKeluarga: 'Rizky Hidayat',
    anggotaKeluarga: 'Rizky Hidayat, Fitri Handayani, Alifia Azzahra',
  ),
  WargaMaster(
    nama: 'Hendra Kurniawan',
    rt: 'RT 03',
    kepalaKeluarga: 'Hendra Kurniawan',
    anggotaKeluarga: 'Hendra Kurniawan, Maya Puspita, Yoga Nugraha',
  ),
  WargaMaster(
    nama: 'Yuni Kartika',
    rt: 'RT 03',
    kepalaKeluarga: 'Suryanto',
    anggotaKeluarga: 'Suryanto, Yuni Kartika, Laila Sari',
  ),
  WargaMaster(
    nama: 'Wahyu Nugroho',
    rt: 'RT 03',
    kepalaKeluarga: 'Wahyu Nugroho',
    anggotaKeluarga: 'Wahyu Nugroho, Indah Permata, Dani Saputra',
  ),
  WargaMaster(
    nama: 'Darmiati',
    rt: 'RT 03',
    kepalaKeluarga: 'Sutrisno',
    anggotaKeluarga: 'Sutrisno, Darmiati, Ilham Akbar',
  ),
  WargaMaster(
    nama: 'Rudi Hartono',
    rt: 'RT 04',
    kepalaKeluarga: 'Rudi Hartono',
    anggotaKeluarga: 'Rudi Hartono, Yulianti, Citra Lestari',
  ),
  WargaMaster(
    nama: 'Lina Marlina',
    rt: 'RT 04',
    kepalaKeluarga: 'Taufik Rahman',
    anggotaKeluarga: 'Taufik Rahman, Lina Marlina, Hafiz Rahman',
  ),
  WargaMaster(
    nama: 'Teguh Firmansyah',
    rt: 'RT 04',
    kepalaKeluarga: 'Teguh Firmansyah',
    anggotaKeluarga: 'Teguh Firmansyah, Rismawati, Ardiansyah',
  ),
  WargaMaster(
    nama: 'Endang Susilowati',
    rt: 'RT 04',
    kepalaKeluarga: 'Purnama Putra',
    anggotaKeluarga: 'Purnama Putra, Endang Susilowati, Vina Oktavia',
  ),
  WargaMaster(
    nama: 'Fajar Ramadhan',
    rt: 'RT 05',
    kepalaKeluarga: 'Fajar Ramadhan',
    anggotaKeluarga: 'Fajar Ramadhan, Desi Ratnasari, Kenzie Alfarizi',
  ),
  WargaMaster(
    nama: 'Mariam',
    rt: 'RT 05',
    kepalaKeluarga: 'Hasan Basri',
    anggotaKeluarga: 'Hasan Basri, Mariam, Yusuf Mansur, Aisyah Putri',
  ),
  WargaMaster(
    nama: 'Dedi Irawan',
    rt: 'RT 05',
    kepalaKeluarga: 'Dedi Irawan',
    anggotaKeluarga: 'Dedi Irawan, Rini Anggraini, Bintang Samudra',
  ),
  WargaMaster(
    nama: 'Ningsih Puspita',
    rt: 'RT 05',
    kepalaKeluarga: 'Haryanto',
    anggotaKeluarga: 'Haryanto, Ningsih Puspita, Salsa Bila',
  ),
  WargaMaster(
    nama: 'Bambang Riyadi',
    rt: 'RT 06',
    kepalaKeluarga: 'Bambang Riyadi',
    anggotaKeluarga: 'Bambang Riyadi, Kartini, Aditya Putra',
  ),
  WargaMaster(
    nama: 'Putri Anggraini',
    rt: 'RT 06',
    kepalaKeluarga: 'Irwan Setiadi',
    anggotaKeluarga: 'Irwan Setiadi, Putri Anggraini, Raisa Azzahra',
  ),
  WargaMaster(
    nama: 'Slamet Riyanto',
    rt: 'RT 06',
    kepalaKeluarga: 'Slamet Riyanto',
    anggotaKeluarga: 'Slamet Riyanto, Ngatinem, Wahyudi',
  ),
  WargaMaster(
    nama: 'Ratna Komalasari',
    rt: 'RT 06',
    kepalaKeluarga: 'Darmawan',
    anggotaKeluarga: 'Darmawan, Ratna Komalasari, Fadil Darmawan',
  ),
];
