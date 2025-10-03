import Foundation
import GRDB

struct Task: Codable, FetchableRecord, MutablePersistableRecord, Identifiable
{
    var id: Int64?
    var title: String
    var isCompleted: Bool
    var createdAt: Date
    var uuid: UUID
    
    static let databaseTableName = "task"

    enum Columns: String, ColumnExpression
    {
        case id, title, isCompleted, createdAt, uuid
    }
    
    // Necesario para poder guardar en la base de datos
    func encode(to container: inout PersistenceContainer)
    {
        container[Columns.id] = id
        container[Columns.title] = title
        container[Columns.isCompleted] = isCompleted
        container[Columns.createdAt] = createdAt
        container[Columns.uuid] = uuid.uuidString
    }
    
    // Necesario para poder leer de la base de datos
    init(row: Row)
    {
        id = row["id"]
        title = row["title"]
        isCompleted = row["isCompleted"]
        createdAt = row["createdAt"]
        if let uuidString: String = row["uuid"]
        {
            uuid = UUID(uuidString: uuidString) ?? UUID()
        } else
            {
                uuid = UUID()
            }
    }
    
    // Inicializador normal
    init(id: Int64? = nil, title: String, isCompleted: Bool = false, createdAt: Date = Date(), uuid: UUID = UUID())
    {
        self.id = id
        self.title = title
        self.isCompleted = isCompleted
        self.createdAt = createdAt
        self.uuid = uuid
    }
    
    mutating func didInsert(with rowID: Int64, for column: String?)
    {
        id = rowID
    }
}

