# create-cv-from-jd

Repo này dùng để tùy biến CV theo Job Description (JD), tạo bản CV dạng HTML và xuất ra PDF.

## Mục tiêu

- Đọc dữ liệu CV nguồn từ thư mục `docs/` (`.md`)
- Tùy biến nội dung CV theo JD
- Xuất kết quả ra `docs/output/` dưới dạng:
  - `*.html`
  - `*.pdf`

## Cấu trúc dự án

```text
.
├── docs/
│   ├── Nguyen-Quoc-Luc-CV.en.md
│   ├── Nguyen-Quoc-Luc-CV.vi.md
│   ├── Nguyen-Quoc-Luc-CV.pdf
│   └── output/
│       ├── *.html
│       └── *.pdf
└── .cline/skills/cv-from-jd-html-pdf/
    ├── SKILL.md
    ├── templates/cv-template.html
    └── scripts/
        ├── install-html-to-pdf-deps.sh
        └── html-to-pdf.sh
```

## Yêu cầu môi trường

- Linux/macOS (khuyên dùng shell bash)
- `python3`
- Một trong các công cụ xuất PDF:
  - `chromium` / `google-chrome`
  - hoặc `wkhtmltopdf`

## Cách dùng nhanh

### 1) Chuẩn bị dữ liệu CV nguồn

- Đặt CV nguồn dạng Markdown vào `docs/`.
- Có thể dùng bản tiếng Anh (`*.en.md`) hoặc tiếng Việt (`*.vi.md`).

### 2) Tạo CV HTML theo JD

- Dựa trên workflow mô tả trong:
  - `.cline/skills/cv-from-jd-html-pdf/SKILL.md`
- Dùng template nền:
  - `.cline/skills/cv-from-jd-html-pdf/templates/cv-template.html`

### 3) Cài dependency để xuất PDF (nếu cần)

```bash
bash .cline/skills/cv-from-jd-html-pdf/scripts/install-html-to-pdf-deps.sh
```

### 4) Xuất HTML → PDF

```bash
bash .cline/skills/cv-from-jd-html-pdf/scripts/html-to-pdf.sh \
  "docs/output/<slug>.html" \
  "docs/output/<slug>.pdf"
```

Ví dụ:

```bash
bash .cline/skills/cv-from-jd-html-pdf/scripts/html-to-pdf.sh \
  "docs/output/nguyen-quoc-luc-backend-developer-cv.html" \
  "docs/output/nguyen-quoc-luc-backend-developer-cv.pdf"
```

## Quy ước đặt tên output

Khuyến nghị slug theo format:

```text
<candidate-name>-<target-role>-cv
```

Ví dụ:

- `nguyen-quoc-luc-backend-engineer-cv.html`
- `nguyen-quoc-luc-backend-engineer-cv.pdf`

## Lưu ý

- Không thêm thông tin kinh nghiệm/kỹ năng không có trong CV nguồn hoặc JD.
- Ưu tiên nội dung ngắn gọn, đúng trọng tâm JD.
- Tất cả file kết quả được lưu trong `docs/output/`.
