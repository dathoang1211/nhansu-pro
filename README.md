# NhânSự Pro — Hướng dẫn cài đặt

## Bước 1: Tạo project Supabase

1. Vào https://supabase.com → Đăng nhập → **New project**
2. Đặt tên project: `nhansu-pro`, chọn region: **Southeast Asia (Singapore)**
3. Đặt mật khẩu database (lưu lại), bấm **Create new project**
4. Chờ ~2 phút để khởi tạo xong

## Bước 2: Chạy Database Schema

1. Trong Supabase → vào **SQL Editor**
2. Bấm **New query**
3. Copy toàn bộ nội dung file `docs/database.sql`
4. Paste vào editor → bấm **Run** (hoặc Ctrl+Enter)
5. Thấy "Success" là xong

## Bước 3: Lấy API Keys

1. Supabase → **Settings** (góc trái dưới) → **API**
2. Copy 2 giá trị:
   - **Project URL** → dán vào `VITE_SUPABASE_URL`
   - **anon public** key → dán vào `VITE_SUPABASE_ANON_KEY`

## Bước 4: Cài đặt và chạy local

```bash
# Clone hoặc mở thư mục dự án
cd nhansu-pro/client

# Copy file env mẫu
cp .env.example .env

# Điền 2 giá trị Supabase vào file .env
# (mở bằng VS Code: code .env)

# Cài thư viện
npm install

# Chạy dev server
npm run dev
```

Mở trình duyệt: http://localhost:5173

## Bước 5: Tạo tài khoản Admin đầu tiên

1. Supabase → **Authentication** → **Users** → **Add user**
2. Nhập email + password cho admin
3. Sau đó vào **Table Editor** → bảng `nhanvien` → **Insert row**:
   - `user_id`: paste UUID của user vừa tạo
   - `ma_nv`: NV001
   - `ho_ten`: (tên của bạn)
   - `email`: (email vừa tạo)
   - `vai_tro`: admin
   - `trang_thai`: active

## Cấu trúc thư mục

```
nhansu-pro/
├── client/                  # React frontend
│   ├── src/
│   │   ├── components/
│   │   │   ├── common/      # Component dùng chung
│   │   │   └── layout/      # MainLayout, Sidebar
│   │   ├── pages/           # Các trang (mỗi module 1 folder)
│   │   ├── context/         # AuthContext
│   │   ├── hooks/           # Custom hooks
│   │   ├── utils/           # supabase.js, helpers
│   │   └── services/        # API calls
│   └── package.json
├── docs/
│   └── database.sql         # Schema toàn bộ hệ thống
└── .gitignore
```

## Deploy lên Vercel (miễn phí)

1. Push code lên GitHub
2. Vào https://vercel.com → **New Project** → chọn repo
3. **Root Directory**: `client`
4. Thêm Environment Variables (2 key Supabase)
5. Bấm **Deploy** → Done!
