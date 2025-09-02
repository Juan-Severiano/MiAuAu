//
//  AddPetViewModel.swift
//  MiAuAu
//
//  Created by Francisco Juan on 28/08/25.
//

import SwiftUI
import Combine

@MainActor
class AddPetViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var name: String = ""
    @Published var selectedSpecies: Specie = .dog
    @Published var selectedBreed: Breed = .mixedDog
    @Published var selectedGender: Gender = .male
    @Published var selectedColor: PetColor = .brown
    @Published var weight: String = ""
    @Published var age: String = ""
    @Published var birthDate: Date = Date()
    @Published var isVaccinated: Bool = false
    @Published var isNeutered: Bool = false
    @Published var allergies: String = ""
    @Published var ownerName: String = ""
    @Published var selectedImage: UIImage?
    
    // MARK: - Error Handling
    @Published var errorMessage: String = ""
    @Published var showErrorAlert: Bool = false
    
    // MARK: - Validation
    @Published var isFormValid: Bool = false
    
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Initialization
    init() {
        setupValidation()
        setupBreedFiltering()
    }
    
    // MARK: - Computed Properties
    var availableBreeds: [Breed] {
        switch selectedSpecies {
        case .dog:
            return [.pinscher, .poodle, .goldenRetriever, .labradorRetriever, .bulldog, .beagle, .chihuahua, .yorkshireTerrier, .rottweiler, .germanShepherd, .shihTzu, .maltese, .boxer, .dachshund, .borderCollie, .husky, .pitbull, .mixedDog]
        case .cat:
            return [.persian, .siamese, .maineCoon, .britishShorthair, .ragdoll, .bengal, .russianBlue, .scottishFold, .sphynx, .norwegianForest, .mixedCat]
        case .bird:
            return [.canary, .parakeet, .cockatiel, .unknown]
        case .fish:
            return [.goldfish, .betta, .unknown]
        case .rabbit, .hamster, .turtle, .other:
            return [.dwarf, .unknown]
        }
    }
    
    var allergiesArray: [String] {
        allergies.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }
    }
    
    // MARK: - Setup Methods
    private func setupValidation() {
        Publishers.CombineLatest4(
            $name.map { !$0.trimmingCharacters(in: .whitespaces).isEmpty },
            $weight.map { self.isValidWeight($0) },
            $age.map { self.isValidAge($0) },
            $ownerName.map { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
        )
        .map { nameValid, weightValid, ageValid, ownerValid in
            return nameValid && weightValid && ageValid && ownerValid
        }
        .assign(to: &$isFormValid)
    }
    
    private func setupBreedFiltering() {
        $selectedSpecies
            .sink { [weak self] newSpecies in
                self?.updateBreedForSpecies(newSpecies)
            }
            .store(in: &cancellables)
    }
    
    private func updateBreedForSpecies(_ species: Specie) {
        let breeds = availableBreeds
        if !breeds.contains(selectedBreed) {
            selectedBreed = breeds.first ?? .unknown
        }
    }
    
    // MARK: - Validation Methods
    private func isValidWeight(_ weight: String) -> Bool {
        if weight.isEmpty { return false }
        guard let weightValue = Float(weight), weightValue > 0, weightValue <= 200 else {
            return false
        }
        return true
    }
    
    private func isValidAge(_ age: String) -> Bool {
        if age.isEmpty { return false }
        guard let ageValue = Int(age), ageValue >= 0, ageValue <= 300 else {
            return false
        }
        return true
    }
    
    // MARK: - Public Methods
    func clearForm() {
        name = ""
        selectedSpecies = .dog
        selectedBreed = .mixedDog
        selectedGender = .male
        selectedColor = .brown
        weight = ""
        age = ""
        birthDate = Date()
        isVaccinated = false
        isNeutered = false
        allergies = ""
        ownerName = ""
        selectedImage = nil
        errorMessage = ""
        showErrorAlert = false
    }
    
    func showError(_ message: String) {
        errorMessage = message
        showErrorAlert = true
    }
    
    func validateAndPrepareData() -> Bool {
        // Additional validation before saving
        guard !name.trimmingCharacters(in: .whitespaces).isEmpty else {
            showError("Nome do pet é obrigatório")
            return false
        }
        
        guard !ownerName.trimmingCharacters(in: .whitespaces).isEmpty else {
            showError("Nome do tutor é obrigatório")
            return false
        }
        
        guard let weightValue = Float(weight), weightValue > 0 else {
            showError("Peso deve ser um número válido maior que 0")
            return false
        }
        
        guard let ageValue = Int(age), ageValue >= 0 else {
            showError("Idade deve ser um número válido maior ou igual a 0")
            return false
        }
        
        // Validate birth date (shouldn't be in the future)
        if birthDate > Date() {
            showError("Data de nascimento não pode ser no futuro")
            return false
        }
        
        return true
    }
    
    // MARK: - Image Handling
    func setSelectedImage(_ image: UIImage?) {
        selectedImage = image
    }
    
    // MARK: - Computed Helpers
    func getFormattedWeight() -> Float {
        return Float(weight) ?? 0.0
    }
    
    func getFormattedAge() -> Int {
        return Int(age) ?? 0
    }
    
    // MARK: - Auto-calculation Methods
    func calculateAgeFromBirthDate() {
        let calendar = Calendar.current
        let ageComponents = calendar.dateComponents([.month], from: birthDate, to: Date())
        if let months = ageComponents.month, months >= 0 {
            age = String(months)
        }
    }
    
    // MARK: - Form Helpers
    func getDisplayName() -> String {
        return name.trimmingCharacters(in: .whitespaces)
    }
    
    func getDisplayOwnerName() -> String {
        return ownerName.trimmingCharacters(in: .whitespaces)
    }
}
