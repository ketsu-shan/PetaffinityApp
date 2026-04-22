import SwiftUI

struct PetDetailView: View {
    let pet: Pet
    var onBack: () -> Void
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Header
                HStack {
                    Button(action: onBack) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.black)
                            .padding(12)
                            .background(Color.white)
                            .clipShape(Circle())
                    }
                    Spacer()
                    Text("宠物详情")
                        .font(.system(size: 18, weight: .bold))
                    Spacer()
                    Button(action: {}) {
                        Image(systemName: "square.and.arrow.up")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.black)
                            .padding(12)
                            .background(Color.white)
                            .clipShape(Circle())
                    }
                }
                .padding(.horizontal)
                .padding(.top, 12)
                
                // Hero Section
                VStack(spacing: 16) {
                    ZStack {
                        // Organic Shape Background
                        WavyShape()
                            .fill(AppTheme.primaryDim.opacity(0.3))
                            .frame(width: 240, height: 240)
                            .rotationEffect(.degrees(15))
                        
                        AsyncImage(url: URL(string: pet.avatar)) { image in
                            image.resizable().scaledToFill()
                        } placeholder: {
                            Color.gray.opacity(0.1)
                        }
                        .frame(width: 200, height: 200)
                        .clipShape(WavyShape())
                        .overlay(WavyShape().stroke(Color.white, lineWidth: 6))
                        .shadow(color: Color.black.opacity(0.1), radius: 30, x: 0, y: 15)
                    }
                    
                    VStack(spacing: 4) {
                        Text(pet.name)
                            .font(.system(size: 32, weight: .black))
                        HStack(spacing: 8) {
                            Text(pet.breed)
                                .font(.system(size: 12, weight: .bold))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 4)
                                .background(AppTheme.primaryDim.opacity(0.4))
                                .cornerRadius(8)
                            Text("2岁4个月")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(.gray)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 4)
                                .background(Color.gray.opacity(0.1))
                                .cornerRadius(8)
                        }
                    }
                }
                
                // Health Records
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        Text("健康档案")
                            .font(.system(size: 18, weight: .bold))
                        Spacer()
                        Text("查看详情报告")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(AppTheme.primary)
                    }
                    
                    VStack(spacing: 16) {
                        // Weight Card
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("当前体重")
                                        .font(.system(size: 12))
                                        .foregroundColor(.gray)
                                    Text("\(pet.weight, specifier: "%.1f") kg")
                                        .font(.system(size: 24, weight: .heavy))
                                }
                                Spacer()
                                Image(systemName: "activity")
                                    .foregroundColor(.white)
                                    .padding(10)
                                    .background(AppTheme.primary)
                                    .cornerRadius(12)
                            }
                            
                            // Simple Weight Chart
                            HStack(alignment: .bottom, spacing: 4) {
                                ForEach(0..<10) { i in
                                    Rectangle()
                                        .fill(AppTheme.primary.opacity(Double(i + 1) / 10))
                                        .frame(width: 25, height: CGFloat.random(in: 30...60))
                                        .cornerRadius(4)
                                }
                            }
                            .frame(height: 80)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .padding(20)
                        .background(Color.white)
                        .cornerRadius(24)
                        .shadow(color: Color.black.opacity(0.02), radius: 20, x: 0, y: 10)
                        
                        // Status Grid
                        HStack(spacing: 16) {
                            StatusCard(icon: "stethoscope", title: "绝育状态", value: pet.isNeutered ? "已绝育" : "未绝育", color: .purple)
                            StatusCard(icon: "medical.thermometer", title: "过往病史", value: pet.medicalHistory, color: .orange)
                        }
                    }
                }
                .padding(.horizontal)
                
                // Description
                VStack(alignment: .leading, spacing: 12) {
                    Text("档案描述")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.gray)
                    Text(pet.description)
                        .font(.system(size: 14, weight: .medium))
                        .lineSpacing(6)
                        .foregroundColor(Color.black.opacity(0.7))
                        .padding(20)
                        .background(Color.gray.opacity(0.05))
                        .cornerRadius(20)
                }
                .padding(.horizontal)
                
                // Action Buttons
                VStack(spacing: 12) {
                    Button(action: {}) {
                        HStack {
                            Image(systemName: "pencil")
                            Text("修改信息")
                        }
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(AppTheme.primary)
                        .cornerRadius(20)
                    }
                    
                    Button(action: {}) {
                        Text("删除宠物档案")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.red)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(Color.red.opacity(0.05))
                            .cornerRadius(20)
                    }
                }
                .padding(.horizontal)
                .padding(.top, 12)
                
                Spacer(minLength: 40)
            }
        }
        .background(Color(hex: "F8FAF8").ignoresSafeArea())
    }
}

struct StatusCard: View {
    let icon: String
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(systemName: icon)
                .padding(10)
                .background(color.opacity(0.1))
                .foregroundColor(color)
                .cornerRadius(12)
            
            Text(title)
                .font(.system(size: 12))
                .foregroundColor(.gray)
            
            Text(value)
                .font(.system(size: 14, weight: .bold))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(Color.white)
        .cornerRadius(24)
        .shadow(color: Color.black.opacity(0.02), radius: 20, x: 0, y: 10)
    }
}

struct WavyShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let width = rect.width
        let height = rect.height
        
        path.move(to: CGPoint(x: 0.1 * width, y: 0.2 * height))
        path.addCurve(to: CGPoint(x: 0.9 * width, y: 0.1 * height),
                      control1: CGPoint(x: 0.4 * width, y: -0.1 * height),
                      control2: CGPoint(x: 0.6 * width, y: 0.1 * height))
        path.addCurve(to: CGPoint(x: width, y: 0.8 * height),
                      control1: CGPoint(x: 1.1 * width, y: 0.4 * height),
                      control2: CGPoint(x: 0.9 * width, y: 0.6 * height))
        path.addCurve(to: CGPoint(x: 0.2 * width, y: height),
                      control1: CGPoint(x: 0.8 * width, y: 1.1 * height),
                      control2: CGPoint(x: 0.5 * width, y: 0.9 * height))
        path.addCurve(to: CGPoint(x: 0.1 * width, y: 0.2 * height),
                      control1: CGPoint(x: -0.1 * width, y: 0.6 * height),
                      control2: CGPoint(x: -0.0 * width, y: 0.4 * height))
        
        return path
    }
}
