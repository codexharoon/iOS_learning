//
//  Manager.swift
//  CoinScannerDemo
//
//  Created by haroon on 02/09/2025.
//

import Foundation
import CoreData
import UIKit

class Manager{
    static let shared = Manager()
    
    // MARK: - Core Data stack
    
    lazy var persistentContainer: NSPersistentContainer = {
        /*
         The persistent container for the application. This implementation
         creates and returns a container, having loaded the store for the
         application to it. This property is optional since there are legitimate
         error conditions that could cause the creation of the store to fail.
        */
        let container = NSPersistentContainer(name: "CoinScannerDemo")
        container.loadPersistentStores(completionHandler: { (storeDescription, error) in
            if let error = error as NSError? {
                // Replace this implementation with code to handle the error appropriately.
                // fatalError() causes the application to generate a crash log and terminate. You should not use this function in a shipping application, although it may be useful during development.
                 
                /*
                 Typical reasons for an error here include:
                 * The parent directory does not exist, cannot be created, or disallows writing.
                 * The persistent store is not accessible, due to permissions or data protection when the device is locked.
                 * The device is out of space.
                 * The store could not be migrated to the current model version.
                 Check the error message to determine what the actual problem was.
                 */
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        })
        return container
    }()
    
    
    // MARK: - Context shortcut
    
    var context : NSManagedObjectContext{
        return persistentContainer.viewContext
    }

    
    // MARK: - Core Data Saving support

    func saveContext () {
//        let context = persistentContainer.viewContext
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                // Replace this implementation with code to handle the error appropriately.
                // fatalError() causes the application to generate a crash log and terminate. You should not use this function in a shipping application, although it may be useful during development.
                let nserror = error as NSError
                fatalError("Unresolved error \(nserror), \(nserror.userInfo)")
            }
        }
    }
    
    
    // fetch all data
    
    func fetchAllCoinCollectionData() -> [CoinCollection]{
        do {
            let coinCollections = try context.fetch(CoinCollection.fetchRequest())
            
            return coinCollections
        }
        catch{
            print(error.localizedDescription)
            return []
        }
    }
    
    
    // add data
    
    func addCoinCollection(image : UIImage,coinData : AnalyzeCoinModel) -> CoinCollection{
        let coinCollection = CoinCollection(context: context)
        
        coinCollection.id = UUID()
        
        coinCollection.imageData = image.jpegData(compressionQuality: 0.4, )
        
        let analysis = coinData.analysis
        
        coinCollection.coinName = analysis.country
        
        coinCollection.country = analysis.country
        coinCollection.yearOfIssue = analysis.yearOfIssue
        coinCollection.coinType = analysis.coinType
        coinCollection.edgeType = analysis.edgeType
        coinCollection.alignment = analysis.alignment
        coinCollection.diameter = analysis.diameter
        
        coinCollection.inscription = analysis.obverse.inscription
        coinCollection.yearOfMinting = analysis.obverse.yearOfMinting
        
        coinCollection.monogram = analysis.reverse.monogram
        coinCollection.calligraphy = analysis.reverse.calligraphy
        
        coinCollection.history = analysis.history
        
        
        saveContext()
        
        return coinCollection
    }
    
    
    
    // remove data
    
    func removeCoinCollection(coinCollection : CoinCollection){
        context.delete(coinCollection)
        
        saveContext()
    }
    
    
    
    // get single data with uuid
    
    func getCoinCollection(uuid : UUID) -> CoinCollection? {
        let fetchRequest : NSFetchRequest<CoinCollection> = CoinCollection.fetchRequest()
        
        fetchRequest.predicate = NSPredicate(format: "%k == %@", "id" , uuid as CVarArg)
        
        fetchRequest.fetchLimit = 1
        
        do {
            let result = try context.fetch(fetchRequest)
            
            return result.first
        }
        catch {
            print("Error fetching data : \(error)")
            return nil
        }
    }
    
}
