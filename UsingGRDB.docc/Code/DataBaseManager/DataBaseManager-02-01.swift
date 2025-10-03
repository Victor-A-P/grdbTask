import Foundation
import GRDB

class DatabaseManager
{
    // Singleton - Una sola instancia para toda la aplicación que
    //             se puede acceder globalmente
    static let shared = DatabaseManager()
    
    // La conexión a nuestra base de datos SQLite
    private var dbWriter: DatabaseWriter
    
    private init()
    {
        // Configuramos dónde queremos guardar nuestra base de datos
        let fileManager = FileManager.default
        let folderURL = try! fileManager
            .url(for: .applicationSupportDirectory,
                 in: .userDomainMask,
                 appropriateFor: nil,
                 create: true)
            .appendingPathComponent("Database", isDirectory: true)
        
        // Creamos la carpeta si no existe
        try! fileManager.createDirectory(at: folderURL,
                                         withIntermediateDirectories: true)
        
        // Definimos la ruta completa al archivo de base de datos
        let dbURL = folderURL.appendingPathComponent("tasks_database.sqlite")
        print(dbURL.path)
        
        // Creamos la conexión usando DatabaseQueue
        dbWriter = try! DatabaseQueue(path: dbURL.path)
        
       
    }
    
