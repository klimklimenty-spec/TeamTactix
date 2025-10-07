//
//  RealmManager.swift
//  FootballTrainer
//
//  Created by D K on 02.06.2025.
//

import Foundation
import Foundation
import RealmSwift

enum DrillCategory: String, CaseIterable, Identifiable, Codable { // Codable для возможного сохранения в UserDefaults/JSON
    case warmUps = "Warm-ups"
    case ballControl = "Ball Control"
    case passing = "Passing"
    case shooting = "Shooting"
    case fitness = "Fitness"
    case defending = "Defending"
    case goalkeeping = "Goalkeeping"
    // Можно добавить "Custom" для пользовательских категорий
    
    var id: String { self.rawValue }
}

import Foundation
import RealmSwift

class DrillObject: Object, ObjectKeyIdentifiable {
    @Persisted(primaryKey: true) var _id: ObjectId
    @Persisted var name: String = ""
    @Persisted var categoryRawValue: String = DrillCategory.ballControl.rawValue // Категория упражнения
    @Persisted var durationMinutes: Int = 15 // Примерная длительность в минутах
    @Persisted var repetitions: String? // Описание повторений (например, "10-12 reps per player")
    @Persisted var shortDescription: String = "" // Краткое описание для карточки (если нужно)
    @Persisted var detailedDescription: String = "" // Полное описание с Setup, Execution, Variations
    @Persisted var imageName: String? // Имя файла изображения для упражнения (из Assets)
    @Persisted var isCustom: Bool = false // Флаг, указывающий, создано ли упражнение пользователем
    @Persisted var createdAt: Date = Date()

    var category: DrillCategory {
        get { DrillCategory(rawValue: categoryRawValue) ?? .ballControl }
        set { categoryRawValue = newValue.rawValue }
    }

    // Удобный инициализатор для предустановленных упражнений
    convenience init(name: String, category: DrillCategory, durationMinutes: Int, repetitions: String? = nil, shortDescription: String, detailedDescription: String, imageName: String?, isCustom: Bool = false) {
        self.init()
        self.name = name
        self.category = category
        self.durationMinutes = durationMinutes
        self.repetitions = repetitions
        self.shortDescription = shortDescription
        self.detailedDescription = detailedDescription
        self.imageName = imageName
        self.isCustom = isCustom
        self.createdAt = Date()
    }
}

class PlayerObject: Object, ObjectKeyIdentifiable {
    @Persisted(primaryKey: true) var _id: ObjectId
    @Persisted var name: String = ""
    @Persisted var jerseyNumber: Int? // Номер может быть не назначен или не числовым, если изменить требования
    @Persisted var positionRawValue: String = PlayerPosition.midfielder.rawValue // Сохраняем rawValue enum'а
    @Persisted var photoData: Data? // Для хранения изображения игрока
    @Persisted var createdAt: Date = Date()

    // Удобный инициализатор
    convenience init(name: String, jerseyNumber: Int?, position: PlayerPosition, photoData: Data? = nil) {
        self.init()
        self.name = name
        self.jerseyNumber = jerseyNumber
        self.positionRawValue = position.rawValue
        self.photoData = photoData
        self.createdAt = Date()
    }

    // Для удобства работы с PlayerPosition enum
    var position: PlayerPosition {
        get { PlayerPosition(rawValue: positionRawValue) ?? .midfielder }
        set { positionRawValue = newValue.rawValue }
    }
}

// PlayerPosition enum должен быть уже определен, как в AddPlayerView
// enum PlayerPosition: String, CaseIterable, Identifiable { ... }
import Foundation
import RealmSwift

class TrainingSessionObject: Object, ObjectKeyIdentifiable {
    @Persisted(primaryKey: true) var _id: ObjectId
    @Persisted var title: String = ""
    @Persisted var eventDateTime: Date = Date() // Комбинированная дата и время тренировки
    @Persisted var durationMinutes: Int = 60 // Длительность в минутах
    @Persisted var notes: String? // Заметки к тренировке
    @Persisted var attendanceRecords = List<AttendanceRecordObject>() // Список записей о посещаемости
    @Persisted var createdAt: Date = Date()

    // Удобный инициализатор
    convenience init(title: String, eventDateTime: Date, durationMinutes: Int, notes: String? = nil) {
        self.init()
        self.title = title
        self.eventDateTime = eventDateTime
        self.durationMinutes = durationMinutes
        self.notes = notes
        self.createdAt = Date()
    }
}

import Foundation
import RealmSwift

// Эта модель будет использоваться для отметки посещаемости на экране TrainingDetails (1.4)
class AttendanceRecordObject: Object, ObjectKeyIdentifiable {
    @Persisted(primaryKey: true) var _id: ObjectId
    @Persisted var player: PlayerObject? // Ссылка на игрока
    @Persisted var isPresent: Bool = false // Статус посещения
    
    // Обратная связь к тренировке (для возможных будущих запросов)
    @Persisted(originProperty: "attendanceRecords") var trainingSession: LinkingObjects<TrainingSessionObject>

    convenience init(player: PlayerObject?, isPresent: Bool = false) {
        self.init()
        self.player = player
        self.isPresent = isPresent
    }
}

import Foundation
import RealmSwift

class RealmManager {
    static let shared = RealmManager()
       private var realmInstanceInternal: Realm? // Переименовал, чтобы не конфликтовать с геттером

       private init() {
           do {
               // ... (конфигурация Realm) ...
               realmInstanceInternal = try Realm()
               print("Realm initialized successfully. Path: \(realmInstanceInternal?.configuration.fileURL?.path ?? "N/A")")
           } catch {
               print("Error initializing Realm: \(error)")
               realmInstanceInternal = nil
           }
       }

       // Новый метод для получения экземпляра Realm
       func getRealmInstance() -> Realm? {
           return realmInstanceInternal
       }

    // MARK: - Player Management

    /// Adds a new player to the Realm database.
    /// - Parameters:
    ///   - name: The name of the player.
    ///   - jerseyNumber: The jersey number of the player (optional).
    ///   - position: The position of the player.
    ///   - photoData: The photo data for the player's avatar (optional).
    /// - Returns: True if the player was added successfully, false otherwise.
    @discardableResult
    func addPlayer(name: String, jerseyNumber: Int?, position: PlayerPosition, photoData: Data?) -> Bool {
        guard let realm = realmInstanceInternal else {
            print("Realm not initialized. Cannot add player.")
            return false
        }

        let player = PlayerObject(name: name, jerseyNumber: jerseyNumber, position: position, photoData: photoData)

        do {
            try realm.write {
                realm.add(player)
            }
            print("Player '\(name)' added successfully.")
            return true
        } catch {
            print("Error adding player to Realm: \(error)")
            return false
        }
    }

    // MARK: - Training Management

    /// Adds a new training session to the Realm database.
    /// - Parameters:
    ///   - title: The title of the training session.
    ///   - trainingDate: The date of the training (time components will be ignored).
    ///   - selectedTime: The time of the training (date components will be ignored).
    ///   - durationMinutes: The duration of the training in minutes.
    /// - Returns: True if the training was added successfully, false otherwise.
    @discardableResult
    func addTraining(title: String, trainingDate: Date, selectedTime: Date, durationMinutes: Int) -> Bool {
        guard let realm = realmInstanceInternal else {
            print("Realm not initialized. Cannot add training.")
            return false
        }

        // Комбинируем дату и время
        let calendar = Calendar.current
        let timeComponents = calendar.dateComponents([.hour, .minute], from: selectedTime)
        guard let eventDateTime = calendar.date(bySettingHour: timeComponents.hour ?? 0,
                                                minute: timeComponents.minute ?? 0,
                                                second: 0,
                                                of: trainingDate) else {
            print("Error combining date and time.")
            return false
        }

        let trainingSession = TrainingSessionObject(title: title,
                                                    eventDateTime: eventDateTime,
                                                    durationMinutes: durationMinutes)
        // При создании тренировки, список посещаемости будет пуст.
        // Он будет заполняться на экране TrainingDetails.

        do {
            try realm.write {
                realm.add(trainingSession)
            }
            print("Training '\(title)' on \(eventDateTime) added successfully.")
            return true
        } catch {
            print("Error adding training session to Realm: \(error)")
            return false
        }
    }
    
    func deletePlayer(withId id: ObjectId) -> Bool {
            guard let realm = realmInstanceInternal else {
                print("Realm not initialized. Cannot delete player.")
                return false
            }
            guard let player = realm.object(ofType: PlayerObject.self, forPrimaryKey: id) else {
                print("Player with id \(id) not found.")
                return false
            }
            do {
                try realm.write {
                    realm.delete(player)
                }
                print("Player with id \(id) deleted successfully.")
                return true
            } catch {
                print("Error deleting player with id \(id): \(error)")
                return false
            }
        }
        
        // MARK: - Training Management
        // ... (addTraining метод) ...

        func deleteTraining(withId id: ObjectId) -> Bool { // На будущее для TrainingDetails
            guard let realm = realmInstanceInternal else {
                print("Realm not initialized. Cannot delete training.")
                return false
            }
            guard let training = realm.object(ofType: TrainingSessionObject.self, forPrimaryKey: id) else {
                print("Training with id \(id) not found.")
                return false
            }
            do {
                try realm.write {
                    // Нужно также удалить связанные AttendanceRecordObject, если они не удаляются каскадно
                    // Realm не делает каскадное удаление по умолчанию для List, если объекты не embedded.
                    // Если AttendanceRecordObject существуют только в контексте TrainingSessionObject,
                    // то их можно удалить здесь.
                    realm.delete(training.attendanceRecords) // Удаляем записи о посещаемости
                    realm.delete(training) // Затем саму тренировку
                }
                print("Training with id \(id) deleted successfully.")
                return true
            } catch {
                print("Error deleting training with id \(id): \(error)")
                return false
            }
        }
        
        // Метод для получения всех игроков (если не используется @ObservedResults напрямую)
        func fetchAllPlayers() -> Results<PlayerObject>? {
            guard let realm = realmInstanceInternal else { return nil }
            return realm.objects(PlayerObject.self).sorted(byKeyPath: "name", ascending: true)
        }

        // Метод для получения всех тренировок (если не используется @ObservedResults напрямую)
        // Сортируем по дате
        func fetchAllTrainings() -> Results<TrainingSessionObject>? {
            guard let realm = realmInstanceInternal else { return nil }
            return realm.objects(TrainingSessionObject.self).sorted(byKeyPath: "eventDateTime", ascending: true)
        }
    
    func updateTrainingNotes(trainingId: ObjectId, notes: String) -> Bool {
            guard let realm = self.realmInstanceInternal else { return false }
            guard let trainingSession = realm.object(ofType: TrainingSessionObject.self, forPrimaryKey: trainingId) else {
                print("Training session with ID \(trainingId) not found.")
                return false
            }

            do {
                try realm.write {
                    trainingSession.notes = notes
                }
                print("Notes updated for training \(trainingId).")
                return true
            } catch {
                print("Error updating notes for training \(trainingId): \(error)")
                return false
            }
        }

        /// Updates or creates attendance records for a given training session.
        /// - Parameters:
        ///   - trainingId: The ID of the training session.
        ///   - attendanceData: A dictionary where keys are Player IDs (as ObjectId) and values are their presence status (Bool).
        /// - Returns: True if successful, false otherwise.
        func updateAttendance(trainingId: ObjectId, attendanceData: [ObjectId: Bool]) -> Bool {
            guard let realm = self.realmInstanceInternal else { return false }
            guard let trainingSession = realm.object(ofType: TrainingSessionObject.self, forPrimaryKey: trainingId) else {
                print("Training session with ID \(trainingId) not found for attendance update.")
                return false
            }

            do {
                try realm.write {
                    // Очищаем старые записи о посещаемости для этой тренировки, если они должны полностью перезаписываться
                    // Или можно обновлять существующие и добавлять новые.
                    // Для простоты пока будем удалять старые и создавать новые на основе attendanceData.
                    // Если нужна более сложная логика (например, сохранение истории изменений), подход будет другим.
                    
                    // Удаляем существующие записи, чтобы избежать дублирования или устаревших данных
                    // если игрок был удален из команды, но остался в attendance.
                    // trainingSession.attendanceRecords.forEach { realm.delete($0) }
                    // trainingSession.attendanceRecords.removeAll()
                    // ^^^ Этот подход может быть не лучшим, если AttendanceRecordObject имеет свою сложную логику.
                    // Лучше найти существующую запись или создать новую.

                    var updatedAttendanceRecords = List<AttendanceRecordObject>()

                    for (playerId, isPresent) in attendanceData {
                        guard let player = realm.object(ofType: PlayerObject.self, forPrimaryKey: playerId) else {
                            print("Player with ID \(playerId) not found. Skipping attendance record.")
                            continue // Пропускаем, если игрок не найден
                        }

                        // Пытаемся найти существующую запись для этого игрока и тренировки
                        if let existingRecord = trainingSession.attendanceRecords.first(where: { $0.player?._id == playerId }) {
                            existingRecord.isPresent = isPresent
                            updatedAttendanceRecords.append(existingRecord)
                        } else {
                            // Если не найдена, создаем новую
                            let newRecord = AttendanceRecordObject(player: player, isPresent: isPresent)
                            // realm.add(newRecord) // Не нужно, если добавляем в List объекта, управляемого Realm
                            updatedAttendanceRecords.append(newRecord)
                        }
                    }
                    // Заменяем список посещаемости на обновленный
                    trainingSession.attendanceRecords.removeAll() // Удаляем старые ссылки
                    trainingSession.attendanceRecords.append(objectsIn: updatedAttendanceRecords) // Добавляем новые/обновленные
                }
                print("Attendance updated for training \(trainingId).")
                return true
            } catch {
                print("Error updating attendance for training \(trainingId): \(error)")
                return false
            }
        }
    
    @discardableResult
       func addDrill(drillData: DrillObject) -> Bool { // Принимаем готовый объект
           guard let realm = self.realmInstanceInternal else { return false }
           do {
               try realm.write {
                   realm.add(drillData, update: .modified) // .modified если ID может совпасть (для редактирования)
               }
               print("Drill '\(drillData.name)' added/updated successfully.")
               return true
           } catch {
               print("Error adding/updating drill to Realm: \(error)")
               return false
           }
       }

       /// Fetches all drills, optionally filtered by category.
       func fetchDrills(category: DrillCategory? = nil) -> Results<DrillObject>? {
           guard let realm = self.realmInstanceInternal else { return nil }
           var results = realm.objects(DrillObject.self).sorted(byKeyPath: "name", ascending: true)
           if let category = category {
               results = results.where { $0.categoryRawValue == category.rawValue }
           }
           return results
       }
       
       /// Deletes a drill by its ID. Only custom drills should typically be deletable by the user.
       @discardableResult
       func deleteDrill(withId id: ObjectId) -> Bool {
           guard let realm = self.realmInstanceInternal else { return false }
           guard let drill = realm.object(ofType: DrillObject.self, forPrimaryKey: id) else {
               print("Drill with id \(id) not found.")
               return false
           }
           // Можно добавить проверку: if drill.isCustom { ... }
           do {
               try realm.write {
                   realm.delete(drill)
               }
               print("Drill with id \(id) deleted successfully.")
               return true
           } catch {
               print("Error deleting drill with id \(id): \(error)")
               return false
           }
       }


       // MARK: - Initial Data Population
       func populateInitialDrillsIfNeeded() {
           guard let realm = self.realmInstanceInternal else { return }

           // Проверяем, есть ли уже упражнения, чтобы не дублировать
           if realm.objects(DrillObject.self).isEmpty {
               print("Populating initial drills...")
               let initialDrills = PredefinedDrills.getAllPredefinedDrills()
               do {
                   try realm.write {
                       realm.add(initialDrills)
                   }
                   print("\(initialDrills.count) initial drills populated.")
               } catch {
                   print("Error populating initial drills: \(error)")
               }
           } else {
               print("Initial drills already populated or database not empty.")
           }
       }
   }


struct PredefinedDrills {
    static func getAllPredefinedDrills() -> [DrillObject] {
        return [
            // === WARM-UPS ===
            DrillObject(
                name: "Dynamic Stretching Routine",
                category: .warmUps,
                durationMinutes: 10,
                repetitions: "5-10 reps per stretch",
                shortDescription: "Prepare muscles for activity with dynamic movements.",
                detailedDescription: """
                Focus: Increase blood flow, improve range of motion, and activate key muscle groups.

                Setup:
                Players spread out in an open space. No equipment needed.

                Execution:
                Perform a series of dynamic stretches. Examples:
                1.  Leg Swings (Forward & Sideways): 10 each leg.
                2.  High Knees: 30 seconds.
                3.  Butt Kicks: 30 seconds.
                4.  Walking Lunges with Torso Twist: 5 each side.
                5.  Arm Circles (Forward & Backward): 10 each direction.
                6.  Inchworms: 5 repetitions.
                7.  Torso Twists (Standing): 10 each side.

                Variations:
                - Incorporate light jogging or skipping between stretches.
                - Focus on muscle groups specific to the day's training session.
                """,
                imageName: "warmup_dynamic_stretching" // Замените на ваше имя файла
            ),
            DrillObject(
                name: "Light Jog & Agility Ladders",
                category: .warmUps,
                durationMinutes: 15,
                repetitions: "2-3 sets per ladder exercise",
                shortDescription: "Improve coordination and warm up with light cardio.",
                detailedDescription: """
                Focus: Elevate heart rate, improve footwork, coordination, and body control.

                Setup:
                Set up one or more agility ladders. Cones can be used to mark start/end points.

                Execution:
                1.  Light Jog: Players jog around the perimeter of the field for 5 minutes.
                2.  Agility Ladder Drills: Players go through the ladder performing various footwork patterns:
                    - One foot in each square.
                    - Two feet in each square.
                    - Icky shuffle (lateral two feet in, one out).
                    - In-in-out-out.
                    - Hopscotch.
                Jog back to the start after each ladder run.

                Variations:
                - Add small hurdles after the ladder for a plyometric component.
                - Incorporate a ball for dribbling through cones after the ladder.
                """,
                imageName: "warmup_agility_ladder"
            ),
            DrillObject(
                name: "Rondo (4v1 or 5v2)",
                category: .warmUps, // Также может быть Passing
                durationMinutes: 10,
                repetitions: "Continuous play",
                shortDescription: "Possession-based warm-up to enhance touch and decision-making.",
                detailedDescription: """
                Focus: Quick passing, good first touch, movement off the ball, and defensive pressure in tight spaces.

                Setup:
                Create a small circle or square (approx. 8x8 to 10x10 yards) using cones.
                4 or 5 attackers (outside) and 1 or 2 defenders (inside).

                Execution:
                - Attackers try to keep possession of the ball using one or two touches.
                - Defenders try to win the ball.
                - If a defender wins the ball or the ball goes out of play due to an attacker's error, the attacker who made the mistake (or lost possession) becomes the defender.
                - Play continuously.

                Variations:
                - Limit touches (one-touch mandatory).
                - Increase/decrease the size of the area.
                - Change the number of attackers vs. defenders (e.g., 6v2).
                """,
                imageName: "warmup_rondo_game"
            ),
            DrillObject(
                name: "Passing Gates Warm-up",
                category: .warmUps, // Также может быть Passing
                durationMinutes: 12,
                repetitions: "Score points by passing through gates",
                shortDescription: "Dynamic warm-up focusing on passing accuracy and movement.",
                detailedDescription: """
                Focus: Accurate passing, receiving skills, awareness, and communication while moving.

                Setup:
                Set up multiple small "gates" (two cones about 1 yard apart) randomly in a defined area (e.g., 20x20 yards).
                Players in pairs, each pair with one ball.

                Execution:
                - Players move around the area, passing and receiving.
                - To score a point, a player must make a successful pass through one of the gates to their partner.
                - The receiving player should try to receive the ball on the other side of the gate.
                - Encourage players to use different parts of their feet for passing and to communicate.
                - Players cannot pass through the same gate consecutively.

                Variations:
                - Limit touches for receiver or passer.
                - Make it a competition: first pair to 10 points.
                - Introduce a "passive" defender who tries to intercept passes.
                """,
                imageName: "warmup_passing_gates"
            ),

            // === BALL CONTROL ===
            DrillObject(
                name: "Cone Dribbling Maze",
                category: .ballControl,
                durationMinutes: 15,
                repetitions: "3-4 rounds per foot",
                shortDescription: "Navigate a cone maze to improve close control and agility.",
                detailedDescription: """
                Focus: Close ball control, using different surfaces of the feet, quick changes of direction, and keeping the head up.

                Setup:
                Set up a series of cones in a random or structured pattern (e.g., slalom, square, figure-eight) within a 10x10 or 15x15 yard area. Each player has a ball.

                Execution:
                - Players dribble through the cone maze.
                - Round 1: Right foot only.
                - Round 2: Left foot only.
                - Round 3: Inside and outside of both feet.
                - Round 4: Freestyle, encouraging creative moves (sole rolls, drag-backs, etc.).
                - Emphasize keeping the ball close and body between the ball and (imaginary) defender.

                Variations:
                - Timed runs through the maze.
                - Add a passive defender to apply light pressure.
                - Require players to perform a specific skill move at certain cones.
                """,
                imageName: "ballcontrol_cone_maze"
            ),
            DrillObject(
                name: "Touch & Turn Grid",
                category: .ballControl,
                durationMinutes: 15,
                repetitions: "2-3 minutes per turn type",
                shortDescription: "Practice various turns under pressure in a confined space.",
                detailedDescription: """
                Focus: First touch, quick turns (Cruyff, L-turn, U-turn, drag-back), and awareness.

                Setup:
                Create a small grid (e.g., 5x5 yards) for each player, or a larger grid (15x15 yards) with multiple players inside. Each player has a ball.

                Execution:
                - Players dribble within their grid.
                - On the coach's command (or at their own pace), players perform a specific turn:
                    - "Cruyff!": Execute a Cruyff turn.
                    - "Drag-back!": Perform a drag-back.
                    - "L-turn!": Perform an L-turn (drag back, push behind standing leg).
                    - "U-turn!": Perform a U-turn (outside of foot hook).
                - Focus on a sharp turn and accelerating away.

                Variations:
                - Players try to "tag" other players' balls while protecting their own.
                - If in a shared grid, players must avoid collisions.
                - Introduce "numbers" or "colors" called by coach, players turn towards a corresponding cone.
                """,
                imageName: "ballcontrol_touch_turn"
            ),
            DrillObject(
                name: "Juggling & Aerial Control",
                category: .ballControl,
                durationMinutes: 10,
                repetitions: "Continuous practice",
                shortDescription: "Develop feel for the ball and control of aerial passes.",
                detailedDescription: """
                Focus: Ball mastery, coordination, touch, and control of the ball in the air using feet, thighs, chest, and head.

                Setup:
                Each player has a ball and sufficient space.

                Execution:
                - Juggling:
                    - Start with simple juggles (feet only).
                    - Progress to using thighs, chest, and head.
                    - Challenge: specific sequences (e.g., foot-thigh-head-thigh-foot).
                    - Challenge: number of consecutive juggles.
                - Aerial Control (Self-Serve):
                    - Player throws the ball in the air and controls it with different body parts.
                    - Focus on cushioning the ball and bringing it under control quickly.
                    - Practice controlling with inside of foot, outside, laces, thigh, chest.

                Variations:
                - Juggling in pairs or small groups, passing the ball without it touching the ground.
                - Juggling while moving.
                - "Keepy Uppy King": competition to see who can juggle the longest.
                """,
                imageName: "ballcontrol_juggling"
            ),
             DrillObject(
                name: "Box Dribbling & Shielding",
                category: .ballControl,
                durationMinutes: 15,
                repetitions: "2-3 minute rounds",
                shortDescription: "Protect the ball in tight spaces against a defender.",
                detailedDescription: """
                Focus: Shielding the ball, body positioning, close control under pressure, and recognizing opportunities to turn or escape.

                Setup:
                Create a 10x10 yard square (the "box").
                One attacker with a ball and one defender inside the box. Other players wait their turn.

                Execution:
                - The attacker's goal is to keep possession of the ball within the box for a set time (e.g., 30-60 seconds).
                - The defender tries to win the ball and dribble it out of the box.
                - Emphasize using the body to shield the ball, keeping the ball on the foot furthest from the defender, and using small touches.
                - If the attacker loses the ball or it goes out of play, roles can switch, or a new pair comes in.

                Variations:
                - Attacker scores a point if they can successfully turn the defender and dribble to one of the box's sides.
                - 2v1 (two attackers, one defender) to introduce passing options.
                - Limit the attacker to a small number of touches to encourage quick decisions.
                """,
                imageName: "ballcontrol_box_shielding"
            ),

            // === PASSING ===
            DrillObject(
                name: "Passing Triangle Drill",
                category: .passing,
                durationMinutes: 15,
                repetitions: "10-12 rounds per player",
                shortDescription: "Improve quick passing, movement, and communication in a triangle.",
                detailedDescription: """
                Focus: Accuracy and weight of pass, first touch, movement to support, communication, and understanding angles.

                Setup:
                Three cones in a triangle formation, approximately 10-15 yards apart.
                One player at each cone. One ball. Extra players can wait to rotate in.

                Execution (Example: Player A starts with ball):
                1.  Player A passes to Player B.
                2.  Player A follows their pass and takes Player B's position (or runs to create space).
                3.  Player B receives, passes to Player C.
                4.  Player B follows their pass or moves.
                5.  Player C receives, passes to the new Player A (original A or new player at A's cone).
                6.  Player C follows their pass or moves.
                Continue the pattern. Emphasize sharp passes, good first touch away from pressure (imaginary), and clear communication ("Man on!", "Time!").

                Variations:
                - One-touch passing: For advanced players.
                - Two-touch passing: Receive with one foot, pass with the other.
                - Give-and-go: Player A passes to B, B lays it off for A to run onto and pass to C.
                - Change direction: Coach calls "Change!" and players reverse the direction of passing.
                - Add a passive defender in the middle of the triangle.
                """,
                imageName: "passing_triangle_drill" // Use the image from your screenshot
            ),
            DrillObject(
                name: "Wall Pass & Shoot Drill",
                category: .passing, // Also Shooting
                durationMinutes: 15,
                repetitions: "10-15 shots per player",
                shortDescription: "Combine a wall pass (one-two) with a shot on goal.",
                detailedDescription: """
                Focus: Timing and accuracy of the wall pass, quality of the return pass, first touch towards goal, and shooting technique.

                Setup:
                A goal with a goalkeeper. A "wall player" (can be a coach or another player) positioned about 15-20 yards from goal, slightly to one side.
                A line of players with balls about 5-10 yards behind and to the side of the wall player, creating an angle for the shot.

                Execution:
                1.  The first player in line passes firmly to the wall player.
                2.  The player immediately makes a run into space towards the goal.
                3.  The wall player lays off a one-touch return pass into the path of the running player.
                4.  The running player takes a first touch (if needed) and shoots on goal.
                5.  Player retrieves their ball and joins the back of the line. Rotate the wall player periodically.

                Variations:
                - Vary the angle and distance of the initial pass and shot.
                - Wall player can be a rebound board or an actual wall if available.
                - Require a specific type of shot (e.g., driven, curled).
                - Add a passive defender追赶射门球员。
                """,
                imageName: "passing_wall_shoot" // Use the image from your screenshot
            ),
             DrillObject(
                name: "Possession Grid Game (e.g., 4v4+2)",
                category: .passing,
                durationMinutes: 20,
                repetitions: "Continuous play in rounds",
                shortDescription: "Improve team possession, passing, and support play.",
                detailedDescription: """
                Focus: Maintaining possession, quick and accurate passing, movement off the ball, creating passing lanes, communication, and transitioning between attack and defense.

                Setup:
                Create a grid (e.g., 20x25 yards) using cones.
                Two teams of equal numbers (e.g., 4v4, 5v5).
                Optionally, add 1 or 2 neutral "joker" players who always play with the team in possession.

                Execution:
                - Teams try to maintain possession of the ball.
                - A certain number of consecutive passes can score a point (e.g., 5 passes = 1 point).
                - If the defending team wins the ball, they try to achieve the pass target.
                - Encourage movement, communication, and using the width and depth of the grid.
                - Jokers provide numerical superiority for the team in possession.

                Variations:
                - Limit touches (e.g., maximum two touches).
                - Require a pass to a joker before scoring.
                - Add small goals at each end; teams can score by passing into them or maintaining possession for a set number of passes and then trying to score.
                - Change the size of the grid to alter the difficulty.
                """,
                imageName: "passing_possession_grid"
            ),
            DrillObject(
                name: "Switching Play Drill",
                category: .passing,
                durationMinutes: 15,
                repetitions: "10-12 successful switches per group",
                shortDescription: "Practice long passing to switch the point of attack.",
                detailedDescription: """
                Focus: Technique of long passing (driven pass, lofted pass), vision to see the switch, receiving long passes, and understanding when to switch play.

                Setup:
                Use half of a full-sized pitch, or a wide area (e.g., 40 yards wide x 30 yards long).
                Divide players into two groups, one on each side of the wide area.
                Each group has balls. Cones can mark target zones for receiving.

                Execution:
                - Player A from one group plays a long pass (switch) to Player B in the opposite group.
                - Player B controls the ball and then plays a long pass back to another player in Player A's original group.
                - Focus on the quality of the pass (accuracy, weight, trajectory) and the first touch of the receiver.
                - Encourage players to look up and identify the open player before passing.

                Variations:
                - Add a central player (or two) who receives a shorter pass, turns, and then plays the switch.
                - Introduce passive defenders in the middle to make players pass over or around them.
                - Make it a competition: first group to complete 10 successful switches.
                - Require the receiving player to then dribble towards a central cone before switching back.
                """,
                imageName: "passing_switching_play"
            ),

            // === FITNESS ===
            DrillObject(
                name: "Interval Sprints (Shuttle Runs)",
                category: .fitness,
                durationMinutes: 20,
                repetitions: "4-6 sets, with rest",
                shortDescription: "High-intensity sprints to improve anaerobic fitness and recovery.",
                detailedDescription: """
                Focus: Anaerobic capacity, speed, acceleration, deceleration, and ability to recover quickly between bursts of effort.

                Setup:
                Set up cones at various distances (e.g., 5, 10, 15, 20 yards from a starting line).

                Execution:
                - Player starts at the line.
                - On command, sprints to the first cone (5 yards) and touches the line/cone, sprints back to the start.
                - Immediately sprints to the second cone (10 yards) and back.
                - Continue for all marked distances (e.g., 5-10-15-20-15-10-5 yards). This is one set.
                - Rest for a specified period (e.g., 60-90 seconds) between sets.
                - Perform 4-6 sets.

                Variations:
                - Change the distances and number of shuttles.
                - Incorporate a ball: dribble to each cone and back.
                - Add a small agility component at each cone (e.g., side-steps around the cone).
                - "Suicide Sprints": Sprint to furthest cone first, then progressively shorter distances.
                """,
                imageName: "fitness_interval_sprints"
            ),
            DrillObject(
                name: "Agility & Reaction Circuit",
                category: .fitness,
                durationMinutes: 15,
                repetitions: "2-3 rounds of the circuit",
                shortDescription: "Circuit training to enhance agility, reaction time, and coordination.",
                detailedDescription: """
                Focus: Quickness, change of direction, reaction to visual/auditory cues, and overall body control.

                Setup:
                Set up a circuit with 4-6 stations. Examples:
                1.  Agility Ladder: Various footwork patterns.
                2.  Cone Weave: Sprinting/shuffling through closely placed cones.
                3.  Hurdle Jumps: Low hurdles for forward or lateral jumps.
                4.  Reaction Ball Drops: Coach drops a tennis ball, player reacts to catch it.
                5.  Color Cone Touch: Player stands in middle, coach calls a color, player sprints to touch corresponding cone and returns.

                Execution:
                - Players spend a set time at each station (e.g., 30-60 seconds) with a short rest (15-30 seconds) transitioning to the next.
                - Complete 2-3 full rounds of the circuit.

                Variations:
                - Vary the exercises at each station.
                - Incorporate a ball at some stations (e.g., dribbling through cone weave).
                - Make it competitive by timing players or counting successful repetitions.
                """,
                imageName: "fitness_agility_circuit"
            ),
            DrillObject(
                name: "Small-Sided Game (High Intensity)",
                category: .fitness, // Also tactical
                durationMinutes: 20,
                repetitions: "2-3 games of 5-7 minutes",
                shortDescription: "Game-based fitness through intense small-sided matches.",
                detailedDescription: """
                Focus: Match-specific endurance, repeated sprint ability, decision-making under fatigue, and tactical understanding in a game context.

                Setup:
                Create a small pitch (e.g., 30x20 yards or 40x25 yards) with small goals or target zones.
                Divide players into small teams (e.g., 3v3, 4v4). Keep extra ballspitchside for quick restarts.

                Execution:
                - Play a normal game with high intensity.
                - Coach ensures quick restarts if the ball goes out of play.
                - Encourage constant movement, pressing, and quick transitions.
                - Play for a set duration (e.g., 5-7 minutes), then have a short rest (1-2 minutes) before the next game.
                - Coach can impose conditions to increase intensity (e.g., max 2 touches, all players must be in attacking half to score).

                Variations:
                - Vary team sizes and pitch dimensions.
                - Use multiple balls to keep the game flowing.
                - Introduce "King of the Court" style where winning team stays on.
                """,
                imageName: "fitness_small_sided_game" // Use 4v4 image from your screenshot
            ),
            DrillObject(
                name: "Plyometric Power Jumps",
                category: .fitness,
                durationMinutes: 10,
                repetitions: "3-4 sets of 6-8 reps per exercise",
                shortDescription: "Develop explosive power and strength with jump training.",
                detailedDescription: """
                Focus: Explosive leg power, vertical jump height, horizontal jump distance, and fast-twitch muscle fiber activation.

                Setup:
                Open space. Optional: low boxes or hurdles. Ensure proper landing surface.
                Important: Ensure players have a good strength base before performing intense plyometrics. Proper technique is crucial to prevent injury.

                Execution:
                Perform a series of plyometric exercises with maximal effort and adequate rest between sets.
                1.  Box Jumps: Jump onto a sturdy box, step down. (6-8 reps)
                2.  Broad Jumps: Jump forward as far as possible, landing softly. (6-8 reps)
                3.  Tuck Jumps: Jump vertically, bringing knees to chest. (6-8 reps)
                4.  Lateral Bounds (Single Leg Hops): Hop (6-8 reps per leg)
                Rest 60-90 seconds between sets.

                Variations:
                - Vary box height.
                - Combine jumps (e.g., broad jump into a vertical jump).
                - Depth Jumps (stepping off a low box and immediately exploding upwards). Use with caution and proper instruction.
                """,
                imageName: "fitness_plyometrics"
            )
            // ... добавьте другие категории и упражнения ...
        ]
    }
}
