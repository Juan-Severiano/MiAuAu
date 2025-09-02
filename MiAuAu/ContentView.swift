//
//  ContentView.swift
//  MiAuAu
//
//  Created by Francisco Juan on 28/08/25.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    
    var body: some View {
        TabView {
            HomeView()
                .tabItem {
                    Image(systemName: "house.fill")
                    Text("Home")
                }
            
            PetsView()
                .tabItem {
                    Image(systemName: "pawprint.fill")
                    Text("Pets")
                }
            
            NotesView()
                .tabItem {
                    Image(systemName: "note.text")
                    Text("Notas")
                }
            
            CalendarView()
                .tabItem {
                    Image(systemName: "calendar")
                    Text("Calendário")
                }
        }
        .preferredColorScheme(.dark)
        .accentColor(.blue)
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [Pet.self, Owner.self, Medication.self, Note.self])
}
