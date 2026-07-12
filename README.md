# Card Game Demo — Game Design Document

| Thông tin dự án | Chi tiết |
|---|---|
| **Tên dự án** | Card Game Test |
| **Engine** | Godot 4.7 |
| **Thể loại** | Card Game / Prototype |
| **Nền tảng** | Desktop (chuột) |
| **Trạng thái** | Prototype / Vertical Slice |
| **Ngôn ngữ UI** | Tiếng Việt |

---

## 1. Tổng quan (Executive Summary)

**Card Game Demo** là một prototype game bài 2D được xây dựng trên Godot, tập trung vào cơ chế **kéo-thả lá bài** và **mô phỏng va chạm chiến đấu** giữa hai lá bài đặt ở hai phe đối diện.

Dự án hiện tại chưa có hệ thống chiến thuật sâu (HP, damage, deck building). Mục tiêu chính là chứng minh **core loop** cơ bản: người chơi chuẩn bị đội hình bằng cách đặt bài vào ô chiến đấu, sau đó kích hoạt animation va chạm để mô phỏng một lượt đánh.

---

## 2. High Concept

> *"Kéo hai lá bài vào vị trí chiến đấu trái–phải, bấm Chiến đấu, và xem chúng lao vào nhau rồi trở về vị trí ban đầu."*

Đây là nền tảng cho một game bài có thể mở rộng theo hướng:
- Auto-battler (đặt bài → xem kết quả)
- Turn-based card battler (lượt chơi có chiến thuật)
- Deck builder (thu thập và sắp xếp bộ bài)

---

## 3. Đối tượng người chơi

| Phân khúc | Mô tả |
|---|---|
| **Primary** | Nhà phát triển / designer muốn test cơ chế card battle |
| **Secondary** | Người chơi casual thích game bài đơn giản, trực quan |

**Kỹ năng yêu cầu:** Thao tác chuột cơ bản (click, drag, drop).

---

## 4. Core Gameplay Loop

```mermaid
flowchart LR
    A["🔍 Khám phá lá bài"]
    B["⚔️ Chuẩn bị đội hình"]
    C["💥 Chiến đấu"]
    D["🔄 Lặp lại"]

    A -->|"Di chuột qua lá bài để highlight"| B
    B -->|"Kéo bài vào Ô trái + Ô phải"| C
    C -->|"Bấm nút Chiến đấu"| D
    D -->|"Đổi bài / chiến lại"| B
```

### 4.1. Giai đoạn 1 — Khám phá
- Người chơi di chuột qua các lá bài trên màn hình.
- Lá bài được **highlight** (phóng to 5%, nâng `z_index`) để báo hiệu có thể tương tác.
- Nhãn tọa độ (`X`, `Y`) hiển thị vị trí thời gian thực (debug / dev tool).

### 4.2. Giai đoạn 2 — Chuẩn bị
- Người chơi **kéo** lá bài bằng chuột trái.
- Thả lá bài vào **Ô trái** hoặc **Ô phải** → lá bài tự **snap** về tâm ô.
- Mỗi ô chỉ chứa **tối đa 1 lá bài**.
- Khi cả hai ô đều có bài → nút **"Chiến đấu"** xuất hiện.

### 4.3. Giai đoạn 3 — Chiến đấu
- Người chơi bấm **"Chiến đấu"**.
- Lá bài trái lao từ phe trái về phía giữa màn hình.
- Lá bài phải lao từ phe phải về phía giữa màn hình.
- Hai lá **gặp nhau** tại trung tâm (cách nhau 60px).
- Sau 0.15 giây, cả hai **trở về vị trí ô ban đầu**.
- Nút "Chiến đấu" hiện lại — cho phép lặp lại vòng chiến đấu.

---

## 5. Game Mechanics

### 5.1. Kéo-thả lá bài (Drag & Drop)

| Thuộc tính | Giá trị |
|---|---|
| Input | Chuột trái (nhấn giữ → kéo → thả) |
| Phát hiện lá bài | Physics raycast (`Area2D` + `CollisionShape2D`) |
| Giới hạn di chuyển | Trong phạm vi màn hình (`clamp` theo `screen_size`) |
| Trạng thái khóa | Không kéo được khi đang trong animation chiến đấu |

**Luồng xử lý khi thả bài:**

```mermaid
flowchart TD
    Start([Thả chuột]) --> CheckOld{Bài đang ở ô cũ?}
    CheckOld -->|Có| Remove[Gỡ khỏi ô cũ]
    CheckOld -->|Không| CheckSlot
    Remove --> CheckSlot{Vị trí thả trong ô?}

    CheckSlot -->|Ô trái/phải trống| Place[Đặt bài vào ô + snap vị trí]
    CheckSlot -->|Không trúng ô| Free[Để bài tại vị trí thả tự do]
    CheckSlot -->|Ô đã có bài| Free

    Place --> UpdateBtn[Cập nhật nút Chiến đấu]
    Free --> UpdateBtn
    UpdateBtn --> End([Kết thúc])
```

### 5.2. Ô đặt bài (Card Slot)

| Thuộc tính | Giá trị |
|---|---|
| Số lượng | 2 (Ô trái, Ô phải) |
| Vị trí | 20% và 80% chiều rộng màn hình, giữa theo chiều dọc |
| Kích thước vùng nhận | 280 × 320 px |
| Sức chứa | 1 lá bài / ô |
| Phản hồi trực quan | Nền bán trong suốt + viền xanh dương + nhãn text |

### 5.3. Chiến đấu (Battle Animation)

```mermaid
sequenceDiagram
    actor Player as Người chơi
    participant CM as CardManager
    participant LC as Lá bài trái
    participant RC as Lá bài phải

    Player->>CM: Bấm "Chiến đấu"
    CM->>CM: is_battling = true, ẩn nút

    par Tiếp cận (0.4s)
        CM->>LC: Tween → trung tâm trái
        CM->>RC: Tween → trung tâm phải
    end

    Note over LC,RC: Va chạm — dừng 0.15s

    par Hồi vị (0.4s)
        CM->>LC: Tween → Ô trái
        CM->>RC: Tween → Ô phải
    end

    CM->>CM: is_battling = false, hiện lại nút
```

| Giai đoạn | Thời gian | Mô tả |
|---|---|---|
| Tiếp cận | 0.4s | Hai lá lao về trung tâm (`EASE_IN`, `TRANS_QUAD`) |
| Va chạm | 0.15s | Dừng tại điểm gặp nhau |
| Hồi vị | 0.4s | Trở về vị trí ô (`EASE_OUT`, `TRANS_QUAD`) |
| **Tổng** | **~0.95s** | |

**Trạng thái khóa trong lúc chiến đấu:**
- Không kéo được lá bài.
- Không hover/highlight lá bài.
- Nút "Chiến đấu" bị ẩn.

### 5.4. Highlight lá bài

| Trạng thái | Scale | z_index |
|---|---|---|
| Bình thường | `1.0` | `1` |
| Hover | `1.05` | `2` |
| Đang chiến đấu | `1.0` | `3` |

---

## 6. Điều khiển (Controls)

| Hành động | Input |
|---|---|
| Chọn / kéo lá bài | Chuột trái — nhấn giữ |
| Thả lá bài | Chuột trái — nhả |
| Hover (xem highlight) | Di chuột qua lá bài |
| Bắt đầu chiến đấu | Bấm nút **"Chiến đấu"** |

> Hiện tại chưa hỗ trợ touch, gamepad, hoặc phím tắt.

---

## 7. Giao diện người dùng (UI)

### 7.1. Layout màn hình

```mermaid
flowchart TB
    subgraph Screen["Màn hình chơi"]
        direction LR
        subgraph LeftSlot["Ô trái — 20% chiều rộng"]
            Card1["🃏 Card"]
        end
        FreeArea["Vùng tự do\n(kéo thả bài)"]
        subgraph RightSlot["Ô phải — 80% chiều rộng"]
            Card2["🃏 Card2"]
        end
    end

    FightBtn["⚔️ Chiến đấu\n(hiện khi đủ 2 ô)"]

    Screen ~~~ FightBtn
```

### 7.2. Thành phần UI

| Thành phần | Vị trí | Điều kiện hiển thị |
|---|---|---|
| Ô trái | 20% chiều rộng, giữa dọc | Luôn hiển thị |
| Ô phải | 80% chiều rộng, giữa dọc | Luôn hiển thị |
| Nút "Chiến đấu" | Giữa phía dưới màn hình | Cả 2 ô đều có bài, không đang chiến đấu |
| Nhãn tọa độ | Phía trên mỗi lá bài | Luôn hiển thị (debug) |

---

## 8. Thiết kế hình ảnh & âm thanh

### 8.1. Hình ảnh (hiện tại)

| Asset | Mô tả |
|---|---|
| `Card.png` | Texture lá bài, scale ~0.23 × 0.20 |
| Ô đặt bài | Nền xanh đậm bán trong suốt, viền xanh nhạt |
| Nhãn ô | Text trắng, viền đen (outline 3px) |
| Nút Chiến đấu | Button mặc định Godot, kích thước 220 × 56 px |

### 8.2. Âm thanh (chưa triển khai)

| Sự kiện | Âm thanh đề xuất |
|---|---|
| Đặt bài vào ô | Click / snap nhẹ |
| Bấm Chiến đấu | Tiếng còi / kèn chiến |
| Va chạm | Impact / đập bài |
| Hồi vị | Whoosh nhẹ |

---

## 9. Kiến trúc kỹ thuật

### 9.1. Cấu trúc scene

```mermaid
graph TD
    Main["Main (Node2D)"]
    CM["CardManager (Node2D)\n← logic trung tâm"]
    UI["UILayer (CanvasLayer)\n← UI overlay"]
    C1["Card (instance)\n← lá bài 1"]
    C2["Card2 (instance)\n← lá bài 2"]
    SL["CardSlot (runtime)\n← ô trái"]
    SR["CardSlot (runtime)\n← ô phải"]

    Main --> CM
    CM --> UI
    CM --> C1
    CM --> C2
    CM --> SL
    CM --> SR
```

### 9.2. Cấu trúc lá bài (`Card.tscn`)

```mermaid
graph TD
    Card["Card (Node2D)"]
    Label["CoordLabel (Label)\n← hiển thị tọa độ"]
    Sprite["CardImage (Sprite2D)\n← hình ảnh lá bài"]
    Area["Area2D"]
    Col["CollisionShape2D\n← vùng tương tác 252×290"]

    Card --> Label
    Card --> Sprite
    Card --> Area
    Area --> Col
```

### 9.3. Cấu trúc ô đặt bài (`CardSlot.tscn`)

```mermaid
graph TD
    Slot["CardSlot (Node2D)"]
    BG["SlotBackground (ColorRect)"]
    Border["SlotBorder (ReferenceRect)"]
    SlotLabel["SlotLabel (Label)"]
    Area["Area2D"]
    Col["CollisionShape2D\n← vùng nhận bài 280×320"]

    Slot --> BG
    Slot --> Border
    Slot --> SlotLabel
    Slot --> Area
    Area --> Col
```

### 9.4. Scripts & trách nhiệm

| File | Vai trò |
|---|---|
| `CardManager.gd` | Quản lý input, drag-drop, slot, nút chiến đấu, animation |
| `Card.gd` | Signal hover, hiển thị tọa độ, đăng ký với CardManager |
| `CardSlot.gd` | Quản lý trạng thái ô (trống/có bài), snap vị trí, phát signal |

### 9.5. Signals

```mermaid
flowchart LR
    Card["Card"]
    Slot["CardSlot"]
    CM["CardManager"]

    Card -->|"hovered"| CM
    Card -->|"hovered_off"| CM
    Slot -->|"card_placed"| CM
    Slot -->|"card_removed"| CM
```

| Signal | Emitter | Listener | Mục đích |
|---|---|---|---|
| `hovered` | Card | CardManager | Bật highlight |
| `hovered_off` | Card | CardManager | Tắt highlight |
| `card_placed` | CardSlot | CardManager | Cập nhật UI chiến đấu |
| `card_removed` | CardSlot | CardManager | Cập nhật UI chiến đấu |

### 9.6. Công nghệ sử dụng

- **Godot 4.7** — Engine chính
- **GDScript** — Ngôn ngữ lập trình
- **PhysicsPointQueryParameters2D** — Raycast phát hiện lá bài
- **Tween** — Animation chiến đấu
- **CanvasLayer** — UI overlay tách biệt khỏi game world

---

## 10. Cài đặt & chạy thử

### Yêu cầu
- [Godot Engine 4.7+](https://godotengine.org/download)

### Các bước
1. Clone repository.
2. Mở project bằng Godot (`project.godot`).
3. Nhấn **F5** (hoặc Play) để chạy scene `Main.tscn`.
4. Kéo `Card` vào **Ô trái**, `Card2` vào **Ô phải**.
5. Bấm **Chiến đấu** để xem animation.

---

## 11. Cân bằng & thông số tham chiếu

| Thông số | Giá trị | File |
|---|---|---|
| Vị trí ô trái | `screen_size.x * 0.2` | `CardManager.gd` |
| Vị trí ô phải | `screen_size.x * 0.8` | `CardManager.gd` |
| Khoảng cách va chạm | 60 px từ tâm | `CardManager.gd` |
| Thời gian tiếp cận | 0.4 giây | `CardManager.gd` |
| Thời gian dừng va chạm | 0.15 giây | `CardManager.gd` |
| Thời gian hồi vị | 0.4 giây | `CardManager.gd` |
| Scale hover | 1.05 | `CardManager.gd` |
| Collision mask lá bài | Layer 1 | `CardManager.gd` |

---

## 12. Phạm vi ngoài (Out of Scope)

Các tính năng **chưa** có trong prototype này:

- [ ] Hệ thống HP / damage / stats lá bài
- [ ] Bộ bài (deck), rút bài, shuffle
- [ ] AI đối thủ
- [ ] Hiệu ứng âm thanh / particle
- [ ] Lưu / load game
- [ ] Multiplayer
- [ ] Hỗ trợ mobile / touch
- [ ] Menu chính, pause, settings

---

## 13. Lộ trình phát triển (Roadmap)

```mermaid
timeline
    title Lộ trình phát triển
    section Phase 1 — Core Loop ✅
        Kéo-thả lá bài : Hoàn thành
        Ô đặt bài trái/phải : Hoàn thành
        Nút Chiến đấu : Hoàn thành
        Animation va chạm : Hoàn thành
    section Phase 2 — Game Feel
        Âm thanh va chạm : Kế hoạch
        Screen shake / particle : Kế hoạch
        Animation hover mượt : Kế hoạch
    section Phase 3 — Game Systems
        Stats lá bài ATK/DEF/HP : Kế hoạch
        Tính damage : Kế hoạch
        Hệ thống deck : Kế hoạch
    section Phase 4 — Content & Polish
        Nhiều loại lá bài : Kế hoạch
        AI đối thủ : Kế hoạch
        UI hoàn chỉnh : Kế hoạch
        Menu & flow game : Kế hoạch
```

### Phase 1 — Core Loop ✅ (hiện tại)
- [x] Kéo-thả lá bài
- [x] Ô đặt bài trái / phải
- [x] Nút Chiến đấu
- [x] Animation va chạm

### Phase 2 — Game Feel
- [ ] Âm thanh va chạm, đặt bài
- [ ] Screen shake / particle khi đánh
- [ ] Animation hover mượt hơn (tween thay vì snap scale)

### Phase 3 — Game Systems
- [ ] Thêm stats cho lá bài (ATK, DEF, HP)
- [ ] Tính damage sau va chạm
- [ ] Hệ thống deck (rút bài, giới hạn tay bài)

### Phase 4 — Content & Polish
- [ ] Nhiều loại lá bài với artwork riêng
- [ ] AI đối thủ cơ bản
- [ ] UI hoàn chỉnh (HP bar, damage number, turn indicator)
- [ ] Menu và flow game đầy đủ

---

## 14. Tài liệu tham khảo nội bộ

| File | Mô tả |
|---|---|
| `Main.tscn` | Scene gốc, chứa CardManager và 2 lá bài mẫu |
| `Card.tscn` | Prefab lá bài có thể tái sử dụng |
| `CardSlot.tscn` | Prefab ô đặt bài |
| `CardManager.gd` | Script điều phối toàn bộ gameplay |
| `project.godot` | Cấu hình project Godot |

---

*Document version: 1.1 — Cập nhật sơ đồ Mermaid.*
