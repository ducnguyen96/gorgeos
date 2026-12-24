# Công cụ và môi trường

Máy được quản lý bằng Nix (NixOS, nix-darwin hoặc nix-on-droid), cấu hình nằm trong repo gorgeos.

- Không cài công cụ kiểu imperative: không dùng `apt`, `sudo npm -g`, `pip install --user`, `nix-env -i`, `nix profile install`.
- Thiếu công cụ thì chạy tạm: `nix shell nixpkgs#<pkg> -c <lệnh>`.
- Chỉ biết tên lệnh, không biết tên package: `nix-locate --minimal --at-root --whole-name /bin/<lệnh>`. Rồi dùng `nix shell` như trên. `, <lệnh>` (comma) tiện khi gõ tay, nhưng báo lỗi trong shell không có TTY nếu nhiều package cùng có lệnh đó.
- Tìm theo từ khoá: `nix search nixpkgs <từ khoá>`.
- Dự án có `flake.nix` với devShell: chạy lệnh qua `nix develop -c <lệnh>`.
- Thư viện Python/JS: cài trong dự án bằng `uv`/`npm`, có lockfile.
- Công cụ mà dự án cần dùng lại: đề xuất thêm vào devShell, không tự sửa cấu hình hệ thống.
- Hỏi trước khi chạy flake ngoài nixpkgs (ví dụ `nix run github:...`).
