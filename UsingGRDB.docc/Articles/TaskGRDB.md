# TaskGRDB

##

![](taskIcon.png)

### Origin of the idea
The project originally called **UsingGRDB**, was created so that i could learn to use **GRDB** and **SQLite** with **SwiftUI** for persistence. 

The app connects to **GRDB/SQLite** to manage tasks (create, complete, delete) and stores data in **local storage (SQLite)** to ensure access.


### Technologies
- Platform: **iOS**
- Language and UI: **Swift**, **SwiftUI**
- Integrations: **GRDB** (on **SQLite**)
- Persistence: **SQLite** (via **GRDB**)
- Architecture: **MV (Model–View)**; **DBManager** singleton for single access to the database

### Purpose
**TaskGRDB** helps keep track of simple tasks, with their creation and tracking, keeping your information accessible and tidy with out any distractions.


### App Structure

#### Task management
Task list with a single field (name). 
Available actions: add, mark as completed, and delete tasks (either all completed tasks or one by one).

|![](Home.png)|![](Persistence.png)|
|:-:|:-:|


#### Creation and delete
New tasks are added via a **sheet** that pops up when clicked in  *'+'* button, where the task name is required to register the task. No additional fields or advanced filters are included. Options to delete all completed tasks or delete them individually.

|![](NewTask.png)|![](WrongTask.png)|![](CompleteTask.png)|
|:-:|:-:|:-:|

#### Storage and maintenance
Local persistence in **SQLite** using **GRDB**. Centralized access via **DBManager** (singleton).



###  App Status

> - Complete the **DocC** documentation in Spanish on using **GRDB** and the different queries of SQL.
