# Swiggy Food Delivery Analytics (PostgreSQL / 3NF)

## 1. Dataset təsviri və mənbə
- **Mənbə:** Kaggle — [Swiggy Food Delivery Dataset](https://www.kaggle.com/datasets/vanithacheerla/swiggy-food-delivery-dataset) (Lisenziya: Unknown).
- **Xarakter:** Sintetik (təhsil və analiz məqsədli) dataset; 50 000 sətir, 21 sütun, əhatə etdiyi dövr: **1 yanvar 2025 – 31 avqust 2026** (20 ay).
- **Vahid qəbulu:** Mənbədə pul və məsafə vahidləri açıq göstərilmədiyi üçün valyuta **INR (₹)**, məsafə **km** qəbul edilib.
- **Törəmə göstəricilər:** Endirim payı `Discount / Order_Value`; `Net_Revenue = Order_Value - Discount + Delivery_Charges + Tax` (yalnız kiçik yuvarlaqlaşdırma fərqləri ilə).

### Sütunların qısa xülasəsi
| Sütun | Tip / Vahid | Qısa izah |
| :--- | :--- | :--- |
| `Order_ID`, `Customer_ID`, `Restaurant_ID` | mətn | İdentifikatorlar (50 000 / 14 479 / 900 unikal) |
| `Restaurant_Name` | mətn | 78 unikal ad (eyni ad bir neçə ID ilə təkrarlana bilir) |
| `Order_Date`, `Delivery_Date`, `Order_Time` | tarix / saat | Sifariş və çatdırılma vaxtı (`07:00–23:59`) |
| `City`, `Cuisines`, `Food_Category` | kateqoriya | 8 şəhər, 15 mətbəx növü, 20 yemək kateqoriyası |
| `Quantity` | tam ədəd | Məhsul sayı (`1–5`) |
| `Order_Value`, `Discount`, `Delivery_Charges`, `Tax`, `Net_Revenue` | INR (`₹`) | Qiymət, endirim, çatdırılma haqqı, vergi və xalis gəlir |
| `Payment_Method`, `Order_Status` | kateqoriya | `Card`, `Cash`, `UPI`, `Wallet` / `Delivered`, `Delayed`, `Cancelled` |
| `Delivery_Time`, `Delivery_Distance` | dəqiqə / km | Çatdırılma müddəti (`0–100`) və məsafə (`1–20`) |
| `Customer_Rating` | onluq (`1–5`) | Müştəri reytinqi (3 487 boşluq) |

### İlkin auditdə aşkarlanan 3 əsas problem
1. **`Customer_Rating` boşluqları:** 3 487 boş dəyər `Cancelled` sifarişlərə düşür (çatdırılmayan sifarişə reytinq verilmir).
2. **`Order_Status` və `Delivery_Time` uyğunsuzluğu:** `Delayed` 32–100 dəq, `Delivered` 15–80 dəq aralığında üst-üstə düşür; `Cancelled` sifarişlərdə müddət `0`-dır və vaxt hesablamalarından çıxarılır.
3. **Sintetik əlaqə məhdudiyyəti:** Çatdırılma vaxtı əsasən məsafə ilə bağlıdır (korrelyasiya ~0.57); saat, şəhər, mətbəx və məhsul sayına görə orta vaxt ~36 dəq civarında qalır, `Delayed` statusunun payı məsafələr üzrə ~5.5% səviyyəsində görünür.

## 2. Memarlıq və təmizləmə (`raw_swiggy_orders` → `swiggy_temiz` → 3NF)
- **Xam yükləmə və təmizləmə (`temizleme_swiggy.sql`):** 50 000 sətirlik data PostgreSQL-də `swiggy_project` sxeminə yükləndi; dublikatlar, `NULL` və uyğunsuz dəyərlər təmizlənib `swiggy_temiz` yaradıldı.
- **3NF cədvəlləri:**
  - `Musteriler cedveli.sql` (`musteriler`): `customer_id (PK)`, `DISTINCT ON (customer_id)` ilə unikal siyahı.
  - `restoranlar cedveli.sql` (`restoranlar`): `restaurant_id (PK)`, `restaurant_name`, `city`, `cuisines`, `food_category`.
  - `sifarisler cedveli sql.sql` (`sifarisler`): `order_id (PK)`, `customer_id (FK)`, `restaurant_id (FK)`, tarix/saat, miqdar, maliyyə, ödəniş, status, müddət, məsafə və reytinq.
- **Repodakı digər fayllar:** `Food delivery project Sql.png` (ER diaqram), `Swiggy_project analiz suallari.sql` (analitik sorğular), `swiggy_project.sifarisler - Pivot table swiggy.pdf` (Excel-də Pivot boş göründüyü üçün Google Sheets-də hazırlanmış audit/export).

## 3. Əsas göstəricilər və audit qeydi
- **Analiz həcmi:** Təmizlik və status/key uyğunlaşdırmasından sonra **46 513** sifariş (`Delivered` + `Delayed`).
- **Orta çatdırılma müddəti:** `Delivered` **34.89 dəq**, `Delayed` **59.74 dəq** (~1.7–1.8× fərq; `delivery_time` mətn tipindən rəqəmə çevrilib, `Cancelled` hesablamadan çıxarılıb).

## 4. Analitik nəticələr (`Swiggy_project analiz suallari.sql`)
- **Top 10 restoran (gəlir / `INR`):** İlk 3-lük — `Saravana Bhavan` (`REST643`, Delhi: 73 sifariş, 44 645.89 ₹), `Bedekar Misal` (`REST360`, Pune: 69 sifariş, 43 971.35 ₹), `Nagarjuna` (`REST948`, Bengaluru: 72 sifariş, 43 408.92 ₹). Top 10 aralığı ~40.9k–44.6k ₹; dövriyyə şəhərlər üzrə paylanıb.
- **Mətbəx növləri (15 kateqoriya):** Sifarişdə `Burgers` (3 819; 2 055 735.59 ₹), xalis gəlirdə `Healthy Food` (2 060 406.49 ₹; 3 816), 3-cü həcmdə `Chinese` (3 751; 2 012 166.26 ₹), orta çekdə `Punjabi` (546.77 ₹) öndədir. Bütün kateqoriyalarda orta çek ~522–547 ₹ aralığındadır.
- **Şəhərlər (8 bazar):** Lider `Chennai` (7 554 sifariş; 4 076 479.15 ₹), ən yüksək orta çek `Pune` (545.16 ₹), ən aşağı orta çek `Mumbai` (531.24 ₹; 6 058 sifariş), 8-ci yer `Visakhapatnam` (5 030 sifariş; 2 703 504.05 ₹). Gəlir fərqi əsasən həcmdən qaynaqlanır.
- **Aylıq trend (2025-01 – 2026-08):** Sabit 2 264–2 630 sifariş/ay (~1.21M–1.40M ₹). Hər iki ildə fevral zəifdir (2025-02: 1 250 664.84 ₹; 2026-02: 1 207 946.25 ₹). Pik həcm `2025-10` (2 630; 1 396 906.86 ₹), ən yüksək orta çek `2026-04` (551.10 ₹), güclü bağlanış/yay `2026-08` (1 394 653.38 ₹).
- **Ödəniş üsulları və ləğv:** `UPI` liderdir (27 277 sifariş; 14 690 550.20 ₹; 6.79% ləğv), onu `Card` izləyir (12 696; 6 806 385.39 ₹; 7.43% ləğv). `Cash` 7.19%, `Wallet` ən aşağı ləğv faizi ilə 6.60%.
- **45 dəqiqə həddi vs `order_status`:** Cəmi 8 733 sifariş (17.46%) >45 dəq olsa da, 6 462-si (12.92%) `Delivered` (orta məsafə 11.74), 2 271-i (4.54%) `Delayed` (orta məsafə 5.87 — hazırlıq/mətbəx siqnalı) düşüb. 289 sifariş (0.58%) <=45 dəq olub `Delayed` yazılıb; 3 487-si (6.97%) `Cancelled`-dır.
- **Gecikmə amilləri (>45 dəq):** Əsas faktor məsafədir (`0–6 km` ~4–5%, `6–10 km` 24.64%, `10+ km` **83.26%**). `19:00–21:00` pikində say artır (20:00-da 1 009 gecikmə). Həftə günü (18.50%–19.55%), şəhər (17.60%–19.42%), mətbəx (17.87%–21.21%) və `quantity` (18.47%–19.70%) kəskin dəyişmir.
- **Hər şəhərdə TOP-3 restoran (`DENSE_RANK()`, 35 sətir):** Liderlər ~67–74 sifariş aralığındadır (məsələn, Pune `REST175` — 74, Hyderabad `REST742` — 72, Kolkata `REST249` — 71); reytinqlər əsasən 3.81–4.37 arasındadır.

## 5. Yekun 
- **1 cümləlik yekun:** 2025–2026-cı illər üzrə aylıq Swiggy sifarişlərində gecikən sifarişlərin orta çatdırılma müddəti normal çatdırılmalardan təxminən 24–26 dəqiqə çoxdur; ona görə əsas hədəf sifariş sayını artırmaqdan çox, gecikmə ocaqlarını azaltmaq olmalıdır.
- **50 000 → 46 513:** Təmizlik, filtrasiya və status/key uyğunlaşdırmasından sonra analizə hazır qalan həcm budur.
- **`Cancelled` niyə kənarda qaldı:** Ləğv olunmuş sifarişin vaxtı real çatdırılma performansını göstərmir, ortalamanı aşağı çəkir.
- **`restaurant_name` / ID uyğunsuzluğu:** 78 ad 900 ID ilə kəsişir; 3NF-də `DISTINCT ON` ilə sabitləşdirilib.
