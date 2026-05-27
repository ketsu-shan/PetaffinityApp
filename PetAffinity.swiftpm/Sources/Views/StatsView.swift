import SwiftUI

struct StatsView: View {
    @State private var selectedPeriod = 0 // 0: Month, 1: Year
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
                    
                    Text("统计分析")
                        .font(.system(size: 18, weight: .bold))
                    
                    Spacer()
                }
                .padding(.horizontal)
                .padding(.top, 12)
                
                // Period Picker
                HStack {
                    Picker("Period", selection: $selectedPeriod) {
                        Text("月度").tag(0)
                        Text("年度").tag(1)
                    }
                    .pickerStyle(SegmentedPickerStyle())
                    .padding(.horizontal)
                }
                
                // Summary Card
                VStack(alignment: .leading, spacing: 24) {
                    HStack {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("本月总支出")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(Color.black.opacity(0.6))
                            Text("¥3,480.00")
                                .font(.system(size: 36, weight: .black))
                        }
                        
                        Spacer()
                        
                        HStack(spacing: 4) {
                            Image(systemName: "arrow.up.right")
                            Text("较上月增长 12%")
                        }
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(AppTheme.onSurface)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(AppTheme.primaryDim.opacity(0.4))
                        .cornerRadius(20)
                    }
                    
                    HStack(spacing: 24) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("预算剩余")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundColor(.gray)
                            Text("¥1,520.00")
                                .font(.system(size: 18, weight: .black))
                        }
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("日均支出")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundColor(.gray)
                            Text("¥116.00")
                                .font(.system(size: 18, weight: .black))
                        }
                        
                        Spacer()
                    }
                }
                .padding(32)
                .background(Color.white)
                .cornerRadius(32)
                .shadow(color: Color.black.opacity(0.02), radius: 20)
                .padding(.horizontal)
                
                // Spending Breakdown
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        Text("支出分类占比")
                            .font(.system(size: 18, weight: .bold))
                        Spacer()
                        Text("详细分类")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.gray)
                    }
                    .padding(.horizontal)
                    
                    HStack(spacing: 24) {
                        // Simple Pie Chart
                        SimplePieChart(data: [0.45, 0.25, 0.15, 0.15])
                            .frame(width: 120, height: 120)
                        
                        VStack(alignment: .leading, spacing: 12) {
                            LegendRow(color: .green, label: "食饮", percent: 45)
                            LegendRow(color: .orange, label: "医疗", percent: 25)
                            LegendRow(color: .blue, label: "用品", percent: 15)
                            LegendRow(color: .purple, label: "服务", percent: 15)
                        }
                    }
                    .padding(.horizontal)
                }
                
                // Spending Trend
                VStack(alignment: .leading, spacing: 16) {
                    Text("支出趋势 (近 6 个月)")
                        .font(.system(size: 18, weight: .bold))
                        .padding(.horizontal)
                    
                    HStack(alignment: .bottom, spacing: 12) {
                        ForEach(0..<6) { i in
                            VStack(spacing: 8) {
                                RoundedRectangle(cornerRadius: 6)
                                    .fill(i == 5 ? AppTheme.primary : AppTheme.primaryDim.opacity(0.4))
                                    .frame(width: 32, height: CGFloat.random(in: 40...100))
                                Text("\(i + 1)月")
                                    .font(.system(size: 10, weight: .bold))
                                    .foregroundColor(.gray)
                            }
                        }
                    }
                    .padding(.horizontal)
                    .frame(maxWidth: .infinity, alignment: .center)
                }
                
                // Ranking
                VStack(alignment: .leading, spacing: 20) {
                    Text("支出排行榜 (TOP 3)")
                        .font(.system(size: 18, weight: .bold))
                        .padding(.horizontal)
                    
                    ForEach(store.expenses.prefix(3)) { expense in
                        TransactionRow(
                            expense: expense,
                            petName: store.pets.first?.name ?? "",
                            onDelete: { /* no delete in stats view */ },
                            onTap: { /* no tap action in stats view */ }
                        )
                    }
                    .padding(.horizontal)
                }
                
                Spacer(minLength: 120)
            }
        }
        .background(Color(hex: "F8FAF8").ignoresSafeArea())
    }
}

struct LegendRow: View {
    let color: Color
    let label: String
    let percent: Int
    
    var body: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)
            Text(label)
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(.gray)
            Spacer()
            Text("\(percent)%")
                .font(.system(size: 12, weight: .black))
        }
    }
}

struct SimplePieChart: View {
    let data: [Double]
    let colors: [Color] = [.green, .orange, .blue, .purple]
    
    var body: some View {
        ZStack {
            ForEach(0..<data.count, id: \.self) { i in
                Circle()
                    .trim(from: startFraction(for: i), to: endFraction(for: i))
                    .stroke(colors[i], lineWidth: 20)
            }
            
            VStack {
                Text("最大支出")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(.gray)
                Text("食物")
                    .font(.system(size: 14, weight: .black))
                    .foregroundColor(AppTheme.onSurface)
            }
        }
    }
    
    private func startFraction(for index: Int) -> CGFloat {
        data.prefix(index).reduce(0, +)
    }
    
    private func endFraction(for index: Int) -> CGFloat {
        data.prefix(index + 1).reduce(0, +)
    }
}
