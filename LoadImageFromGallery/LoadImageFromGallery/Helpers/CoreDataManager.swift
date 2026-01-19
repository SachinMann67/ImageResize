//
//  CoreDataManager.swift
//  LoadImageFromGallery
//
//  Created by Sachin Mann on 2026-01-19.
//

import CoreData


final class CoreDataManager {
    static let shared = CoreDataManager()
    private init() {}

    lazy var persistentContainer: NSPersistentContainer = {
        let container = NSPersistentContainer(name: "ImageResizeApp")
        container.loadPersistentStores { storeDescription, error in
            if let error = error {
                fatalError("Unresolved error \(error)")
            }
        }
        return container
    }()

    var context: NSManagedObjectContext { persistentContainer.viewContext }

    func saveContext() {
        guard context.hasChanges else { return }
        do {
            try context.save()
        } catch {
            print("Core Data Save Error: \(error)")
        }
    }

    func fetchSavedImages() -> [SavedImage] {
        let request: NSFetchRequest<SavedImage> = SavedImage.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: false)]
        return (try? context.fetch(request)) ?? []
    }
}
