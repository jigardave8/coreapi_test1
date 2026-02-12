//
//  MenuView.swift
//  coreapi_test1
//
//  Created by BitDegree on 12/02/26.
//

import SwiftUI
import Foundation
import CoreData

struct MenuView: View {
    @State private var categories: [String] = []
    @State private var selectedCat = ""
    @State private var meals: [[String: String]] = [] // Simple dictionary to store results
    
    var body: some View {
        VStack {
            // 1.1 Horizontal Category Scroll
            ScrollView(.horizontal, showsIndicators: false) {
                HStack {
                    ForEach(categories, id: \.self) { cat in
                        Button(cat) {
                            selectedCat = cat
                            fetchMeals()
                        }
                        .padding(10).background(selectedCat == cat ? Color.orange : Color.gray.opacity(0.2))
                        .cornerRadius(8)
                    }
                }.padding()
            }
            
            // 1.2 Vertical Grid of Meals
            ScrollView {
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())]) {
                    ForEach(meals, id: \.self) { meal in
                        NavigationLink(destination: MealDetailView(mealData: meal)) {
                            VStack {
                                AsyncImage(url: URL(string: meal["strMealThumb"] ?? "")) { $0.resizable().scaledToFit() } placeholder: { ProgressView() }
                                    .frame(height: 120).cornerRadius(10)
                                Text(meal["strMeal"] ?? "").font(.caption).bold().lineLimit(1)
                            }.padding().background(Color.white).cornerRadius(15).shadow(radius: 2)
                        }
                    }
                }.padding()
            }
        }
        .onAppear { fetchCategories() }
    }

    func fetchCategories() {
        guard let url = URL(string: "https://www.themealdb.com/api/json/v1/1/categories.php") else { return }
        URLSession.shared.dataTask(with: url) { data, _, _ in
            if let data = data, let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let cats = json["categories"] as? [[String: Any]] {
                DispatchQueue.main.async {
                    self.categories = cats.compactMap { $0["strCategory"] as? String }
                    self.selectedCat = categories.first ?? ""
                    fetchMeals()
                }
            }
        }.resume()
    }

    func fetchMeals() {
        let url = URL(string: "https://www.themealdb.com/api/json/v1/1/filter.php?c=\(selectedCat)")!
        URLSession.shared.dataTask(with: url) { data, _, _ in
            if let data = data, let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let items = json["meals"] as? [[String: String]] {
                DispatchQueue.main.async { self.meals = items }
            }
        }.resume()
    }
}
