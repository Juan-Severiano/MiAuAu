//
//  NotesView.swift
//  MiAuAu
//
//  Created by Francisco Juan on 28/08/25.
//

import SwiftUI
import SwiftData

struct NotesView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var notes: [Note]
    @State private var searchText = ""
    
    var body: some View {
        NavigationStack {
            ZStack {
                
                VStack(spacing: 0) {
                    // Header
                    headerView
                    
                    // Title
                    titleView
                    
                    // Search Bar
                    searchBar
                    
                    // Notes List
                    ScrollView {
                        LazyVStack(spacing: 1) {
                            ForEach(filteredNotes) { note in
                                NavigationLink {
                                    NoteDetailView(note: note)
                                } label: {
                                    noteRow(note: note)
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                            
                            // Add Note Button
                            addNoteButton
                        }
                        .padding(.top, 16)
                    }
                    
                    Spacer()
                }
            }
        }
    }
    
    // MARK: - Computed Properties
    private var filteredNotes: [Note] {
        if searchText.isEmpty {
            return notes.sorted { $0.createdAt > $1.createdAt }
        } else {
            return notes.filter { note in
                note.title.localizedCaseInsensitiveContains(searchText) ||
                note.desc.localizedCaseInsensitiveContains(searchText)
            }.sorted { $0.createdAt > $1.createdAt }
        }
    }
    
    // MARK: - Header
    private var headerView: some View {
        HStack {
            Text("Notas")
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
    }
    
    // MARK: - Title
    private var titleView: some View {
        HStack {
            Spacer()
        }
        .padding(.bottom, 16)
    }
    
    // MARK: - Search Bar
    private var searchBar: some View {
        HStack {
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.gray)
                    .font(.system(size: 16))
                
                TextField("Buscar notas", text: $searchText)
                    .foregroundColor(.white)
                    .font(.system(size: 16))
                
                if !searchText.isEmpty {
                    Button(action: {
                        searchText = ""
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.gray)
                            .font(.system(size: 16))
                    }
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(Color.gray.opacity(0.2))
            .cornerRadius(8)
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 16)
    }
    
    // MARK: - Note Row
    private func noteRow(note: Note) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(note.title)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.white)
                    .lineLimit(1)
                
                Text(note.desc)
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
                    .lineLimit(2)
                
                Text(formatDate(note.createdAt))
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
    
    // MARK: - Add Note Button
    private var addNoteButton: some View {
        Button(action: {
            // Criar nova nota
            createNewNote()
        }) {
            HStack {
                Image(systemName: "plus")
                    .foregroundColor(.blue)
                    .font(.system(size: 16))
                
                Text("Nova nota")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.blue)
                
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 16)
            .background(Color.gray.opacity(0.1))
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    // MARK: - Helper Methods
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .short
        formatter.locale = Locale(identifier: "pt_BR")
        return formatter.string(from: date)
    }
    
    private func createNewNote() {
        let newNote = Note(title: "Nova nota", description: "")
        modelContext.insert(newNote)
        
        do {
            try modelContext.save()
        } catch {
            print("Erro ao salvar nota: \(error)")
        }
    }
}

// MARK: - Note Detail View
struct NoteDetailView: View {
    let note: Note
    @Environment(\.dismiss) private var dismiss
    @State private var editingTitle: String = ""
    @State private var editingDescription: String = ""
    @State private var isEditing = false
    
    var body: some View {
        ZStack {
            
            VStack(spacing: 0) {
                // Header
                headerView
                
                // Content
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        if isEditing {
                            editingView
                        } else {
                            readingView
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 24)
                }
                
                Spacer()
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            editingTitle = note.title
            editingDescription = note.desc
        }
    }
    
    // MARK: - Header
    private var headerView: some View {
        HStack {
            Button(action: {
                dismiss()
            }) {
                HStack(spacing: 8) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 16, weight: .medium))
                    Text("Notas")
                        .font(.system(size: 16, weight: .medium))
                }
                .foregroundColor(.blue)
            }
            
            Spacer()
            
            Button(action: {
                if isEditing {
                    saveNote()
                }
                isEditing.toggle()
            }) {
                Text(isEditing ? "Salvar" : "Editar")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.blue)
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
    }
    
    // MARK: - Reading View
    private var readingView: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(note.title)
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(.white)
            
            Text(formatDate(note.createdAt))
                .font(.system(size: 14))
                .foregroundColor(.gray)
            
            Text(note.desc)
                .font(.system(size: 16))
                .foregroundColor(.white)
                .lineSpacing(4)
        }
    }
    
    // MARK: - Editing View
    private var editingView: some View {
        VStack(alignment: .leading, spacing: 16) {
            TextField("Título", text: $editingTitle)
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(.white)
                .textFieldStyle(PlainTextFieldStyle())
            
            Text(formatDate(note.createdAt))
                .font(.system(size: 14))
                .foregroundColor(.gray)
            
            TextEditor(text: $editingDescription)
                .font(.system(size: 16))
                .foregroundColor(.white)
                .background(Color.clear)
                .frame(minHeight: 200)
        }
    }
    
    // MARK: - Helper Methods
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .long
        formatter.timeStyle = .short
        formatter.locale = Locale(identifier: "pt_BR")
        return formatter.string(from: date)
    }
    
    private func saveNote() {
        note.title = editingTitle
        note.desc = editingDescription
        
        // Note: In a real app, you would save to the model context here
        // For now, we're just updating the local properties
    }
}

#Preview {
    NotesView()
        .modelContainer(for: [Pet.self, Owner.self, Medication.self, Note.self])
}
