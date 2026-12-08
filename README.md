# wedding-template

Thiệp cưới web (Như Ngọc & Huỳnh Đức). Trang tĩnh: `index.html` + `img/`. Xem dạng cuộn dọc, có sổ lưu bút gửi lời chúc.

## Bật lưu lời chúc bằng Supabase
1. Tạo project tại supabase.com, vào **SQL Editor**, chạy nội dung `supabase.sql`.
2. Vào **Project Settings > API**, lấy `Project URL` và `anon public key`.
3. Điền vào `WISH_CFG` ở đầu thẻ `<script>` trong `index.html`:
   ```js
   var WISH_CFG={url:"https://xxxx.supabase.co",key:"<anon key>",table:"wishes"};
   ```
   (anon key được phép public vì quyền đã bị giới hạn bởi RLS: chỉ xem + thêm.)

Khi chưa điền cấu hình, lời chúc chỉ lưu tạm trên trình duyệt (để xem thử). Muốn xoá lời chúc không phù hợp: vào Table Editor của Supabase.
