//
//  AddPetView.swift
//  MiAuAu
//
//  Created by Francisco Juan on 28/08/25.
//
import SwiftUI
import SwiftData
import PhotosUI

struct AddPetView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = AddPetViewModel()
    
    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var showingImagePicker = false
    @State private var showingActionSheet = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.black
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Pet Avatar Section
                        petAvatarSection
                        
                        // Basic Info Section
                        basicInfoSection
                        
                        // Physical Info Section
                        physicalInfoSection
                        
                        // Health Info Section
                        healthInfoSection
                        
                        // Additional Info Section
                        additionalInfoSection
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 24)
                }
            }
            .navigationTitle("Adicionar Pet")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden(true)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancelar") {
                        dismiss()
                    }
                    .foregroundColor(.blue)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Salvar") {
                        savePet()
                    }
                    .foregroundColor(.blue)
                    .fontWeight(.semibold)
                    .disabled(!viewModel.isFormValid)
                }
            }
            .preferredColorScheme(.dark)
            .sheet(isPresented: $showingImagePicker) {
                ImagePicker(selectedImage: $viewModel.selectedImage)
            }
            .photosPicker(isPresented: $showingActionSheet, selection: $selectedPhotoItem)
            .onChange(of: selectedPhotoItem) { _ in
                loadSelectedPhoto()
            }
        }
    }
    
    // MARK: - Pet Avatar Section
    private var petAvatarSection: some View {
        VStack(spacing: 16) {
            Button(action: {
                showPhotoOptions()
            }) {
                ZStack {
                    Circle()
                        .fill(
                            viewModel.selectedImage != nil ?
                            Color.clear :
                            viewModel.selectedColor.color
                        )
                        .frame(width: 100, height: 100)
                    
                    if let selectedImage = viewModel.selectedImage {
                        Image(uiImage: selectedImage)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 100, height: 100)
                            .clipShape(Circle())
                            .overlay(
                                Circle()
                                    .stroke(Color.white.opacity(0.3), lineWidth: 2)
                            )
                    } else {
                        VStack(spacing: 8) {
                            Image(systemName: "camera.fill")
                                .font(.system(size: 24))
                                .foregroundColor(.white)
                            
                            Text("Adicionar Foto")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(.white)
                        }
                    }
                    
                    // Ícone de edição
                    if viewModel.selectedImage != nil {
                        VStack {
                            HStack {
                                Spacer()
                                Button(action: {
                                    viewModel.selectedImage = nil
                                }) {
                                    Image(systemName: "xmark.circle.fill")
                                        .font(.system(size: 20))
                                        .foregroundColor(.red)
                                        .background(Color.white, in: Circle())
                                }
                                .offset(x: 10, y: -10)
                            }
                            Spacer()
                        }
                    }
                }
            }
            .buttonStyle(PlainButtonStyle())
            .actionSheet(isPresented: $showingActionSheet) {
                ActionSheet(
                    title: Text("Selecionar Foto"),
                    buttons: [
                        .default(Text("Câmera")) {
                            showingImagePicker = true
                        },
                        .default(Text("Galeria")) {
                            // Será tratado pelo PhotosPicker
                        },
                        .cancel()
                    ]
                )
            }
            
            // Color Selection (apenas se não tiver imagem)
            if viewModel.selectedImage == nil {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(PetColor.allCases.prefix(8), id: \.self) { color in
                            Button(action: {
                                viewModel.selectedColor = color
                            }) {
                                Circle()
                                    .fill(color.color)
                                    .frame(width: 32, height: 32)
                                    .overlay(
                                        Circle()
                                            .stroke(Color.white, lineWidth: viewModel.selectedColor == color ? 3 : 0)
                                    )
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                    .padding(.horizontal, 16)
                }
            }
        }
    }
    
    // MARK: - Basic Info Section
    private var basicInfoSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            sectionTitle("Informações Básicas")
            
            VStack(spacing: 16) {
                CustomTextField(
                    title: "Nome do Pet",
                    text: $viewModel.name,
                    placeholder: "Ex: Perna de Rato"
                )
                
                CustomPicker(
                    title: "Espécie",
                    selection: $viewModel.selectedSpecies,
                    options: Specie.allCases
                )
                
                CustomPicker(
                    title: "Raça",
                    selection: $viewModel.selectedBreed,
                    options: viewModel.availableBreeds
                )
                
                CustomPicker(
                    title: "Gênero",
                    selection: $viewModel.selectedGender,
                    options: Gender.allCases
                )
            }
        }
    }
    
    // MARK: - Physical Info Section
    private var physicalInfoSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            sectionTitle("Características Físicas")
            
            VStack(spacing: 16) {
                HStack(spacing: 16) {
                    CustomTextField(
                        title: "Peso (kg)",
                        text: $viewModel.weight,
                        placeholder: "2.5"
                    )
                    .keyboardType(.decimalPad)
                    
                    CustomTextField(
                        title: "Idade (meses)",
                        text: $viewModel.age,
                        placeholder: "12"
                    )
                    .keyboardType(.numberPad)
                }
                
                CustomDatePicker(
                    title: "Data de Nascimento",
                    selection: $viewModel.birthDate
                )
            }
        }
    }
    
    // MARK: - Health Info Section
    private var healthInfoSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            sectionTitle("Informações de Saúde")
            
            VStack(spacing: 16) {
                CustomToggle(
                    title: "Vacinado",
                    subtitle: "Pet possui vacinas em dia",
                    isOn: $viewModel.isVaccinated
                )
                
                CustomToggle(
                    title: "Castrado",
                    subtitle: "Pet foi castrado/esterilizado",
                    isOn: $viewModel.isNeutered
                )
            }
        }
    }
    
    // MARK: - Additional Info Section
    private var additionalInfoSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            sectionTitle("Informações Adicionais")
            
            VStack(spacing: 16) {
                CustomTextEditor(
                    title: "Alergias",
                    text: $viewModel.allergies,
                    placeholder: "Liste as alergias conhecidas do pet..."
                )
                
                CustomTextField(
                    title: "Nome do Tutor",
                    text: $viewModel.ownerName,
                    placeholder: "Seu nome"
                )
            }
        }
    }
    
    // MARK: - Helper Views
    private func sectionTitle(_ title: String) -> some View {
        Text(title)
            .font(.system(size: 18, weight: .semibold))
            .foregroundColor(.white)
    }
    
    // MARK: - Photo Actions
    private func showPhotoOptions() {
        showingActionSheet = true
    }
    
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
    
    // MARK: - Actions
    private func savePet() {
        let owner = Owner(name: viewModel.ownerName)
        
        let newPet = Pet(
            name: viewModel.name,
            species: viewModel.selectedSpecies,
            breed: viewModel.selectedBreed,
            gender: viewModel.selectedGender,
            weight: Float(viewModel.weight) ?? 0,
            age: Int(viewModel.age) ?? 0,
            color: viewModel.selectedColor,
            isNeutered: viewModel.isNeutered,
            isVaccinated: viewModel.isVaccinated,
            birthDate: viewModel.birthDate,
            allergies: viewModel.allergiesArray,
            owner: owner,
            avatar: viewModel.selectedImage?.jpegData(compressionQuality: 0.8)
        )
        
        modelContext.insert(owner)
        modelContext.insert(newPet)
        
        do {
            try modelContext.save()
            dismiss()
        } catch {
            viewModel.showError(error.localizedDescription)
        }
    }
}

// MARK: - UIImagePickerController Wrapper
struct ImagePicker: UIViewControllerRepresentable {
    @Binding var selectedImage: UIImage?
    @Environment(\.dismiss) private var dismiss
    
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.delegate = context.coordinator
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: ImagePicker
        
        init(_ parent: ImagePicker) {
            self.parent = parent
        }
        
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let image = info[.originalImage] as? UIImage {
                parent.selectedImage = image
            }
            parent.dismiss()
        }
        
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss()
        }
    }
}

// MARK: - Custom Components
struct CustomTextField: View {
    let title: String
    @Binding var text: String
    let placeholder: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.white)
            
            TextField(placeholder, text: $text)
                .font(.system(size: 16))
                .foregroundColor(.white)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color.gray.opacity(0.2))
                .cornerRadius(12)
        }
    }
}

struct CustomPicker<T: CaseIterable & RawRepresentable>: View where T: Hashable, T.RawValue == String {
    let title: String
    @Binding var selection: T
    let options: [T]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.white)
            
            Menu {
                ForEach(options, id: \.self) { option in
                    Button(option.rawValue) {
                        selection = option
                    }
                }
            } label: {
                HStack {
                    Text(selection.rawValue)
                        .font(.system(size: 16))
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    Image(systemName: "chevron.down")
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color.gray.opacity(0.2))
                .cornerRadius(12)
            }
        }
    }
}

struct CustomDatePicker: View {
    let title: String
    @Binding var selection: Date
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.white)
            
            DatePicker("", selection: $selection, displayedComponents: .date)
                .datePickerStyle(CompactDatePickerStyle())
                .colorScheme(.dark)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color.gray.opacity(0.2))
                .cornerRadius(12)
        }
    }
}

struct CustomToggle: View {
    let title: String
    let subtitle: String
    @Binding var isOn: Bool
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.white)
                
                Text(subtitle)
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            Toggle("", isOn: $isOn)
                .toggleStyle(SwitchToggleStyle(tint: .blue))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.gray.opacity(0.2))
        .cornerRadius(12)
    }
}

struct CustomTextEditor: View {
    let title: String
    @Binding var text: String
    let placeholder: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.white)
            
            TextEditor(text: $text)
                .font(.system(size: 16))
                .foregroundColor(.white)
                .frame(minHeight: 80)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color.gray.opacity(0.2))
                .cornerRadius(12)
                .overlay(
                    Text(text.isEmpty ? placeholder : "")
                        .font(.system(size: 16))
                        .foregroundColor(.gray)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 20)
                        .allowsHitTesting(false),
                    alignment: .topLeading
                )
        }
    }
}

// MARK: - Extensions
extension PetColor {
    var color: Color {
        switch self {
        case .black: return .black
        case .white: return .white
        case .brown: return .brown
        case .gray: return .gray
        case .golden: return .yellow
        case .cream: return Color(red: 0.96, green: 0.87, blue: 0.70)
        case .red: return .red
        case .blue: return .blue
        case .silver: return Color(red: 0.75, green: 0.75, blue: 0.75)
        case .chocolate: return Color(red: 0.48, green: 0.25, blue: 0.09)
        case .caramel: return Color(red: 0.76, green: 0.60, blue: 0.42)
        case .orange: return .orange
        case .yellow: return .yellow
        case .purple: return .purple
        case .green: return .green
        default: return .blue
        }
    }
}

#Preview {
    AddPetView()
        .modelContainer(for: [Pet.self, Owner.self, Medication.self, Note.self])
}
