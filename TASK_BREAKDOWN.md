# 📋 Flutter Speaking Room App - Task Breakdown

## 🎯 Tổng quan dự án

Ứng dụng luyện nói tiếng Anh theo phòng với kiến trúc:

- **Frontend**: Flutter (iOS/Android)
- **Backend**: NestJS
- **Voice**: Agora SDK
- **Realtime**: Socket.IO
- **Database**: PostgreSQL
- **Auth**: JWT

---

## Phase 1️⃣: Setup & Infrastructure (Tuần 1)

### 1.1 Backend Setup

- [ ] **Task 1.1.1**: Khởi tạo NestJS project
  - Cài đặt NestJS CLI
  - Tạo project structure
  - Setup `.env` config
  - Cài đặt dependencies: `@nestjs/jwt`, `@nestjs/passport`, `@nestjs/websockets`, `socket.io`
- [ ] **Task 1.1.2**: Setup Database PostgreSQL
  - Cài đặt PostgreSQL
  - Cài TypeORM/Prisma
  - Tạo database `speaking_room_db`
  - Config database connection

### 1.2 Frontend Setup

- [ ] **Task 1.2.1**: Khởi tạo Flutter project (đã có sẵn `fe_app`)
  - Review cấu trúc thư mục
  - Clean boilerplate code
- [ ] **Task 1.2.2**: Cài đặt dependencies Flutter
  ```yaml
  flutter_riverpod: ^2.4.0
  socket_io_client: ^2.0.3
  go_router: ^13.0.0
  agora_rtc_engine: ^6.3.0
  dio: ^5.4.0
  flutter_secure_storage: ^9.0.0
  ```
- [ ] **Task 1.2.3**: Setup project structure Flutter
  - Tạo folders: `lib/features/`, `lib/core/`, `lib/shared/`
  - Features: `auth/`, `rooms/`, `voice/`
  - Core: `network/`, `storage/`, `constants/`
  - Shared: `widgets/`, `models/`

---

## Phase 2️⃣: Database Schema & Models (Tuần 1-2)

### 2.1 Database Design

- [ ] **Task 2.1.1**: Thiết kế schema database
  - Bảng `users`: id, email, password_hash, name, avatar, created_at
  - Bảng `rooms`: id, name, monitor_id, status, max_members, created_at
  - Bảng `room_members`: id, room_id, user_id, role, is_muted, joined_at
  - Bảng `room_topics`: id, room_id, topic, created_by, created_at
- [ ] **Task 2.1.2**: Tạo migrations
  - Migration cho bảng users
  - Migration cho bảng rooms
  - Migration cho bảng room_members
  - Migration cho bảng room_topics
- [ ] **Task 2.1.3**: Tạo Models/Entities
  - User entity
  - Room entity
  - RoomMember entity
  - RoomTopic entity
  - Setup relationships (foreign keys)

### 2.2 Backend Models

- [ ] **Task 2.2.1**: Tạo DTOs (Data Transfer Objects)
  - CreateUserDto, LoginDto
  - CreateRoomDto, JoinRoomDto
  - UpdateMemberDto
  - CreateTopicDto

---

## Phase 3️⃣: Authentication (Tuần 2)

### 3.1 Backend Authentication

- [ ] **Task 3.1.1**: Implement JWT Strategy
  - Setup `@nestjs/passport` và `passport-jwt`
  - Tạo JwtStrategy
  - Tạo JwtAuthGuard
- [ ] **Task 3.1.2**: Auth Module
  - POST `/api/auth/register` - Đăng ký
  - POST `/api/auth/login` - Đăng nhập
  - GET `/api/auth/me` - Lấy thông tin user
  - Hash password với bcrypt
- [ ] **Task 3.1.3**: Validation & Error Handling
  - Validate email format
  - Check duplicate email
  - Password strength validation
  - Return proper error messages

### 3.2 Frontend Authentication

- [ ] **Task 3.2.1**: Auth Service
  - Tạo `AuthService` với Dio
  - Implement register()
  - Implement login()
  - Implement getCurrentUser()
- [ ] **Task 3.2.2**: Token Storage
  - Setup `flutter_secure_storage`
  - Save/get/delete JWT token
  - Auto attach token to API calls
- [ ] **Task 3.2.3**: Auth Screens UI
  - Login screen
  - Register screen
  - Splash screen (check token)
  - Form validation
- [ ] **Task 3.2.4**: Auth State Management (Riverpod)
  - Tạo `authProvider`
  - Tạo `AuthNotifier`
  - Handle auth states: loading, authenticated, unauthenticated

---

## Phase 4️⃣: Room Management (Tuần 2-3)

### 4.1 Backend Room APIs

- [ ] **Task 4.1.1**: Room Module
  - POST `/api/rooms` - Tạo phòng (auto làm monitor)
  - GET `/api/rooms` - List tất cả phòng
  - GET `/api/rooms/:id` - Chi tiết phòng
  - DELETE `/api/rooms/:id` - Xóa phòng (chỉ monitor)
- [ ] **Task 4.1.2**: Room Member APIs
  - POST `/api/rooms/:id/join` - Join phòng
  - DELETE `/api/rooms/:id/leave` - Rời phòng
  - GET `/api/rooms/:id/members` - List members
  - PUT `/api/rooms/:id/members/:userId/mute` - Mute member (chỉ monitor)
  - PUT `/api/rooms/:id/members/:userId/unmute` - Unmute member (chỉ monitor)
- [ ] **Task 4.1.3**: Permission Guards
  - Tạo `RolesGuard` (Monitor vs Member)
  - Check quyền trước khi mute/unmute
  - Check capacity phòng trước khi join
- [ ] **Task 4.1.4**: Room Business Logic
  - Auto assign monitor khi tạo phòng
  - Validate max members
  - Handle khi monitor rời phòng (transfer quyền hoặc đóng phòng)
  - Cleanup members khi phòng bị xóa

### 4.2 Frontend Room Features

- [ ] **Task 4.2.1**: Room List Screen
  - Hiển thị danh sách phòng
  - Nút "Create Room"
  - Nút "Join Room"
  - Hiển thị số lượng members
  - Pull to refresh
- [ ] **Task 4.2.2**: Create Room Screen
  - Form tạo phòng (name, max_members)
  - Validate input
  - Call API tạo phòng
  - Navigate to room screen
- [ ] **Task 4.2.3**: Room Screen (Phòng nói)
  - Hiển thị tên phòng
  - List members với avatar
  - Hiển thị mic status (muted/unmuted)
  - Nút Leave Room
  - Hiển thị role (Monitor badge)
- [ ] **Task 4.2.4**: Room State Management
  - Tạo `roomProvider`
  - Tạo `RoomNotifier`
  - State: roomList, currentRoom, members
  - Actions: createRoom, joinRoom, leaveRoom

---

## Phase 5️⃣: Agora Voice Integration (Tuần 3-4)

### 5.1 Backend Agora Setup

- [ ] **Task 5.1.1**: Setup Agora Account
  - Đăng ký tài khoản Agora.io
  - Lấy App ID
  - Lấy App Certificate (cho token)
  - Lưu vào `.env`
- [ ] **Task 5.1.2**: Agora Token Service
  - Cài package `agora-access-token`
  - Tạo `AgoraService`
  - Implement `generateRtcToken(channelName, uid, role)`
  - GET `/api/agora/token` - Generate token
- [ ] **Task 5.1.3**: Room-Agora Integration
  - Mỗi room có unique channelName
  - Trả token khi user join room
  - Role: Publisher (nói) vs Subscriber (nghe)

### 5.2 Frontend Agora Integration

- [ ] **Task 5.2.1**: Agora Service
  - Tạo `AgoraService` class
  - Initialize engine
  - Join channel với token
  - Leave channel
  - Release resources
- [ ] **Task 5.2.2**: Mic Control Logic
  - Implement `muteLocalAudio()`
  - Implement `unmuteLocalAudio()`
  - **Member không có quyền tự unmute**
  - Monitor có thể unmute bất kỳ ai
- [ ] **Task 5.2.3**: Audio Events Handling
  - Listen `onUserJoined`
  - Listen `onUserOffline`
  - Listen `onAudioVolumeIndication` (hiển thị ai đang nói)
  - Update UI realtime
- [ ] **Task 5.2.4**: Permission Handling
  - Request microphone permission (iOS/Android)
  - Handle permission denied
  - Show user guidance

---

## Phase 6️⃣: Socket.IO Realtime (Tuần 4)

### 6.1 Backend WebSocket

- [ ] **Task 6.1.1**: Setup Socket.IO Gateway
  - Tạo `RoomGateway` với `@WebSocketGateway()`
  - Handle connection/disconnection
  - Authenticate socket connections (JWT)
- [ ] **Task 6.1.2**: Room Events
  - `room:join` - User join phòng
  - `room:leave` - User rời phòng
  - `room:member-list` - Gửi list members
  - Emit to all users in room
- [ ] **Task 6.1.3**: Mic Control Events
  - `monitor:mute-user` - Monitor mute user
  - `monitor:unmute-user` - Monitor unmute user
  - `member:mic-status` - Broadcast mic status
  - Validate monitor permission
- [ ] **Task 6.1.4**: Topic Events
  - `room:topic-changed` - Đổi chủ đề
  - `room:topic-list` - List topics
  - Chỉ monitor mới đổi được topic

### 6.2 Frontend WebSocket

- [ ] **Task 6.2.1**: Socket Service
  - Setup `socket_io_client`
  - Connect với JWT token
  - Handle connection states
  - Auto reconnect
- [ ] **Task 6.2.2**: Listen Room Events
  - Listen `room:member-list` → update UI
  - Listen `room:user-joined` → show notification
  - Listen `room:user-left` → remove from UI
- [ ] **Task 6.2.3**: Listen Mic Events
  - Listen `monitor:mute-user` → call Agora mute
  - Listen `monitor:unmute-user` → call Agora unmute
  - Listen `member:mic-status` → update icons
  - **Enforce member không tự unmute**
- [ ] **Task 6.2.4**: Emit Events
  - Emit `room:join` khi vào phòng
  - Emit `room:leave` khi rời phòng
  - Monitor emit `monitor:mute-user`
  - Monitor emit `monitor:unmute-user`

---

## Phase 7️⃣: Monitor Controls & UI (Tuần 4-5)

### 7.1 Monitor Dashboard

- [ ] **Task 7.1.1**: Monitor UI trong Room Screen
  - Hiển thị "You are Monitor" badge
  - List members với toggle mute button
  - Nút "Mute All" / "Unmute All"
  - Topic selector/creator
- [ ] **Task 7.1.2**: Member Control Panel
  - Mỗi member có nút Mute/Unmute
  - Icon hiển thị trạng thái mic
  - Disable nút nếu không phải monitor
- [ ] **Task 7.1.3**: Topic Management
  - Dropdown chọn topic
  - Nút "Change Topic"
  - Hiển thị current topic cho all members
  - History topics

### 7.2 Member UI

- [ ] **Task 7.2.1**: Member View
  - View-only mic status
  - Không có nút tự unmute
  - Hiển thị "Mic controlled by Monitor"
  - Notification khi được unmute
- [ ] **Task 7.2.2**: Speaking Indicator
  - Hiển thị ai đang nói (animated icon)
  - Volume indicator
  - Highlight active speaker

---

## Phase 8️⃣: Advanced Features (Tuần 5)

### 8.1 Additional Features

- [ ] **Task 8.1.1**: Raise Hand Feature
  - Member có thể raise hand
  - Monitor nhìn thấy raise hand requests
  - Monitor approve/deny
- [ ] **Task 8.1.2**: Speaking Timer
  - Track thời gian nói của từng member
  - Hiển thị total speaking time
  - Auto mute khi hết time limit
- [ ] **Task 8.1.3**: Room Topics Library
  - Tạo database topics theo level
  - API lấy random topic
  - Categorize: A2, B1, B2, C1
- [ ] **Task 8.1.4**: User Profile
  - View profile
  - Upload avatar
  - Stats: total speaking minutes
  - Rooms joined history

### 8.2 Notifications

- [ ] **Task 8.2.1**: In-app Notifications
  - "You can speak now" khi được unmute
  - "Your mic was muted" khi bị mute
  - "New user joined"
- [ ] **Task 8.2.2**: Push Notifications (Optional)
  - Setup Firebase Cloud Messaging
  - Send notification khi được mời vào phòng

---

## Phase 9️⃣: Testing & Quality (Tuần 5-6)

### 9.1 Backend Testing

- [ ] **Task 9.1.1**: Unit Tests
  - Test AuthService
  - Test RoomService
  - Test AgoraService
  - Coverage > 70%
- [ ] **Task 9.1.2**: Integration Tests
  - Test room creation flow
  - Test join/leave flow
  - Test mute/unmute flow
- [ ] **Task 9.1.3**: E2E Tests
  - Test complete user journey
  - Test socket events

### 9.2 Frontend Testing

- [ ] **Task 9.2.1**: Widget Tests
  - Test login screen
  - Test room list
  - Test room screen
- [ ] **Task 9.2.2**: Integration Tests
  - Test auth flow
  - Test room creation
  - Test voice connection

### 9.3 Manual Testing

- [ ] **Task 9.3.1**: Test Scenarios
  - 2 users: 1 monitor, 1 member
  - Monitor mute/unmute member
  - Member không thể tự unmute
  - Voice quality test
  - Reconnection test
- [ ] **Task 9.3.2**: Edge Cases
  - Mất kết nối internet
  - Kill app và mở lại
  - Monitor rời phòng
  - Exceed max members

---

## Phase 🔟: Deployment (Tuần 6)

### 10.1 Backend Deployment

- [ ] **Task 10.1.1**: Prepare for Production
  - Environment variables
  - Database migration scripts
  - CORS configuration
  - Rate limiting
- [ ] **Task 10.1.2**: Deploy Backend
  - Options: Heroku, Railway, AWS, DigitalOcean
  - Setup PostgreSQL production
  - Setup SSL
  - Health check endpoint
- [ ] **Task 10.1.3**: Deploy Database
  - Production database setup
  - Backup strategy
  - Migration script

### 10.2 Frontend Deployment

- [ ] **Task 10.2.1**: Build Flutter App
  - Android: `flutter build apk --release`
  - iOS: `flutter build ios --release`
- [ ] **Task 10.2.2**: App Store Submission (iOS)
  - Apple Developer Account
  - Screenshots, description
  - Submit for review
- [ ] **Task 10.2.3**: Google Play Submission (Android)
  - Google Play Console
  - Screenshots, description
  - Submit for review

### 10.3 Documentation

- [ ] **Task 10.3.1**: API Documentation
  - Swagger/OpenAPI
  - Endpoint descriptions
  - Example requests/responses
- [ ] **Task 10.3.2**: User Guide
  - How to create room
  - How to use monitor features
  - Troubleshooting

---

## 📊 Summary Checklist

### Must-Have (MVP)

- ✅ User authentication (register/login)
- ✅ Create/join/leave room
- ✅ Monitor role & permissions
- ✅ Agora voice communication
- ✅ Mute/unmute control (monitor only)
- ✅ Socket.IO realtime sync
- ✅ Basic UI/UX

### Nice-to-Have

- ⭐ Raise hand
- ⭐ Speaking timer
- ⭐ Topics library
- ⭐ User statistics
- ⭐ Push notifications

### Future Enhancements

- 🚀 Recording sessions
- 🚀 AI speech evaluation
- 🚀 Multi-language support
- 🚀 Premium features

---

## ⏱ Estimated Timeline

| Phase    | Duration | Tasks             |
| -------- | -------- | ----------------- |
| Phase 1  | 3-5 days | Setup             |
| Phase 2  | 2-3 days | Database          |
| Phase 3  | 3-4 days | Authentication    |
| Phase 4  | 4-5 days | Room Management   |
| Phase 5  | 5-7 days | Agora Voice       |
| Phase 6  | 4-5 days | Socket.IO         |
| Phase 7  | 3-4 days | Monitor/Member UI |
| Phase 8  | 5-7 days | Advanced Features |
| Phase 9  | 5-7 days | Testing           |
| Phase 10 | 3-5 days | Deployment        |

**Total: 6-8 tuần** (cho 1 developer full-time)

---

## 🎯 Success Criteria

1. ✅ User có thể tạo tài khoản và đăng nhập
2. ✅ User có thể tạo phòng và trở thành Monitor
3. ✅ User khác có thể join phòng và nghe
4. ✅ Monitor có thể mute/unmute bất kỳ member nào
5. ✅ Member **KHÔNG THỂ** tự bật mic
6. ✅ Voice realtime hoạt động mượt mà
7. ✅ Socket.IO sync trạng thái realtime
8. ✅ UI/UX thân thiện, dễ sử dụng

---

**📝 Note**: Task list này có thể điều chỉnh dựa trên feedback và yêu cầu thực tế trong quá trình phát triển.

**🚀 Ready to start coding? Hãy phê duyệt để bắt đầu Phase 1!**
