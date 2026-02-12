//
//  FavoritedMenuView.swift
//  coreapi_test1
//
//  Created by BitDegree on 12/02/26.
//


import SwiftUI
import Foundation
import CoreData

struct FavoritedMenuView: View {
    // This MAGIC logic auto-fetches anything marked favorite from Core Data
    @FetchRequest(sortDescriptors: [], predicate: NSPredicate(format: "isFavorite == YES"))
    var favs: FetchedResults<MealEntity>
    @Environment(\.managedObjectContext) var moc

    var body: some View {
        List {
            ForEach(favs) { meal in
                HStack {
                    AsyncImage(url: URL(string: meal.image ?? "")).frame(width: 60, height: 60).cornerRadius(8)
                    VStack(alignment: .leading) {
                        Text(meal.name ?? "").bold()
                        Text(meal.review ?? "").font(.caption).foregroundColor(.secondary)
                    }
                    Spacer()
                    Button("Remove") {
                        meal.isFavorite = false
                        try? moc.save()
                    }.foregroundColor(.red).font(.caption)
                }
            }
        }.navigationTitle("Favorite List")
    }
}
