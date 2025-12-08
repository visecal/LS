# LS AIO (All-In-One) Script - Hướng dẫn Tiếng Việt

Script tự động chơi đa tướng cho League of Legends, được xây dựng bằng LegendsEN SDK.

## Tổng quan

LS AIO script là giải pháp all-in-one hỗ trợ nhiều tướng với các tính năng nâng cao:
- **Hỗ trợ nhiều tướng** với tự động phát hiện
- **Hệ thống dự đoán nâng cao** cho skillshot chính xác
- **Chế độ dự đoán tùy chỉnh** (Standard LS hoặc Advanced)
- **Menu cấu hình thông minh** cho từng tướng
- **Hệ thống thông báo load** hiển thị tướng được hỗ trợ

## Tướng được hỗ trợ

### Hiện tại hỗ trợ:
1. **Jinx** - ADC với quản lý tầm đánh và skillshot
2. **Ezreal** - ADC với skillshot và poke

Script tự động phát hiện tướng bạn đang chơi và load module phù hợp.

## Tính năng

### Hệ thống Dự đoán Nâng cao

Script bao gồm module dự đoán nâng cao mới (`AdvancedPrediction.lua`) cung cấp:

- **Dự đoán đường đi mục tiêu tăng cường** - Phân tích mẫu di chuyển của mục tiêu
- **Phân tích quỹ đạo đa điểm** - Xem xét nhiều waypoint
- **Phát hiện va chạm cải thiện** - Kiểm tra va chạm minion/tướng tốt hơn
- **Nhận dạng mẫu di chuyển** - Thích nghi với hành vi mục tiêu
- **Tính toán tỷ lệ trúng dựa trên độ chính xác** - Ước tính tỷ lệ trúng thực tế hơn

### Chế độ Dự đoán

Bạn có thể chọn giữa hai chế độ dự đoán trong menu:

1. **Standard LS** - Sử dụng hệ thống dự đoán tích hợp sẵn của LS SDK
2. **Advanced** - Sử dụng hệ thống dự đoán nâng cao mới với độ chính xác cao hơn

### Thông báo Load

Khi script load, nó sẽ hiển thị:
- Thông báo ở giữa màn hình trong 2 giây
- Tướng hiện tại đang chơi
- Danh sách tất cả tướng được hỗ trợ
- Thông báo console với thông tin script

## Module Tướng

### Module Jinx

**Kỹ năng:**
- **Q (Switcheroo!)**: Tự động chuyển đổi vũ khí giữa minigun và rocket
  - Chuyển đổi dựa trên khoảng cách mục tiêu
  - Quản lý tầm đánh tối ưu cho DPS
  
- **W (Zap!)**: Skillshot với dự đoán
  - Skillshot dạng line có phát hiện va chạm
  - Hỗ trợ cả hai chế độ dự đoán
  
- **E (Flame Chompers!)**: Đặt bẫy
  - Đặt bẫy thông minh trên đường đi của địch
  
- **R (Super Mega Death Rocket!)**: Chiêu cuối tầm xa
  - Cấu hình tầm đánh

**Tùy chọn Menu:**
- Cài đặt Combo: Bật/tắt từng kỹ năng, cấu hình tầm đánh
- Cài đặt Harass: Quản lý mana, bật/tắt kỹ năng
- Cài đặt Drawing: Chỉ báo tầm đánh

### Module Ezreal

**Kỹ năng:**
- **Q (Mystic Shot)**: Kỹ năng skillshot dạng line
  - Đạn bay nhanh có va chạm
  - Công cụ chính để poke và gây sát thương
  - Hỗ trợ cả hai chế độ dự đoán
  
- **W (Essence Flux)**: Kỹ năng skillshot dạng line
  - Không có va chạm
  - Sát thương phép
  - Hỗ trợ cả hai chế độ dự đoán
  
- **E (Arcane Shift)**: Kỹ năng dịch chuyển
  - Có thể dùng tấn công trong combo (tùy chọn)
  
- **R (Trueshot Barrage)**: Chiêu cuối tầm xa
  - Công cụ hạ gục tầm xa

**Tùy chọn Menu:**
- Cài đặt Combo: Bật/tắt Q, W, E, R, cài đặt tầm đánh
- Cài đặt Harass: Bật/tắt Q, W, quản lý mana
- Cài đặt Drawing: Chỉ báo tầm Q và W

## Cài đặt

1. Đảm bảo bạn đã cài đặt LegendsEN SDK
2. Sao chép `LSAIO.lua` vào thư mục scripts của SDK
   - Lưu ý: `AdvancedPrediction.lua` là tùy chọn (chức năng đã có sẵn trong LSAIO.lua)
3. Load script trong game khi chơi tướng được hỗ trợ

## Sử dụng

### Khởi động Script

1. Load script khi chơi Jinx hoặc Ezreal
2. Một thông báo sẽ hiện lên cho biết tướng được hỗ trợ
3. Script sẽ tự động khởi tạo module tướng đúng
4. Cấu hình cài đặt của bạn trong menu

### Chọn Chế độ Dự đoán

1. Mở menu script
2. Vào "Prediction Settings"
3. Chọn giữa:
   - **Standard LS**: Dự đoán truyền thống (nhanh hơn, đáng tin cậy)
   - **Advanced**: Dự đoán nâng cao (chính xác hơn, xử lý nhiều hơn một chút)

### Chế độ Combo

Kích hoạt bằng cách nhấn phím Combo (thường là Space):
- Sử dụng tất cả kỹ năng được bật một cách tích cực
- Dự đoán skillshot tự động
- Thời điểm sử dụng kỹ năng thông minh

### Chế độ Harass

Kích hoạt bằng cách nhấn phím Harass:
- Poke địch trong khi quản lý mana
- Chỉ sử dụng kỹ năng đã cấu hình
- Tôn trọng ngưỡng mana

## Cấu hình

### Cài đặt Toàn cục

**Cài đặt Dự đoán:**
- **Chế độ Dự đoán**: Chọn giữa Standard LS hoặc Advanced
- Tooltip thông tin giải thích từng chế độ

### Cài đặt Theo Tướng

Mỗi tướng có phần menu riêng với:
- Cấu hình Combo
- Cấu hình Harass
- Tùy chọn Drawing
- Tính năng đặc biệt của tướng

## Chi tiết Dự đoán Nâng cao

Hệ thống Dự đoán Nâng cao tính toán tỷ lệ trúng dựa trên:
1. **Tốc độ di chuyển mục tiêu** vs **độ rộng skill**
2. **Thời gian bay của skill** và **độ trễ cast**
3. **Trạng thái mục tiêu** (immobile, dashing, moving, standing)
4. **Yếu tố khoảng cách** (giảm độ chính xác ở tầm xa)
5. **Xác suất va chạm** với minion/tướng

**Cấp độ Tỷ lệ Trúng:**
- **Immobile**: Mục tiêu bị stun/root/snare
- **Dashing**: Mục tiêu đang dash (dự đoán vị trí kết thúc)
- **VeryHigh**: Tỷ lệ chính xác >85%
- **High**: Tỷ lệ chính xác >75%
- **Medium**: Tỷ lệ chính xác >65%
- **Low**: Tỷ lệ chính xác >50%
- **Collision**: Bị chặn bởi minion/tướng
- **OutOfRange**: Mục tiêu quá xa
- **Impossible**: Không thể trúng

## Hiệu năng

Script được tối ưu hóa hiệu năng:
- Phát hiện tướng hiệu quả
- Dung lượng bộ nhớ tối thiểu
- Quản lý callback thông minh
- Chỉ xử lý module tướng đang hoạt động

## Khắc phục Sự cố

### Script Không Load

**Vấn đề**: Script không khởi động khi load
**Giải pháp**: 
- Đảm bảo bạn đang chơi tướng được hỗ trợ (Jinx hoặc Ezreal)
- Kiểm tra console để xem thông báo lỗi
- Xác minh SDK đã được cài đặt đúng

### Kỹ năng Không Cast

**Vấn đề**: Skill không tự động cast
**Giải pháp**:
- Kiểm tra kỹ năng đã được bật trong menu tướng
- Xác minh Orbwalker đang ở chế độ đúng (Combo/Harass)
- Kiểm tra cài đặt mana không quá hạn chế
- Đảm bảo đã chọn chế độ dự đoán

### Dự đoán Không Chính xác

**Vấn đề**: Skillshot miss thường xuyên
**Giải pháp**:
- Thử chuyển đổi giữa chế độ dự đoán Standard và Advanced
- Kiểm tra xem mục tiêu có di chuyển không thể đoán trước không
- Điều chỉnh yêu cầu hit chance trong cài đặt tướng
- Xem xét tốc độ di chuyển và khoảng cách của mục tiêu

### Thông báo Load Không Hiện

**Vấn đề**: Không thấy thông báo 2 giây
**Giải pháp**:
- Thông báo chỉ hiển thị trong 2 giây sau khi load
- Kiểm tra thông báo console để xác nhận load
- Load lại script để xem lại

## Mở rộng Script

### Thêm Tướng Mới

Để thêm tướng mới:

1. Thêm tên tướng vào bảng `SUPPORTED_CHAMPIONS`
2. Tạo module mới theo mẫu:
```lua
local NewChampionModule = {}

function NewChampionModule.Initialize()
    -- Khởi tạo spell và menu
end

function NewChampionModule.OnTick(data)
    -- Logic tick
end

function NewChampionModule.OnDraw(data)
    -- Logic vẽ
end

function NewChampionModule.Cleanup(data)
    -- Dọn dẹp
end
```

3. Thêm khởi tạo module trong hàm `Initialize()`
4. Thêm gọi module trong callback `OnTick()` và `OnDraw()`

## Chi tiết Kỹ thuật

### File
- **LSAIO.lua**: Script AIO chính với các module tướng
- **AdvancedPrediction.lua**: Module hệ thống dự đoán nâng cao

### Phụ thuộc
- LegendsEN SDK
- Thư viện Lua chuẩn
- Module SDK: SDKSpell, Menu, Callback, TargetSelector, Orbwalker, v.v.

### Quản lý Bộ nhớ
- Dọn dẹp instance spell đúng cách khi unload
- Load module hiệu quả
- Không rò rỉ bộ nhớ

## Tín dụng

- **Phiên bản**: 2.0.0
- **Xây dựng cho**: LegendsEN SDK
- **Giấy phép**: Mục đích giáo dục

## Nhật ký Thay đổi

### Phiên bản 2.0.0
- Phát hành AIO ban đầu
- Hỗ trợ nhiều tướng (Jinx, Ezreal)
- Hệ thống dự đoán nâng cao
- Hỗ trợ chế độ dự đoán kép
- Hệ thống thông báo load
- Kiến trúc modular

## Hỗ trợ

Đối với các vấn đề, đề xuất hoặc đóng góp:
- Kiểm tra tài liệu
- Xem lại console để biết thông báo lỗi
- Đảm bảo SDK được cập nhật
- Xác minh tướng được hỗ trợ

## Tuyên bố Miễn trừ Trách nhiệm

Script này chỉ dành cho mục đích giáo dục. Sử dụng theo trách nhiệm của bạn. Luôn tuân theo điều khoản dịch vụ của trò chơi.
