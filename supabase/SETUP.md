# Setup akses Ruang Staf

1. Projek Supabase Free `GenQ Staff Portal Singapore` telah dibuat di rantau Singapore. Simpan kata laluan pangkalan data dalam password manager syarikat.
2. Jadual `staff_profiles` dan polisi Row Level Security telah disediakan melalui Supabase SQL Editor.
3. Pendaftaran terbuka telah dimatikan dalam Authentication → Sign In / Providers. Akaun perlu ditambah oleh pentadbir.
4. Dari Authentication, jemput akaun teacher secara manual. Tambah satu rekod `staff_profiles` bagi setiap akaun. Gunakan `staff` untuk akses baca dan `editor` untuk IT/Marketing.
5. Project URL dan publishable key projek Singapore telah dimasukkan ke `supabase-config.js`.
6. Jalankan `staff-documents.sql` sekali dalam SQL Editor untuk menyediakan bucket PDF private dan polisi Storage.

`publishable key` memang digunakan oleh pelayar. Jangan masukkan `secret` key atau kata laluan pangkalan data dalam laman atau repositori.

Halaman dokumen membolehkan editor memuat naik PDF melalui pilihan fail atau drag-and-drop. Akaun staf aktif boleh membuka PDF melalui pautan sementara. Bucket `staff-documents` mesti kekal private dan polisi Storage dalam `staff-documents.sql` mesti dipasang sebelum upload digunakan.
