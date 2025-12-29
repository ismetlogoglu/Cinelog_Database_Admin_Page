# DB Admin Panel (bootstrap)

Bu repo şu an **admin panel API iskeleti** olarak hazırlandı.

- Backend: Node.js + Express + TypeScript
- DB katmanı: Prisma (şimdilik SQLite ile)
- Amaç: Senin ERD + SQL dosyanı import edip tabloları modele dökmek ve admin sayfalarını/CRUD endpoint’lerini üretmek.

## Hızlı başlangıç

1) `.env` oluştur

- `.env.example` dosyasını kopyalayıp `.env` yap.

2) Bağımlılıkları kur

```bash
npm install
```

3) Prisma client üret + DB’yi oluştur

```bash
npm run db:generate
npm run db:push
```

4) Dev server

```bash
npm run dev
```

Şunları test edebilirsin:
- `GET /api/health`
- `GET /api/example-items`
- `POST /api/example-items` body: `{ "name": "test" }`

## Bizim yol haritası (yüksek seviye)

1) **Senin DB’yi içeri almak**
   - Elindeki `schema.sql` (veya benzeri) dosyasını projeye koyacağız.
   - Hangi DB engine? (Postgres / MySQL / SQLite) netleştirip `DATABASE_URL` ve Prisma provider’ı ayarlayacağız.

2) **Prisma modele çevirme**
   - Eğer mevcut DB’den başlayacaksak: `prisma db pull`
   - Eğer SQL’den migration yapacaksak: provider’a göre stratejiyi seçeceğiz.

3) **Admin API**
   - Her tablo için: list / detail / create / update / delete
   - İlişkiler: join’li endpointler, pagination, filtreleme, arama

4) **Admin UI** (istersen)
   - Hızlı seçenek: React + Vite + bir admin template (ör. React Admin)
   - Alternatif: sadece API + Postman/Swagger

5) **Auth & Yetki**
   - Admin login (session/JWT)
   - Role-based access (ör. admin/editor)

## Bana göndermen gerekenler

Başlamak için şunları paylaşman yeterli:
- ERD görseli (tablo adları + PK/FK’ler)
- DB oluşturan `.sql` dosyası
- Hangi DB kullanacağız? (Postgres/MySQL/SQLite)

## Docker olmadan (SQL-first) Postgres akışı

Eğer Docker kullanmayacaksak ve veritabanını **query’lerle** (SQL ile) bu projeden yönetmek istiyorsan, önerim:

- `database/schema.sql`: şema (CREATE TABLE/FK/INDEX)
- `database/seed.sql`: opsiyonel başlangıç verisi
- Script’ler:
   - `npm run db:init:sql` → schema + seed uygular
   - `npm run db:reset:sql` → public schema’yı drop edip yeniden kurar (DİKKAT: veri siler)

Bu akışın çalışması için `.env` içindeki `DATABASE_URL`’i Postgres formatında ayarlaman yeterli.
