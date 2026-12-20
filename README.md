# wedding-template

Thiệp cưới web (Như Ngọc & Huỳnh Đức). Trang tĩnh: `index.html` + `img/`. Xem dạng cuộn dọc, có sổ lưu bút gửi lời chúc.

## Bật lưu lời chúc bằng Supabase
1. Tạo project tại supabase.com, vào **SQL Editor**, chạy nội dung `supabase.sql`.
2. Vào **Project Settings > API**, lấy `Project URL` và `anon public key`.
3. Điền vào `config.js` (dùng chung cho `index.html` và `admin.html`):
   ```js
   var WISH_CFG={url:"https://xxxx.supabase.co",key:"<anon key>",table:"wishes"};
   ```
   (anon key được phép public vì quyền đã bị giới hạn bởi RLS: chỉ xem + thêm.)

## Chặn nội dung không phù hợp
- Trình duyệt chặn: từ tục (có dấu/không dấu, viết tắt như dm, vcl…), link, số điện thoại, spam lặp ký tự.
- Server (trigger trong `supabase.sql`) kiểm tra lại các quy tắc trên nên không thể lách bằng cách sửa JS.
- Ẩn thủ công: vào Table Editor, đặt cột `hidden = true` cho lời chúc cần ẩn. Danh sách từ cấm sửa ở `BAD_D`/`BAD_N` trong `index.html` và `bad_d`/`bad_n` trong `supabase.sql`.

Khi chưa điền cấu hình, lời chúc chỉ lưu tạm trên trình duyệt (để xem thử). Muốn xoá lời chúc không phù hợp: vào Table Editor của Supabase.

## Nhạc nền & trang admin
- Trang quản trị: `/admin.html` (không được index). Bật/tắt đĩa nhạc, nhập tên bài, dán link mp3 hoặc tải file lên (tối đa 10MB), chọn tự phát và âm lượng.
- Ở thiệp, khách thấy đĩa nhạc nhỏ xoay khi phát: chạm để bật/tắt, kéo để di chuyển khắp màn hình (vị trí được nhớ). Nhạc tự phát ở lần chạm đầu tiên vì trình duyệt không cho phát khi chưa có thao tác.
- Tạo tài khoản admin: Supabase Dashboard > Authentication > Users > Add user (email + mật khẩu), rồi đăng nhập ở `/admin.html`. Quyền ghi cài đặt và kho nhạc chỉ dành cho tài khoản đã đăng nhập (đã khai báo trong `supabase.sql`; nên tắt "Allow new users to sign up" ở Authentication > Providers > Email để không ai tự đăng ký).
- Tab **Lời chúc** trong admin: xem tất cả lời chúc (kể cả đã ẩn), lọc Tất cả / Đang hiện / Đã ẩn, bấm **Ẩn** (hiện lại được) hoặc **Xoá** vĩnh viễn. Cần chạy lại `supabase.sql` để admin có quyền này.
- Chưa cấu hình `config.js`: admin chạy chế độ thử, lưu trên trình duyệt này, chỉ dùng được link nhạc.
