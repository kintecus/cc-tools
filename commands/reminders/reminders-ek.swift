#!/usr/bin/env swift
//
// reminders-ek — EventKit-backed Reminders CLI for the /reminders skill.
//
// Replaces the AppleScript write path, which had two failure modes: a cold
// `tell application "Reminders"` regularly exceeded the 120s AppleEvent
// timeout, and a timed-out create had often already saved, so a retry made a
// duplicate. EventKit saves synchronously and needs no running app.
//
// Usage:
//   reminders-ek lists
//   reminders-ek list     [--list NAME] [--completed] [--title TEXT]
//   reminders-ek add      --list NAME --title TEXT [--due "YYYY-MM-DD[ HH:MM]"]
//                         [--notes TEXT] [--priority high|medium|low|none] [--no-alarm]
//   reminders-ek complete --id ID ...
//   reminders-ek reschedule --id ID --due "YYYY-MM-DD[ HH:MM]" [--no-alarm]
//   reminders-ek delete   --id ID ...
//
// A date-only --due makes an all-day reminder (Reminders.app notifies at its
// own default time). A timed --due also gets an alert at that time unless
// --no-alarm is passed: the alert is the point of a timed reminder. IDs are
// EventKit calendarItemIdentifiers, printed by `add` and `list`.
//

import EventKit
import Foundation

// MARK: - Arguments

struct Args {
    var flags: [String: [String]] = [:]

    init(_ argv: [String]) {
        var i = 0
        while i < argv.count {
            let a = argv[i]
            guard a.hasPrefix("--") else { die("unexpected argument \"\(a)\"") }
            let key = String(a.dropFirst(2))
            if i + 1 < argv.count && !argv[i + 1].hasPrefix("--") {
                flags[key, default: []].append(argv[i + 1])
                i += 2
            } else {
                flags[key, default: []].append("true")
                i += 1
            }
        }
    }

    func one(_ k: String) -> String? { flags[k]?.last }
    func all(_ k: String) -> [String] { flags[k] ?? [] }
    func has(_ k: String) -> Bool { flags[k] != nil }
    func require(_ k: String) -> String {
        guard let v = one(k) else { die("missing required --\(k)") }
        return v
    }
}

func die(_ msg: String) -> Never {
    FileHandle.standardError.write(Data(("error: " + msg + "\n").utf8))
    exit(1)
}

// MARK: - Store access

func grantedStore() -> EKEventStore {
    let store = EKEventStore()
    let sem = DispatchSemaphore(value: 0)
    var ok = false
    if #available(macOS 14.0, *) {
        store.requestFullAccessToReminders { granted, _ in ok = granted; sem.signal() }
    } else {
        store.requestAccess(to: .reminder) { granted, _ in ok = granted; sem.signal() }
    }
    sem.wait()
    guard ok else {
        die("Reminders access denied. System Settings > Privacy & Security > Reminders, enable your terminal.")
    }
    return store
}

func list(named name: String, in store: EKEventStore) -> EKCalendar {
    let all = store.calendars(for: .reminder)
    let matches = all.filter { $0.title == name }
    if matches.isEmpty {
        let known = all.map(\.title).sorted().joined(separator: ", ")
        die("no list titled \"\(name)\". Available: \(known)")
    }
    if matches.count > 1 {
        die("\(matches.count) lists titled \"\(name)\" (sources: \(matches.map { $0.source.title }.joined(separator: ", ")))")
    }
    return matches[0]
}

func reminder(id: String, in store: EKEventStore) -> EKReminder {
    guard let r = store.calendarItem(withIdentifier: id) as? EKReminder else {
        die("no reminder with id \(id)")
    }
    return r
}

func fetch(_ pred: NSPredicate, _ store: EKEventStore) -> [EKReminder] {
    let sem = DispatchSemaphore(value: 0)
    var out: [EKReminder] = []
    store.fetchReminders(matching: pred) { found in out = found ?? []; sem.signal() }
    sem.wait()
    return out
}

// MARK: - Dates

func formatter(_ pattern: String) -> DateFormatter {
    let f = DateFormatter()
    f.locale = Locale(identifier: "en_US_POSIX")
    f.timeZone = .current
    f.dateFormat = pattern
    return f
}

let timedFmt = formatter("yyyy-MM-dd HH:mm")
let dayFmt = formatter("yyyy-MM-dd")
let stampFmt = formatter("yyyy-MM-dd (EEE) HH:mm")
let dayStampFmt = formatter("yyyy-MM-dd (EEE)")

/// Returns the due components plus the alarm date (nil for all-day).
func parseDue(_ s: String) -> (DateComponents, Date?) {
    let cal = Calendar.current
    if let d = timedFmt.date(from: s) {
        var c = cal.dateComponents([.year, .month, .day, .hour, .minute], from: d)
        c.timeZone = .current
        return (c, d)
    }
    if let d = dayFmt.date(from: s) {
        return (cal.dateComponents([.year, .month, .day], from: d), nil)
    }
    die("cannot parse --due \"\(s)\" — use YYYY-MM-DD or \"YYYY-MM-DD HH:MM\"")
}

func applyDue(_ raw: String, to r: EKReminder, alarm: Bool) {
    let (comps, at) = parseDue(raw)
    r.dueDateComponents = comps
    r.alarms = nil
    if alarm, let at { r.addAlarm(EKAlarm(absoluteDate: at)) }
}

func describe(_ r: EKReminder) -> String {
    var due = "no due"
    if let c = r.dueDateComponents, let d = Calendar.current.date(from: c) {
        due = c.hour == nil ? dayStampFmt.string(from: d) : stampFmt.string(from: d)
    }
    let state = r.isCompleted ? " | done" : ""
    return "\(due) | \(r.title ?? "") | \(r.calendar.title) | alarms=\(r.alarms?.count ?? 0)\(state) | id=\(r.calendarItemIdentifier)"
}

// MARK: - Subcommands

func cmdLists(_ store: EKEventStore) {
    for cal in store.calendars(for: .reminder).sorted(by: { $0.title < $1.title }) {
        print("\(cal.title)\t[\(cal.allowsContentModifications ? "rw" : "ro")]\t\(cal.source.title)")
    }
}

func cmdList(_ args: Args, _ store: EKEventStore) {
    let cals = args.one("list").map { [list(named: $0, in: store)] }
    let pred = args.has("completed")
        ? store.predicateForCompletedReminders(withCompletionDateStarting: nil, ending: nil, calendars: cals)
        : store.predicateForIncompleteReminders(withDueDateStarting: nil, ending: nil, calendars: cals)
    let title = args.one("title")
    let dueDate: (EKReminder) -> Date = { r in
        r.dueDateComponents.flatMap { Calendar.current.date(from: $0) } ?? .distantFuture
    }
    let found = fetch(pred, store)
        .filter { r in title == nil || r.title == title }
        .sorted { dueDate($0) < dueDate($1) }
    if found.isEmpty { print("no matching reminders") }
    found.forEach { print(describe($0)) }
}

func cmdAdd(_ args: Args, _ store: EKEventStore) {
    let cal = list(named: args.require("list"), in: store)
    guard cal.allowsContentModifications else { die("list \"\(cal.title)\" is read-only") }
    let r = EKReminder(eventStore: store)
    r.calendar = cal
    r.title = args.require("title")
    r.notes = args.one("notes")
    if let p = args.one("priority") {
        let scale = ["high": 1, "medium": 5, "low": 9, "none": 0]
        guard let v = scale[p] else { die("--priority must be high, medium, low, or none") }
        r.priority = v
    }
    if let due = args.one("due") { applyDue(due, to: r, alarm: !args.has("no-alarm")) }
    do {
        try store.save(r, commit: true)
        print("created \(describe(r))")
    } catch {
        die("create failed: \(error.localizedDescription)")
    }
}

func cmdComplete(_ args: Args, _ store: EKEventStore) {
    let ids = args.all("id")
    guard !ids.isEmpty else { die("complete requires --id (repeatable)") }
    let targets = ids.map { reminder(id: $0, in: store) }   // resolve all before changing any
    for r in targets {
        r.isCompleted = true
        do {
            try store.save(r, commit: true)
            print("completed \(describe(r))")
        } catch {
            die("complete failed for \(describe(r)): \(error.localizedDescription)")
        }
    }
}

func cmdReschedule(_ args: Args, _ store: EKEventStore) {
    let r = reminder(id: args.require("id"), in: store)
    applyDue(args.require("due"), to: r, alarm: !args.has("no-alarm"))
    do {
        try store.save(r, commit: true)
        print("rescheduled \(describe(r))")
    } catch {
        die("reschedule failed: \(error.localizedDescription)")
    }
}

func cmdDelete(_ args: Args, _ store: EKEventStore) {
    let ids = args.all("id")
    guard !ids.isEmpty else { die("delete requires --id (repeatable)") }
    let targets = ids.map { reminder(id: $0, in: store) }
    for r in targets {
        let label = describe(r)
        do {
            try store.remove(r, commit: true)
            print("deleted \(label)")
        } catch {
            die("delete failed for \(label): \(error.localizedDescription)")
        }
    }
}

// MARK: - Entry point

let argv = Array(CommandLine.arguments.dropFirst())
guard let sub = argv.first, !sub.hasPrefix("--") else {
    die("usage: reminders-ek <lists|list|add|complete|reschedule|delete> [flags] (see header comment)")
}
let args = Args(Array(argv.dropFirst()))
let store = grantedStore()

switch sub {
case "lists": cmdLists(store)
case "list": cmdList(args, store)
case "add": cmdAdd(args, store)
case "complete": cmdComplete(args, store)
case "reschedule": cmdReschedule(args, store)
case "delete": cmdDelete(args, store)
default: die("unknown subcommand \"\(sub)\"")
}
