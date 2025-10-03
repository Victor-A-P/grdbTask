# Singleton


## INDICE


### ¿Qué es?

Es un patrón de diseño de tipo _creacional_ tambien conocido como `"Instancia Única"`

### Propósito
Su porpósito es asegurarse que la clase en la que se usa tenga una **_Única Instancia_**, durante la vida de una aplicación, proporsionando a su vez un punto de acceso global a esa **_Única Instancia_**

### ¿Qué soluciona?

##### Solución
Garantiza que la clase en la que se usa tenga una **_Única Instancia_** .- Normalmente usado para controlar el acceso a algún recurso compartido, como lo pueden ser una _Base de Datos_ o un archivo

##### Problema con esta solución
El problema con este patrón es que incumple con el principio de _Responsabilidad Única_ ya que mezcla la gestión de su propia instancia y lógica de negocio


### Funcionamiento

##### 1.- Definición de la clase
``` swift
   class DataBaseManager 
   { ... }
```

##### 2.- Variable éstatica privada
``` swift
   static var shared = DataBaseManager()
```

##### 3.- Constructor privado
``` swift
   private init()
   {...}
```


![Diagrama de Secuencia](SecuenciaSingleton)

Cuando la instancia es llamada, en este caso con:
```swift
   DatabaseManager.shared
```
El patrón Singleton verifica si ya hay una instancia y si no la hay, entonces la crea para posteriormente, regresarla

_Ejemplo de llamada.-_ 
```swift
   private let databaseManager = DatabaseManager.shared

   ...

   try databaseManager.getAllTasks()
```
