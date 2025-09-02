//
//  PetsView.swift
//  MiAuAu
//
//  Created by Francisco Juan on 28/08/25.
//

import SwiftUI
import SwiftData

struct PetsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var pets: [Pet]
    @State private var searchText = ""
    
    var body: some View {
        NavigationStack {
            ZStack {
                
                VStack(spacing: 0) {
                    // Header
                    headerView
                    
                    // Search Bar
                    searchBar
                    
                    // Pets List
                    ScrollView {
                        LazyVStack(spacing: 1) {
                            ForEach(filteredPets) { pet in
                                NavigationLink {
                                    PetDetailView(pet: pet)
                                } label: {
                                    petRow(pet: pet)
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                        .padding(.top, 16)
                    }
                    
                    Spacer()
                }
            }
        }
    }
    
    // MARK: - Computed Properties
    private var filteredPets: [Pet] {
        if searchText.isEmpty {
            return pets
        } else {
            return pets.filter { pet in
                pet.name.localizedCaseInsensitiveContains(searchText) ||
                pet.breed.rawValue.localizedCaseInsensitiveContains(searchText)
            }
        }
    }
    
    // MARK: - Header
    private var headerView: some View {
        HStack {
            Button(action: {
                // Voltar para MiAuAu
            }) {
                HStack(spacing: 8) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 16, weight: .medium))
                    Text("MiAuAu")
                        .font(.system(size: 16, weight: .medium))
                }
                .foregroundColor(.blue)
            }
            
            Spacer()
            
            Button(action: {
                // Ação para grid/list view
            }) {
                Image(systemName: "square.grid.2x2")
                    .foregroundColor(.blue)
                    .font(.system(size: 18, weight: .medium))
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .padding(.bottom, 16)
    }
    
    // MARK: - Title
    private var titleView: some View {
        HStack {
            Text("Pets")
                .font(.system(size: 32, weight: .bold))
                .foregroundColor(.white)
            
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 16)
    }
    
    // MARK: - Search Bar
    private var searchBar: some View {
        HStack {
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.gray)
                    .font(.system(size: 16))
                
                TextField("Search", text: $searchText)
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
                
                Spacer()
                
                Button(action: {
                    // Ação para voice search
                }) {
                    Image(systemName: "mic.fill")
                        .foregroundColor(.gray)
                        .font(.system(size: 16))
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
    
    // MARK: - Pet Row
    private func petRow(pet: Pet) -> some View {
        HStack(spacing: 12) {
            // Pet Image/Icon
            Circle()
                .fill(Color.orange.opacity(0.8))
                .frame(width: 40, height: 40)
                .overlay(
                    Image(systemName: pet.species == .dog ? "pawprint.fill" : "cat.fill")
                        .foregroundColor(.white)
                        .font(.system(size: 16))
                )
            
            VStack(alignment: .leading, spacing: 4) {
                Text(pet.name)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.white)
                
                HStack {
                    Image(systemName: pet.gender == .male ? "pawprint" : "pawprint")
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                    
                    Text(pet.breed.rawValue)
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                }
            }
            
            Spacer()
            
            HStack(spacing: 16) {
                Button(action: {
                    // Ação para menu
                }) {
                    Image(systemName: "line.3.horizontal")
                        .foregroundColor(.gray)
                        .font(.system(size: 16))
                }
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.gray)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.gray.opacity(0.1))
    }
}

// MARK: - Pet Detail View
struct PetDetailView: View {
    let pet: Pet
    
    var body: some View {
        ZStack {
            
            VStack(spacing: 0) {
                // Header
                headerView
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        // Informações Section
                        infoSection
                        
                        // Saúde Section
                        healthSection
                        
                        // Notas Section
                        notesSection
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 24)
                }
                
                Spacer()
            }
        }
        .navigationBarHidden(true)
    }
    
    // MARK: - Header
    private var headerView: some View {
        HStack {
            Button(action: {
                // Voltar
            }) {
                HStack(spacing: 8) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 16, weight: .medium))
                    Text("Pets")
                        .font(.system(size: 16, weight: .medium))
                }
                .foregroundColor(.blue)
            }
            
            Spacer()
            
            HStack(spacing: 16) {
                Button(action: {
                    // Editar
                }) {
                    Image(systemName: "pencil")
                        .foregroundColor(.white)
                        .font(.system(size: 18))
                }
                
                Button(action: {
                    // Compartilhar
                }) {
                    Image(systemName: "square.and.arrow.up")
                        .foregroundColor(.white)
                        .font(.system(size: 18))
                }
                
                Button(action: {
                    // Menu
                }) {
                    Image(systemName: "calendar")
                        .foregroundColor(.white)
                        .font(.system(size: 18))
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
    }
    
    // MARK: - Pet Name
    private var petNameView: some View {
        HStack {
            Text(pet.name)
                .font(.system(size: 32, weight: .bold))
                .foregroundColor(.white)
            
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 16)
    }
    
    // MARK: - Info Section
    private var infoSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("INFORMAÇÕES")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.gray)
            
            VStack(spacing: 1) {
                infoRow(title: "Raça", value: pet.breed.rawValue)
                infoRow(title: "Cor", value: pet.color.rawValue)
                infoRow(title: "Idade", value: "\(pet.age) meses")
                infoRow(title: "Peso", value: "\(String(format: "%.0f", pet.weight))kg")
                infoRow(title: "Data de Nascimento", value: formatDate(pet.birthDate))
            }
        }
    }
    
    // MARK: - Health Section
    private var healthSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("SAÚDE")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.gray)
            
            VStack(spacing: 1) {
                healthRow(title: "Vacinas") {}
                healthRow(title: "Veterinário") {}
            }
        }
    }
    
    // MARK: - Notes Section
    private var notesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("NOTAS")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.gray)
            
            VStack(spacing: 1) {
                noteRow(title: "Lorem ipsum") {}
                
                Button(action: {
                    // Nova nota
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
        }
    }
    
    // MARK: - Helper Methods
    private func infoRow(title: String, value: String) -> some View {
        HStack {
            Text(title)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.white)
            
            Spacer()
            
            Text(value)
                .font(.system(size: 16))
                .foregroundColor(.gray)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 16)
        .background(Color.gray.opacity(0.1))
    }
    
    private func healthRow(title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                Text(title)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.white)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.gray)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 16)
            .background(Color.gray.opacity(0.1))
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private func noteRow(title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                Text(title)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.white)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.gray)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 16)
            .background(Color.gray.opacity(0.1))
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .long
        formatter.locale = Locale(identifier: "pt_BR")
        return formatter.string(from: date)
    }
}

#Preview {
    PetsView()
        .modelContainer(for: [Pet.self, Owner.self, Medication.self, Note.self])
}
