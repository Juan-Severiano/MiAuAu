//
//  HomeView.swift
//  MiAuAu
//
//  Created by Francisco Juan on 28/08/25.
//

import SwiftUI
import SwiftData

struct HomeView: View {
    @Environment(\.modelContext) private var modelContext
    @StateObject private var viewModel = HomeViewModel()
    @Query private var pets: [Pet]
    @Query private var notes: [Note]
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.black
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Header
                    headerView
                    
                    ScrollView {
                        VStack(spacing: 16) {
                            // Quick Actions
                            quickActionsSection
                            
                            // Pet Health Cards
                            petHealthSection
                            
                            // Statistics Cards
                            statisticsSection
                            
                            // Recent Activity
                            recentActivitySection
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 24)
                    }
                    
                    Spacer()
                }
            }
            .sheet(isPresented: $viewModel.isCreatingNewPet) {
                AddPetView()
            }
            .sheet(isPresented: $viewModel.isCreatingNewMemory) {
                AddMemoryView()
            }
        }
    }
    
    // MARK: - Header
    private var headerView: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Olá! seja bem-vindo ao")
                    .font(.system(size: 16))
                    .foregroundColor(.gray)
                
                Text("MiAuAu")
                    .font(.system(size: 38, weight: .bold))
                    .foregroundColor(.white)
            }
            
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
        .padding(.vertical, 8)
    }
    
    // MARK: - Quick Actions
    private var quickActionsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Ações Rápidas")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
                .padding(.horizontal, 4)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    quickActionCard(
                        icon: "plus.circle.fill",
                        title: "Adicionar Pet",
                        subtitle: "Cadastrar novo",
                        color: .blue,
                        action: {
                            viewModel.presentCreateNewPet()
                        }
                    )
                    
                    quickActionCard(
                        icon: "calendar.badge.plus",
                        title: "Agendar",
                        subtitle: "Consulta/Vacina",
                        color: .green,
                        action: {}
                    )
                    
                    quickActionCard(
                        icon: "note.text.badge.plus",
                        title: "Nova Nota",
                        subtitle: "Lembrete rápido",
                        color: .orange,
                        action: {}
                    )
                    
                    quickActionCard(
                        icon: "camera.fill",
                        title: "Foto",
                        subtitle: "Capturar momento",
                        color: .purple,
                        action: {
                            viewModel.presentCreateNewMemory()
                        }
                    )
                }
                .padding(.horizontal, 4)
            }
        }
    }
    
    private func quickActionCard(icon: String, title: String, subtitle: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 24, weight: .medium))
                    .foregroundColor(color)
                    .frame(width: 48, height: 48)
                    .background(color.opacity(0.15))
                    .clipShape(Circle())
                
                VStack(spacing: 2) {
                    Text(title)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white)
                    
                    Text(subtitle)
                        .font(.system(size: 11))
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                }
            }
            .frame(width: 100)
            .padding(.vertical, 16)
            .background(Color.gray.opacity(0.1))
            .cornerRadius(16)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    // MARK: - Pet Health Section
    private var petHealthSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Saúde dos Pets")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
                .padding(.horizontal, 4)
            
            if pets.isEmpty {
                emptyPetsCard
            } else {
                ForEach(Array(pets.prefix(3))) { pet in
                    petHealthCard(pet: pet)
                }
                
                if pets.count > 3 {
                    Button(action: {
                        // Ver todos os pets
                    }) {
                        HStack {
                            Text("Ver todos os \(pets.count) pets")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.blue)
                            
                            Spacer()
                            
                            Image(systemName: "chevron.right")
                                .font(.system(size: 14))
                                .foregroundColor(.blue)
                        }
                        .padding(16)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(16)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
        }
    }
    
    private var emptyPetsCard: some View {
        VStack(spacing: 12) {
            Image(systemName: "pawprint")
                .font(.system(size: 40))
                .foregroundColor(.gray)
            
            Text("Nenhum pet cadastrado")
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.white)
            
            Text("Adicione seu primeiro pet para começar")
                .font(.system(size: 14))
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
            
            Button(action: {
                viewModel.presentCreateNewPet()
            }) {
                Text("Cadastrar Pet")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(Color.blue)
                    .cornerRadius(25)
            }
            .buttonStyle(PlainButtonStyle())
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 32)
        .background(Color.gray.opacity(0.1))
        .cornerRadius(16)
    }
    
    private func petHealthCard(pet: Pet) -> some View {
        HStack(spacing: 16) {
            // Pet Avatar
            ZStack {
               Circle()
                   .fill(petAvatarColor(for: pet))
                   .frame(width: 50, height: 50)
               
                if let avatarData = pet.avatar, let image = UIImage(data: avatarData) {
                   Image(uiImage: image)
                       .resizable()
                       .scaledToFill()
                       .frame(width: 50, height: 50)
                       .clipShape(Circle())
               } else {
                   Image(systemName: pet.species == .dog ? "pawprint.fill" : "cat.fill")
                       .font(.system(size: 20))
                       .foregroundColor(.white)
               }
            }
            
            // Pet Info
            VStack(alignment: .leading, spacing: 4) {
                Text(pet.name)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                
                Text("\(pet.breed.rawValue) • \(pet.age) meses")
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
                
                HStack(spacing: 16) {
                    healthIndicator(
                        icon: "checkmark.circle.fill",
                        status: pet.isVaccinated ? "Vacinado" : "Pendente",
                        color: pet.isVaccinated ? .green : .orange
                    )
                    
                    healthIndicator(
                        icon: "heart.circle.fill",
                        status: pet.isNeutered ? "Castrado" : "Não castrado",
                        color: pet.isNeutered ? .blue : .gray
                    )
                }
            }
            
            Spacer()
            
            // Action Button
            Button(action: {
                // Ver detalhes do pet
            }) {
                Image(systemName: "chevron.right")
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
            }
        }
        .padding(16)
        .background(Color.gray.opacity(0.1))
        .cornerRadius(16)
    }
    
    private func healthIndicator(icon: String, status: String, color: Color) -> some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 12))
                .foregroundColor(color)
            
            Text(status)
                .font(.system(size: 11))
                .foregroundColor(color)
        }
    }
    
    // MARK: - Statistics Section
    private var statisticsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Estatísticas")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
                .padding(.horizontal, 4)
            
            HStack(spacing: 12) {
                statisticsCard(
                    title: "\(pets.count)",
                    subtitle: pets.count == 1 ? "Pet" : "Pets",
                    icon: "pawprint.fill",
                    color: .blue
                )
                
                statisticsCard(
                    title: "\(notes.count)",
                    subtitle: notes.count == 1 ? "Nota" : "Notas",
                    icon: "note.text",
                    color: .green
                )
            }
            
            HStack(spacing: 12) {
                statisticsCard(
                    title: "\(upcomingEvents)",
                    subtitle: "Próximos",
                    icon: "calendar",
                    color: .orange
                )
                
                statisticsCard(
                    title: "\(vaccinatedPets)",
                    subtitle: "Vacinados",
                    icon: "checkmark.shield",
                    color: .purple
                )
            }
        }
    }
    
    private func statisticsCard(title: String, subtitle: String, icon: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Spacer()
                
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundColor(color)
            }
            
            Text(title)
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(.white)
            
            Text(subtitle)
                .font(.system(size: 14))
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Color.gray.opacity(0.1))
        .cornerRadius(16)
    }
    
    // MARK: - Recent Activity
    private var recentActivitySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Atividade Recente")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                
                Spacer()
                
                Button(action: {
                    // Ver todas as atividades
                }) {
                    Text("Ver todas")
                        .font(.system(size: 14))
                        .foregroundColor(.blue)
                }
            }
            .padding(.horizontal, 4)
            
            if recentActivities.isEmpty {
                Text("Nenhuma atividade recente")
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 24)
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(16)
            } else {
                ForEach(recentActivities.prefix(3), id: \.id) { activity in
                    activityRow(activity: activity)
                }
            }
        }
    }
    
    private func activityRow(activity: Activity) -> some View {
        HStack(spacing: 12) {
            Image(systemName: activity.icon)
                .font(.system(size: 16))
                .foregroundColor(activity.color)
                .frame(width: 32, height: 32)
                .background(activity.color.opacity(0.15))
                .clipShape(Circle())
            
            VStack(alignment: .leading, spacing: 2) {
                Text(activity.title)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white)
                
                Text(activity.description)
                    .font(.system(size: 12))
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            Text(formatActivityDate(activity.date))
                .font(.system(size: 11))
                .foregroundColor(.gray)
        }
        .padding(12)
        .background(Color.gray.opacity(0.1))
        .cornerRadius(12)
    }
    
    // MARK: - Computed Properties
    private var upcomingEvents: Int {
        // Sample calculation - in real app, would calculate from calendar events
        3
    }
    
    private var vaccinatedPets: Int {
        pets.filter { $0.isVaccinated }.count
    }
    
    private var recentActivities: [Activity] {
        // Sample activities - in real app, would come from data model
        [
            Activity(
                title: "Nova nota criada",
                description: "Lembrete sobre ração",
                date: Date(),
                icon: "note.text",
                color: .green
            ),
            Activity(
                title: "Pet cadastrado",
                description: "Perna de Rato adicionado",
                date: Calendar.current.date(byAdding: .hour, value: -2, to: Date()) ?? Date(),
                icon: "pawprint.fill",
                color: .blue
            ),
            Activity(
                title: "Evento agendado",
                description: "Consulta veterinária",
                date: Calendar.current.date(byAdding: .day, value: -1, to: Date()) ?? Date(),
                icon: "calendar",
                color: .orange
            )
        ]
    }
    
    // MARK: - Helper Methods
    private func petAvatarColor(for pet: Pet) -> Color {
        switch pet.color {
        case .black: return .black
        case .white: return .gray
        case .brown: return .brown
        case .gray: return .gray
        case .golden: return .yellow
        case .orange: return .orange
        default: return .blue
        }
    }
    
    private func formatActivityDate(_ date: Date) -> String {
        let now = Date()
        let timeInterval = now.timeIntervalSince(date)
        
        if timeInterval < 3600 { // Less than 1 hour
            let minutes = Int(timeInterval / 60)
            return "\(minutes)m"
        } else if timeInterval < 86400 { // Less than 1 day
            let hours = Int(timeInterval / 3600)
            return "\(hours)h"
        } else {
            let days = Int(timeInterval / 86400)
            return "\(days)d"
        }
    }
}

// MARK: - Activity Model
struct Activity: Identifiable {
    let id = UUID()
    let title: String
    let description: String
    let date: Date
    let icon: String
    let color: Color
}

#Preview {
    HomeView()
        .modelContainer(for: [Pet.self, Owner.self, Medication.self, Note.self])
}
