import SwiftUI

struct ContentView: View
{
    // Creamos una instancia de nuestro ViewModel y le decimos a SwiftUI que la "observe"
    // Esto significa que cada vez que algo cambie en el ViewModel, esta vista se actualizará automáticamente
    @StateObject private var viewModel = TaskListViewModel()
    
    
    // Esta variable controla si estamos mostrando el formulario para agregar una nueva tarea
    @State private var showingAddTask = false
    
    // Esta variable almacena el texto que el usuario está escribiendo para la nueva tarea
    @State private var newTaskTitle = ""
    
    var body: some View {
        // NavigationStack es el contenedor principal que nos permite tener una barra de navegación
        // y potencialmente navegar a otras pantallas en el futuro
        NavigationStack {
            // VStack organiza los elementos verticalmente, uno encima del otro
            VStack(spacing: 0) {
                // Aquí vamos a mostrar estadísticas básicas sobre las tareas
                taskStatsHeader
                
                // Esta es la lista principal donde se mostrarán todas las tareas
                tasksList
            }
            // Configuramos el título que aparecerá en la barra de navegación
            .navigationTitle("Mis Tareas")
            // Agregamos un botón "+" en la esquina superior derecha para crear nuevas tareas
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button{
                        showingAddTask = true
                    } label:
                    {
                        Image(systemName: "plus.circle.dashed")
                            .tint(.green)
                            .font(.title)
                    }
                }
                
                // Si hay tareas completadas, mostramos también un botón para eliminarlas todas
                if viewModel.hasCompletedTasks {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button("Limpiar completadas") {
                            viewModel.deleteCompletedTasks()
                        }
                        .foregroundColor(.red)
                    }
                }
            }
        }
        // Este sheet se mostrará cuando showingAddTask sea true
        .sheet(isPresented: $showingAddTask) {
            addTaskSheet
        }
        // Este alert se mostrará cuando haya un error
        .alert("Error", isPresented: $viewModel.showingError) {
            Button("OK") { }
        } message: {
            Text(viewModel.errorMessage)
        }
    }
    
    // MARK: - Componentes de la vista principal
    
    /// Header que muestra estadísticas básicas sobre las tareas
    private var taskStatsHeader: some View
    {
        VStack(spacing: 8) {
            HStack {
                // Mostramos el número total de tareas
                StatCard(title: "Total", count: viewModel.totalTasks, color: .blue)
                
                Spacer()
                
                // Mostramos el número de tareas pendientes
                StatCard(title: "Pendientes", count: viewModel.pendingTasks, color: .orange)
                
                Spacer()
                
                // Mostramos el número de tareas completadas
                StatCard(title: "Completadas", count: viewModel.completedTasks, color: .green)
            }
            .padding(.horizontal)
            .padding(.top)
            
            // Una línea divisoria sutil
            Divider()
                .padding(.top)
        }
        .background(Color(.systemGroupedBackground))
    }
    
    /// La lista principal que muestra todas las tareas
    /// La lista principal que muestra todas las tareas
    private var tasksList: some View
    {
        // Si no hay tareas, mostramos un mensaje amigable
        if viewModel.tasks.isEmpty {
            // Envolvemos emptyStateView en AnyView para unificar el tipo de retorno
            AnyView(emptyStateView)
        } else {
            // También envolvemos la lista en AnyView para que ambas ramas tengan el mismo tipo
            AnyView(
                List {
                    // ForEach itera sobre cada Task y crea una fila para cada una
                    ForEach(viewModel.tasks)
                    { task in
                        TaskRowView(
                            task: task,
                            onToggle: { viewModel.toggleTask(task) },
                            onDelete: { viewModel.deleteTask(task) }
                        )
                    }
                    // Permitimos que el usuario deslice hacia la izquierda para eliminar tareas
                    .onDelete(perform: deleteTasks)
                }
                .listStyle(PlainListStyle())
            )
        }
    }
    
    /// Vista que se muestra cuando no hay tareas creadas
    private var emptyStateView: some View
    {
        VStack(spacing: 20) {
            // Un ícono grande y amigable
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            
            // Texto explicativo
            VStack(spacing: 8) {
                Text("¡Todo está hecho!")
                    .font(.title2)
                    .fontWeight(.semibold)
                
                Text("Toca el botón + para agregar tu primera tarea")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemBackground))
    }
    
    /// El formulario modal para agregar una nueva tarea
    private var addTaskSheet: some View
    {
        NavigationStack
        {
            VStack(alignment: .leading, spacing: 20)
            {
                // Instrucciones para el usuario
                VStack(alignment: .leading, spacing: 8)
                {
                    Text("Nueva Tarea")
                        .font(.title2)
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity, alignment: .center)
                    
                   
                }
                
                // Campo de texto donde el usuario escribe el título de la tarea
                VStack(alignment: .leading, spacing: 8) {
                    Text("Título")
                        .font(.title3)
                    
                    TextField("Ej: Comprar ingredientes para la cena", text: $newTaskTitle)
                        .foregroundStyle(.black)
                        .padding(10)
                        .padding(.vertical,10)
                        .background(
                            Color(.gray)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .onSubmit {
                            addTaskAndDismiss()
                        }
                }
                
                Spacer()
            }
            .padding()
            .navigationTitle("Agregar Tarea")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                // Botón para cancelar
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancelar") {
                        dismissAddTaskSheet()
                    }
                }
                
                // Botón para guardar la nueva tarea
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Guardar") {
                        addTaskAndDismiss()
                    }
                    // Solo habilitamos el botón si hay texto en el campo
                    .disabled(newTaskTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
    
    // MARK: - Métodos de acción
    
    /// Agrega una nueva tarea y cierra el modal
    private func addTaskAndDismiss()
    {
        viewModel.addTask(title: newTaskTitle)
        dismissAddTaskSheet()
    }
    
    /// Limpia el formulario y cierra el modal
    private func dismissAddTaskSheet()
    {
        newTaskTitle = ""
        showingAddTask = false
    }
    
    /// Maneja la eliminación de tareas mediante deslizar
    private func deleteTasks(offsets: IndexSet)
    {
        for index in offsets
        {
            let taskToDelete = viewModel.tasks[index]
            viewModel.deleteTask(taskToDelete)
        }
    }
}



#Preview
{
    ContentView()
}
