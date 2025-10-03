import Foundation
import SwiftUI

// Esta clase será el centro de control de nuestra aplicación
// ObservableObject le dice a SwiftUI que puede "observar" los cambios en esta clase
class TaskListViewModel: ObservableObject
{
    
    // @Published hace que SwiftUI se actualice automáticamente cuando esta propiedad cambia
    @Published var tasks: [Task] = []
    
    // Esta propiedad controla si estamos mostrando un mensaje de error al usuario
    @Published var showingError = false
    @Published var errorMessage = ""
    
    // Referencia a nuestro gestor de base de datos
    private let databaseManager = DatabaseManager.shared
    
    // El inicializador se ejecuta cuando se crea una instancia de esta clase
    init()
    {
        // Inmediatamente cargamos todas las tasks existentes
        loadTasks()
    }
    
    // MARK: - Métodos públicos que la interfaz puede llamar
    
    /// Función que se encarga de recargar todas las Tasks desde la base de datos
    func loadTasks()
    {
        print("📱 LoadTasks llamado desde hilo: \(Thread.current)")
        do
        {
            tasks = try databaseManager.getAllTasks() // -> Intentamos obtener todas las tasks de la base de datos
        } catch
            {
                
                handleError(error) // -> Si algo sale mal, mostrará el error
            }
    }
    
    
    /**
     Funcón encargada de crear una nueva `Task` con el título especificado
     - Parameters:
        - title: Titulo de la nueva tarea que se desea guardar
     */
    func addTask(title: String)
    {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines) // se le quitan al titulo caracteres como espacios y saltos de linea
        
        guard !trimmedTitle.isEmpty // Se valida que el título no esté vacío después de quitar espacios en blanco
        else
            {
                errorMessage = "El título no puede estar vacío"
                showingError = true
                return
            }
        
        do
        {
            let newTask = try databaseManager.createTask(title: trimmedTitle)
            tasks.insert(newTask, at: 0)  // -> La agregamos al principio de nuestra lista (más reciente primero)
            loadTasks()
        } catch
            {
                handleError(error)
            }
    }
    
    /// Cambia el estado de completado de una Task específica
    func toggleTask(_ task: Task)
    {
        do
        {
            // Usamos el UUID que siempre está disponible, es mucho más confiable porque nunca es nil
            try databaseManager.toggleTask(withUUID: task.uuid)
        
            // Buscamos la task en nuestra lista local usando el UUID y actualizamos su estado
            if let index = tasks.firstIndex(where: { $0.uuid == task.uuid })
            {
                tasks[index].isCompleted.toggle()
            }
        } catch
            {
                handleError(error)
            }
    }
    
    /// Elimina una Task específica usando UUID
    func deleteTask(_ task: Task)
    {
        do
        {
            // Eliminamos de la base de datos usando UUID
            try databaseManager.deleteTask(withUUID: task.uuid)
            
            // Eliminamos de nuestra lista local usando UUID
            tasks.removeAll { $0.uuid == task.uuid }
            
            loadTasks()
        } catch
            {
                handleError(error)
            }
    }
    
    /// Elimina todas las Tasks que están marcadas como completadas
    func deleteCompletedTasks()
    {
        do
        {
            // Eliminamos de la base de datos
            try databaseManager.deleteCompletedTasks()
            
            // Eliminamos de nuestra lista local
            tasks.removeAll { $0.isCompleted }
            
            loadTasks()
        } catch
            {
                handleError(error)
            }
    }
    
    // MARK: - Métodos de utilidad privados
    
    /// Maneja errores de manera consistente en toda la aplicación
    private func handleError(_ error: Error)
    {
        print("Error en TaskListViewModel: \(error)")
        errorMessage = "Ha ocurrido un error: \(error.localizedDescription)"
        showingError = true
    }
    
    // MARK: - Propiedades computadas útiles para la interfaz
    
    /// Número total de tasks
    var totalTasks: Int
    {
        tasks.count
    }
    
    /// Número de tasks completadas
    var completedTasks: Int
    {
        tasks.filter { $0.isCompleted }.count
    }
    
    /// Número de tasks pendientes
    var pendingTasks: Int
    {
        tasks.filter { !$0.isCompleted }.count
    }
    
    /// Indica si hay tasks completadas que pueden ser eliminadas
    var hasCompletedTasks: Bool
    {
        tasks.contains { $0.isCompleted }
    }
}
