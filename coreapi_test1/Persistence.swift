//
//  Persistence.swift
//  coreapi_test1
//
//  Created by BitDegree on 12/02/26.
//

import CoreData

struct PersistenceController {
    static let shared = PersistenceController()
    let container: NSPersistentContainer

    init() {
        // Must match your file name exactly
        container = NSPersistentContainer(name: "coreapi_test1")
        container.loadPersistentStores { _, error in
            if let error = error { fatalError("Error: \(error)") }
        }
    }
}



