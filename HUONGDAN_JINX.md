# Hướng dẫn sử dụng Script Jinx

## Giới thiệu
Script tự động chơi cho tướng Jinx trong League of Legends, được xây dựng bằng LegendsEN SDK.

## Cài đặt

1. Đảm bảo bạn đã cài đặt LegendsEN SDK
2. Sao chép file `Jinx.lua` vào thư mục scripts của SDK
3. Load script trong game

## Tính năng chính

### Kỹ năng tự động

- **Q (Switcheroo!)**: Tự động chuyển đổi vũ khí
  - Chuyển sang rocket khi kẻ địch ở xa
  - Chuyển sang minigun khi kẻ địch ở gần
  
- **W (Zap!)**: Bắn skillshot có dự đoán đường đi
  - Tự động nhắm vào mục tiêu
  - Tính toán va chạm
  
- **E (Flame Chompers!)**: Đặt bẫy tự động
  - Đặt bẫy trên đường đi của kẻ địch
  - Tự động dùng khi kẻ địch lao vào
  
- **R (Super Mega Death Rocket!)**: Tự động hạ gục
  - Tự động bắn R để hạ gục kẻ địch ở xa
  - Có thể cấu hình khoảng cách

### Chế độ chơi

- **Combo**: Dùng tất cả kỹ năng để tiêu diệt mục tiêu
- **Harass**: Chọc ngoáy đối thủ và tiết kiệm mana
- **Lane Clear**: Clear wave với Q rocket

## Cấu hình Menu

### Combo Settings (Cài đặt Combo)
- Bật/tắt từng kỹ năng
- Cấu hình khoảng cách cho R
- Chỉ dùng R khi có thể hạ gục

### Harass Settings (Cài đặt Harass)
- Cấu hình % mana tối thiểu
- Bật/tắt W để poke

### Lane Clear Settings (Cài đặt Clear Wave)
- Số minion tối thiểu để dùng Q rocket
- % mana tối thiểu

### Drawing Settings (Cài đặt Hiển thị)
- Hiển thị tầm đánh của W, E, R
- Hiển thị sát thương combo trên thanh máu địch
- Tùy chỉnh màu sắc

### Misc Settings (Cài đặt Khác)
- Tự động chuyển Q
- Tự động E khi địch lao vào
- Tự động R để cướp mạng

## Lời khuyên

1. **Quản lý Mana**: Điều chỉnh % mana trong menu phù hợp với lối chơi của bạn

2. **Khoảng cách R**: Đặt khoảng cách min/max cho R để tránh lãng phí

3. **E on CC**: Bật "E only on CC" trong teamfight để đảm bảo trúng

4. **Combo Damage**: Sử dụng chỉ báo sát thương để biết khi nào có thể all-in

## Thông tin kỹ năng

- **Q**: Chuyển đổi vũ khí, cooldown 0.9s
- **W**: Tầm 1500, Rộng 120, Tốc độ 3300
- **E**: Tầm 925, Thời gian kích hoạt 0.75s
- **R**: Tầm toàn bản đồ, Sát thương dựa trên khoảng cách và máu còn lại

## Khắc phục sự cố

### Script không load
- Kiểm tra bạn đang chơi Jinx
- Kiểm tra SDK đã được cài đặt đúng

### Kỹ năng không cast
- Kiểm tra đã bật kỹ năng trong menu
- Kiểm tra cài đặt mana không quá cao
- Đảm bảo Orbwalker đang ở chế độ đúng

## Tham khảo

- SDK Documentation: https://docs.legendsen.se/developers/getting-started
- File README_JINX.md để biết thêm chi tiết

## Lưu ý

Script này chỉ dành cho mục đích học tập. Sử dụng theo trách nhiệm của bạn.
