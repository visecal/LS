# Hướng Dẫn Hệ Thống Prediction Nâng Cao

## Tổng Quan

Hệ thống Prediction Nâng cao cho LS SDK cung cấp khả năng dự đoán skillshot với độ chính xác cao và phát hiện va chạm thông minh. Hệ thống này được thiết kế để dự đoán vị trí mục tiêu cho các skill định hướng, đồng thời tính toán các yếu tố trong game có thể chặn hoặc ảnh hưởng đến đường đi của skill.

## Tính Năng Chính

### 1. **Dự Đoán Di Chuyển Thông Minh**
- **Phân Tích Waypoint**: Phân tích điểm đi của mục tiêu để dự đoán quỹ đạo chính xác
- **Tinh Chỉnh Lặp Lại**: Tính toán lại prediction với thời gian bay cập nhật để tăng độ chính xác
- **Phát Hiện Dash**: Xử lý đặc biệt cho mục tiêu đang dash với dự đoán điểm kết thúc
- **Phát Hiện Bất Động**: Nhận diện mục tiêu bị stun, root, snare, hoặc suppress

### 2. **Phát Hiện Va Chạm Toàn Diện**

#### Tường Gió (Yasuo W)
- Tự động phát hiện wind wall đang active từ cả hai team
- Tính toán giao điểm giữa đường đi skill và vị trí wind wall
- Phát hiện với độ rộng ~300 đơn vị

#### Minion & Quái Vật
- **Lane Minions**: Phát hiện va chạm với lính địch
- **Jungle Monsters**: Tính toán các quái rừng (Rồng, Baron, buff, camps)
- **Hitbox Chính Xác**: Sử dụng bounding radius phù hợp cho từng loại đơn vị

#### Vật Triệu Hồi & Pets
- **Tibbers của Annie**: Phát hiện như một pet quan trọng
- **Ghouls của Yorick**: Bao gồm Maiden và các summon khác
- **Turrets của Heimerdinger**: Tính toán các turret đã đặt
- **Pets Khác**: Lọc bỏ wards và bẫy, tập trung vào pets gây va chạm

#### Va Chạm Tướng
- Phát hiện tướng địch chặn đường skill
- Hữu ích cho skill dừng khi chạm tướng đầu tiên

### 3. **Tính Toán Hit Chance**

Hệ thống tính toán hit chance dựa trên nhiều yếu tố:

#### Các Yếu Tố:
- **Tốc Độ Di Chuyển**: Tốc độ di chuyển hiện tại của mục tiêu
- **Độ Rộng Skill**: Độ rộng hiệu quả bao gồm bounding radius modifier
- **Khoảng Cách**: Giảm hit chance cho skill tầm xa (>80% tầm tối đa)
- **Delay**: Tổng delay bao gồm thời gian cast và thời gian bay
- **Mẫu Di Chuyển**: Mục tiêu đang di chuyển hay đứng yên

#### Các Mức Hit Chance:
```lua
HitChance.Impossible    -- Không thể trúng (mục tiêu không hợp lệ)
HitChance.OutOfRange    -- Mục tiêu quá xa
HitChance.Collision     -- Đường đi bị chặn
HitChance.Low           -- 50-65% tin cậy
HitChance.Medium        -- 65-75% tin cậy
HitChance.High          -- 75-85% tin cậy
HitChance.VeryHigh      -- 85%+ tin cậy
HitChance.Immobile      -- Mục tiêu bị CC (tin cậy nhất)
HitChance.Dashing       -- Mục tiêu đang dash (có thể dự đoán)
```

### 4. **Tối Ưu Hiệu Năng**
- Tính toán hình học hiệu quả
- Điều kiện thoát sớm
- Xử lý tối thiểu thừa
- Kiểm tra va chạm theo thứ tự tối ưu (wind wall trước, sau đó vật chặn quan trọng)

## Ví Dụ Sử Dụng

### Skill Thẳng Cơ Bản

```lua
local AdvancedPrediction = require("AdvancedPrediction")

-- Thiết lập thông số skill
local spellData = {
    range = 1500,
    speed = 1700,
    delay = 0.25,
    width = 80,
    collision = true,
    collisionFlags = bit.bor(
        CollisionFlag.CollidesWithMinions,
        CollisionFlag.CollidesWithYasuoWall
    ),
    boundingRadiusMod = true
}

-- Lấy prediction
local pred = AdvancedPrediction.GetPrediction(
    Game.localPlayer,  -- nguồn (bạn)
    target,            -- mục tiêu địch
    spellData          -- cấu hình skill
)

if pred and pred.hitChance >= HitChance.High then
    -- Cast skill tại vị trí dự đoán
    CastSpell(pred.castPosition)
end
```

### Skill AOE (Nhiều Mục Tiêu)

```lua
local targets = {}
for _, enemy in ObjectManager.enemyHeroes:pairs() do
    if enemy:IsValidTarget(1000) then
        table.insert(targets, enemy)
    end
end

local spellData = {
    range = 1000,
    speed = 1400,
    delay = 0.5,
    width = 250,
    radius = 250,  -- Bán kính AOE
    collision = false,
    collisionFlags = CollisionFlag.CollidesWithNothing
}

local castPos, hitCount = AdvancedPrediction.GetAOEPrediction(
    Game.localPlayer,
    targets,
    spellData
)

if castPos and hitCount >= 2 then
    -- Cast AOE tại vị trí trúng nhiều địch
    CastSpell(castPos)
end
```

### Skill Tròn

```lua
local spellData = {
    range = 900,
    speed = 1300,
    delay = 0.75,
    width = 300,
    collision = false,
    collisionFlags = CollisionFlag.CollidesWithNothing
}

local pred = AdvancedPrediction.GetCircularPrediction(
    Game.localPlayer,
    target,
    spellData
)

if pred and pred.hitChance >= HitChance.Medium then
    CastSpell(pred.castPosition)
end
```

### Với Va Chạm Tướng (Skill dừng khi chạm tướng đầu tiên)

```lua
local spellData = {
    range = 1050,
    speed = 2000,
    delay = 0.25,
    width = 70,
    collision = true,
    collisionFlags = bit.bor(
        CollisionFlag.CollidesWithMinions,
        CollisionFlag.CollidesWithHeroes,
        CollisionFlag.CollidesWithYasuoWall
    ),
    boundingRadiusMod = true
}

local pred = AdvancedPrediction.GetPrediction(
    Game.localPlayer,
    target,
    spellData
)

if pred and pred.hitChance >= HitChance.High then
    CastSpell(pred.castPosition)
end
```

## Tham Khảo API

### Các Hàm

#### `AdvancedPrediction.GetPrediction(source, target, spellData)`
Hàm prediction chính cho skill thẳng.

**Tham số:**
- `source` (AIBaseClient): Người cast (thường là Game.localPlayer)
- `target` (AIBaseClient): Mục tiêu địch
- `spellData` (table): Cấu hình skill (xem Cấu Trúc Spell Data)

**Trả về:**
- `result` (table): Kết quả prediction với các trường:
  - `hitChance` (HitChance): Mức độ tin cậy
  - `castPosition` (Vector3): Vị trí cast skill
  - `unitPosition` (Vector3): Vị trí mục tiêu dự đoán

#### `AdvancedPrediction.GetAOEPrediction(source, targets, spellData)`
Tìm vị trí tối ưu để trúng nhiều mục tiêu với AOE.

**Tham số:**
- `source` (AIBaseClient): Người cast
- `targets` (table): Mảng các mục tiêu AIBaseClient
- `spellData` (table): Cấu hình skill bao gồm trường `radius`

**Trả về:**
- `bestPosition` (Vector3): Vị trí cast tối ưu
- `maxHits` (number): Số mục tiêu sẽ bị trúng

#### `AdvancedPrediction.GetCircularPrediction(source, target, spellData)`
Prediction tối ưu cho skill tròn (hit chance cao hơn một chút).

#### `AdvancedPrediction.GetConePrediction(source, target, spellData)`
Prediction cho skill hình nón.

#### `AdvancedPrediction.WillBeInRange(source, target, range, delay)`
Kiểm tra mục tiêu có trong tầm sau delay chỉ định hay không.

**Tham số:**
- `source` (AIBaseClient): Người cast
- `target` (AIBaseClient): Mục tiêu
- `range` (number): Tầm cần kiểm tra
- `delay` (number): Delay tính bằng giây

**Trả về:**
- `boolean`: true nếu mục tiêu sẽ trong tầm

### Cấu Trúc Spell Data

```lua
{
    range = 1000,          -- Tầm cast tối đa
    speed = 1500,          -- Tốc độ projectile (dùng math.huge cho instant)
    delay = 0.25,          -- Delay cast tính bằng giây
    width = 80,            -- Độ rộng skillshot
    radius = 200,          -- Cho skill AOE (tùy chọn)
    collision = true,      -- Bật kiểm tra va chạm
    collisionFlags = ...,  -- Bitwise OR của các giá trị CollisionFlag
    boundingRadiusMod = true,  -- Thêm bounding radius của mục tiêu vào width
    coneAngle = 45,       -- Cho skill nón (tùy chọn)
}
```

### Collision Flags

Kết hợp nhiều flags bằng bitwise OR:

```lua
-- Flag đơn
CollisionFlag.CollidesWithMinions

-- Nhiều flags
bit.bor(
    CollisionFlag.CollidesWithMinions,
    CollisionFlag.CollidesWithYasuoWall,
    CollisionFlag.CollidesWithHeroes
)

-- Các flags có sẵn:
-- - CollidesWithNothing (Không va chạm)
-- - CollidesWithYasuoWall (Tường gió)
-- - CollidesWithMinions (Lính)
-- - CollidesWithWalls (Tường)
-- - CollidesWithStructures (Cấu trúc)
-- - CollidesWithHeroes (Tướng)
```

## Ví Dụ Theo Tướng

### Jinx W (Zap!)
```lua
local W_Data = {
    range = 1500,
    speed = 3300,
    delay = 0.6,
    width = 120,
    collision = true,
    collisionFlags = bit.bor(
        CollisionFlag.CollidesWithMinions,
        CollisionFlag.CollidesWithHeroes,
        CollisionFlag.CollidesWithYasuoWall
    ),
    boundingRadiusMod = true
}
```

### Ezreal Q (Mystic Shot)
```lua
local Q_Data = {
    range = 1150,
    speed = 2000,
    delay = 0.25,
    width = 60,
    collision = true,
    collisionFlags = bit.bor(
        CollisionFlag.CollidesWithMinions,
        CollisionFlag.CollidesWithHeroes,
        CollisionFlag.CollidesWithYasuoWall
    ),
    boundingRadiusMod = true
}
```

### Lux Q (Light Binding)
```lua
local Q_Data = {
    range = 1175,
    speed = 1200,
    delay = 0.25,
    width = 80,
    collision = true,
    collisionFlags = bit.bor(
        CollisionFlag.CollidesWithMinions,
        CollisionFlag.CollidesWithHeroes,
        CollisionFlag.CollidesWithYasuoWall
    ),
    boundingRadiusMod = true
}
```

### Ahri E (Charm)
```lua
local E_Data = {
    range = 975,
    speed = 1550,
    delay = 0.25,
    width = 60,
    collision = true,
    collisionFlags = bit.bor(
        CollisionFlag.CollidesWithMinions,
        CollisionFlag.CollidesWithHeroes,
        CollisionFlag.CollidesWithYasuoWall
    ),
    boundingRadiusMod = true
}
```

## Cách Sử Dụng Tốt Nhất

### 1. Chọn Ngưỡng Hit Chance Phù Hợp
```lua
-- Cho harass/poke (an toàn)
if pred.hitChance >= HitChance.High then

-- Cho combo/all-in (có thể mạo hiểm hơn)
if pred.hitChance >= HitChance.Medium then

-- Cho skill quan trọng (rất an toàn)
if pred.hitChance >= HitChance.VeryHigh then
```

### 2. Xử Lý Các Tình Huống Khác Nhau
```lua
local pred = AdvancedPrediction.GetPrediction(source, target, spellData)

if not pred then
    return  -- Prediction không hợp lệ
end

if pred.hitChance == HitChance.OutOfRange then
    -- Mục tiêu quá xa, có thể cần di chuyển
    return
end

if pred.hitChance == HitChance.Collision then
    -- Đường đi bị chặn, đợi hoặc di chuyển
    return
end

if pred.hitChance == HitChance.Immobile then
    -- Mục tiêu bị CC, chắc chắn trúng!
    CastSpell(pred.castPosition)
    return
end

if pred.hitChance >= HitChance.High then
    CastSpell(pred.castPosition)
end
```

### 3. Tối Ưu Hiệu Năng
```lua
-- Cache predictions nếu kiểm tra cùng mục tiêu nhiều lần
local cachedPred = nil
local cacheTime = 0

function GetCachedPrediction(target)
    local currentTime = Game.time
    if cachedPred and currentTime - cacheTime < 0.05 then
        return cachedPred
    end
    
    cachedPred = AdvancedPrediction.GetPrediction(
        Game.localPlayer, target, spellData
    )
    cacheTime = currentTime
    
    return cachedPred
end
```

### 4. Kết Hợp Với Quản Lý Mana
```lua
-- Đừng lãng phí mana cho hit chance thấp
if pred.hitChance >= HitChance.High then
    if Game.localPlayer.mp >= spell:ManaCost() then
        CastSpell(pred.castPosition)
    end
end
```

## Chi Tiết Kỹ Thuật

### Thuật Toán Phân Tích Waypoint

1. **Trích Xuất Waypoints**: Lấy các điểm waypoint trên đường đi của mục tiêu
2. **Tính Khoảng Cách**: Xác định mục tiêu di chuyển được bao xa trong thời gian delay
3. **Duyệt Đường Đi**: Đi qua các waypoints cho đến khi đủ khoảng cách
4. **Nội Suy**: Tìm vị trí chính xác trên đoạn đường
5. **Tinh Chỉnh Lặp Lại**: Tính toán lại với khoảng cách cập nhật để tăng độ chính xác

### Thuật Toán Phát Hiện Va Chạm

1. **Kiểm Tra Wind Wall**: Ưu tiên đầu tiên (luôn chặn)
2. **Tính Đường Đi Skill**: Vector hướng từ nguồn đến vị trí dự đoán
3. **Cho Mỗi Vật Thể**:
   - Kiểm tra có nằm giữa nguồn và mục tiêu không
   - Chiếu vị trí vật thể lên đường đi skill
   - Tính khoảng cách vuông góc
   - So sánh với độ rộng hiệu quả (độ rộng skill + bán kính vật thể)
4. **Trả Về**: true nếu phát hiện va chạm

### Công Thức Tính Hit Chance

```
effectiveWidth = spellWidth + (targetRadius nếu boundingRadiusMod)
maxMovement = targetMoveSpeed × totalDelay
accuracyRatio = effectiveWidth / maxMovement

Nếu accuracyRatio >= 0.95: VeryHigh
Nếu accuracyRatio >= 0.85: High
Nếu accuracyRatio >= 0.75: Medium
Nếu accuracyRatio >= 0.65: Low
Còn lại: Low

Giảm một cấp nếu distance > 80% của range
```

## Xử Lý Sự Cố

### Prediction Quá Thận Trọng
- Giảm ngưỡng hit chance (High → Medium)
- Tăng độ rộng skill một chút trong data
- Xác minh tốc độ skill đúng

### Prediction Quá Mạo Hiểm
- Tăng ngưỡng hit chance (Medium → High)
- Xác minh collision flags được set đúng
- Kiểm tra delay có bao gồm thời gian cast không

### Skill Cast Phía Sau Mục Tiêu
- Xác minh tốc độ skill không phải 0 hoặc âm
- Kiểm tra delay là số dương
- Đảm bảo hướng mục tiêu hợp lệ

### Không Phát Hiện Va Chạm
- Xác minh collision flags được set: `collision = true`
- Kiểm tra collisionFlags bao gồm flags phù hợp
- Đảm bảo ObjectManager lists có thể truy cập

## Ghi Chú Hiệu Năng

- **Thời Gian Xử Lý Điển Hình**: < 1ms mỗi prediction
- **Kiểm Tra Va Chạm**: ~0.1-0.5ms tùy thuộc số lượng đơn vị
- **Phân Tích Waypoint**: Overhead không đáng kể
- **Tần Suất Gọi Đề Xuất**: Tối đa một lần mỗi game tick cho mỗi mục tiêu

## Cải Tiến Tương Lai

Các khu vực có thể cải thiện trong tương lai:
- Theo dõi thời gian buff để tính chính xác thời gian bất động
- Machine learning để dự đoán hành vi người chơi
- Phân tích địa hình cho đường đi theo tường
- Dự đoán blink/Flash
- Mô hình thời gian phản ứng

---

**Phiên bản**: 2.0  
**Cập nhật lần cuối**: Tháng 12 năm 2024  
**Tương thích**: LegendsEN SDK  
**Tác giả**: LS SDK Team
