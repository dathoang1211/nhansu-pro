-- ============================================================
-- NHANSU PRO - DATABASE SCHEMA
-- Chạy file này trong Supabase SQL Editor
-- Thứ tự: chạy từ trên xuống dưới
-- ============================================================

-- Bật UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ============================================================
-- 1. DANH MỤC DÙNG CHUNG
-- ============================================================

-- Phòng ban
CREATE TABLE phongban (
  id          UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  ma          VARCHAR(20) UNIQUE NOT NULL,
  ten         VARCHAR(100) NOT NULL,
  mo_ta       TEXT,
  trang_thai  VARCHAR(20) DEFAULT 'active' CHECK (trang_thai IN ('active','inactive')),
  created_at  TIMESTAMPTZ DEFAULT NOW()
);

-- Chức vụ
CREATE TABLE chucvu (
  id          UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  ma          VARCHAR(20) UNIQUE NOT NULL,
  ten         VARCHAR(100) NOT NULL,
  mo_ta       TEXT,
  trang_thai  VARCHAR(20) DEFAULT 'active' CHECK (trang_thai IN ('active','inactive')),
  created_at  TIMESTAMPTZ DEFAULT NOW()
);

-- Loại ca làm việc
CREATE TABLE loaica (
  id            UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  ma            VARCHAR(20) UNIQUE NOT NULL,
  ten           VARCHAR(100) NOT NULL,
  gio_bat_dau   TIME NOT NULL,
  gio_ket_thuc  TIME NOT NULL,
  so_gio        DECIMAL(4,2),
  mau_sac       VARCHAR(20) DEFAULT '#3b82f6',
  trang_thai    VARCHAR(20) DEFAULT 'active' CHECK (trang_thai IN ('active','inactive')),
  created_at    TIMESTAMPTZ DEFAULT NOW()
);

-- Loại nghỉ phép
CREATE TABLE loainghi (
  id              UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  ma              VARCHAR(20) UNIQUE NOT NULL,
  ten             VARCHAR(100) NOT NULL,
  so_ngay_toi_da  INT DEFAULT 12,
  co_luong        BOOLEAN DEFAULT TRUE,
  mo_ta           TEXT,
  trang_thai      VARCHAR(20) DEFAULT 'active' CHECK (trang_thai IN ('active','inactive')),
  created_at      TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================
-- 2. NHÂN VIÊN
-- ============================================================

CREATE TABLE nhanvien (
  id              UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  user_id         UUID REFERENCES auth.users(id) ON DELETE SET NULL,
  ma_nv           VARCHAR(20) UNIQUE NOT NULL,
  ho_ten          VARCHAR(100) NOT NULL,
  email           VARCHAR(150) UNIQUE NOT NULL,
  so_dien_thoai   VARCHAR(20),
  ngay_sinh       DATE,
  gioi_tinh       VARCHAR(10) CHECK (gioi_tinh IN ('nam','nu','khac')),
  dia_chi         TEXT,
  anh_dai_dien    TEXT,
  phongban_id     UUID REFERENCES phongban(id),
  chucvu_id       UUID REFERENCES chucvu(id),
  ngay_vao_lam    DATE,
  ngay_nghi_viec  DATE,
  vai_tro         VARCHAR(20) DEFAULT 'staff' CHECK (vai_tro IN ('admin','manager','staff')),
  trang_thai      VARCHAR(20) DEFAULT 'active' CHECK (trang_thai IN ('active','inactive','nghi_viec')),
  ghi_chu         TEXT,
  created_at      TIMESTAMPTZ DEFAULT NOW(),
  updated_at      TIMESTAMPTZ DEFAULT NOW()
);

-- Số ngày phép còn lại theo năm
CREATE TABLE phepnam (
  id              UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  nhanvien_id     UUID REFERENCES nhanvien(id) ON DELETE CASCADE,
  loainghi_id     UUID REFERENCES loainghi(id),
  nam             INT NOT NULL,
  so_ngay_duoc    DECIMAL(5,1) DEFAULT 12,
  so_ngay_da_dung DECIMAL(5,1) DEFAULT 0,
  so_ngay_con_lai DECIMAL(5,1) GENERATED ALWAYS AS (so_ngay_duoc - so_ngay_da_dung) STORED,
  created_at      TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(nhanvien_id, loainghi_id, nam)
);

-- ============================================================
-- 3. LỊCH LÀM VIỆC
-- ============================================================

CREATE TABLE lichlamviec (
  id           UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  nhanvien_id  UUID REFERENCES nhanvien(id) ON DELETE CASCADE,
  loaica_id    UUID REFERENCES loaica(id),
  ngay         DATE NOT NULL,
  ghi_chu      TEXT,
  created_by   UUID REFERENCES nhanvien(id),
  created_at   TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(nhanvien_id, ngay)
);

-- ============================================================
-- 4. CHẤM CÔNG
-- ============================================================

CREATE TABLE chamcong (
  id              UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  nhanvien_id     UUID REFERENCES nhanvien(id) ON DELETE CASCADE,
  ngay            DATE NOT NULL,
  gio_vao         TIMESTAMPTZ,
  gio_ra          TIMESTAMPTZ,
  gio_lam_thuc    DECIMAL(5,2),
  di_tre_phut     INT DEFAULT 0,
  ve_som_phut     INT DEFAULT 0,
  trang_thai      VARCHAR(30) DEFAULT 'chua_cham'
                  CHECK (trang_thai IN ('chua_cham','da_vao','da_ra','vang_mat','nghi_phep')),
  ghi_chu         TEXT,
  created_at      TIMESTAMPTZ DEFAULT NOW(),
  updated_at      TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(nhanvien_id, ngay)
);

-- ============================================================
-- 5. ĐƠN NGHỈ PHÉP / OT
-- ============================================================

CREATE TABLE donnghi (
  id              UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  nhanvien_id     UUID REFERENCES nhanvien(id) ON DELETE CASCADE,
  loainghi_id     UUID REFERENCES loainghi(id),
  loai            VARCHAR(20) DEFAULT 'nghi_phep' CHECK (loai IN ('nghi_phep','ot','nghi_bu','nghi_khong_luong')),
  tu_ngay         DATE NOT NULL,
  den_ngay        DATE NOT NULL,
  so_ngay         DECIMAL(5,1),
  ly_do           TEXT,
  trang_thai      VARCHAR(20) DEFAULT 'cho_duyet'
                  CHECK (trang_thai IN ('cho_duyet','da_duyet','tu_choi','huy')),
  nguoi_duyet_id  UUID REFERENCES nhanvien(id),
  ngay_duyet      TIMESTAMPTZ,
  ghi_chu_duyet   TEXT,
  -- OT fields
  gio_bat_dau_ot  TIME,
  gio_ket_thuc_ot TIME,
  so_gio_ot       DECIMAL(4,2),
  created_at      TIMESTAMPTZ DEFAULT NOW(),
  updated_at      TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================
-- 6. SỔ MƯỢN THUỐC
-- ============================================================

-- Danh mục thuốc
CREATE TABLE thuoc (
  id          UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  ma          VARCHAR(30) UNIQUE NOT NULL,
  ten         VARCHAR(150) NOT NULL,
  don_vi      VARCHAR(30),
  so_luong    INT DEFAULT 0,
  nguong_canh_bao INT DEFAULT 5,
  mo_ta       TEXT,
  trang_thai  VARCHAR(20) DEFAULT 'active' CHECK (trang_thai IN ('active','inactive')),
  created_at  TIMESTAMPTZ DEFAULT NOW(),
  updated_at  TIMESTAMPTZ DEFAULT NOW()
);

-- Lịch sử mượn / trả thuốc
CREATE TABLE muonthuoc (
  id              UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  nhanvien_id     UUID REFERENCES nhanvien(id) ON DELETE CASCADE,
  thuoc_id        UUID REFERENCES thuoc(id),
  so_luong        INT NOT NULL CHECK (so_luong > 0),
  loai            VARCHAR(10) DEFAULT 'muon' CHECK (loai IN ('muon','tra','cap')),
  ngay_muon       DATE DEFAULT CURRENT_DATE,
  ngay_tra        DATE,
  da_tra          BOOLEAN DEFAULT FALSE,
  ghi_chu         TEXT,
  nguoi_cap_id    UUID REFERENCES nhanvien(id),
  created_at      TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================
-- 7. DỮ LIỆU MẪU (Seed data)
-- ============================================================

-- Phòng ban mẫu
INSERT INTO phongban (ma, ten) VALUES
  ('PB001', 'Ban Giám Đốc'),
  ('PB002', 'Phòng Nhân Sự'),
  ('PB003', 'Phòng Kế Toán'),
  ('PB004', 'Phòng Kinh Doanh'),
  ('PB005', 'Phòng Kỹ Thuật');

-- Chức vụ mẫu
INSERT INTO chucvu (ma, ten) VALUES
  ('CV001', 'Giám Đốc'),
  ('CV002', 'Trưởng Phòng'),
  ('CV003', 'Phó Phòng'),
  ('CV004', 'Nhân Viên'),
  ('CV005', 'Thực Tập Sinh');

-- Loại ca làm việc mẫu
INSERT INTO loaica (ma, ten, gio_bat_dau, gio_ket_thuc, so_gio, mau_sac) VALUES
  ('CA001', 'Ca Hành Chính', '08:00', '17:00', 8, '#3b82f6'),
  ('CA002', 'Ca Sáng',       '06:00', '14:00', 8, '#10b981'),
  ('CA003', 'Ca Chiều',      '14:00', '22:00', 8, '#f59e0b'),
  ('CA004', 'Ca Đêm',        '22:00', '06:00', 8, '#8b5cf6');

-- Loại nghỉ phép mẫu
INSERT INTO loainghi (ma, ten, so_ngay_toi_da, co_luong) VALUES
  ('NP001', 'Nghỉ Phép Năm',     12, TRUE),
  ('NP002', 'Nghỉ Ốm',           30, TRUE),
  ('NP003', 'Nghỉ Thai Sản',    180, TRUE),
  ('NP004', 'Nghỉ Không Lương',  30, FALSE),
  ('NP005', 'Nghỉ Bù',           12, TRUE);

-- Thuốc mẫu
INSERT INTO thuoc (ma, ten, don_vi, so_luong, nguong_canh_bao) VALUES
  ('T001', 'Paracetamol 500mg',    'Viên', 100, 20),
  ('T002', 'Ibuprofen 400mg',      'Viên', 50,  10),
  ('T003', 'Vitamin C 1000mg',     'Viên', 200, 30),
  ('T004', 'Băng dán vết thương',  'Cái',  50,  10),
  ('T005', 'Dầu gió',              'Chai', 10,  3);

-- ============================================================
-- 8. ROW LEVEL SECURITY (RLS)
-- ============================================================

ALTER TABLE phongban    ENABLE ROW LEVEL SECURITY;
ALTER TABLE chucvu      ENABLE ROW LEVEL SECURITY;
ALTER TABLE loaica      ENABLE ROW LEVEL SECURITY;
ALTER TABLE loainghi    ENABLE ROW LEVEL SECURITY;
ALTER TABLE nhanvien    ENABLE ROW LEVEL SECURITY;
ALTER TABLE phepnam     ENABLE ROW LEVEL SECURITY;
ALTER TABLE lichlamviec ENABLE ROW LEVEL SECURITY;
ALTER TABLE chamcong    ENABLE ROW LEVEL SECURITY;
ALTER TABLE donnghi     ENABLE ROW LEVEL SECURITY;
ALTER TABLE thuoc       ENABLE ROW LEVEL SECURITY;
ALTER TABLE muonthuoc   ENABLE ROW LEVEL SECURITY;

-- Policy: Nhân viên đã đăng nhập xem được danh mục chung
CREATE POLICY "Xem phongban" ON phongban FOR SELECT TO authenticated USING (TRUE);
CREATE POLICY "Xem chucvu"   ON chucvu   FOR SELECT TO authenticated USING (TRUE);
CREATE POLICY "Xem loaica"   ON loaica   FOR SELECT TO authenticated USING (TRUE);
CREATE POLICY "Xem loainghi" ON loainghi FOR SELECT TO authenticated USING (TRUE);
CREATE POLICY "Xem thuoc"    ON thuoc    FOR SELECT TO authenticated USING (TRUE);

-- Policy: Nhân viên xem thông tin của chính mình
CREATE POLICY "Xem nhanvien ca nhan" ON nhanvien FOR SELECT TO authenticated
  USING (auth.uid() = user_id);

-- Policy: Manager/Admin xem tất cả nhân viên
CREATE POLICY "Manager xem tat ca nhanvien" ON nhanvien FOR SELECT TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM nhanvien nv
      WHERE nv.user_id = auth.uid()
      AND nv.vai_tro IN ('admin','manager')
    )
  );

-- Policy: Nhân viên xem chấm công của mình
CREATE POLICY "Xem chamcong ca nhan" ON chamcong FOR SELECT TO authenticated
  USING (
    nhanvien_id IN (SELECT id FROM nhanvien WHERE user_id = auth.uid())
  );

-- Policy: Nhân viên tạo chấm công của mình
CREATE POLICY "Tao chamcong ca nhan" ON chamcong FOR INSERT TO authenticated
  WITH CHECK (
    nhanvien_id IN (SELECT id FROM nhanvien WHERE user_id = auth.uid())
  );

-- Policy: Nhân viên cập nhật chấm công của mình
CREATE POLICY "Cap nhat chamcong ca nhan" ON chamcong FOR UPDATE TO authenticated
  USING (
    nhanvien_id IN (SELECT id FROM nhanvien WHERE user_id = auth.uid())
  );

-- Policy: Nhân viên xem đơn của mình
CREATE POLICY "Xem don nghi ca nhan" ON donnghi FOR SELECT TO authenticated
  USING (
    nhanvien_id IN (SELECT id FROM nhanvien WHERE user_id = auth.uid())
  );

-- Policy: Nhân viên tạo đơn nghỉ của mình
CREATE POLICY "Tao don nghi" ON donnghi FOR INSERT TO authenticated
  WITH CHECK (
    nhanvien_id IN (SELECT id FROM nhanvien WHERE user_id = auth.uid())
  );

-- Policy: Manager xem tất cả đơn
CREATE POLICY "Manager xem tat ca don" ON donnghi FOR SELECT TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM nhanvien nv
      WHERE nv.user_id = auth.uid()
      AND nv.vai_tro IN ('admin','manager')
    )
  );

-- Policy: Nhân viên xem mượn thuốc của mình
CREATE POLICY "Xem muon thuoc ca nhan" ON muonthuoc FOR SELECT TO authenticated
  USING (
    nhanvien_id IN (SELECT id FROM nhanvien WHERE user_id = auth.uid())
  );

-- Policy: Nhân viên xem lịch của mình
CREATE POLICY "Xem lich lam viec" ON lichlamviec FOR SELECT TO authenticated
  USING (
    nhanvien_id IN (SELECT id FROM nhanvien WHERE user_id = auth.uid())
    OR EXISTS (
      SELECT 1 FROM nhanvien nv
      WHERE nv.user_id = auth.uid()
      AND nv.vai_tro IN ('admin','manager')
    )
  );

-- ============================================================
-- 9. FUNCTIONS TIỆN ÍCH
-- ============================================================

-- Tự cập nhật updated_at
CREATE OR REPLACE FUNCTION set_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_nhanvien_updated_at    BEFORE UPDATE ON nhanvien    FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TRIGGER trg_chamcong_updated_at    BEFORE UPDATE ON chamcong    FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TRIGGER trg_donnghi_updated_at     BEFORE UPDATE ON donnghi     FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TRIGGER trg_thuoc_updated_at       BEFORE UPDATE ON thuoc       FOR EACH ROW EXECUTE FUNCTION set_updated_at();
