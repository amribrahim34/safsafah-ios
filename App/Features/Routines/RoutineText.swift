import SafsafahCore

/// The tabs of a routine's schedule.
enum StepGroup: CaseIterable {
    case morning, evening, extras

    var label: String {
        switch self {
        case .morning: return "☀️ " + L("الصباح", "Morning")
        case .evening: return "🌙 " + L("المساء", "Evening")
        case .extras: return "📅 " + L("إضافات", "Extras")
        }
    }

    func steps(_ schedule: RoutineSchedule) -> [RoutineStep] {
        switch self {
        case .morning: return schedule.morning
        case .evening: return schedule.evening
        case .extras: return schedule.extras
        }
    }
}

extension RoutinePeriod {
    var label: String {
        switch self {
        case .am: return L("صباحًا", "Morning")
        case .pm: return L("مساءً", "Evening")
        case .both: return L("صباحًا ومساءً", "Morning & evening")
        }
    }
}

extension RoutineStep {
    var frequencyLabel: String {
        let onceAWeek = L("مرة في الأسبوع", "Once a week")
        switch frequency {
        case .daily: return L("يوميًا", "Every day")
        case .everyOtherDay: return L("يوم بعد يوم", "Every other day")
        case .timesPerWeek:
            return timesPerWeek.map { L("\($0) مرات في الأسبوع", "\($0) times a week") } ?? onceAWeek
        case .weekly: return onceAWeek
        case .asNeeded: return L("عند الحاجة", "When needed")
        }
    }
}
