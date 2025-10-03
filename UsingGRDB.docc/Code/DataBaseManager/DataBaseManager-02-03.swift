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
        
        setupDatabase()
    }
    
    private func setupDatabase()
    {
        try! dbWriter.write
        { db in
            try db.create(table: "task", ifNotExists: true)
            { tableDefinition in
                
                tableDefinition.autoIncrementedPrimaryKey("id")
                
                tableDefinition.column("title", .text).notNull()
                
                tableDefinition.column("isCompleted", .boolean).notNull().defaults(to: false)
                
                tableDefinition.column("createdAt", .datetime).notNull()
                
                tableDefinition.column("uuid", .text).notNull()
            }
            
        }
    }
 
    /**
     Obtiene todas las Tasks ordenadas por fecha de creación (más recientes primero)
      - Parameters:
     
      - Returns: Un arreglo con las tareas que se encuentren registradas en la base de Datos
    */
    func getAllTasks() throws -> [Task]
    {
        return try dbWriter.read
        { db in
            try Task
            .order(Column("createdAt").desc)
            .fetchAll(db)
        }
    }

    /**
     Crea una nueva Task con el título especificado
      - Parameters:
        - title: Es el titulo de la nueva tarea
      - Returns: Una tarea
    */
    func createTask(title: String) throws -> Task
    {
        return try dbWriter.write
        { db in
            var task = Task(
            id: nil,                    // nil porque SQLite lo generará automáticamente
            title: title,
            isCompleted: false,
            createdAt: Date(),
            uuid: UUID() )            // Generamos un UUID único inmediatamente en la creación
            
            try task.insert(db)
            return task
        }
    }

    /**
     Cambia el estado de completado de una Task específica
      - Parameters:
        - uuid: Identificador único de la tarea con la que se interactua en ese momento
    */
    func toggleTask(withUUID uuid: UUID) throws
    {
        try dbWriter.write
        { db in
            // Buscamos la task por su UUID (más confiable)
            if var task = try Task
            .filter(Column("uuid") == uuid.uuidString)
            .fetchOne(db)
            {
                // Cambiamos su estado
                task.isCompleted.toggle()
                // La guardamos de vuelta en la base de datos
                try task.update(db)

                print("Actualizada tarea \(task.title) a completado: \(task.isCompleted)")
            } else
                {
                print("No se encontró tarea con UUID \(uuid.uuidString)")
                }
        }
    }

    /**
     Elimina una Task específica de la base de datos
      - Parameters:
        - uuid: ID unico que identifica la tarea o `Task` en específico
    */
    func deleteTask(withUUID uuid: UUID) throws
    {
        try dbWriter.write
        { db in
            let deleted = try Task
            .filter(Column("uuid") == uuid.uuidString)
            .deleteAll(db)

            print("Eliminadas \(deleted) tareas con UUID \(uuid.uuidString)")
        }
    }
    
    /**
     Elimina todas las Tasks que se encuentren con el estatus completadas en true. (Aquellas que en la base de datos se refleja como 1)
    */
    func deleteCompletedTasks() throws
    {
        try dbWriter.write
        { db in
            try Task
            .filter(Column("isCompleted") == true)
            .deleteAll(db)
        }
    }
}

