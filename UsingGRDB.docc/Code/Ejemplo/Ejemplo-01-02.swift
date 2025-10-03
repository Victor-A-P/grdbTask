import Foundation
import GRDB


let dbQueue = try DatabaseQueue(path: "/path/to/database.sqlite")


// 2. Definir el schema(tabla/s) de la base de datos
// Crea una tabla `player` con 3 campos:
// ↳ ( id : String, name : String, score : Int)
try dbQueue.write
{ db in
    try db.create(table: "player")
    { t in
        t.primaryKey("id", .text)
        t.column("name", .text).notNull()
        t.column("score", .integer).notNull()
    }
}
