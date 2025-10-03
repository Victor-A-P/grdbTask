import Foundation
import GRDB

class DatabaseManager
{
    /**
    Constante que tiene la función de cumplir con el patrón Singleton creando una sola instancia para toda la aplicación a la cual se puede acceder globalmente
    */
    static let shared = DatabaseManager()
    
    /// Variable para la conexión a nuestra base de datos SQLite
    private var dbWriter: DatabaseWriter
    
    private init()
    {
        // Configuramos dónde queremos guardar nuestra base de datos
        let fileManager = FileManager.default
        let folderURL = try! fileManager
            .url(for: .applicationSupportDirectory, in: .userDomainMask, appropriateFor: nil, create: true)
            .appendingPathComponent("Database", isDirectory: true)
        
        // Creamos la carpeta si no existe
        try! fileManager.createDirectory(at: folderURL, withIntermediateDirectories: true)
        
        // Definimos la ruta completa al archivo de base de datos
        let dbURL = folderURL.appendingPathComponent("tasks_database.sqlite")
        print(dbURL.path)
        
        // Creamos la conexión usando DatabaseQueue
        dbWriter = try! DatabaseQueue(path: dbURL.path)
        
        // Configuramos las tablas necesarias
        setupDatabase()
    }
    
    /**
     Función que crea la tabla `Task`
    
     > IMPORTANT:
     > Ya que es privada solo es posible acceder dentro de la misma clase
    */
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
    
    
    // MARK: - Métodos públicos para manejar Tasks
    
    
   /**
    Obtiene todas las Tasks ordenadas por fecha de creación (más recientes primero)
     - Parameters: none
    
     - Returns: Un arreglo tipo `Task` con las tareas que se encuentren registradas en la base de Datos
    */
    func getAllTasks() throws -> [Task]
    {
        print("🗄️ Ejecutando consulta en hilo: \(Thread.current)")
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
                uuid: UUID() )             // Generamos un UUID único inmediatamente
            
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
