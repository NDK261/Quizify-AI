# 🎓 PTIT Quizify AI - Nền tảng Ôn luyện Thông minh Cá nhân hóa

**PTIT Quizify AI** là một hệ thống quản lý học tập và ôn luyện trắc nghiệm đột phá, ứng dụng sức mạnh của Trí tuệ nhân tạo (AI) để hỗ trợ Giảng viên tạo câu hỏi từ tài liệu và giúp Sinh viên lấp đầy lỗ hổng kiến thức một cách cá nhân hóa.

---

## 🚀 Tính năng đã hoàn thiện

### 👨‍🎓 Phân hệ Sinh viên (Student)
- **Dashboard High-fidelity**: Thiết kế theo phong cách hiện đại với Banner đỏ PTIT, hệ thống thẻ thông số (Chuỗi ngày, Điểm, Thời gian học).
- **Ôn luyện tập trung (Focus Mode)**: Giao diện làm bài chuyên nghiệp với đồng hồ đếm ngược và bảng điều hướng câu hỏi tối giản.
- **Giải thích AI (AI Explanation)**: Mỗi câu hỏi sau khi làm xong đều có phần giải thích chuyên sâu từ AI, giúp sinh viên hiểu bản chất vấn đề.
- **Thống kê tiến độ (Progress Analytics)**: Sử dụng biểu đồ SVG tùy chỉnh để theo dõi điểm số và mức độ hoàn thành theo thời gian.

### 👨‍🏫 Phân hệ Giảng viên (Teacher)
- **Trình tạo câu hỏi AI (AI Generator)**: Quy trình 4 bước từ tải tài liệu đến kiểm duyệt.
- **Duyệt câu hỏi thông minh**: Tích hợp trình chỉnh sửa và duyệt câu hỏi ngay tại chỗ trước khi lưu vào ngân hàng.
- **Trích dẫn nguồn (Source Citation)**: Tự động đánh dấu vị trí (Trang, Chương) trong tài liệu gốc mà AI đã dùng để tạo câu hỏi.
- **Bản đồ tri thức lớp học**: Thống kê những chủ đề sinh viên hay làm sai nhất để giảng viên có kế hoạch dạy bù.
- **Quản lý tài liệu (Resource Hub)**: Nơi lưu trữ và theo dõi hiệu suất khai thác các file PDF/Slide.

### 🛡️ Phân hệ Quản trị (Admin)
- **Quản lý Lớp học & Môn học**: Khởi tạo cấu trúc dữ liệu đào tạo.
- **Quản lý Người dùng (RBAC)**: Phân quyền chi tiết cho Giảng viên và Sinh viên.
- **Hệ thống xác thực (Authentication)**: Tích hợp Supabase Auth với cơ chế bảo mật Middleware chặt chẽ.

---

## 🛠️ Công nghệ sử dụng
- **Frontend**: Next.js 15 (App Router), TypeScript, Tailwind CSS.
- **Backend**: Supabase (Auth, Database, Storage).
- **UI/UX**: Scholarly Atelier Design System (Red-dominant, High-contrast, Italic Typography).
- **AI Integration**: Hệ thống giả lập xử lý ngôn ngữ tự nhiên (Sẵn sàng kết nối Gemini/GPT API).

---

## 🏗️ Cấu trúc Phân quyền (RBAC)
Dự án sử dụng cơ chế bảo mật 2 lớp:
1. **Next.js Middleware**: Kiểm tra Role và Session trước khi Render trang.
2. **Supabase RLS (Row Level Security)**: Bảo vệ dữ liệu trực tiếp từ tầng Database.

**Các tài khoản Demo:**
- **Admin**: `admin_root` / `123456`
- **Giáo viên**: `gv_nguyenvana` / `123456`
- **Sinh viên**: `B21DCCN001` / `123456`

---

## 📝 Những mục tiêu tiếp theo (Future Works)
- [ ] **Tích hợp API AI thật**: Kết nối với Gemini API để xử lý file PDF/Word thực tế.
- [ ] **Tính năng Đấu trường (Arena)**: Cho phép sinh viên thi đấu trắc nghiệm thời gian thực.
- [ ] **Ứng dụng Mobile**: Phát triển phiên bản mobile app cho việc ôn luyện mọi lúc mọi nơi.
- [ ] **Thông báo đẩy (Push Notifications)**: Nhắc nhở sinh viên ôn luyện khi bỏ lỡ chuỗi ngày học tập.

---

## ⚙️ Hướng dẫn cài đặt nhanh
1. `npm install`
2. Cấu hình file `.env.local` với thông tin Supabase của bạn.
3. Chạy lệnh `npm run dev`.
4. Chạy file `quizify_minimal_supabase.sql` trong Supabase SQL Editor.

---
*Phát triển bởi Đội ngũ Quizify AI - 2026*
