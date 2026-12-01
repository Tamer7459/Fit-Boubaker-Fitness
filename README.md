# 🏋️ Fit-Boubaker Fitness

Gym & fitness club management app (Android) built with **Flutter**, featuring Arabic-French-English UI and a professional light glassmorphism design with mint/teal and coral accents.

> **Latest release:** **v1.0.6** — Monthly/daily revenue now counts payments from active members only. Settings avatar uses the Google/Firebase account photo.

---

## 📲 Download APK

[![Download APK](https://img.shields.io/badge/Download-APK-00C896?style=for-the-badge&logo=googleplay)](https://github.com/Tamer7459/Fit-Boubaker-Fitness/releases/download/v1.0.6/Fit-Boubaker.Fitness.apk)

**Direct download link:**
```
https://github.com/Tamer7459/Fit-Boubaker-Fitness/releases/download/v1.0.6/Fit-Boubaker.Fitness.apk
```

> ⚠️ When opening the `.apk` on your phone: enable **Settings → Apps → Install unknown apps → Allow from this source** (required by Google for security).

---

## ✨ Features

### 📊 Dashboard
- Large monthly revenue card with progress ring and revenue bar chart.
- 4 statistic cards: active members, expiring soon, expired, check-ins today.
- Lists of members expiring soon, late payers, birthdays, and today's attendees.

### 👥 Members Management
- Search + filters (active, expiring, expired…).
- Add / edit / delete members.
- Swipe right = record payment, swipe left = renew.
- Member details: call / WhatsApp / attendance / weight / subscription cycle + attendance history.

### 📅 Sessions & Attendance
- Session schedule (Sun / Tue / Thu) — first session 7–8 PM, second 8–9 PM.
- Custom `WesternCalendar` with session day highlighting.
- "Active session" screen with attendance buttons per group.

### 💰 Revenue
- Monthly revenue card + today's revenue + column chart + recent payments list.

### 🔔 Alerts
- Quick summary (expiring soon, expired, late payers, checked-in today).
- Logically grouped sections.

### 🎨 Design (current version)
- **Light mode:** soft mint/teal background + large rounded white cards, soft shadows, glassmorphism.
- **Dark mode:** deep midnight navy + violet/blue + sky & coral accents.
- Floating glass bottom navigation with active gradient button.
- `GlassCard` with 26px rounded corners.

### 🔐 Security & Data
- **Supabase** (PostgreSQL) with RLS policies — single source of truth for data.
- **Firebase Auth** (email/password + Google) + Supabase Third-Party Auth (Firebase ID Token).
- **SQLite** local cache (sqflite) + write queue + automatic sync (last-write-wins).
- Biometric / PIN app lock (optional).
- FCM push notifications (Firebase) or Supabase Edge Function.

---

## 🛠 Technologies

- **Flutter 3.47+ / Dart 3.13+**
- **Supabase** (Postgres + Auth + Edge Functions + Storage)
- **Firebase** (Auth + Cloud Messaging)
- **google_sign_in** (Google sign-in)
- **sqflite** (local cache)
- **flutter_local_notifications**, **workmanager**, **google_fonts**, custom press animations

---

## ⚙️ Setup (Development Environment)

### 1) Supabase
1. Create a project at [supabase.com](https://supabase.com).
2. Run the SQL files in order:
   - `supabase/schema.sql`
   - `supabase/seed.sql` (optional test data)
3. Register the admin user from **Authentication → Users**.
4. From **Project Settings → API**:
   - `SUPABASE_URL`
   - `SUPABASE_KEY` (publishable key — **do not use the secret key inside the app**).

### 2) Firebase
1. Create a Firebase project and add an Android app with package name `com.fitboubaker.gym`.
2. Take the keys from app settings: `apiKey`, `appId`, `messagingSenderId`, `projectId`.

### 3) Google Sign-In
1. Google Cloud Console → OAuth client ID (Android) with your signing certificate SHA-1.
2. Supabase → Authentication → Providers → Google: enter Client ID / Client Secret.

### 4) Build variables (Dart Define)
```bash
flutter build apk --release \
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co \
  --dart-define=SUPABASE_KEY=YOUR_KEY \
  --dart-define=FIREBASE_API_KEY=AIza... \
  --dart-define=FIREBASE_APP_ID=1:...:android:... \
  --dart-define=FIREBASE_MESSAGING_SENDER_ID=... \
  --dart-define=FIREBASE_PROJECT_ID=... \
  --dart-define=GOOGLE_SERVER_CLIENT_ID=...
```

---

## 📱 Install APK on Phone

1. Open the link above or download the file directly from the **Releases** page.
2. On the phone: **Settings → Apps → Install unknown apps → Flutter** (or browser).
3. Open the file and install.

---

## 🏗️ Build the App

```bash
flutter pub get
flutter analyze --no-pub
flutter build apk --release \
  --dart-define=SUPABASE_URL=... \
  --dart-define=SUPABASE_KEY=... \
  --dart-define=FIREBASE_API_KEY=... \
  --dart-define=FIREBASE_APP_ID=... \
  --dart-define=FIREBASE_MESSAGING_SENDER_ID=... \
  --dart-define=FIREBASE_PROJECT_ID=... \
  --dart-define=GOOGLE_SERVER_CLIENT_ID=...
```

Output: `build/app/outputs/flutter-apk/app-release.apk`

---

## 📁 Project Structure

```
lib/
├── core/
│   ├── config.dart            # Supabase / Firebase / Google keys
│   ├── data/                  # Repository, LocalDb, models
│   ├── l10n/                  # SettingsController
│   ├── services/              # Background, Push, Lock, widget
│   ├── theme/                 # Colors + Theme
│   └── utils/
├── features/
│   ├── auth/                  # Login + AuthController
│   ├── home/                  # Dashboard
│   ├── members/               # CRUD + detail + actions
│   ├── sessions/              # Schedule + attendance
│   ├── revenue/               # Payments + chart
│   ├── alerts/                # Notifications list
│   └── shell/                 # Bottom navigation + settings
└── widgets/                   # GlassCard, AppBackground, MemberAvatar…
```

---

## 📌 Notes

- Light mode is default; dark mode is available in settings.
- Numbers and dates use Western numerals with Arabic month names.
- Data stays local + cloud with automatic synchronization.
- Production release keystore required before publishing to Google Play.

---

**Fit-Boubaker Fitness — Professional gym club management.** 💪

---

# 🏋️ تطبيق فِت بوبكر فيتنس

تطبيق إدارة النوادي الرياضية (أندرويد) مكتوب بلغة **Flutter**، مع واجهة عربية-فرنسية-إنجليزية، وتصميم احترافي فاتح (Glassmorphism) بلمسات نعناعية وفيروزية ومرجانية.

> **آخر إصدار:** **v1.0.6** — الإيراد الشهري واليومي يُحسب فقط من أعضاء सकينين حالياً. صورة الحساب في الإعدادات أصبحت صورة الإيميل (من Google/Firebase).

---

## 📲 تحميل النسخة

[![تحميل الـ APK](https://img.shields.io/badge/Download-APK-00C896?style=for-the-badge&logo=googleplay)](https://github.com/Tamer7459/Fit-Boubaker-Fitness/releases/download/v1.0.6/Fit-Boubaker.Fitness.apk)

**رابط التحميل المباشر:**
```
https://github.com/Tamer7459/Fit-Boubaker-Fitness/releases/download/v1.0.6/Fit-Boubaker.Fitness.apk
```

> ⚠️ عند opening ملف `.apk` على الهاتف: **الإعدادات → التطبيقات → تثبيت التطبيقات غير المعروفة → السماح من هذا المصدر** (مطلوب لأمان Google).

---

## ✨ المميزات

### 📊 لوحة التحكم
- بطاقة إيراد الشهرية الكبيرة مع دائرة تقدم ورسم بياني للإيرادات.
- 4 بطاقات إحصائية: الأعضاء النشطون، قريبون من الانتهاء، المنتهون، حضور اليوم.
- قوائم الأعضاء القريبين من الانتهاء + المتأخرون في الدفع + أعياد الميلاد + الحاضرون اليوم.

### 👥 إدارة الأعضاء
- بحث + فلاتر (النشطون، القريبون، المنتهون…).
- إضافة / تعديل / حذف الأعضاء.
- سحب يمين = تسجيل دفعة، سحب يسار = تجديد.
- صفحة التفاصيل: اتصال / واتساب / حضور / وزن / دورة الاشتراك + سجل الحضور.

### 📅 الحصص والحضور
- جدول الجلسات (الأحد / الثلاثاء / الخميس) — الجلسة الأولى 7–8 مساءً والثانية 8–9 مساءً.
- تقويم مخصص (WesternCalendar) مع تحديد أيام الجلسة.
- شاشة "الجلسة جارية" مع أزرار الحضور لكل فئة.

### 💰 الإيرادات
- بطاقة إيراد الشهر + إيراد اليوم + مخطط أعمدة + سجل الدفعات الأخيرة.

### 🔔 التنبيهات
- ملخص سريع (قريب من الانتهاء، منتهي، متأخر، حاضر اليوم).
- أقسام مجمعة بشكل منطقي.

### 🎨 التصميم (الإصدار الحالي)
- **الوضع الفاتح:** خلفية mint/نعناعية ناعمة + بطاقات بيضاء كبيرة مستديرة، ظلال ناعمة، زجاجية.
- **الوضع الداكن:** كحلي ليلي عميق + بنفسجي/أزرق + لمسات سماوية ومرجانية.
- شريط تنقل عائم زجاجي مع زر نشط متدرج.
- بطاقات GlassCard بزوايا 26px.

### 🔐 الأمان والبيانات
- **Supabase** (PostgreSQL) بصلاحيات RLS — مصدر وحيد للبيانات.
- **Firebase Auth** (بريد/كلمة مرور + Google) + مصادقة Supabase عبر طرف ثالث (Firebase ID Token).
- **SQLite** محلي (sqflite) ككاش + طابور كتابة + مزامنة تلقائية (آخر كتابة تنتصر).
- قفل التطبيق بالبصمة/PIN (اختياري).
- إشعارات FCM (Firebase) أو دالة Supabase Edge.

---

## 🛠 التقنيات

- **Flutter 3.47+ / Dart 3.13+**
- **Supabase** (Postgres + Auth + Edge Functions + Storage)
- **Firebase** (Auth + Cloud Messaging)
- **google_sign_in** (تسجيل الدخول بجوجل)
- **sqflite** (كاش محلي)
- **flutter_local_notifications**, **workmanager**, **google_fonts**, إضافات ضغط مخصصة

---

## ⚙️ الإعدادات المطلوبة (بيئة التطوير)

### 1) Supabase
1. أنشئ مشروعاً على [supabase.com](https://supabase.com).
2. شغّل الملفات SQL بالترتيب:
   - `supabase/schema.sql`
   - `supabase/seed.sql` (بيانات تجريبية اختيارية)
3. سجّل المستخدم (أدمن) من **Authentication → Users**.
4. من **Project Settings → API**:
   - `SUPABASE_URL`
   - `SUPABASE_KEY` (مفتاح عام قابل للنشر — لا تستخدم المفتاح السري داخل التطبيق).

### 2) Firebase
1. أنشئ مشروع Firebase وأضف تطبيق أندرويد باسم الحزمة `com.fitboubaker.gym`.
2. خذ المفاتيح من إعدادات التطبيق.

### 3) تسجيل الدخول بجوجل
1. Google Cloud Console → OAuth client ID (أندرويد) ببصمة SHA-1 لمفتاح التوقيع.
2. Supabase → Authentication → Providers → Google: ضع Client ID / Client Secret.

### 4) متغيرات البناء (Dart Define)
```bash
flutter build apk --release \
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co \
  --dart-define=SUPABASE_KEY=YOUR_KEY \
  --dart-define=FIREBASE_API_KEY=AIza... \
  --dart-define=FIREBASE_APP_ID=1:...:android:... \
  --dart-define=FIREBASE_MESSAGING_SENDER_ID=... \
  --dart-define=FIREBASE_PROJECT_ID=... \
  --dart-define=GOOGLE_SERVER_CLIENT_ID=...
```

---

## 📱 تثبيت الـ APK على الهاتف

1. افتح الرابط أعلاه أو حمّل الملف مباشرة من صفحة **Releases**.
2. على الهاتف: **الإعدادات → التطبيقات → تثبيت التطبيقات غير المعروفة → فلاتر** (أو المتصفح).
3. افتح الملف وثبّت.

---

## 🏗️ بناء التطبيق

```bash
flutter pub get
flutter analyze --no-pub
flutter build apk --release \
  --dart-define=SUPABASE_URL=... \
  --dart-define=SUPABASE_KEY=... \
  --dart-define=FIREBASE_API_KEY=... \
  --dart-define=FIREBASE_APP_ID=... \
  --dart-define=FIREBASE_MESSAGING_SENDER_ID=... \
  --dart-define=FIREBASE_PROJECT_ID=... \
  --dart-define=GOOGLE_SERVER_CLIENT_ID=...
```

المخرجات: `build/app/outputs/flutter-apk/app-release.apk`

---

## 📁 هيكل المشروع

```
lib/
├── core/
│   ├── config.dart            # مفاتيح Supabase / Firebase / Google
│   ├── data/                  # المستودع، قاعدة البيانات المحلية، الموديلات
│   ├── l10n/                  # SettingsController
│   ├── services/              # الخلفية، الإشعارات، القفل، الويدجت
│   ├── theme/                 # الألوان + الثيم
│   └── utils/
├── features/
│   ├── auth/                  # تسجيل الدخول + AuthController
│   ├── home/                  # لوحة التحكم
│   ├── members/               # CRUD + التفاصيل + الإجراءات
│   ├── sessions/              # الجدول + الحضور
│   ├── revenue/               # المدفوعات + الرسم البياني
│   ├── alerts/                # قائمة التنبيهات
│   └── shell/                 # شريط التنقل السفلي + الإعدادات
└── widgets/                   # GlassCard, AppBackground, MemberAvatar…
```

---

## 📌 ملاحظات

- الوضع الفاتح هو الافتراضي، والوضع الداكن متاح من الإعدادات.
- الأرقام والتواريخ تُعرض بأرقام لاتينية (Western numerals) مع أسماء الأشهر بالعربية.
- البيانات تبقى محلية + سحابية مع مزامنة تلقائية.
- توقيع الإصدار الإنتاجي (Release keystore) مطلوب قبل النشر على Google Play.

---

**تطبيق فِت بوبكر فيتنس — إدارة النوادي الرياضية بلمسة احترافية.** 💪
