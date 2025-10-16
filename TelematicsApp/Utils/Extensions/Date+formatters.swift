//
//  Date+formatters.swift
//  TelematicsApp
//
//  Created by Gusakovsky, Sergey on 24/09/2024.
//  Copyright © 2024 DATA MOTION PTE. LTD. All rights reserved.
//

import Foundation

enum WeekDay: Int {
    case sunday = 1, monday, tuesday, wednesday, thursday, friday, saturday
}

extension Date {
    
    public static var sharedCalendar = Calendar.autoupdatingCurrent
    
    static func - (lhs: Date, rhs: Date) -> TimeInterval {
        return lhs.timeIntervalSinceReferenceDate - rhs.timeIntervalSinceReferenceDate
    }
    
    // MARK: - Components
    func get(_ components: Calendar.Component..., calendar: Calendar = Date.sharedCalendar) -> DateComponents {
        return calendar.dateComponents(Set(components), from: self)
    }
    
    func get(_ component: Calendar.Component, calendar: Calendar = Date.sharedCalendar) -> Int {
        return calendar.component(component, from: self)
    }
    
    // MARK: - Properties
    var startOfDay: Date {
        return Date.sharedCalendar.startOfDay(for: self)
    }
    
    var endOfDay: Date {
        var components = DateComponents()
        components.day = 1
        components.second = -1
        return Date.sharedCalendar.date(byAdding: components, to: startOfDay)!
    }
    
    var startOfNextDay: Date {
        var components = DateComponents()
        components.day = 1
        return Date.sharedCalendar.date(byAdding: components, to: self.startOfDay) ?? Date()
    }
    
    var startOfMonth: Date {
        let components = Calendar.current.dateComponents([.year, .month], from: startOfDay)
        return Date.sharedCalendar.date(from: components)!
    }
    
    var startOfYear: Date {
        let components = Calendar.current.dateComponents([.year,], from: startOfDay)
        return Date.sharedCalendar.date(from: components)!
    }
    
    var endOfMonth: Date {
        var components = DateComponents()
        components.month = 1
        components.second = -1
        return Date.sharedCalendar.date(byAdding: components, to: startOfMonth)!
    }
    
    var endOfYear: Date {
        var components = DateComponents()
        components.year = 1
        components.second = -1
        return Date.sharedCalendar.date(byAdding: components, to: startOfYear)!
    }
    
    var startOfWeek: Date {
        let gregorian = Calendar(identifier: .gregorian)
        let sunday = gregorian.date(from: gregorian.dateComponents([.yearForWeekOfYear, .weekOfYear], from: startOfDay))!
        return gregorian.date(byAdding: .day, value: 1, to: sunday)!
    }
    
    var endOfWeek: Date {
        let gregorian = Calendar(identifier: .gregorian)
        let sunday = gregorian.date(from: gregorian.dateComponents([.yearForWeekOfYear, .weekOfYear], from: startOfDay))!
        return gregorian.date(byAdding: .day, value: 7, to: sunday)!.endOfDay
    }
    
    var yearAgo: Date {
        var components = DateComponents()
        components.year = -1
        components.day = 1
        return Date.sharedCalendar.date(byAdding: components, to: self) ?? Date()
    }
    
    var monthAgo: Date {
        var components = DateComponents()
        components.month = -1
        components.day = 1
        return Date.sharedCalendar.date(byAdding: components, to: self) ?? Date()
    }
    
    var weekAgo: Date {
        var components = DateComponents()
        components.weekOfYear = -1
        components.day = 1
        return Date.sharedCalendar.date(byAdding: components, to: self) ?? Date()
    }
    
    var dayAgo: Date {
        var components = DateComponents()
        components.day = -1
        return Date.sharedCalendar.date(byAdding: components, to: Date()) ?? Date()
    }
    
    var weekday: WeekDay {
        let weekDay = Date.sharedCalendar.component(.weekday, from: self)
        return WeekDay(rawValue: weekDay) ?? .monday
    }
    
    public var isDateInThisWeek: Bool {
        Date.sharedCalendar.isDate(self, equalTo: Date(), toGranularity: .weekOfYear)
    }
    
    public var isDateInThisMonth: Bool {
        Date.sharedCalendar.isDate(self, equalTo: Date(), toGranularity: .month)
    }
    
    public var numberOfDaysInCurrentMonth: Int? {
        Date.sharedCalendar.range(of: .day, in: .month, for: self)?.count
    }
    
    func addOrSubtractDay(day: Int) -> Date {
        Date.sharedCalendar.date(byAdding: .day, value: day, to: self)!
    }
    
    func addOrSubtractWeek(week: Int) -> Date {
        Date.sharedCalendar.date(byAdding: .weekOfYear, value: week, to: self)!
    }
    
    func addOrSubtractMonth(month: Int) -> Date {
        Date.sharedCalendar.date(byAdding: .month, value: month, to: self)!
    }
    
    func addOrSubtractYear(year: Int) -> Date {
        Date.sharedCalendar.date(byAdding: .year, value: year, to: self)!
    }
    
    static func dateFromDateTimeString(string: String) -> Date? {
        Formatters.dateTimeFormatter.date(from: string)
    }
    
    static func dateFromDayMonthYearString(string: String) -> Date? {
        Formatters.dayMonthYearFormatter.date(from: string)
    }
    
    static func dateFromFullDateString(string: String) -> Date? {
        Formatters.fullDateFormatter.date(from: string)
    }
    
    static func dateISO8601String(string: String) -> Date? {
        Formatters.ISO8601Formatter.date(from: string)
    }
    
    var dateTimeString: String {
        Formatters.dateTimeFormatter.string(from: self)
    }
    
    var monthDayYearString: String {
        Formatters.monthDayYearFormatter.string(from: self)
    }
    
    var fullDateString: String {
        Formatters.fullDateFormatter.string(from: self)
    }
    
    var ISO8601String: String {
        Formatters.ISO8601Formatter.string(from: self)
    }
    
    var isoString: String {
        Formatters.isoFormatter.string(from: self)
    }
    
    var readableDateString: String {
        Formatters.readableDateFormatter.string(from: self)
    }
    
    
    var dayMonthYear24TimeString: String {
        Formatters.dayMonthYear24TimeFormatter.string(from: self)
    }
    
    var monthDayYear24TimeString: String {
        Formatters.monthDayYear24TimeFormatter.string(from: self)
    }
    
    var dayMonthYear12TimeString: String {
        Formatters.dayMonthYear12TimeFormatter.string(from: self)
    }
    
    var monthDayYear12TimeString: String {
        Formatters.monthDayYear12TimeFormatter.string(from: self)
    }
    
    var dateTimeMmDd24String: String {
        Formatters.dateTimeMmDd24Formatter.string(from: self)
    }
    
    var dateTimeDdMmAmPmString: String {
        Formatters.dateTimeDdMmAmPmFormatter.string(from: self)
    }
    
    var dateTimeDdMm24String: String {
        Formatters.dateTimeDdMm24Formatter.string(from: self)
    }
    
    var dateTimeMmDdAmPmString: String {
        Formatters.dateTimeMmDdAmPmFormatter.string(from: self)
    }
    
    // MARK: - Spetial date
    func getOdometerDateString() -> String {
        var result = self.dayMonthYear24TimeString
        let needMonthDayDateFormat = UserDefaults.standard.bool(forKey: "needDateSpecialFormat")
        let needAmPmTimeFormat = UserDefaults.standard.bool(forKey: "needAmPmFormat")
        
        if needMonthDayDateFormat || needAmPmTimeFormat {
            if needMonthDayDateFormat && !needAmPmTimeFormat {
                result = self.monthDayYear24TimeString
            } else if !needMonthDayDateFormat && needAmPmTimeFormat {
                result = self.dayMonthYear12TimeString
            } else if needMonthDayDateFormat && needAmPmTimeFormat {
                result = self.monthDayYear12TimeString
            }
        }
        
        return result
    }
    
    func getTripDateString() -> String {
        var result = self.dateTimeString
        let needMonthDayDateFormat = UserDefaults.standard.bool(forKey: "needDateSpecialFormat")
        let needAmPmTimeFormat = UserDefaults.standard.bool(forKey: "needAmPmFormat")
        
        if needMonthDayDateFormat || needAmPmTimeFormat {
            if needMonthDayDateFormat && !needAmPmTimeFormat {
                result = self.dateTimeMmDd24String
            } else if !needMonthDayDateFormat && needAmPmTimeFormat {
                result = self.dateTimeDdMmAmPmString
            } else if needMonthDayDateFormat && needAmPmTimeFormat {
                result = self.dateTimeDdMm24String
            }
        }
        
        return result
    }
    
    // MARK: - Formatters
    private struct Formatters {
        
        static let ISO8601Formatter: ISO8601DateFormatter = {
            let formatter = ISO8601DateFormatter()
            formatter.formatOptions = [.withInternetDateTime]
            return formatter
        }()
        
        static let isoFormatter: DateFormatter = {
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"
            formatter.locale = Locale(identifier: "en_US_POSIX")
            formatter.timeZone = TimeZone(identifier: "UTC")
            return formatter
        }()
        
        static let dayMonthYearFormatter: DateFormatter = {
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy-MM-dd"
            formatter.locale = Locale(identifier: "en_US_POSIX")
            formatter.timeZone = TimeZone(identifier: "UTC")
            return formatter
        }()
        
        static let monthDayYearFormatter: DateFormatter = {
            let formatter = DateFormatter()
            formatter.dateFormat = "MM/dd/yyyy"
            formatter.locale = Locale(identifier: "en_US_POSIX")
            formatter.timeZone = TimeZone(identifier: "UTC")
            return formatter
        }()
        
        static let fullDateFormatter: DateFormatter = {
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
            formatter.locale = Locale(identifier: "en_US_POSIX")
            formatter.timeZone = TimeZone(identifier: "UTC")
            return formatter
        }()
        
        static let dayMonthYear24TimeFormatter: DateFormatter = {
            let formatter = DateFormatter()
            formatter.dateFormat = "dd/MM/yyyy HH:mm"
            formatter.locale = Locale(identifier: "en_US_POSIX")
            formatter.timeZone = TimeZone(identifier: "UTC")
            return formatter
        }()
        
        static let monthDayYear24TimeFormatter: DateFormatter = {
            let formatter = DateFormatter()
            formatter.dateFormat = "MM/dd/yyyy HH:mm"
            formatter.locale = Locale(identifier: "en_US_POSIX")
            formatter.timeZone = TimeZone(identifier: "UTC")
            return formatter
        }()
        
        static let dayMonthYear12TimeFormatter: DateFormatter = {
            let formatter = DateFormatter()
            formatter.dateFormat = "dd/MM/yyyy h:mm a"
            formatter.amSymbol = "AM"
            formatter.pmSymbol = "PM"
            formatter.locale = Locale(identifier: "en_US_POSIX")
            formatter.timeZone = TimeZone(identifier: "UTC")
            return formatter
        }()
        
        static let monthDayYear12TimeFormatter: DateFormatter = {
            let formatter = DateFormatter()
            formatter.dateFormat = "MM/dd/yyyy h:mm a"
            formatter.amSymbol = "AM"
            formatter.pmSymbol = "PM"
            formatter.locale = Locale(identifier: "en_US_POSIX")
            formatter.timeZone = TimeZone(identifier: "UTC")
            return formatter
        }()
        
        static let dateTimeFormatter: DateFormatter = {
            let formatter = DateFormatter()
            formatter.dateFormat = "dd.MM, HH:mm"
            formatter.locale = Locale.current
            formatter.timeZone = TimeZone.current
            return formatter
        }()
        
        static let dateTimeMmDd24Formatter: DateFormatter = {
            let formatter = DateFormatter()
            formatter.dateFormat = "MM/dd, HH:mm"
            formatter.locale = Locale.current
            formatter.timeZone = TimeZone.current
            return formatter
        }()
        
        static let dateTimeDdMmAmPmFormatter: DateFormatter = {
            let formatter = DateFormatter()
            formatter.dateFormat = "dd.MM, hh:mma"
            formatter.locale = Locale.current
            formatter.timeZone = TimeZone.current
            return formatter
        }()
        
        static let dateTimeDdMm24Formatter: DateFormatter = {
            let formatter = DateFormatter()
            formatter.dateFormat = "dd.MM, HH:mm"
            formatter.locale = Locale.current
            formatter.timeZone = TimeZone.current
            return formatter
        }()
        
        static let dateTimeMmDdAmPmFormatter: DateFormatter = {
            let formatter = DateFormatter()
            formatter.dateFormat = "dd.MM, HH:mm"
            formatter.locale = Locale.current
            formatter.timeZone = TimeZone.current
            return formatter
        }()
        
        static let readableDateFormatter: DateFormatter = {
            let formatter = DateFormatter()
            formatter.dateFormat = "MMMM d, yyyy"
            formatter.locale = Locale.current
            formatter.timeZone = TimeZone.current
            return formatter
        }()
    }
    
}
