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
    @State private var rating: Int = 0 // New Rating state
    @State private var isFav = false
    @State private var showSaveAlert = false // Success Feedback
    
    @Environment(\.managedObjectContext) var moc

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                
                // 1. FIXED IMAGE
                AsyncImage(url: URL(string: mealData["strMealThumb"] ?? "")) { phase in
                    if let image = phase.image {
                        image.resizable().scaledToFill().frame(height: 250).clipped()
                    } else {
                        Rectangle().fill(Color.gray.opacity(0.1)).frame(height: 250)
                            .overlay(ProgressView())
                    }
                }
                .cornerRadius(12).padding(.horizontal)

                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text(mealData["strMeal"] ?? "").font(.title).bold()
                        Spacer()
                        // HEART ICON
                        Button {
                            isFav.toggle()
                            saveData() // Autosave favorite status
                        } label: {
                            Image(systemName: isFav ? "heart.fill" : "heart")
                                .foregroundColor(.red).font(.title)
                        }
                    }

                    // 2. STAR RATING SYSTEM
                    HStack {
                        Text("Rating:").font(.headline)
                        ForEach(1...5, id: \.self) { index in
                            Image(systemName: index <= rating ? "star.fill" : "star")
                                .foregroundColor(.yellow)
                                .onTapGesture {
                                    rating = index
                                }
                        }
                    }
                }
                .padding(.horizontal)

                Divider().padding(.horizontal)

                // 3. INSTRUCTIONS
                VStack(alignment: .leading, spacing: 8) {
                    Text("Cooking Instructions").font(.headline).foregroundColor(.blue)
                    Text(instructions.isEmpty ? "Fetching recipe..." : instructions).font(.body)
                }.padding(.horizontal)

                // 4. REVIEW BOX
                VStack(alignment: .leading, spacing: 10) {
                    Text("Review this Meal").font(.headline)
                    TextEditor(text: $review)
                        .frame(height: 100)
                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.gray.opacity(0.3)))
                    
                    Button(action: {
                        saveData()
                        showSaveAlert = true // Visual confirmation!
                    }) {
                        Text("Save All Feedback")
                            .bold().frame(maxWidth: .infinity).padding()
                            .background(Color.blue).foregroundColor(.white).cornerRadius(10)
                    }
                }
                .padding()
                .background(Color.gray.opacity(0.05))
                .cornerRadius(15).padding(.horizontal)
            }
        }
        .navigationTitle("Details")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            loadLocal() // THIS "POPULATES" DATA ON OPEN
            fetchFullDetail()
        }
        .alert("Data Saved", isPresented: $showSaveAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("Your review and star rating have been synced locally.")
        }
    }

    // SAVING TO CORE DATA
    func saveData() {
        let id = mealData["idMeal"] ?? ""
        let request: NSFetchRequest<MealEntity> = MealEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", id)
        
        let entity: MealEntity
        if let existing = try? moc.fetch(request).first {
            entity = existing
        } else {
            entity = MealEntity(context: moc)
            entity.id = id
        }
        
        // Populate all attributes
        entity.name = mealData["strMeal"]
        entity.image = mealData["strMealThumb"]
        entity.review = review
        entity.rating = Int16(rating) // Saving stars
        entity.isFavorite = isFav
        
        try? moc.save()
        print("DEBUG: Saved \(entity.name ?? "") with rating \(entity.rating)")
    }

    // LOADING FROM CORE DATA (Requirement 1.3: Populate next time open)
    func loadLocal() {
        let id = mealData["idMeal"] ?? ""
        let request: NSFetchRequest<MealEntity> = MealEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", id)
        
        if let saved = try? moc.fetch(request).first {
            self.review = saved.review ?? ""
            self.isFav = saved.isFavorite
            self.rating = Int(saved.rating) // Populate Stars
            print("DEBUG: Loaded \(saved.name ?? "") with stars \(saved.rating)")
        }
    }

    func fetchFullDetail() {
        let id = mealData["idMeal"] ?? ""
        let url = URL(string: "https://www.themealdb.com/api/json/v1/1/lookup.php?i=\(id)")!
        URLSession.shared.dataTask(with: url) { data, _, _ in
            if let data = data, let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let m = (json["meals"] as? [[String: Any]])?.first {
                DispatchQueue.main.async { self.instructions = m["strInstructions"] as? String ?? "" }
            }
        }.resume()
    }
}
