//
//  ContentView.swift
//  coreapi_test1
//
//  Created by BitDegree on 12/02/26.
//

import SwiftUI
import CoreData

struct ContentView: View {
    var body: some View {
        NavigationStack {
            VStack(spacing: 25) {
                NavigationLink(destination: MenuView()) {
                    Text("Menu").font(.headline).frame(maxWidth: .infinity)
                        .padding().background(Color.blue).foregroundColor(.white).cornerRadius(10)
                }
                
                NavigationLink(destination: FavoritedMenuView()) {
                    Text("Favorited Menu").font(.headline).frame(maxWidth: .infinity)
                        .padding().background(Color.blue).foregroundColor(.white).cornerRadius(10)
                }
            }
            .padding(40)
            .navigationTitle("Main Store")
        }
    }
}

