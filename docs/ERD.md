# Tessera: model data (ERD)

Postgres. Konvensi: kunci UUID v7, buku besar tambah-saja (saldo selalu turunan), status lewat enum dan tabel event, Row-Level Security per organisasi. Multi-organisasi (`org_id`). Inti modelnya: **setiap percobaan absen disimpan, termasuk yang ditolak**, beserta setiap pemeriksaan di dalamnya. Tanda terima verifikasi adalah tampilan dari `verification_checks`.

## 1. Diagram

```mermaid
erDiagram
    organizations ||--o{ sites : has
    organizations ||--o{ divisions : has
    organizations ||--o{ employees : employs
    organizations ||--o{ shifts : defines
    divisions ||--o{ employees : groups
    employees |o--o{ employees : manages

    employees ||--o{ schedules : rostered
    shifts ||--o{ schedules : used_in

    employees ||--o{ biometric_consents : grants
    employees ||--o{ face_templates : enrolls
    employees ||--o{ voice_templates : enrolls
    employees ||--o{ devices : uses

    employees ||--o{ attendance_attempts : makes
    sites ||--o{ attendance_attempts : at
    devices ||--o{ attendance_attempts : from
    attendance_attempts ||--|{ verification_checks : contains

    employees ||--o{ attendance_days : summarized
    schedules |o--o| attendance_days : for
    attendance_days ||--o{ correction_requests : corrected_by
    employees ||--o{ leave_requests : requests
    organizations ||--o{ audit_logs : records

    organizations {
        uuid id PK
        text name
        text timezone "Asia/Jakarta"
        jsonb policy "ambang wajah, akurasi GPS maks, metode wajib"
    }
    sites {
        uuid id PK
        uuid org_id FK
        text name
        float center_lat
        float center_lng
        int radius_m
        jsonb polygon "GeoJSON, opsional"
        int max_accuracy_m "default 50"
        bool kiosk_enabled
    }
    divisions {
        uuid id PK
        uuid org_id FK
        text name
        enum required_method "button, face, face_voice"
    }
    employees {
        uuid id PK
        uuid org_id FK
        uuid division_id FK
        uuid manager_id FK
        uuid home_site_id FK
        text employee_code
        text name
        enum role "employee, supervisor, admin"
        enum status "active, inactive"
    }
    shifts {
        uuid id PK
        uuid org_id FK
        text name "Pagi"
        time starts_at
        time ends_at
        int grace_minutes
        bool crosses_midnight
    }
    schedules {
        uuid id PK
        uuid employee_id FK
        uuid shift_id FK
        date work_date
    }
    biometric_consents {
        uuid id PK
        uuid employee_id FK
        text policy_version
        timestamptz granted_at
        timestamptz revoked_at
    }
    face_templates {
        uuid id PK
        uuid employee_id FK
        text model "sface-2021dec"
        text model_version
        bytea embedding "vektor float32, bukan foto"
        int dims "128"
        float quality_score
        text_array poses "front, left, right"
        timestamptz created_at
        timestamptz deleted_at
    }
    voice_templates {
        uuid id PK
        uuid employee_id FK
        text model "wavlm-base-plus-sv"
        bytea embedding
        int dims
        timestamptz created_at
        timestamptz deleted_at
    }
    devices {
        uuid id PK
        uuid employee_id FK
        enum platform "ios, android, web, kiosk"
        text model
        text app_version
        enum integrity "unknown, passed, failed"
        timestamptz first_seen_at
    }
    attendance_attempts {
        uuid id PK
        uuid org_id FK
        uuid employee_id FK
        uuid site_id FK
        uuid device_id FK
        enum direction "check_in, check_out"
        enum method "button, face, voice, face_voice"
        timestamptz attempted_at
        float lat
        float lng
        float accuracy_m
        float distance_m
        bool location_mocked
        enum decision "accepted, rejected, needs_review"
        enum confidence "low, medium, high, very_high"
        text reason_code "outside_geofence, liveness_failed, face_mismatch"
        bool captured_offline
        text idempotency_key "unik, untuk sinkron antrean luring"
        text location_source "gps, network, simulated"
    }
    verification_checks {
        uuid id PK
        uuid attempt_id FK
        enum check "geofence, gps_accuracy, mock_location, liveness_active, liveness_passive, face_match, voice_phrase, voice_match, device_integrity"
        enum result "pass, fail, skipped"
        float score
        float threshold
        jsonb detail "urutan tantangan, jarak, model"
        int duration_ms
    }
    attendance_days {
        uuid id PK
        uuid employee_id FK
        uuid schedule_id FK
        date work_date
        uuid check_in_attempt_id FK
        uuid check_out_attempt_id FK
        enum status "present, late, on_leave, absent, holiday"
        int late_minutes
        bool corrected
    }
    correction_requests {
        uuid id PK
        uuid attendance_day_id FK
        uuid employee_id FK
        timestamptz proposed_check_in
        timestamptz proposed_check_out
        text reason
        enum status "pending, approved, rejected"
        uuid reviewer_id FK
        text reviewer_note
        timestamptz reviewed_at
    }
    leave_requests {
        uuid id PK
        uuid employee_id FK
        enum kind "sick, annual, permit"
        date starts_on
        date ends_on
        text reason
        enum status "pending, approved, rejected"
        uuid approver_id FK
    }
    audit_logs {
        uuid id PK
        uuid org_id FK
        uuid actor_id FK
        text action "threshold_changed, template_deleted"
        text entity
        uuid entity_id
        jsonb before
        jsonb after
        timestamptz at
    }
```

## 2. Urutan pemeriksaan dalam satu percobaan

```mermaid
flowchart LR
    A[Lokasi] -->|akurasi cukup, tidak palsu, di dalam area| B[Liveness aktif]
    A -->|gagal| X[Ditolak: tanda terima tetap dibuat]
    B --> C[Liveness pasif anti-spoof]
    C --> D[Cocokkan wajah ke templat pemilik akun]
    D --> E{Skor melewati ambang?}
    E -->|ya| OK[Diterima, keyakinan Tinggi]
    E -->|di zona abu-abu| R[Perlu tinjau]
    E -->|tidak| X
```

Absen tombol hanya menjalankan pemeriksaan lokasi (keyakinan Rendah). Metode suara menambah `voice_phrase` dan `voice_match`.

## 3. Aturan integritas dan privasi

| Aturan | Cara dijaga |
|---|---|
| Tidak ada foto wajah | Tidak ada kolom gambar di skema. Bingkai kamera hanya ada di memori perangkat |
| Templat hanya milik pemiliknya | Pencocokan 1:1 ke templat `employee_id` yang sedang masuk, bukan pencarian 1:N |
| Hak hapus | Menghapus mengisi `deleted_at` lalu menghapus `embedding` (diisi null), dicatat di `audit_logs` |
| Persetujuan dulu | Templat tidak bisa dibuat tanpa `biometric_consents` aktif |
| Percobaan tidak bisa diubah | `attendance_attempts` dan `verification_checks` tambah-saja; koreksi lewat `correction_requests` yang mengubah `attendance_days` |
| Ambang tercatat | Setiap `verification_checks` menyimpan `threshold` yang berlaku saat itu |
| Isolasi organisasi | RLS pada `org_id` |

## 4. Tampilan turunan

- `attendance_receipts`: gabungan percobaan + pemeriksaan untuk layar tanda terima.
- `rejected_attempts_map`: titik percobaan ditolak per lokasi untuk peta admin.
- `monthly_recap(employee_id, month, present, late, absent, leave)`.
