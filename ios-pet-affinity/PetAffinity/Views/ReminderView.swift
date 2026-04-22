import SwiftUI

struct ReminderView: View {
    @ObservedObject var store: Store
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 32) {
                // Header
                HStack {
                    AsyncImage(url: URL(string: "https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d")) { image in
                        image.resizable().scaledToFill()
                    } placeholder: {
                        Color.gray.opacity(0.1)
                    }
                    .frame(width: 40, height: 40)
                    .clipShape(Circle())
                    
                    Spacer()
                    
                    Text("宠物提醒")
                        .font(.system(size: 18, weight: .bold))
                    
                    Spacer()
                    
                    HStack(spacing: 16) {
                        Image(systemName: "magnifyingglass")
                        Image(systemName: "bell")
                    }
                    .font(.system(size: 20, weight: .medium))
                    .foregroundColor(.black)
                }
                .padding(.horizontal)
                .padding(.top, 12)
                
                // Countdown and Progress
                HStack(spacing: 16) {
                    // Left Count Card
                    VStack(alignment: .leading, spacing: 12) {
                        Image(systemName: "bell.fill")
                            .font(.system(size: 24))
                            .foregroundColor(AppTheme.onSurface)
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("今日待办")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(AppTheme.onSurface.opacity(0.8))
                            Text("05")
                                .font(.system(size: 48, weight: .black))
                                .foregroundColor(AppTheme.onSurface)
                        }
                    }
                    .padding(32)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(AppTheme.primaryDim.opacity(0.4))
                    .cornerRadius(32)
                    
                    // Right Progress Cards
                    VStack(spacing: 16) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("已完成")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(.gray)
                            HStack(alignment: .bottom, spacing: 4) {
                                Text("12")
                                    .font(.system(size: 24, weight: .bold))
                                Text("+3 今日")
                                    .font(.system(size: 10, weight: .bold))
                                    .foregroundColor(.green)
                                    .padding(.bottom, 4)
                            }
                        }
                        .padding(20)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.white)
                        .cornerRadius(24)
                        .shadow(color: Color.black.opacity(0.02), radius: 10)
                        
                        VStack(alignment: .leading, spacing: 12) {
                            Text("任务进度")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(.black.opacity(0.7))
                            
                            ProgressView(value: 0.7)
                                .accentColor(AppTheme.primary)
                                .scaleEffect(x: 1, y: 1.5, anchor: .center)
                            
                            Text("还剩 2 个关键提醒")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundColor(.black.opacity(0.5))
                        }
                        .padding(20)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color(hex: "F1F8E9"))
                        .cornerRadius(24)
                    }
                }
                .padding(.horizontal)
                
                // Reminders List
                VStack(alignment: .leading, spacing: 20) {
                    HStack {
                        Text("待办事项")
                            .font(.system(size: 20, weight: .bold))
                        Spacer()
                        Text("查看全部")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.gray)
                    }
                    
                    ForEach(store.reminders) { reminder in
                        ReminderRow(reminder: reminder, pet: store.pets.first { $0.id == reminder.petId })
                    }
                }
                .padding(.horizontal)
                
                Spacer(minLength: 120)
            }
        }
        .background(Color(hex: "F8FAF8").ignoresSafeArea())
    }
}

struct ReminderRow: View {
    let reminder: Reminder
    let pet: Pet?
    
    var body: some View {
        VStack(spacing: 16) {
            HStack(spacing: 16) {
                Circle()
                    .fill(Color.gray.opacity(0.05))
                    .frame(width: 48, height: 48)
                    .overlay(
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(reminder.isCompleted ? .green : .gray.opacity(0.2))
                    )
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(reminder.title)
                        .font(.system(size: 16, weight: .bold))
                        .strikethrough(reminder.isCompleted)
                        .foregroundColor(reminder.isCompleted ? .gray : .black)
                    
                    HStack(spacing: 8) {
                        AsyncImage(url: URL(string: pet?.avatar ?? "")) { image in
                            image.resizable().scaledToFill()
                        } placeholder: {
                            Color.gray.opacity(0.1)
                        }
                        .frame(width: 20, height: 20)
                        .clipShape(Circle())
                        
                        Text(pet?.name ?? "未知宠物")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.gray)
                    }
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text(reminder.time)
                        .font(.system(size: 14, weight: .bold))
                    Text(reminder.priority == .high ? "紧急" : "常规")
                        .font(.system(size: 10, weight: .bold))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(reminder.priority == .high ? Color.red.opacity(0.1) : Color.gray.opacity(0.1))
                        .foregroundColor(reminder.priority == .high ? .red : .gray)
                        .cornerRadius(6)
                }
            }
            
            if !reminder.isCompleted {
                Button(action: {}) {
                    Text("标记已完成")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(AppTheme.primary)
                        .cornerRadius(12)
                }
            }
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(24)
        .shadow(color: Color.black.opacity(0.02), radius: 20, x: 0, y: 10)
    }
}
