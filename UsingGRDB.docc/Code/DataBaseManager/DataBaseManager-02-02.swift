import Foundation
import GRDB

class DatabaseManager
{
    static let shared = DatabaseManager()

    private var dbWriter: DatabaseWriter
    
    private init()
    {
        let fileManager = FileManager.default
        let folderURL = try! fileManager
            .url(for: .applicationSupportDirectory,
                 in: .userDomainMask,
                 appropriateFor: nil,
                 create: true)
            .appendingPathComponent("Database", isDirectory: true)
        
        try! fileManager.createDirectory(at: folderURL,
                                         withIntermediateDirectories: true)
        
        let dbURL = folderURL.appendingPathComponent("tasks_database.sqlite")
        print(dbURL.path)
        
        dbWriter = try! DatabaseQueue(path: dbURL.path)
        
        //Agregamos esta al constructor para que podamos configurar las tablas necesarias
        setupDatabase()
    }
    
    private func setupDatabase()
    {
        try! dbWriter.write
        { db in
            // Creamos la tabla task con todas las columnas necesarias
            try db.create(table: "task", ifNotExists: true)
            { tableDefinition in
                // Columna ID que se auto-incrementa y es la clave primaria
                tableDefinition.autoIncrementedPrimaryKey("id")
                
                // Columna para el título, texto obligatorio
                tableDefinition.column("title", .text).notNull()
                
                // Columna para el estado completado, boolean con valor por defecto false
                tableDefinition.column("isCompleted", .boolean).notNull().defaults(to: false)
                
                // Columna para la fecha de creación, datetime obligatorio
                tableDefinition.column("createdAt", .datetime).notNull()
                
                // NUEVO: Columna para el UUID, texto obligatorio y único
                tableDefinition.column("uuid", .text).notNull()
            }
            
        }
    }
