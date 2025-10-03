import SwiftUI

struct TaskRowView: View
{
    // Esta vista recibe todos sus datos desde afuera, lo que la hace muy reutilizable
    let task: Task
    let onToggle: () -> Void    // Función que se ejecuta cuando el usuario toca el botón de completar
    let onDelete: () -> Void    // Función que se ejecuta cuando el usuario quiere eliminar la tarea
    
    var body: some View
    {
        HStack(spacing: 12)
        {
            // Botón circular para marcar como completada
            // Este botón cambia su apariencia basándose en si la tarea está completada o no
            Button(action: onToggle) {
                Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundColor(task.isCompleted ? .green : .gray)
                    // Agregamos una pequeña animación para que el cambio se sienta más fluido
                    .scaleEffect(task.isCompleted ? 1.1 : 1.0)
                    .animation(.easeInOut(duration: 0.1), value: task.isCompleted)
            }
            .buttonStyle(PlainButtonStyle())
            
            // Contenido principal de la tarea
            VStack(alignment: .leading, spacing: 4) {
                // Título de la tarea
                // Aplicamos diferentes estilos visuales dependiendo del estado de la tarea
                Text(task.title)
                    .font(.body)
                    .strikethrough(task.isCompleted)  // Línea tachada si está completada
                    .foregroundColor(task.isCompleted ? .secondary : .primary)
                    .animation(.easeInOut(duration: 0.2), value: task.isCompleted)
                
                // Fecha de creación formateada de manera legible
                Text(task.createdAt.formatted(date: .abbreviated, time: .shortened))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            // Expandimos este espacio para empujar el botón de eliminar hacia la derecha
            Spacer()
            
            // Botón de eliminar
            Button(action: onDelete) {
                Image(systemName: "trash")
                    .font(.body)
                    .foregroundColor(.red)
            }
            .buttonStyle(PlainButtonStyle())
        }
        .padding(.vertical, 8)
        // Agregamos un fondo sutil que cambia cuando la tarea está completada
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(task.isCompleted ? Color.green.opacity(0.05) : Color.clear)
                .animation(.easeInOut(duration: 0.3), value: task.isCompleted)
        )
    }
}


#Preview
{
   ContentView()
}
