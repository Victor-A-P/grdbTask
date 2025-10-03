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

struct Player: Codable, FetchableRecord, PersistableRecord
{
    var id: String
    var name: String
    var score: Int
}

// 4. Ahora podemos comenzara a tratar de hacer operaciones
// Para insertar valores en la Base de datos usamos una instancia de la
//      estructura `Player` que anteriormente definimos y usamos insert
//      para que los valores sean insertados en la base de
//      datos `database.sqlite`
try dbQueue.write
{ db in
    try Player(id: "1", name: "Arthur", score: 100).insert(db)
    try Player(id: "2", name: "Barbara", score: 1000).insert(db)
}

// Crea una constante de tipo Arreglo de Player en donde almacena los datos
//      obetenidos de la base de datos
let players: [Player] = try dbQueue.read
{ db in
    try Player.fetchAll(db)
}

print(players) // -> De esta manera podriamos visualizar todos los registros
//                  de la base de datos
