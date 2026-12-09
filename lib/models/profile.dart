class UserProfile {
  const UserProfile({
    this.idUser,
    this.isAdmin = false,
    required this.email,
    required this.name,
    required this.role,
    this.displayName = '',
    this.faculty = '',
    this.batch,
    this.phone = '',
    this.photoUrl = '',
    this.codPoint = '',
    this.isVerified = false,
    this.isComplete = false,
  });

  final String email, name, role, displayName, faculty, phone, photoUrl, codPoint;
  final int? idUser, batch;
  final bool isAdmin, isVerified, isComplete;

  factory UserProfile.fromJson(Map<String, dynamic> j) => UserProfile(
        idUser: j['id_user'] as int?,
        isAdmin: j['is_admin'] as bool? ?? false,
        email: j['email'] as String? ?? '',
        name: j['name'] as String? ?? '',
        role: j['role'] as String? ?? 'buyer',
        displayName: j['display_name'] as String? ?? '',
        faculty: j['faculty'] as String? ?? '',
        batch: j['batch'] as int?,
        phone: j['phone'] as String? ?? '',
        photoUrl: j['photo_url'] as String? ?? '',
        codPoint: j['cod_point'] as String? ?? '',
        isVerified: j['is_verified'] as bool? ?? false,
        isComplete: j['is_complete'] as bool? ?? false,
      );
}

class FavoriteBrand {
  const FavoriteBrand({required this.id, required this.brand});
  final int id;
  final String brand;

  factory FavoriteBrand.fromJson(Map<String, dynamic> j) =>
      FavoriteBrand(id: j['id'] as int, brand: j['brand'] as String);
}

/// Choices mirror accounts/models.py in RewareUI.
const facultyChoices = {
  'FK': 'Kedokteran',
  'FKG': 'Kedokteran Gigi',
  'FF': 'Farmasi',
  'FKM': 'Kesehatan Masyarakat',
  'FIK': 'Ilmu Keperawatan',
  'FMIPA': 'Matematika dan Ilmu Pengetahuan Alam',
  'FT': 'Teknik',
  'FASILKOM': 'Ilmu Komputer',
  'FH': 'Hukum',
  'FEB': 'Ekonomi dan Bisnis',
  'FIB': 'Ilmu Pengetahuan Budaya',
  'FPSI': 'Psikologi',
  'FISIP': 'Ilmu Sosial dan Ilmu Politik',
  'FIA': 'Ilmu Administrasi',
  'VOKASI': 'Program Pendidikan Vokasi',
};

const codPointChoices = {
  'stasiun-ui': 'Stasiun UI',
  'perpustakaan-pusat': 'Perpustakaan Pusat',
  'balairung': 'Balairung',
  'pusgiwa': 'Pusgiwa',
  'masjid-ui': 'Masjid Ukhuwah Islamiyah',
  'kutek': 'Area Kutek',
};

const brandChoices = [
  "Levi's", 'Zara', 'Uniqlo', 'Erigo', 'H&M', 'Lacoste', 'Colorbox',
  'et cetera', 'Urban&Co',
];

const roleLabels = {'buyer': 'Buyer', 'seller': 'Seller'};
