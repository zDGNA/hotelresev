# API Contract — SiHotel (Aplikasi Pemesanan Kamar Hotel)

Base URL (dev): `http://10.0.2.2:8000/api` (emulator Android) atau `http://localhost:8000/api` (web/iOS simulator)

Semua response sukses dibungkus format standar:
```json
{
  "success": true,
  "message": "Berhasil mengambil data",
  "data": { }
}
```

Semua response gagal:
```json
{
  "success": false,
  "message": "Pesan error",
  "errors": { "field": ["pesan validasi"] }
}
```

Auth pakai **Bearer Token** (Laravel Sanctum). Header untuk endpoint terproteksi:
```
Authorization: Bearer {token}
Accept: application/json
```

---

## 1. AUTH

### POST /auth/register
Request:
```json
{
  "name": "John Doe",
  "email": "john@email.com",
  "phone": "081234567890",
  "password": "password123",
  "password_confirmation": "password123"
}
```
Response 201:
```json
{
  "success": true,
  "message": "Registrasi berhasil",
  "data": {
    "user": { "id": 1, "name": "John Doe", "email": "john@email.com", "phone": "081234567890", "role": "guest", "avatar_url": null },
    "token": "1|abcdef123456..."
  }
}
```

### POST /auth/login
Request:
```json
{ "email": "john@email.com", "password": "password123" }
```
Response 200: sama shape dengan register (`user` + `token`).

### POST /auth/logout
Protected. Tidak ada body. Response 200, data null. Server invalidate token aktif.

### GET /auth/me
Protected. Mengembalikan `user` yang sedang login (untuk validasi token saat app dibuka kembali).

---

## 2. ROOMS (Kamar)

### GET /rooms
Query opsional: `?category=deluxe&min_price=&max_price=&search=`
Response 200:
```json
{
  "success": true,
  "data": [
    {
      "id": 1,
      "name": "Deluxe Room",
      "category": "Deluxe",
      "description": "Kamar nyaman dengan pemandangan kota...",
      "price": 850000,
      "image_url": "https://.../room1.jpg",
      "rating": 4.5,
      "review_count": 128,
      "facilities": ["WiFi", "AC", "TV", "Minibar", "Safe Box"],
      "capacity": 2,
      "bed_count": 1,
      "size": 32,
      "is_available": true
    }
  ]
}
```

### GET /rooms/{id}
Response 200: satu object room seperti di atas, ditambah field `gallery: ["url1","url2"]` (opsional).

### GET /rooms/{id}/availability?check_in=2026-06-20&check_out=2026-06-22
Response 200:
```json
{ "success": true, "data": { "is_available": true } }
```

---

## 3. BOOKINGS

### POST /bookings
Protected. Request:
```json
{
  "room_id": 2,
  "check_in": "2026-06-20",
  "check_out": "2026-06-22",
  "guests": 2,
  "notes": "Late check-in"
}
```
Response 201:
```json
{
  "success": true,
  "message": "Booking berhasil dibuat",
  "data": {
    "id": 101,
    "booking_code": "BK-20260620-101",
    "room": { "id": 2, "name": "Deluxe Ocean View", "image_url": "...", "price": 1200000 },
    "check_in": "2026-06-20",
    "check_out": "2026-06-22",
    "nights": 2,
    "guests": 2,
    "total_price": 2400000,
    "status": "pending",
    "payment_status": "unpaid",
    "created_at": "2026-06-19T10:00:00Z"
  }
}
```
`status` enum: `pending | confirmed | completed | cancelled`

### GET /bookings?status=active|completed|cancelled
Protected. Mengembalikan daftar booking milik user yang login. `status=active` mencakup `pending` + `confirmed`.

### GET /bookings/{id}
Protected. Detail satu booking.

### POST /bookings/{id}/cancel
Protected. Tidak ada body. Mengubah status jadi `cancelled` (hanya boleh jika status masih `pending`/`confirmed`).

---

## 4. TRANSACTIONS (Riwayat Keuangan Tamu)

### GET /transactions
Protected. Response 200:
```json
{
  "success": true,
  "data": {
    "summary": {
      "total_spent": 12100000,
      "active_bookings": 2
    },
    "items": [
      {
        "id": 501,
        "booking_id": 101,
        "title": "Booking Deluxe Ocean View",
        "type": "payment",
        "amount": 2400000,
        "date": "2026-06-20",
        "status": "success"
      }
    ]
  }
}
```
`type` enum: `payment | refund`

---

## 5. PROFILE

### GET /profile
Protected. Sama dengan `/auth/me`.

### PUT /profile
Protected. Request (multipart jika ada avatar, atau JSON tanpa avatar):
```json
{ "name": "John Doe", "phone": "081234567890" }
```
Response 200: object `user` terbaru.

### PUT /profile/password
Protected. Request:
```json
{ "current_password": "old123", "new_password": "new123", "new_password_confirmation": "new123" }
```

---

## HTTP Status Code yang dipakai
- 200 OK, 201 Created
- 401 Unauthorized (token invalid/expired → app harus redirect ke Login)
- 403 Forbidden
- 404 Not Found
- 422 Unprocessable Entity (validasi gagal → tampilkan `errors`)
- 500 Server Error
