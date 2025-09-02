//
//  AddMemoryView.swift
//  MiAuAu
//
//  Created by Francisco Juan on 29/08/25.
//

import PhotosUI
import SwiftData
import SwiftUI

struct AddMemoryView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = AddMemoryViewModel()
    
    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var showingImagePicker = false
    @State private var showingPhotoOptions = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background gradient
                LinearGradient(
                    gradient: Gradient(stops: [
                        .init(color: Color.black, location: 0.0),
                        .init(color: Color.purple.opacity(0.1), location: 0.3),
                        .init(color: Color.black, location: 1.0)
                    ]),
                    startPoint: .topTrailing,
                    endPoint: .bottomLeading
                )
                .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 32) {
                        // Hero Image Section
                        heroImageSection
                        
                        // Content Section
                        contentSection
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                }
            }
            .navigationTitle("Nova Memória")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden(true)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancelar") {
                        dismiss()
                    }
                    .foregroundColor(.white)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Salvar") {
                        saveMemory()
                    }
                    .foregroundColor(.white)
                    .fontWeight(.semibold)
                    .disabled(!viewModel.isFormValid)
                    .opacity(viewModel.isFormValid ? 1.0 : 0.5)
                }
            }
            .preferredColorScheme(.dark)
            .sheet(isPresented: $showingImagePicker) {
                ImagePicker(selectedImage: $viewModel.selectedImage)
            }
            .photosPicker(isPresented: $showingPhotoOptions, selection: $selectedPhotoItem)
            .onChange(of: selectedPhotoItem) { _ in
                loadSelectedPhoto()
            }
            .alert("Erro", isPresented: $viewModel.showingError) {
                Button("OK") {}
            } message: {
                Text(viewModel.errorMessage)
            }
        }
    }
    
    // MARK: - Hero Image Section

    private var heroImageSection: some View {
        VStack(spacing: 20) {
            Button(action: {
                showingPhotoOptions = true
            }) {
                ZStack {
                    if let selectedImage = viewModel.selectedImage {
                        // Selected Image
                        Image(uiImage: selectedImage)
                            .resizable()
                            .scaledToFill()
                            .frame(height: 280)
                            .clipShape(RoundedRectangle(cornerRadius: 24))
                            .overlay(
                                RoundedRectangle(cornerRadius: 24)
                                    .stroke(
                                        LinearGradient(
                                            gradient: Gradient(colors: [
                                                Color.white.opacity(0.3),
                                                Color.clear,
                                                Color.white.opacity(0.1)
                                            ]),
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        ),
                                        lineWidth: 1
                                    )
                            )
                        
                        // Edit Button
                        VStack {
                            HStack {
                                Spacer()
                                Button(action: {
                                    viewModel.selectedImage = nil
                                }) {
                                    Image(systemName: "xmark.circle.fill")
                                        .font(.system(size: 24))
                                        .foregroundColor(.red)
                                        .background(
                                            Circle()
                                                .fill(Color.white)
                                                .frame(width: 28, height: 28)
                                        )
                                }
                                .offset(x: -8, y: 8)
                            }
                            Spacer()
                        }
                        
                    } else {
                        // Placeholder
                        RoundedRectangle(cornerRadius: 24)
                            .fill(Color.white.opacity(0.05))
                            .overlay(
                                LinearGradient(
                                    gradient: Gradient(stops: [
                                        .init(color: Color.white.opacity(0.05), location: 0.0),
                                        .init(color: Color.white.opacity(0.02), location: 1.0)
                                    ]),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(height: 280)
                            .overlay(
                                VStack(spacing: 16) {
                                    ZStack {
                                        Circle()
                                            .fill(Color.white.opacity(0.1))
                                            .frame(width: 80, height: 80)
                                                                
                                        Image(systemName: "camera.fill")
                                            .font(.system(size: 32, weight: .medium))
                                            .foregroundColor(.white.opacity(0.8))
                                    }
                                                            
                                    VStack(spacing: 4) {
                                        Text("Adicionar Foto")
                                            .font(.system(size: 18, weight: .semibold))
                                            .foregroundColor(.white)
                                                                
                                        Text("Capture um momento especial")
                                            .font(.system(size: 14))
                                            .foregroundColor(.white.opacity(0.7))
                                    }
                                }
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 24)
                                    .stroke(
                                        LinearGradient(
                                            gradient: Gradient(colors: [
                                                Color.white.opacity(0.2),
                                                Color.clear,
                                                Color.white.opacity(0.1)
                                            ]),
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        ),
                                        lineWidth: 1
                                    )
                            )
                    }
                }
            }
            .buttonStyle(PlainButtonStyle())
            .confirmationDialog("Selecionar Foto", isPresented: $showingPhotoOptions) {
                Button("Câmera") {
                    showingImagePicker = true
                }
                Button("Galeria") {
                    // PhotosPicker já está ativo
                }
                Button("Cancelar", role: .cancel) {}
            }
        }
    }
    
    // MARK: - Content Section

    private var contentSection: some View {
        VStack(spacing: 24) {
            // Title Field
            MemoryTextField(
                title: "Título",
                text: $viewModel.title,
                placeholder: "Um momento especial...",
                icon: "heart.fill"
            )
            
            // content Field
            MemoryTextEditor(
                title: "Descrição",
                text: $viewModel.content,
                placeholder: "Conte a história por trás desta memória...",
                icon: "text.quote"
            )
            
            // Date Info
            HStack {
                Image(systemName: "calendar")
                    .font(.system(size: 16))
                    .foregroundColor(.white.opacity(0.7))
                
                Text("Hoje, \(formatDate(Date()))")
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.7))
                
                Spacer()
            }
            .padding(.horizontal, 4)
        }
    }
    
    // MARK: - Actions

    private func loadSelectedPhoto() {
        Task {
            guard let selectedPhotoItem = selectedPhotoItem else { return }
            guard let data = try? await selectedPhotoItem.loadTransferable(type: Data.self) else { return }
            guard let image = UIImage(data: data) else { return }
            
            await MainActor.run {
                viewModel.selectedImage = image
            }
        }
    }
    
    private func saveMemory() {
        guard let image = viewModel.selectedImage?.jpegData(compressionQuality: 0.8) else {
            viewModel.showError("Erro ao processar a imagem")
            return
        }
        
        let newMemory = Memory(
            title: viewModel.title,
            content: viewModel.content,
            image: image
        )
        
        modelContext.insert(newMemory)
        
        do {
            try modelContext.save()
            dismiss()
        } catch {
            viewModel.showError("Erro ao salvar: \(error.localizedDescription)")
        }
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .long
        formatter.locale = Locale(identifier: "pt_BR")
        return formatter.string(from: date)
    }
}

// MARK: - Custom Components

struct MemoryTextField: View {
    let title: String
    @Binding var text: String
    let placeholder: String
    let icon: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 16))
                    .foregroundColor(.white.opacity(0.8))
                
                Text(title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
            }
            
            TextField(placeholder, text: $text, axis: .vertical)
                .font(.system(size: 16))
                .foregroundColor(.white)
                .lineLimit(2 ... 4)
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .background(
                    ZStack {
                        Color.white.opacity(0.05)
                        
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Color.white.opacity(0.08),
                                Color.clear,
                                Color.white.opacity(0.02)
                            ]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    }
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                )
        }
    }
}

struct MemoryTextEditor: View {
    let title: String
    @Binding var text: String
    let placeholder: String
    let icon: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 16))
                    .foregroundColor(.white.opacity(0.8))
                
                Text(title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
            }
            
            ZStack(alignment: .topLeading) {
                TextEditor(text: $text)
                    .font(.system(size: 16))
                    .foregroundColor(.white)
                    .scrollContentBackground(.hidden)
                    .frame(minHeight: 120)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                
                if text.isEmpty {
                    Text(placeholder)
                        .font(.system(size: 16))
                        .foregroundColor(.white.opacity(0.5))
                        .padding(.horizontal, 20)
                        .padding(.vertical, 22)
                        .allowsHitTesting(false)
                }
            }
            .background(
                ZStack {
                    Color.white.opacity(0.05)
                    
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color.white.opacity(0.08),
                            Color.clear,
                            Color.white.opacity(0.02)
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                }
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.white.opacity(0.1), lineWidth: 1)
            )
        }
    }
}

#Preview {
    AddMemoryView()
        .modelContainer(for: [Memory.self])
}
