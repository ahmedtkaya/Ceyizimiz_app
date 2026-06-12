# Çeyizimiz — FastAPI Backend Spesifikasyonu

Bu doküman, `ceyizimiz_app_v1` Flutter uygulamasının analizi sonucunda çıkarılan backend gereksinimlerini içerir. Backend **FastAPI** ile yazılacaktır. Bu dokümanı uygulayan kişi/ajan, buradaki modelleri, endpoint'leri ve iş kurallarını birebir takip etmelidir.

---

## 1. Uygulama Özeti

Çeyizimiz, evlenecek çiftlerin çeyiz listesini **birlikte** yönetmesini sağlayan bir mobil uygulamadır (Flutter). Mevcut uygulama tamamen in-memory state ile çalışıyor (`lib/app_state.dart`); backend bu state'i kalıcı ve iki partner arasında senkronize hale getirecek.

### Mevcut uygulamadaki özellikler (frontend'den çıkarılan)
- **Onboarding:** İki partner ismi girilir (`p1`, `p2`), uygulama başlatılır.
- **Ürün listesi:** Ürün ekleme, kategoriye göre filtreleme, detay görüntüleme.
- **Ürün alanları:** ad, kategori, fiyat (TL, tam sayı), ekleyen partner (`p1`/`p2`), favori (bool), alındı/done (bool), mağaza, not.
- **Favoriler:** Favori işaretleme/kaldırma, favori listesi ekranı.
- **Alışveriş:** "Alınacaklar" (done=false) ve "Alınanlar" (done=true) listeleri, alındı işaretleme.
- **Bütçe:** Toplam bütçe belirleme (varsayılan 250.000 TL), harcanan/planlanan/projeksiyon hesapları, partner bazında harcama, kategori bazında dağılım.
- **Profil:** Çift bilgisi, düğün tarihi (şu an hardcoded: 14.06.2026), istatistikler (toplam/alındı/favori), **"Listeyi paylaş" (davet bağlantısı)**, bildirim aç/kapa toggle'ı.

### Sabit kategoriler (frontend `lib/models.dart` ile birebir aynı olmalı)
```
Mutfak, Beyaz Eşya, Yatak Odası, Banyo, Salon, Elektronik
```
Kategoriler backend'de enum/sabit liste olarak tutulmalı (kullanıcı kategori ekleyemez). Renk bilgisi frontend'in işidir, backend sadece kategori adını saklar.

---

## 2. Önerilen Teknoloji Yığını

| Bileşen | Seçim |
|---|---|
| Framework | FastAPI (Python 3.12+) |
| ORM | SQLAlchemy 2.0 (async) |
| Veritabanı | PostgreSQL (geliştirme için SQLite kabul edilebilir) |
| Migration | Alembic |
| Validasyon | Pydantic v2 |
| Auth | JWT (access + refresh token), `pyjwt` veya `python-jose`, şifreler `bcrypt`/`passlib` ile hashlenecek |
| Sunucu | uvicorn |
| Test | pytest + httpx (async client) |

---

## 3. Domain Modeli ve Önemli Tasarım Kararları

Frontend'deki `by: 'p1' | 'p2'` modeli backend'de **gerçek kullanıcı kimliklerine** dönüştürülmeli. Temel kavram **Couple (çift)**: iki kullanıcıyı, ortak listeyi ve bütçeyi bağlayan çatı.

### Tasarım kararları
1. **Couple-merkezli veri:** Ürünler, bütçe ve düğün tarihi kullanıcıya değil çifte aittir. İki partner de aynı veriyi görür ve düzenler.
2. **Davet akışı:** Bir kullanıcı kayıt olur → couple otomatik oluşur → davet kodu/bağlantısı üretir → partner bu kodla kayıt olur/katılır ve couple'a bağlanır. (Profildeki "Listeyi paylaş → Davet bağlantısı kopyalandı" özelliğinin gerçek karşılığı.)
3. **Favori ve done durumları çifte aittir** (kullanıcı başına değil) — mevcut frontend davranışı böyle.
4. **Fiyat:** TL cinsinden **integer** olarak saklanır (kuruş yok, frontend `int price` kullanıyor). Negatif olamaz.
5. **ID'ler:** Backend tarafından atanır (frontend şu an `millisecondsSinceEpoch` kullanıyor — bu kaldırılacak). UUID önerilir.
6. **`store` alanı:** Frontend boş mağazayı `'—'` olarak gösteriyor; backend'de `null`/boş string saklanmalı, görsel temsil frontend'in işi.
7. **Soft delete gerekmez**, hard delete yeterli (v1).

### Varlıklar (Entities)

#### User
| Alan | Tip | Açıklama |
|---|---|---|
| id | UUID, PK | |
| email | str, unique, indexed | Giriş kimliği |
| password_hash | str | bcrypt |
| name | str | Partner adı (onboarding'deki isim) |
| couple_id | UUID, FK → Couple, nullable | Henüz eşleşmemiş kullanıcıda null olabilir |
| notifications_enabled | bool, default true | Profildeki bildirim toggle'ı (kullanıcı başına) |
| created_at / updated_at | datetime | |

#### Couple
| Alan | Tip | Açıklama |
|---|---|---|
| id | UUID, PK | |
| budget | int, default 250000 | TL, toplam bütçe |
| wedding_date | date, nullable | Profildeki düğün tarihi |
| invite_code | str, unique, indexed | Partner daveti için kısa kod (örn. 8 karakter) |
| created_at / updated_at | datetime | |

Bir couple'a en fazla 2 kullanıcı bağlanabilir (uygulama katmanında zorlanmalı).

#### Product
| Alan | Tip | Açıklama |
|---|---|---|
| id | UUID, PK | |
| couple_id | UUID, FK → Couple, indexed | |
| name | str, 1–120 karakter, zorunlu | |
| category | str enum, zorunlu | Yukarıdaki 6 kategoriden biri |
| price | int, ≥ 0, default 0 | TL |
| store | str, nullable, max 80 | Mağaza adı |
| note | str, nullable, max 500 | |
| is_favorite | bool, default false | |
| is_done | bool, default false | Alındı mı |
| added_by | UUID, FK → User | Ürünü ekleyen partner |
| created_at / updated_at | datetime | "Son eklenenler" sıralaması created_at DESC ile yapılır |

---

## 4. API Endpoint'leri

Tüm endpoint'ler `/api/v1` prefix'i altında. Auth dışındaki tüm endpoint'ler `Authorization: Bearer <token>` ister. Kullanıcı yalnızca kendi couple'ının verisine erişebilir (her sorguda `couple_id` kontrolü zorunlu).

### 4.1 Auth
| Method | Path | Açıklama |
|---|---|---|
| POST | `/auth/register` | Kayıt: `{email, password, name, invite_code?}`. `invite_code` verilirse o couple'a katılır (couple doluysa 409); verilmezse yeni couple oluşturulur. Dönen: user + token çifti |
| POST | `/auth/login` | `{email, password}` → `{access_token, refresh_token, user}` |
| POST | `/auth/refresh` | `{refresh_token}` → yeni access token |
| GET | `/auth/me` | Mevcut kullanıcı + couple özeti (partner adı dahil) |

### 4.2 Couple
| Method | Path | Açıklama |
|---|---|---|
| GET | `/couple` | Couple detayı: budget, wedding_date, invite_code, iki partnerin `{id, name}` listesi |
| PATCH | `/couple` | `{budget?, wedding_date?}` günceller. budget > 0 olmalı (frontend `Geçerli bir tutar girin` validasyonuyla uyumlu) |
| POST | `/couple/invite` | Yeni davet kodu üretir (eskisini geçersiz kılar) → `{invite_code, invite_url}` |
| POST | `/couple/join` | `{invite_code}` — kayıtlı ama couple'sız kullanıcının katılması için. Kullanıcının tek başına olduğu boş couple varsa silinir |

### 4.3 Users
| Method | Path | Açıklama |
|---|---|---|
| PATCH | `/users/me` | `{name?, notifications_enabled?}` |

### 4.4 Products
| Method | Path | Açıklama |
|---|---|---|
| GET | `/products` | Couple'ın tüm ürünleri. Query parametreleri: `category` (kategori adı, filtre), `is_favorite` (bool), `is_done` (bool), `limit`/`offset`. Varsayılan sıralama `created_at DESC` |
| POST | `/products` | `{name, category, price, store?, note?}` — `added_by` token'daki kullanıcıdan alınır. 201 + ürün döner |
| GET | `/products/{id}` | Ürün detayı (detay ekranı için; ekleyen partnerin adı da dönmeli) |
| PATCH | `/products/{id}` | `{name?, category?, price?, store?, note?, is_favorite?, is_done?}` — favori toggle ve alındı toggle bu endpoint ile yapılır |
| DELETE | `/products/{id}` | 204 (frontend'de henüz silme yok ama backend desteklemeli) |

### 4.5 Stats (Bütçe & Ana sayfa ekranları için)
Frontend şu an tüm türev değerleri client'ta hesaplıyor; backend tek bir özet endpoint ile bunları sağlamalı:

| Method | Path | Açıklama |
|---|---|---|
| GET | `/stats/summary` | Aşağıdaki şemada tek seferde tüm istatistikler |

```json
{
  "total_count": 16,
  "done_count": 6,
  "remaining_count": 10,
  "favorite_count": 6,
  "progress_pct": 38,
  "budget": 250000,
  "spent": 36450,
  "planned": 150800,
  "projected": 187250,
  "over_budget": false,
  "budget_used_pct": 15,
  "spent_by_partner": [
    {"user_id": "...", "name": "Elif", "spent": 28100},
    {"user_id": "...", "name": "Mert", "spent": 8350}
  ],
  "by_category": [
    {"category": "Mutfak", "total_count": 4, "done_count": 2, "spent": 4150, "planned": 11000}
  ]
}
```

İş kuralları (frontend `app_state.dart` ile birebir):
- `spent` = `is_done=true` ürünlerin fiyat toplamı
- `planned` = `is_done=false` ürünlerin fiyat toplamı
- `projected` = spent + planned
- `over_budget` = projected > budget
- `progress_pct` = round(done_count / total_count × 100), total 0 ise 0
- `budget_used_pct` = clamp(spent / budget, 0, 1) × 100, budget 0 ise 0
- `spent_by_partner` = partner bazında **done** ürünlerin toplamı (ekleyen kişiye göre)

### 4.6 Categories
| Method | Path | Açıklama |
|---|---|---|
| GET | `/categories` | Sabit kategori listesi `["Mutfak", "Beyaz Eşya", ...]` (frontend ile tek doğruluk kaynağı olması için) |

---

## 5. Pydantic Şema Örnekleri

```python
class ProductCreate(BaseModel):
    name: str = Field(min_length=1, max_length=120)
    category: CategoryEnum
    price: int = Field(ge=0, default=0)
    store: str | None = Field(default=None, max_length=80)
    note: str | None = Field(default=None, max_length=500)

class ProductUpdate(BaseModel):
    name: str | None = Field(default=None, min_length=1, max_length=120)
    category: CategoryEnum | None = None
    price: int | None = Field(default=None, ge=0)
    store: str | None = Field(default=None, max_length=80)
    note: str | None = Field(default=None, max_length=500)
    is_favorite: bool | None = None
    is_done: bool | None = None

class ProductOut(BaseModel):
    id: UUID
    name: str
    category: str
    price: int
    store: str | None
    note: str | None
    is_favorite: bool
    is_done: bool
    added_by: UUID
    added_by_name: str   # detay ekranında "Ekleyen" gösterimi için
    created_at: datetime
```

`CategoryEnum`:
```python
class CategoryEnum(str, Enum):
    mutfak = "Mutfak"
    beyaz_esya = "Beyaz Eşya"
    yatak_odasi = "Yatak Odası"
    banyo = "Banyo"
    salon = "Salon"
    elektronik = "Elektronik"
```

---

## 6. Hata Standartları

- 400: validasyon hatası (Pydantic otomatik 422 de kabul)
- 401: token yok/geçersiz/süresi dolmuş
- 403: başka couple'ın kaynağına erişim denemesi
- 404: kaynak bulunamadı
- 409: çakışma (email zaten kayıtlı, couple dolu, geçersiz davet kodu kullanımı)
- Hata gövdesi: `{"detail": "açıklama"}` (FastAPI varsayılanı yeterli)

Hata mesajları **Türkçe** olmalı (uygulama Türkçe), örn. `"Bu e-posta zaten kayıtlı"`.

---

## 7. Proje Yapısı (öneri)

```
backend/
├── app/
│   ├── main.py              # FastAPI app, router include, CORS
│   ├── core/
│   │   ├── config.py        # pydantic-settings ile env
│   │   ├── security.py      # JWT, password hash
│   │   └── deps.py          # get_db, get_current_user, get_current_couple
│   ├── models/              # SQLAlchemy modelleri (user, couple, product)
│   ├── schemas/             # Pydantic şemaları
│   ├── routers/             # auth, couple, users, products, stats, categories
│   ├── services/            # iş mantığı (stats hesapları, davet akışı)
│   └── db.py                # async engine, session
├── alembic/
├── tests/
├── pyproject.toml           # veya requirements.txt
├── .env.example
└── README.md
```

### Ortam değişkenleri (.env)
```
DATABASE_URL=postgresql+asyncpg://user:pass@localhost:5432/ceyizimiz
JWT_SECRET=<random>
JWT_ALGORITHM=HS256
ACCESS_TOKEN_EXPIRE_MINUTES=30
REFRESH_TOKEN_EXPIRE_DAYS=30
INVITE_URL_BASE=https://ceyizimiz.app/join   # davet bağlantısı tabanı
CORS_ORIGINS=*
```

---

## 8. Diğer Gereksinimler

- **CORS:** Flutter web/mobil için açık olmalı (geliştirmede `*`, üretimde kısıtlı).
- **Senkronizasyon:** v1'de polling yeterli (partner değişikliği görmek için listeyi yeniden çeker). WebSocket/SSE v2'ye bırakılabilir — kod yapısı buna engel olmasın.
- **Bildirimler:** v1'de sadece `notifications_enabled` tercihi saklanır. Push (FCM) entegrasyonu v2. (İleride: "partnerin ürün ekledi/aldı" bildirimi.)
- **Seed verisi:** Geliştirme/demo için `app_state.dart` içindeki 16 örnek ürünü oluşturan bir seed script'i yazılmalı (Elif & Mert çifti, bütçe 250.000, düğün tarihi 2026-06-14).
- **OpenAPI:** FastAPI'nin otomatik `/docs` çıktısı yeterli; tüm endpoint'lere `summary` ve Türkçe `description` eklenmeli.
- **Test kapsamı (asgari):** auth akışı (register/login/refresh), davet ile couple'a katılma, couple izolasyonu (başka couple'ın ürününe 403/404), product CRUD, stats hesaplarının doğruluğu (yukarıdaki iş kurallarıyla).

## 9. Kapsam Dışı (v1'de yapılmayacak)

- Ürün fotoğrafı yükleme
- Push notification gönderimi (sadece tercih saklanır)
- Gerçek zamanlı senkronizasyon (WebSocket)
- E-posta doğrulama / şifre sıfırlama (v1.1'e bırakılabilir, ama endpoint isimlendirmesi buna yer bıraksın)
- Kullanıcı tanımlı kategoriler
