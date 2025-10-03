# Task

En este archivo se explicará un poco más a fondo el porque la struct o record Task fue creada de esa manera

## INDICE
[Struct](<doc:Task#Struct>)
[](<doc:>)
[](<doc:>)
[](<doc:>)

-----------------------------------------------------
### Librerias

``` swift
   import Foundation
   import GRDB
```

* Foundation -> Libreria de Apple que añade tipos y utilidades esenciales como _(URL, Data, Date, DateFormatter, JSONEncoder, Decoder, URLSession, FIleManager, etc)_ que se usarán para las propiedades del modelo `Task` 

* GRDB -> Libreria que nos servira par poder mapear la estructura `Task` a una tabla SQLite y poder hacer operaciones CRUD; tambien aporta los protocolos `FetchableRecord` y `MutablePersistableRecord`

### Struct

``` swift
  struct Task: Codable, FetchableRecord, MutablePersistableRecord, Identifiable
  { ... }
```

* `struct Task:` -> Define una estructura llamada `Task` la cual representará una tarea en nuestra app

##### Propiedades
* `Codable` -> Este _protocolo_ nos permitirá el convertir las instancias de `Task` a y desde formatos como JSOM, PropertiList, etc
* `FetchableRecord` ->
* `MutablePersistableRecord` ->
* `Identifiable` ->


### Propiedades

``` swift
var id: Int64?
var title: String
var isCompleted: Bool
var createdAt: Date
var uuid: UUID

static let databaseTableName = "task"
```

### Enum

``` swift
enum Columns: String, ColumnExpression
{
    case id, title, isCompleted, createdAt, uuid
}
```

### Funciones

##### func encode()

``` swift
func encode(to container: inout PersistenceContainer)
{
    container[Columns.id] = id
    container[Columns.title] = title
    container[Columns.isCompleted] = isCompleted
    container[Columns.createdAt] = createdAt
    container[Columns.uuid] = uuid.uuidString
}
```

##### mutating func didInsert()

``` swift

```


### Inicializadores

##### init (row: Row)

``` swift
init(row: Row)
{
    id = row[Columns.id]
    title = row[Columns.title]
    isCompleted = row[Columns.isCompleted]
    createdAt = row[Columns.createdAt]
    if let uuidString: String = row[Columns.uuid]
    {
        uuid = UUID(uuidString: uuidString) ?? UUID()
    } else
        {
            uuid = UUID()
        }
}
```

##### init (...)

``` swift
init(id: Int64? = nil, title: String, isCompleted: Bool = false,
     createdAt: Date = Date(), uuid: UUID = UUID())
{
    self.id = id
    self.title = title
    self.isCompleted = isCompleted
    self.createdAt = createdAt
    self.uuid = uuid
}
```


