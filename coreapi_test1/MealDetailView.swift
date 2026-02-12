//
//  MealDetailView.swift
//  coreapi_test1
//
//  Created by BitDegree on 12/02/26.
//


import SwiftUI
import Foundation
import CoreData

struct MealDetailView: View {
    let mealData: [String: String]
    @State private var instructions = ""
    @State private var review = ""
    @State private var isFav = false
    
    @Environment(\.managedObjectContext) var moc
    @Environment(\.dismiss) var dismiss // Useful for navigation stability

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 15) {
                // 1. FIXED IMAGE FRAME
                AsyncImage(url: URL(string: mealData["strMealThumb"] ?? "")) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable() // Crucial for sizing
                            .scaledToFill()
                            .frame(height: 250)
                            .clipped() // Keeps it inside the box
                    case .failure:
                        Image(systemName: "photo")
                            .frame(height: 250)
                    default:
                        ProgressView()
                            .frame(height: 250)
                    }
                }
                .frame(maxWidth: .infinity)
                .background(Color.gray.opacity(0.1))
                .cornerRadius(12)
                .padding(.horizontal)

                // 2. HEADER: NAME + HEART
                HStack(alignment: .top) {
                    Text(mealData["strMeal"] ?? "")
                        .font(.largeTitle)
                        .bold()
                        .fixedSize(horizontal: false, vertical: true) // Prevents cutting off name
                    
                    Spacer()
                    
                    Button {
                        isFav.toggle()
                        saveData()
                    } label: {
                        Image(systemName: isFav ? "heart.fill" : "heart")
                            .foregroundColor(.red)
                            .font(.system(size: 28))
                            .padding(8)
                            .background(Circle().fill(Color.white).shadow(radius: 2))
                    }
                }
                .padding(.horizontal)

                // 3. INSTRUCTIONS BOX
                VStack(alignment: .leading, spacing: 8) {
                    Text("Cooking Instructions")
                        .font(.headline)
                        .foregroundColor(.blue)
                    
                    Text(instructions.isEmpty ? "Loading details..." : instructions)
                        .font(.body)
                        .lineSpacing(5)
                }
                .padding()
                .background(Color.white)
                .cornerRadius(12)
                .shadow(color: .black.opacity(0.05), radius: 5)
                .padding(.horizontal)
                
                Divider().padding(.vertical)

                // 4. REVIEW BOX (Task 1.3 requirement)
                VStack(alignment: .leading, spacing: 10) {
                    Text("Your Personal Review")
                        .font(.headline)
                    
                    TextField("Tell us what you think...", text: $review, axis: .vertical) // axis vertical for multiline
                        .padding()
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(10)
                        .lineLimit(3...6)

                    Button(action: saveData) {
                        Text("Save Feedback")
                            .bold()
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                    }
                }
                .padding()
                .background(Color.gray.opacity(0.05))
                .cornerRadius(15)
                .padding(.horizontal)
                
                Spacer(minLength: 50) // Ensures user can scroll to see button
            }
        }
        .navigationTitle("Detail")
        .navigationBarTitleDisplayMode(.inline) // Stops the jumpy flashing
        .onAppear {
            loadLocal()
            fetchFullDetail()
        }
    }

    // Logic remains same, ensures primary key match
    func saveData() {
        let id = mealData["idMeal"] ?? ""
        let request: NSFetchRequest<MealEntity> = MealEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", id)
        
        let entity = (try? moc.fetch(request).first) ?? MealEntity(context: moc)
        entity.id = id
        entity.name = mealData["strMeal"]
        entity.image = mealData["strMealThumb"]
        entity.review = review
        entity.isFavorite = isFav
        
        try? moc.save()
    }

    func loadLocal() {
        let id = mealData["idMeal"] ?? ""
        let request: NSFetchRequest<MealEntity> = MealEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", id)
        if let saved = try? moc.fetch(request).first {
            self.review = saved.review ?? ""
            self.isFav = saved.isFavorite
        }
    }

    func fetchFullDetail() {
        let id = mealData["idMeal"] ?? ""
        let urlString = "https://www.themealdb.com/api/json/v1/1/lookup.php?i=\(id)"
        guard let url = URL(string: urlString) else { return }
        
        URLSession.shared.dataTask(with: url) { data, _, _ in
            if let data = data,
               let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let meals = json["meals"] as? [[String: Any]],
               let firstMeal = meals.first {
                DispatchQueue.main.async {
                    self.instructions = firstMeal["strInstructions"] as? String ?? "Instructions not found."
                }
            }
        }.resume()
    }
}
