//
//  CalendarView.swift
//  MiAuAu
//
//  Created by Francisco Juan on 28/08/25.
//


//
//  CalendarView.swift
//  MiAuAu
//
//  Created by Francisco Juan on 28/08/25.
//

import SwiftUI
import SwiftData

struct CalendarView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var pets: [Pet]
    @State private var selectedDate = Date()
    @State private var currentMonth = Date()
    
    var body: some View {
        NavigationStack {
            ZStack {
                
                VStack(spacing: 0) {
                    // Header
                    headerView
                    
                    // Calendar
                    calendarView
                    
                    // Events for selected date
                    eventsView
                    
                    Spacer()
                }
            }
        }
    }
    
    // MARK: - Header
    private var headerView: some View {
        HStack {
            Text("Calendário")
                .font(.system(size: 32, weight: .bold))
                .foregroundColor(.white)
            
            Spacer()
            
            Button(action: {
                // Configurações
            }) {
                Image(systemName: "gearshape.fill")
                    .foregroundColor(.white)
                    .frame(width: 32, height: 32)
                    .background(Color.gray.opacity(0.3))
                    .clipShape(Circle())
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .padding(.bottom, 16)
    }
    
    // MARK: - Calendar
    private var calendarView: some View {
        VStack(spacing: 0) {
            // Month navigation
            HStack {
                Button(action: {
                    changeMonth(-1)
                }) {
                    Image(systemName: "chevron.left")
                        .foregroundColor(.blue)
                        .font(.system(size: 16, weight: .medium))
                }
                
                Spacer()
                
                Text(monthYearString(currentMonth))
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                
                Spacer()
                
                Button(action: {
                    changeMonth(1)
                }) {
                    Image(systemName: "chevron.right")
                        .foregroundColor(.blue)
                        .font(.system(size: 16, weight: .medium))
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 16)
            
            // Days of week
            HStack {
                ForEach(daysOfWeek, id: \.self) { day in
                    Text(day)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.gray)
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 8)
            
            // Calendar grid
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 8) {
                ForEach(calendarDays, id: \.self) { date in
                    if let date = date {
                        dayView(date: date)
                    } else {
                        Text("")
                            .frame(height: 40)
                    }
                }
            }
            .padding(.horizontal, 16)
        }
        .padding(.bottom, 24)
    }
    
    // MARK: - Day View
    private func dayView(date: Date) -> some View {
        Button(action: {
            selectedDate = date
        }) {
            ZStack {
                Circle()
                    .fill(isSameDay(date, selectedDate) ? Color.blue : Color.clear)
                    .frame(width: 40, height: 40)
                
                Text("\(Calendar.current.component(.day, from: date))")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(isSameDay(date, selectedDate) ? .white : 
                                   (isToday(date) ? .blue : 
                                    (isSameMonth(date, currentMonth) ? .white : .gray)))
                
                // Event indicator
                if hasEvents(for: date) {
                    Circle()
                        .fill(Color.orange)
                        .frame(width: 6, height: 6)
                        .offset(y: 12)
                }
            }
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    // MARK: - Events View
    private var eventsView: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Eventos para \(formatSelectedDate())")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                
                Spacer()
                
                Button(action: {
                    // Adicionar evento
                }) {
                    Image(systemName: "plus")
                        .foregroundColor(.blue)
                        .font(.system(size: 16, weight: .medium))
                }
            }
            .padding(.horizontal, 16)
            
            ScrollView {
                LazyVStack(spacing: 1) {
                    ForEach(eventsForSelectedDate, id: \.id) { event in
                        eventRow(event: event)
                    }
                    
                    if eventsForSelectedDate.isEmpty {
                        Text("Nenhum evento para este dia")
                            .font(.system(size: 16))
                            .foregroundColor(.gray)
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding(.vertical, 32)
                    }
                }
            }
        }
    }
    
    // MARK: - Event Row
    private func eventRow(event: CalendarEvent) -> some View {
        HStack(spacing: 12) {
            Rectangle()
                .fill(event.color)
                .frame(width: 4)
                .cornerRadius(2)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(event.title)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.white)
                
                Text(event.description)
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
                    .lineLimit(2)
                
                Text(formatEventTime(event.date))
                    .font(.system(size: 12))
                    .foregroundColor(.gray.opacity(0.7))
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.gray)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.gray.opacity(0.1))
    }
    
    // MARK: - Computed Properties
    private var daysOfWeek: [String] {
        ["Dom", "Seg", "Ter", "Qua", "Qui", "Sex", "Sáb"]
    }
    
    private var calendarDays: [Date?] {
        let calendar = Calendar.current
        let startOfMonth = calendar.dateInterval(of: .month, for: currentMonth)?.start ?? currentMonth
        let range = calendar.range(of: .day, in: .month, for: currentMonth) ?? 1..<32
        
        let firstWeekday = calendar.component(.weekday, from: startOfMonth)
        let numberOfDaysInMonth = range.count
        
        var days: [Date?] = []
        
        // Add empty days for the beginning of the month
        for _ in 1..<firstWeekday {
            days.append(nil)
        }
        
        // Add days of the month
        for day in 1...numberOfDaysInMonth {
            if let date = calendar.date(byAdding: .day, value: day - 1, to: startOfMonth) {
                days.append(date)
            }
        }
        
        return days
    }
    
    private var eventsForSelectedDate: [CalendarEvent] {
        // Sample events - in a real app, these would come from your data model
        sampleEvents.filter { isSameDay($0.date, selectedDate) }
    }
    
    private var sampleEvents: [CalendarEvent] {
        [
            CalendarEvent(
                title: "Consulta veterinária - Perna de Rato",
                description: "Consulta de rotina",
                date: Date(),
                color: .blue
            ),
            CalendarEvent(
                title: "Vacina - Ralph",
                description: "Vacina antirrábica",
                date: Calendar.current.date(byAdding: .day, value: 1, to: Date()) ?? Date(),
                color: .green
            ),
            CalendarEvent(
                title: "Mesversário - Ana",
                description: "Comemoração de mais um mês",
                date: Calendar.current.date(byAdding: .day, value: 5, to: Date()) ?? Date(),
                color: .orange
            )
        ]
    }
    
    // MARK: - Helper Methods
    private func changeMonth(_ value: Int) {
        if let newMonth = Calendar.current.date(byAdding: .month, value: value, to: currentMonth) {
            currentMonth = newMonth
        }
    }
    
    private func monthYearString(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        formatter.locale = Locale(identifier: "pt_BR")
        return formatter.string(from: date).capitalized
    }
    
    private func isSameDay(_ date1: Date, _ date2: Date) -> Bool {
        Calendar.current.isDate(date1, inSameDayAs: date2)
    }
    
    private func isToday(_ date: Date) -> Bool {
        Calendar.current.isDateInToday(date)
    }
    
    private func isSameMonth(_ date1: Date, _ date2: Date) -> Bool {
        Calendar.current.isDate(date1, equalTo: date2, toGranularity: .month)
    }
    
    private func hasEvents(for date: Date) -> Bool {
        sampleEvents.contains { isSameDay($0.date, date) }
    }
    
    private func formatSelectedDate() -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .long
        formatter.locale = Locale(identifier: "pt_BR")
        return formatter.string(from: selectedDate)
    }
    
    private func formatEventTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        formatter.locale = Locale(identifier: "pt_BR")
        return formatter.string(from: date)
    }
}

// MARK: - Calendar Event Model
struct CalendarEvent: Identifiable {
    let id = UUID()
    let title: String
    let description: String
    let date: Date
    let color: Color
}

#Preview {
    CalendarView()
        .modelContainer(for: [Pet.self, Owner.self, Medication.self, Note.self])
}
