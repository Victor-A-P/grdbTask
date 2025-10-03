import Foundation
import GRDB


let dbQueue = try DatabaseQueue(path: "/path/to/database.sqlite")

try dbQueue.write
{ db in
    try db.create(table: "player")
    { t in
        t.primaryKey("id", .text)
        t.column("name", .text).notNull()
        t.column("score", .integer).notNull()
    }
}

// 3. Se define una estructura que será con la que interactuaremos en Swift
// ↳ Debe de conformar esos 3 protocolos:
/*
    Codable: -> Es un protocolo de Swift que permite convertir nuestros
                modelos de datos a otros formatos
    FetchableRecord: -> Protocolo de GRDB que permite inicializar `Fetch`
                        nuestro modelo a partir de una fila de la base de
                        datos
    Persistable: -> Protocolo de GRDB que permite insertar,
                    actualizar o eliminar registros
 */
struct Player: Codable, FetchableRecord, PersistableRecord
{
    var id: String
    var name: String
    var score: Int
}
