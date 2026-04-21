import SwiftUI

// MARK: - 数据管理中心 (让保存功能生效)
class RecipeManager: ObservableObject {
    @Published var myRecipes: [Recipe] = [] // 用户自己添加的菜谱
    
    func addRecipe(name: String, ingredients: String, steps: String) {
        let newRecipe = Recipe(
            name: name,
            time: "自定义",
            difficulty: "记录",
            season: "春",
            ingredients: ingredients.components(separatedBy: "\n").filter { !$0.isEmpty },
            steps: steps.components(separatedBy: "\n").filter { !$0.isEmpty }
        )
        myRecipes.append(newRecipe)
    }
}

// MARK: - 菜谱模型
struct Recipe: Identifiable {
    let id = UUID()
    let name: String
    let time: String
    let difficulty: String
    let season: String
    let ingredients: [String]
    let steps: [String]
}

// 内置数据
let builtinRecipes = [
    Recipe(name: "油焖春笋", time: "20 min", difficulty: "简单", season: "春", 
           ingredients: ["春笋 500g", "生抽 2勺", "老抽 1勺", "冰糖 适量"],
           steps: ["春笋切段，焯水去涩", "热锅凉油，下笋煸炒至微黄", "加入调料，小火焖煮10分钟", "大火收汁出盘"]),
    Recipe(name: "腌笃鲜", time: "90 min", difficulty: "中等", season: "春",
           ingredients: ["春笋", "鲜肉", "咸肉", "百叶结"],
           steps: ["肉类切块焯水", "春笋切滚刀块", "所有食材入砂锅炖煮", "最后放入百叶结"])
]

// MARK: - 主入口
struct ContentView: View {
    @StateObject var manager = RecipeManager() // 全局管理数据
    
    var body: some View {
        TabView {
            HomeView()
                .tabItem { Label("首页", systemImage: "house") }
            
            SeasonalListView(selectedSeason: "春")
                .tabItem { Label("食材", systemImage: "leaf") }
            
            MyRecipesView()
                .tabItem { Label("我的", systemImage: "book") }
        }
        .environmentObject(manager) // 把数据传给所有页面
        .accentColor(Color(hex: "4A7C59"))
    }
}

// MARK: - 水彩呼吸背景组件 (参考图2)
struct WatercolorBackground: View {
    @State private var animate = false
    let color: Color
    
    var body: some View {
        ZStack {
            Color(hex: "F9F8F6").ignoresSafeArea()
            
            // 两个缓慢漂浮的淡色光晕
            Circle()
                .fill(color.opacity(0.12))
                .frame(width: 400, height: 400)
                .blur(radius: 80)
                .offset(x: animate ? 100 : -100, y: animate ? -150 : 150)
            
            Circle()
                .fill(color.opacity(0.08))
                .frame(width: 300, height: 300)
                .blur(radius: 60)
                .offset(x: animate ? -120 : 120, y: animate ? 100 : -100)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 10).repeatForever(autoreverses: true)) {
                animate = true
            }
        }
    }
}

// MARK: - 首页
struct HomeView: View {
    var body: some View {
        NavigationStack {
            ZStack {
                WatercolorBackground(color: Color(hex: "A8D5BA")) // 绿色的呼吸背景
                
                VStack(alignment: .leading, spacing: 30) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("四月 · 清明").font(.system(size: 14, design: .serif)).foregroundColor(.gray)
                        Text("春之味，在此时").font(.system(size: 28, weight: .medium, design: .serif))
                    }.padding(.horizontal, 24)
                    
                    NavigationLink(destination: RecipeDetailView(recipe: builtinRecipes[0])) {
                        FeaturedCard()
                    }.buttonStyle(PlainButtonStyle())
                    
                    VStack(alignment: .leading, spacing: 18) {
                        Text("顺应时节").font(.system(size: 18, weight: .medium, design: .serif)).padding(.horizontal, 24)
                        HStack(spacing: 15) {
                            NavigationLink(destination: SeasonalListView(selectedSeason: "春")) {
                                SeasonButton(name: "春", color: "A8D5BA", icon: "flower.tulip.fill")
                            }
                            SeasonButton(name: "夏", color: "F4D35E", icon: "sun.max.fill")
                            SeasonButton(name: "秋", color: "E8A87C", icon: "leaf.fill")
                            SeasonButton(name: "冬", color: "85A3B2", icon: "snowflake")
                        }.padding(.horizontal, 24)
                    }
                    Spacer()
                }.padding(.top, 20)
            }
        }
    }
}

// MARK: - 菜谱列表
struct SeasonalListView: View {
    let selectedSeason: String
    var body: some View {
        ZStack {
            WatercolorBackground(color: Color(hex: "D4A574"))
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text("\(selectedSeason)季菜谱").font(.system(size: 24, weight: .bold, design: .serif)).padding(.horizontal)
                    ForEach(builtinRecipes) { recipe in
                        NavigationLink(destination: RecipeDetailView(recipe: recipe)) {
                            RecipeRow(recipe: recipe)
                        }
                    }
                }.padding(.vertical)
            }
        }
    }
}

// MARK: - 我的菜谱 (逻辑增强版)
struct MyRecipesView: View {
    @EnvironmentObject var manager: RecipeManager
    @State private var showAddPage = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                WatercolorBackground(color: Color(hex: "85A3B2"))
                
                if manager.myRecipes.isEmpty {
                    ContentUnavailableView("暂无菜谱", systemImage: "book.closed", description: Text("记录一段属于你的厨房时光"))
                } else {
                    ScrollView {
                        VStack(spacing: 15) {
                            ForEach(manager.myRecipes) { recipe in
                                NavigationLink(destination: RecipeDetailView(recipe: recipe)) {
                                    RecipeRow(recipe: recipe)
                                }
                            }
                        }.padding()
                    }
                }
            }
            .navigationTitle("我的菜谱")
            .toolbar {
                Button(action: { showAddPage = true }) {
                    Image(systemName: "plus.circle.fill").font(.system(size: 22))
                }
            }
            .sheet(isPresented: $showAddPage) {
                AddRecipeView()
            }
        }
    }
}

// MARK: - 极简记录页 (逻辑增强版)
struct AddRecipeView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var manager: RecipeManager
    @State private var name = ""
    @State private var ingredients = ""
    @State private var steps = ""
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: "F9F8F6").ignoresSafeArea()
                Form {
                    Section("记录灵感") {
                        TextField("菜品名称", text: $name)
                        TextEditor(text: $ingredients)
                            .frame(height: 100)
                            .overlay(Text(ingredients.isEmpty ? "食材清单..." : "").foregroundColor(.gray.opacity(0.4)).padding(.top, 8).padding(.leading, 5), alignment: .topLeading)
                    }
                    Section("烹饪步骤") {
                        TextEditor(text: $steps).frame(height: 150)
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("新纪录")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("取消") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("完成") {
                        if !name.isEmpty {
                            manager.addRecipe(name: name, ingredients: ingredients, steps: steps)
                        }
                        dismiss()
                    }.fontWeight(.bold)
                }
            }
        }
    }
}

// MARK: - 菜谱详情页
struct RecipeDetailView: View {
    let recipe: Recipe
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Rectangle().fill(Color(hex: "E8F0E8")).frame(height: 300)
                    .overlay(Text("🌿").font(.system(size: 60)))
                
                VStack(alignment: .leading, spacing: 25) {
                    VStack(alignment: .leading, spacing: 10) {
                        Text(recipe.name).font(.system(size: 32, weight: .bold, design: .serif))
                        HStack {
                            Label(recipe.time, systemImage: "clock")
                            Label(recipe.difficulty, systemImage: "chart.bar")
                        }.font(.subheadline).foregroundColor(.secondary)
                    }
                    Divider()
                    VStack(alignment: .leading, spacing: 15) {
                        Text("食材准备").font(.headline)
                        ForEach(recipe.ingredients, id: \.self) { ing in
                            HStack { Circle().fill(Color(hex: "4A7C59")).frame(width: 6, height: 6); Text(ing) }
                        }
                    }
                    VStack(alignment: .leading, spacing: 20) {
                        Text("烹饪步骤").font(.headline)
                        ForEach(0..<recipe.steps.count, id: \.self) { index in
                            HStack(alignment: .top, spacing: 15) {
                                Text("\(index + 1)").font(.system(size: 24, weight: .bold, design: .serif)).foregroundColor(Color(hex: "4A7C59"))
                                Text(recipe.steps[index]).font(.system(size: 18)).lineSpacing(6)
                            }
                        }
                    }
                }.padding(24).background(Color(hex: "F9F8F6"))
            }
        }.ignoresSafeArea(edges: .top)
    }
}

// MARK: - 提取出来的行组件
struct RecipeRow: View {
    let recipe: Recipe
    var body: some View {
        HStack(spacing: 15) {
            RoundedRectangle(cornerRadius: 12).fill(Color(hex: "E8F0E8")).frame(width: 70, height: 70)
                .overlay(Image(systemName: "photo").foregroundColor(.gray))
            VStack(alignment: .leading, spacing: 5) {
                Text(recipe.name).font(.headline).foregroundColor(.primary)
                Text("\(recipe.time) · \(recipe.difficulty)").font(.caption).foregroundColor(.secondary)
            }
            Spacer(); Image(systemName: "star").foregroundColor(.gray)
        }
        .padding().background(Color.white.opacity(0.8)).cornerRadius(16).padding(.horizontal)
    }
}

// MARK: - 辅助组件 (不变)
struct FeaturedCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Rectangle().fill(Color(hex: "E8F0E8")).frame(height: 240)
                .overlay(Image(systemName: "leaf.fill").font(.system(size: 40)).foregroundColor(Color(hex: "4A7C59").opacity(0.4)))
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("本周精选：油焖春笋").font(.system(.headline, design: .serif))
                    Text("20分钟 · 简单 · 适宜清明").font(.subheadline).foregroundColor(.secondary)
                }
                Spacer(); Image(systemName: "chevron.right").foregroundColor(.secondary)
            }.padding(20).background(Color.white)
        }.cornerRadius(24).shadow(color: Color.black.opacity(0.04), radius: 12, x: 0, y: 8).padding(.horizontal, 24)
    }
}

struct SeasonButton: View {
    let name: String; let color: String; let icon: String
    var body: some View {
        VStack(spacing: 10) {
            ZStack {
                Circle().fill(Color(hex: color).opacity(0.15)).frame(width: 60, height: 60)
                Image(systemName: icon).foregroundColor(Color(hex: color))
            }
            Text(name).font(.system(size: 13)).foregroundColor(.secondary)
        }.frame(maxWidth: .infinity)
    }
}

extension Color {
    init(hex: String) {
        let scanner = Scanner(string: hex); var rgbValue: UInt64 = 0; scanner.scanHexInt64(&rgbValue)
        let r = Double((rgbValue & 0xff0000) >> 16) / 255.0; let g = Double((rgbValue & 0xff00) >> 8) / 255.0; let b = Double(rgbValue & 0xff) / 255.0
        self.init(red: r, green: g, blue: b)
    }
}
