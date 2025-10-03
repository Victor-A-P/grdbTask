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
            
            // Si la columna uuid no existe (para bases de datos existentes), la agregamos
            // Esto es importante para migración de datos existentes
            try addUuidColumnIfNeeded(to: db)
            
        }
    }
    
    // NUEVO: Método para agregar la columna UUID si no existe (migración)
    private func addUuidColumnIfNeeded(to db: Database) throws
    {
        // Verificamos si la columna uuid ya existe
        let hasUuidColumn = try db.columns(in: "task").contains { $0.name == "uuid" }

        if !hasUuidColumn
        {
            // Agregamos la columna UUID
            try db.alter(table: "task")
            { tableAlteration in
                tableAlteration.add(column: "uuid", .text)
            }

            // Actualizamos las filas existentes para que tengan UUID
            try db.execute(sql: """
                UPDATE task SET uuid = lower(
                    hex(randomblob(4)) || '-' ||
                    hex(randomblob(2)) || '-' ||
                    '4' || substr(hex(randomblob(2)), 2) || '-' ||
                    substr('AB89', 1 + (abs(random()) % 4), 1) ||
                    substr(hex(randomblob(2)), 2) || '-' ||
                    hex(randomblob(6))
                ) WHERE uuid IS NULL
            """)
        }
    }
        
            
 
    func getAllTasks() throws -> [Task]
    {
        return try dbWriter.read
        { db in
            try Task
            .order(Column("createdAt").desc)
            .fetchAll(db)
        }
    }

    /// Crea una nueva Task con el título especificado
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

    /// Cambia el estado de completado de una Task específica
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
    Elimina todas las Tasks que se encuentren con el estatus completadas en true
    (En la base de datos se refleja como 1)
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

