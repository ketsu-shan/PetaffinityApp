import SwiftUI

struct DiaryView: View {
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
                    
                    HStack(spacing: 16) {
                        Image(systemName: "magnifyingglass")
                        Image(systemName: "bell")
                    }
                    .font(.system(size: 20, weight: .medium))
                    .foregroundColor(.black)
                }
                .padding(.horizontal)
                .padding(.top, 12)
                
                // Timeline
                VStack(spacing: 40) {
                    ForEach(Array(store.diaries.enumerated()), id: \.offset) { idx, entry in
                        DiaryTimelineRow(entry: entry, isToday: idx == 0, pet: store.pets.first { $0.id == entry.petId })
                    }
                }
                .padding(.horizontal)
                
                Spacer(minLength: 120)
            }
        }
        .background(Color(hex: "F8FAF8").ignoresSafeArea())
    }
}

struct DiaryTimelineRow: View {
    let entry: DiaryEntry
    let isToday: Bool
    let pet: Pet?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Day Header
            HStack {
                Circle()
                    .fill(isToday ? AppTheme.primary : Color.gray.opacity(0.2))
                    .frame(width: 12, height: 12)
                    .overlay(
                        Circle().stroke(Color.white, lineWidth: 4)
                    )
                
                Text(isToday ? "今天" : "昨天")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(isToday ? .black : .gray)
                
                Spacer()
            }
            .background(
                Rectangle()
                    .fill(Color.gray.opacity(0.1))
                    .frame(width: 2)
                    .offset(x: 5, y: 10)
            )
            
            // Content Card
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text("# \(pet?.name ?? "未知宠物")")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(AppTheme.onSurface)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(AppTheme.primaryDim.opacity(0.4))
                        .cornerRadius(6)
                    
                    HStack(spacing: 4) {
                        Image(systemName: "mappin")
                        Text(entry.location)
                    }
                    .font(.system(size: 10))
                    .foregroundColor(.gray)
                    
                    Spacer()
                    
                    Text(entry.time)
                        .font(.system(size: 10))
                        .foregroundColor(.gray)
                }
                
                Text(entry.content)
                    .font(.system(size: 14, weight: .medium))
                    .lineSpacing(6)
                    .foregroundColor(Color.black.opacity(0.8))
                
                // Image Grid
                if !entry.images.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        if entry.images.count == 1 {
                            AsyncImage(url: URL(string: entry.images[0])) { image in
                                image.resizable().scaledToFill()
                            } placeholder: {
                                Color.gray.opacity(0.1)
                            }
                            .frame(maxWidth: .infinity)
                            .aspectRatio(16/9, contentMode: .fill)
                            .cornerRadius(12)
                            .clipped()
                        } else {
                            HStack(spacing: 8) {
                                ForEach(entry.images, id: \.self) { img in
                                    AsyncImage(url: URL(string: img)) { image in
                                        image.resizable().scaledToFill()
                                    } placeholder: {
                                        Color.gray.opacity(0.1)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .aspectRatio(1, contentMode: .fill)
                                    .cornerRadius(12)
                                    .clipped()
                                }
                            }
                        }
                    }
                }
            }
            .padding(.leading, 32)
        }
    }
}
