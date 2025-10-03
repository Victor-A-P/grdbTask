import Foundation
import GRDB

// 1. Abrir / habilitar la conexión a la Base de Datos
let dbQueue = try DatabaseQueue(path: "/path/to/database.sqlite")
    //`database.sqlite` -> es el nombre de la base de datos
