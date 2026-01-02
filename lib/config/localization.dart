import 'package:flutter/material.dart';

/// Localization configuration for the app
class AppLocalization {
  static const supportedLocales = [Locale('id', 'ID')];
  static const defaultLocale = Locale('id', 'ID');

  /// All Indonesian translations
  static const Map<String, String> id = {
    // Navigation & General
    'app_title': 'GKMI Synergio',
    'back': 'Kembali',
    'next': 'Lanjut',
    'cancel': 'Batal',
    'save': 'Simpan',
    'continue': 'Lanjutkan',
    'confirm': 'Konfirmasi',
    'edit': 'Ubah',
    'delete': 'Hapus',
    'submit': 'Kirim',
    'loading': 'Memuat...',
    'error': 'Terjadi kesalahan',
    'success': 'Berhasil',
    'warning': 'Peringatan',
    'info': 'Informasi',

    // Authentication
    'login': 'Masuk',
    'logout': 'Keluar',
    'register': 'Daftar',
    'forgot_password': 'Lupa kata sandi?',
    'dont_have_account': 'Belum punya akun?',
    'already_have_account': 'Sudah punya akun?',
    'login_now': 'Masuk sekarang',
    'register_now': 'Daftar sekarang',

    // Login Screen
    'login_title': 'Masuk ke Akun Anda',
    'login_subtitle': 'Masukkan username dan kata sandi Anda',
    'username': 'Username',
    'password': 'Kata Sandi',
    'remember_me': 'Ingat saya',
    'login_button': 'Masuk',
    'login_error': 'Username atau kata sandi salah',
    'login_empty_error': 'Harap isi semua kolom',

    // Registration - KTP Upload
    'registration_title': 'Pendaftaran',
    'ktp_upload_title': 'Unggah KTP Anda',
    'ktp_upload_subtitle': 'Ambil foto KTP Anda untuk verifikasi identitas',
    'ktp_upload_instruction': 'Pastikan KTP terlihat jelas dan seluruh bagian terangkap dalam foto',
    'take_photo': 'Ambil Foto',
    'choose_from_gallery': 'Pilih dari Galeri',
    'ktp_uploaded': 'KTP telah diunggah',
    'ktp_upload_error': 'Gagal mengunggah KTP',
    'ktp_required': 'KTP harus diunggah',

    // Registration - User Data
    'user_data_title': 'Data Pribadi',
    'user_data_subtitle': 'Lengkapi data pribadi Anda',
    'full_name': 'Nama Lengkap',
    'phone': 'Nomor Telepon',
    'email': 'Email',
    'gender': 'Jenis Kelamin',
    'male': 'Laki-laki',
    'female': 'Perempuan',
    'other': 'Lainnya',
    'identity_number': 'Nomor KTP',
    'marital_status': 'Status Pernikahan',
    'family_position': 'Posisi Keluarga',
    'job': 'Pekerjaan',
    'education_level': 'Tingkat Pendidikan',
    'single': 'Belum Menikah',
    'married': 'Menikah',
    'divorced': 'Cerai',
    'widowed': 'Duda/Janda',
    'father': 'Ayah',
    'mother': 'Ibu',
    'son': 'Anak Laki-laki',
    'daughter': 'Anak Perempuan',
    'brother': 'Saudara Laki-laki',
    'sister': 'Saudara Perempuan',
    'elementary': 'SD',
    'junior_high': 'SMP',
    'senior_high': 'SMA',
    'diploma': 'Diploma',
    'bachelor': 'S1',
    'master': 'S2',
    'doctorate': 'S3',

    // Registration - Credentials
    'credentials_title': 'Akun Anda',
    'credentials_subtitle': 'Buat username dan kata sandi untuk akun Anda',
    'new_username': 'Username Baru',
    'new_password': 'Kata Sandi Baru',
    'confirm_password': 'Konfirmasi Kata Sandi',
    'username_requirement': 'Username minimal 8 karakter, hanya huruf kecil dan angka',
    'password_requirement': 'Kata sandi minimal 8 karakter, maksimal 16 karakter, harus mengandung huruf besar, huruf kecil, angka, dan simbol',
    'password_mismatch': 'Kata sandi tidak sesuai',
    'register_button': 'Daftar',
    'registration_complete': 'Pendaftaran berhasil!',

    // Validation Messages
    'field_required': 'Kolom ini wajib diisi',
    'invalid_email': 'Email tidak valid',
    'invalid_phone': 'Nomor telepon tidak valid (8-15 digit)',
    'invalid_identity_number': 'Nomor KTP harus 16 digit',
    'name_too_long': 'Nama terlalu panjang (maksimal 255 karakter)',
    'name_too_short': 'Nama terlalu pendek (minimal 1 karakter)',

    // API Error Messages
    'network_error': 'Gagal terhubung ke server. Periksa koneksi internet Anda.',
    'server_error': 'Terjadi kesalahan pada server. Coba lagi nanti.',
    'timeout_error': 'Koneksi timeout. Coba lagi.',
    'unknown_error': 'Terjadi kesalahan yang tidak diketahui.',

    // Messages
    'are_you_sure': 'Apakah Anda yakin?',
    'confirm_action': 'Konfirmasi tindakan ini',
    'action_cannot_be_undone': 'Tindakan ini tidak dapat dibatalkan',
    'retry': 'Coba Lagi',
    'skip': 'Lewati',
    'or': 'atau',
  };

  /// Get translated string
  static String get(String key) {
    return id[key] ?? key;
  }

  /// Get translated string with parameters
  static String getWithParams(String key, Map<String, String> params) {
    String value = id[key] ?? key;
    params.forEach((paramKey, paramValue) {
      value = value.replaceAll('{$paramKey}', paramValue);
    });
    return value;
  }
}
